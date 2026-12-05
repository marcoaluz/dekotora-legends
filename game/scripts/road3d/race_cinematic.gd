class_name RaceCinematic
extends Node
## T-606 (PROMPT 32 Parte 2; docs/CORRIDA_E_CHEFES.md 6 "Velocidade, impacto, momentos cinematográficos, som e voz"):
## the cinematic moments of the race, switch corrida_cinematica (off = not attached, the race exactly as before).
## ONLY picture and sound, local: it reads the simulation and never writes to it (test_corrida_cinematica_t606 runs the
## same race with and without it and compares bit by bit). Effects and the option that turns each one off:
##   FOV kick +3° for 0.4 s entering the slipstream and at the end of your overtake ........... fx_speed
##   wind up to +5 dB while you are in someone's slipstream (sound) ........................... -
##   short vibration on a tight pass (< 0.9 m) against a TRUCK, yours or his ................. vibração
##   Doppler of the other trucks ±10% (was ±6%) + a whoosh on a tight pass .................. - / fx_drama
##   "slow motion" live = SOUND only: the whole mix slows to 0.8x and comes back in 0.6 s ...... fx_drama
##   countdown travelling: the camera closes in (FOV +6° -> 0) during the count ............... fx_drama
##   tunnel entry: a short darkening, like the eyes adjusting (the exit flash already exists) .. fx_reduce_flash
##   photo-finish: arrival with < 0.3 s between you and a rival: the frame frozen on the result  -
##   lightning lights the nearest rival when he is < 40 m (RainStorm.flash) ................... fx_reduce_flash
##   at most 1 dramatic moment (whoosh + slow sound) every 20 s, never in the second after a hit of yours or during
##   your lane change. Rule F: nothing covers the road, the mirrors or the rival; the camera never changes angle.
## Real slow motion only in the replay (item 9). T-612: the whoosh is its own ElevenLabs sound (pass_whoosh).

const KICK_FOV: float = 3.0
const KICK_S: float = 0.4
const DRAFT_ON: float = 0.25               # TruckSim.draft above this = "in the slipstream" (0..1)
const WIND_DB: float = 5.0
const TIGHT_M: float = 0.9
const M_PER_X: float = StyleCombo.X_TO_M  # x units -> metres (one lane 0.5 = 3.6 m), like the combo and PassKinds
const HAPTIC_TIGHT_MS: float = 22.0
const DOPPLER_MAX: float = 0.10
const WHOOSH := "pass_whoosh"
const WHOOSH_DB: float = -14.0             # T-612: the file is ~17 dB louder than passing_flash
const SLOW_S: float = 0.6
const SLOW_SCALE: float = 0.8
const DRAMA_GAP_S: float = 20.0
const HIT_QUIET_S: float = 1.0
const LANE_CHANGE_VEL: float = 0.35        # |TruckSim.lateral ratio| above this = changing lane
const COUNT_FOV: float = 6.0
const COUNT_S: float = 3.0
const TUNNEL_SHADE: float = 0.3
const TUNNEL_SHADE_S: float = 0.35
const LIGHT_M: float = 40.0
const PHOTO_GAP_S: float = 0.3

var sim: RaceSim
var player: int = 0
var audio: Node                            # RaceAudio (extra_wind_db)
var storm: Node                            # RainStorm or null (flash 0..1)
var tunnel: Node                           # Tunnel3D or null (amount 0..1)
var trucks: Array = []                     # the scene's TruckNodes (lightning light)
var quiet: bool = false                    # tests: no sounds, no vibration
var photo: ImageTexture = null             # photo-finish frame
var photo_gap: float = -1.0
var dramas: int = 0                        # dramatic moments so far (tests)
var kicks: int = 0
var _fx_speed: bool = true
var _fx_drama: bool = true
var _reduce_flash: bool = false
var _clock: float = 0.0
var _kick_t: float = 1e9
var _was_draft: bool = false
var _last_drama: float = -1e9
var _last_hit: float = -1e9
var _slow_t: float = -1.0
var _tunnel_prev: float = 0.0
var _shade: ColorRect
var _light: OmniLight3D
var _photo_wanted: bool = false


