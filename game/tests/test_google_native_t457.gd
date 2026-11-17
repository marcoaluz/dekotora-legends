extends TestCase
## T-457: native Google login on Android, WITHOUT a phone: GoogleNative against a FAKE plugin (same methods/signals as
## the Java GdmGoogleSignIn), nonce rules (Google gets sha256(raw), Supabase gets the raw one), GoogleLogin native ->
## Supabase id_token (sign in and guest link), cancel, every fallback to the browser, and the Android export setup
## (package com.gdm.chromedynasty, Gradle build, plugin enabled, library versions in sync with the Java project).

const T456 := preload("res://tests/test_account_client_t456.gd")
const URL := "https://example-ref.supabase.co"
const PUB := "sb_publishable_TEST_ONLY"
const WEB_ID := "123456789012-abcdefghijklmnopqrstuvwxyz012345.apps.googleusercontent.com"
const PACKAGE := "com.gdm.chromedynasty"


## Stand-in for the Android singleton (android_plugins/gdm_google_sign_in/.../GdmGoogleSignIn.java).
class FakeBridge extends RefCounted:
	signal google_id_token(id_token: String)
	signal google_failed(code: String, detail: String)
	var version: int = 1
	var sign_ins: Array = []                 # [web_client_id, hashed_nonce]
	var cancels: int = 0
	var sign_outs: int = 0

	func bridgeVersion() -> int:
		return version

	func signIn(web_client_id: String, hashed_nonce: String) -> void:
		sign_ins.append([web_client_id, hashed_nonce])

	func cancel() -> void:
		cancels += 1
		google_failed.emit("cancelled", "GetCredentialCancellationException")

	func signOut() -> void:
		sign_outs += 1


var calls: Array[Dictionary] = []
var answers: Array[Dictionary] = []


func _fake(req: Dictionary) -> Dictionary:
	var body: Variant = JSON.parse_string(String(req["body"])) if String(req["body"]) != "" else {}
	calls.append({"url": String(req["url"]), "headers": req["headers"], "body": body})
	if not answers.is_empty():
		return answers.pop_front()
	return T456._ok(T456._session_json("rt-native", false))


func _login(bridge: FakeBridge, web_id: String = WEB_ID) -> GoogleLogin:
	calls.clear()
	answers.clear()
	var cfg := AuthClientConfig.from_sources(func(_n: String) -> String: return "", {},
			{"url": URL, "publishable_key": PUB, "google_web_client_id": web_id})
	var h := HttpQueue.new()
	h.fake = _fake
	var g := GoogleLogin.new()
	g.setup(cfg, SupabaseAuth.new(cfg, h))
	g.platform = "Android"
	g.native = GoogleNative.new(bridge)
	g.open_url = func(_u: String) -> int: return OK
	return g


func _free(g: GoogleLogin) -> void:
	g.auth.http.free()
	g.free()


func _authorization(c: Dictionary) -> String:
	for h in c["headers"]:
		if String(h).begins_with("Authorization: "):
			return String(h).substr(15)
	return ""


# ---------------------------------------------------------------- pure rules

