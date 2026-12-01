class_name TitleScreen
extends Control
## T-521: TITLE SCREEN, on every opening of the game (first main menu of the session), over the 3D menu that keeps
## loading behind it. The key art chosen by Marco (logo painted in) fills the screen (TitleLayout keeps the truck and
## the logo whole on 16:9 and 20:9). T-550: ENTRAR / TOQUE PARA JOGAR is the painted CAMPANHA banner of the menu
## (MenuBanner), centred at the bottom under the logo; a tap or click anywhere also enters. Bottom left: the account,
## discreet ("Jogando como convidado" / "Conta Google: <nome>") and the app version. T-551: once linked, the Google
## key gives place to the "Conta Google vinculada" plate. The session is remembered (Account keeps it encrypted): entering never asks for Google again.
## Bottom right: optional key "Ligar ao Google" (guest) / "Entrar com Google" (guest only on this device), never required; hidden
## on the first opening (the welcome screen right after this one asks) and without the Supabase config.
## Emits `entered` at once (the menu builds under it), then fades out and frees itself. Works offline: no network.
## Debug: `-- --title` forces it (captures), `--no-title` skips it, `--title-account=new|guest|google` only changes
## what is SHOWN (the real account and save are untouched), `--touch` = the phone text on the key,
## `--title-enter-after=S` presses ENTRAR after S seconds.

signal entered

const MARGIN: float = 14.0                 # docs/DIRECAO_UI.md: nothing important in the 14-unit border
const KEY_H: float = 46.0
const ENTER_SIZE := Vector2(320, 60)       # T-550: the ENTRAR banner
const ENTER_FONT_PX: int = 26
const FADE_IN_S: float = 0.45
const FADE_OUT_S: float = 0.25
const DEMO_GOOGLE_NAME := "Rafael Souza"   # --title-account=google (captures only)

static var _shown: bool = false

var enter_button: MenuBanner
var google_button: Button
var linked_badge: PanelContainer           # T-551: "Conta Google vinculada" in place of the key
var account_line: Label
var version_line: Label
var message: Label
var _art: Texture2D
var _left: VBoxContainer
var _right: HBoxContainer
var _account: Node
var _demo: String = ""                     # "" | new | guest | google
var _waiting: bool = false
var _leaving: bool = false


## True when the title must show now (first menu of this session; never headless, in captures or debug entries).
static func wanted(args: PackedStringArray) -> bool:
	return TitleLayout.should_show(args, DisplayServer.get_name() == "headless", _shown)


## Tests only: back to "game just opened".
static func reset_session() -> void:
	_shown = false


static func make() -> TitleScreen:
	_shown = true
	return TitleScreen.new()


func _ready() -> void:
	name = "TitleScreen"
	_account = get_node_or_null("/root/Account")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--title-account="):
			_demo = a.substr(16)
		elif a == "--title-linked-dialog":                 # debug: the T-551 success dialog (captures only)
			AccountLinked.announce.call_deferred(DEMO_GOOGLE_NAME)
		elif a.begins_with("--title-enter-after="):        # debug: presses ENTRAR by itself (flow check in captures)
			get_tree().create_timer(float(a.substr(20))).timeout.connect(enter)
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = KitPalette.theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # a painting, not pixel art
	_art = load(TitleLayout.ART_PATH) as Texture2D
	_build()
	refresh()
	resized.connect(_layout)
	if _account != null and _account.has_signal("changed"):
		_account.changed.connect(refresh)
	_layout.call_deferred()
	enter_button.grab_focus.call_deferred()
	_fade_in()


