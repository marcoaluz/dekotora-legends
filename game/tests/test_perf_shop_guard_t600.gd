extends TestCase
## T-600 (docs/PROGRESSAO.md section 8): gems, VIP and the Season Pass NEVER buy a workshop level, never skip a lock and
## never give a discount on a level. Checked on the CLIENT (the GameState autoload, offline garage) and on the SERVER (the
## ProfileStore + GameState the dedicated server uses, P64), with every shop switch on, plus an audit of the shop data
## (VIP benefits and monthly visuals, Pass tracks, boss kits) so a future .tres cannot sneak a level in.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=perf_shop_guard_t600

const DIR := "user://test_profiles_t600g/"
const NOW: int = 1_800_000_000          # 2027-01-15 (UTC)
const DAY: int = 86400
## Words that would mean "performance" in a shop entry (benefit id, pass reward kind/id).
const PERF_WORDS: Array[String] = ["perf", "level", "nivel", "engine", "turbo", "tires", "brake", "suspension", "chassis",
	"upgrade", "mech"]


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _begin() -> void:
	TimeProvider.fake_now = NOW
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()
	ShopFlags.use_for_tests(ShopFlags.all_on())
	ShopCatalog.use_for_tests(null)
	var e: EconomyFlags = EconomyFlags.all_on()          # every economy switch: Oficina, locks, price curve, repair...
	EconomyFlags.use_for_tests(e)


func _end(store: ProfileStore = null) -> void:
	if store != null:
		store.release_all()
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)
	EconomyFlags.use_for_tests(null)
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()


## Everything the shop can give a profile: gems (free and paid), VIP active, the Pass premium active.
func _rich_in_everything_but_yen(p: Dictionary) -> void:
	p["money"] = 0
	Wallet.credit_gems(p, 99999, false, "test")
	Wallet.credit_gems(p, 5000, true, "test", "tok_paid_t600")
	Wallet.set_entitlement(p, VipDef.ENTITLEMENT, "active", NOW + 30 * DAY, "tok_vip_t600")
	var pd: PassDef = ShopCatalog.main().season_pass
	if pd != null:
		Wallet.set_entitlement(p, pd.entitlement_key(), "active", 0, "tok_pass_t600")


func _levels(gs: Node) -> Dictionary:
	return PerfProfile.levels(gs.profile).duplicate()


## Tries every shop path a cheat or a bug could use to get a level; returns how many were (wrongly) accepted.
func _try_all_shop_paths(gs: Node, tag: String) -> void:
	var before: Dictionary = _levels(gs)
	var gems0: int = Wallet.gems(gs.profile)
	for cat in PerfCatalog.categories():
		var c: String = String(cat)
		check(not gs.apply_action("perf_up", c), "%s: %s sem iene recusado (gema/VIP/Passe nao pagam nivel)" % [tag, c])
		check_eq(PerfOps.block(gs, c), "no_money", "%s: %s o motivo e o dinheiro em iene" % [tag, c])
		for offer in ["perf:" + c, "perf_up:" + c, "level:" + c, "mech:" + c, "upgrade:" + c]:
			for pay in ["gem", "yen", "vip", "pass"]:
				var arg: String = JSON.stringify({"offer": offer, "pay": pay})
				check(not gs.apply_action("shop_buy", arg), "%s: loja nao vende %s com %s" % [tag, offer, pay])
		check(not gs.apply_action("vip_voucher", c), "%s: vale do VIP nao vira %s" % [tag, c])
	for offer in ["mech:eng_v8", "mech:turbo_twin", "mech:tires_sport", "mech:jake_brake", "part:eng_v8"]:
		check(not gs.apply_action("shop_buy", JSON.stringify({"offer": offer, "pay": "gem"})), "%s: gema nao compra %s" % [tag, offer])
	gs.apply_action("vip_monthly", "")                    # the monthly visual may be given: it must not touch the levels
	check_eq(_levels(gs), before, "%s: nenhum nivel mudou" % tag)
	check(Wallet.gems(gs.profile) <= gems0, "%s: nenhuma gema criada" % tag)
	check_eq(Wallet.gems(gs.profile), gems0, "%s: nenhuma gema gasta num nivel" % tag)


