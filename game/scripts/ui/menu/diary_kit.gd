class_name DiaryKit
extends RefCounted
## T-335: the pieces of the DIÁRIO DE DIREÇÃO in the UI kit of the T-328 (docs/DIRECAO_UI.md), same language as the
## garage (T-333) and the freight market (T-334) (GarageKit / GarageKitBars / FreightKit are reused, not copied):
## the records are a LOGBOOK PAGE (cream ruled paper bound in a lacquer spine, a red margin line, column captions
## printed at the top) lying on the steel plate. Each stretch is one entry written on two ruled lines: the crest of
## the scenery in the margin, the name and a small printed line (scenery · km · rival), the best time and the best
## position in panel digits, and the status as an ink stamp VENCIDO (red) / ABERTO (dark ink) or, when Fame is still
## missing, the printed lock + BLOQUEADO + the Fame it asks for in red ink. Empty ruled lines fill the rest of the page.
## Only how things look: the texts and the rules come from DrivingDiary.rows / GameState untouched.

const LINE: float = 26.0                        # pitch of the ruled lines (an entry takes 2 lines)
const SPINE: float = 20.0                       # lacquer spine (the cover of the logbook) at the left of the page
const MARGIN_X: float = 58.0                    # red margin line (the crest of the entry sits left of it)
const PAD_L: float = 28.0
const PAD_R: float = 14.0
const COL_TIME: float = 104.0
const COL_POS: float = 86.0
const COL_STATUS: float = 124.0
const INK_DIM := PaperSlip.INK_DIM
const RULE := Color(0.54, 0.58, 0.66, 0.42)     # KitPalette.STEEL, faint: the printed lines of the logbook
const MARGIN_INK := Color(0.78, 0.13, 0.18, 0.5) # KitPalette.STAMP, faint: the margin line


## Logbook paper: straight edges (a notebook page, not a till receipt), shadow, faint fibres, the lacquer spine of the
## cover on the left with gold stitches and the double red margin line. The ruled lines belong to the rows (they scroll).
class PageStyle extends GarageKitStyle:
	func _draw(ci: RID, rect: Rect2) -> void:
		if rect.size.x < 30.0 or rect.size.y < 30.0:
			return
		var poly: PackedVector2Array = KitStyle._chamfer_poly(rect, 2.0)
		RenderingServer.canvas_item_add_polygon(ci, KitStyle._chamfer_poly(Rect2(rect.position + Vector2(2, 4), rect.size), 2.0), PackedColorArray([Color(0, 0, 0, 0.42)]))
		KitStyle._vgrad(ci, poly, tint, tint.darkened(0.1), rect)
		var y: float = rect.position.y + 7.0
		var i: int = 0
		while y < rect.end.y - 5.0:                       # paper fibres (very faint)
			RenderingServer.canvas_item_add_line(ci, Vector2(rect.position.x + 4.0, y), Vector2(rect.end.x - 4.0, y), Color(0.35, 0.28, 0.15, 0.025 + 0.03 * KitStyle._h(i, seed_i)), 1.0)
			y += 3.0 + 2.0 * KitStyle._h(i + 3, seed_i)
			i += 1
		KitStyle._bevel(ci, poly, Color(1, 1, 1, 0.5), Color(0, 0, 0, 0.25), 1.0)
		for dx in [0.0, 3.0]:                             # double red margin line
			var x: float = rect.position.x + MARGIN_X + dx
			RenderingServer.canvas_item_add_line(ci, Vector2(x, rect.position.y + 2.0), Vector2(x, rect.end.y - 2.0), MARGIN_INK, 1.0)
		var sp := Rect2(rect.position, Vector2(SPINE, rect.size.y))   # lacquer spine of the logbook (the cover)
		var spoly: PackedVector2Array = KitStyle._chamfer_poly(sp, 2.0)
		KitStyle._vgrad(ci, spoly, KitPalette.LACQUER.lightened(0.18), KitPalette.LACQUER.darkened(0.2), sp)
		RenderingServer.canvas_item_add_line(ci, Vector2(sp.position.x + 3.0, sp.position.y + 3.0), Vector2(sp.position.x + 3.0, sp.end.y - 3.0), Color(KitPalette.WOOD_LIGHT, 0.5), 1.0)
		var sy: float = sp.position.y + 6.0
		while sy < sp.end.y - 8.0:                        # gold stitches down the spine
			RenderingServer.canvas_item_add_line(ci, Vector2(sp.end.x - 6.0, sy), Vector2(sp.end.x - 6.0, sy + 5.0), Color(KitPalette.GOLD, 0.8), 1.4)
			sy += 9.0
		RenderingServer.canvas_item_add_rect(ci, Rect2(Vector2(sp.end.x, sp.position.y), Vector2(3.0, sp.size.y)), Color(0, 0, 0, 0.18))


