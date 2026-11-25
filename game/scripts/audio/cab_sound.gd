class_name CabSound
extends RefCounted
## T-501: each cab has its own engine sound, DERIVED from the main one (T-404 loops + T-347 exhaust chain), from data
## (CabSoundDef, game/data/audio/cabsnd_<cab>.tres). Pure functions (tests, server-safe, no playback):
##   - which cab a truck descriptor shows (the Canter body always has its own cab)
##   - the cab's numbers merged into the exhaust numbers ("exh_fx" of the EngineSounds spec: EQ, muffler, rasp, levels)
##   - the cab's own numbers EngineAudio reads every frame ("cab_fx": pitch by rpm, on/off balance, sub rumble)
## Fallback = the sound of before (nothing merged, "cab" = ""): no cab in the descriptor, unknown cab, missing file,
## `cab_sounds = false` in data/audio/engine_audio.tres or `-- --cab-sound=off` (to compare by ear).
## T-505: a cab can have its OWN loops (CabSoundDef.loops, the standard engine recreated in ElevenLabs); when they play
## (mode "el" and all 10 files there) the colouring above drops to own_fx_scale (EngineSounds "exh_fx_own"/"cab_fx_own").
## T-506 (Marco): the CAB NO LONGER PICKS THE SOUND. Every truck plays the standard sound; 5 of these profiles (americana,
## jac, flat_wide, flat_quad, canter) are ENGINE SOUNDS to buy (EngineSoundShop), equipped per truck: the descriptor
## field "engine_sound" names the profile (sound_of). "curta" and "chata" stay as files but are never played. A bought
## sound plays its own loops on ANY engine (6 cyl., tuned, V8, the Canter's light one); the colouring above is only the
## reserve when those loops cannot play (another mode in Options > Audio, rivals on phones, a missing file).

const PATH: String = "res://data/audio/cabsnd_%s.tres"
## Limits a profile must respect (tests; also clamped when merged).
const PITCH_ST_MAX: float = 4.0
const TONE_DB_MAX: float = 6.0
const LP_MUL_MIN: float = 0.35
const LP_MUL_MAX: float = 1.5
const DRIVE_MAX: float = 0.3
const LAYER_DB_MAX: float = 4.0
const SUB_DB_MAX: float = -3.0

static var _cache: Dictionary = {}


## Every cab that can have a profile: the garage cabs + the fixed ones (the Canter's).
static func all_ids() -> Array[String]:
	var out: Array[String] = CabCatalog.IDS.duplicate()
	for k in TruckNode.FIXED_CAB:
		var c: String = String(TruckNode.FIXED_CAB[k])
		if not c in out:
			out.append(c)
	return out


## Cab sounds on? (data switch + command line).
static func enabled(args: PackedStringArray = OS.get_cmdline_user_args()) -> bool:
	if "--cab-sound=off" in args:
		return false
	return EngineSoundMode.config().cab_sounds


## T-506: the engine sound a descriptor plays ("" = the standard sound). Only the sounds sold (EngineSoundShop.IDS):
## the cab and the body no longer choose it, and an unknown / retired id (e.g. "curta") is the standard. Pure.
static func sound_of(desc: Dictionary) -> String:
	var v: Variant = desc.get("engine_sound", "")
	var id: String = String(v) if v is String else ""
	return id if EngineSoundShop.is_item(id) else ""


## Profile of a cab (null = none: fallback).
static func def_for(cab: String) -> CabSoundDef:
	if cab == "":
		return null
	if _cache.has(cab):
		return _cache[cab] as CabSoundDef
	var p: String = PATH % cab
	var d: CabSoundDef = load(p) as CabSoundDef if ResourceLoader.exists(p) else null
	_cache[cab] = d
	return d


## Profile in use for a cab, honouring the switch (null = fallback).
static func active_def(cab: String) -> CabSoundDef:
	return def_for(cab) if enabled() else null


## Exhaust numbers (ExhaustSound.resolve) + the cab -> final numbers. Tone, level and turbo add up; the muffler is
## multiplied; resonance and rasp add up (clamped like the exhaust's); the open-pipe layer only where it exists. Pure.
static func merge_fx(fx: Dictionary, d: CabSoundDef) -> Dictionary:
	if d == null:
		return fx
	var r: Dictionary = fx.duplicate()
	r["cab"] = String(d.id)
	for k in ["boom_db", "body_db", "bark_db", "air_db", "gain_db", "turbo_db"]:
		r[k] = float(r.get(k, 0.0)) + float(d.get(k))
	r["lp_closed_hz"] = clampf(float(r.get("lp_closed_hz", ExhaustSound.LP_MAX_HZ)) * d.lp_mul, 300.0, ExhaustSound.LP_MAX_HZ)
	r["lp_open_hz"] = clampf(maxf(float(r.get("lp_open_hz", ExhaustSound.LP_MAX_HZ)) * d.lp_mul, float(r["lp_closed_hz"])),
		300.0, ExhaustSound.LP_MAX_HZ)
	r["lp_res"] = clampf(float(r.get("lp_res", 0.5)) + d.lp_res_add, 0.3, 0.92)
	r["drive"] = clampf(float(r.get("drive", 0.0)) + d.drive, 0.0, 0.6)
	if float(r.get("open_db", -80.0)) > -60.0:
		r["open_db"] = float(r["open_db"]) + d.open_db
	return r


## Numbers EngineAudio reads every frame ({} = none). Pure.
static func frame_fx(d: CabSoundDef) -> Dictionary:
	if d == null:
		return {}
	return {"cab": String(d.id), "pitch_idle_st": d.pitch_idle_st, "pitch_top_st": d.pitch_top_st, "on_db": d.on_db,
		"off_db": d.off_db, "sub_db": d.sub_db, "sub_hz": d.sub_hz}


