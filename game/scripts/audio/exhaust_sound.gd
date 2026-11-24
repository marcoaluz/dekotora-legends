class_name ExhaustSound
extends RefCounted
## T-347: the exhaust's own sound, from data (ExhaustSoundDef in game/data/audio/, index exhaust_sounds.tres).
## Pure functions: lookup, base + outlet combination, EQ / low-pass mapping, pop samples (tests, server-safe).
## The result is a plain Dictionary ("exh_fx" in the EngineSounds spec) that EngineAudio / ExhaustFx consume.

const INDEX_PATH: String = "res://data/audio/exhaust_sounds.tres"
const OUTLET_SLOT: String = "exhaust_stacks"
## Pop sample families (files in assets/audio/engines; tools/synth_truck_audio.py and tools/synth_t347_sfx.py).
const POP_SAMPLES: Dictionary = {
	"pop": ["syn_exh_pop_1", "syn_exh_pop_2"],
	"crack": ["syn_exh_crack_1", "syn_exh_crack_2", "syn_exh_crack_3"],
	"bwap": ["syn_exh_bwap_1", "syn_exh_bwap_2"]}
## EQ band centres used by the player's bus (PC: 10 bands) and the light / rivals' bus (6 bands).
const EQ10_HZ: Array[float] = [31.0, 62.0, 125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0, 8000.0, 16000.0]
const EQ6_HZ: Array[float] = [32.0, 100.0, 320.0, 1000.0, 3200.0, 10000.0]
const LP_MAX_HZ: float = 20000.0

static var _by_id: Dictionary = {}       # applies_to id -> ExhaustSoundDef
static var _loaded: bool = false


static func _load_index() -> void:
	if _loaded:
		return
	_loaded = true
	_by_id.clear()
	if not ResourceLoader.exists(INDEX_PATH):
		return
	var idx: Resource = load(INDEX_PATH)
	if idx == null:
		return
	for d in idx.get("profiles"):
		var def: ExhaustSoundDef = d as ExhaustSoundDef
		if def == null:
			continue
		for a in def.applies_to:
			_by_id[String(a)] = def


## Profile of an exhaust id (base) or a part id (outlet); null = none (sounds like the engine loops).
static func def_for(id: String) -> ExhaustSoundDef:
	_load_index()
	return _by_id.get(id) as ExhaustSoundDef


## All part ids that have an outlet sound (test scene, rival draw).
static func outlet_ids() -> Array[String]:
	_load_index()
	var out: Array[String] = []
	for k in _by_id:
		if (_by_id[k] as ExhaustSoundDef).kind == "outlet":
			out.append(String(k))
	out.sort()
	return out


## The visible exhaust part in a descriptor's part list ("" = none). Only parts that have a sound profile count.
static func outlet_in_parts(parts: Array) -> String:
	for p in parts:
		var pid: String = String((p as Dictionary).get("id", "")) if p is Dictionary else String(p)
		var d: ExhaustSoundDef = def_for(pid)
		if d != null and d.kind == "outlet":
			return pid
	return ""


## Neutral values (no profile found: the exhaust bus does nothing, layers as before).
static func neutral() -> Dictionary:
	return {"id": "", "outlet": "", "boom_db": 0.0, "body_db": 0.0, "bark_db": 0.0, "air_db": 0.0,
		"lp_closed_hz": LP_MAX_HZ, "lp_open_hz": LP_MAX_HZ, "lp_res": 0.5, "drive": 0.0, "open_db": -80.0,
		"open_near_only": false, "gain_db": 0.0, "turbo_db": 0.0, "tip_in_db": 0.0, "pop_rate": 0.0, "pop_time": 0.9,
		"pop_db": -4.0, "pop_pitch": 1.0, "pop_kind": "pop", "shift_pop": 0.0}


