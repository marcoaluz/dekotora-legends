extends Control
## T-410: stand-alone race HUD over a plain road backdrop, for the cost measurement (draw calls, time per frame) and
## for close-up prints of banners / countdown that are hard to catch in a real race. Needs a window:
##   godot --path game --resolution 1920x1080 res://tools_dev/hud_probe_t410.tscn -- --quality=0|1|2 --state=race|count|go|finish|damage
##        [--night] [--touch] [--frames=300] [--out=ABS.png] [--measure] [--long]
## `--measure` prints "HUD_T410 state=.. q=.. draws=.. cpu_ms=.. frame_ms=..". `--long` = longest pt-BR strings.

var _state: String = "race"
var _touch: bool = false
var _night: bool = false
var _frames: int = 300
var _out: String = ""
var _measure: bool = false
var _long: bool = false
var _only: String = ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--state="):
			_state = a.substr(8)
		elif a == "--touch":
			_touch = true
		elif a == "--night":
			_night = true
		elif a.begins_with("--frames="):
			_frames = int(a.substr(9))
		elif a.begins_with("--out="):
			_out = a.substr(6)
		elif a == "--measure":
			_measure = true
		elif a == "--long":
			_long = true
		elif a.begins_with("--only="):
			_only = a.substr(7)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#3a3d4a") if not _night else Color("#10121c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var road := Control.new()
	road.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	road.draw.connect(func() -> void:
		var s: Vector2 = road.size
		for k in 3:
			var x: float = s.x * (0.3 + 0.2 * k)
			road.draw_line(Vector2(s.x * 0.5 + (x - s.x * 0.5) * 0.15, s.y * 0.45), Vector2(x + (x - s.x * 0.5) * 0.9, s.y), Color(1, 1, 1, 0.8), 6.0))
	add_child(road)
	road.queue_redraw()
	var layer := CanvasLayer.new()
	add_child(layer)
	var sim: RaceSim = _make_sim()
	var hud := RaceHud.new()
	layer.add_child(hud)
	hud.bind(sim, 0)
	hud.touch_layout = _touch
	hud.amber = 1.0 if _night else 0.0
	hud.headlights = _night
	hud.rival_idx = 1
	layer.scale = Vector2(2, 2) if not _touch else Vector2(2.222, 2.222)
	match _state:
		"count":
			hud.countdown = 2.4
		"go":
			hud.show_banner(Tr.t("hud.go"), 30.0)
		"finish":
			hud.show_banner(Tr.t("hud.finish", [1]), 30.0)
		"overtake":
			hud.show_banner(Tr.t("hud.overtake"), 30.0)
		"timeout":
			hud.show_banner(Tr.t("hud.timeout"), 30.0)
		"cargo":
			hud.countdown = 2.4
			hud.cargo_notice = ["Carga frágil: 12 t", "Peso 12.000 kg", "Frágil: bata e perca tempo"]
		"damage":
			HudDemo.damage(sim.trucks[0])
			hud.segments.pin(0)
	if _only != "":                                   # cost per piece: show only this child ("none" = only the backdrop)
		for ch in [hud.gauge, hud.strip, hud.segments, hud.clocks, hud.radar, hud.combo]:
			(ch as CanvasItem).visible = false
		var pick: Variant = {"gauge": hud.gauge, "strip": hud.strip, "segments": hud.segments, "clocks": hud.clocks, "radar": hud.radar}.get(_only)
		if pick != null:
			(pick as CanvasItem).visible = true
		if _only != "self":
			hud.sim = null
	await get_tree().process_frame
	await get_tree().process_frame
	var warm: int = 150
	for i in warm:
		hud._process(1.0 / 60.0)
		await get_tree().process_frame
	if _out != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(_out)
		print("SHOT_T410 ", _out)
	if _measure:
		var vp: RID = get_viewport().get_viewport_rid()
		var draws: int = 0
		var cpu: float = 0.0
		var rcpu: float = 0.0
		var rgpu: float = 0.0
		RenderingServer.viewport_set_measure_render_time(vp, true)
		await RenderingServer.frame_post_draw
		var t0: int = Time.get_ticks_usec()
		for i in _frames:
			var c0: int = Time.get_ticks_usec()
			hud._process(1.0 / 60.0)
			cpu += float(Time.get_ticks_usec() - c0)
			await RenderingServer.frame_post_draw
			draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			rcpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
			rgpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		var total: float = float(Time.get_ticks_usec() - t0) / 1000.0
		print("HUD_T410 state=%s q=%d touch=%s night=%s draws=%d process_ms=%.3f render_cpu_ms=%.3f render_gpu_ms=%.3f frame_ms=%.3f" % [_state, Settings.quality, _touch, _night, draws, cpu / 1000.0 / _frames, rcpu / _frames, rgpu / _frames, total / _frames])
	get_tree().quit()


func _make_sim() -> RaceSim:
	var tr := Track.new()
	tr.add_section(6000.0, 0.0)
	var sim := RaceSim.new(tr)
	sim.add_truck(500.0, Lanes.X[Lanes.CENTER])
	sim.add_truck(560.0, Lanes.X[Lanes.CENTER] + 3.0)
	sim.finish_z = 5000.0
	sim.deadline = 245.0
	sim.trucks[0].speed = 26.0
	sim.trucks[0].gear = 5
	sim.trucks[0].rpm = 2000.0
	return sim