func test_client_id_and_nonce_rules() -> void:
	check(GoogleNative.valid_client_id(WEB_ID), "a web client id")
	check(not GoogleNative.valid_client_id(""), "empty")
	check(not GoogleNative.valid_client_id("abc"), "not a Google client id")
	var example: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/account/client_config.example.json"))
	check(example is Dictionary, "example config parses")
	if example is Dictionary:
		check(not GoogleNative.valid_client_id(String((example as Dictionary)["google_web_client_id"])),
				"the placeholder of the example is never taken as a real id")
		check_eq(String((example as Dictionary)["android_google"]), "native", "example: native on Android")
	check_eq(AuthClientConfig.new().android_google, "native", "default: native on Android (T-457)")
	check_eq(GoogleNative.hashed_nonce("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
			"Google gets lowercase hex SHA-256 of the raw nonce (what Supabase checks)")
	var a: String = GoogleNative.raw_nonce()
	check(a.length() == 64 and a != GoogleNative.raw_nonce(), "raw nonce: 32 random bytes, new every time")


func test_bridge_detection() -> void:
	check(not GoogleNative.new(null).has_bridge(), "PC/tests: no Android plugin")
	var old := FakeBridge.new()
	old.version = 0
	check(not GoogleNative.new(old).has_bridge(), "older bridge refused")
	var got: Array = []
	GoogleNative.new(null).request(WEB_ID, "h", func(r: Dictionary) -> void: got.append(r))
	check_eq(String(got[0]["error"]), "no_bridge", "request without the plugin")
	check(GoogleNative.new(FakeBridge.new()).has_bridge(), "plugin found")


# ---------------------------------------------------------------- GoogleLogin, native path

func test_native_sign_in_sends_raw_nonce_to_supabase() -> void:
	var b := FakeBridge.new()
	var g := _login(b)
	var opened: Array = []
	g.open_url = func(u: String) -> int:
		opened.append(u)
		return OK
	check(g.native_ready(), "native ready (Android + plugin + client id)")
	var got: Array = []
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(g.busy() and b.sign_ins.size() == 1 and g.last_path == "native", "Google sheet asked")
	check_eq(String(b.sign_ins[0][0]), WEB_ID, "serverClientId = web client id")
	var hashed: String = String(b.sign_ins[0][1])
	b.google_id_token.emit("google-id-token-xyz")
	check(got.size() == 1 and bool(got[0]["ok"]) and got[0]["session"] is AuthSession, "session from the ID token")
	check(opened.is_empty(), "no browser")
	var c: Dictionary = calls.back()
	check(String(c["url"]).ends_with("/auth/v1/token?grant_type=id_token"), "Supabase id_token grant")
	var body: Dictionary = c["body"]
	check_eq(String(body["provider"]), "google", "provider")
	check_eq(String(body["id_token"]), "google-id-token-xyz", "token forwarded")
	check_eq(GoogleNative.hashed_nonce(String(body["nonce"])), hashed, "Supabase gets the RAW nonce of the hashed one")
	check(not body.has("link_identity") and _authorization(c) == "", "plain sign in (no guest)")
	check(not g.busy(), "done")
	_free(g)


func test_native_link_guest_keeps_account() -> void:
	var b := FakeBridge.new()
	var g := _login(b)
	var got: Array = []
	g.start("guest-access-token", func(r: Dictionary) -> void: got.append(r))
	b.google_id_token.emit("tok")
	var c: Dictionary = calls.back()
	check(bool((c["body"] as Dictionary).get("link_identity", false)), "link_identity")
	check_eq(_authorization(c), "Bearer guest-access-token", "linked to the guest session (same user id)")
	answers = [T456._fail(422, {"error_code": "identity_already_exists", "msg": "Identity is already linked"})]
	g.start("guest-access-token", func(r: Dictionary) -> void: got.append(r))
	b.google_id_token.emit("tok2")
	check_eq(String(got.back()["error"]), "already_linked", "Google with another account: no browser retry")
	check_eq(g.last_path, "native", "stayed native")
	_free(g)


func test_native_cancel_does_not_open_browser() -> void:
	var b := FakeBridge.new()
	var g := _login(b)
	var opened: Array = []
	g.open_url = func(u: String) -> int:
		opened.append(u)
		return OK
	var got: Array = []
	g.start("", func(r: Dictionary) -> void: got.append(r))
	g.cancel()
	check_eq(b.cancels, 1, "plugin cancelled")
	check_eq(String(got.back()["error"]), "cancelled", "player cancelled")
	check(opened.is_empty() and calls.is_empty() and not g.busy(), "no browser, no Supabase call")
	g.start("", func(r: Dictionary) -> void: got.append(r))
	b.google_failed.emit("cancelled", "")    # back button on the Google sheet
	check_eq(String(got.back()["error"]), "cancelled", "sheet closed = cancelled")
	g.forget()
	check_eq(b.sign_outs, 1, "Sair also clears the Google sheet")
	_free(g)


func test_native_failures_fall_back_to_browser() -> void:
	var b := FakeBridge.new()
	var g := _login(b)
	var opened: Array = []
	g.open_url = func(u: String) -> int:
		opened.append(u)
		return OK
	var got: Array = []
	g.start("", func(r: Dictionary) -> void: got.append(r))
	b.google_failed.emit("no_credential", "NoCredentialException")
	check(opened.size() == 1 and String(opened[0]).contains("/auth/v1/authorize?provider=google"),
			"no Google account / wrong SHA-1: browser opened")
	check(g.busy() and g.last_path == "browser" and got.is_empty(), "still waiting, now for the browser")
	check(g.last_native_error.begins_with("no_credential"), "reason kept for the log")
	g.cancel()
	answers = [T456._fail(400, {"error_code": "bad_oauth_callback", "msg": "Unacceptable audience in id_token"})]
	g.start("", func(r: Dictionary) -> void: got.append(r))
	b.google_id_token.emit("tok")
	check_eq(opened.size(), 2, "Supabase refused the token (client id not in Supabase): browser")
	check_eq(g.last_native_error, "supabase_http_400", "reason")
	g.cancel()
	answers = [HttpQueue.response(false, 0, "", "connect")]
	g.start("", func(r: Dictionary) -> void: got.append(r))
	b.google_id_token.emit("tok")
	check_eq(String(got.back()["error"]), "offline", "offline: the browser would not help")
	check_eq(opened.size(), 2, "no browser when offline")
	_free(g)


func test_native_not_configured_uses_browser() -> void:
	var b := FakeBridge.new()
	var g := _login(b, "")
	var got: Array = []
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(b.sign_ins.is_empty() and g.last_path == "browser", "no web client id: browser")
	check_eq(g.last_native_error, "not_configured", "reason")
	g.cancel()
	g.native = GoogleNative.new(null)
	g.cfg.google_web_client_id = WEB_ID
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(g.last_path == "browser" and g.last_native_error == "no_plugin", "APK without the plugin: browser")
	g.cancel()
	g.cfg.android_google = "browser"
	g.native = GoogleNative.new(b)
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(b.sign_ins.is_empty() and g.last_path == "browser", "mode browser never calls the plugin")
	g.cancel()
	g.platform = "Windows"
	g.cfg.android_google = "native"
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(b.sign_ins.is_empty() and g.last_path == "browser", "PC always browser")
	g.cancel()
	_free(g)


# ---------------------------------------------------------------- Android export setup

func test_android_export_setup() -> void:
	var cf := ConfigFile.new()
	check_eq(cf.load("res://export_presets.cfg"), OK, "presets load")
	var opt := "preset.0.options"
	check_eq(String(cf.get_value("preset.0", "platform", "")), "Android", "preset 0 = Android")
	check_eq(String(cf.get_value(opt, "package/unique_name", "")), PACKAGE, "package name (decided 2026-11-17)")
	check(bool(cf.get_value(opt, "gradle_build/use_gradle_build", false)), "Gradle build (plugins need it)")
	check_eq(String(cf.get_value(opt, "gradle_build/min_sdk", "")), "26", "min API 26")
	check_eq(String(cf.get_value(opt, "gradle_build/target_sdk", "")), "36", "target API 36")
	check(bool(cf.get_value(opt, "architectures/arm64-v8a", false)) and
			not bool(cf.get_value(opt, "architectures/armeabi-v7a", true)) and
			not bool(cf.get_value(opt, "architectures/x86_64", true)), "arm64 only")
	check(not FileAccess.get_file_as_string("res://export_presets.cfg").contains("kaidobakuso"), "old package gone")
	var plugins: PackedStringArray = ProjectSettings.get_setting("editor_plugins/enabled", PackedStringArray())
	check("res://addons/gdm_google_sign_in/plugin.cfg" in plugins, "export plugin enabled")
	check(FileAccess.file_exists("res://addons/gdm_google_sign_in/bin/gdm-google-sign-in.aar"), ".aar present")
	var gradle_path: String = ProjectSettings.globalize_path("res://").path_join(
			"../android_plugins/gdm_google_sign_in/build.gradle")
	var gradle: String = FileAccess.get_file_as_string(gradle_path)
	check(gradle != "", "Java project present")
	# Read as text: the editor-only script (EditorPlugin) is not loaded in the test runner.
	var src: String = FileAccess.get_file_as_string("res://addons/gdm_google_sign_in/export_plugin.gd")
	var re := RegEx.create_from_string("\"([a-z0-9.\\-]+:[a-z0-9.\\-]+:[0-9][0-9.]*)\"")
	var deps: Array[String] = []
	for m in re.search_all(src):
		deps.append(m.get_string(1))
	check_eq(deps.size(), 3, "3 libraries in the export plugin")
	for d in deps:
		check(gradle.contains("'" + d + "'"), "same version in the .aar build: " + d)