## Pitch multiplier of the engine loops at this rpm (0 = idle .. 1 = redline). {} = 1. Pure.
static func pitch_mul(cab_fx: Dictionary, rpm01: float) -> float:
	if cab_fx.is_empty():
		return 1.0
	var st: float = lerpf(float(cab_fx.get("pitch_idle_st", 0.0)), float(cab_fx.get("pitch_top_st", 0.0)), clampf(rpm01, 0.0, 1.0))
	return pow(2.0, st / 12.0)


## Rumble on? (the player's truck only: one extra low-passed bus + up to 2 extra voices).
static func has_sub(cab_fx: Dictionary) -> bool:
	return float(cab_fx.get("sub_db", -80.0)) > -60.0


## T-505: loop set of the profile's own recreated loops ("" = none: the colouring is the sound). T-506: a bought sound
## replaces the loops of ANY engine voice (`voice` only says the spec is a diesel one). Pure (does not look for files).
static func own_loops(d: CabSoundDef, voice: String) -> String:
	if d == null or d.loops == "" or voice == "":
		return ""
	return d.loops


## T-505: the profile with only `k` of its colouring (0 = none, 1 = whole), for when the own loops play: every number
## scales down (pitch, tone, muffler, rasp, layer levels, overall level, rumble); 0 = the exhaust's sound alone. Pure.
static func scaled(d: CabSoundDef, k: float) -> CabSoundDef:
	if d == null:
		return null
	var s: CabSoundDef = d.duplicate() as CabSoundDef
	k = clampf(k, 0.0, 1.0)
	for f in ["pitch_idle_st", "pitch_top_st", "boom_db", "body_db", "bark_db", "air_db", "lp_res_add", "drive", "on_db",
			"off_db", "open_db", "turbo_db", "gain_db"]:
		s.set(f, float(d.get(f)) * k)
	s.lp_mul = pow(d.lp_mul, k)
	s.sub_db = d.sub_db + linear_to_db(k) if k > 0.0 and d.sub_db > -60.0 else -80.0
	return s


## Problems of a profile ([] = valid). Pure (tests).
static func problems(d: CabSoundDef) -> Array[String]:
	var out: Array[String] = []
	if d == null:
		return ["sem perfil"]
	if not String(d.id) in all_ids():
		out.append("id %s nao e cabine" % String(d.id))
	if absf(d.pitch_idle_st) > PITCH_ST_MAX or absf(d.pitch_top_st) > PITCH_ST_MAX:
		out.append("tom fora de +-%.0f semitons" % PITCH_ST_MAX)
	for k in ["boom_db", "body_db", "bark_db", "air_db"]:
		if absf(float(d.get(k))) > TONE_DB_MAX:
			out.append("%s fora de +-%.0f dB" % [k, TONE_DB_MAX])
	if d.lp_mul < LP_MUL_MIN or d.lp_mul > LP_MUL_MAX:
		out.append("lp_mul fora de %.2f..%.2f" % [LP_MUL_MIN, LP_MUL_MAX])
	if d.lp_res_add < -0.2 or d.lp_res_add > 0.3:
		out.append("lp_res_add fora de -0,2..0,3")
	if d.drive < 0.0 or d.drive > DRIVE_MAX:
		out.append("drive fora de 0..%.1f" % DRIVE_MAX)
	for k in ["on_db", "off_db", "open_db", "turbo_db", "gain_db"]:
		if absf(float(d.get(k))) > LAYER_DB_MAX:
			out.append("%s fora de +-%.0f dB" % [k, LAYER_DB_MAX])
	if d.sub_db > SUB_DB_MAX:
		out.append("sub_db acima de %.0f dB" % SUB_DB_MAX)
	if d.sub_db > -60.0 and (d.sub_hz < 60.0 or d.sub_hz > 300.0):
		out.append("sub_hz fora de 60..300 Hz")
	if d.loops != "" and not d.loops_voice in ["i6", "i4"]:
		out.append("loops_voice %s nao e i6 nem i4" % d.loops_voice)
	return out


## How far apart two profiles are (0 = the same sound). Each axis scaled to what the ear notices (1 ~ "clearly
## different"): 1 semitone, 3 dB of tone, a quarter of the muffler, 0.1 of rasp, 3 dB of layers, rumble on/off. Pure.
static func distance(a: CabSoundDef, b: CabSoundDef) -> float:
	var s: float = 0.0
	s += pow((a.pitch_idle_st - b.pitch_idle_st) / 1.0, 2.0) + pow((a.pitch_top_st - b.pitch_top_st) / 1.0, 2.0)
	for k in ["boom_db", "body_db", "bark_db", "air_db"]:
		s += pow((float(a.get(k)) - float(b.get(k))) / 3.0, 2.0)
	s += pow(log(a.lp_mul / b.lp_mul) / log(2.0) / 0.25, 2.0)
	s += pow((a.lp_res_add - b.lp_res_add) / 0.15, 2.0)
	s += pow((a.drive - b.drive) / 0.1, 2.0)
	for k in ["on_db", "off_db", "open_db", "turbo_db"]:
		s += pow((float(a.get(k)) - float(b.get(k))) / 3.0, 2.0)
	var sa: float = a.sub_db if a.sub_db > -60.0 else -30.0
	var sb: float = b.sub_db if b.sub_db > -60.0 else -30.0
	s += pow((sa - sb) / 8.0, 2.0)
	return sqrt(s)
