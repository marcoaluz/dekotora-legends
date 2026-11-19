class_name VoiceBank
extends RefCounted
## T-276: the voice bank (pure data access: no audio, no nodes; the server uses it too). Lines in
## data/voices/lines/, voices in data/voices/voices/. Picks lines for a voice and a trigger, the player's wheel,
## the "Falas fortes" substitution and the audio path. Every pick takes the caller's RNG (deterministic).
## T-375: voice_ids() = the PLAYER voices only (uso "jogador": the garage, the bots, the online humans); the boss and
## rival voices (data/voices/<id>/voz.tres, provisional) are reached by all_ids() / ids_of(uso) / voice(id).

const LINES_DIR := "res://data/voices/lines/"
const VOICES_DIR := "res://data/voices/voices/"
const VOICE_ROOT := "res://data/voices/"                  # T-375: <id>/voz.tres (boss and rival voices)
const VOICE_FILE := "voz.tres"
const BOSS_LINES: Array[String] = ["boss_intro", "boss_defeat", "boss_win"]   # T-375: exclusive lines of a boss voice
const AUDIO_DIR := "res://assets/audio/voices/"
const AUDIO_EXTS: Array[String] = [".ogg", ".mp3", ".wav"]
const SUBS_EN := "res://data/voices/subtitles_en.json"     # T-309: English subtitles (lines + per-voice wording)
const PLAYER_DEFAULT := "yankii_m35"
## T-483: a boss with "Falas fortes" off whose lines for a trigger are all strong says a mild line of a close situation
## (Daigo's 3 taunts are strong: he answered nothing to a provocation).
const MILD_FALLBACK: Dictionary = {"taunt": ["boost", "intro"], "win": ["pass"], "hit": ["passed"]}
## Player's wheel (hold the voice button): slot -> wanted lines, first one in the voice's profile wins.
## Missing in the profile = the fallbacks after "|" (so every voice can fill every slot).
const WHEEL: Array[String] = ["provoke", "polite", "thanks", "insult"]
const WHEEL_LINES: Dictionary = {
	"provoke": ["01", "15", "29"], "polite": ["04", "27"], "thanks": ["30"], "insult": ["09"],
}
const WHEEL_FALLBACK: Dictionary = {
	"provoke": ["10", "12", "21"], "polite": ["05", "17"], "thanks": ["17", "26"], "insult": ["10", "07", "03"],
}

static var _lines: Dictionary = {}       # id -> VoiceLineDef
static var _voices: Dictionary = {}      # id -> VoiceDef
static var _ids: Array[String] = []      # PLAYER voice ids, sorted
static var _all: Array[String] = []      # T-375: every voice id, sorted
static var _en: Dictionary = {}          # T-309: {"lines": {id: text}, "voices": {voice: {id: text}}}
static var _own: Dictionary = {}         # T-394: voice id -> VoiceLinesDef (data/voices/<id>/falas.tres)


static func _load() -> void:
	if not _lines.is_empty():
		return
	for f in DirAccess.get_files_at(LINES_DIR):
		var path: String = LINES_DIR + f.trim_suffix(".remap")
		if path.ends_with(".tres"):
			var l: VoiceLineDef = load(path) as VoiceLineDef
			if l != null:
				_lines[l.id] = l
	for f in DirAccess.get_files_at(VOICES_DIR):
		var path2: String = VOICES_DIR + f.trim_suffix(".remap")
		if path2.ends_with(".tres"):
			var v: VoiceDef = load(path2) as VoiceDef
			if v != null:
				_voices[v.id] = v
	for sub in DirAccess.get_directories_at(VOICE_ROOT):          # T-375 (exported build: voz.tres.remap)
		var path3: String = VOICE_ROOT + sub + "/" + VOICE_FILE
		if ResourceLoader.exists(path3):
			var v3: VoiceDef = load(path3) as VoiceDef
			if v3 != null:
				_voices[v3.id] = v3
		var path4: String = VOICE_ROOT + sub + "/" + VoiceDef.OWN_LINES_FILE      # T-394: the voice's own lines
		if ResourceLoader.exists(path4):
			var o: VoiceLinesDef = load(path4) as VoiceLinesDef
			if o != null and o.voice_id != "":
				_own[o.voice_id] = o
	for k in _voices:
		_all.append(String(k))
		if (_voices[k] as VoiceDef).uso == "jogador":
			_ids.append(String(k))
	_ids.sort()
	_all.sort()
	if FileAccess.file_exists(SUBS_EN):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SUBS_EN))
		if parsed is Dictionary:
			_en = parsed


