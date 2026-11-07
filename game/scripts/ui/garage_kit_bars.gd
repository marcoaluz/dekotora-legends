class_name GarageKitBars
extends RefCounted
## T-333: the bigger pieces of the garage in the kit: the title (the short mark CD + a lacquer band with GARAGEM in
## gold and the wheel crest), the money / Fame / Destaque plates (lacquered wood like the menu, numbers in panel
## digits), the glass strips of the bottom bar and the PRICE TAG of the sheet (paper held by a steel clip, the price
## in panel digits and an ink stamp INSTALADA / NÃO CABE).

const TAG_INK_DIM := Color("#6b6658")             # PaperSlip.INK_DIM (printed captions on the paper)
## Item of the sheet + state the last time the tag was printed: the stamp hits only when the state changes while the
## player is looking at the same item (bought and installed -> the INSTALADA stamp comes down).
static var _stamp_seen: Dictionary = {}


## Title of the screen: [CD] [band: crest + GARAGEM]. Returns the box; the GoldText is in meta "title".
## `kamon` = crest of the screen (T-334: the freight market uses the coin).
static func title(text: String, kamon: String = "wheel") -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Title"
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	var mark: BrandMark = BrandMark.make(34.0)
	h.add_child(mark)
	var band: TitleBand = TitleBand.make(KitPalette.NAVY_LIGHT, KitPalette.GOLD)
	band.name = "TitleBand"
	band.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	band.style.content_margin_left = 22
	band.style.content_margin_right = 26
	band.style.content_margin_top = 3
	band.style.content_margin_bottom = 5
	band.row.add_theme_constant_override("separation", 7)
	band.row.add_child(KamonIcon.make(kamon, 24.0, KitPalette.GOLD))
	var g: GoldText = GoldText.make(text, 24, GoldText.Metal.GOLD)
	g.name = "TitleText"
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	band.row.add_child(g)
	h.add_child(band)
	h.set_meta("title", g)
	return h


## One lacquered wood plate (money, Fame, Destaque): gold crest, small caption and the value in panel digits.
## The Label of the value is named "Value" (the editor of rivals and the tests read it).
static func plate(id: String, kamon: String, caption: String, value: String, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Chip_" + id
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.LACQUER, KitPalette.LACQUER, KitPalette.GOLD)
	s.seed_i = id.length()
	p.add_theme_stylebox_override("panel", s.pad(9, 3, 11, 4))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	h.add_child(KamonIcon.make(kamon, 22.0, KitPalette.GOLD))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", -4)
	h.add_child(v)
	v.add_child(KitPalette.label(caption.to_upper(), KitPalette.display(), 10, Color(KitPalette.PAPER, 0.72)))
	var val: Label = KitPalette.label(value, KitPalette.mono(), 15, col)
	val.name = "Value"
	v.add_child(val)
	return p


## Glass strip of the bottom bar with an engraved caption (CÂMERA, CONTROLE). The keys go in the returned HBox.
static func strip(row: HBoxContainer, caption: String) -> HBoxContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", GarageKit.glass_box(KitPalette.NIGHT).pad(7, 3, 7, 3))
	row.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	var cap: Label = KitPalette.label(caption.to_upper(), KitPalette.display(), 11, KitPalette.STEEL)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	cap.add_theme_constant_override("shadow_offset_y", 1)
	h.add_child(cap)
	return h


## Entrance of the screen (cause and effect, ~0.45 s): the two steel plates slide in from their sides and settle (no
## "right_panel" = only the left one slides), the
## title and the plates of money drop in, the bottom bar rises. "Reduzir efeitos": everything only fades in, in order.
## Not in headless runs (tests measure the final layout). Called deferred, after the first layout.
static func intro(ui: Dictionary) -> void:
	if DisplayServer.get_name() == "headless" or not is_instance_valid(ui.get("root")):   # the screen may be gone
		return
	var root: Control = ui["root"] as Control
	if not root.is_inside_tree():
		return
	var items: Array = [[ui["left_panel"], Vector2(-46, 0), 0.0], [ui.get("right_panel"), Vector2(46, 0), 0.06],
		[(ui["chips"] as Control).get_parent(), Vector2(0, -26), 0.1], [(ui["back"] as Control).get_parent(), Vector2(0, 26), 0.16]]
	items = items.filter(func(it: Array) -> bool: return it[0] != null)   # T-335: the diary has one plate only
	for it in items:                                     # hidden before the first frame is drawn (no flash)
		(it[0] as Control).modulate.a = 0.0
	for i in 2:                                          # nested containers sort over the next frames
		await root.get_tree().process_frame
	if not is_instance_valid(root):
		return
	var reduced: bool = KitPalette.reduced_fx()
	for it in items:
		var c: Control = it[0]
		var final: Vector2 = c.position
		var d: float = float(it[2])
		var tw: Tween = c.create_tween().set_parallel(true)
		tw.tween_property(c, "modulate:a", 1.0, 0.15 if reduced else 0.16).set_delay(d)
		if not reduced:
			c.position = final + Vector2(it[1])
			tw.tween_property(c, "position", final, 0.34).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			# the layout may change during the slide (window resized, the editor of rivals adds its bar): at the end
			# the container places the piece again where it belongs now
			tw.finished.connect(func() -> void:
				if is_instance_valid(c) and c.get_parent() is Container:
					(c.get_parent() as Container).queue_sort())


