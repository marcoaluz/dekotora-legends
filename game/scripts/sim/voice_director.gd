class_name VoiceDirector
extends RefCounted
## T-276: decides who talks and what (server and offline; never on the client). Each tick: VoiceTriggers turns the
## race into requests; the rules (VoiceRules) filter them and at most ONE line plays at a time:
##  - a rival talks at most once every `rival_cooldown` s, and only near a human;
##  - each trigger has its chance (deterministic RNG from the race seed);
##  - several requests in the same tick: the most intense line wins; the channel stays busy for the line's target
##    duration + `gap_s` (lines never overlap); the MUST triggers (start, win, lose) wait up to `pending_s`;
##  - the same speaker never says the same line twice in a row (and nobody repeats the line just said).
## The player's voice button (`request_player`) has its own 4 s cooldown, may cut a rival's line and provokes the
## nearest rival: bad mood for `mood_s` (more and stronger lines, BotDriver.provoke) and maybe a retort.
## Output = events {"type": "voice", "truck", "line", "voice", "trigger", "dur"} for the presentation / the network.
## T-483: a BOSS voice (VoiceDef.uso "chefe") at the MUST moments (start, win, lose) always talks: no chance roll (a
## quiet boss with chatty 0.6 used to skip 40% of them), no 8 s rule, no range at the finish (at the start they are side by
## side; the T-461 range rule stays); it waits up to `boss_pending_s` for
## the channel, cuts a line of a common rival or his own race line, and beats a common rival in the same tick. Every
## other line keeps every rule.

## After the full opening (its rival line) the rival waits this long at the go (the opening + countdown already gave ~7 s).
const START_QUIET_S: float = 3.0
const BOSS_BONUS: float = 5.0            # T-483: a boss line beats a common rival line of any intensity

var rules: VoiceRules
var voices: Array[String] = []           # voice id of each truck
var allow_strong: bool = true            # offline = Settings "Falas fortes"; the server always true (clients filter)
var skip_start: bool = false             # the full face-to-face opening already played the start line (clients)
var drivers: Dictionary = {}             # truck idx -> BotDriver (provoked = more aggressive driving)
var duel_context: String = ""            # T-394: "rematch" | "final" | "" (RivalAppearance.duel_context): the boss's start line
var spoken: int = 0                      # lines emitted (tests)
var _rng := RandomNumberGenerator.new()
var _triggers := VoiceTriggers.new()
var _busy_until: float = -1.0
var _busy_player: bool = false           # the line on air is a player's (rivals do not cut it)
var _busy_must_boss: bool = false        # T-483: the line on air is a boss MUST line (nothing cuts it)
var _last_line: String = ""
var _next_talk: Dictionary = {}          # truck -> sim time it may talk again
var _last_of: Dictionary = {}            # truck -> last line id
var _state_cd: Dictionary = {}           # "truck:trigger" -> sim time it may fire again
var _mood_until: Dictionary = {}         # truck -> sim time
var _player_next: Dictionary = {}        # truck -> sim time (voice button cooldown)
var _pending: Dictionary = {}            # a MUST request waiting for the channel (+ "until")
var _retorts: Array[Dictionary] = []     # {at, truck, target}
var _player_req: Array[Dictionary] = []  # {truck, slot}
var _started: bool = false
var _injected: Array[Dictionary] = []    # requests from the test scene / tests (inject)


func setup(voices_: Array[String], seed_: int, allow_strong_: bool = true, skip_start_: bool = false) -> void:
	rules = VoiceRules.current()
	voices = voices_
	allow_strong = allow_strong_
	skip_start = skip_start_
	_rng.seed = hash("voices:%d" % seed_)


