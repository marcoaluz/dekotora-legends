class_name CampaignVoice
extends RefCounted
## T-461: which audio line each line of a Campaign dialogue plays (DialogueBox before/after the stage, ReactionBox on
## the result screen). Pure data (no audio): the same answer on every platform.
##  1. the line's own `voice` id (data/campaign/fNN.tres) when the rival's voice has audio for it: the boss lines
##     (intro_1, lose_2...) written there by tools_dev/fill_campaign_voices_t461.gd;
##  2. else a line of the rival's voice for the MOOD of the moment (group + expression), drawn by the line key (the
##     same line every time), never the one just said: keeps a stage talking when the stage editor swaps the rival;
##  3. else "" (silent, logged in test builds by VoiceLog).
## Before T-461 the files had ids of the common bank ("07", "19") that the boss voices do not have: 0 of 55 played.

const GROUPS: Array[String] = ["intro", "outro_win", "outro_lose", "reaction_win", "reaction_lose"]


## The duel context of a stage for its opening lines: "final" (single-level bosses), "rematch" (2nd encounter) or "".
static func context_of(stage: CampaignStageDef) -> String:
	if stage == null:
		return ""
	var lvl: String = stage.rival_level_label()
	return "final" if lvl == "final" else ("rematch" if lvl == "2" else "")


## The dialogue lines of a group of a stage ([] = unknown group).
static func lines_of(stage: CampaignStageDef, group: String) -> Array[Dictionary]:
	match group:
		"intro":
			return stage.intro
		"outro_win":
			return stage.outro_win
		"outro_lose":
			return stage.outro_lose
		"reaction_win":
			return stage.reaction_win
		"reaction_lose":
			return stage.reaction_lose
	var none: Array[Dictionary] = []
	return none


## Situations of the boss's own lines (VoiceOwnLine.situation) that fit a moment, best first.
## "win" groups = the PLAYER won (the boss lost); "lose" groups = the boss won.
static func situations(group: String, expr: String, context: String) -> Array[String]:
	var out: Array[String] = []
	if group == "intro":
		if expr == "angry" or expr == "taunt":
			out.append_array(["taunt", "intro"])
		else:
			if context in VoiceOwnLine.OPENING_ONLY:
				out.append(context)
			out.append_array(["intro", "taunt"])
	elif group.ends_with("_win"):
		out.append_array(["hit", "lose", "passed"] if expr == "angry" else ["lose", "passed", "hit"])
	elif group.ends_with("_lose"):
		out.append_array(["taunt", "win", "pass"] if expr == "taunt" else ["win", "pass", "taunt"])
	return out


## Race triggers of the common bank that fit a moment (a rival voice without own lines).
static func triggers(group: String) -> Array[String]:
	if group == "intro":
		return ["duel_start", "provoked", "behind_close"]
	if group.ends_with("_win"):
		return ["lose", "overtaken", "crash_suffered"]
	if group.ends_with("_lose"):
		return ["win", "overtake", "lead_comfortable"]
	return []


## The audio line for ONE dialogue line ("" = nothing to play). `avoid` = lines already used in this dialogue.
static func resolve(voice_id: String, ln: Dictionary, group: String, context: String = "", avoid: Array[String] = []) -> String:
	if String(ln.get("who", "rival")) == "player" or VoiceBank.voice(voice_id) == null:
		return ""
	var own: String = String(ln.get("voice", ""))
	if own != "" and VoiceReady.has_audio(voice_id, own):
		return own
	var key: String = String(ln.get("key", ""))
	var expr: String = String(ln.get("expr", "confident"))
	if VoiceBank.has_own(voice_id):
		for sit in situations(group, expr, context):
			var pool: Array[String] = []
			for ol in VoiceBank.own(voice_id).of_situation(sit):
				if VoiceReady.has_audio(voice_id, ol.id):
					pool.append(ol.id)
			var got: String = _draw(pool, key, avoid)
			if got != "":
				return got
		return ""
	for trig in triggers(group):
		var pool2: Array[String] = []
		for id in VoiceBank.candidates(voice_id, trig, true):
			if VoiceReady.has_audio(voice_id, id):
				pool2.append(id)
		var got2: String = _draw(pool2, key, avoid)
		if got2 != "":
			return got2
	return ""


## Every line of a dialogue in order ("" for the player's lines), never repeating a line while there are others.
static func dialogue(voice_id: String, lines: Array[Dictionary], group: String, context: String = "") -> Array[String]:
	var out: Array[String] = []
	var used: Array[String] = []
	for ln in lines:
		var lid: String = resolve(voice_id, ln, group, context, used)
		out.append(lid)
		if lid != "":
			used.append(lid)
	return out


static func _draw(pool: Array[String], key: String, avoid: Array[String]) -> String:
	if pool.is_empty():
		return ""
	var fresh: Array[String] = pool.filter(func(id: String) -> bool: return not id in avoid)
	var from: Array[String] = fresh if not fresh.is_empty() else pool
	return from[absi(hash(key)) % from.size()]
