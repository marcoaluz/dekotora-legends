class_name ProfileInfo
extends RefCounted
## T-485: the "Perfil" part of the save (pure: only the profile Dictionary; the game, the tests and the server use it).
##   profile["perfil"] = {
##     "avatar": gallery id (AvatarCatalog; "" = the face of the chosen protagonist). The ONLY avatar data that goes to
##               the server / other players (descriptor "avatar"),
##     "photo": true = this device shows the player's own photo (user://profile/avatar_photo.png) instead of the
##              gallery avatar. Only this device: the picture never goes into the save nor to the server,
##     "renames": name changes made in the Profile (the first one is free; NameChange),
##     # reserved for later (T-485 item 5, no screen yet):
##     "titulo_atual": "", "titulos_ganhos": [], "moldura_atual": "",
##   }
## Optional key: an old save gets it filled by ensure() (GameState.migrate_profile), nothing else changes.

const KEY := "perfil"
const DEFAULTS: Dictionary = {"avatar": "", "photo": false, "renames": 0,
		"titulo_atual": "", "titulos_ganhos": [], "moldura_atual": ""}


## Creates / completes the sub-dictionary. Returns true when something was added (old save).
static func ensure(profile: Dictionary) -> bool:
	var changed: bool = false
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
		changed = true
	var d: Dictionary = profile[KEY]
	for k in DEFAULTS:
		if not d.has(k):
			var v: Variant = DEFAULTS[k]
			d[k] = (v as Array).duplicate() if v is Array else v
			changed = true
	return changed


static func data(profile: Dictionary) -> Dictionary:
	ensure(profile)
	return profile[KEY]


## The gallery avatar of the profile (always a valid gallery id: the protagonist's face when none was chosen).
static func avatar(profile: Dictionary) -> String:
	return AvatarCatalog.resolve(String(data(profile).get("avatar", "")), String(profile.get("protagonist", "")))


## Chooses a gallery avatar (also turns the own photo off). False = unknown id (nothing changes).
static func set_avatar(profile: Dictionary, id: String) -> bool:
	if not AvatarCatalog.has(id):
		return false
	var d: Dictionary = data(profile)
	d["avatar"] = id
	d["photo"] = false
	return true


static func use_photo(profile: Dictionary) -> bool:
	return bool(data(profile).get("photo", false))


static func set_use_photo(profile: Dictionary, on: bool) -> void:
	data(profile)["photo"] = on


static func renames(profile: Dictionary) -> int:
	return int(data(profile).get("renames", 0))


static func note_rename(profile: Dictionary) -> void:
	var d: Dictionary = data(profile)
	d["renames"] = int(d.get("renames", 0)) + 1
