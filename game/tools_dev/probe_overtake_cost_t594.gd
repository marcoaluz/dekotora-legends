extends SceneTree
## T-594: what the overtake frame costs, piece by piece, in the real race scene (window). Every second of racing it
## runs ONE piece of what happens when the player passes the rival and prints its CPU time (usec) and the next frames.
## Pieces: fame_up / combo_tick / combo_milestone sounds, the banner, the combo event (meter + sounds + punch), the
## rival's voice line, and the whole "_handle_events" of a real overtake. Throwaway profile. Debug only.
## Uso: godot --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/probe_overtake_cost_t594.gd
##          -- --route=kanto_3_mountain --autoplay --quality=1 --life=off --no-rain --no-intro

var _race_t: float = -1.0
var _step: int = 0
var _next: float = 2.0
var _watch: int = 0                       # frames left to print after a piece
var _label: String = ""
var _steps: Array[String] = ["sfx_fame", "sfx_tick", "sfx_milestone", "banner", "combo", "flash_only", "voice", "voice2",
		"all", "all2", "nothing", "sfx_fame", "banner", "combo", "all3"]


func _initialize() -> void:
	var gs: Node = root.get_node("GameState")
	gs.save_path = "user://test_profile_t594.json"
	gs.new_profile()
	root.get_node("Settings").set("fx_drama", true)
	change_scene_to_file("res://scenes/race/race3d.tscn")


func _process(delta: float) -> bool:
	var s: Node = current_scene
	if s == null or not ("sim" in s) or s.get("sim") == null:
		return false
	var building: bool = s.has_method("is_building") and bool(s.call("is_building"))
	var intro: Variant = s.get("_intro")
	if building or float(s.get("_countdown")) > 0.0 or (intro != null and bool(intro.call("running"))):
		return false
	if _race_t < 0.0:
		_race_t = 0.0
		return false
	_race_t += delta
	var sim: RaceSim = s.get("sim")
	if sim.trucks.size() > 1:
		sim.trucks[1].z = sim.trucks[0].z - 300.0      # keep the rival away (no real overtakes / crashes)
	if _watch > 0:
		_watch -= 1
		print("T594P   %s quadro seguinte %.1f ms" % [_label, delta * 1000.0])
	if _race_t >= _next and _step < _steps.size():
		_next += 1.5
		_label = _steps[_step]
		_step += 1
		var t0: int = Time.get_ticks_usec()
		_run(s, sim, _label)
		print("T594P %s: %d us na chamada (quadro anterior %.1f ms)" % [_label, Time.get_ticks_usec() - t0, delta * 1000.0])
		_watch = 3
	return _step >= _steps.size() and _watch == 0


func _run(s: Node, sim: RaceSim, what: String) -> void:
	var bus: Node = root.get_node("AudioBus")
	var d: Object = s.get("_dopamine")
	match what:
		"sfx_fame":
			bus.play_sfx("fame_up", -8.0)
		"sfx_tick":
			bus.play_sfx("combo_tick", -10.0)
		"sfx_milestone":
			bus.play_sfx("combo_milestone", -4.0)
		"banner":
			s.get("_hud").show_banner(Tr.t("hud.overtake"))
		"combo":
			d.get("pause").t = -1.0
			d.get("pause").set("_since_last", 1e9)
			d.call("on_event", {"type": "combo", "truck": 0, "value": 10, "gain": 5, "why": "boss", "very": true, "tunnel": false})
		"flash_only":
			d.get("pause").set("_since_last", 1e9)
			d.get("pause").t = -1.0
			d.get("pause").trigger()
		"voice", "voice2":
			var v: Object = s.get("_voice")
			var vid: String = String(v.get("director").voices[1])
			if vid == "":
				vid = "chefe_01"
			v.call("say", 1, vid, "passed_1" if what == "voice" else "pass_1", "overtaken")
		"all", "all2", "all3":
			d.get("pause").t = -1.0
			d.get("pause").set("_since_last", 1e9)
			var evs: Array[Dictionary] = [{"type": "overtake", "truck": 0, "over": 1},
					{"type": "combo", "truck": 0, "value": 15, "gain": 5, "why": "boss", "very": true, "tunnel": false}]
			s.call("_handle_events", evs)
		"nothing":
			pass
