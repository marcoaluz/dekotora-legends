extends TestCase
## T-494: the SHOP building of the menu yard (Marco: "a Loja e um estabelecimento do lado de fora") and its screen.
## Building: merged mesh (few draw calls), 2 sliding doors that open with the LOJA focus, own LOJA sign, the EM BREVE /
## ABERTO board, the camera frames it clear of the menu column, tap on the front, light budget per quality, no new
## texture. Menu: LOJA banner (sub line "em breve" in the beta). Door: switches off = "Em breve" (as before); on = the
## shop screen with one tab per switch (GEMAS, VIP, KITS, PASSE) + EXTRAS. Real money locked: packs and the Premium go
## through the fake store (debug build); kits never sell yet; the history lists what was bought.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=shop_t494

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _flags(names: Array) -> void:
	var f := ShopFlags.new()
	for n in names:
		f.set(String(n), true)
	ShopFlags.use_for_tests(f)
	Dialogos.fechar_todos()
	ShopTestStore.reset(_gs())
	TimeProvider.fake_now = 1_800_000_000
	_gs().new_profile()


func _done() -> void:
	Dialogos.fechar_todos()
	ShopTestStore.reset(_gs())
	for m in ["vip_test_store", "vip_test_token", ShopScreen.JUMP_META]:
		if _gs().has_meta(m):
			_gs().remove_meta(m)
	_gs().new_profile()
	ShopFlags.use_for_tests(null)
	TimeProvider.reset_fakes()


func _scene(q: int = 1) -> MenuBgTruckStop:
	var s: Node = _root().get_node("Settings")
	var old_q: int = int(s.get("quality"))
	s.set("quality", q)
	var st := MenuBgTruckStop.new()
	_root().add_child(st)
	s.set("quality", old_q)
	return st


func _free(n: Node) -> void:
	n.get_parent().remove_child(n)
	n.free()


func _settle(st: MenuBgTruckStop, id: String) -> void:
	st.focus_spot(id)
	for i in 3:
		st._place_camera(1.0)


func _seen(st: MenuBgTruckStop, p: Vector3, min_x: float) -> bool:
	if not st.cam.is_position_in_frustum(p) or st.cam.is_position_behind(p):
		return false
	var vs: Vector2 = st.get_viewport().get_visible_rect().size
	var sp: Vector2 = st.cam.unproject_position(p)
	return sp.x >= vs.x * min_x and sp.x <= vs.x and sp.y >= 0.0 and sp.y <= vs.y


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _texts(n: Node) -> String:
	var out: PackedStringArray = []
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for b in n.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return " | ".join(out)


func _shop_of(n: Node) -> ShopScreen:
	for c in n.get_children():
		if c is ShopScreen:
			return c
	return null


## Surfaces drawn by a node tree (≈ draw calls: each surface of each mesh, each Label3D, each MultiMesh).
func _draws(n: Node) -> int:
	var d: int = 0
	for c in n.find_children("*", "", true, false):
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			d += (c as MeshInstance3D).mesh.get_surface_count()
		elif c is MultiMeshInstance3D or c is Label3D:
			d += 1
	return d


func test_building_pieces_sign_and_board() -> void:
	_flags([])
	var st: MenuBgTruckStop = _scene()
	check(not st.loja.is_empty(), "predio da Loja montado no patio")
	var n: Node3D = st.loja["node"]
	check(n.get_parent() == st, "predio dentro do cenario do menu")
	check_eq((st.loja["doors"] as Array).size(), 2, "2 portas de vidro de correr")
	check_eq(String((st.loja["sign"] as Label3D).text), "LOJA", "letreiro proprio LOJA (sem marca real)")
	check_eq(String((st.loja["board"] as Label3D).text), "EM BREVE", "beta: plaquinha EM BREVE na porta")
	var mesh: Mesh = (st.loja["mesh"] as MeshInstance3D).mesh
	check(mesh.get_surface_count() <= 4, "caixas juntas numa malha so (%d superficies)" % mesh.get_surface_count())
	var front: Vector3 = MenuStopShop.point(Vector3(0, 0, 0))
	check(front.x > MenuStopBuild.STORE_X - 0.5 and front.z < -21.0, "ao lado da loja de conveniencia, virado para o patio")
	check(MenuStopShop.point(Vector3(0, 0, -1)).x > front.x, "frente virada para o patio (+X)")
	_free(st)
	_flags(["vip"])
	var st2: MenuBgTruckStop = _scene()
	check_eq(String((st2.loja["board"] as Label3D).text), "ABERTO", "com um interruptor ligado: ABERTO")
	_free(st2)
	_done()


