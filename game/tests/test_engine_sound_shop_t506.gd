extends TestCase
## T-506 (Marco, 2026-11-25): every truck plays the STANDARD engine sound; the 5 sounds recreated in T-505 (americana,
## jac, flat_wide, flat_quad, canter) are ITEMS to buy, equipped PER TRUCK; `curta` does not enter the game (its files
## stay). Only sound: no Destaque, no weight, nothing in the simulation. Server-validated actions, save migration,
## gems only with `loja_gemas`, refunds take a gem-bought sound back, garage MECÂNICA > SOM.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=engine_sound_shop

const DIR := "user://test_profiles_t506/"
const FIVE: Array[String] = ["americana", "jac", "flat_wide", "flat_quad", "canter"]


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _gs(store: ProfileStore, code: String, money: int = 1_000_000) -> Node:
	var gs: Node = store.get_profile(code)
	gs.profile["money"] = money
	gs.profile["fame"] = 900
	return gs


func _off() -> void:
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)
	TimeProvider.reset_fakes()


func _i18n(path: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d as Dictionary if d is Dictionary else {}


func test_catalog_five_sounds_no_curta() -> void:
	check_eq(EngineSoundShop.IDS, FIVE, "os 5 sons da T-505, na ordem da garagem")
	check(not EngineSoundShop.is_item("curta"), "cab_curta NAO entra no jogo (Marco: ficou estranho)")
	check(not EngineSoundShop.is_item("chata"), "chata = o som padrao, nao e item")
	check(not EngineSoundShop.is_item(""), "padrao nao e item")
	check(EngineAudio.source_complete("cab_curta", "el"), "os arquivos da curta continuam no projeto (nada apagado)")
	var pt: Dictionary = _i18n("res://data/i18n/pt-BR.json")
	var en: Dictionary = _i18n("res://data/i18n/en.json")
	var names: Dictionary = {}
	var cat: ShopCatalog = ShopCatalog.main()
	for id in [""] + FIVE:
		for k in [EngineSoundShop.name_key(id), EngineSoundShop.desc_key(id)]:
			check(pt.has(k) and en.has(k), "texto %s em pt-BR e en" % k)
		var nm: String = String(pt.get(EngineSoundShop.name_key(id), ""))
		check(nm.length() >= 4 and nm.length() <= 14, "%s: nome curto (%s)" % [id, nm])
		check(not names.has(nm), "%s: nome unico" % id)
		names[nm] = true
	for id in FIVE:
		var it: EngineSoundItem = EngineSoundShop.item(id)
		check(it != null, "%s: data/engine_sounds/%s.tres" % [id, id])
		if it == null:
			continue
		check_eq(String(it.id), id, "%s: id" % id)
		check_eq(it.sale_type, ShopCatalog.IENE_OU_GEMA, "%s: iene ou gema (confirmar com o Marco)" % id)
		check(it.yen > 0 and EngineSoundShop.yen_price(id) > 0, "%s: preco em iene" % id)
		check_eq(EngineSoundShop.gem_price(id, cat), int(cat.gem_price_by_rarity.get(it.rarity, -1)),
			"%s: gema = a mesma tabela das pecas (%s)" % [id, it.rarity])
		check(it.rarity in cat.gem_price_by_rarity, "%s: raridade com preco em gema (so raras e lendarias, D11)" % id)
		var d: CabSoundDef = CabSound.def_for(id)
		check(d != null and d.loops == "cab_" + id, "%s: perfil com loops proprios" % id)
		check(EngineAudio.source_complete("cab_" + id, "el"), "%s: os 10 loops existem" % id)
	check_eq(EngineSoundShop.yen_price("curta"), 0, "curta sem preco")


## Rule 1: nobody changes sound without buying (new profile, any cab, any box, rivals offline).
func test_everyone_plays_the_standard_sound() -> void:
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506ST")
	for cab in CabCatalog.IDS:
		gs.select_cab(String(cab))
		var desc: Dictionary = gs.truck_descriptor()
		check_eq(String(desc.get("engine_sound", "?")), "", "cabine %s: som padrao" % cab)
		var s: Dictionary = EngineSounds.from_descriptor(desc, false)
		check_eq(String(s.get("cab", "?")), "", "cabine %s: spec sem perfil (padrao)" % cab)
		check(not s.has("cab_loops"), "cabine %s: sem loops de outro som" % cab)
	check(gs.select_body("canter") or not gs.body_owned("canter"), "Canter (se tiver)")
	var lo: Dictionary = EngineSounds.rival_loadout(7)
	lo["cab"] = "americana"
	check_eq(String(EngineSounds.from_descriptor(lo, false).get("cab", "?")), "", "rival offline com cabine americana: padrao")
	store.release_all()


func test_buy_with_yen_and_equip() -> void:
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506BY")
	var price: int = EngineSoundShop.yen_price("americana")
	check(not gs.apply_action("set_engine_sound", "americana"), "usar sem comprar: servidor recusa")
	check_eq(gs.refusal_reason("set_engine_sound", "americana"), Tr.t("garage.sound_not_owned"), "motivo: nao tem")
	check_eq(gs.refusal_reason("buy_engine_sound", "americana"), "", "pode comprar")
	var before: int = gs.money()
	check(gs.apply_action("buy_engine_sound", "americana"), "compra com iene (acao do servidor)")
	check_eq(gs.money(), before - price, "pagou o preco do item")
	check(EngineSoundShop.owns(gs.profile, "americana"), "e do jogador")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "", "comprar nao troca o som sozinho (a garagem usa em seguida)")
	check(not gs.apply_action("buy_engine_sound", "americana"), "nao compra 2 vezes")
	check_eq(gs.refusal_reason("buy_engine_sound", "americana"), Tr.t("reason.owned"), "motivo: ja possui")
	check(gs.apply_action("set_engine_sound", "americana"), "usa o som comprado")
	var desc: Dictionary = gs.truck_descriptor()
	check_eq(String(desc["engine_sound"]), "americana", "descritor leva o som")
	var s: Dictionary = EngineSounds.from_descriptor(desc, false)
	check_eq(String(s["cab"]), "americana", "spec com o perfil do som")
	check_eq(String(s.get("cab_loops", "")), "cab_americana", "loops proprios dele")
	check(gs.select_cab("jac"), "trocar de cabine...")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "americana", "...nao muda o som")
	check(gs.apply_action("set_engine_sound", ""), "volta ao padrao (sempre pode)")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "", "padrao")
	check(not gs.apply_action("set_engine_sound", "curta"), "curta: recusado")
	check(not gs.apply_action("buy_engine_sound", "curta"), "curta nao se compra")
	var poor: Node = _gs(store, "TST506PO", 10)
	check(not poor.apply_action("buy_engine_sound", "jac"), "sem dinheiro: recusa")
	check_eq(poor.refusal_reason("buy_engine_sound", "jac"), Tr.t("reason.no_money"), "motivo: dinheiro")
	store.release_all()


