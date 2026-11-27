class_name FreightRouteCard
extends RefCounted
## T-518: one FREIGHT ROUTE of the market (the player chooses the route freely; FreightMarket). Same kit language as the
## cargo labels (FreightKit): a paper ticket pinned with two brass tacks on the steel plate, lamp on the steel when
## chosen (the chosen card is pulled out of the row, never colour only):
##   [sun/moon/rain icon] [route name / time-climate · traffic · km] [red stamp FEITA xN + best time] [m:ss plate] [play]
## Routes of a stretch still locked by Fame are dark glass (not a choice), but the play key works (a taste of the music).
## Only how it looks: the routes, the plays and the contracts come from FreightRouteDef / FreightPlays / GameState.

const INK_DIM := PaperSlip.INK_DIM


## The row of route `fr`: [lamp][pad > card]. Metas: "froute" (id), "slip" (the card, tappable when not locked),
## "lamp", "pad", "style", "listen" (the play key), "locked", "played".
static func make(gs: Node, fr: FreightRouteDef, locked: bool, listening: bool, on_listen: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Route_" + String(fr.id)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	var lamp: StatusLed = GarageKit.lamp(FreightKit.LAMP_ON, 3.6)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lamp.set_on(0.0)
	row.add_child(lamp)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(pad)
	var p := PanelContainer.new()
	p.name = "RouteCard"
	var s: GarageKitStyle
	if locked:
		s = GarageKit.glass_box(KitPalette.NAVY)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		var slip := FreightKit.SlipStyle.new()
		slip.kind = KitStyle.Kind.PAPER
		slip.tint = KitPalette.PAPER
		slip.seed_i = int(String(fr.id).substr(1)) * 7
		s = slip
	p.add_theme_stylebox_override("panel", s.pad(13, 8, 9, 6))
	pad.add_child(p)
	var ink: Color = Color(KitPalette.TEXT_DIM, 0.9) if locked else KitPalette.INK
	var dim: Color = Color(KitPalette.TEXT_DIM, 0.7) if locked else INK_DIM
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	h.add_child(_sky_badge(fr, locked))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var nm: Label = KitPalette.label(Tr.t(fr.name_key), KitPalette.text(true), 16, ink)   # Barlow: has ō/ū
	nm.name = "RouteName"
	nm.clip_text = true
	nm.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(nm, 11))
	var info: Dictionary = line_info(fr)
	var sub: Label = KitPalette.label("%s · %s · %s km" % [info["climate"], info["traffic"], info["km"]], KitPalette.text(), 11, dim)
	sub.name = "Climate"
	sub.clip_text = true
	sub.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(sub, 9))
	var n: int = FreightPlays.count(gs.profile, String(fr.id))
	if n > 0:
		h.add_child(_seal(gs, fr, n, locked))
	var plate: StagePlate = StagePlate.make(fr, false)       # music icon + m:ss (music + 2 s)
	plate.name = "DurationPlate"
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plate.duration_label.add_theme_font_override("font", KitPalette.mono())
	plate.duration_label.add_theme_font_size_override("font_size", 13)
	h.add_child(plate)
	var key: Button = listen_key(listening, fr.has_music() and on_listen.is_valid())
	if on_listen.is_valid():
		key.pressed.connect(on_listen)
	h.add_child(key)
	row.set_meta("froute", String(fr.id))
	row.set_meta("slip", p)
	row.set_meta("lamp", lamp)
	row.set_meta("pad", pad)
	row.set_meta("style", s)
	row.set_meta("listen", key)
	row.set_meta("locked", locked)
	row.set_meta("played", n)
	mark(row, false)
	return row


## The drawn sun/moon/rain icon on a small round night-blue badge: the icon is drawn for a dark ground (the moon is cut
## by the night colour), so on the paper it gets its own piece of sky.
static func _sky_badge(fr: FreightRouteDef, locked: bool) -> PanelContainer:
	var badge := PanelContainer.new()
	badge.name = "Sky"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#0b1222")                         # = the colour WeatherIcon cuts the crescent with
	sb.set_corner_radius_all(16)
	sb.border_color = Color(KitPalette.GOLD, 0.55)
	sb.set_border_width_all(1)
	sb.set_content_margin_all(3)
	badge.add_theme_stylebox_override("panel", sb)
	var wi: WeatherIcon = WeatherIcon.of_climate(fr.climate_id(), 24.0)
	wi.modulate = Color(1, 1, 1, 0.55) if locked else Color.WHITE
	badge.add_child(wi)
	return badge


## Time/climate, traffic and km of a route, already translated.
static func line_info(fr: FreightRouteDef) -> Dictionary:
	var m: float = fr.calibrated_length_m if fr.calibrated_length_m > 0.0 else fr.race_route().length_m()
	return {"climate": Tr.t(RaceClimate.key(fr.climate_id())), "traffic": Tr.t("froute.traffic.%d" % fr.traffic_level()),
		"km": ("%.1f" % (m / 1000.0)).replace(".", ",")}


## The red ink stamp FEITA xN and, if there is a delivery on today's track, the best time under it.
static func _seal(gs: Node, fr: FreightRouteDef, n: int, locked: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Played"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 0)
	var hk: Hanko = FreightKit.stamp(Tr.t("market.route_done", [n]), 84.0, String(fr.id).length() + n, locked)
	hk.name = "DoneStamp"
	hk.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(hk)
	var t: float = FreightPlays.best(gs.profile, fr)
	if t >= 0.0:
		var b: Label = KitPalette.label(Tr.t("campaign.best_n", [StageDef.mmss(t)]), KitPalette.mono(), 10, INK_DIM)
		b.name = "Best"
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(b)
	return box


## The thin play/pause key (as tall as the m:ss plate).
static func listen_key(listening: bool, enabled: bool) -> Button:
	var key: Button = GarageKeys.key("", "pause" if listening else "play", listening, 19.0, 12, false)
	key.name = "Listen"
	key.custom_minimum_size.x = 30.0
	key.disabled = not enabled
	key.tooltip_text = Tr.t("market.stop_listen" if listening else "market.listen_tip")
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_thin(key)
	return key


## Play key look after the preview started/stopped (same key, new icon and lamp).
static func set_listening(row: Control, listening: bool) -> void:
	var key: Button = row.get_meta("listen") as Button
	if key == null or not is_instance_valid(key):
		return
	key.icon = UiKit.icon("pause" if listening else "play")
	key.tooltip_text = Tr.t("market.stop_listen" if listening else "market.listen_tip")
	GarageKeys.style(key, listening)
	_thin(key)


static func _thin(key: Button) -> void:
	for st in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var sb: StyleBox = key.get_theme_stylebox(st)
		if sb != null:
			var thin: StyleBox = sb.duplicate()
			thin.content_margin_top = 2.0
			thin.content_margin_bottom = 2.0
			key.add_theme_stylebox_override(st, thin)


## Chosen look: lamp lit, the card pulled out of the row and catching more light.
static func mark(row: Control, on: bool) -> void:
	(row.get_meta("lamp") as StatusLed).set_on(1.0 if on else 0.0)
	var pad: MarginContainer = row.get_meta("pad")
	pad.add_theme_constant_override("margin_left", int(FreightKit.SLIP_SHIFT) if on else 0)
	pad.add_theme_constant_override("margin_right", 0 if on else int(FreightKit.SLIP_SHIFT))
	if not bool(row.get_meta("locked", false)):
		var s: GarageKitStyle = row.get_meta("style")
		s.tint = KitPalette.PAPER.lightened(0.05) if on else KitPalette.PAPER.darkened(0.05)
	row.set_meta("kit_on", on)