func test_doors_open_with_the_shop_focus() -> void:
	_flags([])
	var st: MenuBgTruckStop = _scene()
	var doors: Array = st.loja["doors"]
	var x0: Array[float] = []
	for d in doors:
		x0.append((d as Node3D).position.x)
	st.focus_spot("shop")
	check_eq(st.spot, "shop", "camera vai para a Loja")
	for i in 30:
		st._animate(0.05)
	check(float(st.loja["open"]) > 0.99, "portas abertas com o foco na LOJA")
	for i in doors.size():
		check(absf((doors[i] as Node3D).position.x - x0[i]) > 0.9, "porta %d correu para o lado" % i)
	st.focus_spot("garage")
	for i in 30:
		st._animate(0.05)
	check(float(st.loja["open"]) < 0.01, "portas fecham quando o foco sai")
	check(st.door_open > 0.99, "a garagem continua abrindo as portas dela")
	_free(st)
	_done()


func test_camera_frames_the_shop_and_tap_opens() -> void:
	_flags([])
	var st: MenuBgTruckStop = _scene()
	_settle(st, "shop")
	var sign: Label3D = st.loja["sign"]
	check(_seen(st, sign.global_position, 0.3), "letreiro LOJA na tela, fora da coluna do menu")
	for d in st.loja["doors"]:
		check(_seen(st, (d as Node3D).global_position + Vector3(0, 1.2, 0), 0.3), "porta na tela")
	check(st.cam.global_position.x > MenuStopShop.AT.x + 8.0, "camera no patio, na frente da Loja")
	var sp: Vector2 = st.cam.unproject_position(sign.global_position)
	check(st.shop_hit(sp), "tocar no letreiro acerta o predio")
	check(not st.shop_hit(Vector2(2.0, 2.0)), "tocar no ceu nao abre a Loja")
	_free(st)
	_done()


