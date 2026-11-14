class_name CockpitLook
extends RefCounted
## T-325 / T-348: materials of the first-person cab. Every opaque surface uses ONE shader (CockpitShaders.INTERIOR;
## one compile, no hitch per material) with a ShaderMaterial per REGION (CockpitTrim: dash, dash_top, trim, liner,
## door, door_insert, seat, seat_side, floor, wheel, bunk) and per fixed key (rubber, metal, chrome, gold, atlas,
## glove, sleeve, skin, curtain, tufted). Two small textures: the tileable detail (grain / leather / weave / dirt) and
## the label atlas (radio, switches, papers, amulet, stickers), both from the T-348 kit. Glow parts (neon, LEDs,
## bulbs, crystals) stay StandardMaterial3D. `set_fill` lifts the cab at night / in tunnels, `set_cab` gives the shader
## the cab box (AO and the sun gate), `set_cab_xf` follows the cab every frame.

const DETAIL_TEX := "res://assets/textures/interior/interior_detail_t348.png"
const ATLAS_TEX := "res://assets/textures/interior/interior_atlas_t348.png"
const WHEEL_TEX := "res://assets/textures/interior/wheel_t348.png"
const TUFT_RED := Color("#6a1424")
const CURTAIN_RED := Color("#9c2a3a")
const GOLD := Color("#d9aa45")
const NEON_PINK := Color("#ff4fd8")
const AMBER := Color("#ffb347")
## Instrument backlight colour per family (night glow on the wheel, hands and dash top).
const BACKLIGHT: Dictionary = {"jp": Color("#ffb070"), "us": Color("#ffcf8a"), "hayate": Color("#7fd0ff")}
## Daylight bounced inside the cab (seats, floor and dash light each other): a warm neutral lift, as emission, so the
## cab is not lit only by the blue sky ambient. Night keeps a little of it (city lights) on top of `fill`.
const BOUNCE_DAY := Color(0.26, 0.245, 0.225)
## Fixed keys: [finish, colour, alt colour, metal, roughness override (-1 = finish)].
const FIXED: Dictionary = {
	"rubber": ["plastic", "#141416", "#0c0c0d", 0.0, 0.6],
	"metal": ["plastic", "#3b3d42", "#2a2b2e", 0.55, 0.45],
	"chrome": ["alu", "#d8dce2", "#a8adb5", 1.0, 0.12],
	"gold": ["alu", "#d9aa45", "#a07a2a", 1.0, 0.25],
	"glove": ["fabric", "#d6d1c4", "#bdb7a8", 0.0, -1.0],
	"sleeve": ["fabric", "#1d2433", "#151a26", 0.0, -1.0],
	"skin": ["soft", "#c48f6a", "#a8765a", 0.0, 0.6],
	"curtain": ["velvet", "#9c2a3a", "#5a1620", 0.0, -1.0],
	"tufted": ["tufted", "#6a1424", "#120508", 0.0, -1.0],
	"velvet_purple": ["velvet", "#3d1460", "#1b0730", 0.0, -1.0],     # T-416: banco de veludo roxo
	"lacquer": ["plastic", "#121216", "#060608", 0.3, 0.24],         # T-416: rocha de laca preta do cambio
}
## T-416: luz da cabine com o lustre de borlas instalado (ambar, mais forte que a luzinha de teto de fabrica).
const LAMP_FACTORY: float = 0.10
const LAMP_CHANDELIER: float = 0.55
const LAMP_AMBER := Color("#ffb860")
const GLOW_KEYS: Array[String] = ["neon", "crystal", "bulb", "led_blue", "led_amber", "lantern", "eye_red"]

var family: String = "jp"
var interior: String = ""
var quality: int = 1
var trim: Dictionary = {}                 # CockpitTrim.resolve(...)
var mats: Dictionary = {}                 # key -> Material
var tufted_color: Color = TUFT_RED
var _inner: Array[ShaderMaterial] = []    # every material using the interior shader
var _shaders: Dictionary = {}              # per instance (a static cache of Resources leaks at exit)
var _detail: Texture2D
var _glow_pos := Vector3.ZERO
var _lights_on: bool = false
var _atlas: Texture2D
var lamp_gain: float = LAMP_FACTORY


