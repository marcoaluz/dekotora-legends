extends TestCase
## T-323: the freight booth with the clerk (Fretes) and the shop front with shelves behind the route-map table
## (Campaign) in the menu yard. Pieces built, clerk light enough and animated (idle loop, waves when the camera comes,
## bows when the market opens, back to his papers when it leaves), the T-300 camera still frames the clerk and the
## table (with the shelves behind it, clear of the menu column), the old tube flickers, quality scaling, APK weight
## and the raw packs out of Git and out of the game.

const IN_TREE := true
const RAW_PACKS := "docs/Referencias/Menu - Objetos/"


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


## Camera straight at the place (no crane travel) — what the player sees once it settles.
func _settle(st: MenuBgTruckStop, id: String) -> void:
	st.focus_spot(id)
	for i in 3:
		st._place_camera(1.0)


func _head(c: FreightClerk) -> Vector3:
	var b: int = c.skeleton.find_bone("mixamorig_Head")
	return c.skeleton.global_transform * c.skeleton.get_bone_global_pose(b).origin


func _seen(st: MenuBgTruckStop, p: Vector3, min_x: float) -> bool:
	if not st.cam.is_position_in_frustum(p) or st.cam.is_position_behind(p):
		return false
	var vs: Vector2 = st.get_viewport().get_visible_rect().size
	var sp: Vector2 = st.cam.unproject_position(p)
	return sp.x >= vs.x * min_x and sp.x <= vs.x and sp.y >= 0.0 and sp.y <= vs.y


func test_pieces_are_built() -> void:
	check(MenuStopT323.enabled(), "pecas da T-323 presentes (glb da casinha e da loja)")
	var st: MenuBgTruckStop = _scene()
	check(not st.booth.is_empty() and not st.shop.is_empty(), "casinha e fachada da loja montadas")
	check(st.clerk != null and st.clerk.is_inside_tree(), "atendente dentro da casinha")
	check_eq(String((st.booth["sign"] as Label3D).text), "運送受付", "letreiro do mundo (T-309: japones so no cenario)")
	var s: Node3D = st.shop["node"]
	for n in ["TerraceDeck", "RoadMapPaper", "PendantLamp"]:
		check(s.get_node_or_null(n) != null, "terraco: %s" % n)
	var deck: MeshInstance3D = s.get_node("TerraceDeck")
	var map: MeshInstance3D = st.shop["map"]
	var top: float = deck.global_position.y + MenuStopTerrace.DECK_SIZE.y * 0.5
	check(top > 0.0 and top < map.global_position.y - 0.5, "piso do terraco no chao, abaixo da mesa")
	var dz: float = absf(deck.global_position.z - map.global_position.z)
	check(dz < 0.2, "piso centrado na mesa (%.2f m)" % dz)
	_free(st)


func test_clerk_is_light_and_has_the_clips() -> void:
	var st: MenuBgTruckStop = _scene()
	var c: FreightClerk = st.clerk
	var tris: int = c.triangles()
	check(tris > 3000 and tris < 12000, "atendente leve: %d triangulos (< 12 mil)" % tris)
	check(c.skeleton != null and c.skeleton.get_bone_count() <= 70, "esqueleto Mixamo (%d ossos)" % (c.skeleton.get_bone_count() if c.skeleton else 0))
	for clip in FreightClerk.CLIPS:
		check(c.anim.has_animation(clip), "clipe %s" % clip)
	check_eq(c.anim.get_animation("idle").loop_mode, Animation.LOOP_LINEAR, "idle em loop")
	check_eq(c.current_clip(), "idle", "comeca no idle")
	var g: float = c.anim.get_animation("greet").length
	var b: float = c.anim.get_animation("bow").length
	check(g >= 1.0 and g <= 4.0 and b >= 1.0 and b <= 4.0, "aceno %.1f s e reverencia %.1f s" % [g, b])
	_free(st)


