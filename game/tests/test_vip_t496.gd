extends TestCase
## T-496: VIP benefits behind the `vip` switch (docs/LOJA_PROPOSTA.md 6.1 / 6.2). The "server" is the same ProfileStore +
## GameState the dedicated server uses (P64): the VIP is turned on and off through the fake store (StubPurchaseProvider,
## no charge) and ShopPurchases.apply, exactly like a verified Google Play answer would do.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=vip_t496

const DIR := "user://test_profiles_t496/"
const NOW: int = 1_800_000_000          # 2027-01-15 (UTC)
const DAY: int = 86400


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _begin(vip_on: bool = true, eco: Array = ["reparo_tempo"]) -> void:
	TimeProvider.fake_now = NOW
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()
	var f := ShopFlags.new()
	f.vip = vip_on
	ShopFlags.use_for_tests(f)
	ShopCatalog.use_for_tests(null)
	var e := EconomyFlags.new()
	for n in eco:
		e.set(String(n), true)
	EconomyFlags.use_for_tests(e)
	ProfileCoins.test_price = -1


func _end(store: ProfileStore = null) -> void:
	if store != null:
		store.release_all()
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()
	ProfileCoins.test_price = -1


func _advance(seconds: int) -> void:
	TimeProvider.fake_now += seconds
	TimeProvider.fake_ticks += seconds * 1000


## Subscribes through the fake store and the server's check. Returns the token (to cancel later).
func _subscribe(stub: StubPurchaseProvider, gs: Node) -> String:
	var got: Array = []
	var cb: Callable = func(r: Dictionary) -> void: got.append(r)
	stub.purchase_updated.connect(cb)
	stub.purchase("vip_monthly")
	stub.purchase_updated.disconnect(cb)
	var token: String = String((got[0] as Dictionary)["token"]) if not got.is_empty() else ""
	ShopPurchases.apply(gs, stub.verify(token))
	return token


## Cancelled at the store = the period ends without renewal (the store answers "expired").
func _cancel(stub: StubPurchaseProvider, gs: Node, token: String) -> void:
	stub.simulate_expiry(token)
	ShopPurchases.apply(gs, stub.verify(token))


## A part of the profile half damaged (so the free shop has work).
func _damage(gs: Node, id: String) -> void:
	if not gs.owns(id):
		gs.add_owned(gs.part(id))
	var own: Dictionary = gs.profile["owned"][id]
	own["dur"] = gs.part(id).durability * 0.5


# ---------------------------------------------------------------- switch off

func test_switch_off_changes_nothing() -> void:
	_begin(false)
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496OFF")
	var stub := StubPurchaseProvider.new()
	_subscribe(stub, gs)
	check(Wallet.has_entitlement(gs.profile, VipDef.ENTITLEMENT), "a assinatura existe na carteira")
	check(not VipState.active(gs.profile), "interruptor desligado: nada de VIP")
	check_eq(VipState.status(gs.profile), "off", "estado = desligado")
	check_eq(VipState.mechanics(gs.profile), 1, "1 mecanico")
	check_eq(ProfileBuilds.max_presets(gs.profile), ProfileBuilds.MAX_PRESETS, "10 modelos")
	check_eq(VipState.rename_cooldown_days(gs.profile), 30, "troca de nome volta aos 30 dias")
	check(not NameChange.server_flow(), "troca de nome como antes (sem servidor)")
	check(not VipState.badge_shown(gs.profile), "sem selo")
	check(not VipState.photo_mode(gs.profile), "sem modo foto")
	_damage(gs, "fb_basic")
	check(gs.repair_part_free("fb_basic"), "oficina gratis como antes")
	check(not (gs.profile["owned"]["fb_basic"] as Dictionary).has("bay"), "save igual ao de antes (sem bay)")
	check_eq(gs.refusal_reason("vip_voucher", "fb_basic"), Tr.t("vip.reason.soon"), "vale: em breve")
	check(not gs.apply_action("vip_voucher", "fb_basic"), "servidor recusa o vale")
	check(not gs.apply_action("vip_monthly", ""), "servidor recusa o visual do mes")
	check(not gs.apply_action("name_change", JSON.stringify({"name": "Novo Nome"})), "servidor recusa troca pelo servidor")
	check_eq(String(VipActions.request(gs, "vip_voucher", "fb_basic")["reason"]), "soon", "cliente: em breve")
	check(not ProfileCoins.can_pay(100, gs.profile), "stub sem saldo, como na T-485")
	_end(store)