## `tufted_or_interior`: the interior part id (T-348); a bool is still accepted (T-325 callers: true = tufted).
func _init(family_: String = "jp", tufted_or_interior: Variant = "", q: int = 1, overrides: Dictionary = {}) -> void:
	family = CockpitTrim.family_ok(family_)
	interior = ("interior_tufted" if bool(tufted_or_interior) else "") if tufted_or_interior is bool else String(tufted_or_interior)
	quality = q
	trim = CockpitTrim.resolve(family, interior, overrides)
	_detail = load(DETAIL_TEX) as Texture2D if ResourceLoader.exists(DETAIL_TEX) else null
	_atlas = load(ATLAS_TEX) as Texture2D if ResourceLoader.exists(ATLAS_TEX) else null
	for r in CockpitTrim.REGIONS:
		var t: Dictionary = trim[r]
		mats[r] = _inner_mat(String(t["finish"]), t["color"], t["alt"])
	(mats["wheel"] as ShaderMaterial).set_shader_parameter("stitch_u", 0.0300)
	for k in FIXED:
		var f: Array = FIXED[k]
		var m: ShaderMaterial = _inner_mat(String(f[0]), Color(String(f[1])), Color(String(f[2])))
		m.set_shader_parameter("metal", float(f[3]))
		if float(f[4]) >= 0.0:
			m.set_shader_parameter("rough", float(f[4]))
		mats[k] = m
	var am: ShaderMaterial = _inner_mat("plastic", Color.WHITE, Color.WHITE)
	am.set_shader_parameter("finish", 11)
	am.set_shader_parameter("rough", 0.6)
	am.set_shader_parameter("spec", 0.3)
	mats["atlas"] = am
	var wt: ShaderMaterial = _inner_mat("plastic", Color.WHITE, Color.WHITE)   # T-348 wheel centre (its own texture)
	wt.set_shader_parameter("finish", 11)
	wt.set_shader_parameter("rough", 0.55)
	wt.set_shader_parameter("spec", 0.35)
	if ResourceLoader.exists(WHEEL_TEX):
		wt.set_shader_parameter("atlas", load(WHEEL_TEX))
	mats["wheel_tex"] = wt
	var cr := StandardMaterial3D.new()                     # cut crystal: clear, very shiny, a warm glint at night
	cr.albedo_color = Color(1.0, 0.95, 0.85, 0.55)
	cr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr.metallic = 0.2
	cr.roughness = 0.05
	cr.rim_enabled = true
	cr.rim = 1.0
	cr.emission_enabled = true
	cr.emission = Color("#ffd9a0")
	cr.emission_energy_multiplier = 0.4
	cr.cull_mode = BaseMaterial3D.CULL_DISABLED
	cr.disable_receive_shadows = true
	mats["crystal"] = cr
	mats["bulb"] = _glow_mat(Color("#fff1c9"), 1.2)
	mats["neon"] = _glow_mat(NEON_PINK, 2.0)
	mats["led_blue"] = _glow_mat(Color("#57b7ff"), 1.4)
	mats["led_amber"] = _glow_mat(AMBER, 1.4)
	mats["lantern"] = _glow_mat(Color("#ffbe6a"), 1.6)      # T-416: lanterna acesa do lustre de borlas
	mats["eye_red"] = _glow_mat(Color("#ff2a2a"), 1.6)      # T-416: olhos do dragao do cambio
	var cm := ShaderMaterial.new()
	cm.shader = _shader("cluster", CockpitShaders.CLUSTER)
	cm.set_shader_parameter("glow_k", 0.3 if family == "us" else 1.4)
	if family == "hayate":
		cm.set_shader_parameter("needle_col", Color("#ff3d6e"))
	mats["cluster"] = cm
	var gm := ShaderMaterial.new()
	gm.shader = _shader("glass", CockpitShaders.GLASS)
	gm.render_priority = -1
	gm.set_shader_parameter("detail", _detail)
	gm.set_shader_parameter("dust", 1.0 if quality >= 1 else 0.6)
	mats["glass"] = gm
	var gg := ShaderMaterial.new()
	gg.shader = _shader("gauge_glass", CockpitShaders.GAUGE_GLASS)
	gg.render_priority = -1
	mats["gauge_glass"] = gg
	for side in ["mirror_l", "mirror_r", "mirror_in"]:
		var mm := ShaderMaterial.new()
		mm.shader = _shader("mirror", CockpitShaders.MIRROR)
		mats[side] = mm
	var mi: ShaderMaterial = mats["mirror_in"]                # inside a box truck: it shows the dim cab behind
	mi.set_shader_parameter("sky_top", (trim["liner"]["color"] as Color).darkened(0.35))
	mi.set_shader_parameter("sky_bot", (trim["bunk"]["color"] as Color).darkened(0.5))
	mi.set_shader_parameter("dim", 0.8)
	set_fill(0.0, false)


