class_name EngineSounds
extends RefCounted
## Which sound files a truck uses (T-173). Pure functions: no nodes, no playback (tests and server can call them).
## A "spec" is a Dictionary consumed by EngineAudio.setup_spec():
##   set      : prefix of the engine loops ("i6_std", "v8", "exh_stack"...)
##   bands    : loop suffixes present for that prefix (["idle","low","mid","high"] or ["idle","mid","high"])
##   pitch    : extra pitch multiplier (engine character when an exhaust profile replaces the engine loops)
##   turbo    : turbo whine loop ("" = no turbo layer); turbo_pitch / turbo_db tweak single vs twin
##   blowoffs : "pssh" one-shots, alternated
##   straight : true = add exhaust_straight_layer (old behaviour, only when the profile files are missing)
##   gains    : {layer name: extra dB} to even out loud/quiet generated files
## Exhaust -> profile comes from ExhaustDef.sound_profile (data/engines/exh_*.tres); "" = the engine's own loops.
## T-347: synthesized diesel specs carry "exh_fx" (ExhaustSound.for_ids: the mechanical exhaust + the visible exhaust part
## of slot exhaust_stacks, data/audio/exhsnd_*.tres) and "outlet" (that part id, "" = none). The descriptor already lists
## the parts, so the other players hear it too (no protocol change).
## T-501: + the cab (CabSound, data/audio/cabsnd_<cab>.tres): merged into "exh_fx" (EQ, muffler, rasp, levels) and its
## per-frame numbers in "cab_fx" (pitch by rpm, on/off balance, sub rumble); "cab" = the cab id ("" = fallback, as before).
## The descriptor already carries "cab" and "body" (no protocol change).
## T-505: + "cab_loops" (the cab's own recreated loop set, "" = none) and the lighter "exh_fx_own" / "cab_fx_own" that
## EngineAudio uses instead of "exh_fx" / "cab_fx" when those loops really play.
## T-506: the profile is no longer the cab's: it is the ENGINE SOUND BOUGHT for that truck (descriptor "engine_sound",
## CabSound.sound_of; "" = the standard sound for everyone). Its own loops play on any engine voice; the level follows
## the voice the loops were matched to (CabSoundDef.loops_voice), not the truck's.

const ENGINE_SETS: Dictionary = {"eng_i6_std": "i6_std", "eng_i6_tuned": "i6_tuned", "eng_v8": "v8"}
## Engine character on top of an exhaust profile (the profile replaces the engine loops).
const ENGINE_PITCH: Dictionary = {"eng_i6_std": 1.0, "eng_i6_tuned": 1.06, "eng_v8": 0.9}
const BANDS_4: Array[String] = ["idle", "low", "mid", "high"]
const BANDS_3: Array[String] = ["idle", "mid", "high"]
## Profiles generated in T-173 (3 loops each + turbo whine + blow-off). Order = garage / test tool order.
const PROFILES: Array[String] = ["exh_rasp", "exh_stack", "exh_pop"]
## Measured loudness of the generated files (docs/AUDIO_ELEVENLABS.md). T-178 files (RMS dBFS): exh_pop idle/mid/high
## -21.8/-17.6/-22.3 and exh_stack ~-16, quieter than the T-173 ones; these gains bring them back to the old level.
const LAYER_GAIN_DB: Dictionary = {"exh_pop_idle": 3.0, "exh_pop_mid": 2.0, "exh_pop_high": 5.0,
	"exh_stack_idle": 1.5, "exh_stack_mid": 1.5, "exh_stack_high": 1.5}
