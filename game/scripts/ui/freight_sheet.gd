class_name FreightSheet
extends RefCounted
## T-334: the right panel of the FREIGHT MARKET: the FREIGHT SHEET of the chosen contract (printed paper held by the
## steel clip of the garage tag, slightly turned like a sheet just put on the counter): cargo and weight with the ink
## stamp of the kind of cargo, the crest of the route, origin > destination, distance / deadline / weight printed in
## panel digits and the VALUE as the total. Under it, on the steel: why it cannot be taken (red lamp) or what the rival
## says, and ACEITAR as the one lit neon of the screen (dead tube when the contract cannot be taken).
## Changing the contract "puts a new sheet on the counter": a short fade and the stamp hitting the paper.
## "Reduzir efeitos da interface": the sheet and the stamp only appear.
## T-513: the FREIGHT ROUTE block in the place of the crest row: route name, its duration (music + 2 s) on the small steel
## plate with the music icon, the play key (10 s preview, `on_listen`; lit while it plays), time/climate, traffic and km.

const TILT_DEG: float = -1.2
const STAMP_KEY := "freight_sheet_stamp"


## Fills `box` (the VBox inside the scroll of the right steel plate) and `foot` (under the scroll: the neon) for
## contract info `inf`; both are cleared here. Returns the ACEITAR neon. `animate` = a new sheet was chosen (fade +
## stamp); false on the first build and after a refresh. The scroll keeps a long rival line from pushing the screen.
static func build(box: VBoxContainer, foot: VBoxContainer, inf: Dictionary, animate: bool, on_listen: Callable = Callable(),
		listening: bool = false) -> NeonButton:
	for holder_box in [box, foot]:
		for c in (holder_box as Node).get_children():
			(holder_box as Node).remove_child(c)
			c.queue_free()
	var room := Control.new()                            # room for the clip above the paper
	room.custom_minimum_size = Vector2(0, 6)
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(room)
	var paper: PaperSlip = _paper(inf, on_listen, listening)
	var holder: PopHolder = PopHolder.wrap(paper, "fade")
	holder.name = "SheetHolder"
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR     # turned text: smooth, not jagged (project = Nearest)
	box.add_child(holder)
	paper.rotation = deg_to_rad(TILT_DEG)
	var reason: String = String(inf["reason"])
	var refusal: Dictionary = inf["refusal"]
	if not bool(refusal.get("ok", true)):               # the rival's line and what he asks for
		GarageKit.lamp_text(box, "%s: “%s”" % [String(refusal["name"]), String(refusal["line"])], KitPalette.LED_AMBER, 13)
		var need: Label = KitPalette.label(Tr.t("market.rival_needs", [int(refusal["min_fame"]), int(refusal["min_destaque"]),
				int(inf["fame"]), int(inf["destaque"])]), KitPalette.text(), 12, KitPalette.TEXT_DIM)
		need.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		need.custom_minimum_size = Vector2(40, 0)
		box.add_child(need)
	else:
		if reason != "":
			GarageKit.lamp_text(box, reason, KitPalette.LED_RED, 14)
		var care: Label = GarageKit.lamp_text(box, Tr.t("cargo.trait." + String(inf["trait"])), KitPalette.LED_AMBER, 13, KitPalette.TEXT_DIM)
		care.name = "Care"                               # what the kind of cargo means in the race (the race says it too)
	var neon: NeonButton = GarageKeys.neon(foot, Tr.t("market.accept"), String(inf["key"]), 46.0)
	neon.name = "Accept"
	neon.disabled = reason != ""
	neon.focus_mode = Control.FOCUS_ALL
	if animate:
		_enter(holder, paper)
	return neon


static func _paper(inf: Dictionary, on_listen: Callable = Callable(), listening: bool = false) -> PaperSlip:
	var p: PaperSlip = GarageKitBars.tag("%s · %s t" % [inf["cargo"], inf["weight"]], "")
	p.name = "Sheet"
	var nm: Label = p.box.get_node("SheetName") as Label
	p.box.remove_child(nm)
	var top := HBoxContainer.new()                       # title + the stamp of the kind of cargo beside it
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 6)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nm.add_theme_font_override("font", GoldText.tight_font(19, false))
	top.add_child(nm)
	if String(inf["stamp"]) != "":
		var st: Hanko = FreightKit.stamp(String(inf["stamp"]), 80.0, String(inf["key"]).length())
		st.set_meta(STAMP_KEY, true)
		top.add_child(st)
	p.box.add_child(top)
	var fri: Dictionary = inf.get("froute", {})
	if fri.is_empty():
		var crest := HBoxContainer.new()                 # crest of the route + route · scenery (+ SÓ BAÚ)
		crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crest.add_theme_constant_override("separation", 5)
		crest.add_child(KamonIcon.make(String(inf["kamon"]), 18.0, KitPalette.INK))
		var rl: Label = KitPalette.label("%s · %s" % [inf["route"], inf["scenery"]], KitPalette.mono(), 12, FreightKit.INK_DIM)
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.custom_minimum_size = Vector2(40, 0)
		crest.add_child(LabelFit.attach(rl, 9))
		p.box.add_child(crest)
	else:                                                # T-513: the freight route takes the crest's place
		p.box.add_child(_route_block(inf, on_listen, listening))
	if String(inf["need"]) != "":
		var nd: Label = FreightKit.display(String(inf["need"]), 13, KitPalette.INK, true)
		nd.name = "Needs"
		p.box.add_child(nd)
	p.add_rule()
	var ends := HBoxContainer.new()                      # ORIGEM > DESTINO, each with its printed caption
	ends.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ends.add_theme_constant_override("separation", 6)
	for i in 2:
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", -1)
		v.add_child(FreightKit.display(Tr.t("market.origin" if i == 0 else "market.destination").to_upper(), 11, FreightKit.INK_DIM))
		var city: Label = KitPalette.label(String(inf["origin"] if i == 0 else inf["destination"]), KitPalette.text(true), 16, KitPalette.INK)
		city.clip_text = true
		city.custom_minimum_size = Vector2(30, 0)
		v.add_child(LabelFit.attach(city, 11))
		ends.add_child(v)
		if i == 0:
			var a: Control = FreightKit.arrow(KitPalette.INK)
			a.custom_minimum_size = Vector2(22, 12)
			a.size_flags_vertical = Control.SIZE_SHRINK_END
			ends.add_child(a)
	p.box.add_child(ends)
	p.add_rule()
	if fri.is_empty():                                   # T-513: with a freight route the km are on its climate row
		p.add_line(Tr.t("market.distance"), "%s km" % inf["km"])
	p.add_line(Tr.t("market.deadline"), String(inf["deadline"]))
	p.add_line(Tr.t("market.weight"), "%s t" % inf["weight"], KitPalette.STAMP if bool(inf["heavy"]) else KitPalette.INK)
	if float(inf.get("fatigue", 1.0)) < 0.999:          # T-434: o mesmo trecho de novo hoje paga menos
		p.add_line(Tr.t("eco.fatigue"), "%d%%" % roundi(float(inf["fatigue"]) * 100.0), KitPalette.STAMP)
	var total: Label = p.add_total(Tr.t("market.value"), Tr.yen(int(inf["reward"])))
	total.name = "Value"
	return p