func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		var s := Shader.new()
		s.code = code
		_shaders[key] = s
	return _shaders[key]


func _inner_mat(finish: String, c: Color, alt: Color) -> ShaderMaterial:
	var f: Dictionary = CockpitTrim.FINISHES.get(finish, CockpitTrim.FINISHES["plastic"])
	var m := ShaderMaterial.new()
	m.shader = _shader("interior", CockpitShaders.INTERIOR)
	m.set_shader_parameter("base_col", c)
	m.set_shader_parameter("alt_col", alt)
	m.set_shader_parameter("finish", int(f["id"]))
	m.set_shader_parameter("rough", float(f["rough"]))
	m.set_shader_parameter("spec", float(f["spec"]))
	m.set_shader_parameter("scale", float(f["scale"]))
	m.set_shader_parameter("bump", float(f["bump"]))
	m.set_shader_parameter("tone", float(f["tone"]))
	m.set_shader_parameter("metal", float(f.get("metal", 0.0)))
	var ch := Vector4.ZERO
	ch[int(f["ch"])] = 1.0
	m.set_shader_parameter("ch", ch)
	m.set_shader_parameter("detail_on", 1.0 if quality >= 1 and _detail != null else 0.0)
	m.set_shader_parameter("wear", 0.35 if finish in ["mat", "carpet"] else 0.0)
	if _detail != null:
		m.set_shader_parameter("detail", _detail)
	if _atlas != null:
		m.set_shader_parameter("atlas", _atlas)
	if finish == "quilt":
		m.set_shader_parameter("cell", 0.07)
	m.set_meta("finish", finish)
	_inner.append(m)
	return m


