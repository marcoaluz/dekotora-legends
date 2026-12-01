extends TestCase
## T-521: title screen on every opening. The gate (every new session, never headless/captures, --title forces), the
## framing of the key art (16:9 and 20:9: truck and logo whole, no stretch, nothing uncovered), one tap enters (once),
## the remembered session (a Google session on disk = "Conta Google: <nome>", no Google key, entering makes no network
## call), the guest (Ligar ao Google optional; hidden without config and on the first opening) and the shown name kept
## across a token refresh. The Account autoload runs on test files only: the real session and save are untouched.

const IN_TREE := true
const DIR := "user://test_title_t521/"
const JWT := preload("res://tests/test_account_jwt_t454.gd")
const TEX := Vector2(1672, 941)

var _acc: Node
var _calls: Array[int] = [0]


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _cfg(ready: bool) -> AuthClientConfig:
	if not ready:
		return AuthClientConfig.new()
	return AuthClientConfig.from_sources(func(n: String) -> String:
		return {"SUPABASE_URL": "https://example-ref.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEST_ONLY"
			}.get(n, ""), {}, {})


## Account on test files: `done` = sign-up finished, `sess` = session saved on "disk" before the game opens.
func _begin(ready: bool, done: bool, sess: AuthSession) -> void:
	_acc = _root().get_node("Account")
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
	DirAccess.make_dir_recursive_absolute(DIR)
	var st := AccountState.new(DIR + "state.json")
	st.welcome_done = done
	st.onboarding_done = done
	st.mode = "" if not done else ("guest" if sess == null or sess.anonymous else "google")
	st.save_state()
	if sess != null:
		SessionStore.new(DIR).save(sess)
	_calls[0] = 0
	var http := HttpQueue.new()
	http.fake = func(_r: Dictionary) -> Dictionary:
		_calls[0] += 1
		return HttpQueue.response(false, 0, "", "connect")
	_acc.setup(_cfg(ready), AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)   # = game opening again
	_acc.demo = true


func _end() -> void:
	_acc.demo = false
	_acc.setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)   # back to the real ones


func _session(anon: bool, display: String) -> AuthSession:
	var s := AuthSession.new()
	s.access_token = "test-access"
	s.refresh_token = "test-refresh"
	s.expires_at = Time.get_unix_time_from_system() + 3600.0
	s.user_id = JWT.USER
	s.anonymous = anon
	s.provider = "anonymous" if anon else "google"
	s.display_name = display
	return s


## The title inside a holder of the screen size (it fills its parent like it fills the menu layer).
func _title(view: Vector2 = Vector2(960, 540)) -> TitleScreen:
	var holder := Control.new()
	holder.size = view
	_root().add_child(holder)
	var t: TitleScreen = TitleScreen.make()
	holder.add_child(t)
	t._layout()
	return t


func _drop(t: TitleScreen) -> void:
	t.get_parent().free()


## The banner enters after its 0.3 s confirm animation; tests end it at once.
func _press(t: TitleScreen) -> void:
	t.enter_button.pressed.emit()
	t.enter_button.finish_confirm()


func _click() -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = Vector2(480, 200)
	return ev


func test_shows_on_every_opening_once_per_session() -> void:
	var none := PackedStringArray()
	check(TitleLayout.should_show(none, false, false), "a new session (game just opened) shows the title")
	check(not TitleLayout.should_show(none, false, true), "back to the menu in the same session: no title")
	check(not TitleLayout.should_show(none, true, false), "never headless (tests, server)")
	for a in ["--shot=x.png", "--screen=options", "--onboarding", "--no-title", "--menu-tour=x"]:
		check(not TitleLayout.should_show(PackedStringArray([a]), false, false), "skipped by " + a)
	check(TitleLayout.should_show(PackedStringArray(["--title", "--shot=x.png"]), true, true), "--title forces it")
	TitleScreen.reset_session()
	check(not TitleScreen._shown, "reset = game just opened")
	var t: TitleScreen = TitleScreen.make()
	check(TitleScreen._shown, "making the title marks this session")
	check(not TitleLayout.should_show(none, false, TitleScreen._shown), "so the next menu of the session skips it")
	t.free()
	TitleScreen.reset_session()


