class_name ShopTabExtras
extends RefCounted
## T-494: the EXTRAS tab of the shop building (docs/LOJA_PROPOSTA.md 7.0, the short list Marco is to confirm): truck
## slots (T-493/T-500: the slots screen is in the garage, MODELO > VAGAS), engine sounds (T-507: a card to the garage,
## MECANICA > SOM), the American cab (US$ 4,99 or 500 gems: not sold yet, T-456) and the purchase history
## with RESTAURAR COMPRAS (needs Google Play: explains). Glass cards in a 2-column grid.

const HISTORY_ROWS: int = 8


static func fill(scr: ShopScreen, body: VBoxContainer) -> void:
	var slots_on: bool = ShopFlags.is_on("vagas_caminhao")
	scr.set_main(Tr.t("shop.screen.slots_open") if slots_on else "", "slots")
	body.add_child(GarageKit.engraved(Tr.t("shop.screen.extras_title"), "cargo", 13))
	var grid := GridContainer.new()
	grid.name = "Extras"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	grid.add_child(_slots(scr, slots_on))
	grid.add_child(_sounds(scr))
	grid.add_child(_card("American", "truck", Tr.t("shop.screen.american"), [Tr.t("shop.screen.american_line")], Tr.t("shop.screen.soon")))
	grid.add_child(_history(scr))


static func _card(id: String, icon: String, title: String, lines: Array, state: String) -> PanelContainer:
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY)
	w.name = "Extra_" + id
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: VBoxContainer = w.get_meta("inner")
	v.add_theme_constant_override("separation", 2)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	var ic := TextureRect.new()
	ic.texture = UiKit.icon(icon)
	ic.custom_minimum_size = Vector2(18, 18)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = KitPalette.GOLD
	h.add_child(ic)
	var t: Label = KitPalette.label(title.to_upper(), KitPalette.display(), 15, KitPalette.TEXT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	if state != "":
		var s: Label = KitPalette.label(state.to_upper(), KitPalette.display(), 12, KitPalette.LED_AMBER)
		s.name = "State"
		h.add_child(s)
	for line in lines:
		ShopTabs.note(v, String(line))
	return w


## Truck slots: how many the player has, the next gem price, and the way to the garage (the neon of the tab).
static func _slots(scr: ShopScreen, on: bool) -> PanelContainer:
	if not on:
		return _card("Slots", "truck", Tr.t("shop.screen.slots"), [Tr.t("shop.screen.slots_soon")], Tr.t("shop.screen.soon"))
	var p: Dictionary = scr.gs.profile
	var cat: ShopCatalog = ShopCatalog.main()
	var vip: bool = TruckFleet.vip_active(p)
	var bought: int = TruckFleet.gem_slots(p)
	var lines: Array = [Tr.t("shop.screen.slots_have", [TruckFleet.cap(p, cat, vip), cat.truck_slot_cap(cat.truck_slot_gems.size(), true)])]
	var next: int = cat.next_truck_slot_gems(bought)
	lines.append(Tr.t("shop.screen.slots_next", [ShopTabs.gems_text(next)]) if next > 0 else Tr.t("shop.screen.slots_all"))
	lines.append(Tr.t("shop.screen.slots_rules"))
	return _card("Slots", "truck", Tr.t("shop.screen.slots"), lines, "")


## Engine sounds: a card that leads to the garage (MECANICA > SOM). The card has its own button, because the neon
## of the tab is already the slots card's (VER VAGAS NA GARAGEM). Same button style as RESTAURAR COMPRAS.
static func _sounds(scr: ShopScreen) -> PanelContainer:
	var w: PanelContainer = _card("Sounds", "volume-2", Tr.t("shop.screen.sounds"), [Tr.t("shop.screen.sounds_line")], "")
	var k: Button = GarageKeys.key(Tr.t("shop.screen.sounds_see"), "volume-2", false, 32.0, 12, false)
	k.name = "SeeSounds"
	k.pressed.connect(func() -> void: scr.go_garage({"tab": "mech", "cat": "sound"}))
	(w.get_meta("inner") as VBoxContainer).add_child(k)
	return w


## History: the last gem / shop movements of the wallet and the real-money receipts, newest first.
static func _history(scr: ShopScreen) -> PanelContainer:
	var lines: Array = history_lines(scr.gs.profile, HISTORY_ROWS)
	if lines.is_empty():
		lines.append(Tr.t("shop.screen.history_empty"))
	var w: PanelContainer = _card("History", "list", Tr.t("shop.screen.history"), lines, "")
	var k: Button = GarageKeys.key(Tr.t("shop.screen.restore"), "rotate-ccw", false, 32.0, 12, false)
	k.name = "Restore"
	k.pressed.connect(func() -> void: scr.say(Tr.t("shop.screen.restore_soon")))
	(w.get_meta("inner") as VBoxContainer).add_child(k)
	return w


## "24/11 · +1.100 gemas · Maleta de gemas (teste)" lines, newest first (pure: the tests read it).
static func history_lines(p: Dictionary, n: int) -> Array:
	var out: Array = []
	var led: Array = Wallet.ledger(p)
	for i in range(led.size() - 1, -1, -1):
		if out.size() >= n:
			break
		var t: Dictionary = led[i]
		var amount: int = int(t.get("amount", 0))
		var cur: String = String(t.get("cur", "gem"))
		var value: String = ("+" if amount > 0 else "") + (Tr.yen(amount) if cur == "yen" else Tr.t("shop.screen.gems_n", [ShopTabs.gems_text(amount)]))
		var line: String = "%s · %s · %s" % [_date(int(t.get("at", 0))), value, _origin(String(t.get("origin", "")))]
		if bool(t.get("refunded", false)):
			line += " · " + Tr.t("shop.screen.refunded")
		out.append(line)
	for key in (Wallet.ensure(p)["ent"] as Dictionary):
		if out.size() >= n:
			break
		var e: Dictionary = (Wallet.ensure(p)["ent"] as Dictionary)[key]
		out.append("%s · %s · %s" % [_date(int(e.get("at", 0))), _origin(String(key)), Tr.t("shop.screen.ent_" + String(e.get("state", "active")))])
	return out


static func _date(unix: int) -> String:
	if unix <= 0:
		return "--/--"
	var d: String = TimeProvider.day_of(unix)
	return "%s/%s" % [d.substr(8, 2), d.substr(5, 2)]


## Name of what a movement was for: pack:<id> / kit:<id> / part:<id> / pass:s1:premium / vip / anything else.
static func _origin(o: String) -> String:
	if o.begins_with("pack:"):
		return Tr.t("shop.pack." + o.substr(5))
	if o.begins_with("kit:"):
		return Tr.t("shop.kit." + o.substr(4))
	if o.begins_with("part:"):
		return Tr.t("part." + o.substr(5))
	if o.begins_with("pass:"):
		return Tr.t("shop.screen.pass_premium", [Tr.t("shop.pass." + o.get_slice(":", 1))])
	if o == VipDef.ENTITLEMENT:
		return Tr.t("vip.title")
	if o.begins_with("slot:"):
		return Tr.t("shop.screen.slots")
	return o
