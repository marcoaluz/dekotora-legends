class_name RaceDopamine
extends Node
## T-308 etapa 2: glue of the "during the race" rewards in the race scene (kept out of race_scene_3d.gd):
##  - A1 combo: offline runs StyleCombo after each tick (online the server does and sends the events); the HUD
##    ComboMeter shows it; small wooden clack per gain (pitch rises with the chain), gong at x5, x10...
##  - A3 dramatic pause (DramaticPause): passing the route rival/boss or a very close pass: camera punch + soft white
##    edge (respects "Reduzir clarões"). T-594: no freeze / slow motion any more (the race never waits);
##  - A4 haptics: short pulse on a close pass / overtaking a truck, longer on a milestone, a tick on the horn.
## The simulation is never touched: StyleCombo only reads it, the punch is camera only.
## T-321: attached by RaceScene3D (offline and online). Options: Settings.combo_hud (meter + its sounds; the chain and
## the bonus still count), Settings.fx_drama (pause), Settings.haptics (Haptics; the PC ignores vibration),
## Settings.fx_reduce_flash (no white edge), Settings.fx_reduce_shake (smaller camera punch). Low quality: no edge
## flash (a full-screen shader pass). Prints: --combo-demo=N holds "xN" on the HUD.

const SFX_TICK := "combo_tick"
const SFX_MILESTONE := "combo_milestone"
const HAPTIC_CLOSE_MS: float = 22.0
const HAPTIC_OVERTAKE_MS: float = 28.0
const HAPTIC_MILESTONE_MS: float = 70.0
const HAPTIC_PAUSE_MS: float = 45.0
const HAPTIC_HORN_MS: float = 14.0
const FLASH_ALPHA: float = 0.16
const REDUCED_PUNCH: float = 0.4          # "Reduzir tremor": camera punch x this

var sim: RaceSim
var player: int = 0
var online: bool = false
var combo: StyleCombo                    # offline only (online: the server's)
var pause := DramaticPause.new()
var meter: ComboMeter
var quiet: bool = false                  # tests
var flash: ColorRect
var best_seen: int = 0                   # best chain seen on this client (HUD; online the pay uses the server's)
var _prev_horn: bool = false
var demo_value: int = 0                  # --combo-demo=N (prints)
var _punch_k: float = 1.0
var _reduce_flash: bool = false
var _flash_warm: int = 3                 # T-594: frames the edge flash is drawn transparent (shader warm-up)


static func attach(scene: Node, sim_: RaceSim, player_: int, online_: bool, hud: RaceHud, hud_layer: CanvasLayer,
		tunnels: Array[Vector2], boss: int) -> RaceDopamine:
	var d := RaceDopamine.new()
	d.name = "RaceDopamine"
	d.sim = sim_
	d.player = player_
	d.online = online_
	d.pause.online = online_
	if not online_:
		d.combo = StyleCombo.new()
		d.combo.setup(sim_.trucks.size(), tunnels, boss)
	if hud != null:
		d.meter = hud.combo
	d.pause.enabled = bool(Settings.get("fx_drama"))
	d._punch_k = REDUCED_PUNCH if bool(Settings.get("fx_reduce_shake")) else 1.0
	d._reduce_flash = bool(Settings.get("fx_reduce_flash"))
	if hud_layer != null and int(Settings.get("quality")) >= 1:
		d.flash = ColorRect.new()
		d.flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d.flash.color = Color(1, 1, 1, 0)
		d.flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		d.flash.material = _edge_material()
		hud_layer.add_child(d.flash)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--combo-demo="):       # prints: o HUD mostra xN parado (com o brilho do marco)
			d.demo_value = int(a.substr(13))
	scene.add_child(d)
	return d


## White only at the screen edges (a camera "flash" that does not hide the road).
static func _edge_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 d = abs(UV - 0.5) * 2.0;\n\tfloat e = smoothstep(0.55, 1.0, max(d.x, d.y * 0.9));\n\tCOLOR = vec4(1.0, 0.97, 0.9, COLOR.a * e);\n}\n"
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Offline, after RaceSim.step + drain_events: the combo events of this tick (they go through _handle_events too).
func after_step(evs: Array[Dictionary]) -> Array[Dictionary]:
	if combo == null:
		return []
	return combo.step(sim, evs, RaceSim.FIXED_DT)


## Every event of the race (offline and from the server).
func on_event(e: Dictionary) -> void:
	match String(e.get("type", "")):
		"combo":
			if int(e["truck"]) != player:
				return
			best_seen = maxi(best_seen, int(e["value"]))
			var m: int = meter.on_combo(e) if meter != null else StyleCombo.milestone(int(e["value"]) - int(e["gain"]), int(e["value"]))
			var why: String = String(e.get("why", ""))
			var shown: bool = meter != null and meter.visible
			if shown:
				_sfx(SFX_TICK, -10.0 + minf(float(e["value"]) * 0.15, 4.0), 0.9 + minf(float(e["value"]) * 0.02, 0.5))
			if m > 0:
				if shown:
					_sfx(SFX_MILESTONE, -4.0)
				Haptics.pulse(HAPTIC_MILESTONE_MS)
			elif why == "close":
				Haptics.pulse(HAPTIC_CLOSE_MS)
			if bool(e.get("very", false)) or why == "boss":
				if pause.trigger():
					Haptics.pulse(HAPTIC_PAUSE_MS)
		"combo_break":
			if int(e["truck"]) == player and meter != null:
				meter.on_break(e)
		"overtake":
			if int(e["truck"]) == player:
				Haptics.pulse(HAPTIC_OVERTAKE_MS)


## Horn edge of the player (A4): a light tick on the phone.
func horn(on: bool) -> void:
	if on and not _prev_horn:
		Haptics.pulse(HAPTIC_HORN_MS)
	_prev_horn = on


## Once per frame (offline and online): the camera punch / flash timeline. T-594: it never scales the race time.
func update(delta: float) -> void:
	pause.advance(delta)
	_update_flash()
	if demo_value > 0 and meter != null and not meter.demo_hold:
		meter.hold_demo(demo_value)


## Degrees to take off the camera FOV now (punch).
func fov_punch() -> float:
	return pause.strength() * DramaticPause.PUNCH_FOV * _punch_k


func _update_flash() -> void:
	if flash == null:
		return
	flash.color.a = 0.0 if _reduce_flash else pause.strength() * FLASH_ALPHA
	flash.visible = flash.color.a > 0.002 or _flash_warm > 0
	if _flash_warm > 0:                      # T-594: drawn (transparent) in the first frames so its shader compiles
		_flash_warm -= 1                     # during the countdown, not on the frame of the first pass (phone hitch)


## Offline: the best chain goes into the result (style bonus on a win). Online the server already did it.
func apply_result(res: Dictionary) -> void:
	if combo != null:
		StyleCombo.apply_to_result(res, combo.best_of(player))


func _sfx(name_: String, db: float, pitch: float = 1.0) -> void:
	if quiet or not is_inside_tree():
		return
	var bus: Node = get_tree().root.get_node_or_null("AudioBus")
	if bus != null:
		bus.play_sfx(name_, db, pitch)
