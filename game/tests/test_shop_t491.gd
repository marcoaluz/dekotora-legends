extends TestCase
## T-491: Marco's answers (2026-11-23) applied to the shop DATA (docs/LOJA_PROPOSTA.md, "Decisões do Marco (T-491)").
## Everything is still behind the switches and `compra_real` stays locked off.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=shop_t491

const GAME_STATE_SCRIPT := preload("res://scripts/autoload/game_state.gd")
const DIR := "user://test_profiles_t491/"


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func test_pass_premium_is_real_money_only_at_9_99() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	var ps: PassDef = cat.season_pass
	check(ps != null, "Passe no catalogo")
	check_eq(ps.premium_usd_ref_cents, 999, "Premium US$ 9,99 (Marco)")
	check_eq(ps.premium_brl_ref_cents, 4990, "referencia R$ 49,90 (redondo, confirmar)")
	check_eq([ps.levels, ps.duration_days], [50, 56], "temporada 1: 50 niveis, 8 semanas")
	check_eq(String(cat.product(ps.premium_product_id).get("kind", "")), "pass", "Premium e produto de dinheiro real")
	for k in cat.kits:
		check(String(k.id) != String(ps.id), "Premium nao e kit de gema")


func test_kits_prices_and_unlocks() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	var want: Dictionary = {"kit_daigo": 500, "kit_reika": 500, "kit_takeshi": 500, "kit_ren": 500, "kit_miyuki": 500,
		"kit_renji": 1200, "kit_renji_alt": 900, "kit_daichi": 1300, "kit_daichi_alt": 1000}
	check_eq(cat.kits.size(), want.size(), "9 kits (1 por chefe + 2 alternativos)")
	for id in want:
		var k: KitDef = cat.kit(id)
		check(k != null, "kit existe: " + id)
		if k == null:
			continue
		check_eq(k.gems_price, int(want[id]), "preco do kit " + id)
		check_eq(k.single_part_gems, 200, "peca avulsa 200 na tela do kit: " + id)
		var daichi: bool = k.boss == "boss_oyabun"
		check_eq(k.unlock, KitDef.UNLOCK_CAMPAIGN if daichi else KitDef.UNLOCK_FIRST_WIN, "libera: " + id)
		check(k.provisorio, "provisorio: " + id)
	for id in ["kit_daigo", "kit_reika", "kit_takeshi", "kit_ren", "kit_miyuki"]:
		check_eq(ShopRules.kit_block(cat.kit(id), cat), "empty", "chefes 1-5 sem pecas ainda (opcao D): " + id)
	for id in ["kit_renji", "kit_renji_alt", "kit_daichi", "kit_daichi_alt"]:
		var k2: KitDef = cat.kit(id)
		for pid in k2.parts:
			check(ResourceLoader.exists("res://data/parts/%s.tres" % pid), "peca do kit existe: " + String(pid))
		var b: String = ShopRules.kit_block(k2, cat)
		check(b == "" or b.begins_with("above_shop:"), "kit %s: vende ou espera o corte do Destaque (%s)" % [id, b])


func test_empty_or_above_cap_kit_is_never_sold() -> void:
	TimeProvider.fake_now = 1_800_000_000
	ShopFlags.use_for_tests(ShopFlags.all_on())
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST491KT")
	Wallet.credit_gems(gs.profile, 5000, false, "test")
	(gs.profile["campaign"]["stages"] as Dictionary)["f01"] = {"won": true}
	check(not gs.apply_action("shop_buy", JSON.stringify({"offer": "kit:kit_daigo", "pay": "gem"})), "kit vazio nao vende")
	check_eq(Wallet.gems(gs.profile), 5000, "nenhuma gema gasta")
	store.release_all()
	ShopFlags.use_for_tests(null)
	TimeProvider.reset_fakes()


func test_minors_rules() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq([cat.min_age, cat.adult_age, cat.minor_monthly_limit_brl_cents], [13, 18, 10000], "13+, 18, R$ 100/mes")
	check_eq(ShopRules.real_money_refusal(cat, 12, true, 0, 499), "under_age", "menor de 13 bloqueado")
	check_eq(ShopRules.real_money_refusal(cat, 15, false, 0, 499), "needs_guardian", "13-17: desligado ate o responsavel")
	check_eq(ShopRules.real_money_refusal(cat, -1, false, 0, 499), "needs_guardian", "idade desconhecida = menor")
	check_eq(ShopRules.real_money_refusal(cat, 16, true, 0, 4990), "", "autorizado, dentro do limite")
	check_eq(ShopRules.real_money_refusal(cat, 16, true, 9000, 4990), "monthly_limit", "passa de R$ 100 no mes")
	check_eq(ShopRules.real_money_refusal(cat, 16, true, 0, 24990, cat.pack("gems_6000")), "hidden_for_minors",
		"pacote de R$ 250 nunca para menor")
	check_eq(ShopRules.real_money_refusal(cat, 18, false, 50000, 24990, cat.pack("gems_6000")), "", "adulto sem limite do jogo")
	var minor_ids: Array = []
	for p in cat.visible_packs(15):
		minor_ids.append(String(p.id))
	check(not minor_ids.has("gems_6000") and minor_ids.size() == cat.packs.size() - 1, "menor nao ve o pacote grande")
	check_eq(cat.visible_packs(30).size(), cat.packs.size(), "adulto ve todos")
	check(not ShopFlags.is_on("compra_real"), "compra real continua travada")


func test_round_brl_references() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	var want: Dictionary = {"gems_100": 499, "gems_525": 2490, "gems_1100": 4990, "gems_2875": 11990, "gems_6000": 24990,
		"gems_starter": 990}
	for id in want:
		check_eq(cat.pack(id).brl_ref_cents, int(want[id]), "R$ redondo de " + id)
	check_eq(cat.vip.brl_ref_cents_month, 1490, "VIP R$ 14,90 (proposta, confirmar)")
	check_eq(cat.vip.usd_ref_cents_month, 299, "VIP US$ 2,99 (proposta, confirmar)")


func test_truck_slots_and_vip() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq(cat.truck_slots_free, 1, "1 vaga gratis")
	check_eq(Array(cat.truck_slot_gems), [800, 1500], "2 vagas de gema: 800 e 1.500")
	check_eq(cat.truck_slot_cap(0, false), 1, "comeca com 1")
	check_eq(cat.truck_slot_cap(2, false), 3, "teto 3 sem VIP")
	check_eq(cat.truck_slot_cap(9, false), 3, "nao passa de 3 comprando")
	check_eq(cat.truck_slot_cap(2, true), 4, "4 com VIP")
	check_eq([cat.next_truck_slot_gems(0), cat.next_truck_slot_gems(1), cat.next_truck_slot_gems(2)], [800, 1500, 0],
		"preco da proxima vaga")
	for b in ["extra_truck_slot", "auto_throttle_online", "daily_repair_voucher", "weekly_rename", "photo_mode"]:
		check(cat.vip.benefits.has(b), "VIP tem " + b)
	for b in cat.vip.benefits:
		check(VipDef.BENEFITS.has(String(b)), "beneficio conhecido: " + String(b))
	check_eq(cat.vip.rename_cooldown_days, 7, "VIP troca o nome 1 vez por semana")


func test_rename_price_in_gems() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq(cat.rename_gems, 100, "troca de nome 100 gemas depois da 1a")
	check_eq(cat.rename_cooldown_days, 30, "sem VIP: 1 a cada 30 dias")
	var gs: Node = GAME_STATE_SCRIPT.new()
	check_eq(NameChange.cost(gs.profile), 0, "1a troca gratis")
	gs.free()