# ---------------------------------------------------------------- subscribe / cancel

func test_subscribe_and_cancel_with_the_fake_store() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496SUB")
	var stub := StubPurchaseProvider.new()
	check_eq(VipState.status(gs.profile), "none", "nunca assinou")
	var tok: String = _subscribe(stub, gs)
	check(VipState.active(gs.profile), "VIP ativo")
	check_eq(VipState.until(gs.profile), NOW + StubPurchaseProvider.MONTH_S, "vale 1 mes")
	check_eq(stub.charges.size(), 1, "loja falsa: 1 cobranca simulada, nenhuma real")
	check_eq(VipState.mechanics(gs.profile), 2, "2 mecanicos")
	check_eq(ProfileBuilds.max_presets(gs.profile), 15, "15 modelos de cada")
	check_eq(VipState.rename_cooldown_days(gs.profile), 7, "troca de nome: 1 por semana")
	check(VipState.badge_shown(gs.profile), "selo aparece")
	check(VipState.photo_mode(gs.profile), "modo foto liberado")
	check_eq(VipPerks.vouchers_left(gs.profile, NOW), 1, "1 vale por dia")
	_cancel(stub, gs, tok)
	check(not VipState.active(gs.profile), "cancelou: acabou")
	check_eq(VipState.status(gs.profile), "expired", "estado = acabou")
	check_eq(VipState.mechanics(gs.profile), 1, "volta a 1 mecanico")
	check_eq(ProfileBuilds.max_presets(gs.profile), 10, "volta a 10 modelos")
	check_eq(VipState.rename_cooldown_days(gs.profile), 30, "volta aos 30 dias")
	check(not VipState.badge_shown(gs.profile), "sem selo")
	check(not VipState.photo_mode(gs.profile), "sem modo foto")
	check_eq(VipPerks.vouchers_left(gs.profile, NOW), 0, "sem vale")
	_advance(5 * DAY)
	_subscribe(stub, gs)
	check(VipState.active(gs.profile), "assinou de novo: tudo volta")
	_end(store)


func test_client_cannot_give_itself_vip() -> void:
	_begin()
	var store: ProfileStore = _store()
	var code: String = "TST496HAX"
	var gs: Node = store.get_profile(code)
	var client: Dictionary = gs.profile.duplicate(true)
	Wallet.set_entitlement(client, VipDef.ENTITLEMENT, "active", NOW + 30 * DAY, "forged")
	client["rev"] = int(client["rev"]) + 5
	gs = store.sync_from_client(code, client)
	check(not VipState.active(gs.profile), "servidor ignora o VIP escrito pelo cliente")
	_damage(gs, "fb_basic")
	gs.repair_part_free("fb_basic")
	check_eq(gs.refusal_reason("vip_voucher", "fb_basic"), Tr.t("vip.reason.not_vip"), "vale recusado: nao e VIP")
	check(not gs.apply_action("vip_voucher", "fb_basic"), "e nao muda nada")
	check(EcoGame.in_shop(gs, "fb_basic"), "a peca continua na oficina")
	_end(store)


# ---------------------------------------------------------------- daily repair voucher

