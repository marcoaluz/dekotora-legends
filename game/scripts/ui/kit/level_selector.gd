class_name LevelSelector
extends HBoxContainer
## T-336 kit: a choice that is a LEVEL (graphics quality Baixa..Ultra, boss difficulty Fácil..Difícil) as a row of big
## LED blocks of the dashboard: every block up to the chosen one is lit, the chosen one also has the gold bar under
## its name (never colour only). Each block is a Button (touch, mouse, keyboard and controller: left/right moves,
## Enter/A chooses); choosing emits `chosen(i)`. `colours` = colour of each lit block (default amber).

signal chosen(i: int)

const H: float = 40.0

var selected: int = 0
var colours: Array[Color] = []
var cells: Array[Button] = []


static func make(names: Array, sel: int, cols: Array[Color] = []) -> LevelSelector:
	var l := LevelSelector.new()
	l.colours = cols
	l.selected = clampi(sel, 0, maxi(names.size() - 1, 0))
	for i in names.size():
		var c := Cell.new()
		c.owner_sel = l
		c.index = i
		c.text = String(names[i]).to_upper()
		c.name = "Level%d" % i
		c.pressed.connect(func() -> void: l.choose(i))
		l.add_child(c)
		l.cells.append(c)
	return l


func _init() -> void:
	add_theme_constant_override("separation", 3)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Choose block `i` (the same as pressing it): relights the row and emits `chosen` when it changed.
func choose(i: int) -> void:
	if i == selected or i < 0 or i >= cells.size():
		return
	selected = i
	for c in cells:
		c.queue_redraw()
	chosen.emit(i)


func colour_of(i: int) -> Color:
	return colours[i] if i < colours.size() else KitPalette.LED_AMBER


## One LED block. The Button text stays (tests, accessibility) but is drawn by `_draw` (dark on a lit block).
class Cell extends Button:
	var owner_sel: LevelSelector
	var index: int = 0

	func _init() -> void:
		focus_mode = Control.FOCUS_ALL
		custom_minimum_size = Vector2(40, LevelSelector.H)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		clip_text = true
		add_theme_font_override("font", KitPalette.display())
		add_theme_font_size_override("font_size", 14)
		for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color",
				"font_disabled_color"]:
			add_theme_color_override(c, Color(0, 0, 0, 0))
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		pressed.connect(func() -> void:
			if DisplayServer.get_name() != "headless":   # (no sound left playing when the tests quit)
				AudioBus.play_ui("ui_select"))

	func lit() -> bool:
		return owner_sel != null and index <= owner_sel.selected

	## A dark glass block with a LED lens along its top (lit up to the chosen level) and the name printed under it.
	## LEDs only as light (DIRECAO_UI section 3): the block itself stays dark glass.
	func _draw() -> void:
		var r := Rect2(Vector2(0, 1), size - Vector2(0, 6))
		var on: bool = lit()
		var col: Color = owner_sel.colour_of(index) if owner_sel != null else KitPalette.LED_AMBER
		var chosen_one: bool = owner_sel != null and index == owner_sel.selected
		draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(0, 0, 0, 0.55))          # seat of the block
		draw_rect(r, Color(0.03, 0.045, 0.08) if not is_hovered() else Color(0.06, 0.08, 0.13))
		draw_line(r.position + Vector2(1, 0.5), Vector2(r.end.x - 1, r.position.y + 0.5), Color(1, 1, 1, 0.1), 1.0)
		var lens := Rect2(r.position + Vector2(5, 4), Vector2(r.size.x - 10, 6))
		if on:
			draw_rect(lens.grow(2.0), Color(col, 0.16 if not chosen_one else 0.28))       # halo
			draw_rect(lens, col if chosen_one else col.darkened(0.25))
			draw_rect(Rect2(lens.position, Vector2(lens.size.x, 1.5)), Color(1, 1, 1, 0.45))
		else:
			draw_rect(lens, Color(col.darkened(0.8), 0.95))
		var f: Font = get_theme_font("font")
		var w: float = r.size.x - 8.0
		var px: int = LabelFit.size_for(text, f, 14, 9, w)
		var ink: Color = KitPalette.GOLD if chosen_one else (KitPalette.TEXT if on else KitPalette.TEXT_DIM)
		var mid_y: float = (lens.end.y + r.end.y) * 0.5
		var base_y: float = mid_y + (f.get_ascent(px) - f.get_descent(px)) * 0.5
		draw_string(f, Vector2(r.position.x + 4.0, base_y), text, HORIZONTAL_ALIGNMENT_CENTER, w, px, ink)
		if chosen_one:                                # the gold bar under the chosen level (not colour only)
			draw_rect(Rect2(Vector2(r.position.x + 4.0, r.end.y + 1.5), Vector2(r.size.x - 8.0, 3.0)), KitPalette.GOLD)
		if has_focus():
			draw_rect(r.grow(1.5), GarageKit.FOCUS, false, 2.0)
