extends Node
## Account (autoload, T-456): the player's Supabase account on THIS device (E2 part 2 of docs/CONTA_LOJA.md).
## - Guest = anonymous Supabase user (created in the background; offline it waits and the game plays as always).
## - Google = GoogleLogin (Android: native sheet, T-457; PC/fallback: browser); a guest links Google keeping the same user id (linkIdentity).
## - Keeps the session encrypted (SessionStore), renews the 1 h token before it ends and fills Net.access_token right
##   before every c_hello (Net.hello_gate), so an account server (T-454) recognises the player.
## - After an account server says "not onboarded", sends the sign-up choices (c_action "account_onboard").
## Login is NEVER required: without config, without internet or without an answer the game runs offline as before.
## Inert (no network, no timers) in the dedicated server, the bot client and headless runs (tests use setup()).

signal changed                            # session / mode changed (Options > Conta refreshes)

const REFRESH_MARGIN_S: float = 300.0     # renew when less than 5 min are left
const CHECK_EVERY_S: float = 30.0
const HELLO_WAIT_S: float = 3.0           # the connection never waits longer than this for the account

var cfg: AuthClientConfig = AuthClientConfig.new()
var state: AccountState = AccountState.new()
var store: SessionStore = SessionStore.new()
var session: AuthSession = null
var http: HttpQueue
var auth: SupabaseAuth
var google: GoogleLogin
var deletion: AccountDeletion             # T-542: Excluir conta (request / cancel / friend code)
var now_unix: Callable = func() -> float: return Time.get_unix_time_from_system()
var active: bool = false                  # false = no automatic network (refresh timer, background guest sign-up)
var last_error: String = ""
## How account actions reach the server (tests replace it): Callable(action: String, arg: String).
var send_action: Callable = func(action: String, arg: String) -> void:
	get_node("/root/Net").rpc_id(1, "c_action", action, arg)
var manual: bool = false                  # tests: a second instance that never touches Net nor the real files
var demo: bool = false                    # -- --onboarding: demo state/profile; the real name in Settings is kept

var _refreshing: bool = false
var _google_cancelled: bool = false
var _signing_up: bool = false
var _waiters: Array[Callable] = []        # Callable(ok: bool) waiting for a refresh / guest sign-up
var _check_acc: float = 0.0


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if manual or "--server" in args or "--bot-client" in args:
		return
	setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)
	active = DisplayServer.get_name() != "headless"
	var net: Node = _auto("Net")
	if net != null:
		net.set("hello_gate", before_hello)
		net.account_received.connect(_on_account_received)
	if active:
		print(cfg.summary())
		ensure_fresh(func(_ok: bool) -> void: pass)


func setup(cfg_: AuthClientConfig, state_: AccountState, store_: SessionStore, http_: HttpQueue) -> void:
	cfg = cfg_
	state = state_
	store = store_
	if http != null:
		http.queue_free()
	http = http_ if http_ != null else HttpQueue.new()
	if http.get_parent() == null:
		http.name = "AccountHttp"
		add_child(http)
	auth = SupabaseAuth.new(cfg, http)
	auth.now_unix = now_unix
	deletion = AccountDeletion.new(cfg, http)
	if google != null:
		google.queue_free()
	google = GoogleLogin.new()
	google.name = "GoogleLogin"
	google.setup(cfg, auth)
	google.page_text = Tr.t("account.browser_done")
	add_child(google)
	state.load_state()
	session = store.load_session()
	_sync_token()


# ---------------------------------------------------------------- queries

func online_ready() -> bool:
	return cfg.ready()


func is_google() -> bool:
	return session != null and not session.anonymous


## "google" | "guest" (with a Supabase session) | "local" (guest only on this device: no config/no internet yet).
func kind() -> String:
	if is_google():
		return "google"
	return "guest" if session != null else "local"


## T-521: name shown on the title screen for a Google account ("" = guest or unknown: the title uses the driver name).
func display_name() -> String:
	return session.display_name if is_google() else ""


## The first opening is still pending (a sign-up left in the middle comes back at its first step, without the welcome).
func needs_welcome() -> bool:
	return not state.onboarding_done


func token() -> String:
	return session.access_token if session != null and session.expires_in(now_unix.call()) > 0.0 else ""


# ---------------------------------------------------------------- choices of the player

func play_as_guest() -> void:
	if state.mode == "":
		state.mode = "guest"
	state.welcome_done = true
	state.save_state()
	if session == null and cfg.ready() and LegalGate.online_ok() and not state.no_cloud:   # T-541 minors; T-542 deleted
		_sign_up_guest()
	changed.emit()


