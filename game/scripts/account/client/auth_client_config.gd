class_name AuthClientConfig
extends RefCounted
## T-456: where the GAME (client) finds the Supabase project: URL + PUBLISHABLE key only. The publishable key is public
## (RLS protects every table), but it still stays out of Git: it comes, in this order, from
##   1. environment variables SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY (PC, development);
##   2. user://account_client.json (dropped by hand on a device);
##   3. res://data/account/client_config.json (gitignored; *.json goes into the APK/exe export).
## Template: res://data/account/client_config.example.json. A SECRET key is refused (never in the client).
## Without a valid config the game keeps working: guest only, offline (no Supabase).
## summary() is safe to print: it never contains a key.

const RES_PATH := "res://data/account/client_config.json"
const USER_PATH := "user://account_client.json"

var url: String = ""
var publishable_key: String = ""
## Android "Entrar com Google" (T-457): "native" (default: the phone's Google sheet through the GdmGoogleSignIn plugin;
## falls back to the browser when this build has no plugin, the web client id is missing or the native login fails),
## "browser" (always the system browser + local return) or "off".
var android_google: String = "native"
## Google Cloud OAuth client id of type "Web application" (the one in Supabase > Google provider), used by the native
## Android login as serverClientId: "<number>-<hash>.apps.googleusercontent.com". Public value, not a secret.
var google_web_client_id: String = ""
## Local return of the browser login (PC/Android "browser"): http://127.0.0.1:<port>/auth/<nonce>. Each port must be
## in Supabase > Authentication > URL Configuration > Redirect URLs as http://127.0.0.1:<port>/**.
var callback_ports: Array[int] = [47365, 47366]
var source: String = "none"
var refused: String = ""                  # why the config was refused ("" = not refused)


static func load_default() -> AuthClientConfig:
	var env := func(n: String) -> String: return OS.get_environment(n)
	return from_sources(env, _read_json(USER_PATH), _read_json(RES_PATH))


## Testable: `env` = Callable(name) -> String; `user_cfg`/`res_cfg` = parsed JSON (or {}).
static func from_sources(env: Callable, user_cfg: Dictionary, res_cfg: Dictionary) -> AuthClientConfig:
	var c := AuthClientConfig.new()
	var e_url: String = String(env.call("SUPABASE_URL")).strip_edges()
	var e_key: String = String(env.call("SUPABASE_PUBLISHABLE_KEY")).strip_edges()
	if e_url != "" and e_key != "":
		c._apply({"url": e_url, "publishable_key": e_key}, "env")
		c._apply_extras(res_cfg)
		c._apply_extras(user_cfg)
	elif _has_keys(user_cfg):
		c._apply(user_cfg, "user")
	elif _has_keys(res_cfg):
		c._apply(res_cfg, "res")
	return c


static func _has_keys(d: Dictionary) -> bool:
	return String(d.get("url", "")) != "" and String(d.get("publishable_key", "")) != ""


func _apply(d: Dictionary, src: String) -> void:
	url = String(d.get("url", "")).strip_edges().trim_suffix("/")
	publishable_key = String(d.get("publishable_key", "")).strip_edges()
	source = src
	_apply_extras(d)
	refused = _check_key(publishable_key)
	if refused == "" and not (url.begins_with("https://") or AccountConfig.is_local_test_url(url)):
		refused = "url"
	if refused != "":
		publishable_key = ""                  # never keep a refused key in memory


func _apply_extras(d: Dictionary) -> void:
	var mode: String = String(d.get("android_google", android_google)).to_lower()
	if mode in ["browser", "native", "off"]:
		android_google = mode
	google_web_client_id = String(d.get("google_web_client_id", google_web_client_id)).strip_edges()
	var ports: Variant = d.get("callback_ports", null)
	if ports is Array and not (ports as Array).is_empty():
		var out: Array[int] = []
		for p in ports as Array:
			if int(p) >= 1024 and int(p) <= 65535:
				out.append(int(p))
		if not out.is_empty():
			callback_ports = out


## "" = acceptable public key. A secret key (sb_secret_ or a service_role JWT) is refused on purpose.
static func _check_key(k: String) -> String:
	if k.begins_with("sb_secret_"):
		return "secret_key"
	if k.begins_with("eyJ"):
		var parts: PackedStringArray = k.split(".")
		if parts.size() == 3:
			var claims: Variant = JSON.parse_string(JwkKey.b64url_decode(parts[1]).get_string_from_utf8())
			if claims is Dictionary and String((claims as Dictionary).get("role", "")) == "service_role":
				return "secret_key"
	return ""


func ready() -> bool:
	return refused == "" and url != "" and publishable_key != ""


func auth_url() -> String:
	return url + "/auth/v1"


## T-542: the database API (PostgREST) of the same project; the player's token + RLS decide what it may do.
func rest_url() -> String:
	return url + "/rest/v1"


## Safe to print (no key).
func summary() -> String:
	if refused == "secret_key":
		return "conta (cliente): RECUSADA, a configuracao tem a chave SECRETA (use a publicavel sb_publishable_...)"
	if not ready():
		return "conta (cliente): sem configuracao do Supabase (so convidado offline)"
	return "conta (cliente): %s (origem %s, chave publicavel definida)" % [url, source]


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