func test_daily_repair_voucher() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496VAL")
	var stub := StubPurchaseProvider.new()
	_subscribe(stub, gs)
	_damage(gs, "fb_basic")
	_damage(gs, "rb_basic")
	_damage(gs, "csign_arch")                                       # rara
	for id in ["fb_basic", "rb_basic", "csign_arch"]:
		check(gs.repair_part_free(id), "para a oficina: " + id)
	check_eq(gs.refusal_reason("vip_voucher", "csign_arch"), Tr.t("vip.reason.rarity"), "rara nao vale")
	check_eq(gs.refusal_reason("vip_voucher", "fb_basic"), "", "comum vale")
	check(gs.apply_action("vip_voucher", "fb_basic"), "vale usado")
	check(not EcoGame.in_shop(gs, "fb_basic"), "a peca voltou na hora")
	check_eq(VipPerks.vouchers_left(gs.profile, NOW), 0, "acabou o de hoje")
	check_eq(VipPerks.shortcuts_left(gs.profile, NOW), 1, "conta no teto de 2 atalhos por dia")
	check_eq(gs.refusal_reason("vip_voucher", "rb_basic"), Tr.t("vip.reason.used"), "2o vale no mesmo dia: recusado")
	check(not gs.apply_action("vip_voucher", "rb_basic"), "servidor recusa")
	check_eq(gs.refusal_reason("vip_voucher", "fb_basic"), Tr.t("vip.reason.not_in_shop"), "peca fora da oficina")
	_advance(DAY)
	_damage(gs, "fb_basic")
	gs.repair_part_free("fb_basic")
	VipPerks.note_shortcut(gs.profile, TimeProvider.now(), false)    # 2 gem shortcuts already used today
	VipPerks.note_shortcut(gs.profile, TimeProvider.now(), false)
	check_eq(gs.refusal_reason("vip_voucher", "fb_basic"), Tr.t("vip.reason.cap"), "teto de 2 atalhos cheio: sem vale")
	_advance(DAY)
	check_eq(VipPerks.vouchers_left(gs.profile, TimeProvider.now()), 1, "dia novo: vale de novo")
	var r: Dictionary = VipActions.request(gs, "vip_voucher", "rb_basic")
	check_eq(String(r["reason"]), "offline", "offline o cliente nao usa o vale")
	_end(store)


# ---------------------------------------------------------------- 2nd mechanic

func test_second_mechanic_and_what_happens_when_vip_ends() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496MEC")
	var stub := StubPurchaseProvider.new()
	var tok: String = _subscribe(stub, gs)
	for id in ["fb_basic", "rb_basic", "csign_arch"]:
		_damage(gs, id)
	var m: Dictionary = {}
	for id in ["fb_basic", "rb_basic", "csign_arch"]:
		m[id] = roundi(EcoGame.repair_minutes(gs, id) * 60.0)
		gs.repair_part_free(id)
	var owned: Dictionary = gs.profile["owned"]
	check_eq(int(owned["fb_basic"]["ready_at"]), NOW + int(m["fb_basic"]), "1o mecanico: a 1a peca")
	check_eq(int(owned["rb_basic"]["ready_at"]), NOW + int(m["rb_basic"]), "2o mecanico: a 2a peca AO MESMO TEMPO")
	check_eq(int(owned["rb_basic"].get("bay", 0)), 1, "a 2a esta com o 2o mecanico")
	var first_free: int = mini(NOW + int(m["fb_basic"]), NOW + int(m["rb_basic"]))
	check_eq(int(owned["csign_arch"]["ready_at"]), first_free + int(m["csign_arch"]), "a 3a espera o 1o que ficar livre")
	var rb_ready: int = int(owned["rb_basic"]["ready_at"])
	var waiting_bay: int = int(owned["csign_arch"].get("bay", 0))
	_cancel(stub, gs, tok)
	_advance(60)
	var jobs: Array = EcoGame.shop_jobs(gs)                         # the shop notices the VIP ended
	check_eq(jobs.size(), 3, "nada sumiu da fila")
	check_eq(int(owned["rb_basic"]["ready_at"]), rb_ready, "a peca com o 2o mecanico termina no tempo normal")
	if waiting_bay == 1:
		check_eq(int(owned["csign_arch"]["ready_at"]), NOW + int(m["fb_basic"]) + int(m["csign_arch"]),
			"a que esperava o 2o mecanico vai para o fim da fila do 1o")
	check_eq(int(owned["csign_arch"].get("bay", 0)), 0, "so 1 mecanico daqui em diante")
	_damage(gs, "aux_cannon")
	gs.repair_part_free("aux_cannon")
	check_eq(int(owned["aux_cannon"].get("bay", 0)), 0, "peca nova: 1 mecanico (fila unica)")
	_end(store)