func test_bought_sound_plays_in_engine_audio() -> void:
	(Engine.get_main_loop().root.get_node("AudioBus") as Node).call("_setup_buses")
	for id in FIVE:
		for eng in ["eng_i6_std", "eng_v8"]:
			var e := EngineAudio.new()
			e.mode_override = "el"
			Engine.get_main_loop().root.add_child(e)
			e.setup_spec(EngineSounds.from_descriptor({"engine": eng, "turbo": "turbo_none", "exhaust": "exh_std",
				"engine_sound": id}, false), false)
			check_eq(e.loop_voice(), "cab_" + id, "%s em %s: toca os loops do som comprado" % [id, eng])
			check_eq(e.sub_bus(), "", "%s: sem ronco extra por cima" % id)
			e.free()
	var p := EngineAudio.new()
	p.mode_override = "el"
	Engine.get_main_loop().root.add_child(p)
	p.setup_spec(EngineSounds.from_descriptor({"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std"}, false), false)
	check_eq(p.loop_voice(), "i6", "sem compra: loops do som padrao (T-404)")
	check_eq(p.cab_id(), "", "sem compra: nenhuma cor por cima (o som padrao puro)")
	p.free()
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	cfg.cab_sounds = false
	var off: Dictionary = EngineSounds.from_descriptor({"engine_sound": "americana"}, false)
	cfg.cab_sounds = true
	check(not off.has("cab_loops") and String(off["cab"]) == "", "interruptor desligado: comprado toca o padrao")