func test_server_gems_vip_and_pass_never_buy_a_level() -> void:
	_begin()
	var store := _store()
	var gs: Node = store.get_profile("SRV600GA")
	_rich_in_everything_but_yen(gs.profile)
	check(VipState.active(gs.profile), "servidor: VIP ativo no teste")
	_try_all_shop_paths(gs, "servidor")
	_end(store)


func test_client_gems_vip_and_pass_never_buy_a_level() -> void:
	_begin()
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var old_path: String = String(gs.get("save_path"))
	gs.set("save_path", "user://test_profile_t600g.json")
	gs.new_profile()
	_rich_in_everything_but_yen(gs.profile)
	check(not gs.perf_up("engine"), "cliente: MELHORAR sem iene nao compra")
	_try_all_shop_paths(gs, "cliente")
	gs.new_profile()
	gs.set("save_path", old_path)
	DirAccess.remove_absolute("user://test_profile_t600g.json")
	_end()


func test_vip_gives_no_discount_and_skips_no_lock() -> void:
	_begin()
	var store := _store()
	var plain: Node = store.get_profile("SRV600GB")
	var vip: Node = store.get_profile("SRV600GC")
	_rich_in_everything_but_yen(vip.profile)
	for gs in [plain, vip]:
		(gs as Node).profile["money"] = 900000
	check(VipState.active(vip.profile) and not VipState.active(plain.profile), "um com VIP, outro sem")
	for cat in PerfCatalog.categories():
		var c: String = String(cat)
		var m0: int = int(vip.profile["money"])
		check(vip.apply_action("perf_up", c), "VIP compra N2 de %s em iene" % c)
		check_eq(m0 - int(vip.profile["money"]), PerfRules.price(c, 2), "VIP paga o preco cheio do N2 de %s" % c)
		check(plain.apply_action("perf_up", c), "sem VIP compra N2 de %s" % c)
		check_eq(PerfOps.block(vip, c), "lock", "VIP nao pula a trava da fase 3 (%s)" % c)
		check(not vip.apply_action("perf_up", c), "VIP: N3 de %s trancado" % c)
	check_eq(int(vip.profile["money"]), int(plain.profile["money"]), "VIP e sem VIP gastaram o mesmo")
	_end(store)


func test_shop_data_has_no_performance() -> void:
	ShopCatalog.use_for_tests(null)
	var cat: ShopCatalog = ShopCatalog.main()
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var vd: VipDef = cat.vip
	check(vd != null, "vip.tres carregado")
	if vd != null:
		for b in vd.benefits:
			check(not _is_perf_word(String(b)), "beneficio do VIP sem desempenho: %s" % b)
		for m in vd.monthly_items:
			var pid: String = String(vd.monthly_items[m])
			check(gs.part(pid) != null, "visual do mes %s e peca de decoracao (%s)" % [m, pid])
	var pd: PassDef = cat.season_pass
	if pd != null:
		for track in [pd.free_track, pd.premium_track]:
			for r in track:
				var e: Dictionary = r as Dictionary
				check(not _is_perf_word(String(e.get("kind", ""))) and not _is_perf_word(String(e.get("id", ""))),
						"Passe nunca da nivel: %s" % str(e))
	for k in cat.kits:
		for pid in (k as KitDef).parts:
			check(gs.part(String(pid)) != null, "kit %s so tem pecas de decoracao (%s)" % [(k as KitDef).id, pid])
	for p in cat.packs:
		check(p is GemPackDef, "pacote de gemas so da gemas")
	ShopCatalog.use_for_tests(null)


func _is_perf_word(s: String) -> bool:
	var low: String = s.to_lower()
	if PerfCatalog.is_category(low):
		return true
	for tok in low.replace(":", "_").split("_", false):    # whole words only ("second_mechanic" is not "mech")
		if tok in PERF_WORDS or tok.begins_with("perf"):
			return true
	return false
