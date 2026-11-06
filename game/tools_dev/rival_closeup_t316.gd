extends SceneTree
## T-316: close-up prints of the 3D boss (RivalFigure "rival1") in the duel studio, to place and check the lit
## cigarette. Needs a window (not --headless):
##   godot --path game --resolution 1920x1080 -s res://tools_dev/rival_closeup_t316.gd -- --out=PASTA
##     [--views=front,q34,left,right,body] [--quality=1] [--wait=90] [--tag=pc] [--markers=x,y,z;x,y,z]
## --markers = small spheres in head-bone space (debug of the mouth position). Files: <tag>_<view>.png.

var out: String = ""
var views: PackedStringArray = ["front", "q34", "left", "body"]
var quality: int = 1
var wait: int = 90
var tag: String = "pc"
var markers: Array[Vector3] = []
var fig: RivalFigure
var cam: Camera3D
var stage: DuelStage   # same studio as the duel opening (figure pose = DuelIntro.FIGURE_POS/YAW/SCALE)
var frame: int = 0
var vi: int = 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--views="):
			views = a.substr(8).split(",")
		elif a.begins_with("--quality="):
			quality = int(a.substr(10))
		elif a.begins_with("--wait="):
			wait = int(a.substr(7))
		elif a.begins_with("--tag="):
			tag = a.substr(6)
		elif a.begins_with("--markers="):
			for s in a.substr(10).split(";"):
				var c: PackedStringArray = s.split(",")
				markers.append(Vector3(float(c[0]), float(c[1]), float(c[2])))
	var settings: Node = root.get_node_or_null("Settings")
	if settings != null:
		settings.set("quality", quality)
	stage = DuelStage.new()
	root.add_child(stage)
	stage.build(quality)
	fig = RivalFigure.create("rival1")
	fig.quality = quality
	fig.position = Vector3(6.6, 0.0, 3.2)
	fig.rotation_degrees.y = -22.0
	fig.scale = Vector3.ONE * 1.08
	stage.add_child(fig)
	cam = Camera3D.new()
	cam.environment = stage.environment()
	cam.far = 160.0
	root.add_child(cam)
	cam.current = true


func _process(_dt: float) -> bool:
	frame += 1
	if frame == 2 and not markers.is_empty():
		var sk: Skeleton3D = fig.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var ba := BoneAttachment3D.new()
		sk.add_child(ba)
		ba.bone_name = "mixamorig_Head"
		for i in markers.size():
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.004
			sm.height = 0.008
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = [Color.GREEN, Color.CYAN, Color.MAGENTA, Color.YELLOW, Color.BLUE, Color.RED][i % 6]
			m.no_depth_test = true
			sm.material = m
			mi.mesh = sm
			mi.position = markers[i]
			ba.add_child(mi)
	if frame < 3:
		return false
	_aim(views[vi])
	if frame < wait:
		return false
	if frame == wait:
		return false                         # one more frame with the camera in place
	var img: Image = root.get_texture().get_image()
	var path: String = out.path_join("%s_%s.png" % [tag, views[vi]])
	img.save_png(path)
	print("CAPTURA ", path)
	vi += 1
	if vi >= views.size():
		return true
	frame = wait - 12                        # a few frames for the next view (smoke keeps running)
	return false


func _aim(view: String) -> void:
	var head: Vector3 = fig.head_point()
	var fwd: Vector3 = fig.global_transform.basis.z.normalized()
	var left: Vector3 = fig.global_transform.basis.x.normalized()
	var at: Vector3 = head + Vector3(0.0, 0.04, 0.0)
	var from: Vector3
	cam.fov = 30.0
	match view:
		"front":
			from = at + fwd * 0.75
		"q34":
			from = at + (fwd * 0.8 + left * 0.5).normalized() * 0.8
		"left":
			from = at + (left * 0.95 + fwd * 0.3).normalized() * 0.75
		"right":
			from = at + (-left * 0.95 + fwd * 0.3).normalized() * 0.75
		"body":
			at = head + Vector3(0.0, -0.35, 0.0)
			from = at + fwd * 2.6 + Vector3(0.0, 0.1, 0.0)
		_:
			from = at + fwd * 0.75
	cam.global_transform = Transform3D(Basis.looking_at(at - from, Vector3.UP), from)
