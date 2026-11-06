class_name ClerkLook
extends SkeletonModifier3D
## T-323: turns the neck and head of a Mixamo rig towards a point (the menu camera), on top of the animation.
## `weight` 0..1 fades it in and out; the turn is split neck 40% / head 60% and limited to MAX_DEG, so a camera
## behind him never twists the neck. Face forward = +Z of the head bone (Mixamo, same as the Rival1).

const MAX_DEG: float = 50.0
const BONES: Array[String] = ["mixamorig_Neck", "mixamorig_Head"]
const SHARE: Array[float] = [0.4, 0.6]

var target: Vector3 = Vector3.ZERO
var weight: float = 0.0


func _process_modification_with_delta(_delta: float) -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null or weight <= 0.001:
		return
	var local_t: Vector3 = sk.global_transform.affine_inverse() * target
	for i in BONES.size():
		var b: int = sk.find_bone(BONES[i])
		if b < 0:
			continue
		var g: Transform3D = sk.get_bone_global_pose(b)
		var basis: Basis = g.basis.orthonormalized()
		var fwd: Vector3 = (basis * Vector3(0, 0, 1)).normalized()
		var to_t: Vector3 = (local_t - g.origin)
		if to_t.length() < 1e-4:
			continue
		to_t = to_t.normalized()
		var axis: Vector3 = fwd.cross(to_t)
		if axis.length() < 1e-5:
			continue
		var ang: float = minf(fwd.angle_to(to_t), deg_to_rad(MAX_DEG)) * SHARE[i] / (1.0 - (SHARE[0] if i == 1 else 0.0))
		ang *= weight
		var turned: Basis = Basis(axis.normalized(), ang) * basis
		var p: int = sk.get_bone_parent(b)
		var pb: Basis = sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis()
		sk.set_bone_pose_rotation(b, (pb.inverse() * turned).get_rotation_quaternion())
