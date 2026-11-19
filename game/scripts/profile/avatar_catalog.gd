class_name AvatarCatalog
extends Resource
## T-485: the gallery of player avatars (game/data/profile/avatars.tres). Pure data + lookups: the server uses `has`
## to accept only gallery ids from clients (a player's own photo never leaves the device, docs/PERFIL.md).
## The first entries are the two protagonists (their real portraits, face cut); the others are the placeholder busts
## made by code (tools/gen_avatars_t485.py, PRECISA MARCO: approve or replace with own art).

const PATH := "res://data/profile/avatars.tres"
## Default avatar of each protagonist (profile without a choice yet = the face of the chosen pilot).
const DEFAULT_M := "av_kaito"
const DEFAULT_F := "av_aiko"

@export var entries: Array[AvatarEntry] = []

static var _cur: AvatarCatalog = null


static func current() -> AvatarCatalog:
	if _cur == null:
		_cur = load(PATH) as AvatarCatalog
		if _cur == null:
			_cur = AvatarCatalog.new()
	return _cur


## Tests: use another catalog (null = back to the file).
static func use(c: AvatarCatalog) -> void:
	_cur = c


static func find(id: String) -> AvatarEntry:
	for e in current().entries:
		if e != null and e.id == id:
			return e
	return null


static func has(id: String) -> bool:
	return id != "" and find(id) != null


## Ids of one row ("m" / "f"), in the file order.
static func ids_of(gender: String) -> Array[String]:
	var out: Array[String] = []
	for e in current().entries:
		if e != null and e.gender == gender:
			out.append(e.id)
	return out


static func all_ids() -> Array[String]:
	var out: Array[String] = []
	for e in current().entries:
		if e != null:
			out.append(e.id)
	return out


## Default for a protagonist id ("female_protagonist" -> Aiko; anything else -> Kaito).
static func default_for(protagonist: String) -> String:
	return DEFAULT_F if protagonist == "female_protagonist" else DEFAULT_M


## A valid gallery id: `id` when it exists, else the protagonist's default.
static func resolve(id: String, protagonist: String = "") -> String:
	return id if has(id) else default_for(protagonist)
