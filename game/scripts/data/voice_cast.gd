class_name VoiceCast
extends RefCounted
## T-375: who speaks with which voice. Reads the characters (CharacterDef.voice_id) and the rivals (RivalDef.voice) and
## answers: who uses a voice, which voices look alike (same gender, archetype and pitch band) and the warnings of the
## cast (a boss without voice, a boss still on a PLAYER voice = provisional, a boss voice shared, a voice that does not
## exist, character and rival with different voices). Nothing here decides a voice: the mapping is edited in the
## editor (rival sheet) and stays provisional until Marco says which voice is whose. Pure (no scene tree, no audio).

const USES: Array[String] = ["jogador", "chefe", "rival"]


## Who uses `voice_id`: [{"kind": "character"|"rival", "id", "name", "boss": bool}].
static func users(voice_id: String) -> Array:
	var out: Array = []
	if voice_id == "":
		return out
	for c in CharacterRegistry.all():
		if c.voice_id == voice_id:
			out.append({"kind": "character", "id": String(c.id), "name": c.display_name, "boss": c.is_boss()})
	for rv in RivalCatalog.all():
		if rv.voice == voice_id and character_of_rival(String(rv.id)) == null:
			out.append({"kind": "rival", "id": String(rv.id), "name": RivalDef.shown_name(rv), "boss": rv.boss})
	return out


## T-394: the character a rival races as; a numbered copy ("boss_kanto_02" = Daigo Tanaka 2) belongs to the character of
## "boss_kanto" (same rule as tools/importar_vozes_personagem.py), so it may share his boss voice.
static func character_of_rival(rival_id: String) -> CharacterDef:
	var c: CharacterDef = CharacterRegistry.of_rival(rival_id)
	if c == null:
		var m: RegExMatch = RegEx.create_from_string("^(.+)_[0-9]+$").search(rival_id)
		if m != null:
			c = CharacterRegistry.of_rival(m.get_string(1))
	return c


## "Daigo Tanaka, Trovão Rosa" (or "" = nobody).
static func users_text(voice_id: String) -> String:
	var names: PackedStringArray = []
	for u in users(voice_id):
		names.append(String(u["name"]))
	return ", ".join(names)


