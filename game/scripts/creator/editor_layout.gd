class_name EditorLayout
extends RefCounted
## T-508 (editor only): layout helpers so the Creator screens fit any window (960x540 base, 16:9 monitors, 20:9 phones,
## 21:9). Rows that may not fit go into flows (they wrap to a 2nd line instead of pushing the screen off the window).

## Top bar: icon + title on the left; the buttons go into the flow `tools(bar)`, aligned to the right, wrapping.
static func toolbar(icon_name: String, title: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Toolbar"
	h.add_theme_constant_override("separation", 6)
	var ic: Control = UiKit._icon_rect(icon_name, 16, UiTheme.PINK)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var t: Label = UiKit.heading(title, 17)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	var f: HFlowContainer = flow(4)
	f.name = "Tools"
	f.alignment = FlowContainer.ALIGNMENT_END
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(f)
	return h


static func tools(bar: HBoxContainer) -> HFlowContainer:
	return bar.get_node("Tools") as HFlowContainer


## A row that wraps when the window is narrow.
static func flow(sep: int = 6) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", sep)
	f.add_theme_constant_override("v_separation", 4)
	return f


## GarageStyle.chip_button trims its text (min width = icon only, so an icon key showed no text at all): the editor keys
## keep the whole text at a fixed size. The auto-shrink of GarageKeys.fit is dropped: with the text in the minimum width
## it shrank one step per resize down to the smallest size.
static func keep_text(b: Button) -> Button:
	b.clip_text = false
	b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	for c in b.resized.get_connections():
		b.resized.disconnect(c["callable"] as Callable)
	b.remove_meta("fit_on")
	return b


## A picker never widens the screen with its longest item (the voice names are long): the text is cut with "...".
static func slim(ob: OptionButton, min_w: float = 110.0) -> OptionButton:
	ob.fit_to_longest_item = false
	ob.clip_text = true
	ob.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ob.custom_minimum_size.x = maxf(ob.custom_minimum_size.x, min_w)
	return ob
