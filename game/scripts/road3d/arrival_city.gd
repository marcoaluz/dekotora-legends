class_name ArrivalCity
extends Node3D
## T-195: the destination city after the finish line (only drawn; ArrivalLayout has the data). The road itself, its
## barriers, the ground and the viaduct piers go on by themselves (RoadMesh / TerrainPatch / ViaductPiers3D read
## TrackPath.end_m()). Here:
## - finish gantry at the line (FinishGantry, T-446: chrome towers, andons ゴール, checkered beam, sign of the language);
## - city blocks on both sides of the avenue (CityBlocks, the same lots, facades, neon and textured buildings of the
##   city route; coast: only the land side, the sea stays on the right);
## - lamps along the avenue (Roadside3D.extra_objects, the same lamps and light pools);
## - a gateway building straddling the avenue near the end of the drawn road (the avenue runs under it into the city),
##   the skyline of the city behind it and a wide ground disc under everything: no edge of the world, no black void.

const GATE_H: float = 46.0
const GATE_SPAN: float = 34.0
const APRON_IN: float = 340.0
const APRON_M: float = 2600.0

var block_count: int = 0          # tests / log
var skyline_count: int = 0
var path: TrackPath
var gantry: FinishGantry          # T-446
var _boxes: Array = []            # [Transform3D, Color] facade boxes (CityLook.facade)
var _dark: Array = []             # [Transform3D, Color] props colour (CityLook.props)


func build(path_: TrackPath, route_id: String, kind: StringName, tod: TimeOfDay, keep_out: Array, roadside: Roadside3D) -> void:
	path = path_
	var L: float = path.track.length_m
	var end: float = path.end_m()
	if end <= L + 1.0:
		return
	var deck: float = RoadMesh.deck_height(kind)
	_gantry(L, tod)
	var field := TerrainField.new(path, &"city", Vector2(L + ArrivalLayout.CITY_FROM_M, end - 40.0), keep_out, 195)
	field.deck = deck
	var blocks := CityBlocks.new()
	blocks.force_city = true
	blocks.sides = ArrivalLayout.city_sides(kind)
	add_child(blocks)
	blocks.build(field, tod, keep_out, 195 + route_id.hash() % 1000)
	block_count = blocks.building_count
	if roadside != null:
		var z: float = L + 24.0
		while z < end - ArrivalLayout.GATE_BEFORE_END_M - 20.0:
			for side in [-1.0, 1.0]:
				roadside.extra_objects.append({"z": z, "x": side * (RoadMesh.BARRIER_IN + 0.35) / Track.ROAD_HALF_WIDTH_M,
					"kind": "lamp_post"})
			z += ArrivalLayout.LAMP_EVERY_M
	_gate(end - ArrivalLayout.GATE_BEFORE_END_M, deck)
	_skyline(end, deck, tod)
	_apron(L, end, kind, deck, tod)
	_commit(tod)
	_limit_range(self)
	print("ARRIVAL_T195 %s fim=%.0f m continuacao=%.0f m predios=%d skyline=%d" % [route_id, end, end - L, block_count,
		skyline_count])


## T-446: finish gantry at the line (FinishGantry: chrome lattice towers, andons, checkered band, sign, bulbs).
func _gantry(z: float, tod: TimeOfDay) -> void:
	gantry = FinishGantry.new()
	add_child(gantry)
	gantry.build(path, z, tod, int(Settings.quality))


## Gateway building over the avenue: two towers beside the road joined by a bridge block above it; dark recess under
## the bridge so the avenue seems to go on into the city.
func _gate(z: float, deck: float) -> void:
	var b := Basis(Vector3.UP, path.yaw_at(z))
	var ground: float = -deck
	var wall := Color("#a7a299")
	wall.a = (3.0 + 0.5) / 16.0 + 0.5
	for side in [-1.0, 1.0]:
		var w: float = 24.0
		var lat: float = side * (GATE_SPAN * 0.5 + w * 0.5)
		var h: float = GATE_H + deck + (8.0 if side > 0.0 else 0.0)
		var p: Vector3 = path.world_point(z, lat / Track.ROAD_HALF_WIDTH_M, ground + h * 0.5)
		_boxes.append([Transform3D(b * Basis.from_scale(Vector3(w, h, 30.0)), p), wall])
	var bridge_h: float = GATE_H - 9.0
	var pb: Vector3 = path.world_point(z, 0.0, 9.0 + bridge_h * 0.5)
	var upper := Color("#8e939a")
	upper.a = (5.0 + 0.5) / 16.0
	_boxes.append([Transform3D(b * Basis.from_scale(Vector3(GATE_SPAN + 0.5, bridge_h, 26.0)), pb), upper])
	var ceil_p: Vector3 = path.world_point(z + 4.0, 0.0, 8.7)              # underside of the bridge (dark)
	_dark.append([Transform3D(b * Basis.from_scale(Vector3(GATE_SPAN, 0.6, 34.0)), ceil_p), Color("#1c1d21")])
	for side in [-1.0, 1.0]:                                           # inner walls of the passage
		var pw: Vector3 = path.world_point(z + 4.0, side * (GATE_SPAN * 0.5 - 0.3) / Track.ROAD_HALF_WIDTH_M, 4.5)
		_dark.append([Transform3D(b * Basis.from_scale(Vector3(0.6, 9.0, 34.0)), pw), Color("#2a2b30")])
	var back: Vector3 = path.world_point(z + 20.0, 0.0, 4.5)            # far end of the underpass: the road goes on in the dark
	_dark.append([Transform3D(b * Basis.from_scale(Vector3(GATE_SPAN, 9.4, 0.6)), back), Color("#0d0e11")])