## T-513: [crest of the scenery][route name][steel plate: music icon + duration (music + 2 s)][play key: 10 s preview] and
## under it [sun/moon] time/climate · traffic · km. Two short rows in the place of the old crest row (the sheet still fits
## 960x540 without scrolling: tests/test_freight_t334.gd).
static func _route_block(inf: Dictionary, on_listen: Callable, listening: bool) -> VBoxContainer:
	var fri: Dictionary = inf["froute"]
	var v := VBoxContainer.new()
	v.name = "FreightRoute"
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 1)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 5)
	v.add_child(top)
	var crest: Control = KamonIcon.make(String(inf["kamon"]), 18.0, KitPalette.INK)
	crest.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(crest)
	var nm: Label = KitPalette.label(String(fri["name"]), KitPalette.text(true), 15, KitPalette.INK)   # Barlow: has ō/ū
	nm.name = "RouteName"
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nm.clip_text = true
	nm.custom_minimum_size = Vector2(40, 0)
	top.add_child(LabelFit.attach(nm, 11))
	var plate: StagePlate = StagePlate.make(inf.get("froute_def") as StageDef, false)   # music icon + m:ss (music + 2 s)
	plate.name = "DurationPlate"
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plate.duration_label.add_theme_font_override("font", KitPalette.mono())             # panel digits of the kit
	plate.duration_label.add_theme_font_size_override("font_size", 13)
	top.add_child(plate)
	var key: Button = GarageKeys.key("", "pause" if listening else "play", listening, 19.0, 12, false)
	key.name = "Listen"
	key.custom_minimum_size.x = 30.0
	key.disabled = not bool(fri["music"]) or not on_listen.is_valid()
	key.tooltip_text = Tr.t("market.stop_listen" if listening else "market.listen_tip")
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:   # thin key: as tall as the plate (sheet fits)
		var sb: StyleBox = key.get_theme_stylebox(st)
		if sb != null:
			var thin: StyleBox = sb.duplicate()
			thin.content_margin_top = 2.0
			thin.content_margin_bottom = 2.0
			key.add_theme_stylebox_override(st, thin)
	if on_listen.is_valid():
		key.pressed.connect(on_listen)
	top.add_child(key)
	var low := HBoxContainer.new()
	low.mouse_filter = Control.MOUSE_FILTER_IGNORE
	low.add_theme_constant_override("separation", 5)
	v.add_child(low)
	var night: bool = String(fri["climate_id"]).begins_with("night")
	var ic := TextureRect.new()
	ic.texture = UiKit.icon("moon" if night else "sun")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(13, 13)
	ic.modulate = FreightKit.INK_DIM
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	low.add_child(ic)
	var cl: Label = KitPalette.label("%s · %s · %s km" % [fri["climate"], fri["traffic"], inf["km"]], KitPalette.text(), 12, FreightKit.INK_DIM)
	cl.name = "Climate"
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cl.clip_text = true
	cl.custom_minimum_size = Vector2(30, 0)
	low.add_child(LabelFit.attach(cl, 9))
	return v


## A new sheet on the counter: quick fade in, then the stamp hits ("Reduzir efeitos": the stamp only appears).
static func _enter(holder: PopHolder, paper: PaperSlip) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var reduced: bool = KitPalette.reduced_fx()
	holder.set_k(0.0)
	var tw: Tween = holder.create_tween()
	tw.tween_method(holder.set_k, 0.0, 1.0, 0.12 if reduced else 0.16)
	for st in paper.find_children("Stamp", "Hanko", true, false):
		var hk: Hanko = st as Hanko
		hk.set_stamp(0.0)
		tw.tween_method(func(v: float) -> void:
			if is_instance_valid(hk):
				hk.set_stamp(v), 0.0, 1.0, 0.12 if reduced else 0.32)