## Base (mechanical exhaust) + outlet (visible stack part) -> final numbers. Rules: tone, level and tip-in dB add up;
## low-pass multiplied by the outlet's lp_mul; resonance and rasp add up (clamped); the open-pipe layer gets the
## outlet's dB only when the base has it; pops add up, and the outlet's sample family wins when it pops more.
static func resolve(base: ExhaustSoundDef, outlet: ExhaustSoundDef = null) -> Dictionary:
	var r: Dictionary = neutral()
	if base != null:
		r["id"] = String(base.id)
		for k in ["boom_db", "body_db", "bark_db", "air_db", "lp_closed_hz", "lp_open_hz", "lp_res", "drive", "open_db",
				"open_near_only", "gain_db", "turbo_db", "tip_in_db", "pop_rate", "pop_time", "pop_db", "pop_pitch",
				"pop_kind", "shift_pop"]:
			r[k] = base.get(k)
	if outlet != null:
		r["outlet"] = String(outlet.id)
		for k in ["boom_db", "body_db", "bark_db", "air_db", "gain_db", "turbo_db", "tip_in_db"]:
			r[k] = float(r[k]) + float(outlet.get(k))
		r["lp_closed_hz"] = float(r["lp_closed_hz"]) * outlet.lp_mul
		r["lp_open_hz"] = float(r["lp_open_hz"]) * outlet.lp_mul
		r["lp_res"] = float(r["lp_res"]) + (outlet.lp_res - 0.5)
		r["drive"] = float(r["drive"]) + outlet.drive
		if float(r["open_db"]) > -60.0:
			r["open_db"] = float(r["open_db"]) + maxf(outlet.open_db, -12.0)
		if outlet.pop_rate > 0.0 and outlet.pop_rate >= float(r["pop_rate"]):
			r["pop_kind"] = outlet.pop_kind
			r["pop_db"] = maxf(float(r["pop_db"]), outlet.pop_db)
			r["pop_time"] = maxf(float(r["pop_time"]), outlet.pop_time)
		r["pop_rate"] = float(r["pop_rate"]) + outlet.pop_rate
		r["pop_pitch"] = float(r["pop_pitch"]) * outlet.pop_pitch
		r["shift_pop"] = float(r["shift_pop"]) + outlet.shift_pop
	r["lp_closed_hz"] = clampf(float(r["lp_closed_hz"]), 300.0, LP_MAX_HZ)
	r["lp_open_hz"] = clampf(maxf(float(r["lp_open_hz"]), float(r["lp_closed_hz"])), 300.0, LP_MAX_HZ)
	r["lp_res"] = clampf(float(r["lp_res"]), 0.3, 0.92)
	r["drive"] = clampf(float(r["drive"]), 0.0, 0.6)
	r["shift_pop"] = clampf(float(r["shift_pop"]), 0.0, 1.0)
	r["pop_rate"] = maxf(float(r["pop_rate"]), 0.0)
	return r


## Final numbers for an exhaust id + outlet part id ("" = none).
static func for_ids(exhaust_id: String, outlet_id: String = "") -> Dictionary:
	var base: ExhaustSoundDef = def_for(exhaust_id)
	if base != null and base.kind != "base":
		base = null
	var out: ExhaustSoundDef = def_for(outlet_id) if outlet_id != "" else null
	if out != null and out.kind != "outlet":
		out = null
	return resolve(base, out)


## Key of a combination (shared bus of the rivals with the same exhaust).
static func key_of(p: Dictionary) -> String:
	var k: String = String(p.get("id", ""))
	if String(p.get("outlet", "")) != "":
		k += "+" + String(p["outlet"])
	if String(p.get("cab", "")) != "":                 # T-501: a cabine tambem muda o som
		k += "+c_" + String(p["cab"])
	return k


