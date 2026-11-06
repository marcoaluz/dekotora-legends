class_name RaceDopamine
extends Node
## T-308 etapa 2: glue of the "during the race" rewards in the race scene (kept out of race_scene_3d.gd):
##  - A1 combo: offline runs StyleCombo after each tick (online the server does and sends the events); the HUD
##    ComboMeter shows it; small wooden clack per gain (pitch rises with the chain), gong at x5, x10...
##  - A3 dramatic pause (DramaticPause): passing the route rival/boss or a very close pass; time scale offline only,
##    camera punch + soft white edge everywhere (respects "Reduzir clarões");
##  - A4 haptics: short pulse on a close pass / overtaking a truck, longer on a milestone, a tick on the horn.
## The simulation is never touched: StyleCombo only reads it, the pause only delays when the next ticks run.

const SFX_TICK := "combo_tick"
const SFX_MILESTONE := "combo_milestone"
const HAPTIC_CLOSE_MS: float = 22.0
const HAPTIC_OVERTAKE_MS: float = 28.0
const HAPTIC_MILESTONE_MS: float = 70.0
const HAPTIC_PAUSE_MS: float = 45.0
const HAPTIC_HORN_MS: float = 14.0
const FLASH_ALPHA: float = 0.16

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
	if hud_layer != null:
		d.flash = ColorRect.new()
		d.flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d.flash.color = Color(1, 1, 1, 0)
		d.flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		d.flash.material = _edge_material()
		hud_layer.add_child(d.flash)
	for a in OS.get_cmdline_user_args():
		if a == "--no-drama":                    # depuracao: sem pausa dramatica
			d.pause.enabled = false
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
			_sfx(SFX_TICK, -10.0 + minf(float(e["value"]) * 0.15, 4.0), 0.9 + minf(float(e["value"]) * 0.02, 0.5))
			if m > 0:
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


## Real frame time -> simulation time scale (offline; online always 1). Also drives the flash.
func time_scale(delta: float) -> float:
	var s: float = pause.advance(delta)
	_update_flash()
	return s


## Degrees to take off the camera FOV now (punch).
func fov_punch() -> float:
	return pause.strength() * DramaticPause.PUNCH_FOV


func _update_flash() -> void:
	if flash == null:
		return
	var reduce: bool = bool(Settings.get("fx_reduce_flash"))
	flash.color.a = 0.0 if reduce else pause.strength() * FLASH_ALPHA
	flash.visible = flash.color.a > 0.002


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
