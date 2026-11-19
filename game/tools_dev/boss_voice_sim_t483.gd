extends RefCounted
## T-483: simulated race for the boss voices (shared by tests/test_boss_voices_t483.gd and
## tools_dev/audit_boss_voices_t483.gd). Pure: a RaceSim with the player (truck 0, human) and the stage's boss (truck 1,
## bot), the real VoiceDirector of the race, and the race events forced by hand (overtake, crash, finish...). Nothing
## moves: the clock is pushed by hand and the state checks are switched off, so only the forced event can make the boss
## talk. Each event runs on SEEDS seeds: the chance of the trigger (VoiceRules.chances x VoiceDef.chatty) shows as a rate.

const SEEDS: int = 40
const T_EVENT: float = 20.0                  # sim time of the forced event (past the 3 s quiet start)
const END_WINDOW_S: float = 2.6              # race_scene_3d END_SCREEN_DELAY: ticks after the finish before the result
## Forced events of the report: name -> {trigger the boss should raise, label}.
const EVENTS: Array[String] = ["entrada", "provocacao", "ultrapassar", "ser_ultrapassado", "batida", "batida_transito",
	"vitoria", "derrota"]
const TRIGGER_OF: Dictionary = {"entrada": "duel_start", "provocacao": "provoked", "ultrapassar": "overtake",
	"ser_ultrapassado": "overtaken", "batida": "crash_suffered", "batida_transito": "traffic_hit", "vitoria": "win",
	"derrota": "lose"}
## Situation (VoiceOwnLine.situation) a line of each event must have.
const SITUATION_OF: Dictionary = {"provocacao": "taunt", "ultrapassar": "pass", "ser_ultrapassado": "passed",
	"batida": "hit", "batida_transito": "hit", "vitoria": "win", "derrota": "lose"}


## RaceSim: 0 = player (human), 1 = boss (bot), 2.. = common rival bots (priority tests).
static func make_sim(common: int = 0) -> RaceSim:
	var s := RaceSim.new(Track.make_test_track(), -1, 42)
	for i in 2 + common:
		s.add_truck(10.0 * float(i), 0.0)
		s.trucks[i].is_bot = i > 0
	return s


## The director of the race with the state checks off (only forced events count).
static func make_director(voices: Array[String], seed_: int, context: String, skip_start: bool,
		strong: bool = true) -> VoiceDirector:
	var d := VoiceDirector.new()
	d.setup(voices, seed_, strong, skip_start)
	d.rules = d.rules.duplicate() as VoiceRules
	d.rules.check_every = 1.0e9
	d.duel_context = context
	return d


## Stage -> {voice, rival, context, level}.
static func stage_info(st: CampaignStageDef) -> Dictionary:
	var rv: RivalDef = st.rival()
	var sd: StageDef = st.stage_def()
	var lvl: int = sd.rival_level if sd != null and sd.rival_level > 0 else 1
	return {"rival": rv, "voice": rv.voice if rv != null else "", "level": lvl,
		"context": RivalAppearance.duel_context(rv, lvl) if rv != null else ""}


## The race event dictionaries of a forced event (boss = 1, player = 0).
static func events_for(ev: String, s: RaceSim) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match ev:
		"ultrapassar":
			out.append({"type": "overtake", "truck": 1, "over": 0})
		"ser_ultrapassado":
			out.append({"type": "overtake", "truck": 0, "over": 1})
		"batida":
			out.append({"type": "truck", "force": 3.0, "a": 0, "b": 1, "zone_a": "front", "zone_b": "rear",
				"broken_a": [], "broken_b": []})
		"batida_transito":
			out.append({"type": "traffic", "truck": 1, "force": 6.0, "broken": []})
		"vitoria":
			s.trucks[1].finish_position = 1
			out.append({"type": "finish", "truck": 1, "position": 1, "time": s.time})
		"derrota":
			s.trucks[0].finish_position = 1
			out.append({"type": "finish", "truck": 0, "position": 1, "time": s.time})
	return out


## Did the race raise the boss's trigger for these events? (VoiceTriggers alone, before any rule.)
static func requested(s: RaceSim, evs: Array[Dictionary], trigger: String) -> bool:
	var reqs: Array[Dictionary] = []
	VoiceTriggers.new().from_events(s, evs, reqs)
	for r in reqs:
		if int(r["truck"]) == 1 and String(r["trigger"]) == trigger:
			return true
	return false


