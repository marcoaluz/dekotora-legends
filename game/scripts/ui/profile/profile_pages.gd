class_name ProfilePages
extends RefCounted
## T-485: content of the Profile tabs FOTO, NOME and VOZ (the CARREIRA tab is ProfileCareer). Kit pieces only: groups
## = brass tag over glass (OptionsKit.group), avatars = AvatarBadge inside a key-sized button (chosen = gold ring +
## green lamp), the one neon of the screen = TROCAR NOME, VOZ = the T-484 VoicePicker as it is.

const GALLERY_PX: float = 74.0


# ---------------------------------------------------------------- FOTO

static func photo(s: ProfileScreen, box: VBoxContainer) -> void:
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("profile.photo.gallery"))
	OptionsKit.hint(g, Tr.t("profile.photo.hint"))
	var cur: String = ProfileInfo.avatar(s.gs.profile)
	var photo_on: bool = ProfileInfo.use_photo(s.gs.profile) and AvatarPhoto.exists()
	var buttons: Dictionary = {}
	for gender in ["m", "f"]:
		g.add_child(KitPalette.label(Tr.t("profile.photo.row_" + gender).to_upper(), KitPalette.display(), 12, KitPalette.TEXT_DIM))
		var flow := HFlowContainer.new()
		flow.name = "Gallery_" + gender
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		g.add_child(flow)
		for id in AvatarCatalog.ids_of(gender):
			var b: Button = _avatar_button(AvatarDraw.of_id(id), id == cur and not photo_on)
			b.name = "Avatar_" + id
			b.pressed.connect(func() -> void:
				s.gs.set_avatar(id)
				_mark(buttons, id)
				s.refresh_identity())
			flow.add_child(b)
			buttons[id] = b
	var d: VBoxContainer = OptionsKit.group(box, Tr.t("profile.photo.device"))
	var row := HBoxContainer.new()
	row.name = "DeviceRow"
	row.add_theme_constant_override("separation", 10)
	d.add_child(row)
	var msg: Label = null
	if AvatarPhoto.exists():
		var tex: Texture2D = AvatarPhoto.texture()
		if tex != null:
			var av: Dictionary = {"id": "photo", "tex": tex, "region": Rect2(Vector2.ZERO, Vector2(tex.get_size())), "photo": true}
			var pb: Button = _avatar_button(av, photo_on)
			pb.name = "Avatar_photo"
			pb.tooltip_text = Tr.t("profile.photo.mine")
			pb.pressed.connect(func() -> void:
				s.gs.set_avatar_photo(true)
				_mark(buttons, "photo")
				s.refresh_identity())
			row.add_child(pb)
			buttons["photo"] = pb
	var keys := VBoxContainer.new()
	keys.add_theme_constant_override("separation", 6)
	keys.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(keys)
	var pick_txt: String = Tr.t("profile.photo.pick_phone" if OS.has_feature("mobile") else "profile.photo.pick_pc")
	var pick: Button = GarageKeys.key(pick_txt, "folder-open", false, OptionsKit.ROW_H, 15, false)
	pick.name = "PickPhoto"
	pick.custom_minimum_size.x = 260
	keys.add_child(pick)
	var rm: Button = GarageKeys.key(Tr.t("profile.photo.remove"), "trash", false, OptionsKit.ROW_H, 15, false)
	rm.name = "RemovePhoto"
	rm.custom_minimum_size.x = 260
	rm.visible = AvatarPhoto.exists()
	keys.add_child(rm)
	OptionsKit.hint(d, Tr.t("profile.photo.device_hint"))
	msg = OptionsKit.message(d)
	pick.pressed.connect(func() -> void:
		ProfileActions.pick_photo(Tr.t("profile.photo.picker_title"), func(r: Dictionary) -> void:
			if not is_instance_valid(s):
				return
			if bool(r.get("ok", false)):
				s.gs.set_avatar_photo(true)
				s.refresh_identity()
				s.show_tab("photo")                                   # rebuild with the new photo chosen
				_say(s, Tr.t("profile.photo.saved"))
			elif String(r.get("error", "")) != "cancel" and is_instance_valid(msg):
				msg.text = Tr.t("profile.photo.err." + String(r.get("error", "unreadable")))))
	rm.pressed.connect(func() -> void:
		AvatarPhoto.remove()
		s.gs.set_avatar_photo(false)
		s.refresh_identity()
		s.show_tab("photo")
		_say(s, Tr.t("profile.photo.removed")))


