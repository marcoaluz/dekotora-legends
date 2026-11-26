extends TestCase
## T-489: shop phase 1 (wallet, catalog in data, purchase provider stub, switches). The "server" here is the same
## ProfileStore + GameState the dedicated server uses (P64): the client only asks, the server decides.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=shop_t489

const GAME_STATE_SCRIPT := preload("res://scripts/autoload/game_state.gd")
const DIR := "user://test_profiles_t489/"
const NOW: int = 1_800_000_000


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _begin(flags_on: bool = true) -> void:
	TimeProvider.fake_now = NOW
	ShopFlags.use_for_tests(ShopFlags.all_on() if flags_on else null)
	ShopCatalog.use_for_tests(null)


func _end(store: ProfileStore = null) -> void:
	if store != null:
		store.release_all()
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)
	TimeProvider.reset_fakes()


## A rare/legendary part sold for yen OR gems that fits the server truck as it is.
func _gem_part(gs: Node) -> PartDef:
	var cat: ShopCatalog = ShopCatalog.main()
	for d in ShopRules.all_parts():
		if cat.sale_type(d) == ShopCatalog.IENE_OU_GEMA and cat.gem_price(d) > 0 and gs.fit_reason(d) == "" \
				and not gs.owns(String(d.id)):
			return d
	return null


func _buy_arg(offer: String, pay: String, extra: Dictionary = {}) -> String:
	var d: Dictionary = {"offer": offer, "pay": pay}
	d.merge(extra, true)
	return JSON.stringify(d)


## Real-money pack bought through the fake store and confirmed by the "server".
func _buy_pack(stub: StubPurchaseProvider, gs: Node, product: String) -> String:
	var got: Array = []
	var cb: Callable = func(r: Dictionary) -> void: got.append(r)
	stub.purchase_updated.connect(cb)
	stub.purchase(product)
	stub.purchase_updated.disconnect(cb)
	var token: String = String((got[0] as Dictionary)["token"]) if not got.is_empty() else ""
	ShopPurchases.apply(gs, stub.verify(token))
	return token


# ---------------------------------------------------------------- 1. no performance for gems