## One simulation tick (after RaceSim.step, with the events it produced). Returns the voice events of this tick.
func step(sim: RaceSim, evs: Array[Dictionary], dt: float = RaceSim.FIXED_DT) -> Array[Dictionary]:
	var now: float = sim.time
	var reqs: Array[Dictionary] = []
	if not _started:
		_started = true
		var main: int = _first_bot(sim)
		if main >= 0 and not skip_start:
			reqs.append({"truck": main, "trigger": "duel_start", "target": -1})
		elif main >= 0:                           # the opening just played its line: a little silence at the go
			_next_talk[main] = now + START_QUIET_S
	_triggers.from_events(sim, evs, reqs)
	_triggers.from_state(sim, dt, rules.check_every, reqs)
	DisputeVoice.collect(sim, drivers, evs, reqs)        # T-606: the dispute brains (nothing without ritmo_disputa)
	reqs.append_array(_injected)
	_injected.clear()
	var keep: Array[Dictionary] = []
	for r in _retorts:                          # a retort waits (up to rival_cooldown) for the rival's own cooldown
		if now >= float(r["at"]):
			reqs.append({"truck": int(r["truck"]), "trigger": "provoked", "target": int(r["target"])})
		if now <= float(r["at"]) + rules.rival_cooldown:
			keep.append(r)
	_retorts = keep
	var out: Array[Dictionary] = []
	for p in _player_req:
		var ev: Dictionary = _player_line(sim, int(p["truck"]), String(p["slot"]), now)
		if not ev.is_empty():
			out.append(ev)
	_player_req.clear()
	if not out.is_empty():
		return out
	var best: Dictionary = _best(sim, reqs, now)
	if not _pending.is_empty() and (now > float(_pending["until"]) or _blocked_now(sim, _pending, now)):
		_pending = {}
	if now < _busy_until:
		if not best.is_empty() and String(best["trigger"]) in VoiceRules.MUST:
			var boss_must: bool = _boss_must(best)
			if boss_must and not _busy_player and not _busy_must_boss:     # T-483: the boss cuts a race line
				_pending = {}
				out.append(_emit(int(best["truck"]), String(best["line"]), String(best["trigger"]), now, false))
				return out
			if _pending.is_empty() or (boss_must and not _boss_must(_pending)):
				best["until"] = now + (rules.boss_pending_s if boss_must else rules.pending_s)
				_pending = best
		return out
	if not _pending.is_empty():
		best = _pending
		_pending = {}
	if not best.is_empty():
		out.append(_emit(int(best["truck"]), String(best["line"]), String(best["trigger"]), now, false))
		if String(best["trigger"]) == "provoked":
			_retorts = _retorts.filter(func(r: Dictionary) -> bool: return int(r["truck"]) != int(best["truck"]))
	return out


## The player pressed the voice button (`slot` = "tap" or a VoiceBank.WHEEL slot). Applied on the next step.
## False = still cooling down (the button shows the ring).
func request_player(truck: int, slot: String, now: float) -> bool:
	if now < float(_player_next.get(truck, -1.0)):
		return false
	if slot != "tap" and not slot in VoiceBank.WHEEL:
		return false
	_player_req.append({"truck": truck, "slot": slot})
	_player_next[truck] = now + rules.player_cooldown
	return true


## Test scene / tests: a trigger as if the race raised it (same rules: chance, cooldowns, priority).
func inject(truck: int, trigger: String, target: int = -1) -> void:
	_injected.append({"truck": truck, "trigger": trigger, "target": target})


func player_ready_in(truck: int, now: float) -> float:
	return maxf(float(_player_next.get(truck, -1.0)) - now, 0.0)


func mood(truck: int, now: float) -> bool:
	return now < float(_mood_until.get(truck, -1.0))


func busy(now: float) -> bool:
	return now < _busy_until


func _player_line(sim: RaceSim, truck: int, slot: String, now: float) -> Dictionary:
	if now < _busy_until and (_busy_player or _busy_must_boss):
		return {}                                  # another human (T-483: or the boss's start/win/lose) is talking: lost
	var lid: String = VoiceBank.wheel_line(_voice(truck), slot, allow_strong, _rng, String(_last_of.get(truck, "")))
	if lid == "":
		return {}
	var ev: Dictionary = _emit(truck, lid, "player_" + slot, now, true)
	var target: int = _nearest_bot(sim, truck)
	if target >= 0:
		_mood_until[target] = now + rules.mood_s
		if drivers.has(target):
			(drivers[target] as BotDriver).provoke(rules.mood_s)
		if _rng.randf() < rules.retort_chance:
			_retorts.append({"at": now + float(ev["dur"]) + rules.retort_delay, "truck": target, "target": truck})
	return ev


