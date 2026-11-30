extends TestCase
## T-522: in the garage hall the chrome turned up (roof of the box) reflects the hall (ChromeHall), not the matcap patch
## glued to the camera. Outside the hall (race, menu) the chrome material is the same as before.

const IN_TREE := true


func _stage() -> GarageStage:
	Engine.get_main_loop().root.get_node("GameState").new_profile()
	var stage := GarageStage.new()
	Engine.get_main_loop().root.add_child(stage)
	return stage


## Chrome materials found on the truck: shader code of each surface override named like a ChromeMatcap target.
func _chrome_codes(t: TruckNode) -> Array[String]:
	var out: Array[String] = []
	for mi in t.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var mat: Material = m.get_surface_override_material(s)
			if mat is ShaderMaterial and ChromeMatcap.TARGETS.has(mat.resource_name):
				out.append((mat as ShaderMaterial).shader.code)
	return out


func test_hall_material_keeps_name_and_params() -> void:
	var hm: ShaderMaterial = ChromeMatcap.material("studio", "chrome", true)
	var plain: ShaderMaterial = ChromeMatcap.material("studio", "chrome")
	check(hm != plain, "material do galpao e separado do matcap normal")
	check_eq(hm.resource_name, "chrome", "mantem o nome (swap_material continua achando)")
	check(hm.shader.code.contains("hall_color"), "material do galpao reflete o galpao")
	check(not plain.shader.code.contains("hall_color"), "matcap normal (corrida/menu) igual ao de antes")
	check(hm.shader.code.contains("VERTEX -= NORMAL * seat"), "cromo virado para cima fica abaixo do teto de aco do bau")
	check(hm.shader.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return u["name"] == "seat"),
			"parametro seat existe")
	check(hm.get_shader_parameter("matcap") != null, "faces que nao olham para cima continuam com o matcap")
	check_eq(ChromeMatcap.material("studio", "chrome", true), hm, "cache: um material por modo/peca")
	var gold: ShaderMaterial = ChromeMatcap.material("day", "paint_gold", true)
	check_eq(Color(gold.get_shader_parameter("tint")), Color("#f6c453"), "dourado continua tingido")


func test_garage_truck_uses_hall_chrome() -> void:
	var stage := _stage()
	check(stage.in_hall, "galpao carregado")
	check(stage.truck.chrome_hall, "caminhao da garagem marca o galpao")
	stage.set_body("longo")                         # bau com teto cromado
	var codes: Array[String] = _chrome_codes(stage.truck)
	check(codes.size() > 0, "o bau longo tem cromo")
	var all_hall: bool = true
	for c in codes:
		all_hall = all_hall and c.contains("hall_color")
	check(all_hall, "todo o cromo do caminhao na garagem usa o material do galpao")
	stage.set_daytime(true)                          # previa de dia: cromo "day", ainda no galpao
	check(stage.truck.chrome_hall, "previa de dia tambem")
	stage.queue_free()


func test_truck_outside_hall_unchanged() -> void:
	var t := TruckNode.new()
	t.body_kind = "longo"
	t.chrome_mode = "night"
	Engine.get_main_loop().root.add_child(t)
	check(not t.chrome_hall, "fora da garagem o padrao e sem galpao")
	for c in _chrome_codes(t):
		check(not c.contains("hall_color"), "corrida: cromo por matcap como antes")
	t.queue_free()
