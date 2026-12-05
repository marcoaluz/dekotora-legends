class_name CharacterPortrait
extends RefCounted
## T-366: portraits of the characters = the concept IMAGES made in Meshy (more detail than a render of the 3D model),
## cut to a 4:5 bust (512x640) by tools_dev/make_portraits_t366.gd from docs/Personagens/<id>.png.
## Whenever the game shows a portrait of one of these characters it uses the image, never the 3D figure.
## Only visual; nothing in the simulation or the network.

## The two protagonists the player chooses between (T-369).
const PROTAGONISTS: Array[String] = ["male_protagonist", "female_protagonist"]
const DIR: String = "res://assets/ui/portraits/"
## Character ids (same ids as the future game/data/characters/<id>.tres registry).
const IDS: Array[String] = ["mechanic", "male_protagonist", "female_protagonist", "boss_kimono", "boss_yakuza",
	"boss_night_drift", "boss_veteran", "boss_punk_goth", "boss_suit"]


## T-367: facial expressions of each portrait (the bosses and the others have no 3D animation, only these faces):
## "talk" (speaking), "win", "lose", "angry"; the calm face is the base portrait. The dialogue uses taunt/angry/confident
## (T-313): `taunt` shows the winning smirk, `confident` and `neutral` the calm face.
const EXPRESSIONS: Array[String] = ["talk", "win", "lose", "angry"]
const ALIASES: Dictionary = {"taunt": "win", "confident": "", "neutral": "", "": ""}


## Portrait file for `id` with expression `expr` (see EXPRESSIONS / ALIASES); unknown expression = the calm portrait; "" if none.
static func expression_path(id: String, expr: String) -> String:
	var e: String = String(ALIASES.get(expr, expr))
	if e != "" and EXPRESSIONS.has(e):
		var p: String = DIR + id + "_" + e + ".png"
		if ResourceLoader.exists(p):
			return p
	return path(id)


## Portrait for the end of a race: the winning face or the losing face.
static func for_result(id: String, won: bool) -> String:
	return expression_path(id, "win" if won else "lose")


static func path(id: String) -> String:
	var p: String = DIR + id + ".png"
	return p if ResourceLoader.exists(p) else ""


static func has(id: String) -> bool:
	return path(id) != ""


## Texture of the portrait or null.
static func texture(id: String) -> Texture2D:
	var p: String = path(id)
	return load(p) as Texture2D if p != "" else null


## T-618: where the FACE is in a portrait, for the small square frames (duel band, compact plates): x and side in
## fractions of the width, y in fractions of the height. The bosses' busts are close-ups (face high and big); the
## common rivals are cut from full-body images (T-617), so their face sits lower and smaller.
const FACE_DEFAULT := Rect2(0.23, 0.09, 0.55, 0.55)
const FACE: Dictionary = {
	"trovao_rosa": Rect2(0.17, 0.22, 0.66, 0.66),
	"dragao_aco": Rect2(0.18, 0.15, 0.66, 0.66),
	"lua_cromada": Rect2(0.17, 0.086, 0.66, 0.66),
}


## Square face region (pixels) of the portrait at `path` (w x h); `fallback` for the portraits not listed in FACE.
static func face_region(path: String, w: float, h: float, fallback: Rect2 = FACE_DEFAULT) -> Rect2:
	var f: Rect2 = FACE.get(path.get_file().get_basename(), fallback) as Rect2
	return Rect2(w * f.position.x, h * f.position.y, w * f.size.x, w * f.size.y)
