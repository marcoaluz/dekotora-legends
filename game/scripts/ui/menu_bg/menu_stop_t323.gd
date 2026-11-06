class_name MenuStopT323
extends RefCounted
## T-323: the detailed pieces of the menu yard made from the free packs of docs/Referencias/Menu - Objetos and the
## "Homem" of docs/Modelos (blender/scripts/build_t323_menu.py): the freight booth (Fretes) with the clerk inside, and
## the drive-in shop front behind the route-map table (Campaign) with shelves full of goods, the terrace table, stools,
## ashtray with a lit cigarette (smoke), the paper road map of Kantō (the real campaign roads in red marker) and the
## pendant lamp (the terrace bits are in MenuStopTerrace). Materials are made here by name (the .glb files carry no images). `-- --no-t323` = the old boxes.

const DIR := "res://assets/scenery/menu_t323/"
const TEX := "res://assets/textures/menu_t323/"
const BOOTH_GLB := DIR + "freight_booth.glb"
const STORE_GLB := DIR + "store_front.glb"
const LAYOUT := DIR + "layout.json"
const NOTO := "res://assets/fonts/NotoSansJP.ttf"
## Booth in the yard: front centre on the ground (front faces -Z, like the old counter at OFFICE_Z).
const BOOTH_AT := Vector3(-7.4, 0.0, 15.0)
const BOOTH_RY: float = 0.0
## Shop front origin: the glass line of the store (MenuStopBuild.STORE_X) at z = -2.
const STORE_Z: float = -2.0
## Brightness of the lit tubes/bulbs (unshaded, > 1 = blooms on the PC) and the light-box sign.
const GLOW: float = 1.5
const SIGN_GLOW: float = 0.82
const INSIDE_E: float = 0.75


static func enabled() -> bool:
	if "--no-t323" in OS.get_cmdline_user_args():
		return false
	return ResourceLoader.exists(BOOTH_GLB) and ResourceLoader.exists(STORE_GLB)


static func layout() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT)) if FileAccess.file_exists(LAYOUT) else null
	return d as Dictionary if d is Dictionary else {}


static func _v3(a: Variant, fallback: Vector3) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2])) if a is Array and (a as Array).size() == 3 else fallback


## Materials of the two .glb files by name; `q` = Settings.quality.
static func materials(q: int) -> Dictionary:
	var m: Dictionary = {}
	var plain := StandardMaterial3D.new()
	plain.vertex_color_use_as_albedo = true
	plain.roughness = 0.82
	m["t323_plain"] = plain
	var metal := StandardMaterial3D.new()
	metal.vertex_color_use_as_albedo = true
	metal.metallic = 0.45
	metal.roughness = 0.38
	m["t323_metal"] = metal
	for n in ["t323_glow", "t323_tube", "t323_tube_out"]:
		var g := StandardMaterial3D.new()
		g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		g.vertex_color_use_as_albedo = true
		g.albedo_color = Color(GLOW, GLOW, GLOW)
		m[n] = g
	m["t323_siding"] = _tex_mat("siding.png", 0.86, false)
	m["t323_wood"] = _tex_mat("wood.png", 0.62, false)
	m["t323_props"] = _tex_mat("props.png", 0.8, true)
	m["t323_decal"] = _tex_mat("decals.png", 0.7, false)
	var dg: StandardMaterial3D = _tex_mat("decals.png", 0.5, false)
	dg.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dg.albedo_color = Color(SIGN_GLOW, SIGN_GLOW, SIGN_GLOW * 1.04)
	m["t323_decal_glow"] = dg
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.55, 0.66, 0.72, 0.16 if q >= 1 else 0.22)
	glass.metallic = 0.2
	glass.roughness = 0.04
	glass.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	m["t323_glass"] = glass
	return m


static func _tex_mat(file: String, rough: float, vcol: bool) -> StandardMaterial3D:
	var t := StandardMaterial3D.new()
	t.albedo_texture = load(TEX + file) as Texture2D
	t.roughness = rough
	t.vertex_color_use_as_albedo = vcol
	return t


## Instance of a .glb with the materials swapped by name (surface material resource_name).
static func instance(path: String, mats: Dictionary) -> Node3D:
	var n: Node3D = (load(path) as PackedScene).instantiate() as Node3D
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var g: MeshInstance3D = mi
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in g.mesh.get_surface_count():
			var src: Material = g.mesh.surface_get_material(s)
			var key: String = String(src.resource_name) if src != null else ""
			if mats.has(key):
				g.set_surface_override_material(s, mats[key])
	return n


