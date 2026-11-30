class_name ShopTabs
extends RefCounted
## T-494: the contents of the tabs of the shop building (ShopScreen): GEMAS (packs as paper freight slips pinned to the
## plate), VIP (summary + the T-496 VIP screen), KITS DOS CHEFES (one glass row per kit with the reason it does not sell
## yet), PASSE (season 1, the two tracks are not built: the Premium only). EXTRAS: ShopTabExtras. Texts in i18n
## (shop.screen.*). Prices in R$ are the catalog references; the price that is paid comes from Google Play.

const COLS: int = 3


static func fill(scr: ShopScreen, body: VBoxContainer) -> void:
	match scr.tab:
		"gems":
			gems(scr, body)
		"vip":
			vip(scr, body)
		"kits":
			kits(scr, body)
		"pass":
			season(scr, body)
		_:
			ShopTabExtras.fill(scr, body)


## The neon of the footer: what it does on each tab.
static func main_action(scr: ShopScreen) -> void:
	match String((scr.ui["main"] as Node).get_meta("action", "")):
		"vip":
			ShopEntry.open("vip", scr)
		"pass":
			var p: PassDef = ShopCatalog.main().season_pass
			scr.ask_real(p.premium_product_id, Tr.t("shop.screen.pass_premium", [Tr.t(p.display_key)]),
					[Tr.t("shop.screen.pass_premium_line")], brl(p.premium_brl_ref_cents))
		"slots":
			scr.go_garage({"tab": "model", "cat": "slots"})


## "R$ 49,90" from reference cents (the shop always says the final price comes from Google Play).
static func brl(cents: int) -> String:
	return "R$ %d,%02d" % [cents / 100, cents % 100]


static func gems_text(n: int) -> String:
	var s: String = str(n)
	var out: String = ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out


static func note(body: Control, txt: String, col: Color = KitPalette.TEXT_DIM, px: int = 12) -> Label:
	var l: Label = KitPalette.label(txt, KitPalette.text(), px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(60, 0)
	body.add_child(l)
	return l


## GEMAS: the packs this player may see (T-541: the age band; 13-17 or unknown: the R$ 250 pack stays hidden).
static func gems(scr: ShopScreen, body: VBoxContainer) -> void:
	scr.set_main("", "")
	var p: Dictionary = scr.gs.profile
	body.add_child(GarageKit.engraved(Tr.t("shop.screen.gems_title"), "star", 13))
	note(body, Tr.t("shop.screen.gems_balance", [gems_text(Wallet.gems(p)), gems_text(Wallet.gems_free(p)), gems_text(Wallet.gems_paid(p))]), KitPalette.TEXT)
	body.add_child(_gap(8.0))
	var grid := GridContainer.new()
	grid.name = "Packs"
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 18)
	body.add_child(grid)
	var cat: ShopCatalog = ShopCatalog.main()
	for pk in cat.visible_packs(LegalGate.shop_age()):
		grid.add_child(_pack(scr, pk))
	note(body, Tr.t("shop.screen.gems_rules"))


static func _pack(scr: ShopScreen, pk: GemPackDef) -> Control:
	var title: String = Tr.t(pk.display_key)
	var line: String = Tr.t("shop.screen.pack_bonus", [gems_text(pk.gems), gems_text(pk.bonus)]) if pk.bonus > 0 \
			else Tr.t("shop.screen.pack_plain", [gems_text(pk.gems)])
	var slip: PaperSlip = GarageKitBars.tag(title, line)
	slip.name = "Pack_" + String(pk.id)
	slip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slip.add_rule()
	slip.add_total(Tr.t("shop.screen.total"), Tr.t("shop.screen.gems_n", [gems_text(pk.total_gems())]), KitPalette.INK)
	slip.add_line(Tr.t("shop.screen.price_ref"), brl(pk.brl_ref_cents), KitPalette.STAMP, 14)
	var bought: bool = pk.one_per_account and _starter_bought(scr.gs.profile, pk)
	if pk.one_per_account:
		var l: Label = KitPalette.label(Tr.t("shop.screen.one_per_account"), KitPalette.mono(), 11, GarageKitBars.TAG_INK_DIM)
		slip.box.add_child(l)
	var k: Button = GarageKeys.key(Tr.t("shop.screen.bought") if bought else Tr.t("shop.screen.buy"), "", false, 32.0, 13, false)
	k.name = "Buy"
	k.disabled = bought
	k.pressed.connect(func() -> void:
		scr.ask_real(pk.store_product_id, title, [line], brl(pk.brl_ref_cents)))
	slip.box.add_child(k)
	return slip


static func _starter_bought(p: Dictionary, pk: GemPackDef) -> bool:
	for t in Wallet.ledger(p):
		if String((t as Dictionary).get("origin", "")) == "pack:" + String(pk.id) and not bool((t as Dictionary).get("refunded", false)):
			return true
	return false


