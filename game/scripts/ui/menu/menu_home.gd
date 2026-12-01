class_name MenuHome
extends Control
## T-300: the main menu screen over the living yard: the chrome logo, a column of painted banners (Campaign, Freight,
## Garage, Multiplayer, Quick race, T-494 Shop; T-311: the name alone, no icon), a row of three small banners (Settings, Driving
## diary, Quit) with a gold icon over the name (T-309: no Japanese script in the UI), the money / fame / code plates at the top right and the CB radio at the bottom
## right. Behind the column a folding-screen panel painted with seigaiha (navy), a kumo band (wine) and gold edges.
## Signals: `spotlight(id)` when a banner gets focus, `chosen(id)` after its confirm animation.

signal spotlight(id: String)
signal chosen(id: String)

## [id, i18n key, icon (assets/ui/icons; "" = no icon), T-313: short line after the name ("" = none)].
## T-311 (Marco): the big banners show only the name (no icon); T-313: Campanha / Fretes say what they are in text.
const MAIN_ITEMS: Array = [
	["campaign", "menu.campaign", "", "menu.campaign_sub"],
	["freight", "menu.freight", "", "menu.freight_sub"],
	["garage", "menu.garage", ""],
	["multiplayer", "menu.multiplayer", ""],
	["quick", "menu.race_quick", ""],
	["shop", "menu.shop", "", "menu.shop_sub"],       # T-494: the shop building of the yard (beta: "em breve")
]
const SIDE_ITEMS: Array = [
	["settings", "menu.settings", "settings"],
	["diary", "menu.diary_short", "list"],
	["quit", "menu.quit", "log-out"],
]
const COLUMN_W: float = 244.0


## T-571: the demo has no online room (no public server yet, and the traffic is not encrypted): the "multiplayer" banner
## is left out. Everything else about the demo is unchanged; the full game keeps MAIN_ITEMS as they are.
static func main_items() -> Array:
	if not GameEdition.is_demo():
		return MAIN_ITEMS
	return MAIN_ITEMS.filter(func(it: Array) -> bool: return String(it[0]) != "multiplayer")

var banners: Array[MenuBanner] = []
var logo: ChromeLogo
var plates: MenuPlates
var radio: MenuRadio
var profile_chip: MenuProfileChip           # T-485: the player's photo + name, opens the Profile


func build(gs: Node) -> void:
	name = "MenuHome"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop()
	var margin: MarginContainer = UiKit.screen_margin(26, 12)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 7)
	col.custom_minimum_size.x = COLUMN_W
	row.add_child(col)
	logo = ChromeLogo.new(0.47)
	col.add_child(logo)
	col.add_child(UiKit.spacer(true))
	var main := VBoxContainer.new()
	main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main.add_theme_constant_override("separation", 6)
	col.add_child(main)
	for it in main_items():
		main.add_child(_banner(it, false))
	col.add_child(UiKit.spacer(true))
	var side := HBoxContainer.new()
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_theme_constant_override("separation", 4)
	col.add_child(side)
	for it in SIDE_ITEMS:
		var b: MenuBanner = _banner(it, true)
		b.custom_minimum_size.x = 0.0
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side.add_child(b)
	row.add_child(UiKit.spacer())
	var right := VBoxContainer.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right)
	var top := HBoxContainer.new()
	top.name = "TopRow"
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.alignment = BoxContainer.ALIGNMENT_END
	top.add_theme_constant_override("separation", 6)
	right.add_child(top)
	profile_chip = MenuProfileChip.new()
	profile_chip.build(gs, _driver_name())
	profile_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	profile_chip.pressed.connect(func() -> void: chosen.emit("profile"))
	top.add_child(profile_chip)
	plates = MenuPlates.new()
	plates.build(gs)
	top.add_child(plates)
	right.add_child(UiKit.spacer(true))
	var rr := HBoxContainer.new()
	rr.alignment = BoxContainer.ALIGNMENT_END
	rr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(rr)
	radio = MenuRadio.new()
	radio.build(gs)
	rr.add_child(radio)
	_link_focus()


func _banner(it: Array, small: bool) -> MenuBanner:
	var id: String = String(it[0])
	var b := MenuBanner.new(id, Tr.t(String(it[1])), String(it[2]), MenuBannerLook.look_of(id), small)
	if it.size() > 3 and String(it[3]) != "":
		b.sub_text = Tr.t(String(it[3]))
	if id == "shop" and not ShopEntry.is_open("loja"):   # T-494: beta = no promise of gems / VIP, only "em breve"
		b.sub_text = Tr.t("menu.shop_sub_soon")
	b.spotlight.connect(func(bid: String) -> void: spotlight.emit(bid))
	b.confirmed.connect(func(bid: String) -> void: chosen.emit(bid))
	banners.append(b)
	return b