func test_art_keeps_truck_and_logo_on_16_9_and_20_9() -> void:
	for view: Vector2 in [Vector2(960, 540), Vector2(1200, 540), Vector2(1440, 810), Vector2(1080, 540)]:
		var reserve: float = TitleScreen.MARGIN + TitleScreen.ENTER_SIZE.y + 6.0
		var r: Rect2 = TitleLayout.art_rect(view, TEX, reserve)
		var tag: String = "%dx%d" % [int(view.x), int(view.y)]
		check_near(r.size.x / r.size.y, TEX.x / TEX.y, 0.001, tag + ": never stretched")
		check(r.position.y <= 0.01 and r.end.y >= view.y - 0.01, tag + ": fills the height")
		check(TitleLayout.row_y(r, TEX, TitleLayout.TRUCK_TOP_Y) >= -0.5, tag + ": truck top visible")
		check(TitleLayout.row_y(r, TEX, TitleLayout.LOGO_BOTTOM_Y) <= view.y - reserve + 0.5,
				tag + ": logo above the keys")
		var gap: float = maxf(r.position.x, 0.0)
		check(gap <= view.x * 0.05, tag + ": side gaps thin (%.1f)" % gap)
		var back: Rect2 = TitleLayout.back_rect(view, TEX)
		check(back.position.x <= 0.01 and back.end.x >= view.x - 0.01 and back.position.y <= 0.01
				and back.end.y >= view.y - 0.01, tag + ": the copy behind covers the whole screen")
	var r169: Rect2 = TitleLayout.art_rect(Vector2(960, 540), TEX, 80.0)
	check(r169.position.x <= 0.01 and r169.end.x >= 959.99, "16:9 = the whole picture, edge to edge")


func test_one_tap_enters_once() -> void:
	_begin(true, true, null)
	var t: TitleScreen = _title()
	var got: Array[int] = [0]
	t.entered.connect(func() -> void: got[0] += 1)
	t._gui_input(_click())
	check_eq(got[0], 1, "a tap anywhere enters")
	t._gui_input(_click())
	_press(t)
	check_eq(got[0], 1, "only once (touch also arrives as a click)")
	check_eq(t.mouse_filter, Control.MOUSE_FILTER_IGNORE, "the menu under it takes the input at once")
	_drop(t)
	var t2: TitleScreen = _title()
	var got2: Array[int] = [0]
	t2.entered.connect(func() -> void: got2[0] += 1)
	_press(t2)
	check_eq(got2[0], 1, "ENTRAR enters (Enter / Space / controller press the focused key)")
	check_eq(t2.enter_button.focus_mode, Control.FOCUS_ALL, "ENTRAR takes the keyboard focus")
	check_eq(t2.enter_button.label_text, Tr.t("title.enter"), "PC text (the banner shows it in capitals)")
	check_eq(int(t2.enter_button.look["style"]), MenuBannerLook.NOREN, "T-550: same painted cloth as the CAMPANHA banner")
	_drop(t2)
	_end()


func test_remembered_google_session_enters_without_asking() -> void:
	_begin(true, true, _session(false, "Rafaela Lima"))
	check_eq(String(_acc.call("kind")), "google", "the Google session on disk is back at the opening")
	check(not bool(_acc.call("needs_welcome")), "no welcome again")
	var t: TitleScreen = _title()
	check_eq(t.account_line.text, Tr.t("title.account_google", ["Rafaela Lima"]), "shows the Google name")
	check(t.account_line.visible, "account line on")
	check(not t.google_button.visible, "no Google key: already in")
	check(t.linked_badge.visible, "T-551: shows the linked plate instead")
	check(AccountLinked.text("Rafaela Lima").contains("Rafaela Lima"), "T-551: the success text says which account")
	check_eq(t.version_line.text, Tr.t("title.version", [TitleScreen.version()]), "app version")
	check(TitleScreen.version() != "", "version set in the project")
	var got: Array[int] = [0]
	t.entered.connect(func() -> void: got[0] += 1)
	_press(t)
	check_eq(got[0], 1, "one press enters")
	check_eq(_calls[0], 0, "no network call to open or enter (works offline)")
	_drop(t)
	_end()


func test_old_google_session_without_name_uses_driver_name() -> void:
	_begin(true, true, _session(false, ""))
	var st: Node = _root().get_node("Settings")
	var old: String = String(st.get("player_name"))
	st.set("player_name", "KENJI")
	var t: TitleScreen = _title()
	check_eq(t.account_line.text, Tr.t("title.account_google", ["KENJI"]), "falls back to the driver name")
	st.set("player_name", "")
	t.refresh()
	check_eq(t.account_line.text, Tr.t("title.account_google_plain"), "and to a plain line")
	st.set("player_name", old)
	_drop(t)
	_end()


