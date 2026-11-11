class_name CharacterProp
extends RefCounted
## T-365: puts a small prop (the snack bag) in a character's hand with a BoneAttachment3D, so it follows the hand
## through every clip. The prop is optional: without it every clip is still correct (the hand just holds nothing).
## Only visual; nothing in the simulation or the network.

## Snack bag held in the LEFT hand of the mechanic (Meshy "Snack Bag Prop 3D", 1500 triangles, 26 cm).
## `bone` = Skeleton3D bone; `pos` = offset in metres (rotated with the bone), `rot_deg` = rotation in degrees (tuned on screen).
const SNACK: Dictionary = {
	"scene": "res://assets/characters/oyassan/props/snack_bag.glb",
	"bone": "LeftHand",
	"pos": Vector3(0.0, 0.10, 0.0),
	"rot_deg": Vector3(0.0, 0.0, 90.0),
	"name": "SnackBagMount",
}


## Mounts `spec` (like SNACK) on the skeleton found inside `model`. Returns the mount node or null (no skeleton, no
## bone or missing file: the character keeps working without the prop).
static func attach(model: Node3D, spec: Dictionary) -> BoneAttachment3D:
	var found: Array[Node] = model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty():
		return null
	var sk: Skeleton3D = found[0] as Skeleton3D
	var bone: String = String(spec.get("bone", ""))
	if sk.find_bone(bone) < 0:
		return null
	var path: String = String(spec.get("scene", ""))
	if not ResourceLoader.exists(path):
		return null
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return null
	var mount := BoneAttachment3D.new()
	mount.name = String(spec.get("name", "PropMount"))
	mount.bone_name = bone
	sk.add_child(mount)
	var prop: Node3D = ps.instantiate() as Node3D
	prop.name = "Prop"
	# The Meshy skeleton is in centimetres (Skeleton3D scale 0.01): undo it so `pos` is in metres and the prop keeps its size.
	var k: float = 1.0
	if sk.is_inside_tree():
		k = maxf(sk.global_transform.basis.get_scale().x, 0.0001)
	prop.scale = Vector3.ONE / k
	prop.position = (spec.get("pos", Vector3.ZERO) as Vector3) / k
	var r: Vector3 = spec.get("rot_deg", Vector3.ZERO) as Vector3
	prop.rotation_degrees = r
	mount.add_child(prop)
	return mount