func test_nothing_with_performance_is_sold_for_gems() -> void:
	_begin()
	var cat: ShopCatalog = ShopCatalog.main()
	var n_gem: int = 0
	for d in ShopRules.all_parts():
		var t: String = cat.sale_type(d)
		check(t in ShopCatalog.SALE_TYPES, "tipo de venda conhecido: %s (%s)" % [d.id, t])
		var g: int = cat.gem_price(d)
		if g <= 0:
			continue
		n_gem += 1
		check(t in [ShopCatalog.IENE_OU_GEMA, ShopCatalog.SO_GEMA], "so IENE_OU_GEMA/SO_GEMA tem preco em gema: %s (%s)" % [d.id, t])
		check(ShopRules.neutral(d, cat), "peca de gema nao passa da loja de iene: %s (%s)" % [d.id, ShopRules.why_not_neutral(d, cat)])
		if t == ShopCatalog.IENE_OU_GEMA:
			check(cat.yen_allowed(d) and d.price > 0, "IENE_OU_GEMA e a mesma peca vendida com iene: " + String(d.id))
	check(n_gem > 0, "ha pecas com preco em gema no catalogo (proposta)")
	for id in ["eng_v8", "eng_i6_tuned", "turbo_twin", "turbo_single", "exh_straight", "exh_stack", "jake_brake", "sport_tires"]:
		check_eq(ShopCatalog.mech_sale_type(id), ShopCatalog.SO_IENE, "mecanica so com iene: " + id)
	for k in cat.kits:                              # T-491: a kit is sold only when every part is inside the yen shop
		var block: String = ShopRules.kit_block(k, cat)
		if block != "":
			continue                                    # not sellable (tested in test_shop_t491)
		for pid in k.parts:
			var kd: PartDef = load("res://data/parts/%s.tres" % pid) as PartDef
			check(kd != null and ShopRules.neutral(kd, cat), "peca do kit %s dentro da loja de iene: %s" % [k.id, pid])
	for p in cat.packs:
		for pid in p.extra_items:
			var pd: PartDef = load("res://data/parts/%s.tres" % pid) as PartDef
			check(pd != null and ShopRules.neutral(pd, cat), "item do pacote %s dentro da loja: %s" % [p.id, pid])
	# the server refuses mechanics, bodies and anything that is not a part/kit offer
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489PF")
	Wallet.credit_gems(gs.profile, 5000, false, "test")
	for offer in ["mech:eng_v8", "engine:eng_v8", "turbo:turbo_twin", "body:tanker", "yen:1000", "part:../../x", "part:eng_v8"]:
		check(not gs.apply_action("shop_buy", _buy_arg(offer, "gem")), "servidor recusa oferta " + offer)
	check_eq(gs.profile["engine"], "eng_i6_std", "motor nao mudou")
	check_eq(Wallet.gems(gs.profile), 5000, "nenhuma gema gasta")
	# after the T-497 cut (rule B4) Renji's deque is at the yen-shop cap, so it can be sold inside a kit; the
	# refusal rule for parts above the cap itself is covered by shop_t491 (ShopRules.kit_block)
	var c2: ShopCatalog = (ShopCatalog.main().duplicate() as ShopCatalog)
	var kit := KitDef.new()
	kit.id = &"test_renji"
	kit.boss = "boss_kanto_02"
	kit.parts = PackedStringArray(["deck_crown_renji"])
	kit.gems_price = 600
	c2.kits = [kit]
	ShopCatalog.use_for_tests(c2)
	(gs.profile["campaign"]["stages"] as Dictionary)["f01"] = {"won": true}
	check(ShopRules.neutral(gs.part("deck_crown_renji"), c2), "deque do Renji cortado ao teto da loja (T-497)")
	check(gs.apply_action("shop_buy", _buy_arg("kit:test_renji", "gem")), "kit dentro do teto vende")
	check(gs.owns("deck_crown_renji"), "peca entregue")
	_end(store)


# ---------------------------------------------------------------- 2. tampered client balance

func test_tampered_client_balance_is_refused_by_server() -> void:
	_begin()
	var store: ProfileStore = _store()
	var code: String = "TST489AD"
	var gs: Node = store.get_profile(code)
	gs.profile["fame"] = 99999
	gs.save_profile()
	var d: PartDef = _gem_part(gs)
	check(d != null, "achou uma peca IENE_OU_GEMA que cabe")
	if d == null:
		_end(store)
		return
	# the client edits its save: 99.999 gems and a newer rev; the server adopts the rest but never the wallet
	var client: Dictionary = gs.profile.duplicate(true)
	(client["wallet"] as Dictionary)["free"] = 99999
	(client["wallet"] as Dictionary)["paid"] = 5000
	client["rev"] = int(client["rev"]) + 10
	client["paint"] = "#123456"
	gs = store.sync_from_client(code, client)
	check_eq(String(gs.profile["paint"]), "#123456", "o servidor adotou o resto do perfil (regra antiga)")
	check_eq(Wallet.gems(gs.profile), 0, "saldo de gemas do cliente ignorado")
	# the request carries a fake price and balance: ignored
	var arg: String = _buy_arg("part:" + String(d.id), "gem", {"price": 1, "balance": 99999, "free": 99999})
	check_eq(gs.refusal_reason("shop_buy", arg), Tr.t("shop.reason.no_gems"), "motivo: gemas insuficientes")
	check(not gs.apply_action("shop_buy", arg), "compra recusada")
	check(not gs.owns(String(d.id)), "peca nao entregue")
	# with real gems on the server the price is the catalog's, not the client's
	Wallet.credit_gems(gs.profile, 300, false, "test")
	var money0: int = int(gs.profile["money"])
	check(gs.apply_action("shop_buy", arg), "compra aceita com saldo do servidor")
	check(gs.owns(String(d.id)), "peca entregue")
	check_eq(Wallet.gems(gs.profile), 300 - ShopCatalog.main().gem_price(d), "preco do catalogo, nao o do pedido")
	check_eq(int(gs.profile["money"]), money0, "gema nao mexe no iene")
	check(not gs.apply_action("shop_buy", arg), "nao compra duas vezes")
	# offline the client never spends: it only asks, and only online
	var r: Dictionary = ShopClient.request_buy(gs, "part:" + String(d.id), "gem")
	check_eq(String(r["reason"]), "offline", "offline nao gasta gema")
	_end(store)


