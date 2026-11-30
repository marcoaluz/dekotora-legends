extends TestCase
## T-526: the race/menu chrome (ChromeMatcap) no longer z-fights with the steel roof panel of the box. Chrome faces turned
## up get the depth of the plane `seat` lower (each vertex slides along its own line of sight: same pixels on screen).

const AUDIT := "res://tools_dev/chrome_seat_audit_t526.gd"
const KIT := "res://assets/vehicles/dekotora/truck/kit/"


func test_shader_has_the_seat() -> void:
	var m: ShaderMaterial = ChromeMatcap.material("night", "chrome")
	var code: String = m.shader.code
	check(code.contains("void vertex()"), "cromo da corrida tem o ajuste de profundidade")
	check(code.contains("MODELVIEW_NORMAL_MATRIX"), "desliza na linha de visao (espaco da camera)")
	check(not code.contains("hall_color"), "corrida continua sem o reflexo do galpao")
	check(m.shader.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return String(u["name"]) == "seat"),
			"parametro seat existe")
	var hall: ShaderMaterial = ChromeMatcap.material("studio", "chrome", true)
	check(hall.shader.code.contains("uniform float seat = 0.001"), "garagem com o mesmo assento de 1 mm")
	check(code.contains("uniform float seat = 0.001"), "corrida com 1 mm, igual a garagem")
	check_eq(ChromeMatcap.material("day", "paint_gold").resource_name, "paint_gold", "nome mantido (swap_material)")


## The same math as the shader, in GDScript: the vertex stays on the same line of sight (same pixel) and lands on the plane
## `seat` lower (depth). Cameras: chase from behind and above, low grazing, from the side; truck rotated and on a slope.
func test_math_same_pixel_lower_plane() -> void:
	var seat: float = 0.001
	var truck := Transform3D(Basis(Vector3.UP, deg_to_rad(23.0)) * Basis(Vector3.RIGHT, deg_to_rad(-4.0)), Vector3(3, 0.2, -40))
	var cams: Array[Transform3D] = [
		Transform3D.IDENTITY.looking_at(Vector3(0, -3, -10), Vector3.UP).translated(Vector3(0, 6, 8)),
		Transform3D.IDENTITY.looking_at(Vector3(0, -0.3, -10), Vector3.UP).translated(Vector3(1, 3.6, 12)),
		Transform3D.IDENTITY.looking_at(Vector3(-1, -0.5, 0), Vector3.UP).translated(Vector3(9, 4.5, -40))]
	var vtx := Vector3(0.6, 3.22, -5.0)                         # a point on the box roof (model space)
	var nrm := Vector3.UP
	for cam in cams:
		var view: Transform3D = cam.affine_inverse()
		var mv: Transform3D = view * truck
		var nmat: Basis = mv.basis.inverse().transposed()       # MODELVIEW_NORMAL_MATRIX
		var pv: Vector3 = mv * vtx
		var nv: Vector3 = (nmat * nrm).normalized()
		var ray: Vector3 = pv.normalized()
		var t: float = seat / maxf(-nv.dot(ray), 0.12)
		var moved: Vector3 = vtx + nmat.transposed() * (ray * t)    # shader: transpose(MODELVIEW_NORMAL_MATRIX) * ...
		var pv2: Vector3 = mv * moved
		check(pv2.normalized().distance_to(ray) < 1e-5, "mesmo pixel na tela (mesma linha de visao)")
		check(pv2.length() > pv.length(), "fica mais longe da camera")
		var drop: float = (truck * vtx).y - (truck * moved).y
		var world_up: Vector3 = (truck.basis * nrm).normalized()
		var along_n: float = (truck * vtx - truck * moved).dot(world_up)
		if -nv.dot(ray) >= 0.12:
			check_near(along_n, seat, 0.00005, "cai no plano 1 mm abaixo")
		check(drop >= 0.0, "nunca sobe")


## The box roof really has the flush pair (steel panel and chrome slab at the same height) and the 1 mm seat does not
## reveal any non-chrome face that was under the chrome: truck pieces and the parts (chrome strips lifted 2 mm, T-526).
func test_geometry_audit() -> void:
	var audit: GDScript = load(AUDIT) as GDScript
	var roof: Dictionary = audit.call("audit_file", KIT + "body_longo.glb", 0.001)
	var flush_steel: float = 0.0
	for p in roof["pairs"]:
		if String(p["o_mat"]) == "steel" and absf(float(p["gap"])) < 0.0005:
			flush_steel += float(p["area"])
	check(flush_steel > 15.0, "teto do bau longo: aco e cromo na mesma altura (o z-fight) = %.1f m2" % flush_steel)
	for f in ["body_longo.glb", "body_leve.glb", "body_base.glb", "cab_chata.glb", "cab_americana.glb", "cab_jac.glb",
			"cab_curta.glb", "cab_flat_wide.glb", "cab_flat_quad.glb"]:
		if not ResourceLoader.exists(KIT + f):
			continue
		var res: Dictionary = audit.call("audit_file", KIT + f, 0.001)
		var revealed: float = 0.0
		for p in res["pairs"]:
			if not ChromeMatcap.TARGETS.has(String(p["o_mat"])) and float(p["gap"]) >= 0.0005:
				revealed += float(p["area"])
		check(revealed < 0.0002, "%s: nada escondido sob o cromo aparece (%.1f cm2)" % [f, revealed * 10000.0])
	for f in ["accessories/front_t264/fb_wrap_chrome.glb", "accessories/rocket_t421/rocket_deco_renji.glb",
			"accessories/cargo_sign_t339/csign_classic.glb"]:
		var p: String = "res://assets/vehicles/dekotora/" + f
		if not ResourceLoader.exists(p):
			continue
		var res: Dictionary = audit.call("audit_file", p, 0.001)
		var revealed: float = 0.0
		for q in res["pairs"]:
			if not ChromeMatcap.TARGETS.has(String(q["o_mat"])) and float(q["gap"]) >= 0.0005:
				revealed += float(q["area"])
		check(revealed < 0.0002, "%s: frisos cromados 2 mm acima continuam por cima (%.1f cm2)" % [f, revealed * 10000.0])


## Garage: the ceiling LED panels do not cast shadows (the studio key light grazed one of them: zigzag stripes on the roof).
func test_garage_led_panels_without_shadow() -> void:
	var h: Node3D = (load(GarageStage.HALL_PATH) as PackedScene).instantiate() as Node3D
	GarageStage.no_panel_shadow(h)
	var panels: int = 0
	var others_on: bool = true
	for mi in h.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if String(m.name).contains(GarageStage.LED_PANEL_HINT):
			panels += 1
			check_eq(m.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "painel de LED sem sombra")
		elif m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			others_on = false
	check(panels > 0, "o galpao tem os paineis de LED")
	check(others_on, "o resto do galpao continua fazendo sombra")
	h.free()
