extends TestCase
## T-329 (stage 2 of T-323): the big building in the background of the menu yard (IBuilding49 = the 丸八運輸
## distribution centre) and the new garage (Warehouse) with two roll-up doors. Pieces built, the doors roll up with the
## GARAGEM focus and come back down, the camera frames both doors clear of the menu column, the building sits behind
## the truck in the opening view with its sign on screen, light/triangle budgets per quality, the old box workshop
## still works (-- --no-t329) and the APK weight of the new files.

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _scene(q: int = 1) -> MenuBgTruckStop:
	var s: Node = _root().get_node("Settings")
	var old_q: int = int(s.get("quality"))
	s.set("quality", q)
	var st := MenuBgTruckStop.new()
	_root().add_child(st)
	s.set("quality", old_q)
	return st


func _free(st: Node) -> void:
	_root().remove_child(st)
	st.free()


func _settle(st: MenuBgTruckStop, id: String) -> void:
	if id == "":
		st.focus_hero()
	else:
		st.focus_spot(id)
	for i in 3:
		st._place_camera(1.0)


func _seen(st: MenuBgTruckStop, p: Vector3, min_x: float) -> bool:
	if not st.cam.is_position_in_frustum(p) or st.cam.is_position_behind(p):
		return false
	var vs: Vector2 = st.get_viewport().get_visible_rect().size
	var sp: Vector2 = st.cam.unproject_position(p)
	return sp.x >= vs.x * min_x and sp.x <= vs.x and sp.y >= 0.0 and sp.y <= vs.y