## The page: [captions] [touch scroll: entries + empty ruled lines]. Metas: "scroll", "list", "rows", "stamps".
static func page(entries: Array[Dictionary]) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "LogPage"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s := PageStyle.new()
	s.kind = KitStyle.Kind.PAPER
	s.tint = KitPalette.PAPER
	s.seed_i = 7
	p.add_theme_stylebox_override("panel", s.pad(0, 8, 0, 6))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	v.add_child(captions())
	var scroll := TouchScroll.new()                    # drag on the page scrolls (T-165/T-177)
	scroll.name = "LogScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "LogList"
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	scroll.add_child(list)
	var rows: Array[Control] = []
	var stamps: Array[Hanko] = []
	for e in entries:
		var row: HBoxContainer = entry(e)
		list.add_child(row)
		rows.append(row)
		var hk: Hanko = row.find_child("Stamp", true, false) as Hanko
		if hk != null:
			stamps.append(hk)
	var blank := Control.new()                         # the empty ruled lines of the rest of the page
	blank.name = "BlankLines"
	blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blank.size_flags_vertical = Control.SIZE_EXPAND_FILL
	blank.custom_minimum_size = Vector2(0, LINE)
	blank.draw.connect(func() -> void:
		var y: float = LINE - 0.5
		while y < blank.size.y:
			blank.draw_line(Vector2(SPINE + 4.0, y), Vector2(blank.size.x, y), RULE, 1.0)
			y += LINE)
	list.add_child(blank)
	p.set_meta("scroll", scroll)
	p.set_meta("list", list)
	p.set_meta("rows", rows)
	p.set_meta("stamps", stamps)
	return p


## A row on the ruled page: left padding + the crest cell, the content, right padding; the ruled line under it.
static func _ruled(h: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size = Vector2(0, h)
	row.add_theme_constant_override("separation", 8)
	row.draw.connect(func() -> void:
		row.draw_line(Vector2(SPINE + 4.0, row.size.y - 0.5), Vector2(row.size.x, row.size.y - 0.5), RULE, 1.0))
	var pad := Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.custom_minimum_size = Vector2(PAD_L - 8.0, 0)
	row.add_child(pad)
	return row


static func _cell(row: HBoxContainer, c: Control, w: float) -> void:
	c.custom_minimum_size.x = maxf(c.custom_minimum_size.x, w)
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_child(c)


static func _end(row: HBoxContainer) -> void:
	var pad := Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.custom_minimum_size = Vector2(PAD_R - 8.0, 0)
	row.add_child(pad)


## The column captions printed at the top of the page (TRECHO, MELHOR TEMPO, MELHOR POSIÇÃO, SITUAÇÃO).
static func captions() -> HBoxContainer:
	var row: HBoxContainer = _ruled(LINE)
	row.name = "Captions"
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cell(row, gap, MARGIN_X - PAD_L - 4.0)
	var keys: Array = [["diary.route", 0.0], ["diary.best_time", COL_TIME], ["diary.best_pos", COL_POS], ["diary.status", COL_STATUS]]
	for k in keys:
		var l: Label = FreightKit.display(Tr.t(String(k[0])).to_upper(), 12, INK_DIM)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if float(k[1]) == 0.0 else HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(20, 0)
		LabelFit.attach(l, 9)
		if float(k[1]) == 0.0:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(l)
		else:
			_cell(row, l, float(k[1]))
	_end(row)
	return row


## One stretch written on two ruled lines. `e` = DrivingDiary.entries() item. Metas: "entry" (the dictionary).
static func entry(e: Dictionary) -> HBoxContainer:
	var row: HBoxContainer = _ruled(LINE * 2.0)
	row.name = "Entry"
	row.set_meta("entry", e)
	var ink: Color = INK_DIM if String(e["status"]) == "locked" else KitPalette.INK
	var crest: KamonIcon = KamonIcon.make(String(e["kamon"]), 22.0, Color(ink, 0.85))
	crest.name = "Crest"
	_cell(row, crest, MARGIN_X - PAD_L - 4.0)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 1)
	row.add_child(v)
	var nm: Label = FreightKit.display(String(e["name"]), 18, ink)
	nm.name = "RouteName"
	nm.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(nm, 12))
	var sub: Label = KitPalette.label(String(e["sub"]), KitPalette.text(), 12, INK_DIM)   # rival names have ō/ū (no mono)
	sub.name = "RouteSub"
	sub.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(sub, 9))
	for k in [["time", COL_TIME, "BestTime"], ["pos", COL_POS, "BestPos"]]:
		var t: Label = KitPalette.label(String(e[k[0]]), KitPalette.mono(), 19, ink)
		t.name = String(k[2])
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_cell(row, t, float(k[1]))
	var cell := CenterContainer.new()
	cell.name = "Status"
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cell(row, cell, COL_STATUS)
	cell.add_child(status(e))
	_end(row)
	return row


