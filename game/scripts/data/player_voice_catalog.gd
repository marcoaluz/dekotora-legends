class_name PlayerVoiceCatalog
extends Resource
## T-484: the player's voice picker data (game/data/voices/player_voices.tres). Pure data, no UI and no Tr: the sim
## (VoiceReady.selectable, the server) reads the block list, the UI (VoicePicker, VoicePickList) reads the rest.
##  - `blocked`: voices the player can NEVER pick (the 7 boss voices). A test fails when a boss voice is missing here
##    or shows up in the picker.
##  - `entries`: one PlayerVoiceEntry per voice of the common bank (number, row, gender confirmed, sample line).
##  - `names_approved`: false = the cards show only "Voz 1, Voz 2..."; true = the names of `voice.pick.name.<id>`
##    (proposed in docs/NOMES_VOZES.md, waiting for Marco).

const PATH := "res://data/voices/player_voices.tres"

@export var names_approved: bool = false
@export var blocked: PackedStringArray = []
@export var entries: Array[PlayerVoiceEntry] = []

static var _cur: PlayerVoiceCatalog = null


static func current() -> PlayerVoiceCatalog:
	if _cur == null:
		_cur = load(PATH) as PlayerVoiceCatalog
		if _cur == null:
			_cur = PlayerVoiceCatalog.new()
	return _cur


## Tests: use another catalog (null = back to the file).
static func use(c: PlayerVoiceCatalog) -> void:
	_cur = c


static func is_blocked(voice_id: String) -> bool:
	return current().blocked.has(voice_id)


func entry(voice_id: String) -> PlayerVoiceEntry:
	for e in entries:
		if e != null and e.voice_id == voice_id:
			return e
	return null


## Row of a voice: the entry's gender, else the VoiceDef's ("m" when unknown).
static func gender_of(voice_id: String) -> String:
	var e: PlayerVoiceEntry = current().entry(voice_id)
	if e != null:
		return e.gender
	var v: VoiceDef = VoiceBank.voice(voice_id)
	return v.gender if v != null else "m"


## "Voz N" number (0 = the voice has no entry: it never shows in the picker).
static func number_of(voice_id: String) -> int:
	var e: PlayerVoiceEntry = current().entry(voice_id)
	return e.number if e != null else 0


## The line ▶ plays: the entry's sample, else the voice button's short tap.
static func sample_of(voice_id: String) -> String:
	var e: PlayerVoiceEntry = current().entry(voice_id)
	if e != null and e.sample_line != "":
		return e.sample_line
	var v: VoiceDef = VoiceBank.voice(voice_id)
	return v.default_taunt if v != null else ""


## The voices of one row ("m" | "f") the player can pick today, in number order: selectable (common bank, every line
## with audio, not blocked) and with an entry.
static func pickable(gender: String) -> Array[String]:
	var out: Array[String] = []
	for vid in VoiceReady.ids():
		if VoiceReady.selectable(vid) and number_of(vid) > 0 and gender_of(vid) == gender:
			out.append(vid)
	out.sort_custom(func(a: String, b: String) -> bool: return number_of(a) < number_of(b))
	return out


## Both rows (men first).
static func pickable_all() -> Array[String]:
	var out: Array[String] = pickable("m")
	out.append_array(pickable("f"))
	return out


## Voices whose gender Marco still has to confirm.
static func to_confirm() -> Array[String]:
	var out: Array[String] = []
	for e in current().entries:
		if e != null and not e.gender_confirmed:
			out.append(e.voice_id)
	return out