func test_repair_queue_bays_are_pure() -> void:
	var owned: Dictionary = {"a": {}, "b": {}, "c": {}}
	RepairQueue.enqueue(owned, "a", 10.0, 50.0, 1000, 1)
	RepairQueue.enqueue(owned, "b", 10.0, 50.0, 1000, 1)
	check_eq(int(owned["b"]["ready_at"]), 1000 + 1200, "1 mecanico: em fila")
	var o2: Dictionary = {"a": {}, "b": {}, "c": {}}
	RepairQueue.enqueue(o2, "a", 10.0, 50.0, 1000, 2)
	RepairQueue.enqueue(o2, "b", 20.0, 50.0, 1000, 2)
	RepairQueue.enqueue(o2, "c", 5.0, 50.0, 1000, 2)
	check_eq(int(o2["b"]["ready_at"]), 1000 + 1200, "2 mecanicos: ao mesmo tempo")
	check_eq(int(o2["c"]["ready_at"]), 1000 + 600 + 300, "a 3a no que libera primeiro")
	RepairQueue.finish_now(o2, "a", 1100)
	check_eq(int(o2["c"]["ready_at"]), 1100 + 300, "terminar agora adianta so a fila do mesmo mecanico")
	check_eq(int(o2["b"]["ready_at"]), 2200, "a do outro mecanico nao muda")


# ---------------------------------------------------------------- name change (server flow)

func test_name_change_goes_through_the_server_wallet() -> void:
	_begin(true, ["perfil_troca_nome_custo"])
	var store: ProfileStore = _store()
	var code: String = "TST496NOM"
	var gs: Node = store.get_profile(code)
	var arg := func(n: String) -> String: return JSON.stringify({"name": n})
	check(NameChange.server_flow(), "com o VIP ligado a troca segue o servidor")
	check(gs.apply_action("name_change", arg.call("Primeiro")), "1a troca gratis")
	check_eq(VipPerks.renames(gs.profile), 1, "servidor contou")
	check_eq(gs.refusal_reason("name_change", arg.call("Segundo")), Tr.t("vip.reason.wait"), "sem VIP: espera 30 dias")
	_advance(30 * DAY)
	check_eq(gs.refusal_reason("name_change", arg.call("Segundo")), Tr.t("vip.reason.no_coins"), "depois: 100 gemas")
	Wallet.credit_gems(gs.profile, 150, false, "test")
	check(gs.apply_action("name_change", arg.call("Segundo")), "pagou com as gemas do servidor")
	check_eq(Wallet.gems(gs.profile), 50, "100 gemas saíram da carteira do servidor")
	var stub := StubPurchaseProvider.new()
	_subscribe(stub, gs)
	Wallet.credit_gems(gs.profile, 200, false, "test")
	_advance(6 * DAY)
	check_eq(gs.refusal_reason("name_change", arg.call("Terceiro")), Tr.t("vip.reason.wait"), "VIP: 6 dias ainda nao")
	_advance(DAY)
	check(gs.apply_action("name_change", arg.call("Terceiro")), "VIP: 7 dias depois pode (sem esperar os 30)")
	check_eq(Wallet.gems(gs.profile), 150, "o VIP tambem paga os 100")
	# an edited client save cannot reset the counters (they live in the server's wallet)
	var client: Dictionary = gs.profile.duplicate(true)
	ProfileInfo.data(client)["renames"] = 0
	(client["wallet"] as Dictionary).erase("perks")
	client["rev"] = int(client["rev"]) + 3
	gs = store.sync_from_client(code, client)
	check_eq(VipPerks.renames(gs.profile), 3, "contagem do servidor mantida")
	check_eq(gs.refusal_reason("name_change", arg.call("Quarto")), Tr.t("vip.reason.wait"), "espera mantida")
	_end(store)


