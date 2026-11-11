class_name CharacterLook
extends SkeletonModifier3D
## T-368: turns the neck and head of ANY rigged character towards a point (the camera, the truck), on top of the
## animation. Generalises ClerkLook (Mixamo bones): here the bones and the "face forward" direction are read from the
## skeleton itself. Face forward = from the head bone to the helper bone `fwd_bone` in the rest pose (Meshy rig:
## `headfront` sits in front of the head). `weight` 0..1 fades it; the turn is split neck 40% / head 60% and limited to
## MAX_DEG so a camera behind him never twists the neck. Only visual.

const MAX_DEG: float = 55.0
var bones: Array[String] = ["neck", "Head"]
var share: Array[float] = [0.4, 0.6]
var head_bone: String = "Head"
var fwd_bone: String = "headfront"

var target: Vector3 = Vector3.ZERO
var weight: float = 0.0
var _fwd_rest: Vector3 = Vector3.ZERO     # rest-pose face direction, in skeleton space
var _has_rest: bool = false


func _rest_direction(sk: Skeleton3D) -> void:
	_has_rest = true
	var h: int = sk.find_bone(head_bone)
	var f: int = sk.find_bone(fwd_bone)
	if h < 0 or f < 0:
		_fwd_rest = Vector3(0, 0, 1)
		return
	var d: Vector3 = sk.get_bone_global_rest(f).origin - sk.get_bone_global_rest(h).origin
	_fwd_rest = d.normalized() if d.length() > 1e-6 else Vector3(0, 0, 1)


func _process_modification_with_delta(_delta: float) -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null or weight <= 0.001:
		return
	if not _has_rest:
		_rest_direction(sk)
	var local_t: Vector3 = sk.global_transform.affine_inverse() * target
	for i in bones.size():
		var b: int = sk.find_bone(bones[i])
		if b < 0:
			continue
		var g: Transform3D = sk.get_bone_global_pose(b)
		var rest_basis: Basis = sk.get_bone_global_rest(b).basis.orthonormalized()
		var basis: Basis = g.basis.orthonormalized()
		var fwd: Vector3 = (basis * (rest_basis.inverse() * _fwd_rest)).normalized()
		var to_t: Vector3 = local_t - g.origin
		if to_t.length() < 1e-4:
			continue
		to_t = to_t.normalized()
		var axis: Vector3 = fwd.cross(to_t)
		if axis.length() < 1e-5:
			continue
		var ang: float = minf(fwd.angle_to(to_t), deg_to_rad(MAX_DEG)) * share[i] / (1.0 - (share[0] if i == 1 else 0.0))
		ang *= weight
		var turned: Basis = Basis(axis.normalized(), ang) * basis
		var p: int = sk.get_bone_parent(b)
		var pb: Basis = sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis()
		sk.set_bone_pose_rotation(b, (pb.inverse() * turned).get_rotation_quaternion())
