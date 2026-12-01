extends TestCase
## T-300: main menu with painted banners and the living truck-stop scene. Navigation by keyboard/controller (focus
## neighbours + ui_down/ui_up), touch/mouse press, first focus quiet (no click, no camera move), spotlight -> camera
## place for every banner, 0.3 s confirm, horn + headlights, workshop door, radio and diary from the profile, kanji
## font coverage, quality scaling and the protocol untouched.

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _home() -> MenuHome:
	var layer := CanvasLayer.new()
	_root().add_child(layer)
	var h := MenuHome.new()
	h.build(_gs())
	layer.add_child(h)
	return h


func _free(n: Node) -> void:
	var top: Node = n.get_parent() if n.get_parent() is CanvasLayer else n
	top.get_parent().remove_child(top)
	top.free()


func test_items_texts_and_looks() -> void:
	var ids: Array[String] = []
	for it in MenuHome.MAIN_ITEMS + MenuHome.SIDE_ITEMS:
		ids.append(String(it[0]))
		var txt: String = Tr.t(String(it[1]))
		check(txt != String(it[1]) and txt.strip_edges() != "", "texto pt-BR de %s" % it[0])
		check(MenuBannerLook.LOOKS.has(String(it[0])), "visual da faixa %s" % it[0])
	check_eq(ids, ["campaign", "freight", "garage", "multiplayer", "quick", "shop", "settings", "diary", "quit"], "ordem das faixas (T-494: LOJA no fim da coluna)")
	for it in MenuHome.MAIN_ITEMS:                               # T-311: faixas grandes so com o nome
		check_eq(String(it[2]), "", "faixa grande %s sem icone" % it[0])
	for it in MenuHome.SIDE_ITEMS:                               # T-309: icone no lugar do kanji (so nas pequenas)
		check(UiKit.icon(String(it[2])) != null, "icone da faixa %s (%s)" % [it[0], it[2]])
	var h: MenuHome = _home()
	for b in h.banners:
		check_eq(b.has_icon(), b.small, "faixa %s: icone so se for pequena" % b.id)
	_free(h)


## T-309: a fonte de pincel ficou so para os letreiros do patio 3D (mundo do jogo), nao para a interface.
func test_brush_font_has_every_world_sign_kanji() -> void:
	var font: Font = MenuBanner.kanji_font()
	for ch in "運送受付整備工場営業中食堂爆走":
		check(font.has_char(ch.unicode_at(0)), "fonte de pincel sem o kanji %s" % ch)


func test_first_focus_is_quiet_and_keyboard_moves_down_and_wraps() -> void:
	var h: MenuHome = _home()
	var spots: Array[String] = []
	h.spotlight.connect(func(id: String) -> void: spots.append(id))
	h.focus_first("campaign")
	check(h.banner("campaign").has_focus(), "Campanha comeca com foco")
	check(spots.is_empty(), "primeiro foco nao move a camera nem toca o rele")
	var down := InputEventAction.new()
	down.action = "ui_down"
	down.pressed = true
	_root().push_input(down)
	check(h.banner("freight").has_focus(), "seta para baixo vai para Fretes")
	check_eq(spots, ["freight"] as Array[String], "foco novo pede o lugar da camera")
	for i in 3:
		_root().push_input(down)
	check(h.banner("quick").has_focus(), "desce ate Corrida rapida")
	_root().push_input(down)
	check(h.banner("shop").has_focus(), "T-494: depois da Corrida rapida vem a LOJA")
	_root().push_input(down)
	check(h.banner("settings").has_focus(), "da ultima faixa grande para a fileira pequena")
	var right := InputEventAction.new()
	right.action = "ui_right"
	right.pressed = true
	_root().push_input(right)
	check(h.banner("diary").has_focus(), "direita na fileira pequena: Diario")
	_root().push_input(right)
	_root().push_input(right)
	check(h.banner("settings").has_focus(), "fileira pequena da a volta")
	var up := InputEventAction.new()
	up.action = "ui_up"
	up.pressed = true
	_root().push_input(up)
	check(h.banner("shop").has_focus(), "seta para cima volta para a ultima faixa grande (LOJA)")
	_free(h)