## Google login, or guest -> Google (same account). done({"ok": bool, "error": code}).
## T-554: a new tap replaces an attempt left waiting in the browser. "already_linked" while linking is not the end:
## see _use_existing_google.
func sign_in_google(done: Callable) -> void:
	if google.busy():
		google.cancel()
	_google_cancelled = false
	var link: String = token() if session != null and session.anonymous else ""
	google.start(link, func(r: Dictionary) -> void:
		if link != "" and not bool(r["ok"]) and String(r["error"]) == "already_linked":
			_use_existing_google(done)
		else:
			_end_google(r, done))


## T-554: Supabase links the identity BEFORE sending the player back, so an attempt that never reached the game (closed,
## cancelled) leaves the account linked on the server only. 1) renew this session: no longer anonymous = that was it.
## 2) Still a guest = the Google account belongs to another user (another device, an older guest): sign in to it. The
## game progress lives on the device, so nothing is lost; the abandoned guest user holds nothing.
func _use_existing_google(done: Callable) -> void:
	auth.refresh(session.refresh_token, func(r: Dictionary) -> void:
		if bool(r["ok"]):
			var s: AuthSession = r["session"]
			_set_session(s)                          # the refresh token rotated: it must be stored
			if not s.anonymous:
				_end_google(r, done)
				return
		if _google_cancelled:
			_end_google({"ok": false, "error": "cancelled"}, done)
			return
		google.start("", func(r2: Dictionary) -> void: _end_google(r2, done)))


func _end_google(r: Dictionary, done: Callable) -> void:
	last_error = "" if bool(r["ok"]) else String(r["error"])
	if bool(r["ok"]):
		state.welcome_done = true
		_set_session(r["session"])
	if active and last_error != "cancelled":      # T-551: the PC login ends in the browser: bring the game back
		AccountLinked.come_back(get_window())
	done.call({"ok": bool(r["ok"]), "error": last_error})
	if active and bool(r["ok"]):                  # T-551: one place for every screen that signs in
		AccountLinked.announce(display_name())


## T-457: the phone's own Google sheet will be used (Android, plugin in this build, web client id configured).
func google_native() -> bool:
	return google != null and google.native_ready()


func cancel_google() -> void:
	_google_cancelled = true
	google.cancel()


## -- --onboarding (debug): a separate state and session store, so the real ones of this device stay untouched.
func use_demo() -> void:
	demo = true
	DirAccess.make_dir_recursive_absolute("user://account/demo/")
	DirAccess.remove_absolute("user://account/demo/state.json")
	setup(cfg, AccountState.new("user://account/demo/state.json"), SessionStore.new("user://account/demo/"), null)


## Leaves the Google account on this device (the progress here stays; next online play = new guest).
func sign_out() -> void:
	forget_session(false)


## Forgets the session of THIS device (nothing changes on the server). `no_cloud` (T-542, after "Excluir conta"):
## no automatic guest account is created again until the player signs in with Google on purpose.
func forget_session(no_cloud: bool) -> void:
	google.forget()
	store.clear()
	session = null
	state.mode = "guest"
	state.no_cloud = no_cloud or state.no_cloud
	state.save_state()
	_sync_token()
	changed.emit()


## T-542: the player deleted the account on this device (no guest account in the background, no Google reminder).
func cloud_declined() -> bool:
	return state.no_cloud and session == null


## T-542: "Excluir conta" (AccountDeletion). done({"ok": bool, "error": code, ...}).
func request_deletion(done: Callable) -> void:
	deletion.request(self, done)


func cancel_deletion(done: Callable) -> void:
	deletion.cancel(self, done)


func fetch_account_info(done: Callable) -> void:
	deletion.info(self, done)


## After the request: ends the session here; the local progress only goes if the player chose it (default: kept).
func leave_after_deletion(wipe_local: bool) -> void:
	AccountDeletion.leave(self, wipe_local)


## End of the sign-up: the name goes to Settings and the choices wait for the account server.
func finish_onboarding(name: String) -> void:
	var settings: Node = _auto("Settings")
	if settings != null and NameRules.check(name) == "" and not demo and not manual:
		settings.set("player_name", NameRules.clean(name))
		settings.call("save_settings")
	_end_signup(name, true)


## A player who already had a profile: only the account is recorded on the server (the truck is not touched).
func mark_returning_done() -> void:
	var settings: Node = _auto("Settings")
	_end_signup(String(settings.get("player_name")) if settings != null else "", false)