## After a rebuild the old message label is gone: write in the new one.
static func _say(s: ProfileScreen, txt: String) -> void:
	var m: Node = s.find_child("Message", true, false)
	if m is Label:
		(m as Label).text = txt


static func _avatar_button(av: Dictionary, on: bool) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(GALLERY_PX, GALLERY_PX)
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	var badge: AvatarBadge = AvatarBadge.make(av, GALLERY_PX)
	badge.name = "Badge"
	badge.chosen = on
	b.add_child(badge)
	badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.focus_entered.connect(func() -> void: badge.focused = true)
	b.focus_exited.connect(func() -> void: badge.focused = false)
	b.set_meta("badge", badge)
	return b


static func _mark(buttons: Dictionary, id: String) -> void:
	for k in buttons:
		var bd: AvatarBadge = (buttons[k] as Button).get_meta("badge")
		bd.chosen = k == id


# ---------------------------------------------------------------- NOME

static func name_page(s: ProfileScreen, box: VBoxContainer) -> void:
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("profile.name.group"))
	var now: Label = OptionsKit.hint(g, Tr.t("profile.name.now", [s._player_name()]))
	now.name = "NameNow"
	var edit := LineEdit.new()
	edit.name = "NameEdit"
	edit.text = String(s.settings.get("player_name")) if s.settings != null else ""
	edit.max_length = NameRules.MAX_LEN
	edit.placeholder_text = Tr.t("onboard.name_placeholder")
	edit.custom_minimum_size = Vector2(260, OptionsKit.ROW_H)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.add_theme_font_override("font", KitPalette.mono())
	edit.add_theme_font_size_override("font_size", 18)
	g.add_child(edit)
	OptionsKit.hint(g, Tr.t("profile.name.rules"))
	var cost_l: Label = GarageKit.lamp_text(g, cost_text(s.gs.profile), _cost_lamp(s.gs.profile), 13)
	cost_l.name = "CostText"
	var msg: Label = OptionsKit.message(g)
	var go: NeonButton = NeonButton.make(Tr.t("profile.name.button"), Vector2(240, 48))
	go.name = "Rename"
	go.size_flags_horizontal = Control.SIZE_SHRINK_END
	box.add_child(go)
	var apply := func() -> void:
		var r: Dictionary = ProfileActions.rename(s.gs, edit.text, s.settings, s.account)
		if bool(r["ok"]):
			msg.text = Tr.t("profile.name.done", [s._player_name()])
			now.text = Tr.t("profile.name.now", [s._player_name()])
			cost_l.text = cost_text(s.gs.profile)
			s.refresh_identity()
		else:
			msg.text = why_text(String(r["why"]))
	go.pressed.connect(apply)
	edit.text_submitted.connect(func(_t: String) -> void: apply.call())


## Line under the field: first free / free / priced (only with the switch on and a price).
static func cost_text(profile: Dictionary) -> String:
	var c: int = NameChange.cost(profile)
	if c > 0:
		return Tr.t("profile.name.cost", [c])
	return Tr.t("profile.name.free_first" if ProfileInfo.renames(profile) == 0 else "profile.name.free")


static func _cost_lamp(profile: Dictionary) -> Color:
	return KitPalette.LED_AMBER if NameChange.cost(profile) > 0 else KitPalette.LED_GREEN


static func why_text(why: String) -> String:
	if why in ["same", "no_coins"]:
		return Tr.t("profile.name.why." + why)
	return Tr.t("account.name_why." + why)


# ---------------------------------------------------------------- VOZ

static func voice(s: ProfileScreen, box: VBoxContainer) -> void:
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("profile.voice.group"))
	OptionsKit.hint(g, Tr.t("profile.voice.hint"))
	var p: VoicePicker = VoicePicker.make(s.gs, 14)        # T-484 component, unchanged
	g.add_child(p)
	p.apply_debug_args()
