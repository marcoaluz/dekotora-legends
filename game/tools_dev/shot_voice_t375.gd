extends Control
## T-375: print of the voice block with a line playing (caption japonês · romaji · português). Not headless:
##   godot --path game res://tools_dev/shot_voice_t375.tscn -- --out=ABS.png [--rival=rival_coast]


func _ready() -> void:
	var out: String = ""
	var rid: String = "rival_coast"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--rival="):
			rid = a.substr(8)
	get_window().size = Vector2i(1280, 720)
	var host := Control.new()
	host.theme = load("res://scripts/creator/rival_editor.gd").dense_theme()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(host)
	var bg := ColorRect.new()
	bg.color = UiTheme.NIGHT
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 20
	box.offset_top = 20
	box.offset_right = -20
	host.add_child(box)
	RivalVoiceView.lines_open = true
	RivalVoiceView.build(box, host, RivalCatalog.find(rid))
	(box.find_child("VoiceListen", true, false) as Button).pressed.emit()
	for i in 20:
		await get_tree().process_frame
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(out)
	print("SHOT_T375 ", out)
	get_tree().quit()