func _end_signup(name: String, apply: bool) -> void:
	var gs: Node = _auto("GameState")
	state.onboard = OnboardingChoice.payload(gs, name, apply) if gs != null else {}
	state.onboarding_done = true
	state.welcome_done = true
	state.save_state()
	changed.emit()


## Name change after the sign-up: "" = ok (local now; the account server applies its 30-day rule), else NameRules code.
func rename(name: String) -> String:
	var why: String = NameRules.check(name)
	if why != "":
		return why
	var settings: Node = _auto("Settings")
	if settings != null and not demo and not manual:
		settings.set("player_name", NameRules.clean(name))
		settings.call("save_settings")
	if state.onboarding_done:
		state.pending_rename = NameRules.clean(name)
		state.save_state()
		_send_pending_rename()
	return ""


# ---------------------------------------------------------------- session upkeep

## Makes sure the token is usable (refresh / guest sign-up when needed). done(ok: bool); never blocks.
func ensure_fresh(done: Callable) -> void:
	if not cfg.ready():
		done.call(false)
		return
	if session == null:
		if state.mode == "guest" and state.welcome_done and LegalGate.online_ok() and not state.no_cloud:
			_waiters.append(done)
			_sign_up_guest()
		else:
			done.call(false)
		return
	if session.expires_in(now_unix.call()) > REFRESH_MARGIN_S:
		done.call(true)
		return
	_waiters.append(done)
	if _refreshing:
		return
	_refreshing = true
	auth.refresh(session.refresh_token, func(r: Dictionary) -> void:
		_refreshing = false
		if bool(r["ok"]):
			_set_session(r["session"])
		elif String(r["error"]) == "refresh_dead":
			push_warning("conta: a sessao expirou; entre de novo (%s)" % (session.describe() if session != null else "-"))
			store.clear()
			session = null
			_sync_token()
			changed.emit()
		_flush(bool(r["ok"])))


func _sign_up_guest() -> void:
	if _signing_up:
		return
	_signing_up = true
	auth.sign_in_anonymous(func(r: Dictionary) -> void:
		_signing_up = false
		if bool(r["ok"]):
			_set_session(r["session"])
		else:
			last_error = String(r["error"])
		_flush(bool(r["ok"])))


func _flush(ok: bool) -> void:
	var w: Array[Callable] = _waiters
	_waiters = []
	for cb in w:
		cb.call(ok)


func _set_session(s: AuthSession) -> void:
	if session != null and s.display_name == "" and s.user_id == session.user_id and not s.anonymous:
		s.display_name = session.display_name      # T-521: a refresh answer without the profile keeps the shown name
	session = s
	store.save(s)
	state.mode = "guest" if s.anonymous else "google"
	state.no_cloud = false                     # T-542: a new sign-in on purpose (Google) turns the account back on
	state.save_state()
	_sync_token()
	changed.emit()


func _sync_token() -> void:
	if manual or not is_inside_tree():
		return
	var net: Node = _auto("Net")
	if net != null:
		net.set("access_token", token())


## Net.hello_gate: runs before every c_hello. Waits at most HELLO_WAIT_S for a refresh, then `send` always runs once.
func before_hello(send: Callable) -> void:
	var sent: Array = [false]
	var go := func(_ok: bool) -> void:
		if sent[0]:
			return
		sent[0] = true
		_sync_token()
		send.call()
	if is_inside_tree():
		get_tree().create_timer(HELLO_WAIT_S).timeout.connect(go.bind(false))
	ensure_fresh(go)


func _process(delta: float) -> void:
	if not active or session == null:
		return
	_check_acc += delta
	if _check_acc >= CHECK_EVERY_S:
		_check_acc = 0.0
		ensure_fresh(func(_ok: bool) -> void: pass)


func _notification(what: int) -> void:
	if active and what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_check_acc = CHECK_EVERY_S                 # back from the background: check the token on the next frame


# ---------------------------------------------------------------- account server (T-454)

func _on_account_received(acc: Dictionary) -> void:
	var gs: Node = _auto("GameState")
	if gs != null:
		AccountServerSync.on_account(state, acc, gs, _settings_name(), send_action)


func _send_pending_rename() -> void:
	var net: Node = _auto("Net")
	var ok: bool = net != null and bool(net.get("online")) and not (net.get("account") as Dictionary).is_empty()
	AccountServerSync.send_rename(state, ok, send_action)


## Another autoload by name; works also for an instance outside the tree (tests).
func _auto(n: String) -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null(n) if loop != null else null


func _settings_name() -> String:
	var settings: Node = _auto("Settings")
	return String(settings.get("player_name")) if settings != null else ""