func test_budget_and_no_new_texture() -> void:
	_flags([])
	var st: MenuBgTruckStop = _scene(1)
	var n: Node3D = st.loja["node"]
	var draws: int = _draws(n)
	check(draws <= 16, "Loja leve: %d chamadas de desenho (<= 16)" % draws)
	check_eq((st.loja["lights"] as Array).size(), 1, "Media: 1 luz")
	check(st.ground.light_count() <= MenuStopGround.MAX_LIGHTS, "reflexos nas pocas dentro do limite")
	var tris: int = 0
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for s in m.get_surface_count():
			var mat: Material = m.surface_get_material(s)
			if mi.material_override != null:
				mat = mi.material_override
			check(not (mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null), "sem textura nova (%s)" % mi.name)
			var arr: Array = m.surface_get_arrays(s)
			var idx: Variant = arr[Mesh.ARRAY_INDEX]
			tris += ((idx as PackedInt32Array).size() if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	check(tris < 3000, "poucos triangulos (%d)" % tris)
	_free(st)
	var low: MenuBgTruckStop = _scene(0)
	check_eq((low.loja["lights"] as Array).size(), 0, "Baixa: sem luz (so as partes acesas)")
	_free(low)


func test_menu_banner() -> void:
	_flags([])
	var ids: Array[String] = []
	for it in MenuHome.MAIN_ITEMS:
		ids.append(String(it[0]))
	check("shop" in ids, "faixa LOJA no menu")
	check(MenuBannerLook.LOOKS.has("shop"), "visual da faixa LOJA")
	check_eq(Tr.t("menu.shop"), "LOJA", "texto da faixa")
	var layer := CanvasLayer.new()
	_root().add_child(layer)
	var h := MenuHome.new()
	h.build(_gs())
	layer.add_child(h)
	check_eq(h.banner("shop").sub_text, "em breve", "beta: a faixa nao promete gemas nem VIP")
	_free(layer)
	_flags(["loja_gemas"])
	var layer2 := CanvasLayer.new()
	_root().add_child(layer2)
	var h2 := MenuHome.new()
	h2.build(_gs())
	layer2.add_child(h2)
	check_eq(h2.banner("shop").sub_text, Tr.t("menu.shop_sub"), "loja ligada: gemas, VIP e kits")
	_free(layer2)
	_done()


func test_door_soon_with_switches_off() -> void:
	_flags([])
	var holder := Control.new()
	_root().add_child(holder)
	var dlg: DialogoDekotora = ShopEntry.open("loja", holder)
	check(dlg != null, "interruptores desligados: porta Em breve (como na T-489)")
	check(_shop_of(holder) == null, "sem tela da Loja no beta")
	check(not ShopFlags.is_on("compra_real"), "compra_real travada")
	_free(holder)
	_done()


func test_tabs_follow_the_switches() -> void:
	_flags(["vip"])
	check_eq(ShopScreen.tabs_on(), ["vip", "extras"] as Array[String], "so o VIP ligado: abas VIP e EXTRAS")
	_flags(["vagas_caminhao"])
	check(ShopEntry.is_open("loja"), "vagas ligadas tambem abrem a Loja (aba EXTRAS)")
	check_eq(ShopScreen.tabs_on(), ["extras"] as Array[String], "so vagas: EXTRAS")
	ShopFlags.use_for_tests(ShopFlags.all_on())
	check_eq(ShopScreen.tabs_on(), ["gems", "vip", "kits", "pass", "extras"] as Array[String], "tudo ligado: 5 abas")
	var holder := Control.new()
	_root().add_child(holder)
	check(ShopEntry.open("passe", holder) == null, "porta do Passe abre a tela")
	var s: ShopScreen = _shop_of(holder)
	check(s != null and s.tab == "pass", "abre direto na aba PASSE")
	_free(holder)
	_done()


func test_gems_tab_and_test_store() -> void:
	_flags(["loja_gemas"])
	var holder := Control.new()
	_root().add_child(holder)
	ShopEntry.open("loja", holder)
	var s: ShopScreen = _shop_of(holder)
	check(s != null and s.tab == "gems", "Loja abre na aba GEMAS")
	_sort(s)
	var packs: Node = s.find_child("Packs", true, false)
	check_eq(packs.get_child_count(), 5, "5 pacotes (o de R$ 250 escondido: idade desconhecida = menor)")
	check(s.find_child("Pack_gems_6000", true, false) == null, "pacote de R$ 250 escondido")
	check(_texts(s).contains("R$ 49,90"), "preco de referencia em R$")
	check(not (s.ui["main"] as Control).visible, "aba GEMAS sem neon (cada pacote tem a sua tecla)")
	var r: Dictionary = ShopTestStore.buy(_gs(), "gems_1100")
	check_eq(String(r["reason"]), "test", "loja falsa entrega no build de teste")
	check_eq(Wallet.gems_paid(_gs().profile), 1100, "1.100 gemas pagas na carteira")
	check(_texts(s).contains("1100") or _texts(s).contains("1.100"), "saldo atualizado na tela")
	var lines: Array = ShopTabExtras.history_lines(_gs().profile, 8)
	check(lines.size() == 1 and String(lines[0]).contains("Maleta de gemas"), "historico: %s" % str(lines))
	ShopTestStore.buy(_gs(), "gems_starter")
	s.show_tab("gems")
	_sort(s)
	var starter: Node = s.find_child("Pack_gems_starter", true, false)
	check((starter.find_child("Buy", true, false) as Button).disabled, "pacote de estreia: 1 por conta")
	_free(holder)
	_done()


func test_kits_never_sell_yet() -> void:
	_flags(["loja_kits_chefes"])
	var holder := Control.new()
	_root().add_child(holder)
	ShopEntry.open("kits", holder)
	var s: ShopScreen = _shop_of(holder)
	var rows: int = 0
	for k in ShopCatalog.main().kits:
		var row: Node = s.find_child("Kit_" + String(k.id), true, false)
		check(row != null, "linha do %s" % k.id)
		check((row.find_child("Buy", true, false) as Button).disabled, "%s ainda nao vende" % k.id)
		check(row.find_child("Reason", true, false) != null, "%s mostra o motivo" % k.id)
		rows += 1
	check_eq(rows, 9, "9 kits")
	var daigo: KitDef = ShopCatalog.main().kit("kit_daigo")
	check_eq(ShopTabs.kit_state(_gs().profile, daigo, ShopCatalog.main()), "locked", "perfil novo: kit trancado")
	_free(holder)
	_done()


func test_pass_premium_and_vip_tab() -> void:
	ShopFlags.use_for_tests(ShopFlags.all_on())
	Dialogos.fechar_todos()
	ShopTestStore.reset(_gs())
	_gs().new_profile()
	var holder := Control.new()
	_root().add_child(holder)
	ShopEntry.open("passe", holder)
	var s: ShopScreen = _shop_of(holder)
	check_eq((s.ui["main"] as Button).text, "PREMIUM · R$ 49,99", "neon do Premium com o preco do Marco")
	var dlg: DialogoDekotora = s.ask_real("pass_s1_premium", "Passe", ["x"], "R$ 49,99")
	check(dlg != null, "confirmacao antes de pagar")
	dlg.answered.emit("comprar")
	check(Wallet.has_entitlement(_gs().profile, ShopCatalog.main().season_pass.entitlement_key()), "Premium de teste ativo")
	check(not (s.ui["main"] as Control).visible, "Premium ja seu: neon some")
	check(String((s.ui["msg"] as Label).text).contains("TESTE"), "mensagem diz que foi compra de teste")
	s.show_tab("vip")
	check_eq(String((s.ui["main"] as Node).get_meta("action")), "vip", "aba VIP: neon abre a tela do VIP")
	ShopTabs.main_action(s)
	var vip: VipScreen = null
	for c in s.get_children():
		if c is VipScreen:
			vip = c
	check(vip != null, "tela do VIP da T-496 por cima da Loja")
	s.show_tab("extras")
	check_eq(String((s.ui["main"] as Node).get_meta("action")), "slots", "EXTRAS: neon leva as vagas da garagem")
	check(s.find_child("Extra_History", true, false) != null and s.find_child("Restore", true, false) != null, "historico e RESTAURAR")
	_gs().set_meta(ShopScreen.JUMP_META, {"tab": "model", "cat": "slots"})
	check_eq(ShopScreen.take_garage_jump(_gs()), {"tab": "model", "cat": "slots"}, "garagem le o pedido da Loja")
	check(ShopScreen.take_garage_jump(_gs()).is_empty(), "pedido lido uma vez so")
	_free(holder)
	_done()


func test_real_money_locked_outside_test_store() -> void:
	_flags(["loja_gemas"])
	check_eq(ShopClient.on_store_result(_gs(), {"state": "purchased", "token": "t", "product": "gems_100"}), "real_off",
			"sem a loja falsa: compras com dinheiro de verdade desligadas")
	check_eq(String(ShopTestStore.buy(_gs(), "nada")["reason"]), "unknown_product", "produto desconhecido recusado")
	check_eq(ShopTestStore.result_text({"reason": "real_off"}, ""), Tr.t("shop.reason.real_off"), "texto de desligado")
	_done()
