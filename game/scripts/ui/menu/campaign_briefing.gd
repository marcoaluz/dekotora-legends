class_name CampaignBriefing
extends PanelContainer
## T-301: CAMPANHA (全国制覇) screen between the menu banner and the race: the next stretch of the campaign and its
## rival with his "photo" (RivalPortrait: the Rival1 portrait for the boss, the drawn driver for the others), the
## record of the stretch and CORRER. T-304: the boss's face always on the left (plate of the menu) and the ROAD MAP of
## the campaign in the middle (RoadMap: stretches won / current / open / locked, the player's pin, the boss's mark). When the rival refuses (Fame / Destaque too low) his line shows and the button
## opens the freight market instead; with every stretch won it shows the region's boss and opens the market.

signal back_pressed
signal race_pressed
signal market_pressed

var route: RouteDef
var rival: RivalDef
var refused: bool = false
var locked: bool = false                # T-304: the next stretch still needs more Fame (route.fame_required)
var all_done: bool = false
var main_button: Button
var boss: RivalDef
var road_map: RoadMap


## Rival shown for `route` (or the boss of the region when everything is won): RivalDef or null.
static func rival_for(route_def: RouteDef) -> RivalDef:
	var id: String = String(route_def.rival_id) if route_def != null else ""
	if id == "":
		for r in FreightMarket.all_routes():
			var rid: String = String(r.rival_id)
			if rid != "" and ResourceLoader.exists("res://data/rivals/%s.tres" % rid):
				var rv: RivalDef = load("res://data/rivals/%s.tres" % rid) as RivalDef
				if rv.boss:
					return rv
		return null
	return load("res://data/rivals/%s.tres" % id) as RivalDef if ResourceLoader.exists("res://data/rivals/%s.tres" % id) else null


func build(gs: Node, next_route: RouteDef) -> void:
	name = "CampaignBriefing"
	route = next_route
	all_done = route == null
	rival = rival_for(route)
	boss = rival_for(null)
	theme = UiTheme.make()
	add_theme_stylebox_override("panel", UiTheme.box(Color(0.05, 0.06, 0.11, 0.92), Color(UiTheme.GOLD, 0.35), 1, 12, 18))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 30.0
	offset_top = 22.0
	offset_right = -30.0
	offset_bottom = -22.0
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	root.add_child(head)
	var k := Label.new()
	k.text = "全国制覇"
	k.add_theme_font_override("font", MenuBanner.kanji_font())
	k.add_theme_font_size_override("font_size", 28)
	k.add_theme_color_override("font_color", UiTheme.GOLD)
	head.add_child(k)
	head.add_child(UiKit.heading(Tr.t("menu.campaign"), 28))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	if boss != null:                                    # T-304: the boss's face, always well visible
		body.add_child(RivalPortrait.make(boss, Tr.t("briefing.boss"), 150.0))
	road_map = RoadMap.new()
	road_map.name = "RoadMap"
	road_map.setup(gs, route)
	road_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	road_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(road_map)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(230, 0)
	info.add_theme_constant_override("separation", 6)
	body.add_child(info)
	var won: int = 0
	for s in road_map.stretches:
		if s["state"] == "won":
			won += 1
	info.add_child(UiTheme.label(Tr.t("menu.radio_campaign", [won, road_map.stretches.size()]), 13, UiTheme.GOLD))
	if rival != null and rival != boss and not all_done:   # rival of this stretch (not the boss): small plate
		info.add_child(RivalPortrait.make(rival, Tr.t("briefing.rival"), 0.0, true))
	if all_done:
		var ad: Label = UiKit.heading(Tr.t("menu.all_done"), 16, UiTheme.GOOD)
		ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(ad)
	else:
		info.add_child(UiTheme.label(Tr.t("briefing.next").to_upper(), 12, UiTheme.GOLD))
		var rt: Label = UiKit.heading(Tr.t("route." + String(route.id)), 20)
		rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(rt)
		info.add_child(UiTheme.label(Tr.t("scenery." + String(route.scenery)), 14, UiTheme.TEXT_DIM))
		var rec: Dictionary = (gs.profile.get("routes_done", {}) as Dictionary).get(String(route.id), {})
		if rec.has("best_time"):
			info.add_child(UiTheme.label(Tr.t("briefing.record", [ResultText.clock(float(rec["best_time"]))]), 14, UiTheme.CYAN))
		locked = not gs.route_unlocked(route)
		if locked:
			var ll: Label = UiTheme.label(Tr.t("briefing.locked", [route.fame_required, int(gs.fame())]), 14, UiTheme.WARN)
			ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(ll)
		var refusal: Dictionary = gs.rival_refusal(String(route.id))
		refused = not locked and not bool(refusal.get("ok", true))
		if rival != null and rival.taunt_key != "" and not refused and not locked:
			var tl: Label = UiTheme.label("“%s”" % Tr.t(rival.taunt_key), 14, UiTheme.TEXT)
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(tl)
		if refused:
			var rl: Label = UiTheme.label("%s: “%s”" % [String(refusal["name"]), String(refusal["line"])], 14, UiTheme.WARN)
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(rl)
			info.add_child(UiTheme.label(Tr.t("briefing.needs", [int(refusal["min_fame"]), int(refusal["min_destaque"])]), 13, UiTheme.TEXT_DIM))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	root.add_child(foot)
	var back: Button = UiKit.back_button()
	back.pressed.connect(func() -> void: back_pressed.emit())
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	if all_done or refused or locked:
		main_button = UiKit.primary_button(Tr.t("menu.freight"), "package", Vector2(220, 46))
		main_button.pressed.connect(func() -> void: market_pressed.emit())
	else:
		main_button = UiKit.primary_button(Tr.t("briefing.race"), "flag", Vector2(220, 46))
		main_button.pressed.connect(func() -> void: race_pressed.emit())
	foot.add_child(main_button)
