class_name MechanicLines
extends RefCounted
## T-368: what Oyassan says in the garage. Each context (garage opened, tab opened, part installed, paint changed...) has a
## few lines (i18n keys `mechanic.<id>`, pt-BR and en); `pick` goes through them in turn so it never repeats at once.
## Voice: the line `<id>` is spoken by `assets/audio/voices/mechanic/mechanic_<id>.ogg` (made by Marco in ElevenLabs,
## docs/AUDIO_MECANICO.md); without the file the line is only shown and the talk animation lasts as long as the text needs.
## Only visual/audio; nothing in the simulation or network.

const POOLS: Dictionary = {
	"enter": ["enter_1", "enter_2"],
	"tab_model": ["tab_model_1", "tab_model_2"],
	"tab_parts": ["tab_parts_1", "tab_parts_2"],
	"tab_mech": ["tab_mech_1", "tab_mech_2"],
	"tab_repair": ["tab_repair_1", "tab_repair_2"],
	"install": ["install_1", "install_2", "install_3"],
	"paint": ["paint_1", "paint_2"],
	"remove": ["remove_1"],
	"buy": ["buy_1", "buy_2"],
	"chat": ["chat_1", "chat_2", "chat_3", "chat_4"],
	"shop_queue": ["shop_queue_1", "shop_queue_2"],      # T-434: free shop (wait)
	"shop_paid": ["shop_paid_1"],                        # T-434: paid on the spot
	"shop_many": ["shop_many_1"],                        # T-434: many parts at once (crashing too much)
	"tab_perf": ["tab_perf_1", "tab_perf_2"],            # T-600: Oficina com niveis
	"perf_tires": ["perf_tires_1"], "perf_engine": ["perf_engine_1"], "perf_turbo": ["perf_turbo_1"],
	"perf_brakes": ["perf_brakes_1"], "perf_suspension": ["perf_suspension_1"], "perf_chassis": ["perf_chassis_1"],
	"perf_locked": ["perf_locked_1"], "perf_up": ["perf_up_1", "perf_up_2"],
}
## Gesture he does while he says the line (MechanicActor state); "" = just talks.
const GESTURE: Dictionary = {
	"enter": "wave", "install": "agree", "paint": "agree", "remove": "shrug", "buy": "win", "chat": "", "perf_up": "win",
	"perf_locked": "shrug",
}
## Contexts that are about the truck: he looks at it instead of at the camera.
const ABOUT_TRUCK: Array[String] = ["install", "paint", "remove", "buy", "perf_up"]
## Face of the portrait while he speaks (CharacterPortrait expression).
const FACE: Dictionary = {"install": "win", "paint": "win", "buy": "win", "enter": "win"}
const VOICE_DIR: String = "res://assets/audio/voices/mechanic/"
const SECS_PER_CHAR: float = 0.055

static var _turn: Dictionary = {}


static func contexts() -> Array:
	return POOLS.keys()


## Next line of the context (in turn), "" if unknown.
static func pick(ctx: String) -> String:
	var pool: Array = POOLS.get(ctx, []) as Array
	if pool.is_empty():
		return ""
	var i: int = int(_turn.get(ctx, 0)) % pool.size()
	_turn[ctx] = i + 1
	return String(pool[i])


static func reset() -> void:
	_turn.clear()


static func text(id: String) -> String:
	return Tr.t("mechanic." + id)


static func voice_path(id: String) -> String:
	for ext in ["ogg", "mp3", "wav"]:
		var p: String = "%smechanic_%s.%s" % [VOICE_DIR, id, ext]
		if ResourceLoader.exists(p):
			return p
	return ""


## Seconds the line stays on screen / he talks: the voice file's length, else the text's (2.6 .. 9 s).
static func duration(id: String) -> float:
	var vp: String = voice_path(id)
	if vp != "":
		var st: AudioStream = load(vp) as AudioStream
		if st != null:
			return maxf(st.get_length() + 0.4, 1.5)
	return clampf(1.4 + float(text(id).length()) * SECS_PER_CHAR, 2.6, 9.0)


static func face_of(ctx: String) -> String:
	return String(FACE.get(ctx, "talk"))


static func all_ids() -> Array[String]:
	var out: Array[String] = []
	for ctx in POOLS:
		for id in POOLS[ctx]:
			out.append(String(id))
	return out
