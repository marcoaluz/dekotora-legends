extends TestCase
## T-392: workshop/office props (garage hall and the Campaign terrace of the menu): every model loads, no prop overlaps
## another, the truck (every body), the turntable or the mechanic; Oyassan's walking path in the garage is clear (swept
## with his body radius); the wall clock shows the (injectable) real time; the map is clickable; cost per quality
## (triangles, draw items, no light and no shadow on the phone).

const IN_TREE := true
const BUDGET: Dictionary = {   # place -> quality -> [max draw items, max triangles]
	"garage": {0: [12, 26000], 1: [16, 42000], 2: [24, 66000], 3: [24, 66000]},
	"office": {0: [6, 5000], 1: [9, 9000], 2: [11, 13000], 3: [11, 13000]},
}


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _decor(place: String, q: int) -> PropDecor:
	var host := Node3D.new()
	_root().add_child(host)
	return PropDecor.make(host, place, q)


func _free(d: PropDecor) -> void:
	var host: Node = d.get_parent()
	_root().remove_child(host)
	host.free()


## Fixed things of the Campaign terrace (shop-front space; blender/scripts/lib/t323_store.py and MenuStopTerrace).
func _office_fixed() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var T: Vector3 = PropLayout.TABLE_TOP
	out.append({"id": "table_top", "shape": PropClearance.aabb_shape(AABB(Vector3(T.x - 0.5, 0.72, T.z - 0.85), Vector3(1.0, 0.07, 1.7)))})
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			out.append({"id": "table_leg", "shape": PropClearance.aabb_shape(AABB(Vector3(T.x + sx * 0.42 - 0.02, 0.0, T.z + sz * 0.76 - 0.02), Vector3(0.04, 0.73, 0.04)))})
	for dz in [-1.12, 1.12]:
		out.append({"id": "stool", "shape": PropClearance.circle_shape(Vector2(T.x + 0.12, T.z + dz), 0.21, Vector2(0.0, 0.64))})
	out.append({"id": "ashtray_glb", "shape": PropClearance.circle_shape(Vector2(T.x - 0.33, T.z + 0.66), 0.08, Vector2(0.79, 0.83))})
	out.append({"id": "coffee_can", "shape": PropClearance.circle_shape(Vector2(T.x + 0.3, T.z + 0.55), 0.035, Vector2(0.79, 0.92))})
	out.append({"id": "notebook", "shape": PropClearance.aabb_shape(AABB(Vector3(T.x - 0.39, 0.79, T.z - 0.75), Vector3(0.22, 0.02, 0.26)))})
	out.append({"id": "keys", "shape": PropClearance.aabb_shape(AABB(Vector3(T.x + 0.3, 0.79, T.z - 0.68), Vector3(0.12, 0.02, 0.13)))})
	out.append({"id": "pen", "shape": PropClearance.aabb_shape(AABB(Vector3(T.x + 0.04, 0.79, T.z - 0.32), Vector3(0.02, 0.02, 0.15)))})
	var map_xf := Transform3D(Basis(Vector3.UP, deg_to_rad(96.0)), T + Vector3(-0.04, 0.003, 0.02))
	out.append({"id": "paper_map", "shape": PropClearance.shape("paper_map", map_xf, AABB(Vector3(-0.59, 0.0, -0.42), Vector3(1.18, 0.012, 0.84)))})
	for z in [-8.0, -4.0, 0.0]:
		out.append({"id": "mullion", "shape": PropClearance.aabb_shape(AABB(Vector3(-0.02, 0.2, z - 0.06), Vector3(0.16, 2.6, 0.12)))})
	for y in [0.25, 2.7]:
		out.append({"id": "rail", "shape": PropClearance.aabb_shape(AABB(Vector3(-0.01, y - 0.04, -8.0), Vector3(0.14, 0.08, 16.0)))})
	out.append({"id": "glass", "shape": PropClearance.aabb_shape(AABB(Vector3(-0.2, 0.0, -8.0), Vector3(0.25, 2.75, 16.0)))})
	out.append({"id": "deck", "shape": PropClearance.aabb_shape(AABB(Vector3(0.08, 0.0, T.z - 3.0), Vector3(3.32, PropLayout.DECK_Y, 6.0)))})
	out.append({"id": "pendant", "shape": PropClearance.circle_shape(Vector2(T.x, T.z), 0.21, Vector2(1.95, 2.95))})
	# Oyassan at the table (MenuBgTruckStop: table - MECHANIC_STAND_DX on x), body + the arms over the map
	var m := Vector2(T.x - MenuBgTruckStop.MECHANIC_STAND_DX, T.z)
	out.append({"id": "mechanic", "shape": PropClearance.circle_shape(m, PropClearance.MECH_R, Vector2(PropLayout.DECK_Y, PropLayout.DECK_Y + PropClearance.MECH_H))})
	out.append({"id": "mechanic_arms", "shape": PropClearance.aabb_shape(AABB(Vector3(m.x, 0.75, m.y - 0.35), Vector3(0.55, 0.8, 0.7)))})
	return out