## Null when the switch is off (nothing attached, nothing changes).
static func attach(scene: Node, sim_: RaceSim, player_: int, hud_layer: CanvasLayer) -> RaceCinematic:
	if not EconomyFlags.is_on("corrida_cinematica"):
		return null
	var c := RaceCinematic.new()
	c.name = "RaceCinematic"
	c.sim = sim_
	c.player = player_
	c._fx_speed = bool(Settings.get("fx_speed"))
	c._fx_drama = bool(Settings.get("fx_drama"))
	c._reduce_flash = bool(Settings.get("fx_reduce_flash"))
	if hud_layer != null and not c._reduce_flash:
		c._shade = ColorRect.new()
		c._shade.name = "TunnelShade"
		c._shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c._shade.color = Color(0, 0, 0, 0)
		c._shade.visible = false
		c._shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hud_layer.add_child(c._shade)
		hud_layer.move_child(c._shade, 0)             # under the HUD
	DieselMix.doppler_max = DOPPLER_MAX
	scene.add_child(c)
	return c


func _exit_tree() -> void:
	DieselMix.doppler_max = DieselMix.DOPPLER_MAX
	AudioServer.playback_speed_scale = 1.0


## Degrees to ADD to the camera FOV now (kick + countdown travelling). `countdown` = seconds left (0 = racing).
func fov_offset(countdown: float) -> float:
	var k: float = 0.0
	if _fx_speed and _kick_t < KICK_S:
		k += KICK_FOV * (1.0 - _kick_t / KICK_S)
	if _fx_drama and countdown > 0.0:
		k += COUNT_FOV * clampf(countdown / COUNT_S, 0.0, 1.0)
	return k


## Every event of the race (offline: after each tick; online: from the server).
func on_event(e: Dictionary) -> void:
	match String(e.get("type", "")):
		"overtake":
			var a: int = int(e["truck"])
			var b: int = int(e["over"])
			if a != player and b != player:
				return
			if a == player:
				_kick()                               # end of your overtake
			if b < 0 or b >= sim.trucks.size() or a >= sim.trucks.size():
				return
			if clearance_m(sim.trucks[a], sim.trucks[b]) < TIGHT_M:
				if not quiet:
					Haptics.pulse(HAPTIC_TIGHT_MS)
				_drama()
		"truck":
			if int(e.get("a", -1)) == player or int(e.get("b", -1)) == player:
				_last_hit = _clock
		"traffic":
			if int(e.get("truck", -1)) == player:
				_last_hit = _clock
		"finish":
			_check_photo(int(e["truck"]))
		"combo":
			if int(e.get("truck", -1)) == player and (bool(e.get("very", false)) or String(e.get("why", "")) == "boss"):
				_drama()


## Side clearance between two trucks (m): centre distance minus one truck width (TruckSim.WIDTH_X), in metres.
static func clearance_m(a: TruckSim, b: TruckSim) -> float:
	return (absf(a.x - b.x) - TruckSim.WIDTH_X) * M_PER_X


## Once per frame (real time).
func update(dt: float) -> void:
	_clock += dt
	_kick_t += dt
	var me: TruckSim = sim.trucks[player]
	var in_draft: bool = me.draft >= DRAFT_ON
	if in_draft and not _was_draft:
		_kick()
	_was_draft = me.draft >= DRAFT_ON * 0.6        # small hysteresis: no kick twice at the edge
	if audio != null:
		audio.set("extra_wind_db", WIND_DB * clampf(me.draft, 0.0, 1.0))
	_update_slow(dt)
	_update_tunnel(dt)
	_update_light()
	if _photo_wanted:
		_photo_wanted = false
		_grab_photo()


func _kick() -> void:
	_kick_t = 0.0
	kicks += 1


## A dramatic moment (whoosh + slow sound), within the limit.
func _drama() -> void:
	if not _fx_drama or _clock - _last_drama < DRAMA_GAP_S or _clock - _last_hit < HIT_QUIET_S:
		return
	if absf(sim.trucks[player].lean()) > LANE_CHANGE_VEL:
		return
	_last_drama = _clock
	dramas += 1
	_slow_t = 0.0
	if not quiet and is_inside_tree():
		var bus: Node = get_tree().root.get_node_or_null("AudioBus")
		if bus != null:
			bus.play_sfx(WHOOSH, WHOOSH_DB)