const EXHAUST_IDS: Array[String] = ["exh_std", "exh_straight", "exh_stack", "exh_chrome_cut"]
const TURBO_IDS: Array[String] = ["turbo_none", "turbo_single", "turbo_twin"]
const ENGINE_IDS: Array[String] = ["eng_i6_std", "eng_i6_tuned", "eng_v8"]
const AUDIO_ROOT: String = "res://assets/audio/engines/"
## T-197: synthesized diesel loops (tools/synth_truck_audio.py, DieselMix). Voice per engine; light bodies (Canter)
## use the 4-cylinder voice. Missing files or `--engine-sound=old` = the ElevenLabs loops above (legacy spec).
const SYN_VOICE: Dictionary = {"eng_i6_std": "i6", "eng_i6_tuned": "i6t", "eng_v8": "v8"}
const LIGHT_BODIES: Array[String] = ["canter"]
## Exhaust in the synthesized mode: open-pipe rasp layer (dB; -80 = none), overrun pops, overall gain.
## T-347: the numbers now come from data/audio/exhsnd_*.tres (same values); this table is only the fallback when the
## profile file is missing.
## T-298 (Marco's favourites, docs/audio_t298/analise.txt): the stock exhaust gets a little open rasp under load (the
## favourite 6 cyl. runs had it: chrome cut -4 dB, stacks -6 dB; the plain stock one, without it, was rejected 3 times),
## only on the player's truck (`open_near_only`: rivals far away would not hear it, and it saves 2 voices each); the
## straight pipe drops from -1 to -4 dB (the tuned 6 cyl. with straight pipe was rejected in the game but liked without
## the rasp layer: too thin and raspy).
const SYN_EXHAUST: Dictionary = {
	"exh_std": {"open_db": -10.0, "pops": false, "gain_db": 0.0, "open_near_only": true},
	"exh_straight": {"open_db": -4.0, "pops": false, "gain_db": 1.0},
	"exh_stack": {"open_db": -6.0, "pops": false, "gain_db": 2.5},
	"exh_chrome_cut": {"open_db": -4.0, "pops": true, "gain_db": 1.0}}
## T-298: single turbo whine 3 dB lower over the synthesized loops (its 1.45 kHz tone stood +7 dB over the engine in the
## two rejected runs with it; the twin turbo of the favourite V8 stays as it was).
const SYN_TURBO_DB: Dictionary = {"turbo_single": -3.0, "turbo_twin": 0.0}
## T-298: extra level per voice. The light truck (i4) was liked in the preview but rejected in the game, where it was
## 3 dB quieter at idle than the other runs and got buried under the road noise.
const SYN_VOICE_DB: Dictionary = {"i4": 2.0}
static var legacy_default: bool = "--engine-sound=old" in OS.get_cmdline_user_args()


## T-298: ElevenLabs loops for this engine sound mode ("old" in Options > Audio, or `--engine-sound=old`).
static func legacy_for_mode(mode: String) -> bool:
	return legacy_default or mode == "old"


## T-298: ElevenLabs loops on the player's truck now? (Options > Audio > Engine sound = old.) Rivals keep the default.
static func player_legacy() -> bool:
	return legacy_for_mode(EngineSoundMode.current())


## Profile of an exhaust id ("" = engine loops). Reads the .tres (data drives the mapping).
static func exhaust_profile(exhaust_id: String) -> String:
	var path: String = "res://data/engines/%s.tres" % exhaust_id
	if not ResourceLoader.exists(path):
		return ""
	var d: Resource = load(path)
	return String(d.get("sound_profile")) if d != null and d.get("sound_profile") != null else ""


## Engine loops a profile needs (for tests / checks).
static func profile_layers(profile: String) -> Array[String]:
	var out: Array[String] = []
	for b in BANDS_3:
		out.append("%s_%s" % [profile, b])
	out.append(profile + "_turbo_whine")
	out.append(profile + "_blowoff")
	return out


static func has_engine_file(name: String) -> bool:
	for ext in [".mp3", ".ogg", ".wav"]:
		if ResourceLoader.exists(AUDIO_ROOT + name + ext):
			return true
	return false


## Voice of the synthesized loops for an engine and body.
static func voice_for(engine_id: String, body: String = "") -> String:
	return "i4" if body in LIGHT_BODIES else String(SYN_VOICE.get(engine_id, "i6"))


static func redline_of(engine_id: String) -> float:
	var path: String = "res://data/engines/%s.tres" % engine_id
	var d: Resource = load(path) if ResourceLoader.exists(path) else null
	return float(d.get("redline_rpm")) if d != null and d.get("redline_rpm") != null else 2400.0


## Spec for an engine/turbo/exhaust combination. `check_files` = false skips the file fallback (pure tests).
## T-197: synthesized diesel by default; `legacy` = the ElevenLabs loops (also used when the synth files are missing).
## T-600: the engines/turbos made for workshop levels 2 and 4 sound like the nearest existing one (no new recordings).
const SOUND_ALIAS: Dictionary = {"eng_i6_plus": "eng_i6_std", "eng_i6_race": "eng_i6_tuned", "turbo_small": "turbo_single",
	"turbo_big": "turbo_twin"}

