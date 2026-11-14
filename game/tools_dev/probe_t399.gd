extends SceneTree
## T-399: sonda das pecas exclusivas dos chefes (e de pecas da loja de referencia): geometria (triangulos virados com o
## lugar, z-fighting com o lugar e os materiais) e encaixe de cada peca SOZINHA no caminhao (PartOverlap + zonas, o mesmo
## juiz do test_part_overlap_scene_t373). Uso (raiz do projeto):
##   godot --headless --path game -s res://tools_dev/probe_t399.gd -- [--ids=a,b] [--body=base] [--cab=chata] [--geo] [--fit]

const OV := preload("res://tests/test_part_overlap_scene_t373.gd")


func _initialize() -> void:
	var ids: Array = []
	var body: String = "base"
	var cab: String = "chata"
	var geo: bool = false
	var fit: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--body="):
			body = a.get_slice("=", 1)
		elif a.begins_with("--cab="):
			cab = a.get_slice("=", 1)
		elif a == "--geo":
			geo = true
		elif a == "--fit":
			fit = true
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	if ids.is_empty():
		for e in cat.data.get("accessories", []):
			if (e as Dictionary).has("boss_t399"):
				ids.append(String(e["id"]))
	if geo:
		for id in ids:
			var e: Dictionary = cat.entry(id)
			if String(e.get("fit", "")) in ["skirt", "underglow"]:
				continue
			var n: Node3D = cat.instantiate(id)
			var tris: Array = []
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, n)))
			var w: Dictionary = MeshAudit.winding(tris)
			var cp: Dictionary = MeshAudit.coplanar(tris)
			print("GEO %s tris=%d virados=%d em %s | coplanar mixed=%d %s em %s" % [id, tris.size(), w["flipped"], w["flipped_box"],
				cp["mixed"], cp["by_mat"], cp["where"]])
			n.free()
	_fit_args = {"fit": fit, "ids": ids, "body": body, "cab": cab}
	if not fit:
		quit()


var _fit_args: Dictionary = {}
var _frames: int = 0


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	var ids: Array = _fit_args["ids"]
	var body: String = _fit_args["body"]
	var cab: String = _fit_args["cab"]
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	if true:
		var gs: Node = root.get_node("GameState")
		var t: TruckNode = OV.make_truck(body, cab)
		for id in ids:
			var d: PartDef = gs.part(id)
			if d == null or not PartRules.fits(d, body, cab):
				print("FIT %s: nao cabe pela regra em %s/%s" % [id, body, cab])
				continue
			var defs: Array[PartDef] = [d]
			var f: PackedVector3Array = OV.mount(t, defs)[id]
			var solid: PartOverlap.Solid = OV.truck_solid(t)
			var r: Dictionary = PartOverlap.against(f, solid)
			var wheel: bool = TruckWheels.is_wheel_part(cat.entry(d.accessory_id))
			var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f, wheel)
			print("FIT %s em %s/%s: %s | %s %s entra %.3f cruza %.3f folga %s zonas %s" % [id, cab, body, OV.judge(d, r, zones),
				r["verdict"], r["severity"], r["depth_max"], r["cross_depth"], r["gap"], zones])
			OV.unmount(t, defs)
		OV.drop_truck(t)
	return true
