class_name GoogleNative
extends RefCounted
## T-457: bridge to the Android plugin "GdmGoogleSignIn" (Credential Manager, source in android_plugins/, the .aar and
## its export plugin in addons/gdm_google_sign_in/). Only exists in the Android APK built with Gradle; on PC, in tests
## and in an APK without the plugin `has_bridge()` is false and GoogleLogin uses the browser.
## Nonce (replay protection): a RANDOM raw nonce stays in the game; Google receives sha256(raw) as hex and puts it in
## the ID token (`nonce` claim); Supabase receives the RAW one and compares sha256(raw) with the claim.
## request(web_client_id, hashed_nonce, done): done({"ok": true, "id_token": String} |
##   {"ok": false, "error": cancelled|no_credential|interrupted|unsupported|busy|no_activity|bad_credential|failed|
##    no_bridge, "detail": String}). The token is never printed.

const SINGLETON := "GdmGoogleSignIn"
const BRIDGE_VERSION := 1
const CLIENT_ID_SUFFIX := ".apps.googleusercontent.com"

## The Android singleton, or a fake with the same methods/signals (tests).
var bridge: Object = null
var _done: Callable = Callable()


func _init(bridge_: Object = null) -> void:
	bridge = bridge_ if bridge_ != null else find_bridge()


static func find_bridge() -> Object:
	return Engine.get_singleton(SINGLETON) if Engine.has_singleton(SINGLETON) else null


## Not `has_method`: the Android JNI singleton answers calls, but Object.has_method does not see its Java methods.
func has_bridge() -> bool:
	if bridge == null:
		return false
	var v: Variant = bridge.call("bridgeVersion")
	return v is int and int(v) >= BRIDGE_VERSION


## A Google Cloud OAuth client id ("<number>-<hash>.apps.googleusercontent.com"). Public value, not a secret.
static func valid_client_id(id: String) -> bool:
	return id.ends_with(CLIENT_ID_SUFFIX) and id.length() > CLIENT_ID_SUFFIX.length() + 5 \
			and not id.contains(" ") and not id.contains("<")


static func raw_nonce() -> String:
	return Crypto.new().generate_random_bytes(32).hex_encode()


## What Google receives (lowercase hex SHA-256 of the raw nonce, the format Supabase checks).
static func hashed_nonce(raw: String) -> String:
	return raw.sha256_text()


func busy() -> bool:
	return _done.is_valid()


func request(web_client_id: String, hashed: String, done: Callable) -> void:
	if not has_bridge():
		done.call({"ok": false, "error": "no_bridge", "detail": ""})
		return
	if busy():
		done.call({"ok": false, "error": "busy", "detail": ""})
		return
	if not bridge.is_connected("google_id_token", _on_token):
		bridge.connect("google_id_token", _on_token)
		bridge.connect("google_failed", _on_failed)
	_done = done
	bridge.call("signIn", web_client_id, hashed)


func cancel() -> void:
	if busy() and bridge != null:
		bridge.call("cancel")                    # the answer comes back as google_failed("cancelled")


## "Sair": the Google sheet forgets the chosen account (next login asks again).
func sign_out() -> void:
	if has_bridge():
		bridge.call("signOut")


func _on_token(id_token: String) -> void:
	_finish({"ok": id_token != "", "id_token": id_token, "error": "" if id_token != "" else "bad_credential",
			"detail": ""})


func _on_failed(code: String, detail: String) -> void:
	_finish({"ok": false, "error": code, "detail": detail})


func _finish(res: Dictionary) -> void:
	var done: Callable = _done
	_done = Callable()
	if done.is_valid():
		done.call(res)