func test_guest_keeps_playing_and_google_is_optional() -> void:
	_begin(true, true, _session(true, ""))
	var t: TitleScreen = _title()
	check_eq(t.account_line.text, Tr.t("title.account_guest"), "guest line")
	check(t.google_button.visible, "Vincular conta Google offered")
	check(not t.linked_badge.visible, "T-551: no linked plate for a guest")
	check_eq(t.google_button.text, Tr.t("account.link"), "guest with an online account: Ligar ao Google")
	check(not t.enter_button.disabled, "guest enters like anyone")
	_drop(t)
	_end()
	_begin(true, true, null)                       # guest only on this device (no internet when it started)
	var t2: TitleScreen = _title()
	check_eq(t2.account_line.text, Tr.t("title.account_guest"), "local guest line")
	check_eq(t2.google_button.text, Tr.t("welcome.google"), "local guest: Entrar com Google")
	_drop(t2)
	_end()
	_begin(false, true, null)                      # no Supabase config: no key at all (nothing that cannot work)
	var t3: TitleScreen = _title()
	check(not t3.google_button.visible, "no config: Google key hidden")
	check(t3.account_line.visible, "still says guest")
	_drop(t3)
	_end()


func test_first_opening_leaves_the_choice_to_the_welcome() -> void:
	_begin(true, false, null)
	var t: TitleScreen = _title()
	check_eq(t.account_kind(), "new", "first opening")
	check(not t.account_line.visible, "no account line yet")
	check(not t.google_button.visible, "Google comes in the welcome right after (no double question)")
	_drop(t)
	_end()


func test_enter_in_the_middle_google_key_on_the_right_phone_and_pc() -> void:
	_begin(true, true, _session(true, ""))
	for view: Vector2 in [Vector2(960, 540), Vector2(1200, 540)]:
		var t: TitleScreen = _title(view)
		var keys: Rect2 = Rect2(t._right.position, t._right.size)
		var tag: String = "%dx%d" % [int(view.x), int(view.y)]
		check(keys.end.x <= view.x - TitleScreen.MARGIN + 0.5 and keys.end.y <= view.y - TitleScreen.MARGIN + 0.5,
				tag + ": keys inside the 14-unit border")
		check(keys.position.x > view.x * 0.4, tag + ": keys on the right (thumb)")
		check(t.enter_button.size.y >= 44.0, tag + ": touch target >= 44")
		var go := Rect2(t.enter_button.position, t.enter_button.size)
		check_near(go.get_center().x, view.x * 0.5, 1.0, tag + ": ENTRAR centred")
		check(go.end.y <= view.y - TitleScreen.MARGIN + 0.5, tag + ": ENTRAR inside the border")
		check(go.end.x < keys.position.x, tag + ": ENTRAR does not cover the Google key")
		check(Rect2(t._left.position, t._left.size).end.x < go.position.x, tag + ": ENTRAR does not cover the account line")
		var art: Rect2 = TitleLayout.art_rect(view, TEX, t.reserve())
		check(TitleLayout.row_y(art, TEX, TitleLayout.LOGO_BOTTOM_Y) <= go.position.y + 1.0, tag + ": logo above ENTRAR")
		var info: Rect2 = Rect2(t._left.position, t._left.size)
		check(info.position.x >= TitleScreen.MARGIN - 0.5 and info.end.x < keys.position.x, tag + ": info at the bottom left")
		_drop(t)
	_end()


func test_session_keeps_the_name_across_a_refresh() -> void:
	var u := {"id": JWT.USER, "is_anonymous": false, "email": "piloto@example.com",
			"user_metadata": {"full_name": "Ana Prado"}, "app_metadata": {"provider": "google", "providers": ["google"]}}
	var s: AuthSession = AuthSession.from_token_response({"access_token": "a", "refresh_token": "r",
			"expires_in": 3600, "user": u}, 1000.0)
	check(s != null and s.display_name == "Ana Prado", "name read from the Google profile")
	u.erase("user_metadata")
	var e: AuthSession = AuthSession.from_token_response({"access_token": "a", "refresh_token": "r",
			"expires_in": 3600, "user": u}, 1000.0)
	check(e != null and e.display_name == "piloto@example.com", "else the e-mail")
	check_eq(AuthSession.from_dict(s.to_dict()).display_name, "Ana Prado", "kept in the stored session")
	check_eq(AuthSession.from_dict({"refresh_token": "r", "user_id": JWT.USER}).display_name, "", "old file: empty, no error")
	_begin(true, true, s)
	var fresh: AuthSession = _session(false, "")         # a refresh answer without the user profile
	_acc._set_session(fresh)
	check_eq(String(_acc.call("display_name")), "Ana Prado", "the name survives the refresh")
	_end()
