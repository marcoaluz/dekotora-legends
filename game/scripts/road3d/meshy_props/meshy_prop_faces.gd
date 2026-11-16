class_name MeshyPropFaces
extends RefCounted
## T-427: what is written on the blank Meshy signs and shown on the billboard, drawn by Godot on the flat face
## measured in MeshyPropCatalog.FACES (a hair in front of it):
## - pictograms of the sign atlas (SignAtlas: speed limit, place names, green digits) in ONE AtlasQuads (1 call);
## - Japanese text (止まれ, 工事中, 渋滞注意, LED messages, blue guide) as Label3D, cut by distance;
## - the billboard art (RoadsideKit.art, the same posters as the other billboards), side-cropped to the face.

const FONT := "res://assets/fonts/NotoSansJP.ttf"
const LIFT: float = 0.025                       # in front of the face (m, model space)
const AMBER := Color(1.0, 0.62, 0.16)
const TEXT_LIFT: float = 0.05                   # text a bit further out: the Meshy plates are not perfectly flat

var root: Node3D
var tod: TimeOfDay
var quality: int = 1
var places: PackedStringArray = PackedStringArray()
var length_m: float = 0.0
var quads: AtlasQuads
var labels: int = 0
var arts: int = 0
var _font: Font
var _level: float = 1.0
var _guide_k: int = 0


func build(items: Array) -> void:
	_font = load(FONT) as Font
	_level = AtlasQuads.level_for(tod)
	quads = AtlasQuads.new()
	quads.name = "MeshyFaces"
	root.add_child(quads)
	quads.setup(load(SignAtlas.ATLAS) as Texture2D, _level)
	var art_k: int = 1
	for it in items:
		if int(it["tier"]) > mini(quality, 2):
			continue
		var id: String = String(it["id"])
		var spec: Dictionary = it["face"]
		var xf: Transform3D = it["xf"]
		var view: float = MeshyPropCatalog.view_m(id, quality) * 0.8
		if id == "sign_stop_t420":
			spec = {"face": "text", "lines": ["止まれ"]}
		elif id == "billboard_t420":
			_art(xf, art_k, MeshyPropCatalog.view_m(id, quality))
			art_k = art_k % RoadsideKit.ART_COUNT + 1
			continue
		match String(spec.get("face", "")):
			"atlas":
				_atlas(xf, id, String(spec["atlas"]))
			"text":
				_text(xf, id, spec["lines"], Color(0.05, 0.05, 0.06) if id == "sign_diamond_t420" else Color.WHITE, view)
			"msg":
				_text(xf, id, spec["lines"], AMBER, view, true)
			"guide":
				_guide(xf, id, float(it["z"]), view)
			"green":
				_green(xf, id, float(it["z"]))
	quads.commit()


## Face centre / size / plane of a model, as a transform for a 1 x 1 quad facing the front (-Z of the model).
func _face_xf(xf: Transform3D, id: String, offset: Vector2 = Vector2.ZERO, size: Vector2 = Vector2.ONE) -> Transform3D:
	var f: Dictionary = MeshyPropCatalog.FACES[id]
	var c: Vector2 = f["c"]
	var local := Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(size.x, size.y, 1.0)),
		Vector3(c.x - offset.x, c.y + offset.y, float(f["z"]) - LIFT))
	return xf * local


func _atlas(xf: Transform3D, id: String, cell: String) -> void:
	var s: Vector2 = MeshyPropCatalog.FACES[id]["s"]
	quads.add_quad(_face_xf(xf, id, Vector2.ZERO, s * 0.98), SignAtlas.uv(cell))


## Lines of text centred on the face, as big as fits (Label3D faces +Z = the model front after the half turn).
func _text(xf: Transform3D, id: String, lines: Array, col: Color, view: float, led: bool = false) -> void:
	var s: Vector2 = MeshyPropCatalog.FACES[id]["s"]
	var n: int = lines.size()
	var inner: Vector2 = s * (0.5 if id == "sign_diamond_t420" else (0.85 if id == "sign_stop_t420" else 0.8))
	var line_h: float = minf(inner.y / float(n), 0.5)
	var longest: int = 1
	for l in lines:
		longest = maxi(longest, String(l).length())
	line_h = minf(line_h, inner.x / (float(longest) * 0.95))
	for i in n:
		var y: float = (float(n - 1) * 0.5 - float(i)) * line_h * 1.05
		var lb := Label3D.new()
		lb.text = String(lines[i])
		lb.font = _font
		lb.font_size = 64
		lb.pixel_size = line_h / 64.0 * 0.92
		lb.modulate = Color(col.r, col.g, col.b) * (1.0 if led else _level)
		lb.outline_size = 10                     # same colour: bolder strokes, readable from the road
		lb.outline_modulate = lb.modulate
		lb.shaded = false
		lb.double_sided = false
		lb.alpha_cut = Label3D.ALPHA_CUT_DISCARD
		lb.visibility_range_end = view
		lb.transform = _face_xf(xf, id, Vector2(0.0, y)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, TEXT_LIFT))
		root.add_child(lb)
		labels += 1