static func line(id: String) -> VoiceLineDef:
	_load()
	return _lines.get(id)


## T-394: the own lines of a voice (null = it speaks the bank lines of its profile).
static func own(voice_id: String) -> VoiceLinesDef:
	_load()
	return _own.get(voice_id)


static func has_own(voice_id: String) -> bool:
	var o: VoiceLinesDef = own(voice_id)
	return o != null and not o.lines.is_empty()


## T-394: ids of the own lines of a voice, in display order ([] = none).
static func own_ids(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	var o: VoiceLinesDef = own(voice_id)
	if o != null:
		for l in o.lines:
			out.append((l as VoiceOwnLine).id)
	return out


## T-394: the line `id` as said by `voice_id`: its own line when it has one, else the bank line (null = neither).
static func line_of(voice_id: String, id: String) -> VoiceLineDef:
	var o: VoiceLinesDef = own(voice_id)
	if o != null:
		var l: VoiceOwnLine = o.by_id(id)
		if l != null:
			return l
	return line(id)


static func intensity(voice_id: String, id: String) -> int:
	var l: VoiceLineDef = line_of(voice_id, id)
	return l.intensity if l != null else 1


## T-394: every line id this voice may say (bank + own): what the race warms up and the docs list.
static func spoken_ids(voice_id: String) -> Array[String]:
	var out: Array[String] = line_ids()
	out.append_array(own_ids(voice_id))
	return out


static func voice(id: String) -> VoiceDef:
	_load()
	return _voices.get(id)


static func voice_ids() -> Array[String]:
	_load()
	return _ids.duplicate()


## T-375: every voice (player, boss and rival).
static func all_ids() -> Array[String]:
	_load()
	return _all.duplicate()


## T-375: the voices of one role ("jogador" | "chefe" | "rival").
static func ids_of(uso: String) -> Array[String]:
	_load()
	var out: Array[String] = []
	for id in _all:
		if (_voices[id] as VoiceDef).uso == uso:
			out.append(id)
	return out


## T-375: a voice the player can pick (garage, online humans).
static func is_player_voice(voice_id: String) -> bool:
	var v: VoiceDef = voice(voice_id)
	return v != null and v.uso == "jogador"


static func line_ids() -> Array[String]:
	_load()
	var out: Array[String] = []
	for k in _lines:
		out.append(String(k))
	out.sort()
	return out


static func is_valid(voice_id: String) -> bool:
	return voice(voice_id) != null


## Text of `line_id` said by `voice_id`: {ja, romaji, pt, en, duration} (override > gender register > base).
## `pt`/`en` are the subtitles (T-309: the UI shows one of them, never the Japanese).
static func text(voice_id: String, line_id: String) -> Dictionary:
	var v: VoiceDef = voice(voice_id)
	var o: VoiceLinesDef = own(voice_id)                                   # T-394: own line of the voice
	if o != null and o.by_id(line_id) != null:
		var ol: VoiceOwnLine = o.by_id(line_id)
		return {"ja": ol.ja, "romaji": ol.romaji, "pt": ol.pt, "en": ol.en, "duration": ol.duration}
	var l: VoiceLineDef = line(line_id)
	if l == null and v != null and v.exclusive_lines.has(line_id):        # T-375: boss exclusive line ("" = to write)
		var e: PackedStringArray = String(v.exclusive_lines[line_id]).split("|")
		return {"ja": e[0] if e.size() > 0 else "", "romaji": e[1] if e.size() > 1 else "", "pt": e[2] if e.size() > 2 else "",
			"en": e[3] if e.size() > 3 else "", "duration": float(e[4]) if e.size() > 4 and e[4].is_valid_float() else 2.5}
	if l == null:
		return {"ja": "", "romaji": "", "pt": "", "en": "", "duration": 1.0}
	var out: Dictionary = {"ja": l.ja, "romaji": l.romaji, "pt": l.pt, "en": en_text(voice_id, line_id), "duration": l.duration}
	if v != null and v.gender == "f" and l.ja_f != "":
		out["ja"] = l.ja_f
		out["romaji"] = l.romaji_f
	if v != null and v.overrides.has(line_id):
		var p: PackedStringArray = String(v.overrides[line_id]).split("|")
		out["ja"] = p[0]
		if p.size() > 1:
			out["romaji"] = p[1]
		if p.size() > 2 and p[2] != "":
			out["pt"] = p[2]
		if p.size() > 3 and p[3].is_valid_float():
			out["duration"] = float(p[3])
	return out


## English subtitle (T-309): the voice's own wording when it has one, else the base line ("" = none).
static func en_text(voice_id: String, line_id: String) -> String:
	_load()
	if line_id in BOSS_LINES or (own(voice_id) != null and own(voice_id).by_id(line_id) != null):   # T-394: own line
		return String(text(voice_id, line_id)["en"])
	var own: Dictionary = (_en.get("voices", {}) as Dictionary).get(voice_id, {})
	if own.has(line_id):
		return String(own[line_id])
	return String((_en.get("lines", {}) as Dictionary).get(line_id, ""))


## How long the line keeps the channel: the target duration, or the real length of the audio file when it is longer
## (T-280: VoiceDef.audio_durations, so a long take never runs under the next line).
static func duration(voice_id: String, line_id: String) -> float:
	var d: float = float(text(voice_id, line_id)["duration"])
	var v: VoiceDef = voice(voice_id)
	if v != null and v.audio_durations.has(line_id):
		d = maxf(d, float(v.audio_durations[line_id]))
	return d


## Lines of `voice_id` that answer `trigger` (only the mild ones without "Falas fortes").
static func candidates(voice_id: String, trigger: String, allow_strong: bool) -> Array[String]:
	var out: Array[String] = []
	var v: VoiceDef = voice(voice_id)
	if v == null:
		return out
	if has_own(voice_id):                      # T-394: a voice with own lines speaks only them (the bank is a reserve)
		var strong_sits: Array[String] = []
		for ol in own(voice_id).lines:
			var l2: VoiceOwnLine = ol as VoiceOwnLine
			if trigger in l2.triggers and (allow_strong or not l2.strong):
				out.append(l2.id)
			elif trigger in l2.triggers and not strong_sits.has(l2.situation):
				strong_sits.append(l2.situation)
		if out.is_empty() and not strong_sits.is_empty():   # T-483: "Falas fortes" off and only strong lines answer
			var sits: Array[String] = strong_sits.duplicate()  # this trigger: a mild line of the same situation, else
			for s in strong_sits:                              # of a close one (a taunt -> the battle cry, the challenge)
				for alt in MILD_FALLBACK.get(s, []):
					if not sits.has(String(alt)):
						sits.append(String(alt))
			for sit in sits:
				for ol2 in own(voice_id).of_situation(sit):
					if not ol2.strong and not ol2.triggers.is_empty():
						out.append(ol2.id)
				if not out.is_empty():
					break
		return out
	for id in v.lines:
		var l: VoiceLineDef = line(id)
		if l != null and trigger in l.triggers and (allow_strong or not l.strong):
			out.append(id)
	return out


## T-394: the line of the duel OPENING. `context` = "rematch" (2nd encounter, stages 6-10), "final" (the last bosses,
## stages 11-12) or "" (1st encounter / quick race). A voice with own lines picks its rematch/final lines for that
## context (else its intro lines); a voice without them says its written boss_intro, else a duel_start line.
static func opening_line(voice_id: String, context: String, allow_strong: bool, rng: RandomNumberGenerator) -> String:
	if has_own(voice_id):
		var pool: Array[String] = []
		for sit in ([context, "intro"] if context in VoiceOwnLine.OPENING_ONLY else ["intro"]):
			for ol in own(voice_id).of_situation(sit):
				if allow_strong or not ol.strong:
					pool.append(ol.id)
			if not pool.is_empty():
				break
		if not pool.is_empty():
			return pool[rng.randi_range(0, pool.size() - 1)]
	if has_text(voice_id, "boss_intro"):
		return "boss_intro"
	return pick(voice_id, "duel_start", allow_strong, rng)


## One line for the trigger (weighted: angry mood prefers the intense ones); `avoid` = lines just said
## (dropped when something else is left). "" = this voice has nothing to say.
static func pick(voice_id: String, trigger: String, allow_strong: bool, rng: RandomNumberGenerator,
		avoid: Array[String] = [], angry: bool = false) -> String:
	var c: Array[String] = candidates(voice_id, trigger, allow_strong)
	var kept: Array[String] = c.filter(func(id: String) -> bool: return not id in avoid)
	if not kept.is_empty():
		c = kept
	if c.is_empty():
		return ""
	var weights: Array[float] = []
	var total: float = 0.0
	for id in c:
		var w: float = float(intensity(voice_id, id)) ** 2 if angry else 1.0
		weights.append(w)
		total += w
	var r: float = rng.randf() * total
	for i in c.size():
		r -= weights[i]
		if r <= 0.0:
			return c[i]
	return c[c.size() - 1]


## Line for a slot of the player's wheel ("tap" = the voice's default taunt). Picks among the wanted lines
## the profile has (rotating with the RNG, avoiding `last`).
static func wheel_line(voice_id: String, slot: String, allow_strong: bool, rng: RandomNumberGenerator, last: String = "") -> String:
	var v: VoiceDef = voice(voice_id)
	if v == null:
		return ""
	var wanted: Array = [v.default_taunt] if slot == "tap" else WHEEL_LINES.get(slot, [])
	var pool: Array[String] = _usable(v, wanted, allow_strong)
	if pool.is_empty():
		pool = _usable(v, WHEEL_LINES["provoke"] if slot == "tap" else WHEEL_FALLBACK.get(slot, []), allow_strong)
	if pool.is_empty() and not allow_strong:
		pool = _usable(v, ["15", "17", "20", "04", "30"], false)      # mild taunt for every voice
	if pool.size() > 1 and last in pool:
		pool.erase(last)
	return pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else ""


static func _usable(v: VoiceDef, ids: Array, allow_strong: bool) -> Array[String]:
	var out: Array[String] = []
	for id in ids:
		var l: VoiceLineDef = line(String(id))
		if String(id) in v.lines and l != null and (allow_strong or not l.strong):
			out.append(String(id))
	return out


## Client side of "Falas fortes" off (online the server picks from every line): a strong line becomes a mild one
## of the same voice for the same trigger, or "" (skip it).
static func substitute(voice_id: String, line_id: String, trigger: String, allow_strong: bool) -> String:
	var l: VoiceLineDef = line_of(voice_id, line_id)
	if l == null or allow_strong or not l.strong:
		return line_id
	var c: Array[String] = candidates(voice_id, trigger, false)
	if c.is_empty() and trigger.begins_with("player_"):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(voice_id + line_id)
		return wheel_line(voice_id, trigger.substr(7), false, rng)
	return c[absi(hash(line_id)) % c.size()] if not c.is_empty() else ""


## T-375: the line has text for this voice (a boss exclusive line still to write = false).
static func has_text(voice_id: String, line_id: String) -> bool:
	return voice(voice_id) != null and String(text(voice_id, line_id)["ja"]) != ""


## Audio file of a line ("" = not generated yet: the game shows the subtitle and plays nothing).
## T-375: <voice>/<voice>_<line> or <voice>/<line> (both names work).
static func audio_path(voice_id: String, line_id: String) -> String:
	if voice_id == "" or line_id == "":
		return ""
	for ext in AUDIO_EXTS:
		for p in ["%s%s/%s_%s%s" % [AUDIO_DIR, voice_id, voice_id, line_id, ext], "%s%s/%s%s" % [AUDIO_DIR, voice_id, line_id, ext]]:
			if ResourceLoader.exists(p):
				return p
	return ""


## File name the docs ask for (ElevenLabs export, converted to .ogg).
static func file_name(voice_id: String, line_id: String) -> String:
	return "%s/%s_%s.ogg" % [voice_id, voice_id, line_id]


## Voice of a bot (quick race and online): deterministic from the race seed and the grid slot. T-461: only voices with
## audio (VoiceReady; protocol 36: server and client draw from the same list).
static func bot_voice(seed_: int, idx: int) -> String:
	var ids: Array[String] = VoiceReady.ids()
	if ids.is_empty():
		return PLAYER_DEFAULT
	return ids[absi(seed_ * 31 + idx * 7) % ids.size()]
