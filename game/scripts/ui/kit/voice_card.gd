class_name VoiceCard
extends Button
## T-484: one voice in the VoicePicker. A card of the kit (dark glass, like the part cards of the garage): a speaker
## with sound waves, the voice name ("Voz 3" until Marco approves the names) and a ▶ key on the right that plays a
## sample line. Tapping the card (anywhere but ▶) chooses the voice.
##  - Chosen: gold ring, lighter glass, gold title and the lamp "SUA VOZ" (never colour only).
##  - Playing: the waves of the speaker light up one after the other in LED amber for the length of the sample;
##    "Reduzir efeitos da interface" = all lit, no movement. Nothing redraws when idle.
##  - The subtitle of the sample shows INSIDE the card that played it (LED amber line under the name; the card grows):
##    it is always where the finger is, even deep in a scrolled list (garage). One card shows it at a time.
## Never shows the voice id: the caller gives the texts.

signal listen_pressed(vid: String)

const MIN_W: float = 170.0
const H: float = 60.0
const PAD_L: float = 9.0
const PAD_R: float = 6.0

var voice_id: String = ""
var on: bool = false
var wave: VoiceWave
var title: Label
var number_tag: Label                         # "Voz 3" under the approved name ("" until then)
var chosen_tag: Control                       # lamp + "SUA VOZ"
var play_key: Button
var line: Label                               # subtitle of the sample (hidden until ▶)
var row: HBoxContainer
var _px: int = 14


static func make(vid: String, title_txt: String, sub_txt: String, chosen: bool, px: int = 14) -> VoiceCard:
	var c := VoiceCard.new()
	c.voice_id = vid
	c.name = "VoiceCard_%d_%s" % [PlayerVoiceCatalog.number_of(vid), PlayerVoiceCatalog.gender_of(vid)]
	c._build(title_txt, sub_txt, px)
	c.set_on(chosen)
	return c


func _build(title_txt: String, sub_txt: String, px: int) -> void:
	custom_minimum_size = Vector2(MIN_W, H)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_ALL
	tooltip_text = ""
	pressed.connect(func() -> void: AudioBus.play_ui("ui_select"))
	_px = px
	var body := VBoxContainer.new()
	body.name = "Body"
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = PAD_L
	body.offset_right = -PAD_R
	body.offset_top = 5
	body.offset_bottom = -5
	body.add_theme_constant_override("separation", 2)
	add_child(body)
	row = HBoxContainer.new()
	row.name = "Row"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size.y = H - 10.0
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	line = KitPalette.label("", KitPalette.text(), maxi(px - 1, 12), KitPalette.LED_AMBER)
	line.name = "Line"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.visible = false
	body.add_child(line)
	resized.connect(_fit_height)
	row.minimum_size_changed.connect(_fit_height)
	wave = VoiceWave.new()
	wave.name = "Wave"
	wave.custom_minimum_size = Vector2(30, 30)
	wave.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(wave)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	row.add_child(col)
	title = KitPalette.label(title_txt, KitPalette.display(), px + 3, KitPalette.TEXT)
	title.name = "Title"
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.custom_minimum_size.x = 30
	col.add_child(title)
	LabelFit.attach(title, maxi(px - 3, 11), true, 2)   # a long approved name shrinks / breaks, never "..."
	number_tag = KitPalette.label(sub_txt, KitPalette.mono(), maxi(px - 3, 10), KitPalette.TEXT_DIM)
	number_tag.name = "Number"
	number_tag.visible = sub_txt != ""
	col.add_child(number_tag)
	var tag := HBoxContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(tag)
	GarageKit.lamp_text(tag, Tr.t("voice.pick.chosen"), KitPalette.LED_GREEN, maxi(px - 3, 10), KitPalette.LED_GREEN)
	chosen_tag = tag
	play_key = GarageKeys.key("", "play", false, 44.0, px, false)
	play_key.name = "Listen"
	play_key.custom_minimum_size = Vector2(46, 44)
	play_key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play_key.add_theme_constant_override("icon_max_width", 16)
	play_key.tooltip_text = Tr.t("voice.pick.listen_tip")
	play_key.pressed.connect(func() -> void: listen_pressed.emit(voice_id))
	row.add_child(play_key)


func set_on(chosen: bool) -> void:
	on = chosen
	var s: GarageKitStyle = GarageKit.glass_box(KitPalette.NAVY.lightened(0.07) if chosen else KitPalette.NAVY)
	if chosen:
		s.ring = KitPalette.GOLD
	s.pad(6, 4, 6, 4)
	var hover: GarageKitStyle = GarageKit.glass_box(KitPalette.NAVY.lightened(0.12 if chosen else 0.05))
	if chosen:
		hover.ring = KitPalette.GOLD_LIGHT
	hover.pad(6, 4, 6, 4)
	for st in ["normal", "disabled"]:
		add_theme_stylebox_override(st, s)
	for st in ["hover", "pressed", "hover_pressed"]:
		add_theme_stylebox_override(st, hover)
	var ring := StyleBoxFlat.new()                       # keyboard/controller focus: thin cyan ring (kit rule)
	ring.draw_center = false
	ring.border_color = GarageKit.FOCUS
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	add_theme_stylebox_override("focus", ring)
	if title != null:
		title.add_theme_color_override("font_color", KitPalette.GOLD if chosen else KitPalette.TEXT)
	if chosen_tag != null:
		chosen_tag.visible = chosen
	if wave != null:
		wave.chosen = chosen
		wave.queue_redraw()


## Shows (or hides with "") the subtitle of the sample under the name; the card grows to fit it.
func show_line(txt: String) -> void:
	if line == null:
		return
	line.text = txt
	line.visible = txt != ""
	_fit_height()


func _fit_height() -> void:
	if line == null:
		return
	var want: float = maxf(H, row.get_combined_minimum_size().y + 10.0) if row != null else H
	if line.visible:
		var w: float = maxf((size.x if size.x > 0.0 else MIN_W) - PAD_L - PAD_R, 60.0)
		var f: Font = line.get_theme_font("font")
		var fs: int = line.get_theme_font_size("font_size")
		var tall: float = f.get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
		want += ceilf(tall) + 4.0
	if absf(custom_minimum_size.y - want) > 0.5:
		custom_minimum_size.y = want


## The sample is playing for `secs` seconds (0 = stop).
func set_playing(secs: float) -> void:
	if wave != null:
		wave.play_for(secs)


func is_playing() -> bool:
	return wave != null and wave.playing()