# ---------------------------------------------------------------- 3. cancelled / failed / pending / forged

func test_cancelled_purchase_neither_charges_nor_delivers() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489CA")
	var stub := StubPurchaseProvider.new()
	for st in ["cancelled", "failed"]:
		stub.next_state = st
		var got: Array = []
		var cb: Callable = func(r: Dictionary) -> void: got.append(r)
		stub.purchase_updated.connect(cb)
		stub.purchase("gems_525")
		stub.purchase_updated.disconnect(cb)
		check_eq(got.size(), 1, st + ": uma resposta")
		var res: Dictionary = got[0] if not got.is_empty() else {}
		check_eq(String(res.get("state", "")), st, st + ": estado")
		check_eq(ShopClient.on_store_result(gs, res), "nothing", st + ": o cliente nao manda nada")
		var a: Dictionary = ShopPurchases.apply(gs, res)
		check(not bool(a["ok"]), st + ": o servidor nao entrega")
	check(stub.charges.is_empty(), "nada cobrado")
	check_eq(Wallet.gems(gs.profile), 0, "nenhuma gema entregue")
	check((Wallet.ensure(gs.profile)["receipts"] as Dictionary).is_empty(), "nenhum recibo")
	# pending: nothing until the store confirms; then once (the same token twice does not double)
	stub.next_state = "pending"
	var token: String = _buy_pack(stub, gs, "gems_525")
	check(stub.charges.is_empty(), "pendente nao cobra")
	check_eq(Wallet.gems(gs.profile), 0, "pendente nao entrega")
	stub.confirm_pending(token)
	ShopPurchases.apply(gs, stub.verify(token))
	check_eq(Wallet.gems_paid(gs.profile), 525, "confirmado: 500 + 25 de bonus, gemas pagas")
	var again: Dictionary = ShopPurchases.apply(gs, stub.verify(token))
	check_eq(String(again["reason"]), "already", "mesmo recibo de novo")
	check_eq(Wallet.gems(gs.profile), 525, "nao duplica")
	# forged token: the store does not know it
	var forged: Dictionary = ShopPurchases.apply(gs, stub.verify("stub-99-gems_6000"))
	check(not bool(forged["ok"]), "recibo inventado recusado")
	check_eq(Wallet.gems(gs.profile), 525, "nada a mais")
	_end(store)


# ---------------------------------------------------------------- 4. refund

