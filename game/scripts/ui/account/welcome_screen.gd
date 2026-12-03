class_name WelcomeScreen
extends ColorRect
## T-456: first opening (docs/CONTA_LOJA.md, tela 2): "Entrar com Google" or "Jogar como convidado". Nothing here is
## required to play: the guest key always works (offline too). A player who already had a profile sees the
## "accounts exist now" variant: "Ligar ao Google" or "Depois". Emits `done(google: bool)` when the player moves on.
## Steel plate of the UI kit (same look as CareerConfirm), the 3D yard of the menu stays visible behind.

signal done(google: bool)

var returning: bool = false
var google_button: Button
var guest_button: Button
var cancel_button: Button
var status: Label
var brand: TextureRect                  # T-595: company logo in the bottom-left corner
var _account: Node


static func make(returning_: bool) -> WelcomeScreen:
	var w := WelcomeScreen.new()
	w.returning = returning_
	return w


func _ready() -> void:
	name = "WelcomeScreen"
	_account = get_node("/root/Account")
	color = Color(KitPalette.NIGHT, 0.55)
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = GarageKit.theme()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var plate: PanelContainer = GarageKit.plate(4)
	plate.custom_minimum_size = Vector2(500, 0)
	center.add_child(plate)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	plate.add_child(v)
	var title: Label = KitPalette.label(Tr.t("welcome.returning_title" if returning else "welcome.title"),
			GoldText.tight_font(28, false), 28, KitPalette.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	if returning:
		v.add_child(_text(Tr.t("welcome.returning_text"), KitPalette.TEXT))
	google_button = _key(Tr.t("welcome.link" if returning else "welcome.google"), "circle-user", true)
	google_button.name = "Google"
	google_button.pressed.connect(_on_google)
	v.add_child(google_button)
	guest_button = _key(Tr.t("welcome.later" if returning else "welcome.guest"), "user", false)
	guest_button.name = "Guest"
	guest_button.pressed.connect(_on_guest)
	v.add_child(guest_button)
	var well: PanelContainer = GarageKit.well(KitPalette.NIGHT)
	v.add_child(well)
	var hint_key: String = "welcome.hint" if bool(_account.call("online_ready")) else "welcome.offline_hint"
	(well.get_meta("inner") as VBoxContainer).add_child(_text(Tr.t(hint_key), KitPalette.TEXT_DIM))
	status = _text("", KitPalette.LED_AMBER)
	status.name = "Status"
	v.add_child(status)
	cancel_button = _key(Tr.t("welcome.cancel"), "chevron-left", false)
	cancel_button.name = "Cancel"
	cancel_button.visible = false
	cancel_button.pressed.connect(func() -> void: _account.call("cancel_google"))
	v.add_child(cancel_button)
	if not bool(_account.call("online_ready")) or not LegalGate.online_ok():
		google_button.disabled = true
		GarageKeys.style(google_button, false)          # grey key: it cannot be the inviting one
		status.text = Tr.t("legal.cloud_off") if not LegalGate.online_ok() else Tr.t("account.err.no_config")   # T-541
	(guest_button if google_button.disabled else google_button).grab_focus.call_deferred()
	brand = BrandLogo.attach_corner(self)               # T-595: company logo, bottom left (as on the title)


func _key(txt: String, icon_name: String, primary: bool) -> Button:
	var b: Button = GarageKeys.key(txt, icon_name, primary, 52.0, 19, primary)
	b.custom_minimum_size.x = 420
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return b


func _text(txt: String, col: Color) -> Label:
	var l: Label = KitPalette.label(txt, KitPalette.text(), 15, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(440, 0)
	return l


func _on_guest() -> void:
	_account.call("play_as_guest")
	done.emit(false)


func _on_google() -> void:
	_waiting(true)
	status.text = Tr.t("welcome.wait_native" if bool(_account.call("google_native")) else "welcome.wait")
	_account.call("sign_in_google", func(r: Dictionary) -> void:
		_waiting(false)
		if bool(r["ok"]):
			status.text = Tr.t("welcome.ok_google")
			done.emit(true)
			return
		status.text = AccountTexts.error(String(r["error"])))


func _waiting(on: bool) -> void:
	google_button.disabled = on
	guest_button.disabled = on
	cancel_button.visible = on
	if on:
		cancel_button.grab_focus.call_deferred()
	else:
		google_button.grab_focus.call_deferred()