func test_clerk_greets_bows_and_goes_back() -> void:
	var st: MenuBgTruckStop = _scene()
	var c: FreightClerk = st.clerk
	st.focus_spot("freight")
	for i in 5:                                           # the camera is still on its way: no wave yet
		c._process(0.1)
	check_eq(c.current_clip(), "idle", "espera a camera chegar")
	for i in 6:
		c._process(0.1)
	check_eq(c.current_clip(), "greet", "acena quando a camera chega ao balcao")
	check(c.look.weight > 0.5, "vira a cabeca para a camera (%.2f)" % c.look.weight)
	c.anim.advance(c.anim.get_animation("greet").length + 0.5)
	check_eq(c.current_clip(), "idle", "volta ao idle depois do aceno")
	st.on_screen("market")
	check_eq(c.current_clip(), "bow", "mercado aberto: reverencia")
	c.anim.advance(c.anim.get_animation("bow").length + 0.5)
	check_eq(c.current_clip(), "idle", "volta ao idle depois da reverencia")
	st.focus_spot("garage")
	for i in 20:
		c._process(0.1)
	check(c.look.weight < 0.01, "camera saiu: volta para os papeis")
	_free(st)


func test_camera_frames_the_clerk_and_the_table() -> void:
	var st: MenuBgTruckStop = _scene()
	_settle(st, "freight")
	var head: Vector3 = _head(st.clerk)
	check(_seen(st, head, 0.38), "Fretes: rosto do atendente na tela, fora da coluna do menu")
	check(st.cam.global_position.z < MenuStopT323.BOOTH_AT.z, "Fretes: camera na frente do balcao")
	check(st.cam.global_position.distance_to(head) < 14.0, "Fretes: perto o bastante para ler o atendente")
	_settle(st, "campaign")
	var map: Vector3 = (st.shop["map"] as Node3D).global_position
	check(_seen(st, map, 0.38), "Campanha: mapa da mesa na tela, fora da coluna do menu")
	var rack := Vector3(MenuStopBuild.STORE_X - 1.3, 1.4, map.z)
	check(_seen(st, rack, 0.3), "Campanha: estantes da loja ao fundo")
	check(st.cam.global_position.x > MenuStopBuild.STORE_X + 0.5, "Campanha: camera do lado de fora do vidro")
	_free(st)


func test_tube_flickers_now_and_then() -> void:
	var st: MenuBgTruckStop = _scene()
	var low: int = 0
	var high: int = 0
	for i in 600:                                         # 30 s
		st._animate(0.05)
		st._t += 0.05
		if st.tube_level() < 0.5:
			low += 1
		else:
			high += 1
	check(low > 0 and low < high / 10, "tubo pisca de vez em quando (%d de %d quadros apagado)" % [low, low + high])
	_free(st)


func test_quality_scaling() -> void:
	var low: MenuBgTruckStop = _scene(0)
	check(low.shop["smoke"] == null, "Baixa: sem fumaca do cigarro")
	check_eq((low.booth["lights"] as Array).size(), 2, "Baixa: 2 luzes na casinha")
	_free(low)
	var mid: MenuBgTruckStop = _scene(1)
	var sm: CPUParticles3D = mid.shop["smoke"]
	check(sm != null and sm.amount <= 14, "Media (celular): fumaca leve")
	check_eq((mid.booth["lights"] as Array).size(), 3, "Media: luz da porta")
	_free(mid)


func test_old_boxes_still_work() -> void:
	var n := Node3D.new()
	_root().add_child(n)
	var signs: Dictionary = MenuStopBuild.store(n, false)
	MenuStopBuild.freight_office(n)
	check(signs.has("open_sign") and n.get_child_count() > 40, "-- --no-t323: loja e balcao antigos")
	_root().remove_child(n)
	n.free()


## Weight in the APK: what Android carries (imported scenes + ETC2 textures) < 4 MB; no raw pack file in the game.
func test_apk_weight_budget() -> void:
	var total: int = 0
	for dir in ["res://assets/people/clerk/", "res://assets/scenery/menu_t323/", "res://assets/textures/menu_t323/"]:
		for f in DirAccess.get_files_at(dir):
			check(not (f.get_extension().to_lower() in ["fbx", "mb", "max", "obj", "blend", "unitypackage", "tga", "tif"]),
					"arquivo bruto fora do jogo: %s%s" % [dir, f])
			if not f.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			var p: String = String(cfg.get_value("remap", "path.etc2", cfg.get_value("remap", "path", "")))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	check(total > 500 * 1000 and total < 4 * 1000 * 1000, "T-323 < 4 MB no APK (tem %.2f MB)" % (total / 1.0e6))
	var gi: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../.gitignore"))
	check(RAW_PACKS in gi, ".gitignore com a pasta dos objetos brutos (%s)" % RAW_PACKS)
