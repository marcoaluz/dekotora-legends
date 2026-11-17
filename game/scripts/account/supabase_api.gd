class_name SupabaseApi
extends RefCounted
## T-454: the few Supabase endpoints the dedicated server uses, on top of HttpQueue (non-blocking).
## Each `done` receives HttpQueue.response(). The user id is checked as a UUID before going into any URL.
##   call_srv(fn, args) POST /rest/v1/rpc/<fn>     (srv_* functions; only the secret key can run them)
##   get_save(user)   GET  /rest/v1/player_saves (the save JSON; srv_get_account only returns its rev)
##   get_jwks()       GET  /auth/v1/.well-known/jwks.json (public keys, no key needed)
##   get_user(token)  GET  /auth/v1/user          (remote token check, --account-verify=remote)

var cfg: AccountConfig
var http: HttpQueue


func _init(cfg_: AccountConfig, http_: HttpQueue) -> void:
	cfg = cfg_
	http = http_


func call_srv(fn: String, args: Dictionary, done: Callable) -> void:
	if not fn.begins_with("srv_") or not fn.is_valid_ascii_identifier():
		done.call(HttpQueue.response(false, 0, "", "bad_function"))
		return
	http.request(HTTPClient.METHOD_POST, "%s/rest/v1/rpc/%s" % [cfg.url, fn], cfg.server_headers(),
			JSON.stringify(args), done)


func get_save(user: String, done: Callable) -> void:
	if not JwtVerifier.is_uuid(user):
		done.call(HttpQueue.response(false, 0, "", "bad_user"))
		return
	var url: String = "%s/rest/v1/player_saves?select=rev,save_version,profile&user_id=eq.%s" % [cfg.url, user]
	http.request(HTTPClient.METHOD_GET, url, cfg.server_headers(), "", done)


func get_jwks(done: Callable) -> void:
	http.request(HTTPClient.METHOD_GET, cfg.url + "/auth/v1/.well-known/jwks.json",
			PackedStringArray(["Accept: application/json"]), "", done)


func get_user(access_token: String, done: Callable) -> void:
	if access_token.length() > JwtVerifier.MAX_TOKEN_LENGTH or access_token.contains("\n"):
		done.call(HttpQueue.response(false, 0, "", "malformed"))
		return
	http.request(HTTPClient.METHOD_GET, cfg.url + "/auth/v1/user", cfg.user_headers(access_token), "", done)