func test_confirm_waits_and_emits() -> void:
	var h: MenuHome = _home()
	var chosen: Array[String] = []
	h.chosen.connect(func(id: String) -> void: chosen.append(id))
	var b: MenuBanner = h.banner("garage")
	check_near(MenuBanner.CONFIRM_S, 0.3, 0.001, "animacao de confirmacao de 0,3 s")
	b.pressed.emit()
	check(b.busy, "confirmacao em andamento")
	check(chosen.is_empty(), "a tela nao abre antes dos 0,3 s")
	b.pressed.emit()                                     # second press during the animation is ignored
	b.finish_confirm()
	check_eq(chosen, ["garage"] as Array[String], "depois da animacao abre a Garagem uma vez")
	_free(h)


func test_touch_or_click_presses_the_banner() -> void:
	var h: MenuHome = _home()
	for k in 3:                                         # lay the containers out now (no frame passes in the test)
		_sort(h)
	var b: MenuBanner = h.banner("multiplayer")
	var c: Vector2 = b.get_global_rect().get_center()
	check(b.get_global_rect().size.x > 100.0, "faixa com tamanho depois do layout")
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()           # touch arrives as mouse (emulate_mouse_from_touch)
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = _root().get_final_transform() * c     # canvas (960x540 base) -> window pixels
		ev.global_position = ev.position
		_root().push_input(ev)
	check(b.has_focus(), "toque da o foco a faixa")
	check(b.busy, "toque confirma a faixa (animacao de 0,3 s)")
	b.finish_confirm()
	_free(h)


func _sort(n: Node) -> void:
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func test_lit_follows_focus() -> void:
	var h: MenuHome = _home()
	var b: MenuBanner = h.banner("freight")
	b.grab_focus()
	for i in 10:
		b._process(0.05)
	check_near(b.lit, 1.0, 0.01, "faixa com foco acende")
	h.banner("garage").grab_focus()
	for i in 10:
		b._process(0.05)
	check_near(b.lit, 0.0, 0.01, "faixa sem foco apaga")
	_free(h)


func test_scene_places_horn_and_door() -> void:
	var st := MenuBgTruckStop.new()
	_root().add_child(st)
	for it in MenuHome.MAIN_ITEMS + MenuHome.SIDE_ITEMS:
		check(not st.spot_frame(String(it[0])).is_empty(), "lugar da camera para %s" % it[0])
	st.focus_spot("garage")
	check_eq(st.spot, "garage", "camera vai para a oficina")
	for i in 40:
		st._animate(0.05)
	check(st.door_open > 0.99, "porta da oficina abre com o foco na Garagem")
	st.focus_spot("freight")
	for i in 40:
		st._animate(0.05)
	check(st.door_open < 0.01, "porta fecha quando o foco sai")
	check(not st.headlights_on(), "estacionado: farois apagados")
	st.honk()
	check(st.headlights_on(), "buzina acende os farois")
	for i in int(MenuBgTruckStop.HEADLIGHT_S / 0.1) + 2:
		st._animate(0.1)
	check(not st.headlights_on(), "farois apagam depois de alguns segundos")
	check(st.ground.light_count() > 6 and st.ground.light_count() <= MenuStopGround.MAX_LIGHTS, "neon refletido nas pocas")
	check(st.life.exhaust != null or st.q <= 0, "fumaca do escapamento em marcha lenta")
	st.focus_hero()
	check_eq(st.spot, "", "volta para a vitrine")
	_root().remove_child(st)
	st.free()


func test_quality_scaling() -> void:
	check_eq(MenuStopLife.rain_amount(0), 0, "Baixa sem chuva de particulas")
	for q in 3:
		check(MenuStopLife.rain_amount(q + 1) > MenuStopLife.rain_amount(q), "mais chuva por qualidade (%d)" % q)
		check(MenuStopLife.cars_count(q + 1) > MenuStopLife.cars_count(q), "mais carros por qualidade (%d)" % q)
	check(MenuStopLife.insects_per_lamp(1) <= 12, "celular (Media) com poucos insetos")
	var g := MenuStopGround.new()
	for i in MenuStopGround.MAX_LIGHTS:
		check(g.add_light(Vector3(i, 5, 0), Color.WHITE, 1.0) == i, "luz %d registrada" % i)
	check_eq(g.add_light(Vector3.ZERO, Color.WHITE, 1.0), -1, "limite de luzes refletidas")


