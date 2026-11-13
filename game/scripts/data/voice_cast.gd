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
		if rv.voice == voice_id and CharacterRegistry.of_rival(String(rv.id)) == null:
			out.append({"kind": "rival", "id": String(rv.id), "name": RivalDef.shown_name(rv), "boss": rv.boss})
	return out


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
		if o != null and o.gender == v.gender and o.archetype == v.archetype and o.pitch == v.pitch:
			out.append(other)
	return out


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