func _build() -> void:
	_left = VBoxContainer.new()
	_left.name = "Info"
	_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left.add_theme_constant_override("separation", 2)
	add_child(_left)
	account_line = _line(15, KitPalette.TEXT, true)
	account_line.name = "AccountLine"
	_left.add_child(account_line)
	version_line = _line(13, KitPalette.TEXT_DIM, false)
	version_line.name = "Version"
	version_line.text = Tr.t("title.version", [version()]) if version() != "" else ""
	version_line.visible = version_line.text != ""
	_left.add_child(version_line)
	message = _line(14, KitPalette.LED_AMBER, false)
	message.name = "Message"
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size = Vector2(430, 0)
	add_child(message)
	_right = HBoxContainer.new()
	_right.name = "Keys"
	_right.add_theme_constant_override("separation", 10)
	_right.alignment = BoxContainer.ALIGNMENT_END
	add_child(_right)
	google_button = GarageKeys.key(Tr.t("account.link"), "circle-user", false, KEY_H, 16, false)
	google_button.name = "Google"
	google_button.custom_minimum_size.x = 200
	google_button.pressed.connect(_on_google)
	_right.add_child(google_button)
	linked_badge = _make_linked_badge()
	_right.add_child(linked_badge)
	var touch: bool = OS.has_feature("mobile") or "--touch" in OS.get_cmdline_user_args()
	var look: Dictionary = MenuBannerLook.look_of("campaign")
	look["size"] = ENTER_SIZE
	enter_button = MenuBanner.new("enter", Tr.t("title.tap" if touch else "title.enter"), "", look)
	enter_button.centered = true
	enter_button.font_px = ENTER_FONT_PX
	enter_button.quiet = true                         # the focus it gets on opening makes no click
	enter_button.name = "Enter"
	enter_button.confirmed.connect(func(_id: String) -> void: enter())   # after the banner's stamp and taiko
	add_child(enter_button)


## Not a button: a plate with a green panel lamp, so it reads as "done".
func _make_linked_badge() -> PanelContainer:
	var plate := PanelContainer.new()
	plate.name = "LinkedBadge"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.custom_minimum_size = Vector2(0, KEY_H)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(KitPalette.NIGHT, 0.86)
	box.border_color = KitPalette.LED_GREEN
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.content_margin_left = 10.0
	box.content_margin_right = 14.0
	plate.add_theme_stylebox_override("panel", box)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	plate.add_child(row)
	row.add_child(StatusLed.make(StatusLed.State.OK, 6.0))
	var l: Label = KitPalette.label(Tr.t("title.linked_badge"), KitPalette.text(true), 16, KitPalette.TEXT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	return plate


func _line(px: int, col: Color, bold: bool) -> Label:
	var l: Label = KitPalette.label("", KitPalette.text(bold), px, col)
	l.add_theme_color_override("font_outline_color", Color(KitPalette.NIGHT, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	return l


## App version (Project Settings > Application > Config > Version, `config/version` in project.godot; keep it equal
## to the "Version Name" of the export presets). "" = not set: the line is hidden. T-519: the demo (feature tag "demo" or
## `-- --edition=demo`, GameEdition) shows "<version>-demo", like the "Android Demo" preset.
static func version() -> String:
	var v: String = String(ProjectSettings.get_setting("application/config/version", ""))
	return v + "-demo" if v != "" and GameEdition.is_demo() else v


## "new" (first opening: welcome comes next) | "guest" | "local" | "google".
func account_kind() -> String:
	if _demo != "":
		return _demo
	if _account == null or bool(_account.call("needs_welcome")):
		return "new"
	return String(_account.call("kind"))


## Line shown at the bottom left for the account ("" = nothing yet: first opening).
func account_text() -> String:
	match account_kind():
		"new":
			return ""
		"google":
			var who: String = DEMO_GOOGLE_NAME if _demo == "google" else String(_account.call("display_name"))
			if who == "":
				var st: Node = get_node_or_null("/root/Settings")
				who = String(st.get("player_name")) if st != null else ""
			return Tr.t("title.account_google", [who]) if who != "" else Tr.t("title.account_google_plain")
		_:
			return Tr.t("title.account_guest")


## The optional Google key: only after the first opening, only for a guest, only with the Supabase config.
func google_offered() -> bool:
	var kind: String = account_kind()
	if kind in ["new", "google"]:
		return false
	if _demo == "" and not LegalGate.online_ok():      # T-541: a minor without authorization: no new cloud account
		return false
	return _demo != "" or (_account != null and bool(_account.call("online_ready")))


func refresh() -> void:
	if not is_instance_valid(account_line):
		return
	account_line.text = account_text()
	account_line.visible = account_line.text != ""
	google_button.visible = google_offered() or _waiting
	linked_badge.visible = account_kind() == "google"
	if not _waiting:
		google_button.text = Tr.t("account.link" if account_kind() == "guest" else "welcome.google")
	_layout()


func _layout() -> void:
	if not is_inside_tree() or _right == null:
		return
	var view: Vector2 = size
	var ins: Rect2 = SafeArea.insets(view)            # left, top, right, bottom (phones only)
	var bottom: float = view.y - MARGIN - ins.size.y
	_right.size = _right.get_combined_minimum_size()
	_right.position = Vector2(view.x - MARGIN - ins.size.x - _right.size.x, bottom - _right.size.y).round()
	_left.size = _left.get_combined_minimum_size()
	_left.position = Vector2(MARGIN + ins.position.x, bottom - _left.size.y).round()
	enter_button.size = ENTER_SIZE
	enter_button.position = Vector2((view.x - ENTER_SIZE.x) * 0.5, bottom - ENTER_SIZE.y).round()
	message.size = Vector2(message.custom_minimum_size.x, message.get_combined_minimum_size().y)
	message.position = Vector2(view.x - MARGIN - ins.size.x - message.size.x,
			_right.position.y - 6.0 - message.size.y).round()
	queue_redraw()


## Units at the bottom kept for the ENTRAR banner (the logo stays above it).
func reserve() -> float:
	return view_bottom_margin() + ENTER_SIZE.y + 6.0


func view_bottom_margin() -> float:
	return MARGIN + SafeArea.insets(size).size.y


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), KitPalette.NIGHT)
	if _art == null:
		return
	var tex := Vector2(_art.get_size())
	var art: Rect2 = TitleLayout.art_rect(size, tex, reserve())
	if art.position.x > 0.5:                          # wide screen: darker copy fills the thin side gaps
		draw_texture_rect(_art, TitleLayout.back_rect(size, tex), false, Color(0.4, 0.4, 0.46))
	draw_texture_rect(_art, art, false)
	if art.position.x > 0.5:                          # soft seams
		var w: float = 34.0
		var dark := Color(KitPalette.NIGHT, 0.6)
		var clear := Color(KitPalette.NIGHT, 0.0)
		_quad(Rect2(art.position.x - 1.0, 0.0, w, size.y), dark, clear)
		_quad(Rect2(art.end.x - w + 1.0, 0.0, w, size.y), clear, dark)
	var band: float = reserve() + 46.0                # the keys and the text read over the wet road
	draw_polygon(PackedVector2Array([Vector2(0, size.y - band), Vector2(size.x, size.y - band),
			Vector2(size.x, size.y), Vector2(0, size.y)]),
			PackedColorArray([Color(KitPalette.NIGHT, 0.0), Color(KitPalette.NIGHT, 0.0),
			Color(KitPalette.NIGHT, 0.72), Color(KitPalette.NIGHT, 0.72)]))


func _quad(r: Rect2, left: Color, right: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([left, right, right, left]))


func _fade_in() -> void:
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15 if KitPalette.reduced_fx() else FADE_IN_S)