func _glow_mat(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.3
	m.disable_receive_shadows = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func mat(key: String) -> Material:
	return mats.get(key, mats["dash"])


## T-391: material of an interior part model (InteriorParts): its own colour texture through the same interior shader
## (sun through the glass, cab AO, night fill and dash glow like the rest of the cab). One per model, kept in `mats`.
func textured(key: String, tex: Texture2D, rough: float) -> ShaderMaterial:
	if mats.has(key):
		return mats[key]
	var m: ShaderMaterial = _inner_mat("plastic", Color.WHITE, Color.WHITE)
	m.set_shader_parameter("finish", 11)
	m.set_shader_parameter("rough", clampf(rough, 0.5, 0.9))       # Meshy bakes: no glitter on the island seams
	m.set_shader_parameter("spec", 0.3)
	m.set_shader_parameter("use_vcol", 0.0)
	m.set_shader_parameter("detail_on", 0.0)
	if tex != null:
		m.set_shader_parameter("atlas", tex)
	mats[key] = m
	return m


## Finish of a region / key ("fabric", "tufted", ...).
func finish_of(key: String) -> String:
	var m: Material = mats.get(key)
	return String(m.get_meta("finish", "")) if m != null else ""


func interior_materials() -> Array[ShaderMaterial]:
	return _inner


## Cab box for the AO and the sun gate (CockpitLayout numbers, cab space).
func set_cab(lay: Dictionary) -> void:
	var wb: Vector3 = lay["ws_bot"]
	var wt: Vector3 = lay["ws_top"]
	var sy: Vector2 = lay["side_y"]
	var sz: Vector2 = lay["side_z"]
	var a := Vector4(float(lay["half_w"]), float(lay["floor_y"]), float(lay["ceil_y"]), float(lay["back_z"]))
	var b := Vector4(wb.y, wb.z, wt.y, wt.z)
	var c := Vector4(sy.x, sy.y, sz.x, sz.y)
	var d := Vector4(float(lay["ws_half"]), wb.z + float(lay["dash_depth"]), wb.y - 0.46, 1.0)
	var cc: Vector3 = lay["cluster_c"]
	for m in _inner:
		m.set_shader_parameter("cab_a", a)
		m.set_shader_parameter("cab_b", b)
		m.set_shader_parameter("cab_c", c)
		m.set_shader_parameter("cab_d", d)
		m.set_shader_parameter("glow_col", BACKLIGHT.get(family, BACKLIGHT["jp"]))
	_glow_pos = Vector3(cc.x, cc.y, cc.z + 0.06)
	for m in _inner:
		m.set_shader_parameter("glow_a", Vector4(_glow_pos.x, _glow_pos.y, _glow_pos.z, 0.9 if _lights_on else 0.0))
	var gm: ShaderMaterial = mats["glass"]
	var w: float = 2.0 * float(lay["ws_half"])
	var h: float = Vector2(wt.y - wb.y, wt.z - wb.z).length()
	gm.set_shader_parameter("size_m", Vector2(w, h))
	var drv: float = (lay["eye"] as Vector3).x
	var p1: float = w * 0.5 + drv - 0.08                   # wiper pivots under the glass: one in front of the driver
	gm.set_shader_parameter("wipers", Vector4(p1, -0.05, w * 0.5 - drv * 0.55, -0.05))
	gm.set_shader_parameter("wiper_r", clampf(h * 0.85, 0.6, 1.0))


## Inverse of the CockpitView global transform (the shader works in cab space). Call every frame while inside.
func set_cab_xf(view_xf: Transform3D) -> void:
	var inv: Transform3D = view_xf.affine_inverse()
	var p := Projection(inv)
	for m in _inner:
		m.set_shader_parameter("cab_inv", p)


## Night / tunnel fill (0 day .. ~0.12 night): surfaces glow a little with their own colour, the instruments light the
## wheel / hands / dash top, the cab lamp (`lamp` = position, cab space) adds a dim warm light. `lights` = dials lit.
func set_fill(fill: float, lights: bool, lamp: Vector3 = Vector3.ZERO) -> void:
	var bounce: Color = BOUNCE_DAY * (0.15 if lights else 1.0)
	_lights_on = lights
	for m in _inner:
		m.set_shader_parameter("fill", fill)
		m.set_shader_parameter("bounce", Vector3(bounce.r, bounce.g, bounce.b))
		m.set_shader_parameter("glow_a", Vector4(_glow_pos.x, _glow_pos.y, _glow_pos.z, 0.9 if lights else 0.0))
		m.set_shader_parameter("lamp_a", Vector4(lamp.x, lamp.y, lamp.z, lamp_gain if lights and lamp != Vector3.ZERO else 0.0))
	(mats["cluster"] as ShaderMaterial).set_shader_parameter("backlight", 1.0 if lights else 0.0)
	(mats["glass"] as ShaderMaterial).set_shader_parameter("night", 1.0 if lights else 0.0)
	(mats["gauge_glass"] as ShaderMaterial).set_shader_parameter("night", 1.0 if lights else 0.0)
	for k in GLOW_KEYS:
		var gl: StandardMaterial3D = mats[k]
		gl.emission_energy_multiplier = (1.0 if lights else 0.35) * (2.0 if k == "neon" else 1.3)
	for k in ["lantern", "eye_red"]:                         # T-416: acesas tambem de dia (lampada de verdade)
		(mats[k] as StandardMaterial3D).emission_energy_multiplier = 2.2 if lights else 1.1


## T-416: luz da cabine do lustre de borlas (forca e cor; chame antes de set_fill).
func set_lamp(gain: float, col: Color) -> void:
	lamp_gain = gain
	for m in _inner:
		m.set_shader_parameter("lamp_col", col)


func set_tufted_color(c: Color) -> void:
	tufted_color = c
	for m in _inner:
		if String(m.get_meta("finish", "")) == "tufted":
			m.set_shader_parameter("base_col", c)
