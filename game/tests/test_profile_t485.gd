extends TestCase
## T-485: menu de Perfil. Foto e nome no duelo e no resultado; filtro de nome (palavrões pt/en/ja, vazio, longo); troca
## grátis com o interruptor desligado (e paga só com ele ligado e preço); Carreira sobe depois de uma corrida e de um
## frete; save antigo carrega e migra (sem subir SAVE_VERSION); o servidor recebe só o id da galeria (nunca a foto);
## foto própria vira 256 px em user://; imagem ruim não trava; a tela monta nas 4 abas em 960x540 e 1200x540, pt e en.

const IN_TREE := true
const SAVE := "user://test_t485_profile.json"
const OLD_SAVE := "user://test_t485_old.json"
const PHOTO := "user://test_t485_photo.png"
const SRC := "user://test_t485_src.png"
const PROFILES := "user://test_t485_profiles/"


class FakeSettings extends Node:
	var player_name: String = "Jogador"
	var saves: int = 0

	func save_settings() -> void:
		saves += 1


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = SAVE
	gs.new_profile()
	return gs


func _photo_setup() -> void:
	AvatarPhoto.path = PHOTO
	AvatarPhoto.remove()


func _photo_teardown() -> void:
	AvatarPhoto.remove()
	AvatarPhoto.path = AvatarPhoto.FILE
	for f in [SRC, SAVE, OLD_SAVE]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _img(w: int, h: int, col: Color) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(col)
	img.fill_rect(Rect2i(0, 0, w, h / 4), Color.RED)            # a red band on top (tall crop keeps more of the top)
	return img


# ---------------------------------------------------------------- 1. photo + name in the duel and the result

func test_photo_and_name_in_duel_and_result() -> void:
	var gs: Node = _gs()
	check(gs.set_avatar("av_f03"), "avatar da galeria escolhido")
	var st: Node = _root().get_node_or_null("Settings")
	var old_name: String = String(st.player_name)
	st.player_name = "Tigre de Osaka"
	var card: Dictionary = DuelCards.player(gs, 1)
	check_eq(String(card["driver"]), "Tigre de Osaka", "duelo: nome do Perfil na faixa")
	check((card["avatar"] as Dictionary).get("tex", null) is Texture2D, "duelo: foto do Perfil na faixa")
	check_eq(String((card["avatar"] as Dictionary)["id"]), "av_f03", "duelo: o avatar escolhido")
	var band := DuelBand.new()
	band.cards = [card, card]
	band.phase = "bands"
	_root().add_child(band)
	band.queue_redraw()
	band.queue_free()
	# result screen header: photo + name (the GameState autoload of the runner = profile without choice -> default face)
	var res: Dictionary = {"outcome": "win", "position": 1, "time": 150.0, "pay": 1000, "grade": 0}
	var h: ResultHeader = ResultHeader.make(res)
	check(h.driver_badge != null and h.driver_badge.av.get("tex", null) is Texture2D, "vitoria: foto do jogador no cabecalho")
	check(h.driver_name != null and h.driver_name.text == "Tigre de Osaka", "vitoria: nome do jogador no cabecalho")
	check(h.driver_badge.chosen, "vitoria: moldura dourada")
	var lose: ResultHeader = ResultHeader.make({"outcome": "lose", "position": 2, "time": 160.0, "pay": 0})
	check(lose.driver_badge != null and not lose.driver_badge.chosen, "derrota: foto com aro de aco")
	h.free()
	lose.free()
	st.player_name = old_name
	gs.free()
	_photo_teardown()


# ---------------------------------------------------------------- 2-4. name rules and price