## Up/down through the column, down from the last main banner into the small row (and back), wrap around.
func _link_focus() -> void:
	var n_main: int = main_items().size()
	for i in banners.size():
		var b: MenuBanner = banners[i]
		if i < n_main:
			var up: MenuBanner = banners[i - 1] if i > 0 else banners[n_main]
			var down: MenuBanner = banners[i + 1] if i < n_main - 1 else banners[n_main]
			b.focus_neighbor_top = b.get_path_to(up)
			b.focus_neighbor_bottom = b.get_path_to(down)
			b.focus_previous = b.get_path_to(up)
			b.focus_next = b.get_path_to(down)
		else:
			var k: int = i - n_main
			var left: MenuBanner = banners[n_main + (k - 1 + SIDE_ITEMS.size()) % SIDE_ITEMS.size()]
			var right: MenuBanner = banners[n_main + (k + 1) % SIDE_ITEMS.size()]
			b.focus_neighbor_left = b.get_path_to(left)
			b.focus_neighbor_right = b.get_path_to(right)
			b.focus_neighbor_top = b.get_path_to(banners[n_main - 1])
			b.focus_neighbor_bottom = b.get_path_to(banners[0])
			b.focus_previous = b.get_path_to(left if k > 0 else banners[n_main - 1])
			b.focus_next = b.get_path_to(right if k < SIDE_ITEMS.size() - 1 else (profile_chip if profile_chip != null else banners[0]))
	if profile_chip != null:                     # T-485: Tab from the last small banner reaches the Profile, then wraps
		profile_chip.focus_next = profile_chip.get_path_to(banners[0])
		profile_chip.focus_previous = profile_chip.get_path_to(banners[banners.size() - 1])
		profile_chip.focus_neighbor_left = profile_chip.get_path_to(banners[0])
		profile_chip.focus_neighbor_bottom = profile_chip.get_path_to(banners[0])


## Static shader/font caches die with the menu (no "resources still in use" when the game closes).
func _exit_tree() -> void:
	JpPattern._shader = null
	MenuBannerLook._shader = null
	MenuBanner._kanji_font = null


## T-485: the driver name of the options (the chip under the photo).
static func _driver_name() -> String:
	var n: String = String(Settings.player_name).strip_edges()
	return n if n != "" else Tr.t("lobby.default_name")


func banner(id: String) -> MenuBanner:
	for b in banners:
		if b.id == id:
			return b
	return null


## First focus when the menu opens: no click and no camera move (the truck stays in the shop window).
func focus_first(id: String = "campaign") -> void:
	var b: MenuBanner = banner(id)
	if b == null:
		return
	b.quiet = true
	b.grab_focus()


## Folding-screen panel behind the column: seigaiha in navy fading to the right, a wine kumo band on top and an
## asanoha band at the bottom, with thin gold edges.
func _backdrop() -> void:
	var screen := Control.new()
	screen.name = "ByobuPanel"
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.anchor_bottom = 1.0
	screen.offset_right = COLUMN_W + 120.0
	add_child(screen)
	var waves: ColorRect = JpPattern.rect(JpPattern.Kind.SEIGAIHA, Color(0.02, 0.035, 0.09, 0.9), Color(0.09, 0.13, 0.27, 1.0), UiTheme.GOLD, 30.0, 0.15)
	waves.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	(waves.material as ShaderMaterial).set_shader_parameter("fade_right", 0.55)
	(waves.material as ShaderMaterial).set_shader_parameter("drift", Vector2(4.0, 0.0))
	screen.add_child(waves)
	var top: ColorRect = JpPattern.rect(JpPattern.Kind.KUMO, Color(0.24, 0.04, 0.09, 0.92), Color(0.55, 0.16, 0.2, 1.0), UiTheme.GOLD, 26.0, 0.5)
	top.anchor_right = 1.0
	top.offset_bottom = 12.0
	(top.material as ShaderMaterial).set_shader_parameter("fade_right", 0.6)
	screen.add_child(top)
	var bottom: ColorRect = JpPattern.rect(JpPattern.Kind.ASANOHA, Color(0.24, 0.04, 0.09, 0.92), Color(0.55, 0.16, 0.2, 1.0), UiTheme.GOLD, 14.0, 0.6)
	bottom.anchor_right = 1.0
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_top = -10.0
	(bottom.material as ShaderMaterial).set_shader_parameter("fade_right", 0.6)
	screen.add_child(bottom)
	for y in [12.0, -10.0]:
		var line := ColorRect.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.color = Color(UiTheme.GOLD, 0.7)
		line.anchor_right = 0.75
		if y > 0.0:
			line.offset_top = y
			line.offset_bottom = y + 1.5
		else:
			line.anchor_top = 1.0
			line.anchor_bottom = 1.0
			line.offset_top = y - 1.5
			line.offset_bottom = y
		screen.add_child(line)