func test_refund_removes_item_without_touching_the_truck() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489RF")
	gs.profile["fame"] = 99999
	var stub := StubPurchaseProvider.new()
	var token: String = _buy_pack(stub, gs, "gems_525")
	check_eq(Wallet.gems(gs.profile), 525, "pacote entregue")
	var d: PartDef = _gem_part(gs)
	if d == null:
		check(false, "sem peca IENE_OU_GEMA que cabe")
		_end(store)
		return
	var pid: String = String(d.id)
	check(gs.apply_action("shop_buy", _buy_arg("part:" + pid, "gem")), "compra com gema")
	check(gs.install(pid), "instala")
	var body: String = String(gs.profile.get("body", "base"))
	var cab: String = String(gs.profile["cab"])
	var money: int = int(gs.profile["money"])
	var fame: int = int(gs.profile["fame"])
	var others: Dictionary = (gs.profile["installed"] as Dictionary).duplicate()
	others.erase(String(d.slot))
	var owned_others: Array = (gs.profile["owned"] as Dictionary).keys()
	owned_others.erase(pid)
	var builds: String = JSON.stringify(gs.profile["builds"])
	stub.simulate_refund(token)
	var r: Dictionary = ShopPurchases.apply(gs, stub.verify(token))
	check(("part:" + pid) in (r["revoked"] as Array), "item revogado")
	check(not gs.owns(pid), "peca saiu do perfil")
	check(gs.installed_id(String(d.slot)) != pid, "peca saiu do caminhao")
	check_eq(String(gs.profile.get("body", "base")), body, "mesma carga")
	check_eq(String(gs.profile["cab"]), cab, "mesma cabine")
	check_eq(int(gs.profile["money"]), money, "iene igual")
	check_eq(int(gs.profile["fame"]), fame, "Fama igual")
	for s in others:
		check_eq(gs.installed_id(String(s)), String(others[s]), "outra peca continua instalada: " + String(s))
	for o in owned_others:
		check(gs.owns(String(o)), "outra peca continua sua: " + String(o))
	check_eq(JSON.stringify(gs.profile["builds"]), builds, "montagens guardadas intactas")
	check_eq(Wallet.gems(gs.profile), 0, "saldo zerado")
	check(not Wallet.in_debt(gs.profile), "sem divida (o item devolveu as gemas)")
	check_eq((Wallet.ensure(gs.profile)["notices"] as Array).size(), 1, "aviso de estorno para mostrar uma vez")
	check_eq(String(ShopPurchases.apply(gs, stub.verify(token))["reason"]), "already", "estorno repetido nao faz nada")
	# bought again (with gems): comes back
	Wallet.credit_gems(gs.profile, 250, false, "test")
	check(gs.apply_action("shop_buy", _buy_arg("part:" + pid, "gem")), "pode comprar de novo")
	_end(store)


# ---------------------------------------------------------------- 5. free before paid, debt

func test_free_gems_are_spent_before_paid_ones() -> void:
	_begin()
	var p: Dictionary = {"money": 1000}
	Wallet.ensure(p)
	Wallet.credit_gems(p, 100, false, "boss_first_win:boss_kanto_02")
	Wallet.credit_gems(p, 525, true, "pack:gems_525", "tok-a")
	var r: Dictionary = Wallet.spend_gems(p, 250, "shop", "part:x")
	check(bool(r["ok"]), "gasta")
	var tx: Dictionary = r["tx"]
	check_eq(int(tx["free"]), -100, "100 gratis primeiro")
	check_eq(int(tx["paid"]), -150, "depois 150 pagas")
	check_eq(String(tx["src"]), "mixed", "origem mista no historico")
	check_eq(Wallet.gems_free(p), 0, "gratis acabaram")
	check_eq(Wallet.gems_paid(p), 375, "pagas restantes")
	check_eq(String(Wallet.spend_gems(p, 50, "refuel")["tx"]["src"]), "paid", "so pagas agora")
	check_eq(int(p["money"]), 1000, "iene nunca muda")
	# history fields for refunds and support
	for t in Wallet.ledger(p):
		for k in ["id", "kind", "cur", "amount", "src", "origin", "at", "refunded"]:
			check((t as Dictionary).has(k), "transacao tem " + k)
	# refund: the item bought with paid gems is revoked (its 100 free + 150 paid come back); the shortcut (50) is not
	# undone and is paid with the free gems that came back
	var rf: Dictionary = Wallet.refund_credit(p, "tok-a")
	check_eq(rf["revoked"], ["part:x"], "revoga a compra com gema paga")
	check(not Wallet.in_debt(p), "sem divida: as gratis cobriram o atalho")
	check_eq(Wallet.gems_paid(p), 0, "pagas zeradas")
	check_eq(Wallet.gems_free(p), 50, "sobram 50 gratis (100 do item - 50 do atalho)")
	check(not (Wallet.ensure(p)["items"] as Dictionary).has("part:x"), "item saiu da lista do que e seu")
	# only a shortcut was bought with the refunded gems: debt, spending blocked, new gems pay it first
	var q: Dictionary = {"money": 0}
	Wallet.credit_gems(q, 100, true, "pack:gems_100", "tok-b")
	Wallet.spend_gems(q, 100, "refuel")
	check_eq(Wallet.refund_credit(q, "tok-b")["revoked"], [], "atalho ja usado nao e desfeito")
	check(Wallet.in_debt(q), "fica a divida")
	check_eq(Wallet.gems_paid(q), -100, "divida = o atalho")
	check_eq(Wallet.spend_refusal(q, 10), "debt", "gastar bloqueado com divida")
	Wallet.credit_gems(q, 60, false, "achievement")
	check_eq(Wallet.gems_paid(q), -40, "gema nova paga a divida primeiro")
	Wallet.credit_gems(q, 50, false, "achievement")
	check(not Wallet.in_debt(q), "divida paga")
	check_eq(Wallet.gems(q), 10, "sobra")
	check_eq(int(q["money"]), 0, "nenhum iene em nenhum passo")
	_end()