func test_name_filter_blocks_swear_words_and_bad_lengths() -> void:
	var gs: Node = _gs()
	var fs := FakeSettings.new()
	for bad in ["porra total", "Fuck Truck", "Kuso Driver", "Baka", "CARALH0"]:
		var r: Dictionary = ProfileActions.rename(gs, bad, fs)
		check(not bool(r["ok"]) and String(r["why"]) == "blocked", "palavrao recusado: " + bad)
	check_eq(String(ProfileActions.rename(gs, "   ", fs)["why"]), "empty", "nome vazio recusado")
	check_eq(String(ProfileActions.rename(gs, "ab", fs)["why"]), "short", "nome curto recusado")
	check_eq(String(ProfileActions.rename(gs, "Caminhoneiro Lendario", fs)["why"]), "long", "nome com mais de 16 recusado")
	check_eq(String(ProfileActions.rename(gs, "トラック王", fs)["why"]), "chars", "letras fora do alfabeto latino recusadas")
	check_eq(fs.player_name, "Jogador", "nome nao mudou depois das recusas")
	check_eq(ProfileInfo.renames(gs.profile), 0, "recusa nao conta troca")
	fs.free()
	gs.free()
	_photo_teardown()


func test_rename_is_free_with_the_switch_off() -> void:
	var gs: Node = _gs()
	var fs := FakeSettings.new()
	EconomyFlags.use_for_tests(load(EconomyFlags.PATH) as EconomyFlags)
	check(not EconomyFlags.is_on(NameChange.FLAG), "perfil_troca_nome_custo desligado no flags.tres")
	ProfileCoins.test_price = 500
	check_eq(NameChange.cost(gs.profile), 0, "primeira troca gratis")
	var r1: Dictionary = ProfileActions.rename(gs, "Tigre de Osaka", fs)
	check(bool(r1["ok"]) and int(r1["cost"]) == 0, "1a troca feita de graca")
	check_eq(fs.player_name, "Tigre de Osaka", "nome gravado no Settings")
	check_eq(NameChange.cost(gs.profile), 0, "interruptor desligado: 2a troca tambem gratis (mesmo com preco no stub)")
	var r2: Dictionary = ProfileActions.rename(gs, "Lua de Nagoya", fs)
	check(bool(r2["ok"]) and int(r2["cost"]) == 0, "2a troca gratis com o interruptor desligado")
	check_eq(ProfileInfo.renames(gs.profile), 2, "duas trocas contadas")
	check_eq(String(ProfileActions.rename(gs, "Lua de Nagoya", fs)["why"]), "same", "mesmo nome = nada a trocar")
	# switch ON + a price: the stub has no coins -> refused, nothing charged, the name stays
	var on := EconomyFlags.new()
	on.perfil_troca_nome_custo = true
	EconomyFlags.use_for_tests(on)
	check_eq(NameChange.cost(gs.profile), 500, "interruptor ligado: custo do stub")
	var r3: Dictionary = ProfileActions.rename(gs, "Raio de Kobe", fs)
	check(not bool(r3["ok"]) and String(r3["why"]) == "no_coins", "sem moeda: troca recusada")
	check_eq(fs.player_name, "Lua de Nagoya", "nome continua")
	ProfileCoins.test_price = -1
	check_eq(NameChange.cost(gs.profile), 100, "T-491: preco do catalogo = 100 gemas (Marco)")
	var r4: Dictionary = ProfileActions.rename(gs, "Raio de Kobe", fs)
	check(not bool(r4["ok"]) and String(r4["why"]) == "no_coins", "gemas so no servidor: stub recusa, nada cobrado")
	EconomyFlags.use_for_tests(null)
	EconomyFlags.reset_cache()
	check(EconomyFlags.NAMES.has(NameChange.FLAG), "interruptor listado nas Opcoes > Avancado")
	fs.free()
	gs.free()
	_photo_teardown()


# ---------------------------------------------------------------- 5. stats go up after a race and a freight

