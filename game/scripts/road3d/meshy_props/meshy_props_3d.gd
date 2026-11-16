class_name MeshyProps3D
extends Node3D
## T-427: the Meshy props of the T-420 (signs and stage objects) beside the road, only visual and deterministic.
## Built LAST among the scenery builders (it looks at what is already there: MeshyPropClear). Where: MeshyPropLayout
## (plan per route in MeshyPropThemes). Drawing: one MultiMesh per group and model, two when there is a LOD1 (the
## detailed one up to MeshyPropCatalog.lod_m, the light one from there to the model cull distance); the group is
## small (< 20 m), so the distance of the node is the distance of its pieces. Faces of the signs: MeshyPropFaces.
## Quality: low shows tier 0 only and culls 30 % earlier; medium tier <= 1; high/ultra everything, 25 % farther.
## `--no-meshy-props` turns it off (before/after prints and costs).

var layout: MeshyPropLayout
var faces: MeshyPropFaces
var nodes: int = 0                      # MultiMeshInstance3D created (tests / --fps-log)
var shown: int = 0                      # pieces drawn at this quality
var build_ms: float = 0.0
var phase_ms: Array = []                # allowed cells, scan, layout, meshes, faces


static func enabled() -> bool:
	return not "--no-meshy-props" in OS.get_cmdline_user_args()


## Loads the models of the route on a thread while the rest of the scenery is built (call early).
static func prefetch(route_id: String) -> void:
	if enabled():
		MeshyPropCatalog.prefetch(MeshyPropThemes.models_of(route_id))


## `scan_root`: the scene with everything else already built. `ctx`: route_id, kind, tod, quality, tunnels, bridges,
## field, overpass_out, pole_runs, wire_lane, places (all optional except route_id/kind/tod).
func build(path: TrackPath, scan_root: Node, ctx: Dictionary) -> void:
	var t0: int = Time.get_ticks_usec()
	name = "MeshyProps3D"
	var quality: int = int(ctx.get("quality", 1))
	var tod: TimeOfDay = ctx["tod"]
	layout = MeshyPropLayout.new()
	layout.path = path
	layout.route_id = String(ctx["route_id"])
	layout.kind = ctx["kind"]
	layout.tunnels = ctx.get("tunnels", [] as Array[Vector2])
	layout.bridges = ctx.get("bridges", [] as Array[Vector2])
	layout.field = ctx.get("field", null)
	layout.overpass_out = ctx.get("overpass_out", [])
	layout.pole_runs = ctx.get("pole_runs", [])
	layout.wire_lane = ctx.get("wire_lane", Callable())
	var clear := MeshyPropClear.new()
	clear.debug = "--meshy-log" in OS.get_cmdline_user_args()
	clear.allowed = MeshyPropClear.cells_for(layout)
	var ta: int = Time.get_ticks_usec()
	clear.scan(scan_root, self)
	var t1: int = Time.get_ticks_usec()
	layout.clear = clear
	layout.build()
	var t2: int = Time.get_ticks_usec()
	_draw(quality)
	var t3: int = Time.get_ticks_usec()
	faces = MeshyPropFaces.new()
	faces.root = self
	faces.tod = tod
	faces.quality = quality
	faces.places = ctx.get("places", PackedStringArray())
	faces.length_m = path.track.length_m
	faces.build(layout.items)
	build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	phase_ms = [float(ta - t0) / 1000.0, float(t1 - ta) / 1000.0, float(t2 - t1) / 1000.0, float(t3 - t2) / 1000.0, build_ms - float(t3 - t0) / 1000.0]
	if "--meshy-check" in OS.get_cmdline_user_args():
		print(check_clear(scan_root))
	if "--fps-log" in OS.get_cmdline_user_args() or "--meshy-log" in OS.get_cmdline_user_args():
		print(summary())
		print("MESHY_T427 motivos=", layout.reasons, " recusados=", layout.refused, " varredura=", layout.clear.counts, " fases_ms=", phase_ms)


## T-427 check (needs the real renderer: MultiMesh data): scans the scene again, without the spot filter, and
## counts the pieces that touch anything that is not vegetation (or vegetation that was not cleared).
func check_clear(scan_root: Node) -> String:
	var c := MeshyPropClear.new()
	c.debug = true
	c.scan(scan_root, self)
	var bad: PackedStringArray = PackedStringArray()
	var ok: int = 0
	for it in layout.items:
		var bx: AABB = (it["xf"] as Transform3D) * MeshyPropCatalog.box(String(it["id"]))
		var q: Dictionary = c.query(bx, 0.05)
		if int(q["hard"]) > 0 or (q["soft"] as PackedInt32Array).size() > 0:
			bad.append("%s@%.0f<%s>" % [String(it["id"]), float(it["z"]), ",".join(c.last_hits)])
		else:
			ok += 1
	return "MESHY_CHECK ok=%d encostados=%d %s" % [ok, bad.size(), " ".join(bad)]


func summary() -> String:
	var per: Dictionary = {}
	for g in layout.groups:
		per[g["name"]] = int(per.get(g["name"], 0)) + 1
	var where: PackedStringArray = PackedStringArray()
	for g in layout.groups:
		where.append("%s@%.0f%s%.1f" % [g["name"], float(g["z"]), "L" if float(g["side"]) < 0.0 else "R", float(g["lat"])])
	return "MESHY_T427 grupos=%s pecas=%d desenhadas=%d nos=%d rotulos=%d recusados=%d limpos=%d ms=%.1f lugares=%s" % [
		str(per), layout.items.size(), shown, nodes, faces.labels if faces != null else 0, layout.refused.size(),
		int(layout.clear.counts["cleared"]), build_ms, ";".join(where)]


func _draw(quality: int) -> void:
	var q: int = mini(quality, 2)
	var by_key: Dictionary = {}                     # "group|id" -> Array[Transform3D]
	for it in layout.items:
		if int(it["tier"]) > q:
			continue
		var key: String = "%d|%s" % [int(it["group"]), String(it["id"])]
		if not by_key.has(key):
			by_key[key] = []
		by_key[key].append(it["xf"])
		shown += 1
	var lod: float = MeshyPropCatalog.lod_m(quality)
	for key in by_key:
		var id: String = String(key).get_slice("|", 1)
		var view: float = MeshyPropCatalog.view_m(id, quality)
		var near: Mesh = MeshyPropCatalog.mesh(id)
		var far: Mesh = MeshyPropCatalog.mesh_far(id)
		var big: bool = MeshyPropCatalog.size(id).y > 1.5 and quality >= 2
		if far == null or lod >= view:
			_multi(near, by_key[key], 0.0, view, big)
		else:
			_multi(near, by_key[key], 0.0, lod, big)
			_multi(far, by_key[key], lod, view, false)


func _multi(mesh: Mesh, xforms: Array, begin: float, end: float, shadow: bool) -> void:
	if mesh == null or mesh.get_surface_count() == 0 or xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_begin = begin
	mi.visibility_range_end = end
	if begin > 0.0:
		mi.visibility_range_begin_margin = 6.0
	mi.visibility_range_end_margin = 6.0
	mi.name = "Meshy_" + String(mesh.resource_name).get_file().get_basename()
	add_child(mi)
	nodes += 1
