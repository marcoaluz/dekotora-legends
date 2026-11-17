extends SceneTree
## T-456: probe of the GAME side against the REAL Supabase (needs the client config: env SUPABASE_URL +
## SUPABASE_PUBLISHABLE_KEY, or game/data/account/client_config.json). Prints no key and no token.
##   godot --headless --path game -s res://tools_dev/account_client_probe_t456.gd            (only checks the config)
##   ... -- --create-guest   creates ONE real anonymous user (a guest), renews its token once and prints the id start.
## The guest made here stays in Authentication > Users (delete it there if you want).

var _http: HttpQueue
var _auth: SupabaseAuth


func _initialize() -> void:
	var cfg: AuthClientConfig = AuthClientConfig.load_default()
	print(cfg.summary())
	if not cfg.ready() or not "--create-guest" in OS.get_cmdline_user_args():
		quit(0 if cfg.ready() else 2)
		return
	_http = HttpQueue.new()
	root.add_child.call_deferred(_http)
	_auth = SupabaseAuth.new(cfg, _http)
	_step1.call_deferred()


func _step1() -> void:
	_auth.sign_in_anonymous(func(r: Dictionary) -> void:
		if not bool(r["ok"]):
			print("CONVIDADO: falhou (%s, HTTP %d)" % [String(r["error"]), int(r["code"])])
			quit(1)
			return
		var s: AuthSession = r["session"]
		print("CONVIDADO: criado %s, token vale %d s" % [s.describe(), int(s.expires_in(Time.get_unix_time_from_system()))])
		_auth.refresh(s.refresh_token, func(r2: Dictionary) -> void:
			if bool(r2["ok"]):
				var s2: AuthSession = r2["session"]
				print("RENOVAR: ok, mesmo usuario = %s" % str(s2.user_id == s.user_id))
				quit(0)
			else:
				print("RENOVAR: falhou (%s)" % String(r2["error"]))
				quit(1)))
