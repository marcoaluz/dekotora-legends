class_name GarageSounds
extends RefCounted
## T-506: garage, MECÂNICA > SOM (SOM DO MOTOR). List = "Padrão" + the 5 engine sounds to buy (EngineSoundShop), as
## cards like the mechanics ones (sound signature thumbnail, price or state); sheet = name, how it sounds, OUVIR,
## COMPRAR (yen: buys and puts it on the truck in editing) / USAR ESTE SOM / EM USO, and the gem option only with the
## `loja_gemas` switch (server request, online). The sound is the truck's: with truck slots each truck keeps its own.

const STANDARD_CARD := "standard"           # card id of "Padrão" (the sound id is "")
const KIND := "sounds"                      # thumbnails: assets/ui/thumbs/sounds/<card id>.png
const FALLBACK := "sound"


static func card_id(sound: String) -> String:
	return STANDARD_CARD if sound == EngineSoundShop.STANDARD else sound


static func sound_id(card: String) -> String:
	return EngineSoundShop.STANDARD if card == STANDARD_CARD else card


## Card id of what the truck in editing plays now (default selection).
static func current_card(gs: Node) -> String:
	return card_id(EngineSoundShop.playing(gs.profile, gs.dev_unlock()))


static func state(gs: Node, sound: String) -> int:
	if EngineSoundShop.playing(gs.profile, gs.dev_unlock()) == sound:
		return GarageCards.State.INSTALLED
	if EngineSoundShop.usable(gs.profile, sound, gs.dev_unlock()):
		return GarageCards.State.OWNED
	if EngineSoundShop.buy_refusal(gs, sound) != "":
		return GarageCards.State.NO_MONEY
	return GarageCards.State.BUY


## `fixed` = the strip above the scrolling list (the hint stays visible; the list scrolls alone).
static func build(fixed: Control, box: VBoxContainer, gs: Node, sel: String, on_tap: Callable, on_accept: Callable,
		out: Dictionary) -> void:
	out.clear()
	fixed.add_child(GarageStyle.text(Tr.t("garage.sound_hint"), 12, GarageStyle.DIM))
	var g: GridContainer = GarageCards.grid()
	box.add_child(g)
	var ids: Array[String] = [EngineSoundShop.STANDARD]
	for it in EngineSoundShop.items():
		ids.append(String(it.id))
	for sid in ids:
		var cid: String = card_id(sid)
		var st: int = state(gs, sid)
		var info: Dictionary = {"id": cid, "name": Tr.t(EngineSoundShop.name_key(sid)), "kind": KIND, "fallback": FALLBACK,
			"state": st, "price": EngineSoundShop.yen_price(sid), "selected": cid == sel}
		if sid != EngineSoundShop.STANDARD:
			info["rarity"] = EngineSoundShop.item(sid).rarity
		if st == GarageCards.State.INSTALLED:
			info["status"] = Tr.t("garage.in_use")
		elif sid == EngineSoundShop.STANDARD:
			info["status"] = Tr.t("garage.free")
		var c: PanelContainer = GarageCards.card(info, on_tap, on_accept)
		g.add_child(c)
		out[cid] = c


static func sheet(box: VBoxContainer, scr: Node, card: String) -> void:
	var gs: Node = scr.gs
	var sid: String = sound_id(card)
	var it: EngineSoundItem = EngineSoundShop.item(sid)
	if sid != EngineSoundShop.STANDARD and it == null:
		card = STANDARD_CARD
		sid = EngineSoundShop.STANDARD
	var st: int = state(gs, sid)
	var name: String = Tr.t(EngineSoundShop.name_key(sid))
	GarageSheet.header(box, KIND, card, FALLBACK, name, Tr.t("garage.sound_title"), it.rarity if it != null else null)
	GarageSheet.price(box, st, EngineSoundShop.yen_price(sid), 0,
		Tr.t("garage.in_use") if st == GarageCards.State.INSTALLED else (Tr.t("garage.free") if it == null else ""))
	box.add_child(GarageStyle.text(Tr.t(EngineSoundShop.desc_key(sid)), 12, GarageStyle.TEXT))
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo da ficha
	if st == GarageCards.State.INSTALLED:
		var on: Button = GarageSheet.primary(ab, Tr.t("garage.in_use"), "check")
		on.name = "Primary"
		on.disabled = true
	elif st == GarageCards.State.OWNED:
		var use: Button = GarageSheet.primary(ab, Tr.t("garage.sound_use"), "check")
		use.name = "Primary"
		use.pressed.connect(func() -> void:
			if EngineSoundShop.equip(gs, sid):
				AudioBus.play_ui("ui_select")
				GarageHorns.preview_engine(gs, {}))
	else:
		var why: String = EngineSoundShop.buy_refusal(gs, sid)
		var b: Button = GarageSheet.primary(ab, Tr.t("garage.buy"), "coins")
		b.name = "Primary"
		b.disabled = why != ""
		b.pressed.connect(func() -> void: buy(scr, sid))
		GarageSheet.reason(ab, why)
		_gems_button(ab, scr, sid)
	var lb: Button = GarageSheet.secondary(box, Tr.t("garage.listen"), "volume-2")
	lb.name = "Listen"
	lb.pressed.connect(func() -> void: GarageHorns.preview_engine(gs, {"engine_sound": sid}))
	GarageSheet.section(box, "garage.sheet_data")
	GarageSheet.stat(box, "zap", Tr.t("garage.sound_effect"), Tr.t("garage.sound_effect_none"))
	GarageSheet.stat(box, "trophy", Tr.t("garage.destaque"), "0")
	GarageSheet.stat(box, "truck", Tr.t("garage.sound_where"), Tr.t("garage.sound_where_truck"))
	if TruckFleet.on() and TruckFleet.exists(gs.profile):
		GarageSheet.note(box, Tr.t("garage.sound_fleet"))


## COMPRAR: yen purchase (server-validated action) and the sound goes on the truck in editing right away.
static func buy(scr: Node, sid: String) -> bool:
	var gs: Node = scr.gs
	if not EngineSoundShop.buy_yen(gs, sid):
		return false
	EngineSoundShop.equip(gs, sid)
	AudioBus.play_ui("ui_buy")
	scr.flash(Tr.t("garage.bought", [Tr.t(EngineSoundShop.name_key(sid))]))
	GarageHorns.preview_engine(gs, {})
	return true


## The same sound for gems (IENE_OU_GEMA / SO_GEMA): only with `loja_gemas`; the server decides (online only).
static func _gems_button(box: VBoxContainer, scr: Node, sid: String) -> void:
	var gems: int = EngineSoundShop.gem_price(sid)
	if not ShopFlags.is_on("loja_gemas") or gems <= 0:
		return
	var g: Button = GarageSheet.secondary(box, Tr.t("garage.sound_buy_gems", [ShopTabs.gems_text(gems)]), "star")
	g.name = "BuyGems"
	g.pressed.connect(func() -> void:
		var r: Dictionary = ShopClient.request_buy(scr.gs, "%s:%s" % [EngineSoundShop.OFFER_KIND, sid], "gem")
		scr.flash(Tr.t("shop.screen.sent") if bool(r["ok"]) else Tr.t("shop.reason." + String(r["reason"]))))
