class_name PerfProbe
extends Node
## T-289 (V8): performance meter for the phone test, ONLY in debug builds (the test APK) or with `--perf`.
## Turned on in Options > Advanced > "Medidor de desempenho". While a race runs it shows a small line at the top
## (FPS, frame time, worst frame, memory) and records every frame; when the race scene closes (or the app goes to the
## background) it writes a readable report to user://perf/ and copies it to the clipboard (paste it in a message).
##   user://perf/perf_<date>_<route>_<mode>.txt  full report (one per race)
##   user://perf/resumo.txt                      one line per race (append)
## Presentation only: reads Engine/Performance/OS, never the simulation, the network or the physics.

const DIR := "user://perf"
const WARMUP_S: float = 2.0            # first seconds of each phase are loading/shader spikes: kept apart
const SAMPLE_S: float = 1.0            # memory/draw calls sampled once per second
const JANK_MS: float = 33.4            # frame slower than 30 FPS = visible stutter
const HITCH_MS: float = 50.0

var route_id: String = ""
var time_id: String = ""
var phase_fn: Callable                 # -> "abertura" | "corrida" | "fim" (set by the race scene)
var extra: Dictionary = {}             # anything the race scene wants in the header (cars, mode online/offline...)

var _frames: Dictionary = {}           # phase -> PackedFloat32Array of frame times (ms)
var _phase_age: Dictionary = {}        # phase -> s since the phase started
var _seconds: Dictionary = {}          # phase -> Array of frames per whole second (for the minimum FPS)
var _sec_acc: Dictionary = {}
var _sec_n: Dictionary = {}
var _samples: Array[Dictionary] = []
var _sample_t: float = 0.0
var _started_ms: int = 0
var _written: bool = false
var _label: Label
var _label_t: float = 0.0
var last_report: String = ""
var dir: String = DIR                  # tests write somewhere else


static func enabled() -> bool:
	if "--perf" in OS.get_cmdline_user_args():
		return true
	if "--no-perf" in OS.get_cmdline_user_args():      # T-348: prints without the meter line
		return false
	return OS.is_debug_build() and Settings.perf_probe


func _ready() -> void:
	_started_ms = Time.get_ticks_msec()
	if DisplayServer.get_name() == "headless":
		return
	var layer := CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER     # under the rear mirror, clear of the HUD corners
	_label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_color_override("font_color", Color(1, 1, 0.7))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_label)


func _process(delta: float) -> void:
	var ph: String = String(phase_fn.call()) if phase_fn.is_valid() else "corrida"
	var ms: float = delta * 1000.0
	_phase_age[ph] = float(_phase_age.get(ph, 0.0)) + delta
	if float(_phase_age[ph]) > WARMUP_S:
		if not _frames.has(ph):
			_frames[ph] = PackedFloat32Array()
			_seconds[ph] = []
			_sec_acc[ph] = 0.0
			_sec_n[ph] = 0
		var fr: PackedFloat32Array = _frames[ph]       # packed arrays are values: append and store back
		fr.append(ms)
		_frames[ph] = fr
		_sec_acc[ph] = float(_sec_acc[ph]) + delta
		_sec_n[ph] = int(_sec_n[ph]) + 1
		if float(_sec_acc[ph]) >= 1.0:
			(_seconds[ph] as Array).append(float(_sec_n[ph]) / float(_sec_acc[ph]))
			_sec_acc[ph] = 0.0
			_sec_n[ph] = 0
	_sample_t += delta
	if _sample_t >= SAMPLE_S:
		_sample_t = 0.0
		_samples.append(sample_now(ph))
	_label_t += delta
	if _label != null and _label_t >= 0.25:
		_label_t = 0.0
		var vs: Vector2 = get_viewport().get_visible_rect().size
		_label.position = Vector2(0.0, vs.y * 0.185)
		_label.size = Vector2(vs.x, 18.0)
		var arr: PackedFloat32Array = _frames.get(ph, PackedFloat32Array())
		var worst: float = 0.0
		for i in range(maxi(0, arr.size() - 60), arr.size()):
			worst = maxf(worst, arr[i])
		_label.text = "FPS %d | %.1f ms (pior %.0f) | RAM %d MB | video %d MB | %s %s | %s" % [
			Engine.get_frames_per_second(), ms, worst, OS.get_static_memory_usage() / 1048576,
			int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0), route_id, mode_name(), ph]


