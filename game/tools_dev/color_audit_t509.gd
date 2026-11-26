extends RefCounted
## T-509: measures whether choosing a color / LED / neon in the garage really changes a mounted part.
## Pure inspection of the materials that end up on the part after the whole TruckNode pipeline
## (apply_variant -> DecoStyle -> AccessoryGlow -> ChromeMatcap -> LightPatterns). Used by
## tools_dev/audit_color_t509.gd (report) and tests/test_part_color_t509.gd.

## Colors compared for the structure: they differ in body, trim and lights.
const PROBE_COLORS: Array[String] = ["preto_ciano", "rosa_branco", "dourado_ambar", "branco_azul", "verde_dourado"]
## Light colors compared for the LED / neon grids.
const PROBE_LIGHTS: Array[String] = ["rosa", "verde", "azul"]
## Bodies/cabs tried in order until the part mounts.
const MOUNTS: Array = [["base", ""], ["alubox", ""], ["longo", ""], ["canter", ""], ["dump", ""], ["tarp", ""],
		["graneleira", ""], ["tanker", ""], ["leve", ""], ["pinkbox", ""], ["base", "americana"], ["base", "flat_wide"]]


## Area-weighted look of every visible surface of `nodes`: Array of {key, area, sig, rgb, src}.
## `src` = name of the material that came in the .glb (role: deco_body, deco_led ...).
static func surfaces(nodes: Array) -> Array:
	var out: Array = []
	for root in nodes:
		if not (root is Node3D) or not is_instance_valid(root):
			continue
		var k: int = 0
		for mi in (root as Node).find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.mesh == null or not m.visible or m.has_meta("part_lod") or _hidden_up(m, root):
				continue
			for s in m.mesh.get_surface_count():
				var src: Material = m.mesh.surface_get_material(s)
				var cur: Material = m.get_active_material(s)
				out.append({"key": "%d/%s/%d" % [k, m.name, s], "area": surface_area(m.mesh, s),
						"sig": mat_sig(cur), "rgb": mat_rgb(cur), "src": src.resource_name if src != null else ""})
			k += 1
	return out


static func _hidden_up(n: Node, stop: Node) -> bool:
	var p: Node = n
	while p != null and p != stop:
		if p is Node3D and not (p as Node3D).visible:
			return true
		p = p.get_parent()
	return false


static func surface_area(mesh: Mesh, s: int) -> float:
	if not (mesh is ArrayMesh) and not (mesh is PrimitiveMesh):
		return 0.0
	var arr: Array = mesh.surface_get_arrays(s)
	if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
		return 0.0
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var a: float = 0.0
	if idx.is_empty():
		for i in range(0, v.size() - 2, 3):
			a += (v[i + 1] - v[i]).cross(v[i + 2] - v[i]).length() * 0.5
	else:
		for i in range(0, idx.size() - 2, 3):
			a += (v[idx[i + 1]] - v[idx[i]]).cross(v[idx[i + 2]] - v[idx[i]]).length() * 0.5
	return a


## What the material looks like (color, texture, emission, shader colors). Two equal strings = same look.
static func mat_sig(mat: Material) -> String:
	if mat == null:
		return "null"
	if mat is ShaderMaterial:
		var sm: ShaderMaterial = mat as ShaderMaterial
		var p: Array = []
		for u in ["base_color", "color", "albedo", "tint", "lens", "matcap_tint"]:
			var val: Variant = sm.get_shader_parameter(u)
			if val != null:
				p.append("%s=%s" % [u, _fmt(val)])
		for u in ["matcap", "tex", "albedo_tex", "texture_albedo"]:
			var t: Variant = sm.get_shader_parameter(u)
			if t is Texture2D:
				p.append("%s=%s" % [u, (t as Texture2D).resource_path])
		return "S:%s|%s" % [sm.shader.resource_path if sm.shader != null else "", ",".join(p)]
	if mat is BaseMaterial3D:
		var b: BaseMaterial3D = mat as BaseMaterial3D
		var e: String = _fmt(b.emission * b.emission_energy_multiplier) if b.emission_enabled else "-"
		var tex: String = b.albedo_texture.resource_path if b.albedo_texture != null else ""
		return "B:%s|%s|%s|m%.2f" % [_fmt(b.albedo_color), tex, e, b.metallic]
	return "?:" + mat.get_class()


## Rough perceived color (0..1 rgb): albedo or shader color, plus emission.
static func mat_rgb(mat: Material) -> Color:
	if mat is ShaderMaterial:
		var sm: ShaderMaterial = mat as ShaderMaterial
		for u in ["base_color", "color", "albedo", "tint", "matcap_tint"]:
			var val: Variant = sm.get_shader_parameter(u)
			if val is Color:
				return val
		return Color(0.5, 0.5, 0.5)
	if mat is BaseMaterial3D:
		var b: BaseMaterial3D = mat as BaseMaterial3D
		return b.emission if b.emission_enabled else b.albedo_color
	return Color(0.5, 0.5, 0.5)


static func _fmt(v: Variant) -> String:
	if v is Color:
		var c: Color = v
		return "%.3f,%.3f,%.3f" % [c.r, c.g, c.b]
	return str(v)


## Fraction of the area (0..1) whose look differs between two `surfaces()` lists of the same part, and the
## area-weighted color distance (0..~1.7) of what changed.
static func diff(a: Array, b: Array) -> Dictionary:
	var by_key: Dictionary = {}
	for s in b:
		by_key[s["key"]] = s
	var tot: float = 0.0
	var changed: float = 0.0
	var dist: float = 0.0
	for s in a:
		tot += float(s["area"])
		var o: Dictionary = by_key.get(s["key"], {})
		if o.is_empty() or String(o["sig"]) != String(s["sig"]):
			changed += float(s["area"])
			if not o.is_empty():
				var ca: Color = s["rgb"]
				var cb: Color = o["rgb"]
				dist += float(s["area"]) * Vector3(ca.r - cb.r, ca.g - cb.g, ca.b - cb.b).length()
	return {"frac": changed / tot if tot > 0.0 else 0.0, "dist": dist / tot if tot > 0.0 else 0.0, "area": tot}


## Area share of each source material name (role) of a `surfaces()` list.
static func role_share(list: Array) -> Dictionary:
	var tot: float = 0.0
	var by: Dictionary = {}
	for s in list:
		tot += float(s["area"])
		var n: String = String(s["src"])
		by[n] = float(by.get(n, 0.0)) + float(s["area"])
	if tot > 0.0:
		for k in by:
			by[k] = float(by[k]) / tot
	return by


## Mounts `d` alone on `t` with `style` and returns its surfaces ([] = did not mount on this truck).
static func mount(t: TruckNode, d: PartDef, style: Dictionary) -> Array:
	var defs: Array[PartDef] = [d]
	t.apply_loadout(defs, {String(d.id): style} if not style.is_empty() else {})
	return surfaces(t._acc_nodes.get(String(d.id), []))
