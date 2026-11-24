class_name PhotoMode
extends CanvasLayer
## T-496: VIP photo mode of the garage (key FOTO in the bottom bar, only with the `vip` switch). The garage interface
## hides; the player turns / zooms the truck with the same drag and pinch as always and takes the picture (PhotoCapture:
## 4K-class, no interface, no mark). Then the card (PhotoCard) shows with SALVAR (both PNGs in user://photos/) and
## COMPARTILHAR (the system's own "save as": gallery, Drive...). Without the VIP the key opens the VIP screen pointing at
## the photo benefit; when the VIP ends the key does the same (6.2: photo mode is lost).

signal closed

const LAYER: int = 60

var scr: Node                              # the garage screen (stage, gs, _ui)
var photo: Image
var card: Image
var ui: Dictionary = {}                    # aim (shooting keys), review (card keys), preview, shoot, msg, back
var _hidden: Array[CanvasLayer] = []
var _busy: bool = false


## The FOTO key: VIP = photo mode; otherwise the VIP screen on the photo benefit.
static func open_from_garage(garage: Node) -> PhotoMode:
	var gs: Node = garage.get("gs")
	if gs == null or not VipState.photo_mode(gs.profile):
		ShopEntry.open("vip", garage, "photo_mode")
		return null
	var m := PhotoMode.new()
	m.scr = garage
	garage.add_child(m)
	return m


func _ready() -> void:
	layer = LAYER
	name = "PhotoMode"
	_hide_garage(true)
	var st: Node = scr.get("stage")
	if st != null and st.has_method("frame_area"):
		st.call("frame_area", 0.0, 0.7)              # no side panels now: the truck in the middle of the screen
	_build()


func _exit_tree() -> void:
	_hide_garage(false)
	if is_instance_valid(scr) and scr.has_method("_frame_truck"):
		scr.call("_frame_truck")                       # back to the free area between the garage panels


## Hides (or shows back) the garage's interface layers (the 3D stage keeps drawing and turning).
func _hide_garage(on: bool) -> void:
	if on:
		for c in scr.get_children():
			if c is CanvasLayer and c != self and (c as CanvasLayer).visible:
				(c as CanvasLayer).visible = false
				_hidden.append(c as CanvasLayer)
	else:
		for c in _hidden:
			if is_instance_valid(c):
				c.visible = true
		_hidden.clear()


func close() -> void:
	closed.emit()
	queue_free()


func _build() -> void:
	var root := MarginContainer.new()
	root.name = "Root"
	root.theme = GarageKit.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for s in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + s, 18)
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)
	var tag: HBoxContainer = GarageKit.engraved(Tr.t("photo.title"), "camera", 14)
	tag.name = "Tag"
	col.add_child(tag)
	var hint: Label = KitPalette.label(Tr.t("photo.hint"), KitPalette.text(), 13, KitPalette.TEXT_DIM)
	hint.name = "Hint"
	col.add_child(hint)
	var mid := CenterContainer.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mid)
	var frame: PanelContainer = GarageKit.plate(4)
	frame.name = "Review"
	frame.visible = false
	mid.add_child(frame)
	var prev := TextureRect.new()
	prev.name = "Preview"
	prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prev.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.add_child(prev)
	var msg: Label = KitPalette.label("", KitPalette.text(), 13, KitPalette.LED_AMBER)
	msg.name = "Message"
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(msg)
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.add_theme_constant_override("separation", 8)
	col.add_child(foot)
	var back: Button = GarageKeys.key(Tr.t("photo.exit"), "chevron-left", false, 40.0, 15, false)
	back.name = "Back"
	back.custom_minimum_size.x = 110
	back.add_to_group(BackNav.GROUP)
	back.pressed.connect(_on_back)
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	var again: Button = GarageKeys.key(Tr.t("photo.again"), "camera", false, 40.0, 15, false)
	again.name = "Again"
	again.pressed.connect(func() -> void: _show_review(false))
	foot.add_child(again)
	var share: Button = GarageKeys.key(Tr.t("photo.share"), "folder-open", false, 40.0, 15, false)
	share.name = "Share"
	share.pressed.connect(_on_share)
	foot.add_child(share)
	var save: NeonButton = NeonButton.make(Tr.t("photo.save"), Vector2(200, 44))
	save.name = "Save"
	save.pressed.connect(_on_save)
	foot.add_child(save)
	var shoot: NeonButton = NeonButton.make(Tr.t("photo.shoot"), Vector2(220, 44))
	shoot.name = "Shoot"
	shoot.pressed.connect(take)
	foot.add_child(shoot)
	ui = {"root": root, "review": frame, "preview": prev, "msg": msg, "back": back, "again": again, "share": share,
		"save": save, "shoot": shoot, "hint": hint}
	_show_review(false)
	_focus_shoot.call_deferred()


func _focus_shoot() -> void:
	var b: Control = ui.get("shoot") as Control
	if b != null and is_instance_valid(b) and b.is_inside_tree() and b.visible:
		b.grab_focus()


## Aiming (keys: SAIR, TIRAR FOTO) or reviewing the card (SAIR, NOVA FOTO, COMPARTILHAR, SALVAR).
func _show_review(on: bool) -> void:
	(ui["review"] as Control).visible = on
	(ui["hint"] as Control).visible = not on
	(ui["shoot"] as Control).visible = not on
	for k in ["again", "share", "save"]:
		(ui[k] as Control).visible = on
	(ui["share"] as Control).visible = on and PhotoCapture.has_save_dialog()
	(ui["msg"] as Label).text = ""
	if on:
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var w: float = minf(vp.x * 0.62, maxf(vp.y - 190.0, 120.0) * 16.0 / 9.0)   # fits the width AND the height (20:9)
		(ui["preview"] as Control).custom_minimum_size = Vector2(w, w * 9.0 / 16.0)


## Takes the photo (interface hidden for the frame) and builds the card.
func take() -> void:
	if _busy:
		return
	_busy = true
	(ui["root"] as Control).visible = false
	var size: Vector2i = PhotoCapture.photo_size(Vector2(DisplayServer.window_get_size()))
	photo = await PhotoCapture.shoot(scr.get("stage"), size)
	var pn: String = String(Settings.player_name) if Settings != null else ""
	card = await PhotoCard.render(self, photo, PhotoCard.info(scr.get("gs"), pn))
	(ui["root"] as Control).visible = true
	_busy = false
	if card != null:
		(ui["preview"] as TextureRect).texture = ImageTexture.create_from_image(card)
	_show_review(true)
	AudioBus.play_ui("ui_buy")
	if photo == null:
		(ui["msg"] as Label).text = Tr.t("photo.no_render")


func _on_save() -> void:
	var r: Dictionary = PhotoCapture.save(photo, card, TimeProvider.now())
	var where: String = ProjectSettings.globalize_path(PhotoCapture.DIR)
	(ui["msg"] as Label).text = Tr.t("photo.saved", [where]) if String(r["card"]) != "" or String(r["photo"]) != "" \
			else Tr.t("photo.save_failed")


func _on_share() -> void:
	var img: Image = card if card != null else photo
	PhotoCapture.export_dialog(img, PhotoCapture.stem(TimeProvider.now()) + "_cartao.png", Tr.t("photo.share_title"),
		func(ok: bool) -> void:
			if is_instance_valid(self) and is_inside_tree():
				(ui["msg"] as Label).text = Tr.t("photo.shared" if ok else "photo.share_cancel"))


func _on_back() -> void:
	if (ui["review"] as Control).visible:
		_show_review(false)
		return
	close()