## T-347: `outlet` = part id of the visible exhaust (slot exhaust_stacks; "" = none): adds its own sound on top.
## T-501: `cab` = sound profile id ("" = none: the standard sound); only the synthesized diesel specs use it.
## T-506: it is the engine sound bought (EngineSoundShop), no longer the cab.
static func spec(engine_id: String, turbo_id: String, exhaust_id: String, check_files: bool = true, body: String = "",
		legacy: bool = legacy_default, outlet: String = "", cab: String = "") -> Dictionary:
	engine_id = String(SOUND_ALIAS.get(engine_id, engine_id))   # T-600: motores/turbos dos niveis 2 e 4 da Oficina
	turbo_id = String(SOUND_ALIAS.get(turbo_id, turbo_id))
	var voice: String = voice_for(engine_id, body)
	if use_synth(voice, check_files, legacy):
		return synth_spec(engine_id, turbo_id, exhaust_id, voice, outlet, cab)
	var profile: String = exhaust_profile(exhaust_id)
	var use_profile: bool = profile != "" and (not check_files or has_engine_file(profile + "_idle"))
	var out: Dictionary = {"set": String(ENGINE_SETS.get(engine_id, "i6_std")), "bands": BANDS_4, "pitch": 1.0,
		"turbo": "", "turbo_pitch": 1.0, "turbo_db": 0.0, "blowoffs": ["turbo_blowoff_1", "turbo_blowoff_2"],
		"straight": false, "gains": LAYER_GAIN_DB, "profile": ""}
	if use_profile:
		out["set"] = profile
		out["bands"] = BANDS_3
		out["pitch"] = float(ENGINE_PITCH.get(engine_id, 1.0))
		out["profile"] = profile
		if not check_files or has_engine_file(profile + "_blowoff"):
			out["blowoffs"] = [profile + "_blowoff"]
	elif exhaust_id == "exh_straight":
		out["straight"] = true                        # profile files missing: old straight-pipe layer
	if turbo_id == "turbo_single" or turbo_id == "turbo_twin":
		var own: String = profile + "_turbo_whine"
		if use_profile and (not check_files or has_engine_file(own)):
			out["turbo"] = own
			out["turbo_pitch"] = 1.1 if turbo_id == "turbo_twin" else 1.0
			out["turbo_db"] = 2.0 if turbo_id == "turbo_twin" else 0.0
		else:
			out["turbo"] = "turbo_twin_whine" if turbo_id == "turbo_twin" else "turbo_single_whine"
	return out


## Synthesized loops for this voice? (legacy asked, or the files are missing = ElevenLabs loops.)
static func use_synth(voice: String, check_files: bool = true, legacy: bool = legacy_default) -> bool:
	return not legacy and (not check_files or has_engine_file(DieselMix.layer(voice, "on", DieselMix.IDLE_RPM)))


## T-197 spec: "voice" set = synthesized diesel (EngineAudio reads voice/redline/open_db/pops/gain_db).
static func synth_spec(engine_id: String, turbo_id: String, exhaust_id: String, voice: String, outlet: String = "",
		cab: String = "") -> Dictionary:
	var cdef: CabSoundDef = CabSound.active_def(cab)               # T-501: null = fallback (som de antes)
	var fx: Dictionary = CabSound.merge_fx(exhaust_fx(exhaust_id, outlet), cdef)
	var out: Dictionary = {"set": "syn_" + voice, "voice": voice, "bands": [], "pitch": 1.0, "turbo": "",
		"turbo_pitch": 1.0, "turbo_db": 0.0, "blowoffs": ["turbo_blowoff_1", "turbo_blowoff_2"], "straight": false,
		"gains": {}, "profile": exhaust_profile(exhaust_id), "exhaust": exhaust_id, "redline": redline_of(engine_id),
		"open_db": float(fx["open_db"]), "pops": float(fx["pop_rate"]) > 0.0,
		"gain_db": float(fx["gain_db"]) + float(SYN_VOICE_DB.get(voice, 0.0)),
		"open_near_only": bool(fx["open_near_only"]), "exh_fx": fx, "outlet": outlet if String(fx["outlet"]) != "" else "",
		"cab": String(cdef.id) if cdef != null else "", "cab_fx": CabSound.frame_fx(cdef)}
	# T-505: the cab's own recreated loops (EngineAudio uses them in the "el" mode when all 10 files exist; then the
	# colouring drops to own_fx_scale: "exh_fx_own" / "cab_fx_own"). Otherwise the whole colouring above (fallback).
	var own: String = CabSound.own_loops(cdef, voice)
	if own != "":
		var light: CabSoundDef = CabSound.scaled(cdef, cdef.own_fx_scale)
		out["cab_loops"] = own
		out["exh_fx_own"] = CabSound.merge_fx(exhaust_fx(exhaust_id, outlet), light)
		out["cab_fx_own"] = CabSound.frame_fx(light)
		out["gain_db_own"] = float(out["exh_fx_own"]["gain_db"]) + float(SYN_VOICE_DB.get(cdef.loops_voice, 0.0))   # T-506
		out["open_db_own"] = float(out["exh_fx_own"]["open_db"])
	if turbo_id == "turbo_single" or turbo_id == "turbo_twin":
		out["turbo"] = "turbo_twin_whine" if turbo_id == "turbo_twin" else "turbo_single_whine"
		out["turbo_pitch"] = 1.0
		out["turbo_db"] = float(SYN_TURBO_DB.get(turbo_id, 0.0)) + float(fx["turbo_db"])
		if own != "":
			out["turbo_db_own"] = float(SYN_TURBO_DB.get(turbo_id, 0.0)) + float(out["exh_fx_own"]["turbo_db"])
	return out