## The status of an entry: VENCIDO = red ink stamp; ABERTO = dark ink stamp; locked = printed lock + BLOQUEADO + Fame.
static func status(e: Dictionary) -> Control:
	var st: String = String(e["status"])
	if st == "won" or st == "open":
		var hk: Hanko = Hanko.make(PackedStringArray([String(e["status_text"]).to_upper()]), 86.0, Hanko.Shape.RECT,
				KitPalette.STAMP if st == "won" else Color(KitPalette.INK, 0.72))
		hk.name = "Stamp" if st == "won" else "OpenStamp"
		hk.turn_deg = -6.0 if st == "won" else 3.0
		hk.seed_i = String(e["id"]).length() + (0 if st == "won" else 5)
		return hk
	var h := HBoxContainer.new()
	h.name = "Locked"
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	var ic := TextureRect.new()
	ic.texture = UiKit.icon("lock")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(16, 16)
	ic.modulate = KitPalette.STAMP
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", -2)
	h.add_child(v)
	var cap: Label = FreightKit.display(Tr.t("diary.stamp_locked"), 13, KitPalette.STAMP, true)
	cap.name = "LockedCaption"
	v.add_child(cap)
	var fame: Label = KitPalette.label(Tr.t("market.locked", [int(e["fame_required"])]), KitPalette.mono(), 13, KitPalette.STAMP)
	fame.name = "FameNeeded"
	v.add_child(fame)
	return h


## Entrance of the page (cause and effect, ~1 s, after the plate slid in): the entries are written one by one, then
## each VENCIDO stamp hits the page with a light taiko. "Reduzir efeitos": they only appear in order (no hit). Returns
## the tweens (the screen finishes them on the first touch/key: the entrance can be skipped). Not without a window.
static func intro(page_: PanelContainer) -> Array[Tween]:
	var out: Array[Tween] = []
	if DisplayServer.get_name() == "headless" or not page_.is_inside_tree():
		return out
	var reduced: bool = KitPalette.reduced_fx()
	var rows: Array[Control] = page_.get_meta("rows")
	for i in rows.size():
		var r: Control = rows[i]
		r.modulate.a = 0.0
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "modulate:a", 1.0, 0.12 if reduced else 0.16).set_delay(0.32 + 0.09 * float(i))
		out.append(tw)
	var stamps: Array[Hanko] = page_.get_meta("stamps")
	for i in stamps.size():
		var hk: Hanko = stamps[i]
		hk.set_stamp(0.0)
		var tw: Tween = hk.create_tween()
		tw.tween_interval(0.5 + 0.09 * float(rows.size()) + 0.14 * float(i))
		if not reduced:
			tw.tween_callback(func() -> void: AudioBus.play_sfx("vs_taiko_hit", -9.0, 1.3))
		tw.tween_method(hk.set_stamp, 0.0, 1.0, 0.12 if reduced else 0.3)
		out.append(tw)
	return out