## VIP: state, price and the benefits in short; the neon opens the full VIP screen of T-496 (subscribe / test keys).
static func vip(scr: ShopScreen, body: VBoxContainer) -> void:
	scr.set_main(Tr.t("shop.screen.vip_open"), "vip")
	var p: Dictionary = scr.gs.profile
	body.add_child(GarageKit.engraved(Tr.t("vip.benefits_title"), "star", 13))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var list := VBoxContainer.new()
	list.name = "VipBenefits"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	row.add_child(list)
	var have: bool = VipState.active(p)
	for b in VipState.def().benefits:
		var lit: Color = KitPalette.LED_AMBER if String(b) in VipUi.PENDING else (KitPalette.LED_GREEN if have else KitPalette.STEEL)
		GarageKit.lamp_text(list, VipUi.title(String(b)), lit, 13)
	var slip: PaperSlip = GarageKitBars.tag(Tr.t("vip.title"), VipUi.status_text(p))
	slip.name = "VipSlip"
	slip.custom_minimum_size.x = 280
	slip.add_rule()
	slip.add_line(Tr.t("vip.price_title"), Tr.t("vip.price_line", [VipUi.price_text()]), KitPalette.STAMP, 13)
	for k in ["vip.price_renew", "vip.price_only_comfort"]:
		var l: Label = KitPalette.label(Tr.t(k), KitPalette.mono(), 11, GarageKitBars.TAG_INK_DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(60, 0)
		slip.box.add_child(l)
	row.add_child(slip)


## KITS: one row per kit (boss colour, name, what it gives, why it does not sell yet), the price and COMPRAR.
static func kits(scr: ShopScreen, body: VBoxContainer) -> void:
	scr.set_main("", "")
	body.add_child(GarageKit.engraved(Tr.t("shop.screen.kits_title"), "laurel", 13))
	note(body, Tr.t("shop.screen.kits_rules"))
	var cat: ShopCatalog = ShopCatalog.main()
	for k in cat.kits:
		if k != null:
			body.add_child(_kit_row(scr, k, cat))


## Why a kit does not sell now ("" = it sells): locked (beat the boss), parts not made, parts over the yen shop.
static func kit_state(p: Dictionary, k: KitDef, cat: ShopCatalog) -> String:
	if not ShopRules.kit_unlocked(p, k):
		return "locked_campaign" if k.unlock == KitDef.UNLOCK_CAMPAIGN else "locked"
	var why: String = ShopRules.kit_block(k, cat)
	if why == "empty":
		return "empty"
	if why != "":
		return "above" if why.begins_with("above_shop") else "blocked"
	return ""


static func _kit_row(scr: ShopScreen, k: KitDef, cat: ShopCatalog) -> Control:
	var rv: RivalDef = RivalCatalog.find(k.boss)
	var boss: String = RivalDef.shown_name(rv) if rv != null else k.boss
	var st: String = kit_state(scr.gs.profile, k, cat)
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY)
	w.name = "Kit_" + String(k.id)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	(w.get_meta("inner") as VBoxContainer).add_child(h)
	var lamp: StatusLed = GarageKit.lamp(rv.paint if rv != null else KitPalette.STEEL, 5.0)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(lamp)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(KitPalette.label(Tr.t(k.display_key).to_upper(), KitPalette.display(), 15, KitPalette.TEXT))
	if not k.parts.is_empty():                                 # parts not made yet: the reason line says it
		var d: Label = KitPalette.label(Tr.t("shop.screen.kit_parts", [k.parts.size(), k.single_part_gems]), KitPalette.text(), 12, KitPalette.TEXT_DIM)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(60, 0)
		v.add_child(d)
	if st != "":
		var r: Label = KitPalette.label(Tr.t("shop.screen.kit_" + st, [boss]), KitPalette.text(), 12, KitPalette.LED_AMBER)
		r.name = "Reason"
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size = Vector2(60, 0)
		v.add_child(r)
	var price: Label = KitPalette.label(Tr.t("shop.screen.gems_n", [gems_text(k.gems_price)]), KitPalette.mono(), 15, KitPalette.CYAN)
	price.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(price)
	var b: Button = GarageKeys.key(Tr.t("shop.screen.buy"), "", false, 34.0, 13, false)
	b.name = "Buy"
	b.custom_minimum_size.x = 110
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = st != ""
	var contents: Array = []
	for pid in k.parts:
		contents.append(Tr.t("part." + String(pid)))
	b.pressed.connect(func() -> void: scr.ask_gems("kit:" + String(k.id), Tr.t(k.display_key), contents, k.gems_price))
	h.add_child(b)
	return w


## PASSE: season 1 in numbers; the tracks and XP are not built (the Premium can be tried in the fake store).
static func season(scr: ShopScreen, body: VBoxContainer) -> void:
	var p: PassDef = ShopCatalog.main().season_pass
	var prem: bool = Wallet.has_entitlement(scr.gs.profile, p.entitlement_key())
	scr.set_main("" if prem else Tr.t("shop.screen.pass_buy", [brl(p.premium_brl_ref_cents)]), "pass")
	body.add_child(GarageKit.engraved(Tr.t("shop.screen.pass_title", [Tr.t(p.display_key)]), "laurel", 13))
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY)
	w.name = "PassInfo"
	body.add_child(w)
	var v: VBoxContainer = w.get_meta("inner")
	v.add_theme_constant_override("separation", 3)
	v.add_child(GarageKit.lcd_row(Tr.t("shop.screen.pass_level"), Tr.t("shop.screen.pass_level_value", [0, p.levels]), KitPalette.LED_AMBER))
	v.add_child(GarageKit.lcd_row(Tr.t("shop.screen.pass_length"), Tr.t("shop.screen.pass_length_value", [p.duration_days / 7]), KitPalette.LED_AMBER))
	v.add_child(GarageKit.lcd_row(Tr.t("shop.screen.pass_premium_state"), Tr.t("shop.screen.pass_have" if prem else "shop.screen.pass_free"),
			KitPalette.LED_GREEN if prem else KitPalette.LED_AMBER))
	note(body, Tr.t("shop.screen.pass_not_started"), KitPalette.LED_AMBER)
	note(body, Tr.t("shop.screen.pass_xp", [p.xp_win, p.xp_loss, p.xp_quick, p.xp_first_win_of_day, p.daily_xp_cap]))
	note(body, Tr.t("shop.screen.pass_rules"))


static func _gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
