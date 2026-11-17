class_name AccountConfig
extends RefCounted
## T-454: the "account mode" switch of the dedicated server and where its Supabase settings come from.
## OFF by default: without `--account=on` the server behaves exactly as before (player code + JSON profiles).
## The keys come ONLY from environment variables of the server machine, never from the repository or the APK:
##   SUPABASE_URL                 https://<ref>.supabase.co
##   SUPABASE_SECRET_KEY          sb_secret_... (or the legacy service_role JWT): calls the srv_* functions
##   SUPABASE_PUBLISHABLE_KEY     optional, only for --account-verify=remote (defaults to the secret key)
## Arguments (after `--`): --account=on|off, --account-verify=jwks|remote.
## summary() is safe to print: it never contains a key.

var enabled: bool = false
var url: String = ""
var secret_key: String = ""
var public_key: String = ""
var verify_mode: String = "jwks"         # jwks = local signature check (ES256); remote = GET /auth/v1/user per login


## `env` = Callable(name: String) -> String (OS.get_environment in the server, a Dictionary lookup in tests).
static func from_sources(args: PackedStringArray, env: Callable) -> AccountConfig:
	var c := AccountConfig.new()
	for a in args:
		if a.begins_with("--account="):
			c.enabled = a.substr(10).to_lower() in ["on", "1", "true", "yes"]
		elif a.begins_with("--account-verify="):
			c.verify_mode = a.substr(17).to_lower()
	if not c.enabled:
		return c
	c.url = String(env.call("SUPABASE_URL")).strip_edges().trim_suffix("/")
	c.secret_key = String(env.call("SUPABASE_SECRET_KEY")).strip_edges()
	c.public_key = String(env.call("SUPABASE_PUBLISHABLE_KEY")).strip_edges()
	return c


static func from_os() -> AccountConfig:
	return from_sources(OS.get_cmdline_user_args(), func(n: String) -> String: return OS.get_environment(n))


func issuer() -> String:
	return url + "/auth/v1"


## Empty = ready to use. Messages in Portuguese (server console, read by Marco).
func problems() -> PackedStringArray:
	var out := PackedStringArray()
	if not enabled:
		return out
	if not (url.begins_with("https://") and url.length() >= 12) and not is_local_test_url(url):
		out.append("SUPABASE_URL ausente ou sem https:// (ex.: https://<ref>.supabase.co)")
	if secret_key == "":
		out.append("SUPABASE_SECRET_KEY ausente (Supabase > Settings > API Keys > Secret keys)")
	elif secret_key.begins_with("sb_publishable_"):
		out.append("SUPABASE_SECRET_KEY tem a chave PUBLICAVEL; o servidor precisa da secreta (sb_secret_...)")
	if not (verify_mode in ["jwks", "remote"]):
		out.append("--account-verify deve ser jwks ou remote")
	return out


## Plain http is accepted only for the fake Supabase of tools/net_test.sh (ACCOUNT=1) on this same machine.
static func is_local_test_url(u: String) -> bool:
	return u.begins_with("http://127.0.0.1:") or u.begins_with("http://localhost:")


## Safe to print (no key, only whether it is set).
func summary() -> String:
	if not enabled:
		return "modo conta: desligado"
	return "modo conta: LIGADO (%s, verificacao %s, chave secreta %s)" % [
		url, verify_mode, "definida" if secret_key != "" else "AUSENTE"]


## Headers for the srv_* calls. New `sb_secret_` keys go only in `apikey`; the legacy service_role JWT also as Bearer.
func server_headers() -> PackedStringArray:
	var h := PackedStringArray(["apikey: " + secret_key, "Content-Type: application/json", "Accept: application/json"])
	if secret_key.begins_with("eyJ"):
		h.append("Authorization: Bearer " + secret_key)
	return h


func user_headers(access_token: String) -> PackedStringArray:
	var k: String = public_key if public_key != "" else secret_key
	return PackedStringArray(["apikey: " + k, "Authorization: Bearer " + access_token, "Accept: application/json"])