func test_radio_and_diary_from_profile() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var msgs: PackedStringArray = MenuRadio.messages(gs)
	check(msgs.size() >= 4, "radio com o resumo")
	var total: int = FreightMarket.all_routes().size()
	var stages: int = gs.campaign().all_stages().size()         # T-313: o radio conta as etapas da Campanha
	check_eq(msgs[0], Tr.t("menu.radio_campaign", [0, stages]), "campanha 0 de N no perfil novo")
	for m in msgs:
		check(not m.contains("menu.") and m.strip_edges() != "", "mensagem com texto: %s" % m)
	var rows: Array = DrivingDiary.rows(gs)
	check_eq(rows.size(), total, "uma linha por trecho no diario")
	check_eq(String(rows[0][1]), Tr.t("diary.none"), "sem recorde ainda")
	var r0: RouteDef = FreightMarket.all_routes()[0]
	gs.profile["routes_done"][String(r0.id)] = {"won": true, "best_time": 125.4, "best_position": 1}
	rows = DrivingDiary.rows(gs)
	check_eq(String(rows[0][2]), Tr.t("diary.position", [1]), "melhor posicao no diario")
	check_eq(String(rows[0][3]), Tr.t("diary.status_won"), "trecho vencido")
	check_eq(MenuRadio.messages(gs)[0], Tr.t("menu.radio_campaign", [0, stages]), "frete vencido nao e etapa da Campanha (T-313)")
	CampaignProgress.record(gs.profile, gs.campaign().all_stages()[0], {"outcome": "win", "position": 1, "time": 120.0})
	check_eq(MenuRadio.messages(gs)[0], Tr.t("menu.radio_campaign", [1, stages]), "radio conta a etapa vencida")
	gs.new_profile()


func test_logo_texts_and_protocol() -> void:
	check_eq(Tr.t("game.title"), "CHROME DYNASTY", "nome no logo")
	check_eq(Tr.t("game.subtitle"), "Truck Dekotora", "subtitulo no logo")
	check_eq(String(ProjectSettings.get_setting("application/config/name")), "Chrome Dynasty: Truck Dekotora", "titulo da janela")
	check(OS.get_user_data_dir().to_lower().ends_with("app_userdata/kaido bakuso"), "pasta de dados antiga mantida (perfil nao some)")
	check(Protocol.VERSION >= 33, "o menu nao muda o protocolo de rede (33 = T-354, 34 = T-436)")


## T-571: the demo menu has no Multiplayer banner (no public server, traffic not encrypted yet); the rest is the same and
## the keyboard focus still goes round the column; the full game keeps all of them.
func test_demo_menu_has_no_multiplayer_banner() -> void:
	GameEdition.use_for_tests(GameEdition.demo_def())
	var h: MenuHome = _home()
	check(h.banner("multiplayer") == null, "demo: sem a faixa Multiplayer")
	for id in ["campaign", "freight", "garage", "quick", "shop", "settings", "diary", "quit"]:
		check(h.banner(id) != null, "demo: faixa %s continua" % id)
	check_eq(h.banners.size(), MenuHome.MAIN_ITEMS.size() - 1 + MenuHome.SIDE_ITEMS.size(), "demo: uma faixa a menos")
	var last_main: MenuBanner = h.banner("shop")
	check_eq(last_main.get_node(last_main.focus_neighbor_bottom), h.banner("settings"), "foco: da ultima faixa grande vai para as pequenas")
	check_eq(h.banner("campaign").get_node(h.banner("campaign").focus_neighbor_top), h.banner("settings"), "foco: de cima da primeira volta ao rodape")
	_free(h)
	GameEdition.use_for_tests(null)
	var f: MenuHome = _home()
	check(f.banner("multiplayer") != null, "jogo completo: Multiplayer continua")
	_free(f)