## Is there anything to do on the bus? (neutral = no effects at all, zero cost.)
static func colours(p: Dictionary) -> bool:
	for k in ["boom_db", "body_db", "bark_db", "air_db", "drive"]:
		if absf(float(p.get(k, 0.0))) > 0.05:
			return true
	return float(p.get("lp_closed_hz", LP_MAX_HZ)) < LP_MAX_HZ - 1.0


## Gain (dB) of each band for the 4 tone numbers. Pure.
static func eq_gains(p: Dictionary, bands: Array[float]) -> Array[float]:
	var out: Array[float] = []
	var boom: float = float(p.get("boom_db", 0.0))
	var body: float = float(p.get("body_db", 0.0))
	var bark: float = float(p.get("bark_db", 0.0))
	var air: float = float(p.get("air_db", 0.0))
	for hz in bands:
		var g: float = 0.0
		g += boom * _bell(hz, 90.0, 0.9)
		g += body * _bell(hz, 360.0, 0.9)
		g += bark * _bell(hz, 1400.0, 0.9)
		g += air * _bell(hz, 5600.0, 1.0)
		out.append(clampf(g, -15.0, 15.0))
	return out


## Loudness the tone adds to a diesel (dB): EQ gain at 4 points weighted by where the engine loops have their energy
## (measured on docs/audio_t347/antes_padrao.wav while accelerating: 62-125 Hz 13%, 125-500 Hz 51%, 0.5-2 kHz 30%,
## 2-8 kHz 4%). ExhaustFx takes it off the EQ, so a tone changes the COLOUR and the level comes only from gain_db. Pure.
const LOUD_POINTS: Array[float] = [90.0, 250.0, 1000.0, 4000.0]
const LOUD_WEIGHTS: Array[float] = [0.13, 0.51, 0.30, 0.04]


static func eq_loudness_db(p: Dictionary) -> float:
	var g: Array[float] = eq_gains(p, LOUD_POINTS)
	var s: float = 0.0
	var tot: float = 0.0
	for i in g.size():
		s += LOUD_WEIGHTS[i] * pow(10.0, g[i] / 10.0)
		tot += LOUD_WEIGHTS[i]
	return 10.0 * log(maxf(s / tot, 1e-6)) / log(10.0)


static func _bell(hz: float, centre: float, width_oct: float) -> float:
	var o: float = log(hz / centre) / log(2.0) / width_oct
	return exp(-0.5 * o * o)


## Muffler low-pass cutoff: closed at idle / foot off, opens with load (mostly) and rpm; `tip` (0..1) = the swell of
## a stamped throttle opens it a bit more for a moment. Pure.
static func lp_cutoff(p: Dictionary, rpm01: float, load: float, tip: float = 0.0) -> float:
	var lo: float = float(p.get("lp_closed_hz", LP_MAX_HZ))
	var hi: float = float(p.get("lp_open_hz", LP_MAX_HZ))
	var open: float = pow(clampf(load, 0.0, 1.0), 0.8) * (0.35 + 0.65 * clampf(rpm01, 0.0, 1.0))
	var hz: float = exp(lerpf(log(lo), log(hi), clampf(open + 0.35 * tip, 0.0, 1.0)))
	return clampf(hz, 200.0, LP_MAX_HZ)


## Phone version and the other trucks' shared bus: no distortion (it is 3/4 of the cost: 0.079 of 0.10 ms per frame on
## the PC, tools/bench_t347_fx.ps1); the rasp it would add is approximated by more bark / air on the EQ. Pure.
static func without_drive(p: Dictionary) -> Dictionary:
	var d: float = float(p.get("drive", 0.0))
	if d <= 0.0:
		return p
	var out: Dictionary = p.duplicate()
	out["bark_db"] = float(p.get("bark_db", 0.0)) + 10.0 * d
	out["air_db"] = float(p.get("air_db", 0.0)) + 4.0 * d
	out["drive"] = 0.0
	return out


static func pop_samples(kind: String) -> Array:
	return POP_SAMPLES.get(kind, POP_SAMPLES["pop"])