# ---------------------------------------------------------------- 6. gems never become yen

func test_gems_never_become_yen() -> void:
	_begin()
	check(not "recover_pay" in GemProvider.USES, "gema nao recupera pagamento (T-488)")
	check("recover_pay" in AdProvider.USES, "anuncio continua com o recuperar pagamento")
	for m in Wallet.new().get_script().get_script_method_list():
		var n: String = String((m as Dictionary)["name"])
		check(not n.contains("to_yen") and not n.contains("convert") and not n.contains("exchange"), "sem conversao: " + n)
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489YN")
	gs.profile["fame"] = 99999
	Wallet.credit_gems(gs.profile, 1000, false, "test")
	var d: PartDef = _gem_part(gs)
	if d == null:
		check(false, "sem peca")
		_end(store)
		return
	var money: int = int(gs.profile["money"])
	check(gs.apply_action("shop_buy", _buy_arg("part:" + String(d.id), "gem")), "compra com gema")
	check_eq(EcoGame.sell_value(gs, d), 0, "peca de gema vale 0 ¥ na revenda")
	gs.sell(String(d.id))
	check(gs.owns(String(d.id)), "peca de gema nao se vende")
	check_eq(int(gs.profile["money"]), money, "iene igual depois de tudo")
	for t in Wallet.ledger(gs.profile):
		var td: Dictionary = t
		check(not (String(td["cur"]) == "yen" and int(td["amount"]) > 0), "historico sem iene entrando")
	# a yen buy of the same kind of part goes through the garage rule and only writes history
	var d2: PartDef = null
	for x in ShopRules.all_parts():
		if ShopCatalog.main().sale_type(x) == ShopCatalog.SO_IENE and gs.can_buy(x) == "" and x.price > 0:
			d2 = x
			break
	if d2 != null:
		check(gs.apply_action("shop_buy", _buy_arg("part:" + String(d2.id), "yen")), "compra com iene pela loja")
		check(int(gs.profile["money"]) < money, "pagou em iene")
		check(not Wallet.part_from_gems(gs.profile, String(d2.id)), "peca de iene continua vendavel")
	_end(store)


# ---------------------------------------------------------------- 7. old saves