## Blue national-road guide: next place of the route in kanji + romaji, arrow ahead.
func _guide(xf: Transform3D, id: String, z: float, view: float) -> void:
	if places.is_empty():
		return
	var place: String = String(places[(_guide_k + 1) % places.size()])
	_guide_k += 1
	var kanji: String = String(RoadFurniture.KANJI.get(place, place))
	var romaji: String = String(RoadFurniture.ROMAJI.get(place, place))
	var km: int = maxi(1, roundi((length_m - z) / 1000.0 + 4.0))
	var s: Vector2 = MeshyPropCatalog.FACES[id]["s"]
	_label(xf, id, "↑ " + kanji, Vector2(0.0, s.y * 0.17), s.y * 0.46, view)
	_label(xf, id, "%s  %dkm" % [romaji, km], Vector2(0.0, -s.y * 0.27), s.y * 0.3, view)


func _label(xf: Transform3D, id: String, text: String, at: Vector2, h: float, view: float) -> void:
	var lb := Label3D.new()
	lb.text = text
	lb.font = _font
	lb.font_size = 64
	lb.pixel_size = h / 64.0 * 0.92
	lb.modulate = Color(0.96, 0.97, 1.0) * _level
	lb.outline_size = 10
	lb.outline_modulate = lb.modulate
	lb.shaded = false
	lb.double_sided = false
	lb.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	lb.visibility_range_end = view
	lb.transform = _face_xf(xf, id, at) * Transform3D(Basis.IDENTITY, Vector3(0, 0, TEXT_LIFT))
	root.add_child(lb)
	labels += 1


## Green expressway sign: 2 places (atlas cells, green background) and the distance in green digits + km.
func _green(xf: Transform3D, id: String, z: float) -> void:
	if places.is_empty():
		return
	var s: Vector2 = MeshyPropCatalog.FACES[id]["s"]
	for row in 2:
		var place: String = String(places[(row + 2) % places.size()])
		if not SignAtlas.has("place_" + place):
			continue
		var y: float = s.y * (0.22 - 0.46 * row)
		var ph: float = s.y * 0.36
		quads.add_quad(_face_xf(xf, id, Vector2(-s.x * 0.17, y), Vector2(ph * SignAtlas.aspect("place_" + place), ph)),
			SignAtlas.uv("place_" + place))
		var km: int = maxi(1, roundi((length_m - z) / 1000.0 + 6.0 * row))
		var digits: String = str(km)
		var dh: float = s.y * 0.26
		var x: float = s.x * 0.2
		for ch in digits:
			quads.add_quad(_face_xf(xf, id, Vector2(x, y), Vector2(dh * 0.5, dh)), SignAtlas.uv("g" + ch))
			x += dh * 0.5
		quads.add_quad(_face_xf(xf, id, Vector2(x + dh * 0.3, y - dh * 0.1), Vector2(dh * 0.62, dh * 0.62)),
			SignAtlas.uv("km"))


## Billboard poster: the art of the other billboards, squeezed to the face (cropping cut the text at the edges).
func _art(xf: Transform3D, i: int, view: float) -> void:
	var tex: Texture2D = RoadsideKit.art(i)
	if tex == null:
		return
	var s: Vector2 = MeshyPropCatalog.FACES["billboard_t420"]["s"]
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	var lv: float = 1.05 if tod.lamps_on else lerpf(0.8, 0.95, tod.day_amount)    # lit at night, like KitProps3D
	m.albedo_color = Color(lv, lv, lv)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# whole poster (made for 9,6 x 3,6 m), a little narrower on this face: cropping cut the text at the edges
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = view
	mi.transform = _face_xf(xf, "billboard_t420", Vector2.ZERO, s)
	mi.name = "MeshyBillboardArt"
	root.add_child(mi)
	arts += 1
