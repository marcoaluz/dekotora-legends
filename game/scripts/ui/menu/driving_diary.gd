class_name DrivingDiary
extends PanelContainer
## T-300: "Diário de direção", a small side screen of the main menu: the driver's summary (money, fame,
## stretches won) and the records of each route (best time, best position, status), read from the profile
## (`routes_done`); nothing new is saved. Also holds NOVA CARREIRA (with the confirmation of the main menu).

signal back_pressed
signal new_career_pressed

var first_button: Button


## Rows of the records table: [route name, best time, best position, status] (pure, tests).
static func rows(gs: Node) -> Array:
	var out: Array = []
	var done: Dictionary = gs.profile.get("routes_done", {})
	for r in FreightMarket.all_routes():
		var rec: Dictionary = done.get(String(r.id), {})
		# T-328: m:ss,cc like the result screen (it used to round to whole seconds) and no impossible debug times
		var t: String = RaceRecord.shown(rec, String(r.id), Tr.t("diary.none"))
		var pos: String = Tr.t("diary.position", [int(rec["best_position"])]) if rec.has("best_position") else Tr.t("diary.none")
		var st: String = "diary.status_won" if gs.route_won(String(r.id)) else ("diary.status_open" if gs.route_unlocked(r) else "diary.status_locked")
		out.append([Tr.t("route." + String(r.id)), t, pos, Tr.t(st)])
	return out


func build(gs: Node) -> void:
	name = "DrivingDiary"
	theme = UiTheme.make()
	add_theme_stylebox_override("panel", UiTheme.box(Color(0.05, 0.06, 0.11, 0.92), Color(UiTheme.GOLD, 0.35), 1, 12, 18))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 60.0
	offset_top = 30.0
	offset_right = -60.0
	offset_bottom = -30.0
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	root.add_child(head)
	var k: TextureRect = UiKit._icon_rect("list", 28.0, UiTheme.GOLD)   # T-309: icon, no Japanese script
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(k)
	head.add_child(UiKit.heading(Tr.t("menu.diary").to_upper(), 28))
	var routes: Array = FreightMarket.all_routes()
	var won: int = 0
	for r in routes:
		if gs.route_won(String(r.id)):
			won += 1
	var sum: Label = UiTheme.label(Tr.t("diary.summary", [won, routes.size(), int(gs.fame()), Tr.yen(int(gs.money()))]), 16, UiTheme.TEXT_DIM)
	sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(sum)
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	for key in ["diary.route", "diary.best_time", "diary.best_pos", "diary.status"]:
		grid.add_child(UiTheme.label(Tr.t(key).to_upper(), 13, UiTheme.GOLD))
	for row in rows(gs):
		for i in 4:
			var l: Label = UiTheme.label(String(row[i]), 16, UiTheme.TEXT if i == 0 else UiTheme.TEXT_DIM)
			if i == 0:
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(l)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	root.add_child(foot)
	var back: Button = UiKit.back_button()
	back.pressed.connect(func() -> void: back_pressed.emit())
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	var nc: Button = UiTheme.button(Tr.t("menu.new_career"), Vector2(220, 44))
	nc.pressed.connect(func() -> void: new_career_pressed.emit())
	foot.add_child(nc)
	first_button = back