func test_every_model_loads_and_layout_is_known() -> void:
	for place in ["garage", "office"]:
		for e in (PropLayout.garage() if place == "garage" else PropLayout.office()):
			var id: String = String(e["id"])
			if id == "frame":
				continue
			check(PropCatalog.exists(id), "modelo existe: " + id)
			check(PropCatalog.mesh(id) != null, "malha carrega: " + id)
			check(PropCatalog.box(id).size.length() > 0.05, "caixa do .json: " + id)
	var f: ArrayMesh = PropFrame.mesh([-7.4, -4.4])
	check(f.get_surface_count() == 1, "parede+estante+cabos numa malha so")
	check(PropDecor._mesh_tris(f) < 400, "estante por codigo leve: %d tri" % PropDecor._mesh_tris(f))
	check(ResourceLoader.exists(PropFrame.TEX) and ResourceLoader.exists(WallClock.DIAL_TEX), "texturas da estante e do mostrador")
	for id in PropCatalog.IDS:
		check(PropCatalog.exists(id), "16 props da T-390: " + id)


func test_garage_nothing_overlaps_props_truck_turntable_or_mechanic() -> void:
	var d: PropDecor = _decor("garage", 3)
	var items: Array[Dictionary] = PropClearance.decor_shapes(d)
	check(items.size() >= 25, "garagem completa no PC: %d pecas" % items.size())
	check_eq(PropClearance.overlaps(items), [] as Array[String], "nenhum prop sobreposto a outro")
	var table := PropClearance.circle_shape(PropClearance.TURNTABLE_C, PropClearance.TURNTABLE_R, Vector2(0.0, 0.12))
	for it in items:
		check(not PropClearance.overlap(it["shape"], table), "fora da plataforma giratoria: " + String(it["id"]))
	for body in TruckNode.LENGTH_DELTA:
		var tb: Dictionary = PropClearance.aabb_shape(PropClearance.truck_box(String(body)))
		var len_d: float = float(TruckNode.LENGTH_DELTA[body])
		var path: PackedVector2Array = PropClearance.mechanic_path(len_d)
		var hits: Array[String] = []
		for it in items:
			check(not PropClearance.overlap(it["shape"], tb), "longe do caminhao %s: %s" % [body, it["id"]])
			for p in path:
				var body_s := PropClearance.circle_shape(p, PropClearance.MECH_R, Vector2(0.0, PropClearance.MECH_H))
				if PropClearance.overlap(it["shape"], body_s, 0.0):
					hits.append("%s em (%.1f, %.1f)" % [it["id"], p.x, p.y])
					break
		check_eq(hits, [] as Array[String], "caminho do mecanico livre (%s)" % body)
	_free(d)


func test_sweep_catches_a_prop_on_the_path() -> void:
	# the check itself works: a drum dropped on the ellipse is found
	var path: PackedVector2Array = PropClearance.mechanic_path(0.0)
	var drum: Dictionary = PropClearance.shape("oil_drum", Transform3D(Basis.IDENTITY, Vector3(GarageMechanic.RING_A, 0.0, GarageMechanic.TRUCK_MID_Z)), PropCatalog.box("oil_drum"))
	var hit: bool = false
	for p in path:
		hit = hit or PropClearance.overlap(drum, PropClearance.circle_shape(p, PropClearance.MECH_R, Vector2(0.0, PropClearance.MECH_H)), 0.0)
	check(hit, "tambor no caminho e detectado")
	var a := PropClearance.aabb_shape(AABB(Vector3(0, 0, 0), Vector3(1, 1, 1)))
	var b := PropClearance.aabb_shape(AABB(Vector3(1.0, 0, 0), Vector3(1, 1, 1)))
	check(not PropClearance.overlap(a, b), "encostado nao conta")
	var c := PropClearance.shape("worktable", Transform3D(Basis(Vector3.UP, 0.7), Vector3(0.9, 0.0, 0.5)), PropCatalog.box("worktable"))
	check(PropClearance.overlap(a, c), "girado e encostado em cima conta")