func test_client_applies_the_name_when_the_server_answers() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496CLI")
	var fake := _FakeSettings.new()
	var local: Dictionary = gs.profile.duplicate(true)
	NameChange.mark_waiting(local, "Tigre Azul")
	check_eq(NameChange.waiting(local), "Tigre Azul", "pedido guardado no perfil local")
	var fresh: Dictionary = gs.profile.duplicate(true)               # server has not answered yet
	check_eq(NameChange.on_server_profile(local, fresh, fake), "", "sem resposta: nada muda")
	check_eq(NameChange.waiting(fresh), "Tigre Azul", "o pedido continua esperando")
	gs.apply_action("name_change", JSON.stringify({"name": "Tigre Azul"}))
	var answered: Dictionary = gs.profile.duplicate(true)
	check_eq(NameChange.on_server_profile(fresh, answered, fake), "Tigre Azul", "servidor aceitou: o nome muda")
	check_eq(fake.player_name, "Tigre Azul", "nome nas configuracoes")
	check_eq(NameChange.waiting(answered), "", "pedido resolvido")
	var r: Dictionary = ProfileActions.rename(gs, "Outro Nome", fake, null, 0)
	check_eq(String(r["why"]), "online", "offline: so a 1a troca e local")
	_end(store)


class _FakeSettings:
	extends RefCounted
	var player_name: String = "Jogador"


# ---------------------------------------------------------------- saved builds

func test_extra_saved_builds_and_cancel_keeps_them() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496PRE")
	var stub := StubPurchaseProvider.new()
	var tok: String = _subscribe(stub, gs)
	for i in 15:
		check_eq(gs.save_preset("cab", "Modelo %d" % i), "", "salva o %d" % i)
	check_eq(gs.presets("cab").size(), 15, "VIP: 15 modelos de cabine")
	check_eq(gs.save_preset("cab", "Modelo 16"), "full", "o 16o nao cabe")
	_cancel(stub, gs, tok)
	check_eq(gs.presets("cab").size(), 15, "cancelou: nenhum modelo apagado")
	check(bool(gs.load_preset("cab", "Modelo 14").get("ok", false)), "acima do limite: ainda carrega")
	check_eq(gs.save_preset("cab", "Novo"), "full", "mas nao cria novo")
	check_eq(gs.save_preset("cab", "Modelo 3"), "", "substituir um que ja existe continua valendo")
	_end(store)


# ---------------------------------------------------------------- monthly visual and badge

func test_monthly_visual_is_kept_and_never_sold() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496MES")
	check_eq(gs.refusal_reason("vip_monthly", ""), Tr.t("vip.reason.not_vip"), "sem VIP: nao recebe")
	var stub := StubPurchaseProvider.new()
	var tok: String = _subscribe(stub, gs)
	var pid: String = VipState.monthly_item(NOW)
	check(pid != "", "o mes tem um visual anunciado (vip.tres)")
	var d: PartDef = gs.part(pid)
	check(d != null and ShopCatalog.main().sale_type(d) == ShopCatalog.SO_GEMA, "visual = item so de gema (so aparencia)")
	check(gs.apply_action("vip_monthly", ""), "recebeu o visual do mes")
	check(gs.owns(pid), "esta no perfil")
	check_eq(gs.refusal_reason("vip_monthly", ""), Tr.t("vip.reason.monthly_got"), "1 por mes")
	check_eq(EcoGame.sell_value(gs, d), 0, "nao vira iene")
	var money0: int = gs.money()
	gs.sell(pid)
	check(gs.owns(pid) and gs.money() == money0, "vender nao faz nada")
	_cancel(stub, gs, tok)
	check(gs.owns(pid), "cancelou: o que ja recebeu fica")
	_end(store)


func test_badge_can_be_hidden() -> void:
	_begin()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST496SEL")
	var stub := StubPurchaseProvider.new()
	_subscribe(stub, gs)
	check(VipState.badge_shown(gs.profile), "selo aparece")
	VipState.set_badge_hidden(gs.profile, true)
	check(not VipState.badge_shown(gs.profile), "escondido")
	VipState.set_badge_hidden(gs.profile, false)
	check(VipState.badge_shown(gs.profile), "de volta")
	_end(store)
