extends SceneTree
## T-594: frame times of a real race (window, Compatibility) with forced overtakes of the route rival.
## Every --every=S seconds of racing it puts the rival (truck 1) 25 m ahead of the player in the next lane, slow, so the
## autoplay player (full throttle, straight) passes it: "overtake" + combo "boss" (the old dramatic pause trigger).
## Prints: all-race stats (mean, p50, p95, p99, worst, frames > 33/50 ms), the worst frame around each player overtake
## and the "lost" time (wall seconds minus simulation seconds in the 1.5 s after the overtake: the visible delay).
## Uses a throwaway profile (never the Marco's). Debug only.
## Uso: godot --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/measure_overtake_t594.gd
##          -- --route=kanto_1_coast --autoplay --quality=1 --life=off --no-rain --no-intro [--secs=60] [--every=8]

var _secs: float = 60.0
var _every: float = 8.0
var _scene: Node
var _race_t: float = -1.0                 # wall seconds since the green light
var _next_force: float = 4.0
var _frames: PackedFloat32Array = PackedFloat32Array()
var _ov_prev: int = 0
var _windows: Array[Dictionary] = []      # {"at": frame index, "sim0": sim time, "wall": 0.0, "worst": 0.0}
var _boot_t: float = 0.0
var _hold_until: float = -1.0
var _sync0: Vector2i = Vector2i.ZERO


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--secs="):
			_secs = float(a.substr(7))
		elif a.begins_with("--every="):
			_every = float(a.substr(8))
	var gs: Node = root.get_node("GameState")
	gs.save_path = "user://test_profile_t594.json"
	gs.new_profile()
	var st: Node = root.get_node("Settings")
	if "--drama-off" in OS.get_cmdline_user_args():
		st.set("fx_drama", false)
	else:
		st.set("fx_drama", true)          # the option the Marco has on by default (never saved here)
	change_scene_to_file("res://scenes/race/race3d.tscn")


func _process(delta: float) -> bool:
	_boot_t += delta
	if _boot_t > _secs + 90.0:
		print("T594 tempo esgotado sem terminar a corrida")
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
		_ov_prev = sim.trucks[0].overtakes
		var bus: Node = root.get_node_or_null("AudioBus")
		var vc: Node = bus.get_node_or_null("VoiceCache") if bus != null else null
		_sync0 = Vector2i(int(bus.get("sync_loads")), int(vc.get("sync_loads")) if vc != null else 0)
		print("T594 largou (rota com %d caminhoes)" % sim.trucks.size())
		return false
	_race_t += delta
	_frames.append(delta)
	if delta > 0.0334:
		print("T594 QUADRO_LENTO frame=%d %.0f ms (t=%.2f s, sim %.2f s, z=%d)" % [Engine.get_frames_drawn(), delta * 1000.0,
				_race_t, sim.time, int(sim.trucks[0].z)])
	for w in _windows:
		if float(w["wall"]) < 1.5:
			w["wall"] = float(w["wall"]) + delta
			w["worst"] = maxf(float(w["worst"]), delta)
			if float(w["wall"]) >= 1.5:
				w["sim"] = sim.time - float(w["sim0"])
	var ov: int = sim.trucks[0].overtakes
	if ov > _ov_prev:
		_windows.append({"at": _frames.size(), "sim0": sim.time, "wall": 0.0, "worst": 0.0, "sim": -1.0})
		print("T594 ultrapassagem no quadro %d frame=%d (t=%.1f s, z=%d m, pausas=%d)" % [_frames.size(), Engine.get_frames_drawn(), _race_t,
				int(sim.trucks[0].z), _pauses()])
	_ov_prev = ov
	if sim.trucks.size() > 1:
		var me: TruckSim = sim.trucks[0]
		var rv: TruckSim = sim.trucks[1]
		if _race_t >= _next_force:
			_next_force += _every
			_hold_until = _race_t + 4.0
			rv.z = me.z + 25.0
			rv.x = me.x + (0.5 if me.x <= 0.0 else -0.5)
			_scene.get("_prev")[1] = Vector2(rv.z, rv.x)
			print("T594 rival posto 25 m a frente (frame=%d t=%.1f s, jogador %d km/h)" % [Engine.get_frames_drawn(), _race_t, int(me.speed * 3.6)])
		if _race_t < _hold_until and rv.z > me.z - 5.0:
			rv.speed = minf(rv.speed, maxf(me.speed * 0.5, 2.0))   # keeps it slow until the player is past
	if _race_t >= _secs or sim.is_over():
		_report()
		return true
	return false


func _pauses() -> int:
	var d: Variant = _scene.get("_dopamine")
	return int(d.pause.count) if d != null else -1


func _report() -> void:
	var xs: Array = Array(_frames)
	xs.sort()
	var n: int = xs.size()
	if n == 0:
		print("T594 sem quadros")
		return
	var sum: float = 0.0
	var over33: int = 0
	var over50: int = 0
	for v in xs:
		sum += float(v)
		over33 += 1 if float(v) > 0.0334 else 0
		over50 += 1 if float(v) > 0.050 else 0
	var pct := func(p: float) -> float: return float(xs[clampi(int(ceil(p * n)) - 1, 0, n - 1)]) * 1000.0
	print("T594 RESUMO quadros=%d  medio=%.1f ms (%.0f FPS)  p50=%.1f  p95=%.1f  p99=%.1f  pior=%.1f ms  >33ms=%d  >50ms=%d  pausas=%d" % [
			n, sum / n * 1000.0, n / sum, pct.call(0.50), pct.call(0.95), pct.call(0.99), float(xs[n - 1]) * 1000.0,
			over33, over50, _pauses()])
	var bus: Node = root.get_node_or_null("AudioBus")
	var vc: Node = bus.get_node_or_null("VoiceCache") if bus != null else null
	print("T594 leituras na hora: sons %d (ultimo %s), falas %d (desde a largada: sons +%d, falas +%d)" % [
			int(bus.get("sync_loads")), String(bus.get("last_sync")), int(vc.get("sync_loads")) if vc != null else -1,
			int(bus.get("sync_loads")) - _sync0.x, (int(vc.get("sync_loads")) if vc != null else 0) - _sync0.y])
	var k: int = 0
	for w in _windows:
		k += 1
		var simd: float = float(w["sim"])
		var lost: float = (1.5 - simd) if simd >= 0.0 else -1.0
		print("T594 ULTRAPASSAGEM %d: pior quadro na janela de 1,5 s = %.1f ms; sim andou %.2f s em 1,5 s (atraso visivel %.2f s)" % [
				k, float(w["worst"]) * 1000.0, simd, lost])