func test_office_clear_of_table_things_glass_and_mechanic() -> void:
	var d: PropDecor = _decor("office", 3)
	var items: Array[Dictionary] = PropClearance.decor_shapes(d)
	check(items.size() >= 6, "escritorio completo no PC: %d pecas" % items.size())
	check_eq(PropClearance.overlaps(items), [] as Array[String], "nenhum prop sobreposto a outro")
	var bad: Array[String] = []
	for it in items:
		for f in _office_fixed():
			if PropClearance.overlap(it["shape"], f["shape"]):
				bad.append("%s x %s" % [it["id"], f["id"]])
	check_eq(bad, [] as Array[String], "nada sobre a mesa, o vidro, os montantes ou o mecanico")
	_free(d)


func test_clock_shows_injected_and_real_time() -> void:
	check_eq(WallClock.angles(3, 0, 0), Vector3(90, 0, 0), "3:00")
	check_eq(WallClock.angles(9, 30, 0), Vector3(285, 180, 0), "9:30 (ponteiro das horas no meio)")
	check_eq(WallClock.angles(15, 45, 30), Vector3(112.75, 273, 180), "15:45:30 = 3:45:30")
	var host := Node3D.new()
	_root().add_child(host)
	var c := WallClock.new()
	var t: Dictionary = {"hour": 3, "minute": 0, "second": 0}
	c.time_source = func() -> Dictionary: return t
	host.add_child(c)
	# the clock faces -Z: for someone in front, 12 = +Y and 3 o'clock = his right = -X
	check(c.hand_dir(0).distance_to(Vector3(-1, 0, 0)) < 0.01, "3:00: horas apontam para a direita de quem olha")
	check(c.hand_dir(1).distance_to(Vector3(0, 1, 0)) < 0.01, "3:00: minutos no 12")
	t.merge({"hour": 18, "minute": 15, "second": 0}, true)          # the lambda holds this same dictionary
	c._process(0.016)
	check(c.hand_dir(1).distance_to(Vector3(-1, 0, 0)) < 0.01, "18:15: minutos no 3")
	check(c.hand_dir(0).y < -0.95, "18:15: horas perto do 6")
	t.merge({"second": 45}, true)
	c._process(0.016)
	check(c.hand_dir(2).distance_to(Vector3(1, 0, 0)) < 0.01, "segundos no 9 (45 s)")
	t.merge({"second": 0}, true)
	c._process(0.016)
	host.rotation_degrees.y = -90.0                                # on a wall facing +X (like the garage tool wall)
	check(c.hand_dir(1).distance_to(Vector3(0, 0, -1)) < 0.01, "na parede virada para +X o 3 fica em -Z (direita de quem olha)")
	# default source = the device clock
	var real := WallClock.new()
	host.add_child(real)
	var now: Dictionary = Time.get_time_dict_from_system()
	var a: Vector3 = WallClock.angles(int(now["hour"]), int(now["minute"]), int(now["second"]))
	var got: float = fposmod(rad_to_deg(real.hands[1].rotation.z), 360.0)
	check(absf(angle_difference(deg_to_rad(got), deg_to_rad(a.y))) < deg_to_rad(1.0), "hora real do aparelho (minutos)")
	_root().remove_child(host)
	host.free()