## The skyline of the destination city behind the gateway (the same towers as the city route, docs/Modelos/Cidade).
func _skyline(end: float, deck: float, tod: TimeOfDay) -> void:
	var mesh: ArrayMesh = CityModels.skyline_mesh(tod)
	if mesh == null:
		return
	var c: Vector3 = path.center_at(end)
	var f: Vector3 = path.forward_at(end)
	var r: Vector3 = path.right_at(end)
	var spots: Array = [[520.0, 0.0, 0.0], [760.0, -420.0, 1.9], [700.0, 430.0, 3.6]]
	for s in spots:
		var p: Vector3 = c + f * float(s[0]) + r * float(s[1])
		p.y = c.y - deck - 6.0
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.transform = Transform3D(Basis(Vector3.UP, path.yaw_at(end) + float(s[2])) * Basis.from_scale(Vector3.ONE * CityModels.SKYLINE_SCALE), p)
		add_child(mi)
		skyline_count += 1


## Wide flat ground around the arrival, following the drawn road (not one flat disc: the routes climb and drop, a
## disc at the height of the end cut through the hills of the mountain route). Strips from the edge of the terrain grid
## (TerrainPatch, 345 m) out to APRON_M on each side of the runout, plus a cap ahead of the end of the road, a little
## below the ground (coast: below the sea, which covers it). Beyond the terrain the camera sees ground fading into the
## fog, not the dark bottom of the sky.
func _apron(L: float, end: float, kind: StringName, deck: float, tod: TimeOfDay) -> void:
	var drop: float = deck + (6.0 if kind == &"coast" else 1.5)
	var col: Color = Color(0.0, 0.0, 1.0, 1.0) if kind == &"city" else Color(0.0, 0.25, 0.0, 1.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(col)
	st.set_normal(Vector3.UP)
	var lats: Array = [[-APRON_M, -APRON_IN]] if kind == &"coast" else [[-APRON_M, -APRON_IN], [APRON_IN, APRON_M]]
	var z: float = L
	while z < end:
		var z2: float = minf(z + 40.0, end)
		for lr in lats:
			var a: Vector3 = path.world_point(z, float(lr[0]) / Track.ROAD_HALF_WIDTH_M, -drop)
			var b: Vector3 = path.world_point(z, float(lr[1]) / Track.ROAD_HALF_WIDTH_M, -drop)
			var c: Vector3 = path.world_point(z2, float(lr[1]) / Track.ROAD_HALF_WIDTH_M, -drop)
			var d: Vector3 = path.world_point(z2, float(lr[0]) / Track.ROAD_HALF_WIDTH_M, -drop)
			_quad_up(st, a, b, c, d)
		z = z2
	var e: Vector3 = path.center_at(end) + Vector3.DOWN * drop          # cap ahead of the end of the road
	var f: Vector3 = path.forward_at(end)
	var r: Vector3 = path.right_at(end)
	_quad_up(st, e - r * APRON_M - f * 20.0, e + r * APRON_M - f * 20.0, e + r * APRON_M + f * APRON_M, e - r * APRON_M + f * APRON_M)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = ScenicShaders.terrain(tod)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Quad a-b-c-d (a/b at the near edge, left to right) facing up whatever the winding: Godot's front face is clockwise.
func _quad_up(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var up: bool = (b - a).cross(d - a).y > 0.0
	for v in ([a, b, c, a, c, d] if not up else [a, c, b, a, d, c]):
		st.add_vertex(v)


func _commit(tod: TimeOfDay) -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	_multi(box, _boxes, CityLook.facade(tod))
	_multi(box, _dark, CityLook.props())


func _multi(mesh: Mesh, items: Array, mat: Material) -> void:
	if items.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_transform(i, items[i][0])
		mm.set_instance_color(i, items[i][1])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Nothing of the destination city is drawn from the middle of the route (it cost +40-50 draw calls there): every
## piece without its own range stops at VIEW_M (distance to the centre of its box; the skyline goes farther).
const VIEW_M: float = 1700.0
const SKYLINE_VIEW_M: float = 3200.0
func _limit_range(n: Node) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D:
			var g: GeometryInstance3D = c
			if g.visibility_range_end <= 0.0:
				var sky: bool = g is MeshInstance3D and (g as MeshInstance3D).mesh != null \
					and (g as MeshInstance3D).mesh.resource_name == CityModels.SKYLINE
				g.visibility_range_end = SKYLINE_VIEW_M if sky else VIEW_M
		_limit_range(c)
