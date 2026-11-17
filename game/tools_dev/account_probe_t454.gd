extends SceneTree
## T-454: READ-ONLY probe of the server's Supabase connection (creates no user, writes nothing).
##   1. reads the public keys (JWKS) and shows their algorithm;
##   2. with SUPABASE_SECRET_KEY set: srv_get_account of a random UUID that does not exist -> must answer no_profile;
##   3. with --token=<access token>: checks the token locally (JwtVerifier) and says whose it is.
## Usage (repo root, Git Bash):
##   SUPABASE_URL=https://<ref>.supabase.co SUPABASE_SECRET_KEY=... \
##     godot --headless --path game -s res://tools_dev/account_probe_t454.gd [-- --token=eyJ...]
## Never prints a key. Exit code 0 = everything that could be checked passed.

var _cfg: AccountConfig
var _svc: AccountService
var _token: String = ""
var _fails: int = 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--token="):
			_token = a.substr(8)
	var args := PackedStringArray(["--account=on"])
	_cfg = AccountConfig.from_sources(args, func(n: String) -> String: return OS.get_environment(n))
	print("ACCOUNT_PROBE ", _cfg.summary())
	if not _cfg.url.begins_with("https://"):
		print("ACCOUNT_PROBE falta SUPABASE_URL")
		quit(1)
		return
	_svc = AccountService.new()
	_svc.setup(_cfg)
	root.add_child.call_deferred(_svc)
	_start.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		print("ACCOUNT_PROBE tempo esgotado")
		quit(1))


func _start() -> void:
	_svc.api.get_jwks(_on_jwks)                         # HTTPRequest needs the node inside the tree


func _on_jwks(r: Dictionary) -> void:
	var n: int = _svc.verifier.load_jwks(r["json"]) if bool(r["ok"]) else 0
	var algs := PackedStringArray()
	for kid in _svc.verifier.keys:
		algs.append(String(_svc.verifier.keys[kid]["alg"]))
	print("ACCOUNT_PROBE JWKS: HTTP %d, %d chave(s) usavel(is) %s" % [int(r["code"]), n, ", ".join(algs)])
	if n == 0:
		_fails += 1
	if _token != "":
		var v: Dictionary = _svc.verifier.verify(_token, Time.get_unix_time_from_system())
		if bool(v["ok"]):
			print("ACCOUNT_PROBE token OK: sub=%s anonimo=%s" % [v["claims"]["sub"], v["claims"].get("is_anonymous", false)])
		else:
			print("ACCOUNT_PROBE token RECUSADO: ", v["error"])
			_fails += 1
	if _cfg.secret_key == "":
		print("ACCOUNT_PROBE sem SUPABASE_SECRET_KEY: pulei o srv_get_account")
		_end()
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var hex: String = "%08x%08x%08x%08x" % [rng.randi(), rng.randi(), rng.randi(), rng.randi()]
	var ghost: String = "%s-%s-4%s-8%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(13, 3), hex.substr(17, 3), hex.substr(20, 12)]
	_svc.api.call_srv("srv_get_account", {"p_user": ghost}, _on_account)


func _on_account(r: Dictionary) -> void:
	var err: String = AccountService._rpc_error(r)
	print("ACCOUNT_PROBE srv_get_account(UUID inexistente): HTTP %d -> %s" % [int(r["code"]), err if err != "" else "ok?!"])
	if err != "no_profile":
		_fails += 1
	_end()


func _end() -> void:
	print("ACCOUNT_PROBE %s" % ("PASSOU" if _fails == 0 else "FALHOU (%d)" % _fails))
	quit(0 if _fails == 0 else 1)
