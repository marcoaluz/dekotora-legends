class_name RivalListView
extends RefCounted
## T-314 (editor only): the RIVAIS list. One row per rival (position, portrait, name, personality = voice archetype,
## CHEFE badge, campaign chapter/stage, semaforo of the 2 levels (T-375): red = vazio, yellow = incompleto, green = pronto) and
## the free spaces after them (20 at the start, up to 30). Click = choose (the sheet opens on the right).

const DOT := {"empty": Color("#d1303f"), "incomplete": Color("#f5cc5a"), "ready": Color("#3fb26f")}
const ROW_H: float = 40.0


static func build(box: VBoxContainer, ed: Node) -> void:
	var all: Array[String] = RivalCatalog.ids()
	var ids: Array[String] = RivalSession.ordered(all)
	var head: Label = GarageStyle.caption(Tr.t("creator.list_head", [all.size(), maxi(RivalSession.spaces, all.size()),
		RivalCatalog.MAX_RIVALS]), GarageStyle.DIM, 11)
	box.add_child(head)
	for id in ids:
		box.add_child(_row(RivalCatalog.find(id), ed))
	if RivalSession.search.strip_edges() == "":
		var free: int = maxi(RivalSession.spaces, all.size()) - all.size()
		var used: Dictionary = {}
		for rv in RivalCatalog.all():
			used[rv.slot] = true
		var k: int = 1
		for i in free:
			while used.has(k):
				k += 1
			box.add_child(_free_row(k, ed))
			k += 1


static func _row(rv: RivalDef, ed: Node) -> Button:
	var id: String = String(rv.id)
	var b := Button.new()
	b.name = "Row_" + id
	b.toggle_mode = true
	b.button_pressed = id == RivalSession.current_id
	b.custom_minimum_size = Vector2(0, ROW_H)
	b.focus_mode = Control.FOCUS_ALL
	var on: bool = b.button_pressed
	b.add_theme_stylebox_override("normal", GarageStyle.box(GarageStyle.PANEL2 if on else Color(GarageStyle.PANEL, 0.9),
		GarageStyle.PINK if on else GarageStyle.EDGE, 2 if on else 1, 6, 4))
	b.add_theme_stylebox_override("hover", GarageStyle.box(GarageStyle.PANEL2, GarageStyle.CYAN, 1, 6, 4))
	b.add_theme_stylebox_override("pressed", GarageStyle.box(GarageStyle.PANEL2, GarageStyle.PINK, 2, 6, 4))
	b.pressed.connect(func() -> void: ed.select(id))
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 6
	h.offset_right = -6
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var num: Label = UiKit.heading("%02d" % rv.slot if rv.slot > 0 else "--", 14, GarageStyle.DIM)
	num.custom_minimum_size = Vector2(20, 0)
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(num)
	h.add_child(portrait(rv, Vector2(26, 32)))
	var txt := VBoxContainer.new()
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.add_theme_constant_override("separation", 0)
	h.add_child(txt)
	var name: Label = UiKit.heading(RivalDef.shown_name(rv), 14, GarageStyle.TEXT)
	name.clip_text = true
	txt.add_child(name)
	var sub: Label = GarageStyle.caption("%s · %s" % [personality(rv), campaign_text(id)], GarageStyle.DIM, 10)
	sub.clip_text = true
	txt.add_child(sub)
	if rv.boss:
		var tag: Label = UiKit.heading(Tr.t("creator.boss_tag", [maxi(rv.boss_rank, 1)]), 11, GarageStyle.GOLD)
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(tag)
	var lights := HBoxContainer.new()
	lights.add_theme_constant_override("separation", 3)
	h.add_child(lights)
	var sts: Array[String] = RivalValidator.statuses(id)
	for n in sts.size():
		lights.add_child(dot(sts[n], n + 1))
	for c in h.find_children("*", "Control", true, false):
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func _free_row(slot: int, _ed: Node) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Free_%02d" % slot
	p.custom_minimum_size = Vector2(0, ROW_H - 10)
	p.add_theme_stylebox_override("panel", GarageStyle.box(Color(GarageStyle.BG, 0.6), GarageStyle.EDGE, 1, 6, 4))
	var l: Label = GarageStyle.caption("%02d   %s" % [slot, Tr.t("creator.free_space")], Color(GarageStyle.DIM, 0.6), 11)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


## Semaforo of one level: a coloured disc + "N1".
static func dot(status: String, n: int) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "Dot%d" % n
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.tooltip_text = Tr.t("creator.status." + status)
	var t := TextureRect.new()
	t.texture = UiTheme._disc(10, DOT.get(status, Color.GRAY), Color(0, 0, 0, 0.6))
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.custom_minimum_size = Vector2(14, 12)
	v.add_child(t)
	var l: Label = GarageStyle.caption("N%d" % n, GarageStyle.DIM, 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	v.set_meta("status", status)
	return v


## Small portrait: the imported picture, the 3D figure portrait, else the drawn driver with the truck colour.
static func portrait(rv: RivalDef, size: Vector2) -> Control:
	var c := Control.new()
	c.custom_minimum_size = size
	c.clip_contents = true
	var path: String = RivalFigure.portrait_path(rv.figure)
	if rv.portrait != "":
		path = rv.portrait
	var tex: Texture2D = image_texture(path)
	var layers: Array = [tex] if tex != null else [image_texture(RivalPortrait.BUST_BASE), image_texture(RivalPortrait.BUST_SHIRT)]
	var light := TextureRect.new()                      # T-393: portraits have no background now: studio light behind
	light.texture = PortraitBack.light_texture(PortraitBack.Look.LACQUER)
	light.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	light.stretch_mode = TextureRect.STRETCH_SCALE
	c.add_child(light)
	for i in layers.size():
		var t := TextureRect.new()
		t.texture = layers[i]
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		if tex == null and i == 1:
			t.modulate = rv.paint
		c.add_child(t)
	return c


## Texture of an image path: the imported one, or the PNG/JPG read straight from disk (a portrait imported by the
## editor before Godot imported it).
static func image_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	var abs: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs):
		var img := Image.load_from_file(abs)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


## Personality = archetype of the voice ("" = drawn at random per race).
static func personality(rv: RivalDef) -> String:
	if rv.voice == "":
		return Tr.t("creator.voice_random")
	var vd: VoiceDef = VoiceBank.voice(rv.voice)                 # T-375: player, boss and rival voices
	var arch: String = vd.archetype if vd != null else ""
	var key: String = "creator.arch." + arch
	return Tr.t(key) if arch != "" and Tr.t(key) != key else rv.voice


## "Cap. 1 · Etapa 4" (all the stages where he races), or the planned stage, or "fora da Campanha".
static func campaign_text(id: String) -> String:
	var st: Array = RivalReport.stages_of(id)
	if st.is_empty():
		var rv: RivalDef = RivalCatalog.find(id)
		return Tr.t("creator.planned", [rv.planned_stage]) if rv != null and rv.planned_stage != "" else Tr.t("creator.no_campaign")
	var parts: PackedStringArray = []
	for s in st:
		parts.append(Tr.t("creator.stage_short", [int(s["chapter"]), int(s["number"])]))
	return ", ".join(parts)
