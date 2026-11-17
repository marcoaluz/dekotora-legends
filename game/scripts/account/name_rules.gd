class_name NameRules
extends RefCounted
## T-456: rules of the driver name (decision 6 of T-456, docs/CONTA_LOJA.md tela 3). Same code in the game (instant
## feedback) and in the account server (the real check, before srv_complete_onboarding / srv_set_display_name):
##   - 3 to 16 characters: letters (A-Z and accented Latin letters), digits, space, "-" and "_";
##   - names may repeat (the database adds a #number); change: 1 free, then 1 every 30 days (database rule);
##   - blocked words (pt, en, ja in Latin letters) and reserved names: data/account/name_filter.json.
## check() answers "" (ok) or a reason code: empty, short, long, chars, blocked, reserved.
## random_name() builds a road nickname ("Tigre de Osaka") from data/account/nicknames.json.

const MIN_LEN: int = 3
const MAX_LEN: int = 16
const FILTER_PATH := "res://data/account/name_filter.json"
const NICK_PATH := "res://data/account/nicknames.json"
const LEET: Dictionary = {"0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "7": "t", "8": "b", "@": "a", "$": "s"}
const ACCENTS: Dictionary = {"á": "a", "à": "a", "â": "a", "ã": "a", "ä": "a", "é": "e", "è": "e", "ê": "e",
		"ë": "e", "í": "i", "ì": "i", "î": "i", "ï": "i", "ó": "o", "ò": "o", "ô": "o", "õ": "o", "ö": "o",
		"ú": "u", "ù": "u", "û": "u", "ü": "u", "ç": "c", "ñ": "n", "ý": "y", "ÿ": "y"}

static var _filter: Dictionary = {}


## Trims and joins repeated spaces (what is checked and stored).
static func clean(name: String) -> String:
	var out: String = ""
	var last_space: bool = true
	for ch in name.strip_edges():
		var sp: bool = ch == " " or ch == "\t"
		if sp and last_space:
			continue
		out += " " if sp else ch
		last_space = sp
	return out.strip_edges()


static func check(raw: String) -> String:
	var name: String = clean(raw)
	if name == "":
		return "empty"
	if name.length() < MIN_LEN:
		return "short"
	if name.length() > MAX_LEN:
		return "long"
	for ch in name:
		if not _char_ok(ch):
			return "chars"
	var f: Dictionary = _load_filter()
	var flat: String = normalize(name)
	var words: PackedStringArray = _words(name)
	for r in f.get("reserved", []):
		var nr: String = normalize(String(r))
		if flat == nr or (nr.length() >= 5 and flat.begins_with(nr)):
			return "reserved"
	for w in f.get("words", []):                       # whole words only ("cu" must not block "Curitiba")
		var nw: String = normalize(String(w))
		if nw in words:
			return "blocked"
	for s in f.get("substrings", []):                  # long words: blocked anywhere, even glued or with l33t
		if flat.contains(normalize(String(s))):
			return "blocked"
	return ""


static func _char_ok(ch: String) -> bool:
	var c: int = ch.unicode_at(0)
	if (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122):
		return true
	if ch in [" ", "-", "_"]:
		return true
	return c >= 0xC0 and c <= 0x24F and c != 0xD7 and c != 0xF7   # accented Latin letters (no x/÷ signs)


## Lowercase, no accents, l33t undone, only letters and digits: "T1gr3 d-Ósaka" -> "tigredosaka".
static func normalize(s: String) -> String:
	var out: String = ""
	for ch in s.to_lower():
		var m: String = String(ACCENTS.get(ch, LEET.get(ch, ch)))
		var c: int = m.unicode_at(0)
		if (c >= 97 and c <= 122) or (c >= 48 and c <= 57):
			out += m
	return out


static func _words(name: String) -> PackedStringArray:
	var out := PackedStringArray()
	for w in name.replace("-", " ").replace("_", " ").split(" ", false):
		out.append(normalize(w))
	return out


static func _load_filter() -> Dictionary:
	if _filter.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILTER_PATH)) \
				if FileAccess.file_exists(FILTER_PATH) else null
		_filter = parsed if parsed is Dictionary else {"words": [], "substrings": [], "reserved": []}
	return _filter


## A nickname that passes check() (lang = "pt-BR" | "en").
static func random_name(rng: RandomNumberGenerator, lang: String = "pt-BR") -> String:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(NICK_PATH)) \
			if FileAccess.file_exists(NICK_PATH) else null
	var all: Dictionary = parsed if parsed is Dictionary else {}
	var d: Dictionary = all.get(lang, all.get("pt-BR", {}))
	var words: Array = d.get("words", ["Tigre"])
	var places: Array = d.get("places", ["Osaka"])
	var fmt: String = String(d.get("format", "%s de %s"))
	for i in 40:
		var n: String = fmt % [String(words[rng.randi_range(0, words.size() - 1)]),
				String(places[rng.randi_range(0, places.size() - 1)])]
		if check(n) == "":
			return n
	return String(words[0])