func test_stats_go_up_after_a_race_and_a_freight() -> void:
	var gs: Node = _gs()
	var st0: Dictionary = (CareerStats.data(gs.profile) as Dictionary).duplicate(true)
	check((st0["partial"] as Array).is_empty(), "perfil novo: nada parcial")
	var t := TruckSim.new()
	gs.configure_truck(t)
	t.finish_position = 1
	t.z = 3000.0
	t.top_speed = 25.0
	t.side_hits = 2
	t.jolts = 1
	var res: Dictionary = RaceRules.build_result(t, 1, 40000, 150.0, 240.0)
	gs.apply_race_result(res, "kanto_1_coast", t)
	var st: Dictionary = CareerStats.data(gs.profile)
	check_eq(int(st["races"]), 1, "corrida contada")
	check_eq(int(st["wins"]), 1, "vitoria contada")
	check_eq(int(st["earned"]), int(res["pay"]), "dinheiro ganho = pagamento")
	check_near(float(st["km_m"]), 3000.0, 0.5, "quilometros")
	check_near(float(st["top_speed"]), 25.0, 0.01, "maior velocidade")
	check_eq(int(st["crashes"]), 3, "batidas (laterais + frente)")
	check(int(st["best_grade"]) >= 0, "melhor nota gravada")
	check_eq(int(st["freights"]), 0, "corrida sem contrato nao e frete")
	# a freight with cargo lost, then a loss
	gs.pending_contract = {"route": "kanto_1_coast", "reward": 40000, "weight_t": 3.0, "cargo": "boxes", "needs": "box"}
	var t2 := TruckSim.new()
	gs.configure_truck(t2)
	t2.finish_position = 1
	t2.z = 2000.0
	var res2: Dictionary = RaceRules.build_result(t2, 1, 40000, 150.0, 240.0)
	res2["cargo_loss_yen"] = 3000
	res2["cargo_loss"] = 0.075
	gs.apply_race_result(res2, "kanto_1_coast", t2)
	check_eq(int(st["freights"]), 1, "frete entregue contado")
	check_eq(int(st["freights_cargo_lost"]), 1, "frete com carga perdida")
	check_eq(int(st["lost_cargo"]), 3000, "dinheiro perdido com a carga")
	var t3 := TruckSim.new()
	gs.configure_truck(t3)
	t3.finish_position = 3
	var res3: Dictionary = RaceRules.build_result(t3, 3, 40000, 160.0, 240.0)
	gs.apply_race_result(res3, "kanto_1_coast", t3)
	check_eq(int(st["races"]), 3, "3 corridas")
	check_eq(int(st["losses"]), 1, "derrota contada")
	check_near(CareerStats.win_rate(gs.profile), 2.0 / 3.0, 0.001, "taxa de vitoria")
	# spending: a part, a repair
	var d: PartDef = gs.part("visor_lamp_row")
	if d != null:
		gs.profile["money"] = 9_000_000
		var before_parts: int = int(st["spent_parts"])
		if gs.buy(d):
			check_eq(int(st["parts_bought"]), 1, "peca comprada contada")
			check(int(st["spent_parts"]) > before_parts, "gasto em pecas")
			check_eq(int((st["parts_rarity"] as Dictionary).get(String(d.rarity) if String(d.rarity) != "" else "comum", 0)), 1, "por raridade")
	gs.profile["systems"]["engine"] = 50.0
	check(gs.repair_system("engine"), "reparo feito")
	check(int(st["spent_repair"]) > 0, "gasto em reparo")
	# saved and loaded back
	gs.load_profile()
	check_eq(CareerStats.get_int(gs.profile, "races"), 3, "Carreira gravada no save")
	gs.free()
	_photo_teardown()


# ---------------------------------------------------------------- 6. old save

