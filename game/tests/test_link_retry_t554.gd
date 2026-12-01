extends TestCase
## T-554: "already linked" while linking is not a dead end: (1) the earlier attempt did link on the server = renewing
## the session shows the Google account; (2) the Google account belongs to another user = the browser opens to sign in
## to it. Fake HTTP and fake browser, test files only.
## T-555: rain, FPS, engine sound and free camera exist only in the owner's build, never for players or the demo.

const IN_TREE := true
const DIR := "user://test_link_retry_t554/"
const USER := "00000000-0000-0000-0000-000000000554"

var _acc: Node
var _opened: Array[String] = []
var _refresh_anonymous: bool = false


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _token_json(anon: bool) -> String:
	return JSON.stringify({"access_token": "test-access-2", "refresh_token": "test-refresh-2", "expires_in": 3600,
		"user": {"id": USER, "is_anonymous": anon, "app_metadata": {"providers": [] if anon else ["google"]},
			"identities": [] if anon else [{"identity_data": {"full_name": "Rafaela Lima"}}]}})


func _begin(refresh_anonymous: bool) -> void:
	_acc = _root().get_node("Account")
	_refresh_anonymous = refresh_anonymous
	_opened.clear()
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
	DirAccess.make_dir_recursive_absolute(DIR)
	var st := AccountState.new(DIR + "state.json")
	st.welcome_done = true
	st.onboarding_done = true
	st.mode = "guest"
	st.save_state()
	var s := AuthSession.new()
	s.access_token = "test-access"
	s.refresh_token = "test-refresh"
	s.expires_at = Time.get_unix_time_from_system() + 3600.0
	s.user_id = USER
	s.anonymous = true
	s.provider = "anonymous"
	SessionStore.new(DIR).save(s)
	var http := HttpQueue.new()
	http.fake = func(r: Dictionary) -> Dictionary:
		if String(r.get("url", "")).contains("grant_type=refresh_token"):
			return HttpQueue.response(true, 200, _token_json(_refresh_anonymous), "")
		return HttpQueue.response(false, 422, JSON.stringify({"error_code": "identity_already_exists"}), "")
	var cfg: AuthClientConfig = AuthClientConfig.from_sources(func(n: String) -> String:
		return {"SUPABASE_URL": "https://example-ref.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEST_ONLY"
			}.get(n, ""), {}, {})
	_acc.setup(cfg, AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)
	_acc.demo = true
	_acc.google.platform = "Windows"
	_acc.google.open_url = func(u: String) -> int:
		_opened.append(u)
		return OK


func _end() -> void:
	_acc.cancel_google()
	_acc.demo = false
	_acc.setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)   # back to the real ones


func test_linked_on_an_earlier_try_is_recovered() -> void:
	_begin(false)
	var got: Array = []
	_acc.sign_in_google(func(r: Dictionary) -> void: got.append(r))
	check(got.size() == 1 and bool(got[0]["ok"]), "ends as success")
	check_eq(String(_acc.kind()), "google", "the account shows as linked")
	check_eq(String(_acc.display_name()), "Rafaela Lima", "with the name of the Google identity")
	check_eq(_opened.size(), 0, "no second trip to the browser")
	check_eq(SessionStore.new(DIR).load_session().refresh_token, "test-refresh-2", "the new token is stored")
	_end()


func test_account_of_another_user_opens_the_sign_in() -> void:
	_begin(true)
	var got: Array = []
	_acc.sign_in_google(func(r: Dictionary) -> void: got.append(r))
	check_eq(_opened.size(), 1, "the browser opens once, to sign in to the existing account")
	check(_opened.size() == 1 and _opened[0].contains("/authorize?") and not _opened[0].contains("identities"),
			"a sign-in, not a link")
	check(got.is_empty(), "still waiting for the browser")
	_acc.cancel_google()
	check(got.size() == 1 and String(got[0]["error"]) == "cancelled", "Cancel ends it")
	check_eq(String(_acc.kind()), "guest", "stays a guest")
	_end()


func test_a_new_tap_replaces_a_waiting_attempt() -> void:
	_begin(true)
	var first: Array = []
	var second: Array = []
	_acc.sign_in_google(func(r: Dictionary) -> void: first.append(r))
	_acc.sign_in_google(func(r: Dictionary) -> void: second.append(r))
	check(first.size() == 1 and String(first[0]["error"]) == "cancelled", "the old one ends")
	check(second.is_empty() or String(second[0]["error"]) != "busy", "never 'busy'")
	_end()


func test_players_have_no_test_options() -> void:
	for owner_build: bool in [false, true]:
		DevAccess.use_for_tests(owner_build)
		var op := OptionsPanel.new()
		_root().add_child(op)
		check_eq(op.find_child("Tab_advanced", true, false) != null, owner_build, "Advanced tab: owner only")
		var found: Array[bool] = []
		for tab: String in ["graphics", "audio", "advanced"]:
			op._show(tab)
			var texts: PackedStringArray = []
			for l in op.find_children("*", "Label", true, false):
				texts.append((l as Label).text)
			var any: bool = Tr.t("options.show_fps") in texts or Tr.t("options.engine_sound") in texts
			if tab == "advanced":
				check_eq(op.find_child("TestRain", true, false) != null, owner_build, "rain switch: owner only")
				check_eq(op.find_child("TestFps", true, false) != null, owner_build, "FPS switch: owner only")
			else:
				check(op.find_child("TestRain", true, false) == null and not any, tab + ": no test options")
			found.append(any)
		op.free()
	DevAccess.reset_tests()


func test_saved_test_values_are_ignored_for_players() -> void:
	var s: Node = _root().get_node("Settings")
	var keep: Array = [s.fx_rain, s.show_fps, s.engine_sound, s.explorer_mode, s.perf_probe]
	s.fx_rain = true
	s.show_fps = true
	s.engine_sound = "synth"
	s.explorer_mode = true
	s._drop_test_options()
	check_eq([s.fx_rain, s.show_fps, s.engine_sound, s.explorer_mode], [false, false, "", false], "all neutral")
	s.fx_rain = keep[0]
	s.show_fps = keep[1]
	s.engine_sound = keep[2]
	s.explorer_mode = keep[3]
	s.perf_probe = keep[4]
