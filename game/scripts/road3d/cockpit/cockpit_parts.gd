class_name CockpitParts
extends Node3D
## T-391: the installed interior parts (InteriorParts: seat, instrument cluster, centre console, hanging CB radio; T-416:
## velvet seat, tasselled chandelier, dragon gear knob) inside
## the first-person cab, placed by CockpitFit on the cab's own measurements, and the game's readouts (CockpitDisplay):
## speed and gear on the installed cluster, or a gear window on the T-348 drawn dials when no cluster is installed.
## The steering wheel part is built by CockpitDriver (it turns with the hands). Child of the CockpitView: visible only
## while the camera is inside (race) or in the garage "ver por dentro". Baixa (q = 0) loads the light LOD1 models.

const GEAR_PX := Vector2(512, 240)        # gear window on the drawn dial face (CockpitDials pixels, between the dials)
const GEAR_SIZE := Vector2(0.034, 0.030)

var fit: Dictionary = {}                   # slot -> part id
var placed: Dictionary = {}                # slot -> [MeshInstance3D, ...]
var readouts: Array[MeshInstance3D] = []
var tris: int = 0
var surfaces: int = 0
var _shader: Shader
## T-416: the tasselled chandelier part hangs from this pivot (CockpitView swings it like the T-234 chandelier) and its
## lantern is the cab lamp (`lamp`, cab space; ZERO = no chandelier part).
var chandelier: Node3D
var lamp := Vector3.ZERO


## Loads the model of `part_id` for the quality: [mesh, colour texture, roughness] ([] when missing).
static func load_model(part_id: String, q: int) -> Array:
	var path: String = InteriorParts.model_path(part_id, q)
	if path == "" or not ResourceLoader.exists(path):
		return []
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return []
	var root: Node = ps.instantiate()
	var mesh: Mesh = null
	var tex: Texture2D = null
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi.mesh != null:
			mesh = mi.mesh
			var m: BaseMaterial3D = mi.mesh.surface_get_material(0) as BaseMaterial3D
			if m != null:
				tex = m.albedo_texture
			break
	root.free()
	if mesh == null:
		return []
	var rough: float = float((InteriorParts.info(part_id).get("textures", {}) as Dictionary).get("rough_mean", 0.5))
	return [mesh, tex, rough]


static func mesh_tris(m: Mesh) -> int:
	var t: int = 0
	for s in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(s)
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		t += (idx as PackedInt32Array).size() / 3 if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return t


## Builds everything (call once from CockpitView.setup, before look.set_cab).
func build(lay: Dictionary, look: CockpitLook, fit_: Dictionary, q: int) -> void:
	name = "InteriorParts"
	fit = fit_
	_shader = CockpitDisplay.new_shader()
	var xfs: Dictionary = CockpitFit.place_all(lay, fit)
	for slot in xfs:
		var id: String = String(fit[slot])
		var md: Array = load_model(id, q)
		if md.is_empty():
			continue
		var info: Dictionary = InteriorParts.info(id)
		var keyed: bool = bool(info.get("look_keys", false))     # T-416: one surface per CockpitLook key
		var mat: ShaderMaterial = null if keyed else look.textured("part_" + InteriorParts.model_id(id), md[1], float(md[2]))
		var list: Array = []
		var k: int = 0
		for xf in xfs[slot]:
			var mi := MeshInstance3D.new()
			mi.name = "%s_%d" % [InteriorParts.model_id(id), k]
			mi.mesh = md[0]
			mi.transform = xf
			if keyed:
				for si in (md[0] as Mesh).get_surface_count():
					var sm: Material = (md[0] as Mesh).surface_get_material(si)
					mi.set_surface_override_material(si, look.mat(sm.resource_name if sm != null else "dash"))
			else:
				mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.set_meta("part", id)
			if InteriorParts.kind(id) == "chandelier":            # T-416: hangs from a pivot at the hook (it swings)
				chandelier = Node3D.new()
				chandelier.name = "ChandelierPart"
				chandelier.position = xf.origin
				add_child(chandelier)
				mi.transform = Transform3D(xf.basis, Vector3.ZERO)
				chandelier.add_child(mi)
				var la: Array = info.get("lamp", [0.0, -0.18, 0.0]) as Array
				lamp = xf * Vector3(float(la[0]), float(la[1]), float(la[2]))
			else:
				add_child(mi)
			list.append(mi)
			tris += mesh_tris(md[0])
			surfaces += 1
			k += 1
		placed[slot] = list
	if placed.has(InteriorParts.CLUSTER):
		var cl: MeshInstance3D = (placed[InteriorParts.CLUSTER] as Array)[0]
		for r in CockpitDisplay.LAYOUTS.get(InteriorParts.display(String(fit[InteriorParts.CLUSTER])), []):
			var ro: MeshInstance3D = CockpitDisplay.make(_shader, int(r[0]), String(r[1]), r[2], r[3], r[4])
			cl.add_child(ro)
			readouts.append(ro)
	else:                                                   # T-348 drawn dials: a gear window between them
		var fr: Array = CockpitShell.face_frame(lay)
		var c: Vector3 = CockpitShell.face_point(fr, GEAR_PX)
		var ro: MeshInstance3D = CockpitDisplay.make(_shader, CockpitDisplay.BOX, "gear", c + (fr[3] as Vector3) * 0.002,
				fr[3], GEAR_SIZE)
		ro.set_meta("factory", true)
		add_child(ro)
		readouts.append(ro)
	surfaces += readouts.size()
	tris += readouts.size() * 2
	feed(0.0, 0, 700.0, 0.0, 0.9, false)


## One frame of the readouts.
func feed(kmh: float, gear: int, rpm: float, rpm01: float, red01: float, lights: bool) -> void:
	for ro in readouts:
		CockpitDisplay.feed(ro, kmh, gear, rpm, rpm01, red01, lights)


## The readout that shows `what` ("speed" | "rpm" | "gear"), or null.
func readout(what: String) -> MeshInstance3D:
	for ro in readouts:
		if String(ro.get_meta("what", "")) == what:
			return ro
	return null
