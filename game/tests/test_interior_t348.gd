extends TestCase
## T-348: richer cab interior (one detailed base for the 7 cabs). Kit from Blender (AO in the vertex colour), hand
## from Marco's model, wheel from the AI model he supplied, regions with separate materials (sober factory vs the
## decorated dekotora parts, ready for a future interior editor), low quality lighter, phone budget, visor/amulet rules.

const IN_TREE := true
const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const KIT := "res://assets/vehicles/dekotora/interior/interior_kit_t348.glb"
const FILES: Array[String] = ["res://assets/vehicles/dekotora/interior/interior_kit_t348.glb",
		"res://assets/vehicles/dekotora/interior/hand_t348.glb", "res://assets/vehicles/dekotora/interior/wheel_t348.glb",
		"res://assets/textures/interior/interior_detail_t348.png", "res://assets/textures/interior/interior_atlas_t348.png",
		"res://assets/textures/interior/wheel_t348.png"]
const TRIS_MAX: int = 60000                # high quality, any cab, any interior part
const TRIS_LOW_MAX: int = 32000            # Baixa
const SURF_MAX: int = 52                   # draw calls of the cab (shell surfaces + wheel, hands, arms, amulet...)


func _truck(cab: String) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = "canter" if cab == "canter" else "base"
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	return t


func _view(cab: String, interior: String, q: int) -> Array:
	var t: TruckNode = _truck(cab)
	var v := CockpitView.new()
	v.setup(t, interior, q, null, 2400.0)
	return [t, v]


func test_every_cab_gets_the_detailed_base_within_budget() -> void:
	for cab in CABS:
		var hi: Array = _view(cab, "", 2)
		var v: CockpitView = hi[1]
		check(v.kit != null, "%s: kit do Blender carregado" % cab)
		for m in ["cowl", "stack", "door_hw", "seat", "visor", "mirror_in", "phone"]:
			check(m in v.placed, "%s: peça %s no lugar" % [cab, m])
		check(v.tris < TRIS_MAX, "%s: triangulos no orcamento (%d)" % [cab, v.tris])
		check(v.surfaces <= SURF_MAX, "%s: chamadas de desenho no orcamento (%d)" % [cab, v.surfaces])
		var lo: Array = _view(cab, "", 0)
		var vl: CockpitView = lo[1]
		check(vl.tris < v.tris and vl.tris < TRIS_LOW_MAX, "%s: Baixa mais leve (%d < %d)" % [cab, vl.tris, v.tris])
		for m in vl.placed:
			check(m in CockpitProps.LOW_ONLY, "%s: na Baixa so o que se ve dirigindo (%s)" % [cab, m])
		print("T348_BUDGET %s alta tris=%d draw=%d | baixa tris=%d draw=%d" % [cab, v.tris, v.surfaces, vl.tris, vl.surfaces])
		(hi[0] as Node).free()
		(lo[0] as Node).free()


func test_hand_and_wheel_come_from_the_models() -> void:
	var r: Array = _view("chata", "", 1)
	var v: CockpitView = r[1]
	check(v.driver.model_hand, "maos do modelo do Marco (hand_t348)")
	check(v.driver.model_wheel, "volante do modelo de IA reduzido (wheel_t348)")
	var hi: Dictionary = CockpitKit.info_of("res://assets/vehicles/dekotora/interior/hand_t348.glb")
	check(int(hi.get("tris", 99999)) <= 2000, "mao leve para celular (%s tri)" % hi.get("tris"))
	var wi: Dictionary = CockpitKit.info_of("res://assets/vehicles/dekotora/interior/wheel_t348.glb")
	check(int(wi.get("tris", 99999)) <= 3600, "volante leve (%s tri, era %s)" % [wi.get("tris"), wi.get("source_tris")])
	check(v.driver.WRIST.z > 0.03 and v.driver.WRIST.y < 0.0, "punho do lado do motorista, por dentro do aro (%s)" % v.driver.WRIST)
	var keys: Array = []
	var wm: MeshInstance3D = v.driver.wheel.get_child(0) as MeshInstance3D
	for s in wm.mesh.get_surface_count():
		keys.append(wm.get_surface_override_material(s))
	check(keys.has(v.look.mat("wheel")), "aro com o material da regiao volante (customizavel)")
	check(keys.has(v.look.mat("wheel_tex")), "miolo com a textura reduzida")
	(r[0] as Node).free()