## Tap / click anywhere on the picture enters (the keys take their own clicks; touch arrives as an emulated click).
func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		enter()


## Into the game: the menu (or, on the first opening, the welcome) comes right under this screen.
func enter() -> void:
	if _leaving:
		return
	_leaving = true
	if _waiting and _account != null:
		_account.call("cancel_google")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for b: Button in [enter_button, google_button]:
		b.disabled = true
		b.release_focus()
	entered.emit()
	if not is_inside_tree():
		return
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.08 if KitPalette.reduced_fx() else FADE_OUT_S)
	tw.tween_callback(queue_free)


func _on_google() -> void:
	if _waiting:
		_account.call("cancel_google")
		return
	if _account == null or _demo != "":
		return
	_set_waiting(true)
	message.text = Tr.t("welcome.wait_native" if bool(_account.call("google_native")) else "welcome.wait")
	_layout()
	_account.call("sign_in_google", func(r: Dictionary) -> void:
		if not is_instance_valid(self) or _leaving:
			return
		_set_waiting(false)
		if bool(r["ok"]):
			message.text = Tr.t("welcome.ok_google")
		else:
			message.text = "" if String(r["error"]) == "cancelled" else AccountTexts.error(String(r["error"]))
		refresh()
		enter_button.grab_focus())


func _set_waiting(on: bool) -> void:
	_waiting = on
	google_button.text = Tr.t("welcome.cancel") if on else google_button.text
	refresh()