## Voices that look like `voice_id`: same gender, same archetype and same pitch band (the editor highlights them).
static func similar(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	var v: VoiceDef = VoiceBank.voice(voice_id)
	if v == null:
		return out
	for other in VoiceBank.all_ids():
		if other == voice_id:
			continue
		var o: VoiceDef = VoiceBank.voice(other)
		if o == null or o.gender != v.gender:
			continue
		if not v.measured.is_empty() and not o.measured.is_empty():
			if measured_close(v, o):              # T-394: two real voices measured on their samples
				out.append(other)
		elif v.measured.is_empty() and o.measured.is_empty() and o.archetype == v.archetype and o.pitch == v.pitch:
			out.append(other)
	return out


## T-394: measured voices that sound alike in the ORIGINAL sample (before the game's post-processing): the bank screen
## shows them in grey ("parecida no original") so Marco knows the fx_pitch/fx_speed is what keeps them apart.
static func similar_raw(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	var v: VoiceDef = VoiceBank.voice(voice_id)
	if v == null or v.measured.is_empty():
		return out
	for other in VoiceBank.all_ids():
		var o: VoiceDef = VoiceBank.voice(other)
		if other != voice_id and o != null and o.gender == v.gender and not o.measured.is_empty() and measured_close(v, o, false):
			out.append(other)
	return out


## T-394: two measured voices sound alike when the median pitch is less than 1.5 semitone apart and the speed
## (syllables/s) less than 0.5 apart and the melody (pitch spread) less than 4 semitones apart: a monotone voice and a
## singing one never sound alike. The game's post-processing (fx_pitch / fx_speed) counts. Numbers: the samples measured
## by tools/analisar_amostras_vozes_t394.py.
const CLOSE_ST: float = 1.5
const CLOSE_SYLL: float = 0.5
const CLOSE_RANGE_ST: float = 4.0


static func measured_close(a: VoiceDef, b: VoiceDef, with_fx: bool = true) -> bool:
	var fa: float = float(a.measured.get("f0_hz", 0.0))
	var fb: float = float(b.measured.get("f0_hz", 0.0))
	if fa <= 0.0 or fb <= 0.0:
		return false
	var pa: float = a.pitch_scale() if with_fx else 1.0
	var pb: float = b.pitch_scale() if with_fx else 1.0
	var st: float = absf(12.0 * log(fa * pa / (fb * pb)) / log(2.0))
	var sy: float = absf(float(a.measured.get("syll_s", 0.0)) * (a.speed() if with_fx else 1.0)
		- float(b.measured.get("syll_s", 0.0)) * (b.speed() if with_fx else 1.0))
	var rg: float = absf(float(a.measured.get("f0_range_st", 0.0)) - float(b.measured.get("f0_range_st", 0.0)))
	return st < CLOSE_ST and sy < CLOSE_SYLL and rg < CLOSE_RANGE_ST


## Warnings of the cast: [{"code", "who" (id), "name" (shown), "voice"}]. Codes:
##   boss_no_voice     boss character without voice (the editor warns, nothing is invented)
##   boss_provisional  boss on a voice that is not a "chefe" voice (today all of them: provisional until Marco decides)
##   boss_shared       a "chefe" voice used by more than one character/rival
##   voice_missing     a voice id that does not exist in data/voices
##   mismatch          character and its rival with different voices (the race uses the rival's)
##   rival_provisional common rival on a PLAYER voice (allowed; provisional)
static func issues() -> Array:
	var out: Array = []
	for c in CharacterRegistry.all():
		var who: String = String(c.id)
		var nm: String = c.display_name if c.display_name != "" else who
		if c.voice_id != "" and VoiceBank.voice(c.voice_id) == null:
			out.append({"code": "voice_missing", "who": who, "name": nm, "voice": c.voice_id})
		if c.is_boss():
			if c.voice_id == "":
				out.append({"code": "boss_no_voice", "who": who, "name": nm, "voice": ""})
			elif VoiceBank.voice(c.voice_id) != null and VoiceBank.voice(c.voice_id).uso != "chefe":
				out.append({"code": "boss_provisional", "who": who, "name": nm, "voice": c.voice_id})
		elif c.role == &"rival" and VoiceBank.voice(c.voice_id) != null and VoiceBank.voice(c.voice_id).uso == "jogador":
			out.append({"code": "rival_provisional", "who": who, "name": nm, "voice": c.voice_id})
		var rv: RivalDef = c.rival()
		if rv != null and c.voice_id != "" and rv.voice != "" and rv.voice != c.voice_id:
			out.append({"code": "mismatch", "who": who, "name": nm, "voice": rv.voice})
	for rv in RivalCatalog.all():
		if rv.voice != "" and VoiceBank.voice(rv.voice) == null:
			out.append({"code": "voice_missing", "who": String(rv.id), "name": RivalDef.shown_name(rv), "voice": rv.voice})
	for vid in VoiceBank.ids_of("chefe"):
		var n: int = users(vid).size()
		if n > 1:
			out.append({"code": "boss_shared", "who": users_text(vid), "name": users_text(vid), "voice": vid})
	return out


## Warnings about one character (same codes as issues()).
static func issues_of(who: String) -> Array:
	return issues().filter(func(i: Dictionary) -> bool: return String(i["who"]) == who)


## Rows of the matrix "quem é diferente de quem": one per voice, with the look-alikes.
static func matrix() -> Array:
	var out: Array = []
	for vid in VoiceBank.all_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		out.append({"id": vid, "uso": v.uso, "status": v.status, "gender": v.gender, "age": v.age, "band": v.age_band,
			"pitch": v.pitch, "rhythm": v.rhythm, "dialect": v.dialect, "archetype": v.archetype, "similar": similar(vid),
			"users": users_text(vid)})
	return out