## Pushes the clock `secs` (one director step per tick, no events). Returns the voice events.
static func run_for(d: VoiceDirector, s: RaceSim, secs: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var n: int = int(ceilf(secs / RaceSim.FIXED_DT))
	for i in n:
		s.time += RaceSim.FIXED_DT
		for e in d.step(s, []):
			e["t"] = s.time
			out.append(e)
	return out


## One forced event on one seed: {requested, line, file, trigger}. "entrada" = the start line of a SHORT opening
## (rematch / retry: the director says it); the full opening line is VoiceBank.opening_line (see opening()).
static func run_event(st: CampaignStageDef, ev: String, seed_: int, strong: bool = true) -> Dictionary:
	var info: Dictionary = stage_info(st)
	var vid: String = String(info["voice"])
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, vid]
	var s: RaceSim = make_sim()
	var trig: String = String(TRIGGER_OF[ev])
	var out: Dictionary = {"requested": false, "line": "", "file": "", "trigger": trig}
	if ev == "entrada":
		var d0: VoiceDirector = make_director(voices, seed_, String(info["context"]), false, strong)
		out["requested"] = true
		for e in d0.step(s, []) + run_for(d0, s, END_WINDOW_S):
			if int(e["truck"]) == 1:
				out["line"] = String(e["line"])
				break
	else:
		var d: VoiceDirector = make_director(voices, seed_, String(info["context"]), true, strong)
		d.step(s, [])
		s.time = T_EVENT
		var evs: Array[Dictionary] = events_for(ev, s)
		if ev == "provocacao":
			d.inject(1, "provoked", 0)
			out["requested"] = true
		else:
			out["requested"] = requested(s, evs, trig)
		var said: Array[Dictionary] = d.step(s, evs)
		said.append_array(run_for(d, s, END_WINDOW_S))
		for e in said:
			if int(e["truck"]) == 1:
				out["line"] = String(e["line"])
				break
	out["file"] = VoiceBank.audio_path(vid, String(out["line"])) if String(out["line"]) != "" else ""
	return out


## A forced event on SEEDS seeds: {rate (0..1 with a line that has a file), lines (ids seen), requested, bad (lines
## without file or with the wrong situation)}.
static func rate(st: CampaignStageDef, ev: String, strong: bool = true) -> Dictionary:
	var vid: String = String(stage_info(st)["voice"])
	var ok: int = 0
	var seen: Dictionary = {}
	var bad: Array[String] = []
	var req: bool = false
	for sd in SEEDS:
		var r: Dictionary = run_event(st, ev, 1000 + sd * 7, strong)
		req = req or bool(r["requested"])
		var lid: String = String(r["line"])
		if lid == "":
			continue
		seen[lid] = true
		var sit: String = expected_situation(st, ev)
		var ok_sits: Array = [sit]
		if not strong:                              # "Falas fortes" off: a mild line of a close situation also counts
			ok_sits.append_array(VoiceBank.MILD_FALLBACK.get(sit, []))
		var ol: VoiceOwnLine = VoiceBank.own(vid).by_id(lid) if VoiceBank.has_own(vid) else null
		if String(r["file"]) == "" or (sit != "" and (ol == null or not ol.situation in ok_sits)):
			if not bad.has(lid):
				bad.append(lid)
			continue
		ok += 1
	var ids: Array[String] = []
	for k in seen:
		ids.append(String(k))
	ids.sort()
	return {"rate": float(ok) / float(SEEDS), "lines": ids, "requested": req, "bad": bad}


## The situation the line of an event must have at this stage ("entrada" depends on the duel context).
static func expected_situation(st: CampaignStageDef, ev: String) -> String:
	if ev == "entrada":
		var ctx: String = String(stage_info(st)["context"])
		return ctx if ctx != "" else "intro"
	return String(SITUATION_OF.get(ev, ""))


