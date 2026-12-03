extends SceneTree
## T-601 (PROMPT 32, Parte 1): frame times of the REAL race scene (window, like the phone: Compatibility) with 12 opponents
## (tools_dev/race12_t601.tscn) or the normal field (--opponents=3 = quick race). Collects, per frame and without printing
## during the race (a print flushes and makes its own spike, T-594): the frame time, the process time (simulation tick +
## presentation scripts), the render time on the CPU and the GPU (RenderingServer measure), draw calls and, at the end,
## memory (static, video) and node count. "Effects" = run it twice, with and without --opt=fx_*=false (the difference).
## Uses a throwaway profile (never the Marco's). Debug only.
## Usage: godot --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/measure_frame12_t601.gd
##          -- --route=kanto_2_viaduct --autoplay --quality=1 --life=off --no-rain --no-intro [--secs=60] [--opponents=12]
##          [--tag=NAME] [--out=ABS.csv]

var _secs: float = 60.0
var _scene: Node
var _race_t: float = -1.0
var _boot_t: float = 0.0
var _frame: PackedFloat32Array = PackedFloat32Array()
var _proc: PackedFloat32Array = PackedFloat32Array()
var _phys: PackedFloat32Array = PackedFloat32Array()
var _last_us: int = 0
var _rcpu: PackedFloat32Array = PackedFloat32Array()
var _rgpu: PackedFloat32Array = PackedFloat32Array()
var _calls: PackedFloat32Array = PackedFloat32Array()
var _tag: String = "?"
var _out: String = ""
var _vp: RID


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--secs="):
			_secs = float(a.substr(7))
		elif a.begins_with("--tag="):
			_tag = a.substr(6)
		elif a.begins_with("--out="):
			_out = a.substr(6)
	var gs: Node = root.get_node("GameState")
	gs.save_path = "user://test_profile_t601.json"
	gs.new_profile()
	gs.set("pending_quick", true)
	_vp = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	change_scene_to_file("res://tools_dev/race12_t601.tscn")


func _process(delta: float) -> bool:
	_boot_t += delta
	if _boot_t > _secs + 120.0:
		print("T601_QUADRO tempo esgotado")
		return true
	_scene = current_scene
	if _scene == null or not ("sim" in _scene) or _scene.get("sim") == null:
		return false
	var sim: RaceSim = _scene.get("sim")
	var cd: float = float(_scene.get("_countdown"))
	var intro: Variant = _scene.get("_intro")
	var building: bool = _scene.has_method("is_building") and bool(_scene.call("is_building"))
	if building or cd > 0.0 or (intro != null and bool(intro.call("running"))):
		return false
	if _race_t < 0.0:
		_race_t = 0.0
		return false
	_race_t += delta
	if _race_t < 2.0:                         # skip the first 2 s after the green light (warm-up)
		return false
	var now: int = Time.get_ticks_usec()          # real wall time (delta is smoothed by the engine)
	if _last_us == 0:
		_last_us = now
		return false
	_frame.append(float(now - _last_us) / 1000.0)
	_last_us = now
	_phys.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	_proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	_rcpu.append(RenderingServer.viewport_get_measured_render_time_cpu(_vp) + RenderingServer.get_frame_setup_time_cpu())
	_rgpu.append(RenderingServer.viewport_get_measured_render_time_gpu(_vp))
	_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if _race_t >= _secs + 2.0 or sim.is_over():
		_report(sim)
		return true
	return false


func _stats(xs: PackedFloat32Array) -> Array:
	var a: Array = Array(xs)
	a.sort()
	var n: int = a.size()
	var s: float = 0.0
	for v in a:
		s += float(v)
	var p := func(q: float) -> float: return float(a[clampi(int(ceil(q * n)) - 1, 0, n - 1)])
	return [s / maxf(n, 1), p.call(0.5), p.call(0.95), p.call(0.99), float(a[n - 1])]


func _report(sim: RaceSim) -> void:
	var n: int = _frame.size()
	if n == 0:
		print("T601_QUADRO sem quadros")
		return
	var over33: int = 0
	var over50: int = 0
	for v in _frame:
		over33 += 1 if v > 33.4 else 0
		over50 += 1 if v > 50.0 else 0
	var f: Array = _stats(_frame)
	var pr: Array = _stats(_proc)
	var rc: Array = _stats(_rcpu)
	var rg: Array = _stats(_rgpu)
	var dc: Array = _stats(_calls)
	var ph: Array = _stats(_phys)
	var mem_static: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var mem_video: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	var nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var line: String = "%s,%d,%d,%.1f,%.1f,%.1f,%.1f,%.1f,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.0f,%.0f,%.0f,%.0f,%d,%.2f,%.2f" % [
		_tag, sim.trucks.size() - 1, n, f[0], f[1], f[2], f[3], f[4], over33, over50, pr[0], pr[3], rc[0], rc[3], rg[0], rg[3],
		pr[4], rc[4], dc[0], dc[4], mem_static, mem_video, nodes, ph[0], ph[3]]
	print("T601_QUADRO tag,adversarios,quadros,medio_ms,p50,p95,p99,pior,acima33,acima50,process_medio,process_p99,render_cpu_medio,render_cpu_p99,render_gpu_medio,render_gpu_p99,process_pior,render_cpu_pior,draw_calls_medio,draw_calls_max,mem_estatica_mb,mem_video_mb,nos,physics_medio,physics_p99")
	print("T601_QUADRO " + line)
	if _out != "":
		var exists: bool = FileAccess.file_exists(_out)
		var fa: FileAccess = FileAccess.open(_out, FileAccess.READ_WRITE if exists else FileAccess.WRITE)
		if exists:
			fa.seek_end()
		else:
			fa.store_line("tag,adversarios,quadros,medio_ms,p50,p95,p99,pior,acima33,acima50,process_medio,process_p99,render_cpu_medio,render_cpu_p99,render_gpu_medio,render_gpu_p99,process_pior,render_cpu_pior,draw_calls_medio,draw_calls_max,mem_estatica_mb,mem_video_mb,nos,physics_medio,physics_p99")
		fa.store_line(line)
		fa.close()