static func sample_now(ph: String) -> Dictionary:
	return {"phase": ph, "ram": OS.get_static_memory_usage() / 1048576.0,
		"video": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"tex": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		"draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"tris": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT)}


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _frames.is_empty() or _written:            # app to the background: partial report (the final one still comes)
			return
		DirAccess.make_dir_recursive_absolute(dir)
		var f := FileAccess.open(dir + "/perf_parcial.txt", FileAccess.WRITE)
		if f != null:
			f.store_string(report_text("parcial: o app saiu para o fundo ou fechou") + "
")
			f.close()


func _exit_tree() -> void:
	write_report("fim da corrida / saiu da corrida")


# ---------------------------------------------------------------- numbers (pure, tested)

## Statistics of a list of frame times in ms: count, seconds, average FPS, 1% and 0.1% low (average FPS of the slowest
## 1% / 0.1% frames), frame time average/median/p95/p99/max and how many frames passed 33 ms / 50 ms.
static func stats(frames_ms: PackedFloat32Array, per_second: Array = []) -> Dictionary:
	var n: int = frames_ms.size()
	if n == 0:
		return {"frames": 0}
	var sorted: Array = Array(frames_ms)
	sorted.sort()
	var total: float = 0.0
	var jank: int = 0
	var hitch: int = 0
	for v in sorted:
		total += float(v)
		if float(v) > JANK_MS:
			jank += 1
		if float(v) > HITCH_MS:
			hitch += 1
	var out: Dictionary = {"frames": n, "seconds": total / 1000.0, "fps_avg": 1000.0 * n / maxf(total, 0.001),
		"ms_avg": total / n, "ms_p50": _pct(sorted, 0.50), "ms_p95": _pct(sorted, 0.95), "ms_p99": _pct(sorted, 0.99),
		"ms_max": float(sorted[n - 1]), "fps_low1": _low(sorted, 0.01), "fps_low01": _low(sorted, 0.001),
		"jank": jank, "hitch": hitch}
	if not per_second.is_empty():
		var mn: float = INF
		for f in per_second:
			mn = minf(mn, float(f))
		out["fps_min_1s"] = mn
	return out


static func _pct(sorted: Array, p: float) -> float:
	return float(sorted[clampi(int(ceil(p * sorted.size())) - 1, 0, sorted.size() - 1)])


static func _low(sorted: Array, frac: float) -> float:
	var k: int = maxi(1, int(ceil(sorted.size() * frac)))
	var s: float = 0.0
	for i in range(sorted.size() - k, sorted.size()):
		s += float(sorted[i])
	return 1000.0 * k / maxf(s, 0.001)


static func mode_name() -> String:
	var q: int = int(Settings.get("quality"))
	var names: Array[String] = ["baixa", "media", "alta", "ultra"]
	return names[clampi(q, 0, 3)]


static func safe(s: String) -> String:
	var out: String = ""
	for c in s:
		out += c if (c.is_valid_identifier() or c.is_valid_int()) else "_"
	return out


# ---------------------------------------------------------------- report

func report_text(reason: String) -> String:
	var L: PackedStringArray = []
	var now: Dictionary = Time.get_datetime_dict_from_system()
	L.append("=== CHROME DYNASTY: TRUCK DEKOTORA - RELATORIO DE DESEMPENHO (T-289) ===")
	L.append("Data: %04d-%02d-%02d %02d:%02d:%02d   motivo: %s" % [now.year, now.month, now.day, now.hour, now.minute,
		now.second, reason])
	L.append("Rota: %s   Hora: %s   Modo grafico: %s (qualidade %d)   Renderizador: %s" % [route_id, time_id, mode_name(),
		int(Settings.get("quality")), RenderingServer.get_current_rendering_method()])
	L.append("Aparelho: %s | %s %s | CPU %s (%d nucleos) | GPU %s / %s" % [OS.get_model_name(), OS.get_name(),
		OS.get_version(), OS.get_processor_name(), OS.get_processor_count(), RenderingServer.get_video_adapter_name(),
		RenderingServer.get_video_adapter_vendor()])
	var vp: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	L.append("Tela: janela %s, viewport %dx%d, vsync %d, limite FPS %d" % [str(DisplayServer.window_get_size()),
		int(vp.x), int(vp.y), DisplayServer.window_get_vsync_mode(), Engine.max_fps])
	L.append("Opcoes: vida do cenario %s, chuva %s, reflexos %s, rastro %s, retrovisor %d, camera %s" % [
		_yn(Settings.get("fx_life")), _yn(Settings.get("fx_rain")), _yn(Settings.get("fx_reflections")),
		_yn(Settings.get("fx_trails")), int(Settings.get("mirror_mode")), String(Settings.get("race_cam"))])
	L.append("Versao do jogo: %s   protocolo %d" % [_version(),
		Protocol.VERSION])
	for k in extra:
		L.append("%s: %s" % [k, str(extra[k])])
	L.append("Tempo total na cena: %.0f s" % ((Time.get_ticks_msec() - _started_ms) / 1000.0))
	for ph in ["corrida", "abertura", "fim"]:
		if not _frames.has(ph):
			continue
		var st: Dictionary = stats(_frames[ph], _seconds.get(ph, []))
		if int(st.frames) == 0:
			continue
		L.append("")
		L.append("-- %s (sem os %.0f s iniciais) --" % [ph.to_upper(), WARMUP_S])
		L.append("Quadros: %d em %.0f s" % [st.frames, st.seconds])
		L.append("FPS medio: %.1f   FPS minimo (pior segundo): %.1f   1%% pior: %.1f   0,1%% pior: %.1f" % [st.fps_avg,
			float(st.get("fps_min_1s", 0.0)), st.fps_low1, st.fps_low01])
		L.append("Tempo de quadro (ms): medio %.1f  mediana %.1f  95%% %.1f  99%% %.1f  pior %.0f" % [st.ms_avg, st.ms_p50,
			st.ms_p95, st.ms_p99, st.ms_max])
		L.append("Engasgos: %d quadros acima de 33 ms, %d acima de 50 ms" % [st.jank, st.hitch])
		var m: Dictionary = _mem_of(ph)
		if not m.is_empty():
			L.append("Memoria: RAM media %.0f MB (pico %.0f)  video %.0f MB (pico %.0f)  texturas %.0f MB" % [m.ram, m.ram_max,
				m.video, m.video_max, m.tex])
			L.append("Desenho: %.0f chamadas por quadro (pico %d), %.0f mil triangulos (pico %.0f mil)" % [m.draws,
				m.draws_max, m.tris / 1000.0, m.tris_max / 1000.0])
	L.append("=== fim ===")
	return "\n".join(L)


func summary_line() -> String:
	var st: Dictionary = stats(_frames.get("corrida", PackedFloat32Array()), _seconds.get("corrida", []))
	var m: Dictionary = _mem_of("corrida")
	if int(st.get("frames", 0)) == 0:
		return "%s\t%s\t%s\t(sem quadros de corrida)" % [Time.get_datetime_string_from_system(), route_id, mode_name()]
	return "%s\t%s\t%s\t%s\tFPS medio %.1f\tmin %.1f\t1%% %.1f\tms p95 %.1f\tpior %.0f ms\tengasgos %d\tRAM %.0f MB\tvideo %.0f MB\t%s" % [
		Time.get_datetime_string_from_system(), route_id, time_id, mode_name(), st.fps_avg, float(st.get("fps_min_1s", 0.0)),
		st.fps_low1, st.ms_p95, st.ms_max, st.jank, float(m.get("ram_max", 0.0)), float(m.get("video_max", 0.0)),
		OS.get_model_name()]


func write_report(reason: String) -> String:
	if _written or _frames.is_empty():
		return ""
	_written = true
	last_report = report_text(reason)
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var path: String = "%s/perf_%s_%s_%s.txt" % [dir, stamp, safe(route_id), mode_name()]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(last_report + "\n")
		f.close()
	var line: String = summary_line()
	var sf := FileAccess.open(dir + "/resumo.txt", FileAccess.READ_WRITE if FileAccess.file_exists(dir + "/resumo.txt") else FileAccess.WRITE)
	if sf != null:
		sf.seek_end()
		sf.store_string(line + "\n")
		sf.close()
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(last_report)
	for l in last_report.split("\n"):
		print("PERF_T289 ", l)                     # adb logcat -s godot  (also shows the report)
	print("PERF_T289 arquivo: ", ProjectSettings.globalize_path(path))
	return path


func _mem_of(ph: String) -> Dictionary:
	var n: int = 0
	var o: Dictionary = {"ram": 0.0, "ram_max": 0.0, "video": 0.0, "video_max": 0.0, "tex": 0.0, "draws": 0.0,
		"draws_max": 0, "tris": 0.0, "tris_max": 0.0}
	for s in _samples:
		if String(s.phase) != ph:
			continue
		n += 1
		o.ram += float(s.ram)
		o.ram_max = maxf(o.ram_max, float(s.ram))
		o.video += float(s.video)
		o.video_max = maxf(o.video_max, float(s.video))
		o.tex += float(s.tex)
		o.draws += float(s.draws)
		o.draws_max = maxi(int(o.draws_max), int(s.draws))
		o.tris += float(s.tris)
		o.tris_max = maxf(o.tris_max, float(s.tris))
	if n == 0:
		return {}
	for k in ["ram", "video", "tex", "draws", "tris"]:
		o[k] = float(o[k]) / n
	return o


static func _version() -> String:
	var v: String = String(ProjectSettings.get_setting("application/config/version", ""))
	return v if v != "" else "0.1.0 (APK de teste)"


static func _yn(v: Variant) -> String:
	return "sim" if bool(v) else "nao"


## Text of every report on this device (summary + the last 3 full reports), for the "copy" button in Options.
static func all_reports_text(where: String = DIR) -> String:
	var parts: PackedStringArray = []
	if FileAccess.file_exists(where + "/resumo.txt"):
		parts.append("=== RESUMO (uma linha por corrida) ===\n" + FileAccess.get_file_as_string(where + "/resumo.txt"))
	var files: Array = []
	var d := DirAccess.open(where)
	if d != null:
		for fn in d.get_files():
			if fn.begins_with("perf_") and fn.ends_with(".txt"):
				files.append(fn)
	files.sort()
	for i in range(maxi(0, files.size() - 3), files.size()):
		parts.append(FileAccess.get_file_as_string(where + "/" + String(files[i])))
	return "\n\n".join(parts) if not parts.is_empty() else ""