## The FULL opening (1st encounter): the line VoiceRace._intro_line says, on SEEDS seeds. {rate, lines}.
static func opening(st: CampaignStageDef) -> Dictionary:
	var info: Dictionary = stage_info(st)
	var vid: String = String(info["voice"])
	var seen: Dictionary = {}
	var ok: int = 0
	for sd in SEEDS:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("intro:%d" % (1000 + sd * 7))
		var lid: String = VoiceBank.opening_line(vid, String(info["context"]), true, rng)
		var ol: VoiceOwnLine = VoiceBank.own(vid).by_id(lid) if VoiceBank.has_own(vid) else null
		if lid != "" and VoiceBank.audio_path(vid, lid) != "" and ol != null and ol.situation == expected_situation(st, "entrada"):
			ok += 1
		seen[lid] = true
	var ids: Array[String] = []
	for k in seen:
		ids.append(String(k))
	ids.sort()
	return {"rate": float(ok) / float(SEEDS), "lines": ids}


## Item 5 of T-483: the boss has just talked (`first` forced at T_EVENT) and `ev` (vitoria/derrota) comes `gap` s later.
## Returns {said: line of the second event or "", at: seconds after the event, blocked_by_8s_before: bool}.
static func after_recent_line(st: CampaignStageDef, ev: String, gap: float, seed_: int = 1) -> Dictionary:
	var info: Dictionary = stage_info(st)
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(info["voice"])]
	var s: RaceSim = make_sim()
	var d: VoiceDirector = make_director(voices, seed_, String(info["context"]), true)
	d.step(s, [])
	s.time = T_EVENT
	d.inject(1, "provoked", 0)                     # chance 1: the boss talks now
	var first: Array[Dictionary] = d.step(s, [])
	first.append_array(run_for(d, s, gap))
	var evs: Array[Dictionary] = events_for(ev, s)
	var t0: float = s.time
	var said: Array[Dictionary] = d.step(s, evs)
	for e in said:
		e["t"] = s.time
	said.append_array(run_for(d, s, END_WINDOW_S))
	var trig: String = String(TRIGGER_OF[ev])
	for e in said:
		if int(e["truck"]) == 1 and String(e["trigger"]) == trig:
			return {"said": String(e["line"]), "at": float(e["t"]) - t0, "first": first.size()}
	return {"said": "", "at": -1.0, "first": first.size()}


## The 8 s rule still holds for the rest: the boss talks (provoked) and is overtaken `gap` s later. "" = kept quiet.
static func non_must_after_recent_line(st: CampaignStageDef, gap: float, seed_: int = 1) -> String:
	var info: Dictionary = stage_info(st)
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(info["voice"])]
	var s: RaceSim = make_sim()
	var d: VoiceDirector = make_director(voices, seed_, String(info["context"]), true)
	d.rules.chances = d.rules.chances.duplicate()
	d.rules.chances["overtaken"] = 1.0
	d.step(s, [])
	s.time = T_EVENT
	d.inject(1, "provoked", 0)
	d.step(s, [])
	run_for(d, s, gap)
	var said: Array[Dictionary] = d.step(s, events_for("ser_ultrapassado", s))
	said.append_array(run_for(d, s, 0.5))
	for e in said:
		if int(e["truck"]) == 1 and String(e["trigger"]) == "overtaken":
			return String(e["line"])
	return ""


## Priority over a common rival (truck 2, `common_voice`): the common rival is talking (provoked) and the boss's
## win/lose comes 0.3 s later. Returns {boss_line, at, cut_common}.
static func boss_over_common(st: CampaignStageDef, ev: String, common_voice: String = "anego_f30") -> Dictionary:
	var info: Dictionary = stage_info(st)
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(info["voice"]), common_voice]
	var s: RaceSim = make_sim(1)
	var d: VoiceDirector = make_director(voices, 5, String(info["context"]), true)
	d.step(s, [])
	s.time = T_EVENT
	d.inject(2, "provoked", 0)
	var first: Array[Dictionary] = d.step(s, [])
	var common_said: bool = first.any(func(e: Dictionary) -> bool: return int(e["truck"]) == 2)
	run_for(d, s, 0.3)
	var t0: float = s.time
	var said: Array[Dictionary] = d.step(s, events_for(ev, s))
	for e in said:
		e["t"] = s.time
	said.append_array(run_for(d, s, END_WINDOW_S))
	var trig: String = String(TRIGGER_OF[ev])
	for e in said:
		if int(e["truck"]) == 1 and String(e["trigger"]) == trig:
			return {"boss_line": String(e["line"]), "at": float(e["t"]) - t0, "common_said": common_said}
	return {"boss_line": "", "at": -1.0, "common_said": common_said}