func test_old_save_migrates_without_losing_anything() -> void:
	_begin(false)
	var path: String = "user://test_profile_t489_old.json"
	var gs: Node = GAME_STATE_SCRIPT.new()
	gs.save_path = path
	gs.new_profile()
	gs.profile.erase("wallet")
	gs.profile["money"] = 123456
	gs.profile["fame"] = 77
	var before: Dictionary = gs.profile.duplicate(true)
	gs.save_profile()
	gs.free()
	var g2: Node = GAME_STATE_SCRIPT.new()
	g2.save_path = path
	g2.load_profile()
	check(g2.profile.has("wallet"), "carteira criada na migracao")
	check_eq(int((g2.profile["wallet"] as Dictionary)["schema"]), Wallet.SCHEMA, "schema proprio da carteira")
	check_eq(Wallet.gems(g2.profile), 0, "0 gemas")
	check_eq(int(g2.profile["money"]), 123456, "dinheiro igual")
	check_eq(int(g2.profile["fame"]), 77, "Fama igual")
	for pid in before["owned"]:                      # (other migrations may ADD factory parts; nothing is lost)
		check_eq(JSON.stringify((g2.profile["owned"] as Dictionary).get(pid, null)), JSON.stringify(before["owned"][pid]),
			"peca igual: " + String(pid))
	check_eq(JSON.stringify(g2.profile["installed"]), JSON.stringify(before["installed"]), "montagem igual")
	check_eq(int(g2.profile["version"]), GAME_STATE_SCRIPT.SAVE_VERSION, "SAVE_VERSION nao mudou")
	check_eq(GAME_STATE_SCRIPT.SAVE_VERSION, 2, "SAVE_VERSION continua 2 (T-489 nao subiu)")
	check(not Wallet.migrate(g2.profile), "migracao idempotente")
	# numbers come back from JSON as floats: the wallet still works after a save/load
	Wallet.credit_gems(g2.profile, 40, false, "test")
	g2.save_profile()
	g2.load_profile()
	check(not Wallet.migrate(g2.profile), "carteira lida do JSON nao e recriada")
	check_eq(Wallet.gems(g2.profile), 40, "gemas sobrevivem ao save")
	check(bool(Wallet.spend_gems(g2.profile, 40, "test")["ok"]), "gasta depois de carregar")
	g2.free()
	DirAccess.remove_absolute(path)
	# a save v1 (before T-434) also gets the wallet
	var v1: Dictionary = before.duplicate(true)
	v1["version"] = 1
	v1.erase("eco")
	var g3: Node = GAME_STATE_SCRIPT.new()
	g3.save_path = path
	g3.profile = v1
	g3.migrate_profile()
	check(g3.profile.has("wallet") and Wallet.gems(g3.profile) == 0, "save v1 tambem ganha a carteira")
	check_eq(int(g3.profile["money"]), 123456, "v1: dinheiro igual")
	g3.free()
	_end()


# ---------------------------------------------------------------- 8. switches off = only "Em breve"

func test_switches_off_mean_only_coming_soon() -> void:
	_begin(false)
	var f: ShopFlags = load(ShopFlags.PATH) as ShopFlags
	for n in ShopFlags.NAMES:
		check(not bool(f.get(n)), "desligada no flags.tres: " + n)
		check(not ShopFlags.is_on(n), "desligada: " + n)
	for kind in ShopEntry.KINDS:
		check(not ShopEntry.is_open(kind), "sem tela: " + kind)
		var s: Dictionary = ShopEntry.soon_spec(kind)
		var b: Array = s["botoes"]
		check_eq(b.size(), 1, kind + ": so um botao")
		check_eq(String((b[0] as Dictionary)["id"]), "ok", kind + ": botao OK")
		var txt: String = String(s["titulo"]) + " " + String(s["texto"])
		for bad in ["¥", "R$", "US$", "COMPRAR", "PAGAR"]:
			check(not txt.contains(bad), "%s: sem preco/compra (%s)" % [kind, bad])
		var digits: bool = false
		for ch in txt:
			if ch >= "0" and ch <= "9":
				digits = true
		check(not digits, kind + ": nenhum numero (preco) no Em breve")
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489OF")
	Wallet.credit_gems(gs.profile, 5000, false, "test")
	gs.profile["fame"] = 99999
	check_eq(GemProvider.balance(gs.profile), 0, "gemas escondidas com a chave desligada")
	check_eq(GemProvider.cost("refuel"), 0, "sem preco de atalho")
	check_eq(String(ShopClient.request_buy(gs, "part:fb_basic", "gem")["reason"]), "soon", "cliente: em breve")
	check_eq(String(ShopClient.request_buy(gs, "kit:x", "gem")["reason"]), "soon", "kit: em breve")
	var d: PartDef = _gem_part(gs)
	if d != null:
		var arg: String = _buy_arg("part:" + String(d.id), "gem")
		check_eq(gs.refusal_reason("shop_buy", arg), Tr.t("shop.reason.soon"), "servidor: em breve")
		check(not gs.apply_action("shop_buy", arg), "servidor recusa com a chave desligada")
	_end(store)


