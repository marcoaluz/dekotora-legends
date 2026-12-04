class_name DisputeVoice
extends RefCounted
## T-606 (PROMPT 32 Parte 2, etapa 2): turns what the rivals' dispute brains DID into voice requests for the
## VoiceDirector (server and offline, never the client), with the same rules as every other line (chance, 8 s per
## rival, one line at a time). Pure and deterministic. Only bots WITH a brain ask (the brain exists only with the
## switch ritmo_disputa on): off, this adds nothing and the voices are exactly the ones of before.
## Brain events (DisputeState._emit) -> triggers (VoiceRules.DISPUTE_TRIGGERS):
##   chase_start, recovered_contact, risk_taken (DisputeBrain._voice_marks), door_closed (defend move), vanish_mirror
##   (lines up in the slipstream), punish_error (attack after the player's mistake), adapt_* (he noticed a pattern),
##   phase_two (Daichi at 60%), horn_annoyed / horn_ignored (temperament x the player's horn and high beam).
## shove_given comes from the RaceSim contact events: a side contact where the bot is clearly heavier (mass, the same
## physics for everyone: nothing is fabricated, the line only names a contact that already happened).

const FROM_BRAIN: Array[String] = ["chase_start", "recovered_contact", "risk_taken", "door_closed", "vanish_mirror",
	"punish_error", "adapt_noticed", "adapt_left", "adapt_right", "phase_two", "horn_annoyed", "horn_ignored"]


## Adds the requests of this tick to `out` ({truck, trigger, target}, like VoiceTriggers) and drains the brains' events.
static func collect(sim: RaceSim, drivers: Dictionary, evs: Array[Dictionary], out: Array[Dictionary]) -> void:
	var rules: DisputeRules = null
	for k in drivers:
		var d: BotDriver = drivers[k] as BotDriver
		if d == null or d.brain == null:
			continue
		rules = d.brain.ctx.rules
		for e in d.brain.take_events():
			var what: String = String(e.get("what", ""))
			if what in FROM_BRAIN:
				VoiceTriggers._add(sim, out, int(e.get("truck", k)), what, int(e.get("prey", -1)))
	if rules == null:
		return
	for e in evs:
		if String(e.get("type", "")) != "truck" or float(e.get("force", 0.0)) < rules.shove_min_dv:
			continue
		_shove(sim, drivers, out, int(e["a"]), String(e.get("zone_a", "")), int(e["b"]), rules)
		_shove(sim, drivers, out, int(e["b"]), String(e.get("zone_b", "")), int(e["a"]), rules)


static func _shove(sim: RaceSim, drivers: Dictionary, out: Array[Dictionary], me: int, zone: String, other: int,
		rules: DisputeRules) -> void:
	if zone != "left" and zone != "right" or not drivers.has(me) or (drivers[me] as BotDriver).brain == null:
		return
	if other < 0 or other >= sim.trucks.size() or sim.trucks[other].is_bot:
		return
	if sim.trucks[me].mass >= sim.trucks[other].mass * rules.shove_mass_ratio:
		VoiceTriggers._add(sim, out, me, "shove_given", other)