## The request that should play (most intense line; chance rolled for each one in order: deterministic).
func _best(sim: RaceSim, reqs: Array[Dictionary], now: float) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = -1.0
	for r in reqs:
		var k: int = int(r["truck"])
		var trig: String = String(r["trigger"])
		if _blocked_now(sim, r, now):
			continue
		var v: VoiceDef = VoiceBank.voice(_voice(k))
		var ch: float = rules.chance(trig) * (v.chatty if v != null else 1.0)
		var boss_must: bool = _boss_must(r)
		if trig == "provoked" or boss_must:          # T-483: the boss's start/win/lose never fail the roll
			ch = 1.0
		if mood(k, now):
			ch *= rules.mood_chance_mul
		if _rng.randf() >= ch:
			continue
		var avoid: Array[String] = [String(_last_of.get(k, "")), _last_line]
		var lid: String = VoiceBank.pick(_voice(k), trig, allow_strong, _rng, avoid, mood(k, now))
		if trig == "duel_start" and duel_context != "" and VoiceBank.has_own(_voice(k)):   # T-394: rematch / final opening
			lid = VoiceBank.opening_line(_voice(k), duel_context, allow_strong, _rng)
		if lid == "":
			continue
		var score: float = float(VoiceBank.intensity(_voice(k), lid)) + (10.0 if trig in VoiceRules.MUST else 0.0) \
				+ (BOSS_BONUS if _is_boss(k) else 0.0)
		if score > best_score:
			best_score = score
			best = {"truck": k, "trigger": trig, "line": lid}
	return best


## Cooldowns and range (no RNG here, so a blocked request never changes the random sequence).
func _blocked_now(sim: RaceSim, r: Dictionary, now: float) -> bool:
	var k: int = int(r["truck"])
	var trig: String = String(r["trigger"])
	if k < 0 or k >= sim.trucks.size() or not sim.trucks[k].is_bot:
		return true
	if now < float(_state_cd.get("%d:%s" % [k, trig], -1.0)):
		return true
	if _boss_must(r):                               # T-483: the boss's start/win/lose skip the 8 s rule; win/lose also
		return trig == "duel_start" and not _near_human(sim, k)   # the range (he may finish far ahead: radio)
	if now < float(_next_talk.get(k, -1.0)):
		return true
	return not _near_human(sim, k)


## T-483: the truck talks with a boss voice (VoiceDef.uso "chefe": only the bosses of the Campaign have one).
func _is_boss(truck: int) -> bool:
	var v: VoiceDef = VoiceBank.voice(_voice(truck))
	return v != null and v.uso == "chefe"


## T-483: a request of a boss at a MUST moment (start, win, lose).
func _boss_must(r: Dictionary) -> bool:
	return String(r.get("trigger", "")) in VoiceRules.MUST and _is_boss(int(r.get("truck", -1)))


func _emit(truck: int, lid: String, trig: String, now: float, player: bool) -> Dictionary:
	var dur: float = VoiceBank.duration(_voice(truck), lid)
	_busy_until = now + dur + rules.gap_s
	_busy_player = player
	_busy_must_boss = not player and trig in VoiceRules.MUST and _is_boss(truck)
	_last_line = lid
	_last_of[truck] = lid
	if not player:
		_next_talk[truck] = now + maxf(rules.rival_cooldown, dur + rules.gap_s)
		_state_cd["%d:%s" % [truck, trig]] = now + (999.0 if trig in ["win", "lose", "duel_start"] else rules.state_cooldown)
	spoken += 1
	return {"type": "voice", "truck": truck, "line": lid, "voice": _voice(truck), "trigger": trig, "dur": dur}


func _voice(truck: int) -> String:
	return voices[truck] if truck >= 0 and truck < voices.size() and voices[truck] != "" else VoiceBank.PLAYER_DEFAULT


func _near_human(sim: RaceSim, k: int) -> bool:
	var reach: float = maxf(rules.range_m, rules.duel_range_m) if sim.trucks.size() == 2 else rules.range_m   # T-461: duel
	for h in sim.trucks.size():
		if not sim.trucks[h].is_bot and absf(sim.trucks[h].z - sim.trucks[k].z) <= reach:
			return true
	return false


func _nearest_bot(sim: RaceSim, truck: int) -> int:
	var best: int = -1
	var best_d: float = rules.retort_range_m
	for k in sim.trucks.size():
		var d: float = absf(sim.trucks[k].z - sim.trucks[truck].z)
		if k != truck and sim.trucks[k].is_bot and d <= best_d:
			best_d = d
			best = k
	return best


static func _first_bot(sim: RaceSim) -> int:
	for k in sim.trucks.size():
		if sim.trucks[k].is_bot:
			return k
	return -1