func _update_slow(dt: float) -> void:
	if _slow_t < 0.0:
		return
	_slow_t += dt
	var u: float = clampf(_slow_t / SLOW_S, 0.0, 1.0)
	AudioServer.playback_speed_scale = lerpf(SLOW_SCALE, 1.0, u * u) if not quiet else 1.0
	if u >= 1.0:
		_slow_t = -1.0
		AudioServer.playback_speed_scale = 1.0


func _update_tunnel(dt: float) -> void:
	if _shade == null:
		return
	var amt: float = float(tunnel.get("amount")) if tunnel != null else 0.0
	if amt > 0.02 and _tunnel_prev <= 0.02:
		_shade.color.a = TUNNEL_SHADE
	_tunnel_prev = amt
	_shade.color.a = maxf(_shade.color.a - TUNNEL_SHADE / TUNNEL_SHADE_S * dt, 0.0)
	_shade.visible = _shade.color.a > 0.002


func _update_light() -> void:
	if storm == null or _reduce_flash:
		return
	var f: float = float(storm.get("flash"))
	var k: int = _nearest_rival()
	if f <= 0.01 or k < 0 or k >= trucks.size() or not is_instance_valid(trucks[k]):
		if _light != null:
			_light.visible = false
		return
	if _light == null:
		_light = OmniLight3D.new()
		_light.name = "LightningOnRival"
		_light.light_color = Color(0.82, 0.88, 1.0)
		_light.omni_range = 16.0
		_light.shadow_enabled = false
		get_parent().add_child(_light)
	_light.visible = true
	_light.light_energy = 6.0 * f
	_light.global_position = (trucks[k] as Node3D).global_position + Vector3(0.0, 6.0, 0.0)


## The closest other truck within LIGHT_M (-1 = none).
func _nearest_rival() -> int:
	var me: TruckSim = sim.trucks[player]
	var best: int = -1
	var best_d: float = LIGHT_M
	for k in sim.trucks.size():
		if k == player:
			continue
		var d: float = absf(sim.trucks[k].z - me.z)
		if d < best_d:
			best_d = d
			best = k
	return best


func _check_photo(who: int) -> void:
	if photo_gap >= 0.0:
		return
	var me: TruckSim = sim.trucks[player]
	if me.finish_time < 0.0:
		return
	for k in sim.trucks.size():
		if k == player or (who != player and k != who):
			continue
		var o: TruckSim = sim.trucks[k]
		var gap: float = absf(o.finish_time - me.finish_time) if o.finish_time >= 0.0 \
				else (sim.finish_z - o.z) / maxf(o.speed, 1.0)
		if gap < PHOTO_GAP_S:
			photo_gap = gap
			_photo_wanted = true
			return


func _grab_photo() -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		photo = ImageTexture.new()              # headless: no picture, but the result still shows the frame
		return
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img != null and not img.is_empty():
		img.resize(maxi(img.get_width() / 3, 1), maxi(img.get_height() / 3, 1), Image.INTERPOLATE_BILINEAR)
		photo = ImageTexture.create_from_image(img)


## Result screen: the frozen frame of the photo-finish in the top left corner (nothing when there was none).
func add_photo(layer: CanvasLayer) -> Control:
	if photo_gap < 0.0 or photo == null:
		return null
	var box := PanelContainer.new()
	box.name = "PhotoFinish"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = Vector2(16, 16)
	var v := VBoxContainer.new()
	box.add_child(v)
	v.add_child(UiTheme.label(Tr.t("race.photo_finish", [snappedf(photo_gap, 0.01)]), 14, UiTheme.GOLD))
	if photo.get_width() > 0:
		var tr := TextureRect.new()
		tr.texture = photo
		tr.custom_minimum_size = Vector2(320, 180)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		v.add_child(tr)
	layer.add_child(box)
	return box