func test_cost_by_quality_phone_has_no_light_or_shadow() -> void:
	for place in ["garage", "office"]:
		var prev_tris: int = -1
		for q in [0, 1, 2, 3]:
			var d: PropDecor = _decor(place, q)
			var c: Dictionary = d.cost()
			var lim: Array = BUDGET[place][q]
			print("  T392_COST %s q=%d draws=%d tris=%d lights=%d pieces=%d" % [place, q, c["draws"], c["tris"], c["lights"], d.placed.size()])
			check(int(c["draws"]) <= int(lim[0]), "%s q%d: itens de desenho %d <= %d" % [place, q, c["draws"], lim[0]])
			check(int(c["tris"]) <= int(lim[1]), "%s q%d: triangulos %d <= %d" % [place, q, c["tris"], lim[1]])
			check(int(c["tris"]) >= prev_tris, "%s: qualidade maior nunca tem menos" % place)
			prev_tris = int(c["tris"])
			for g in d.find_children("*", "GeometryInstance3D", true, false):
				var gi: GeometryInstance3D = g
				if q <= 1:
					check_eq(gi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s q%d sem sombra: %s" % [place, q, gi.name])
			for p in d.placed:
				if String(p["id"]) != "frame" and PropCatalog.is_small(String(p["id"])):
					var n: Node = d.get_node_or_null("Prop_" + String(p["id"]))
					if n == null:
						n = d.get_node_or_null("Props_" + String(p["id"]))
					check(n != null and (n as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "pequeno sem sombra: " + String(p["id"]))
			if q <= 1:
				check_eq(int(c["lights"]), 0, "%s q%d: sem luz extra no celular" % [place, q])
			_free(d)
	# repeated meshes are grouped (one MultiMesh for every drum / jug / lamp)
	var g: PropDecor = _decor("garage", 3)
	for id in ["oil_drum", "fuel_jug", "factory_lamp"]:
		var mmi: MultiMeshInstance3D = g.get_node_or_null("Props_" + id)
		check(mmi != null and mmi.multimesh.instance_count >= 2, "agrupado em MultiMesh: " + id)
	check(g.clock != null and g.map_node != null, "relogio e mapa na garagem")
	_free(g)


func test_map_is_clickable_and_camera_guard() -> void:
	var host := Node3D.new()
	_root().add_child(host)
	var d: PropDecor = PropDecor.make(host, "office", 1)
	check(d.map_node != null and d.map_node.material_override is ShaderMaterial, "mapa com o nosso Japao")
	var cam := Camera3D.new()
	host.add_child(cam)
	var mc: Vector3 = d.map_node.global_transform * PropCatalog.box("route_map").get_center()
	cam.global_position = mc + Vector3(2.2, 0.2, 0.3)
	cam.look_at(mc, Vector3.UP)
	check(d.map_hit(cam, cam.unproject_position(mc)), "clicar no meio do mapa acerta")
	check(not d.map_hit(cam, cam.unproject_position(mc + Vector3(0, 1.6, 0))), "clicar acima do mapa nao acerta")
	_root().remove_child(host)
	host.free()
	var g: PropDecor = _decor("garage", 2)
	var sb: AABB = PropFrame.shelf_box()
	check(g.clear_height(sb.get_center()) >= sb.end.y, "camera nunca fica dentro da estante")
	check(g.clear_height(Vector3(0, 1.0, -6.0)) == -INF, "no meio do galpao a camera e livre")
	_free(g)


func test_menu_campaign_spot_has_the_office_and_the_map_on_screen() -> void:
	var s: Node = _root().get_node("Settings")
	var old_q: int = int(s.get("quality"))
	s.set("quality", 1)
	var old_size: Vector2i = _root().size
	_root().size = Vector2i(1920, 1080)                          # the 16:9 of the PC / phone, not the square headless window
	var st := MenuBgTruckStop.new()
	_root().add_child(st)
	s.set("quality", old_q)
	if st.shop.is_empty():
		_root().remove_child(st)
		st.free()
		_root().size = old_size
		return
	check(st.office != null and st.office.clock != null, "relogio do escritorio da Campanha")
	st.focus_spot("campaign")
	for i in 3:
		st._place_camera(1.0)
	var mc: Vector3 = st.office.map_node.global_transform * PropCatalog.box("route_map").get_center()
	var vs: Vector2 = st.get_viewport().get_visible_rect().size
	var sp: Vector2 = st.cam.unproject_position(mc)
	check(not st.cam.is_position_behind(mc) and sp.x > vs.x * 0.32 and sp.x < vs.x and sp.y > 0.0 and sp.y < vs.y,
			"mapa na tela, fora da coluna do menu: %s de %s" % [sp, vs])
	check(st.map_hit(sp), "o mapa do fundo do menu e clicavel")
	var clk: Vector3 = st.office.clock.global_position
	check(not st.cam.is_position_behind(clk) and st.cam.unproject_position(clk).y > 0.0, "relogio aparece na vista da Campanha")
	_root().remove_child(st)
	st.free()
	_root().size = old_size