# ---------------------------------------------------------------- 9. compra_real never on

func test_real_money_switch_never_turns_on() -> void:
	_begin(false)
	check(not ShopFlags.is_on("compra_real"), "padrao desligada")
	check(not bool(ShopFlags.all_on().compra_real), "all_on nao liga compra_real")
	check(bool(ShopFlags.all_on().loja_gemas), "all_on liga as outras")
	var f := ShopFlags.new()
	f.compra_real = true
	ShopFlags.use_for_tests(f)
	check(not ShopFlags.is_on("compra_real"), "nem forcando no recurso")
	check(not PurchaseProvider.current().available(), "provedor sem cobranca")
	check_eq(PurchaseProvider.current().kind(), "none", "nenhum provedor de verdade")
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489RL")
	var arg: String = JSON.stringify({"token": "x", "product": "gems_6000"})
	check(not gs.apply_action("shop_receipt", arg), "servidor recusa recibo")
	check_eq(gs.refusal_reason("shop_receipt", arg), Tr.t("shop.reason.real_off"), "motivo: compra real desligada")
	check_eq(ShopClient.on_store_result(gs, {"state": "purchased", "token": "x", "product": "gems_100"}), "real_off",
		"cliente nao manda recibo")
	check_eq(Wallet.gems(gs.profile), 0, "nada entregue")
	var none := PurchaseProvider.new()
	var got: Array = []
	none.purchase_updated.connect(func(r: Dictionary) -> void: got.append(r))
	none.purchase("gems_100")
	check(got.size() == 1 and String((got[0] as Dictionary)["state"]) == "failed", "sem cobranca: compra falha")
	_end(store)


# ---------------------------------------------------------------- 10. confirmation, subscriptions, catalog data

func test_confirmation_shows_price_and_content_without_timer() -> void:
	_begin()
	var s: Dictionary = ShopConfirm.spec({"title": "Cromado envolvente", "contents": ["Para-choque Cromado envolvente"],
		"gems": 450, "balance": 640})
	var txt: String = String(s["texto"])
	check(txt.contains("Cromado envolvente"), "mostra o conteudo")
	check(txt.contains("450"), "mostra o preco")
	check(txt.contains("190"), "mostra o saldo depois")
	check(txt.contains(Tr.t("shop.confirm.fixed")), "conteudo fixo, nada sorteado")
	check_eq(String(s["foco"]), "cancelar", "foco comeca no CANCELAR")
	check_eq(String(s["cancelar"]), "cancelar", "Esc / Voltar = cancelar")
	for bad in ["acaba", "restam", "minuto", "segundo", "últimas", "agora ou nunca", "sorteio", "chance"]:
		check(not txt.to_lower().contains(bad), "sem contagem regressiva / sorte: " + bad)
	var real: Dictionary = ShopConfirm.spec({"title": "Maleta de gemas", "contents": ["1.100 gemas"], "price_text": "R$ 49,90"})
	check(String(real["texto"]).contains("R$ 49,90"), "dinheiro real: preco que vem da loja")
	check_eq(String(real["titulo"]), Tr.t("shop.confirm.title_real"), "titulo avisa dinheiro de verdade")
	_end()