func test_regions_sober_factory_and_decorated_parts() -> void:
	for fam in ["jp", "us", "hayate"]:
		var t: Dictionary = CockpitTrim.resolve(fam, "")
		for reg in CockpitTrim.REGIONS:
			check(t.has(reg), "%s: regiao %s" % [fam, reg])
			check(String(t[reg]["finish"]) != "tufted", "%s: fabrica sobria (sem capitone em %s)" % [fam, reg])
	var tuf: Dictionary = CockpitTrim.resolve("jp", "interior_tufted")
	for reg in ["dash_top", "liner", "door_insert", "seat", "bunk"]:
		check(String(tuf[reg]["finish"]) == "tufted", "capitone pinta %s" % reg)
	check(CockpitTrim.decorated("interior_curtain", "bunk") and not CockpitTrim.decorated("", "bunk"), "cortina pinta o beliche")
	var ov: Dictionary = CockpitTrim.resolve("jp", "", {"seat": {"finish": "leather", "color": "#802020"}})
	check(String(ov["seat"]["finish"]) == "leather" and (ov["seat"]["color"] as Color).r > 0.4, "troca de uma regiao (futuro editor)")
	check(String(ov["door"]["finish"]) == String(CockpitTrim.resolve("jp", "")["door"]["finish"]), "as outras regioes nao mudam")
	var look := CockpitLook.new("jp", "interior_tufted", 1)
	check(look.finish_of("seat") == "tufted" and look.finish_of("door") == "plastic", "material por regiao no jogo")
	var shared: Shader = (look.mat("seat") as ShaderMaterial).shader
	for reg in CockpitTrim.REGIONS:
		check((look.mat(reg) as ShaderMaterial).shader == shared, "um shader so (%s): sem soluco de compilacao" % reg)


func test_interior_shader_has_ao_sun_gate_and_night_light() -> void:
	var code: String = CockpitShaders.INTERIOR
	for k in ["sun_gate", "env_ao", "void light()", "glow_a", "lamp_a", "bounce", "COLOR.r"]:
		check(code.contains(k), "shader do interior tem %s" % k)
	var r: Array = _view("jac", "", 1)
	var v: CockpitView = r[1]
	var m: ShaderMaterial = v.look.mat("dash") as ShaderMaterial
	check((m.get_shader_parameter("cab_a") as Vector4).x > 0.5, "medidas da cabine no shader")
	v.look.set_fill(0.09, true, v.lamp_pos)
	check((m.get_shader_parameter("glow_a") as Vector4).w > 0.0, "noite: luz do painel acesa")
	check((m.get_shader_parameter("lamp_a") as Vector4).w > 0.0, "noite: luz de teto fraca")
	v.look.set_fill(0.0, false, v.lamp_pos)
	check((m.get_shader_parameter("glow_a") as Vector4).w == 0.0, "dia: luz do painel apagada")
	(r[0] as Node).free()


func test_visor_amulet_and_bunk_rules() -> void:
	var us: Dictionary = CockpitLayout.compute({}, "americana")
	var eye := Vector3(0.4, 2.5, -8.8)
	check_near(CockpitProps.visor_angle(Vector3(0.4, 2.8, -9.1), eye), deg_to_rad(CockpitProps.VISOR_UP_DEG), 0.001,
			"cabine curta: para-sol dobrado (nao cobre a estrada)")
	var th: float = CockpitProps.visor_angle(Vector3(0.5, 2.74, -10.85), Vector3(0.5, 2.18, -10.3))
	check(th >= deg_to_rad(CockpitProps.VISOR_MIN_DEG) - 0.001, "para-sol nunca desce demais")
	var r: Array = _view("chata", "", 1)
	var v: CockpitView = r[1]
	check(v.charm != null, "amuleto pendurado no retrovisor")
	v.set_active(true)
	for i in 30:
		v.update(1.0 / 60.0, {"speed": 20.0, "lat_acc": -4.0, "mirror": false})
	check(v.amulet_angle().x > 0.01, "o amuleto balanca na curva")
	(r[0] as Node).free()
	var a: Array = _view("americana", "", 1)
	check((a[1] as CockpitView).charm == null, "cabine curta: sem amuleto na frente do olho")
	(a[0] as Node).free()
	check(us.size() > 0, "layout da americana")


func test_files_are_light_and_imported_compressed() -> void:
	var total: int = 0
	for f in FILES:
		check(ResourceLoader.exists(f), "arquivo %s" % f)
		var fa := FileAccess.open(f, FileAccess.READ)
		if fa != null:
			total += fa.get_length()
	print("T348_PESO arquivos novos = %d bytes" % total)
	check(total < 3 * 1024 * 1024, "interior novo pesa menos de 3 MB no projeto (%d)" % total)
	for f in FILES:
		if f.ends_with(".png"):
			var imp: String = FileAccess.get_file_as_string(f + ".import")
			check(imp.contains("compress/mode=2"), "%s comprimida na placa de video (ETC2/VRAM)" % f)
			check(imp.contains("mipmaps/generate=true"), "%s com mipmaps" % f)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CockpitAtlas.PATH))
	for k in d["cells"]:
		var c: Array = d["cells"][k]
		check(float(c[0]) + float(c[2]) <= 512.0 and float(c[1]) + float(c[3]) <= 512.0, "celula %s dentro do atlas" % k)
	check(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/vehicles/dekotora/interior/src")),
			"originais pesados fora do jogo")
