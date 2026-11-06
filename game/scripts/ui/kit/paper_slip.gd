class_name PaperSlip
extends PanelContainer
## T-328 kit: printed paper (freight receipt, workshop tag, freight sheet): cream sheet with perforated edges
## (KitStyle.PAPER) and lines printed in panel numbers (Share Tech Mono, dark ink). Build it with add_title / add_line
## / add_rule / add_total; every printed row goes into `rows` so a ceremony can "print" them one by one
## (`set_row_k(i, k)`). Text is never cut: labels shrink (LabelFit) before they would overflow.

const INK_DIM := Color("#6b6658")

var rows: Array[Control] = []
var box: VBoxContainer
var style: KitStyle


static func make(tint: Color = KitPalette.PAPER) -> PaperSlip:
	var p := PaperSlip.new()
	p.style.tint = tint
	return p


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style = KitStyle.make(KitStyle.Kind.PAPER, KitPalette.PAPER)
	add_theme_stylebox_override("panel", style)
	box = VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 1)
	add_child(box)


## Header printed in capitals, centred (e.g. RECIBO DE FRETE) with an optional small line under it.
func add_title(txt: String, sub: String = "") -> Label:
	var t: Label = KitPalette.label(txt.to_upper(), KitPalette.display(), 15, KitPalette.INK)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	if sub != "":
		var s: Label = KitPalette.label(sub, KitPalette.mono(), 10, INK_DIM)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.custom_minimum_size = Vector2(20, 0)
		box.add_child(LabelFit.attach(s, 8))
	return t


## One printed line: label on the left, value on the right (both in the receipt font).
func add_line(left: String, right: String, right_col: Color = KitPalette.INK, px: int = 13) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = KitPalette.label(left, KitPalette.mono(), px, KitPalette.INK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size = Vector2(20, 0)
	h.add_child(LabelFit.attach(l, 9))
	var r: Label = KitPalette.label(right, KitPalette.mono(), px, right_col)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(r)
	box.add_child(h)
	rows.append(h)
	return h


## Dashed rule (like a till receipt).
func add_rule() -> Label:
	var l: Label = KitPalette.label("", KitPalette.mono(), 10, INK_DIM)
	l.clip_text = true
	l.custom_minimum_size = Vector2(20, 0)
	l.text = "- ".repeat(40)
	box.add_child(l)
	return l


## Total line: caption on the left, the big value in the panel-number font on the right. Returns the value Label.
func add_total(caption: String, value: String, value_col: Color = KitPalette.INK) -> Label:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c: Label = KitPalette.label(caption.to_upper(), KitPalette.display(), 13, KitPalette.INK)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.custom_minimum_size = Vector2(20, 0)
	h.add_child(LabelFit.attach(c, 9))
	var v: Label = KitPalette.label(value, KitPalette.mono(), 24, value_col)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(v)
	box.add_child(h)
	rows.append(h)
	return v


## Row `i` printed: 0 = not yet (invisible, keeps its space) .. 1 = printed.
func set_row_k(i: int, k: float) -> void:
	if i >= 0 and i < rows.size():
		rows[i].modulate.a = clampf(k, 0.0, 1.0)