func test_per_truck_with_fleet() -> void:
	ShopFlags.use_for_tests(ShopFlags.all_on())
	TimeProvider.fake_now = 1_800_000_000
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506FL", 5_000_000)
	(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t51"] = "t51"
	FleetOps.ensure(gs)
	check(gs.apply_action("buy_engine_sound", "flat_quad") and gs.apply_action("set_engine_sound", "flat_quad"), "1o caminhao: Cano Cantor")
	check(gs.apply_action("fleet_add", "1:leve"), "2o caminhao")
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o")
	check_eq(EngineSoundShop.equipped(gs.profile), "", "o 2o sai de fabrica com o som padrao")
	check(gs.apply_action("set_engine_sound", "flat_quad"), "o som comprado uma vez vale no 2o tambem")
	check(gs.apply_action("set_engine_sound", ""), "mas o 2o escolhe o padrao")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "flat_quad", "a corrida usa o principal (o 1o)")
	check(gs.apply_action("fleet_edit", "0"), "edita o 1o")
	check_eq(EngineSoundShop.equipped(gs.profile), "flat_quad", "o 1o guardou o som dele")
	var rec: Dictionary = TruckFleet.truck_at(gs.profile, 1)
	check_eq(String((rec.get("mech", {}) as Dictionary).get("engine_sound", "?")), "", "registro do 2o: padrao")
	var m: Dictionary = TruckSwap.factory_mech()
	check_eq(String(m["engine_sound"]), "", "caminhao novo: som padrao")
	var p2: Dictionary = gs.profile.duplicate(true)
	TruckSwap.put_mech(p2, {"engine_sound": "jac"})
	check_eq(String(p2["engine_sound"]), "", "registro com som que o jogador nao tem: padrao")
	store.release_all()
	_off()


func test_save_migration() -> void:
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506MG")
	gs.profile.erase(EngineSoundShop.FIELD)
	gs.profile.erase(EngineSoundShop.OWN_KEY)
	gs.migrate_profile()
	check(not gs.profile.has(EngineSoundShop.FIELD) or String(gs.profile[EngineSoundShop.FIELD]) == "", "save antigo: som padrao")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "", "save antigo: descritor padrao")
	gs.profile[EngineSoundShop.FIELD] = "curta"
	gs.profile[EngineSoundShop.OWN_KEY] = "lixo"
	check(gs.migrate_profile(), "migracao mexeu")
	check_eq(String(gs.profile[EngineSoundShop.FIELD]), "", "curta (ou id desconhecido) vira o padrao")
	check(not gs.profile.has(EngineSoundShop.OWN_KEY), "mapa estragado sai")
	gs.profile[EngineSoundShop.OWN_KEY] = {"jac": {"paid": 30000, "at": 1}}
	gs.profile[EngineSoundShop.FIELD] = "jac"
	check(not EngineSoundShop.sanitize(gs.profile), "compra valida: nada muda")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "jac", "som comprado continua")
	check_eq(int(gs.profile["version"]), gs.SAVE_VERSION, "versao do save nao muda (campos novos opcionais)")
	store.release_all()