func test_subscription_and_pass_with_the_stub() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST489VP")
	var stub := StubPurchaseProvider.new()
	var vip: String = _buy_pack(stub, gs, "vip_monthly")
	check(Wallet.has_entitlement(gs.profile, "vip"), "VIP ativo")
	var until0: int = int(((Wallet.ensure(gs.profile)["ent"] as Dictionary)["vip"] as Dictionary)["until"])
	stub.simulate_renewal(vip)
	ShopPurchases.apply(gs, stub.verify(vip))
	var until1: int = int(((Wallet.ensure(gs.profile)["ent"] as Dictionary)["vip"] as Dictionary)["until"])
	check(until1 > until0, "renovacao estende")
	check_eq(stub.charges.size(), 2, "cobrou a 1a vez e a renovacao")
	stub.simulate_expiry(vip)
	ShopPurchases.apply(gs, stub.verify(vip))
	check(not Wallet.has_entitlement(gs.profile, "vip"), "fim da assinatura")
	var pass_tok: String = _buy_pack(stub, gs, "pass_s1_premium")
	check(Wallet.has_entitlement(gs.profile, "pass:s1:premium"), "Passe Premium ativo")
	stub.simulate_refund(pass_tok)
	ShopPurchases.apply(gs, stub.verify(pass_tok))
	check(not Wallet.has_entitlement(gs.profile, "pass:s1:premium"), "estorno revoga o Premium")
	check_eq(Wallet.gems(gs.profile), 0, "nada de gema nessas compras")
	_end(store)


func test_catalog_is_data_and_provisional() -> void:
	_begin()
	var cat: ShopCatalog = ShopCatalog.main()
	check(cat.provisorio, "catalogo marcado provisorio")
	check(cat.season_pass != null and cat.season_pass.provisorio, "Passe provisorio")
	check(cat.vip != null and cat.vip.provisorio, "VIP provisorio")
	var totals: Array = []
	for p in cat.packs:
		check(p.provisorio, "pacote provisorio: " + String(p.id))
		check(p.store_product_id != "", "pacote com id da loja: " + String(p.id))
		totals.append(p.total_gems())
	check_eq(totals, [100, 525, 1100, 2875, 6000, 500], "pacotes da proposta (secao 4)")
	check(cat.pack("gems_6000").hidden_for_minors, "pacote grande escondido para menores")
	for k in cat.kits:
		check(k.provisorio, "kit provisorio: " + String(k.id))
	var gs: Node = GAME_STATE_SCRIPT.new()
	var tests: Dictionary = {"int_seat_t390": ShopCatalog.SO_GEMA, "deck_torii": ShopCatalog.PASSE,
		"deck_crown_renji": ShopCatalog.KIT_CHEFE, "mural_ryu_t337": ShopCatalog.KIT_CHEFE, "fb_basic": ShopCatalog.SO_IENE}
	for id in tests:
		var d: PartDef = gs.part(id)
		if d != null:
			check_eq(cat.sale_type(d), String(tests[id]), "tipo de " + id)
	var odd: PartDef = gs.part("fender_checker_led")
	if odd != null:
		check_eq(cat.rarity_of(odd), "rara", "'raro' vira 'rara' (dado com erro de digitacao)")
	gs.free()
	var counts: Dictionary = {}
	for d in ShopRules.all_parts():
		var t: String = cat.sale_type(d)
		counts[t] = int(counts.get(t, 0)) + 1
	check(int(counts.get(ShopCatalog.IENE_OU_GEMA, 0)) >= 40, "~50 raras/lendarias com opcao de gema (%d)" % int(counts.get(ShopCatalog.IENE_OU_GEMA, 0)))
	check(int(counts.get(ShopCatalog.SO_IENE, 0)) >= 200, "a maioria so com iene (%d)" % int(counts.get(ShopCatalog.SO_IENE, 0)))
	_end()