func test_old_save_loads_and_migrates() -> void:
	var gs: Node = _gs()
	var old: Dictionary = gs.profile.duplicate(true)
	old.erase("stats")
	old.erase("perfil")
	old["version"] = 2
	old["rev"] = 41
	old["campaign"] = {"stages": {"f01": {"won": true, "tries": 3, "best_time": 150.0}, "f02": {"won": false, "tries": 2}},
		"rewarded": {"f01": true}, "migrated": 1, "ids": 2}
	old["contracts"] = {"seed": 7, "list": [], "done": [{"route": "kanto_1_coast", "paid": 12000}, {"route": "kanto_1_coast", "paid": 8000}]}
	var f := FileAccess.open(OLD_SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	gs.save_path = OLD_SAVE
	gs.load_profile()
	check_eq(int(gs.profile.get("rev", 0)), 41, "save antigo carregado (nao virou perfil novo)")
	check_eq(int(gs.profile["version"]), 2, "SAVE_VERSION continua 2 (servidor antigo nao descarta o save)")
	check_eq(int(gs.SAVE_VERSION), 2, "constante SAVE_VERSION = 2")
	var st: Dictionary = gs.profile.get("stats", {})
	check_eq(int(st.get("schema", 0)), CareerStats.SCHEMA, "stats migrado com versao propria")
	check_eq(int(st["races"]), 5, "corridas = tentativas da Campanha")
	check_eq(int(st["wins"]), 1, "vitorias = fases vencidas")
	check_eq(int(st["losses"]), 4, "derrotas = o resto")
	check_eq(int(st["freights"]), 2, "fretes = historico")
	check_eq(int(st["earned"]), 20000, "ganho = pago no historico")
	check(CareerStats.is_partial(gs.profile, "play_s") and CareerStats.is_partial(gs.profile, "races"), "marcados 'contado desde'")
	check_eq(String(st["since"]), CareerStats.GAME_VERSION, "versao do 'contado desde'")
	var pf: Dictionary = gs.profile.get("perfil", {})
	for k in ["titulo_atual", "titulos_ganhos", "moldura_atual", "avatar", "photo", "renames"]:
		check(pf.has(k), "campo do perfil criado: " + k)
	check(pf["titulos_ganhos"] is Array and (pf["titulos_ganhos"] as Array).is_empty(), "titulos_ganhos vazio")
	check_eq(String(pf["titulo_atual"]), "", "titulo_atual vazio")
	check_eq(String(pf["moldura_atual"]), "", "moldura_atual vazio")
	check(not gs.migrate_profile(), "migracao idempotente (2a vez nao muda nada)")
	gs.free()
	_photo_teardown()


# ---------------------------------------------------------------- 7. network: gallery id only

func test_gallery_avatar_goes_to_server_own_photo_does_not() -> void:
	_photo_setup()
	var gs: Node = _gs()
	check(gs.set_avatar("av_m04"), "avatar da galeria")
	check(AvatarPhoto.save_image(_img(300, 300, Color.BLUE))["ok"], "foto propria salva")
	gs.set_avatar_photo(true)
	check(bool(AvatarDraw.local(gs)["photo"]), "neste aparelho aparece a foto")
	var desc: Dictionary = gs.truck_descriptor()
	check_eq(String(desc.get("avatar", "")), "av_m04", "descritor leva o id da galeria")
	var blob: String = JSON.stringify(gs.profile) + JSON.stringify(desc)
	check(not blob.contains("avatar_photo") and not blob.contains("user://") and not blob.contains("PNG"), "nenhuma foto/caminho no save nem no descritor")
	check(not gs.apply_action("set_avatar", "user://profile/avatar_photo.png"), "servidor recusa caminho de foto")
	check(not gs.apply_action("set_avatar", "photo"), "servidor recusa 'photo'")
	var host := ServerHost.new()
	host.store = ProfileStore.new(PROFILES)
	var code: String = "TST485AV"
	var sp: Node = host.store.get_profile(code)
	sp.set_avatar("av_f01")
	var ok: Dictionary = host._sanitize_loadout(code, {"avatar": "av_f05"})
	check_eq(String(ok["avatar"]), "av_f05", "servidor aceita id da galeria")
	var bad: Dictionary = host._sanitize_loadout(code, {"avatar": "user://profile/avatar_photo.png"})
	check_eq(String(bad["avatar"]), "av_f01", "servidor ignora o que nao e da galeria (fica o do perfil)")
	var other: Dictionary = DuelCards.online({"idx": 1, "bot": false, "name": "Amigo", "paint": "#ffffff", "loadout": ok}, TruckSim.new(), 3)
	check_eq(String((other["avatar"] as Dictionary)["id"]), "av_f05", "o outro jogador ve o avatar da galeria")
	check(not bool((other["avatar"] as Dictionary)["photo"]), "nunca uma foto")
	var bot: Dictionary = DuelCards.online({"idx": 2, "bot": true, "name": "Bot", "paint": "#ffffff", "loadout": {}}, TruckSim.new(), 3)
	check(not bot.has("avatar"), "bot continua com o piloto desenhado")
	check(Protocol.VERSION >= 37, "protocolo 37 (avatar no descritor)")
	host.store.release_all()
	for fn in DirAccess.get_files_at(PROFILES):
		DirAccess.remove_absolute(PROFILES + fn)
	host.free()
	gs.free()
	_photo_teardown()


# ---------------------------------------------------------------- 8-9. own photo: 256 px in user://, bad files

func test_own_photo_is_256_and_saved_in_user() -> void:
	_photo_setup()
	check(_img(640, 960, Color.GREEN).save_png(SRC) == OK, "imagem de origem")
	var r: Dictionary = AvatarPhoto.import_file(SRC)
	check(bool(r["ok"]), "foto importada")
	check(AvatarPhoto.path.begins_with("user://"), "salva em user://")
	var img := Image.load_from_file(ProjectSettings.globalize_path(PHOTO))
	check(img != null and img.get_width() == 256 and img.get_height() == 256, "reduzida para 256 x 256")
	if img != null:
		check(img.get_pixel(128, 10).r > 0.8 and img.get_pixel(128, 10).g < 0.3, "foto alta: corte guarda o alto (rosto)")
	var tex: Texture2D = AvatarPhoto.texture()
	check(tex != null and tex.get_width() == 256, "textura da foto")
	var wide: Image = AvatarPhoto.square(_img(1000, 400, Color.WHITE))
	check(wide.get_width() == 256 and wide.get_height() == 256, "foto larga: quadrado central")
	_photo_teardown()


func test_bad_image_does_not_crash() -> void:
	_photo_setup()
	check(AvatarPhoto.save_image(_img(300, 300, Color.BLUE))["ok"], "foto boa antes")
	var f := FileAccess.open(SRC, FileAccess.WRITE)
	f.store_string("isto nao e uma imagem, so texto com extensao png")
	f.close()
	check_eq(String(AvatarPhoto.import_file(SRC)["error"]), "unreadable", "arquivo que nao e imagem: erro tratado")
	check_eq(String(AvatarPhoto.import_file("user://nao_existe_t485.png")["error"]), "missing", "arquivo que nao existe")
	check_eq(String(AvatarPhoto.import_file("")["error"]), "missing", "caminho vazio")
	_img(8, 8, Color.WHITE).save_png(SRC)
	check_eq(String(AvatarPhoto.import_file(SRC)["error"]), "too_small", "imagem minuscula")
	check(AvatarPhoto.decode(PackedByteArray([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4, 5, 6, 7, 8, 9])) == null, "PNG quebrado = null")
	check(AvatarPhoto.exists() and AvatarPhoto.texture() != null, "a foto antiga continua")
	var cb: Array = []
	if not ProfileActions.has_picker():                            # headless: no system picker -> stub answer, no crash
		ProfileActions.pick_photo("x", func(r: Dictionary) -> void: cb.append(r))
		check(cb.size() == 1 and String(cb[0]["error"]) == "no_picker", "sem seletor do sistema: resposta 'no_picker'")
	_photo_teardown()


# ---------------------------------------------------------------- 10. screen: tabs, sizes, languages

func _settle(c: Control) -> void:
	for i in 6:
		for n in c.find_children("*", "Container", true, false):
			(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)


func test_screen_builds_every_tab_in_both_sizes_and_languages() -> void:
	_photo_setup()
	var gs: Node = _gs()
	var fs := FakeSettings.new()
	fs.player_name = "Tigre de Osaka"
	var st: Node = _root().get_node("Settings")
	var lang0: String = String(st.language)
	for lang in ["pt-BR", "en"]:
		st.language = lang
		for size in [Vector2(960, 540), Vector2(1200, 540)]:
			var holder := Control.new()
			holder.size = size
			_root().add_child(holder)
			var s := ProfileScreen.new()
			s.setup(gs, fs, null)
			holder.add_child(s)
			for tab in ["photo", "name", "voice", "career"]:
				s.show_tab(tab)
				_settle(s)
				var txt: String = _texts(s)
				check(not _has_cjk(txt), "%s %s %s: sem kanji/kana" % [lang, str(size), tab])
				check((s.ui["right_panel"] as Control).get_global_rect().end.x <= size.x + 1.0, "%s %s %s: cabe na largura" % [lang, str(size), tab])
			s.show_tab("photo")
			check(s.find_children("Avatar_*", "Button", true, false).size() >= 14, "galeria com 12 bustos + 2 protagonistas")
			s.show_tab("name")
			check_eq(s.find_children("*", "NeonButton", true, false).size(), 1, "um neon so (TROCAR NOME)")
			s.show_tab("voice")
			check(s.find_children("*", "VoicePicker", true, false).size() == 1, "VoicePicker da T-484 na aba Voz")
			s.show_tab("career")
			check(s.find_child("Bosses", true, false) != null, "retratos dos chefes na Carreira")
			holder.queue_free()
	st.language = lang0
	fs.free()
	gs.free()
	_photo_teardown()


func test_gallery_pick_and_reserved_fields() -> void:
	var gs: Node = _gs()
	var cat: AvatarCatalog = AvatarCatalog.current()
	check(cat.entries.size() >= 14, "galeria: pelo menos 12 avatares feitos por nos + 2 protagonistas")
	check(AvatarCatalog.ids_of("m").size() >= 6 and AvatarCatalog.ids_of("f").size() >= 6, "masculinos e femininos")
	for e in cat.entries:
		check(ResourceLoader.exists(e.image), "arquivo do avatar existe: " + e.id)
	check_eq(ProfileInfo.avatar(gs.profile), AvatarCatalog.DEFAULT_M, "sem escolha = rosto do Kaito")
	gs.set_protagonist("female_protagonist")
	check_eq(ProfileInfo.avatar(gs.profile), AvatarCatalog.DEFAULT_F, "piloto mulher = rosto da Aiko")
	check(not gs.set_avatar("nao_existe"), "id desconhecido recusado")
	var pf: Dictionary = gs.profile["perfil"]
	for k in ["titulo_atual", "titulos_ganhos", "moldura_atual"]:
		check(pf.has(k), "campo reservado no perfil novo: " + k)
	# "Reduzir efeitos": numbers of the Career show the final value at once
	var st: Node = _root().get_node("Settings")
	var red0: bool = bool(st.fx_ui_reduce)
	var s := ProfileScreen.new()
	var fs := FakeSettings.new()
	s.setup(gs, fs, null)
	_root().add_child(s)
	st.fx_ui_reduce = true
	s.show_tab("career")
	var n: int = 0
	for c in s.find_children("*", "CountUpLabel", true, false):
		check_near((c as CountUpLabel).k, 1.0, 0.001, "Reduzir efeitos: numero ja no valor final")
		n += 1
	check(n >= 10, "numeros da Carreira em CountUpLabel")
	st.fx_ui_reduce = false
	s.show_tab("career")
	var counting: bool = false
	for c in s.find_children("*", "CountUpLabel", true, false):
		counting = counting or (c as CountUpLabel).k < 1.0
	check(counting, "sem Reduzir efeitos: os numeros contam")
	st.fx_ui_reduce = red0
	s.queue_free()
	fs.free()
	gs.free()
	_photo_teardown()


func _texts(n: Node) -> String:
	var out: String = ""
	for c in n.find_children("*", "", true, false):
		if c is Label:
			out += (c as Label).text + " "
		elif c is Button:
			out += (c as Button).text + " "
	return out


func _has_cjk(s: String) -> bool:
	for ch in s:
		var c: int = ch.unicode_at(0)
		if (c >= 0x3040 and c <= 0x30FF) or (c >= 0x4E00 and c <= 0x9FFF):
			return true
	return false
