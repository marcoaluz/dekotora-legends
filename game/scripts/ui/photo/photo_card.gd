class_name PhotoCard
extends RefCounted
## T-496: the share card of the VIP photo mode: the photo filling a 1920x1080 card with a lacquer band at the bottom (the
## kit of UI: gold name, steel captions, panel numbers): driver name, truck (cab + box), Destaque and Fame, the VIP
## badge when shown, and the game's name. Built as Controls in an off-screen SubViewport and read back as an Image.

const SIZE := Vector2i(1920, 1080)
const BAND_H: float = 200.0


## What the card prints, from the game state: {name, truck, destaque, fame, vip}.
static func info(gs: Node, player_name: String) -> Dictionary:
	var p: Dictionary = gs.profile
	var body: String = String(p.get("body", "base"))
	var cab: String = String(TruckNode.FIXED_CAB.get(body, p.get("cab", "")))
	var truck: String = Tr.t("body." + body)
	if cab != "":
		truck = "%s · %s" % [Tr.t("cab." + cab), truck]
	return {"name": player_name, "truck": truck, "destaque": int(gs.destaque()), "fame": int(gs.fame()),
		"vip": VipState.badge_shown(p)}


## The card's Control tree (SIZE), over `tex` (the photo). Pure layout: tests build it without rendering.
static func layout(tex: Texture2D, inf: Dictionary) -> Control:
	var root := Control.new()
	root.name = "PhotoCard"
	root.size = Vector2(SIZE)
	var pic := TextureRect.new()
	pic.name = "Photo"
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(pic)
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var band := PanelContainer.new()
	band.name = "Band"
	band.add_theme_stylebox_override("panel", KitStyle.make(KitStyle.Kind.LACQUER, KitPalette.LACQUER))
	root.add_child(band)
	band.anchor_left = 0.0
	band.anchor_right = 1.0
	band.anchor_top = 1.0
	band.anchor_bottom = 1.0
	band.offset_top = -BAND_H
	var m := MarginContainer.new()
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 56)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 18)
	band.add_child(m)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 36)
	m.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(left)
	var nm: GoldText = GoldText.make(String(inf.get("name", "")), 72, GoldText.Metal.GOLD)
	nm.name = "Name"
	nm.clip_text = true
	left.add_child(nm)
	var tr: Label = KitPalette.label(String(inf.get("truck", "")).to_upper(), KitPalette.display(), 34, KitPalette.CHROME)
	tr.name = "Truck"
	tr.clip_text = true
	left.add_child(tr)
	var nums := VBoxContainer.new()
	nums.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(nums)
	for pair in [["garage.destaque", "destaque"], ["garage.fame", "fame"]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		h.add_child(KitPalette.label(Tr.t(String(pair[0])).to_upper(), KitPalette.display(), 28, KitPalette.TEXT_DIM))
		var v: Label = KitPalette.label(str(int(inf.get(String(pair[1]), 0))), KitPalette.mono(), 40, KitPalette.LED_AMBER)
		v.name = "Num_" + String(pair[1])
		h.add_child(v)
		nums.add_child(h)
	var brand := VBoxContainer.new()
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(brand)
	if bool(inf.get("vip", false)):
		var vb: Label = KitPalette.label("★ VIP", KitPalette.display(true), 40, KitPalette.GOLD)
		vb.name = "Vip"
		vb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		brand.add_child(vb)
	var game: Label = KitPalette.label(Tr.t("photo.card_game"), KitPalette.display(true), 30, KitPalette.CHROME)
	game.name = "Game"
	game.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	brand.add_child(game)
	return root


## Renders the card off-screen (child of `host` while it draws). null in headless.
static func render(host: Node, photo: Image, inf: Dictionary) -> Image:
	if photo == null:
		return null
	var sv := SubViewport.new()
	sv.name = "CardViewport"
	sv.size = SIZE
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	sv.add_child(layout(ImageTexture.create_from_image(photo), inf))
	host.add_child(sv)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = sv.get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	sv.queue_free()
	return img
