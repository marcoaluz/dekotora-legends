class_name VoiceRace
extends Node
## T-276: voices in a race (presentation glue). Offline it runs the VoiceDirector after each simulation tick;
## online the server does and the lines arrive as "voice" events (s_events). Here: the player's voice button
## (V key / touch button: tap = taunt, hold = wheel), the subtitle, the VoicePlayer (radio when far, echo in the
## tunnel, engine/music ducking), "Falas fortes" off (client-side substitution) and the line of the face-to-face
## opening (deterministic from the race seed, so every online client says the same).

const HOLD_S: float = 0.32               # held longer than this = the wheel opens
const SUB_EXTRA_S: float = 0.6           # subtitle stays a little after the line

var sim: RaceSim
var player: int = 0
var online: bool = false
var voices: Array[String] = []           # voice of each truck
var names: Array[String] = []            # who talks (subtitle)
var seed_value: int = 0
var input: LocalInput
var touch: TouchControls
var tunnel_amount: Callable = func() -> float: return 0.0
var player_z: Callable                   # drawn z of the player (online = predicted)
var director: VoiceDirector              # offline only
var rules: VoiceRules
var vplayer: VoicePlayer
var subtitle: VoiceSubtitle
var wheel: VoiceWheel
var log_lines: Array[Dictionary] = []    # what was said (test scene, tests)
var intro: DuelIntro
var intro_rival: int = -1
var duel_context: String = ""           # T-394: "rematch" | "final" | "" (RivalAppearance.duel_context of the route rival)
var _intro_said: bool = false
var _held: bool = false
var _hold_t: float = 0.0
var _cool_until_ms: int = 0              # online: local copy of the 4 s cooldown (the server enforces it)
var _key_slot: int = -1
var _log_print: bool = "--voice-log" in OS.get_cmdline_user_args()
var _demo_wheel: bool = "--voice-wheel" in OS.get_cmdline_user_args()
var _demo_sub: bool = "--voice-sub-demo" in OS.get_cmdline_user_args()   # T-309 prints: a subtitle always on screen


## Builds the voice system of a race. `hud_layer` = the CanvasLayer of the HUD (2x scale).
static func attach(parent: Node, sim_: RaceSim, player_: int, online_: bool, voices_: Array[String],
		names_: Array[String], seed_: int, hud_layer: CanvasLayer, input_: LocalInput) -> VoiceRace:
	var v := VoiceRace.new()
	v.name = "VoiceRace"
	v.sim = sim_
	v.player = player_
	v.online = online_
	v.voices = voices_
	v.names = names_
	v.seed_value = seed_
	v.input = input_
	v.rules = VoiceRules.current()
	v.process_mode = Node.PROCESS_MODE_PAUSABLE
	parent.add_child(v)
	v.vplayer = VoicePlayer.new()
	if not "--no-warmup" in OS.get_cmdline_user_args():
		v.vplayer.warm(voices_)                        # T-362: falas lidas em segundo plano (sem travar na 1a fala)
	v.vplayer.duck_db = v.rules.duck_db
	v.add_child(v.vplayer)
	if hud_layer != null:
		v.subtitle = VoiceSubtitle.new()
		v.subtitle.mode = int(Settings.voice_subs)
		hud_layer.add_child(v.subtitle)
		v.wheel = VoiceWheel.new()
		hud_layer.add_child(v.wheel)
		for c in hud_layer.get_children():
			if c is TouchControls:
				v.touch = c
				if (c as TouchControls).active:
					v.subtitle.y_frac = VoiceSubtitle.Y_FRAC_TOUCH
	return v


## Offline director (`bots` = truck idx -> BotDriver; `skip_start` = the full opening says the start line).
func start_director(bots: Dictionary, skip_start: bool) -> void:
	director = VoiceDirector.new()
	director.setup(voices, seed_value, Settings.voice_strong, skip_start)
	director.drivers = bots
	director.duel_context = duel_context


## Offline: after each RaceSim.step, with its events. Returns the voice events to append (and hand to on_event).
func after_step(evs: Array[Dictionary]) -> Array[Dictionary]:
	if director == null:
		return []
	return director.step(sim, evs, RaceSim.FIXED_DT)


## A "voice" event (offline from the director, online from the server).
func on_event(e: Dictionary) -> void:
	if String(e.get("type", "")) != "voice":
		return
	var truck: int = int(e["truck"])
	var vid: String = String(e.get("voice", ""))
	var trig: String = String(e.get("trigger", ""))
	var lid: String = VoiceBank.substitute(vid, String(e["line"]), trig, bool(Settings.voice_strong))
	if lid == "":
		VoiceLog.attempt("corrida", names[truck] if truck >= 0 and truck < names.size() else str(truck), vid,
			String(e["line"]), "", false, "pulada: falas_fortes_desligada")
		return
	say(truck, vid, lid, trig)