func test_gems_switch_and_refund() -> void:
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506GM")
	ShopFlags.use_for_tests(ShopFlags.new())
	Wallet.credit_gems(gs.profile, 1000, true, "pack:gems_1100", "tok-506")
	var req: String = JSON.stringify({"offer": "esnd:canter", "pay": "gem"})
	check(not gs.apply_action("shop_buy", req), "loja_gemas desligada: nao vende por gema")
	check_eq(gs.refusal_reason("shop_buy", req), Tr.t("shop.reason.soon"), "motivo: em breve")
	ShopFlags.use_for_tests(ShopFlags.all_on())
	var g0: int = Wallet.gems(gs.profile)
	check(gs.apply_action("shop_buy", req), "com loja_gemas: servidor vende por gema")
	check_eq(Wallet.gems(gs.profile), g0 - EngineSoundShop.gem_price("canter"), "gastou o preco do catalogo")
	check(EngineSoundShop.owns(gs.profile, "canter"), "o som e do jogador")
	check(not gs.apply_action("shop_buy", req), "nao compra 2 vezes")
	check(gs.apply_action("set_engine_sound", "canter"), "usa")
	check(not ShopFlags.is_on("compra_real"), "compra com dinheiro real continua travada")
	var r: Dictionary = Wallet.refund_credit(gs.profile, "tok-506")
	check((r["revoked"] as Array).has("esnd:canter"), "estorno do pacote revoga o som comprado com ele")
	check(not EngineSoundShop.owns(gs.profile, "canter"), "sem o item na carteira, nao e mais do jogador")
	check_eq(String(gs.truck_descriptor()["engine_sound"]), "", "o caminhao volta a tocar o padrao")
	ShopActions.apply_revocations(gs, r.get("revoked_tx", []) as Array)
	check(not EngineSoundShop.owned_map(gs.profile).has("canter"), "registro do som sai do perfil")
	check_eq(EngineSoundShop.equipped(gs.profile), "", "escolha volta ao padrao")
	var y: String = JSON.stringify({"offer": "esnd:jac", "pay": "yen"})
	var before: int = gs.money()
	check(gs.apply_action("shop_buy", y), "pela loja com iene (mesma regra da garagem)")
	check_eq(gs.money(), before - EngineSoundShop.yen_price("jac"), "pagou em iene")
	check(not Wallet.refund_credit(gs.profile, "tok-506")["revoked"].has("esnd:jac"), "comprado com iene: estorno nao mexe")
	check(EngineSoundShop.owns(gs.profile, "jac"), "o de iene fica")
	store.release_all()
	_off()


## The client cannot give itself a gem sound: without the server's wallet item it does not count.
func test_forged_gem_entry_does_not_count() -> void:
	var p: Dictionary = {}
	Wallet.ensure(p)
	p[EngineSoundShop.OWN_KEY] = {"americana": {"gems_tx": "t99", "at": 1}}
	p[EngineSoundShop.FIELD] = "americana"
	check(not EngineSoundShop.owns(p, "americana"), "sem 'esnd:americana' na carteira do servidor: nao e dele")
	check_eq(EngineSoundShop.playing(p), "", "toca o padrao")
	check_eq(EngineSoundShop.playing(p, true), "americana", "modo de teste do PC libera (o servidor desliga o modo de teste)")


func test_garage_lists_standard_and_five() -> void:
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST506UI")
	gs.apply_action("buy_engine_sound", "jac")
	gs.apply_action("set_engine_sound", "jac")
	check(GarageCategories.has_sub("mech", "sound"), "MECANICA tem a subcategoria SOM")
	var box := VBoxContainer.new()
	var fixed := VBoxContainer.new()
	var cards: Dictionary = {}
	GarageSounds.build(fixed, box, gs, "jac", func(_i: String) -> void: pass, func() -> void: pass, cards)
	check_eq(cards.keys(), ["standard"] + FIVE, "lista: Padrao + os 5 (sem a curta)")
	check_eq(int((cards["jac"] as Control).get_meta("state")), GarageCards.State.INSTALLED, "jac: EM USO")
	check_eq(int((cards["standard"] as Control).get_meta("state")), GarageCards.State.OWNED, "padrao: sempre seu")
	check_eq(int((cards["americana"] as Control).get_meta("state")), GarageCards.State.BUY, "americana: COMPRAR")
	check_eq(GarageSounds.current_card(gs), "jac", "selecionado = o que toca")
	check_eq(fixed.get_child_count(), 1, "dica fica fora da lista que rola")
	box.free()
	fixed.free()
	store.release_all()
