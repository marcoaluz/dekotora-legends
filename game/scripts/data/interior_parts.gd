class_name InteriorParts
extends RefCounted
## T-391: cab interior parts (seat, steering wheel, instrument cluster, centre console, hanging ornament). Pure code: the
## GameState, the garage, the race and the tests read the slots and models from here. These parts are NOT mounted on
## the outside of the truck (no `accessory_id`: TruckNode.apply_loadout skips them); the first-person cab (CockpitView,
## race camera inside or the garage "ver por dentro") builds them from `fit_of(installed)`.
## Empty slot = the factory interior of T-348 (wheel_t348, the kit seat, the drawn dials): nothing changes for anyone
## who never installs one. The T-390 parts are `shop_hidden` with FLAG (only the rival editor shows them); the T-416 ones
## (velvet seat, tasselled chandelier, dragon gear knob) are SHOP parts. T-416 models carry their materials as CockpitLook
## keys (".json" "look_keys": true): one surface per key, no texture.

const FLAG := "interior_t391"
const SEAT := "int_seat"
const WHEEL := "int_wheel"
const CLUSTER := "int_cluster"
const CONSOLE := "int_console"
const HANG := "int_hang"
const SHIFT := "int_shift"                 # T-416: gear knob on the lever
## Slots in the order of the garage list (the GameState.SLOT_ORDER keeps the same order).
const SLOTS: Array[String] = [SEAT, WHEEL, CLUSTER, CONSOLE, HANG, SHIFT]
const DIR := "res://assets/vehicles/dekotora/interior/meshy/"
const DIR_T416 := "res://assets/vehicles/dekotora/interior/meshy_t416/"
## Part id -> model id (the .glb in DIR, its .json and lod/<model>_lod1.glb) and the kind of mount (CockpitFit).
const MODELS: Dictionary = {
	"int_seat_t390": {"model": "seat_t390", "kind": "seat"},
	"int_steer_t390": {"model": "steer_t390", "kind": "wheel"},
	"int_cluster_digital_t390": {"model": "cluster_digital_t390", "kind": "cluster", "display": "digital"},
	"int_cluster_hybrid_t390": {"model": "cluster_hybrid_t390", "kind": "cluster", "display": "hybrid"},
	"int_console_t390": {"model": "dash_t390", "kind": "console"},
	"int_cb_radio_t390": {"model": "cb_radio_t390", "kind": "hang"},
	"int_seat_velvet_t416": {"model": "seat_velvet_t416", "kind": "seat", "dir": DIR_T416},
	"int_chandelier_t416": {"model": "chandelier_t416", "kind": "chandelier", "dir": DIR_T416},
	"int_shift_dragon_t416": {"model": "shifter_dragon_t416", "kind": "shifter", "dir": DIR_T416},
}
const T416: Array[String] = ["int_seat_velvet_t416", "int_chandelier_t416", "int_shift_dragon_t416"]


static func is_slot(slot: String) -> bool:
	return slot in SLOTS


static func is_interior(d: PartDef) -> bool:
	return d != null and is_slot(String(d.slot))


static func has_model(part_id: String) -> bool:
	return MODELS.has(part_id)


## Only the interior slots of an "installed" dictionary (slot -> part id), and only parts with a model.
static func fit_of(installed: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for s in SLOTS:
		var id: String = String(installed.get(s, ""))
		if has_model(id):
			out[s] = id
	return out


## Same from a list of PartDefs (garage preview loadout).
static func fit_of_defs(defs: Array) -> Dictionary:
	var inst: Dictionary = {}
	for d in defs:
		var pd: PartDef = d as PartDef
		if is_interior(pd):
			inst[String(pd.slot)] = String(pd.id)
	return fit_of(inst)


static func model_id(part_id: String) -> String:
	return String((MODELS.get(part_id, {}) as Dictionary).get("model", ""))


static func kind(part_id: String) -> String:
	return String((MODELS.get(part_id, {}) as Dictionary).get("kind", ""))


static func display(part_id: String) -> String:
	return String((MODELS.get(part_id, {}) as Dictionary).get("display", ""))


## Folder of the model files (T-390 in DIR, T-416 in DIR_T416).
static func dir_of(part_id: String) -> String:
	return String((MODELS.get(part_id, {}) as Dictionary).get("dir", DIR))


## .glb of the part for the quality: Baixa (q = 0, weak phones) takes the light LOD1 of T-390.
static func model_path(part_id: String, q: int) -> String:
	var m: String = model_id(part_id)
	if m == "":
		return ""
	var d: String = dir_of(part_id)
	return d + "lod/" + m + "_lod1.glb" if q <= 0 else d + m + ".glb"


static func info_path(part_id: String) -> String:
	var m: String = model_id(part_id)
	return dir_of(part_id) + m + ".json" if m != "" else ""


## Metadata of the model (size, aabb, roughness...) from the T-390 .json.
static func info(part_id: String) -> Dictionary:
	var p: String = info_path(part_id)
	if p == "" or not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


## Debug / screenshots: `--interior-parts=all` or `--interior-parts=id,id` puts parts in the cab without the profile
## (never saved). Returns the slot -> id dictionary (empty without the flag).
static func forced_from_args(args: PackedStringArray) -> Dictionary:
	for a in args:
		if a.begins_with("--interior-parts="):
			var v: String = a.substr(17)
			var ids: Array = []
			if v == "all":
				ids = ["int_seat_t390", "int_steer_t390", "int_cluster_digital_t390", "int_console_t390", "int_cb_radio_t390"]
			elif v == "hybrid":
				ids = ["int_seat_t390", "int_steer_t390", "int_cluster_hybrid_t390", "int_console_t390", "int_cb_radio_t390"]
			elif v == "t416":
				ids = Array(T416)
			else:
				ids = Array(v.split(","))
			var inst: Dictionary = {}
			for id in ids:
				for s in SLOTS:
					if _slot_of_model(String(id)) == s:
						inst[s] = String(id)
			return fit_of(inst)
	return {}


static func _slot_of_model(part_id: String) -> String:
	match kind(part_id):
		"seat":
			return SEAT
		"wheel":
			return WHEEL
		"cluster":
			return CLUSTER
		"console":
			return CONSOLE
		"hang", "chandelier":
			return HANG
		"shifter":
			return SHIFT
	return ""


## T-416: slot of a part id from its kind (also for the tests).
static func slot_of(part_id: String) -> String:
	return _slot_of_model(part_id)