## Plays + subtitles one line now (also the opening line and the test scene).
func say(truck: int, vid: String, lid: String, trig: String = "") -> void:
	var text: Dictionary = VoiceBank.text(vid, lid)
	var own: bool = truck == player
	var dist: float = 0.0
	if sim != null and truck >= 0 and truck < sim.trucks.size() and player < sim.trucks.size():
		var pz: float = float(player_z.call()) if player_z.is_valid() else sim.trucks[player].z
		dist = absf(sim.trucks[truck].z - pz)
	var place: int = VoicePlayer.place_for(dist, rules.radio_m, float(tunnel_amount.call()), own)
	var played: bool = vplayer.play(vid, lid, place)
	if subtitle != null:
		subtitle.show_line(names[truck] if truck >= 0 and truck < names.size() else "", text, float(text["duration"]) + SUB_EXTRA_S, own)
	log_lines.append({"truck": truck, "voice": vid, "line": lid, "trigger": trig, "audio": played, "place": place})
	if VoiceLog.enabled():                             # T-461: test builds (logcat of the test APK)
		VoiceLog.attempt("abertura" if trig == "duel_start" else "corrida",
			names[truck] if truck >= 0 and truck < names.size() else str(truck), vid, lid, VoiceBank.audio_path(vid, lid),
			played, "gatilho=%s lugar=%d %s" % [trig, place, VoiceLog.bus_state(VoicePlayer._bus(VoicePlayer.BUSES[place]))])
	if _log_print:                                     # --voice-log: one console line per line said
		print("VOZ t=%.1f caminhao=%d voz=%s fala=%s gatilho=%s audio=%s lugar=%d \"%s\"" % [sim.time if sim != null else 0.0,
			truck, vid, lid, trig, str(played), place, String(text["pt"])])


## Player's voice button: "tap" or a VoiceBank.WHEEL slot.
func press(slot: String) -> bool:
	if online:
		var now: int = Time.get_ticks_msec()
		if now < _cool_until_ms:
			return false
		_cool_until_ms = now + int(rules.player_cooldown * 1000.0)
		Net.send_voice(slot)
		return true
	return director != null and director.request_player(player, slot, sim.time)


func cooldown_left() -> float:
	if online:
		return maxf(float(_cool_until_ms - Time.get_ticks_msec()) / 1000.0, 0.0)
	return director.player_ready_in(player, sim.time) if director != null else 0.0


func _process(dt: float) -> void:
	_intro_line()
	if _demo_sub and subtitle != null and not subtitle.showing():
		subtitle.show_line(names[1] if names.size() > 1 else "Rival", VoiceBank.text("anego_f30", "28"), 30.0)
	if _demo_wheel and wheel != null and not wheel.open:       # --voice-wheel: wheel open (screenshots)
		wheel.show_at(VoiceWheel.clamp_center(touch.buttons()["voice"]["center"],
				get_viewport().get_visible_rect().size / 2.0) if touch != null and touch.active else _wheel_center(), _wheel_labels())
		wheel.selected = 0
		return
	if input != null:
		var left: float = cooldown_left()
		var frac: float = clampf(left / rules.player_cooldown, 0.0, 1.0)
		if absf(frac - input.voice_cooldown) > 0.001:
			input.voice_cooldown = frac
			if touch != null:
				touch.queue_redraw()
	var held: bool = Input.is_physical_key_pressed(KEY_V) or (input != null and input.touch_voice)
	if held and not _held:
		_hold_t = 0.0
		_key_slot = -1
	if held:
		_hold_t += dt
		if _hold_t >= HOLD_S and wheel != null and not wheel.open:
			wheel.show_at(_wheel_center(), _wheel_labels())
		if wheel != null and wheel.open:
			if input != null and input.touch_voice:
				wheel.point(input.touch_voice_offset)
			elif _key_slot >= 0:
				wheel.selected = _key_slot
				wheel.queue_redraw()
	elif _held:
		if wheel != null and wheel.open:
			var s: int = wheel.selected
			wheel.close()
			if s >= 0:
				press(VoiceBank.WHEEL[s])
		elif _hold_t < HOLD_S:
			press("tap")
	_held = held


func _unhandled_input(event: InputEvent) -> void:
	if wheel == null or not wheel.open or not (event is InputEventKey) or not event.pressed:
		return
	var k: int = (event as InputEventKey).physical_keycode
	if k >= KEY_1 and k <= KEY_4:
		_key_slot = k - KEY_1
		get_viewport().set_input_as_handled()


func _wheel_center() -> Vector2:
	var hud: Vector2 = get_viewport().get_visible_rect().size / 2.0
	if input != null and input.touch_voice and touch != null:
		var b: Dictionary = touch.buttons()
		return VoiceWheel.clamp_center(b["voice"]["center"], hud)
	return Vector2(hud.x * 0.5, hud.y * 0.42)


func _wheel_labels() -> Array[String]:
	var out: Array[String] = []
	for s in VoiceBank.WHEEL:
		out.append(Tr.t("voice.slot." + s))
	return out


## Full opening: the rival says the start line when the pilot bands come in (same line on every client).
func _intro_line() -> void:
	if _intro_said or intro == null or intro_rival < 0 or intro.band == null or intro.band.phase != "bands":
		return
	_intro_said = true
	if sim != null and intro_rival < sim.trucks.size() and not sim.trucks[intro_rival].is_bot:
		return                                         # two humans face to face: they use their own buttons
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("intro:%d" % seed_value)
	var vid: String = voices[intro_rival] if intro_rival < voices.size() else VoiceBank.PLAYER_DEFAULT
	# T-394: a boss with own lines says his opening for this duel (rematch / last boss / first encounter); T-375: a voice
	# with its boss_intro written says it; else a duel_start line of the bank.
	var lid: String = VoiceBank.opening_line(vid, duel_context, bool(Settings.voice_strong), rng)
	if lid != "":
		say(intro_rival, vid, lid, "duel_start")
