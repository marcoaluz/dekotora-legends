class_name StageCard
extends PanelContainer
## T-380: one stage in the stage select of the Campaign (dark glass inside the screen's plate, docs/DIRECAO_UI.md): number,
## boss portrait, stage name, truck level of the rival (1, 2 or "final"), drawn time/weather icon (drop + bolt when it rains),
## best time, and the DURATION (music + 5 s) on the small metal plate with the music icon. A locked stage is dimmed with a
## padlock and the reason ("Vença as fases 1 a 10"). Won / current stages can be picked (signal `picked`).

signal picked(stage_id: String)

const PORTRAIT_PX: int = 34

var stage_id: String = ""
var status: String = "locked"
var reason: String = ""
var selected: bool = false


static func make(gs: Node, s: CampaignStageDef, st: String, is_selected: bool) -> StageCard:
	var c := StageCard.new()
	c.name = "StageCard_%s" % s.id
	c.stage_id = String(s.id)
	c.status = st
	c.selected = is_selected
	var lr: Dictionary = CampaignProgress.lock_reason(gs.profile, int(gs.fame()), s, gs.campaign())
	c.reason = Tr.t(String(lr["key"]), lr["args"]) if String(lr["key"]) != "" else ""
	c.add_theme_stylebox_override("panel", _glass(st, is_selected))
	c.mouse_filter = Control.MOUSE_FILTER_STOP if st != "locked" else Control.MOUSE_FILTER_PASS
	c.focus_mode = Control.FOCUS_ALL if st != "locked" else Control.FOCUS_NONE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(h)
	var num: Label = UiKit.heading("%02d" % s.number, 16, UiTheme.GOLD if st != "locked" else UiTheme.TEXT_DIM)
	num.custom_minimum_size = Vector2(24, 0)
	num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(num)
	var pic := TextureRect.new()
	pic.name = "Portrait"
	pic.custom_minimum_size = Vector2(PORTRAIT_PX, PORTRAIT_PX)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture = face_crop(face_of(s))
	var back: PortraitBack = PortraitBack.make(pic, PortraitBack.Look.LACQUER)   # T-393: portrait without background
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.modulate = Color(1, 1, 1, 0.45) if st == "locked" else Color.WHITE
	h.add_child(back)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var col: Color = {"won": UiTheme.GOOD, "current": UiTheme.TEXT, "fame": UiTheme.WARN}.get(st, UiTheme.TEXT_DIM)
	var nm: Label = UiTheme.label(Tr.t("camp.%s.name" % s.id), 13, col)
	nm.name = "Name"
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(nm)
	var sub: Label = UiTheme.label(_sub_text(gs, s, st, c.reason), 11, UiTheme.WARN if st == "locked" else UiTheme.TEXT_DIM)
	sub.name = "Sub"
	sub.clip_text = true
	sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(sub)
	if st == "locked":
		h.add_child(UiKit._icon_rect("lock", 16.0, UiTheme.TEXT_DIM))
	h.add_child(WeatherIcon.of_climate(s.climate_id(), 24.0))
	var sd: StageDef = s.stage_def()
	if StageDef.ACTIVE_IN_RACE and sd != null and sd.has_music():
		var plate: StagePlate = StagePlate.make(sd, false)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(plate)
	c.gui_input.connect(func(ev: InputEvent) -> void:
		if c.status == "locked":
			return
		var tap: bool = ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if tap and TouchScroll.of(c) != null and TouchScroll.of(c).scrolling():
			return
		if tap or ev.is_action_pressed("ui_accept"):
			c.picked.emit(c.stage_id)
			c.accept_event())
	return c


## Second line: level of the boss's truck · best time (or the lock reason).
static func _sub_text(gs: Node, s: CampaignStageDef, st: String, why: String) -> String:
	if st == "locked" and why != "":
		return why
	var lv: String = s.rival_level_label()
	var parts: PackedStringArray = []
	if lv == "final":
		parts.append(Tr.t("campaign.level_final_short"))
	elif lv != "":
		parts.append(Tr.t("campaign.level_short", [lv]))
	var rec: Dictionary = CampaignProgress.stats(gs.profile, String(s.id))
	if RaceRecord.best_time(rec, String(s.route_id)) >= 0.0:
		parts.append(Tr.t("campaign.best_n", [RaceRecord.shown(rec, String(s.route_id), "")]))
	elif st == "fame" and why != "":
		parts.append(why)
	return " · ".join(parts)


## Face of the stage's boss (the character's portrait, else the rival figure's), null if none.
static func face_of(s: CampaignStageDef) -> Texture2D:
	var sd: StageDef = s.stage_def()
	var path: String = CharacterRegistry.portrait_of(sd.character_id) if sd != null else ""
	if path == "":
		var rv: RivalDef = s.rival()
		path = RivalFigure.portrait_path(rv.figure) if rv != null and rv.figure != "" else ""
	return load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null


## T-393: the square of the FACE (the portraits are 4:5 busts; a centred square showed chin and chest at 34 px).
## Region in fractions of the picture: x 22%..78%, y 6%..50% of the height (head and neck of every character).
static func face_crop(t: Texture2D) -> Texture2D:
	if t == null:
		return null
	var at := AtlasTexture.new()
	at.atlas = t
	var w: float = float(t.get_width())
	var hh: float = float(t.get_height())
	var side: float = w * 0.56
	at.region = Rect2(w * 0.22, hh * 0.06, side, side)
	return at


static func _glass(st: String, sel: bool) -> StyleBox:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#0b1222") if st != "locked" else Color("#07080c")
	sb.bg_color.a = 0.92
	sb.border_color = Color("#f5cc5a") if sel else (Color("#3fe07a", 0.55) if st == "won" else Color("#8a93a8", 0.35))
	sb.set_border_width_all(2 if sel else 1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	return sb