func _tris(n: Node) -> int:
	var t: int = 0
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		if m == null:
			continue
		for s in m.get_surface_count():
			var arr: Array = m.surface_get_arrays(s)
			var idx: Variant = arr[Mesh.ARRAY_INDEX]
			t += ((idx as PackedInt32Array).size() if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t


func _door_world(st: MenuBgTruckStop, key: String) -> Vector3:
	var d: Dictionary = (MenuStopT329.layout()["garage"]["doors"] as Dictionary)[key]
	var x: Array = d["x"]
	return MenuStopT329.garage_point(Vector3((float(x[0]) + float(x[1])) * 0.5, 2.1, -7.7))


func test_pieces_are_built() -> void:
	check(MenuStopT329.enabled(), "pecas da T-329 presentes (glb do predio e da garagem)")
	var st: MenuBgTruckStop = _scene()
	check(not st.bldg.is_empty() and not st.garage.is_empty(), "predio e garagem montados")
	check(st.door == null, "a oficina de caixas antiga saiu")
	check_eq((st.garage["gates"] as Array).size(), 2, "2 portas de enrolar separadas")
	check_eq(String((st.bldg["sign"] as Label3D).text), "丸八運輸", "letreiro do predio (mundo, T-309)")
	check_eq(String((st.garage["sign"] as Label3D).text), "整備工場", "letreiro da garagem (mundo, T-309)")
	var gn: Node3D = st.garage["node"]
	check(absf(MenuStopT329.garage_point(Vector3(0, 0, -7.9)).x - MenuStopBuild.WORKSHOP_X) < 0.3,
			"fachada da garagem no lugar da oficina antiga (x = %.1f)" % MenuStopBuild.WORKSHOP_X)
	check(gn.get_node_or_null("GarageSignBox") != null, "caixa do letreiro sobre as portas")
	_free(st)


func test_doors_roll_up_with_the_garage_focus() -> void:
	var st: MenuBgTruckStop = _scene()
	var gates: Array = st.garage["gates"]
	var base: Array = st.garage["base_y"]
	st.focus_spot("garage")
	for i in 40:                                          # 2 s
		st._animate(0.05)
	check(st.door_open > 0.99, "portas abertas com o foco na Garagem")
	for i in gates.size():
		var g: MeshInstance3D = gates[i]
		check(not g.visible or g.position.y > float(base[i]) + 3.5, "porta %d enrolada em cima" % i)
	check(st._inside.light_energy > 1.6, "oficina acesa por dentro (%.2f)" % st._inside.light_energy)
	st.focus_hero()
	for i in 40:
		st._animate(0.05)
	check(st.door_open < 0.01, "portas fecham quando o foco sai")
	for i in gates.size():
		var g: MeshInstance3D = gates[i]
		check(g.visible and absf(g.position.y - float(base[i])) < 0.01 and absf(g.scale.y - 1.0) < 0.01, "porta %d fechada" % i)
	_free(st)


func test_camera_frames_both_doors() -> void:
	var st: MenuBgTruckStop = _scene()
	_settle(st, "garage")
	for k in ["A", "B"]:
		check(_seen(st, _door_world(st, k), 0.34), "Garagem: porta %s na tela, fora da coluna do menu" % k)
	check(st.cam.global_position.x < MenuStopBuild.WORKSHOP_X - 8.0, "Garagem: camera na frente das portas")
	check(st.cam.global_position.distance_to(_door_world(st, "A")) < 30.0, "Garagem: perto o bastante para ver dentro")
	check(_seen(st, MenuStopT329.garage_point(Vector3(-1.9, 6.0, -8.2)), 0.3), "Garagem: letreiro 整備工場 na tela")
	_free(st)


func test_building_behind_the_truck_in_the_opening_view() -> void:
	var st: MenuBgTruckStop = _scene()
	_settle(st, "")
	var sign: Label3D = st.bldg["sign"]
	check(_seen(st, sign.global_position, 0.3), "vitrine: letreiro do predio na tela, fora da coluna do menu")
	var front: Vector3 = MenuStopT329.building_point(Vector3(0, 5.5, -8.4))
	check(_seen(st, front, 0.25), "vitrine: faixa de janelas do predio na tela")
	var d_truck: float = st.cam.global_position.distance_to(st.truck.global_position)
	check(st.cam.global_position.distance_to(front) > d_truck + 20.0, "predio bem atras do caminhao (fundo, %.0f m x %.0f m)" % [st.cam.global_position.distance_to(front), d_truck])
	check(front.z < MenuStopBuild.HIGHWAY_Z - 15.0, "predio na frente da via expressa (sem cruzar os pilares)")
	_free(st)


func test_budgets_per_quality() -> void:
	var st: MenuBgTruckStop = _scene(1)
	var tb: int = _tris(st.bldg["node"])
	var tg: int = _tris(st.garage["node"])
	check(tb > 4000 and tb < 10000, "predio leve: %d triangulos (< 10 mil)" % tb)
	check(tg > 4000 and tg < 14000, "garagem leve: %d triangulos (< 14 mil)" % tg)
	check_eq((st.bldg["lights"] as Array).size(), 1, "Media: 1 luz no predio")
	check(st.ground.light_count() <= MenuStopGround.MAX_LIGHTS, "reflexos falsos nas pocas dentro do limite")
	_free(st)
	var low: MenuBgTruckStop = _scene(0)
	check_eq((low.bldg["lights"] as Array).size(), 0, "Baixa: predio so com janelas acesas (sem luz)")
	check_near(float(low._inside.get_meta("gain")), MenuStopT329.inside_gain(0), 0.001, "Baixa: oficina com mais luz direta")
	_free(low)
	check(MenuStopT329.inside_gain(3) < MenuStopT329.inside_gain(1), "Ultra tem a luz rebatida (SDFGI): ganho menor")


func test_old_workshop_still_works() -> void:
	var n := Node3D.new()
	_root().add_child(n)
	var ws: Dictionary = MenuStopBuild.workshop(n)
	check(ws["door"] is Node3D and ws["inside"] is OmniLight3D, "-- --no-t329: oficina de caixas antiga")
	_root().remove_child(n)
	n.free()


## Weight in the APK: imported scenes + ETC2 textures of the T-329 folders (< 3,2 MB); no raw pack file in the game.
func test_apk_weight_budget() -> void:
	var total: int = 0
	for dir in ["res://assets/scenery/menu_t329/", "res://assets/textures/menu_t329/"]:
		for f in DirAccess.get_files_at(dir):
			check(not (f.get_extension().to_lower() in ["fbx", "mb", "max", "obj", "blend", "jpg", "tga", "tx"]),
					"arquivo bruto fora do jogo: %s%s" % [dir, f])
			if not f.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			if f.ends_with(".png.import"):
				check_eq(int(cfg.get_value("params", "compress/mode", 0)), 2, "%s comprimida na VRAM (ETC2)" % f)
			var p: String = String(cfg.get_value("remap", "path.etc2", cfg.get_value("remap", "path", "")))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	check(total > 1000 * 1000 and total < 3200 * 1000, "T-329 < 3,2 MB no APK (tem %.2f MB)" % (total / 1.0e6))