## The freight booth with the clerk. Returns {"node", "clerk", "tube": material, "sign": Label3D, "lights": [...]}.
static func booth(parent: Node3D, q: int, mats: Dictionary) -> Dictionary:
	var lay: Dictionary = layout()
	var b: Node3D = instance(BOOTH_GLB, mats)
	b.name = "FreightBoothT323"
	b.position = BOOTH_AT
	b.rotation_degrees.y = BOOTH_RY
	parent.add_child(b)
	var top: float = float((lay.get("booth_size", [6.0, 2.9, 3.6]) as Array)[1])
	var sign := Label3D.new()                                  # lightbox: dark navy brush kanji on the white acrylic
	sign.text = "運送受付"
	sign.font = MenuBanner.kanji_font()
	sign.font_size = 96
	sign.pixel_size = 0.0052
	sign.modulate = Color("#14286a") * 1.15
	sign.outline_size = 0
	sign.shaded = false
	sign.double_sided = false
	sign.position = Vector3(-0.6, top + 0.6, -0.1)
	sign.rotation_degrees.y = 180.0
	b.add_child(sign)
	var sub := Label3D.new()
	sub.text = "丸八運輸  配車センター"
	sub.font = load(NOTO) as Font                              # the brush font is a subset: only the big sign kanji
	sub.font_size = 64
	sub.pixel_size = 0.0019
	sub.modulate = Color(1.6, 1.6, 1.6)
	sub.shaded = false
	sub.position = Vector3(-0.6, top + 0.27, -0.1)
	sub.rotation_degrees.y = 180.0
	b.add_child(sub)
	var lights: Array[OmniLight3D] = []
	lights.append(MenuBackdrop.omni(b, Vector3(-0.6, 2.5, 1.0), Color(1.0, 0.95, 0.86), INSIDE_E, 4.2))  # inside
	lights.append(MenuBackdrop.omni(b, Vector3(-0.9, 2.2, -0.7), Color(1.0, 0.95, 0.86), 0.45, 4.5))     # under the canopy
	if q >= 1:
		lights.append(MenuBackdrop.omni(b, Vector3(1.78, 2.45, -0.35), MenuStopBuild.SODIUM, 0.45, 3.5)) # door lamp
	var clerk: FreightClerk = null
	if FreightClerk.available():
		clerk = FreightClerk.new()
		clerk.position = _v3(lay.get("clerk"), Vector3(-0.7, 0.3, 1.02))
		clerk.rotation_degrees.y = 180.0                       # the model faces +Z; the counter is at -Z
		b.add_child(clerk)
	return {"node": b, "clerk": clerk, "tube": mats["t323_tube"], "sign": sign, "lights": lights}


## World position of a point of the booth (local coordinates).
static func booth_point(local: Vector3) -> Vector3:
	return BOOTH_AT + local.rotated(Vector3.UP, deg_to_rad(BOOTH_RY))


## The shop front, terrace table and pendant lamp. Returns {"node", "pendant": Node3D, "map": MeshInstance3D,
## "smoke": CPUParticles3D or null, "lamp": Vector3 (world, for the insects)}.
static func store_front(parent: Node3D, q: int, mats: Dictionary) -> Dictionary:
	var lay: Dictionary = layout()
	var s: Node3D = instance(STORE_GLB, mats)
	s.name = "StoreFrontT323"
	s.position = Vector3(MenuStopBuild.STORE_X, 0.0, STORE_Z)
	parent.add_child(s)
	for z in ([-5.6, 0.2] if q <= 1 else [-5.6, -1.2, 3.6]):   # the shop lights (they also spill on the terrace)
		MenuBackdrop.omni(s, Vector3(-1.6, 2.5, z), Color(1.0, 0.97, 0.9), 0.55, 6.0)
	# poster texts: between the poster (x 0.038, glued inside the glass) and the glass (x 0.05), on the yellow band of
	# the truck poster and on the red band of the sale poster
	for p in [[Vector3(0.044, 2.05, -7.0), "トラック用品", Color("#14286a"), 0.0017], [Vector3(0.044, 1.86, -3.275), "大特価", Color(1.6, 1.6, 1.6), 0.0023],
			[Vector3(0.044, 2.05, 4.8), "トラック用品", Color("#14286a"), 0.0017]]:
		var l := Label3D.new()                                  # poster texts (the world of the menu: Japanese allowed)
		l.text = String(p[1])
		l.font = load(NOTO) as Font
		l.font_size = 72
		l.pixel_size = float(p[3])
		l.modulate = p[2]
		l.shaded = true
		l.position = p[0]
		l.rotation_degrees.y = 90.0
		s.add_child(l)
	var table: Vector3 = _v3(lay.get("table"), Vector3(2.6, 0.79, -4.5))
	s.add_child(MenuStopTerrace.deck(table, q))
	var map: MeshInstance3D = MenuStopTerrace.road_map(table)
	s.add_child(map)
	var pend: Node3D = MenuStopTerrace.pendant(table)      # it swings a little in the wind (the scene animates it)
	s.add_child(pend)
	var smoke: CPUParticles3D = null
	if q >= 1:
		smoke = MenuStopTerrace.cigarette_smoke(q)
		smoke.position = _v3(lay.get("smoke"), table + Vector3(-0.2, 0.04, 0.63))
		s.add_child(smoke)
	return {"node": s, "pendant": pend, "map": map, "smoke": smoke, "lamp": s.position + pend.position + Vector3(0, -0.9, 0)}