## T-347: exhaust sound numbers (data/audio/exhsnd_*.tres); missing profile = the old SYN_EXHAUST values.
static func exhaust_fx(exhaust_id: String, outlet: String = "") -> Dictionary:
	var fx: Dictionary = ExhaustSound.for_ids(exhaust_id, outlet)
	if String(fx["id"]) == "":
		var ex: Dictionary = SYN_EXHAUST.get(exhaust_id, SYN_EXHAUST["exh_std"])
		fx["open_db"] = float(ex["open_db"])
		fx["gain_db"] = float(ex["gain_db"]) + float(fx["gain_db"])
		fx["open_near_only"] = bool(ex.get("open_near_only", false))
		if bool(ex["pops"]) and float(fx["pop_rate"]) <= 0.0:
			fx["pop_rate"] = 7.0
	return fx


## Spec from a truck descriptor (GameState.truck_descriptor / online loadout).
## T-347: the visible exhaust part in desc["parts"] (slot exhaust_stacks) adds its own sound.
## T-506: the engine sound bought for the truck (desc "engine_sound"; "" = the standard sound). The cab no longer counts.
static func from_descriptor(desc: Dictionary, legacy: bool = legacy_default) -> Dictionary:
	return spec(String(desc.get("engine", "eng_i6_std")), String(desc.get("turbo", "turbo_none")),
		String(desc.get("exhaust", "exh_std")), true, String(desc.get("body", "")), legacy,
		ExhaustSound.outlet_in_parts(desc.get("parts", []) as Array), CabSound.sound_of(desc))


## Sound-only draw for an offline rival (the simulation is not changed): engine, turbo and exhaust by seed.
## T-347: + a visible exhaust part for the sound 40% of the time (drawn after the others: their draw is unchanged);
## with_visible_outlet() replaces it by the part the rival really shows.
static func rival_loadout(seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var lo: Dictionary = {"engine": ENGINE_IDS[rng.randi_range(0, ENGINE_IDS.size() - 1)],
		"turbo": TURBO_IDS[rng.randi_range(0, TURBO_IDS.size() - 1)],
		"exhaust": EXHAUST_IDS[rng.randi_range(0, EXHAUST_IDS.size() - 1)]}
	var outs: Array[String] = ExhaustSound.outlet_ids()
	var roll: float = rng.randf()
	var pick: int = rng.randi_range(0, maxi(outs.size() - 1, 0))
	if roll < 0.4 and not outs.is_empty():
		lo["parts"] = [{"id": outs[pick]}]
	return lo


## T-347: offline rival = the exhaust part it really shows (accessory ids on its truck), if any, wins over the draw.
static func with_visible_outlet(lo: Dictionary, part_ids: Array) -> Dictionary:
	var vis: String = ExhaustSound.outlet_in_parts(part_ids)
	if vis == "":
		return lo
	var out: Dictionary = lo.duplicate()
	out["parts"] = [{"id": vis}]
	return out