# ------------------------------------------------------------------ price tag of the sheet

## Paper tag held by a clip: the name of the item (SheetName), a printed line under it. More lines: `price_line`.
static func tag(title: String, sub: String) -> PaperSlip:
	var p: PaperSlip = PaperSlip.make()
	p.name = "PriceTag"
	var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.PAPER, KitPalette.PAPER)
	s.clip = true
	s.seed_i = title.length()
	p.style = s
	p.add_theme_stylebox_override("panel", s.pad(12, 15, 12, 10))
	p.set_meta("kit_tag", true)
	var nm: Label = KitPalette.label(title, KitPalette.display(), 19, KitPalette.INK)
	nm.name = "SheetName"
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(60, 0)
	p.box.add_child(nm)
	if sub != "":
		var sl: Label = KitPalette.label(sub, KitPalette.mono(), 12, TAG_INK_DIM)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.custom_minimum_size = Vector2(60, 0)
		p.box.add_child(sl)
	return p


## The state line of the tag: PRICE in big panel digits (red when there is not enough money), the Fame it asks for,
## or an ink stamp (INSTALADA / NÃO CABE / the custom text). `item` = id of the item (stamp animation).
static func price_line(p: PaperSlip, item: String, st: int, price: int, fame: int, custom: String = "") -> void:
	p.add_rule()
	var installed: bool = st == GarageCards.State.INSTALLED
	if installed or st == GarageCards.State.UNFIT:
		var words: String = custom if custom != "" else Tr.t("garage.installed" if installed else "garage.unfit")
		var h := HBoxContainer.new()
		h.name = "StampRow"
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var stamp: Hanko = Hanko.make(PackedStringArray([words.to_upper()]), 92.0, Hanko.Shape.RECT,
				KitPalette.STAMP if installed else KitPalette.INK)
		stamp.name = "Stamp"
		stamp.turn_deg = -6.0
		stamp.seed_i = item.length()
		h.add_child(stamp)
		p.box.add_child(h)
		var key: String = item + ":" + str(st)
		var was: String = String(_stamp_seen.get(item, key))
		_stamp_seen[item] = key
		if was != key and p.is_inside_tree():
			stamp.set_stamp(0.0)
			p.create_tween().tween_method(func(v: float) -> void:
				if is_instance_valid(stamp):
					stamp.set_stamp(v), 0.0, 1.0, 0.35)
		return
	_stamp_seen[item] = item + ":" + str(st)
	var cap: String = Tr.t("garage.price")
	var val: String = Tr.yen(price) if price > 0 else Tr.t("garage.free")
	var col: Color = KitPalette.INK
	match st:
		GarageCards.State.NO_MONEY:
			col = KitPalette.STAMP
		GarageCards.State.LOCKED:
			cap = Tr.t("garage.fame_needed")
			val = str(fame)
			col = KitPalette.STAMP
		GarageCards.State.OWNED:
			cap = Tr.t("garage.state_label")
			val = custom if custom != "" else Tr.t("garage.owned")
	if custom != "" and st != GarageCards.State.OWNED:
		cap = Tr.t("garage.state_label")
		val = custom
	var row := HBoxContainer.new()
	row.name = "PriceRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c: Label = KitPalette.label(cap.to_upper(), KitPalette.display(), 13, KitPalette.INK)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.custom_minimum_size = Vector2(20, 0)
	row.add_child(LabelFit.attach(c, 10))
	var v: Label = KitPalette.label(val, KitPalette.mono(), 22, col)
	v.name = "Price"
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.custom_minimum_size = Vector2(40, 0)
	row.add_child(LabelFit.attach(v, 13))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.box.add_child(row)
