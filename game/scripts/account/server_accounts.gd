class_name ServerAccounts
extends Node
## T-454: account mode of the dedicated server (switch `--account=on`, see AccountConfig). Glue between ServerHost
## and AccountService. What changes when it is ON:
##   - c_hello must carry a Supabase access token; the player code, name and profile the client sends are ignored;
##   - the profile comes only from the database save (P64), the name from player_profiles;
##   - s_welcome gets a 4th argument: the account JSON (name, friend code, role, entitlements, gems...);
##   - every profile change is written back with srv_put_save (compare-and-swap on the save rev);
##   - the test mode (Settings.dev_unlock) is forced OFF in this process.
## Outgoing messages go through `send` = Callable(peer: int, method: String, args: Array), so tests need no network.

const RETRY_S: float = 10.0               # failed saves are tried again at most this often

var service: AccountService
var store: AccountProfileStore
var send: Callable = Callable()
## Called when a login finished: Callable(peer: int, user_id: String, display_name: String).
var on_logged_in: Callable = Callable()

var _pending: Dictionary = {}             # peer -> true (login in progress)
var _peer_user: Dictionary = {}           # peer -> user id
var _rev: Dictionary = {}                 # user id -> rev of the save in the database
var _saving: Dictionary = {}              # user id -> true (srv_put_save in flight)
var _dirty: Dictionary = {}               # user id -> true (changed since the last write)
var _retry_acc: float = 0.0
var _actions: AccountActions = null


## Reads the switch (AccountConfig.from_os) and, when ON, plugs the account mode into the server.
## Returns null when OFF (nothing changes). Bad configuration = the server stops with a clear message.
static func install(host: Node) -> ServerAccounts:
	var cfg: AccountConfig = AccountConfig.from_os()
	if not cfg.enabled:
		return null
	print("[servidor] ", cfg.summary())
	var probs: PackedStringArray = cfg.problems()
	if not probs.is_empty():
		for p in probs:
			push_error("conta: " + p)
		host.get_tree().quit(2)
		return null
	var acc := ServerAccounts.new()
	acc.name = "Accounts"
	acc.setup(cfg)
	acc.send = func(peer: int, method: String, args: Array) -> void:
		host.net().callv("rpc_id", [peer, method] + args)
	acc.on_logged_in = func(peer: int, user: String, shown: String) -> void:
		host.peer_player[peer] = {"code": user, "name": shown}
	host.add_child(acc)
	acc.start()
	return acc


func setup(cfg: AccountConfig, http: HttpQueue = null, store_: AccountProfileStore = null) -> void:
	store = store_ if store_ != null else AccountProfileStore.new()
	service = AccountService.new()
	service.name = "AccountService"
	service.setup(cfg, http)
	add_child(service)
	force_test_mode_off()


func start() -> void:
	service.start()


## The test mode gives infinite money/fame and unlocks everything; online with accounts it must never count.
static func force_test_mode_off() -> void:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var settings: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	if settings != null:
		settings.set("dev_unlock", false)                 # memory only: the server's settings file is not written


func user_of(peer: int) -> String:
	return String(_peer_user.get(peer, ""))


func is_logging_in(peer: int) -> bool:
	return _pending.has(peer)


# ---------------------------------------------------------------- login

func on_hello(peer: int, access_token: String) -> void:
	if access_token == "":
		_send(peer, "s_error", [Tr.t("net.account_required")])
		return
	if _pending.has(peer) or _peer_user.has(peer):
		return                                           # one login per connection
	_pending[peer] = true
	service.login(access_token, _on_login.bind(peer))


func _on_login(r: Dictionary, peer: int) -> void:
	if not _pending.has(peer):
		return                                           # the player left while we were asking the database
	_pending.erase(peer)
	if not bool(r["ok"]):
		print("[servidor] conta: login recusado para o peer %d (%s)" % [peer, String(r["error"])])
		_send(peer, "s_error", [Tr.t("net.account_refused", [String(r["error"])])])
		return
	var user: String = String(r["user_id"])
	var acc: Dictionary = r["account"]
	var save: Dictionary = r["save"]
	var gs: Node
	if _rev.has(user) and (_saving.has(user) or _dirty.has(user)):
		gs = store.get_profile(user)                     # quick reconnect: our newer copy is still being written
	else:
		gs = store.adopt_db_save(user, save.get("profile", {}), String(acc.get("friend_code", "")))
		if gs == null:
			_send(peer, "s_error", [Tr.t("net.account_refused", ["save_unreadable"])])
			return
		_rev[user] = int(save.get("rev", 0))
	_peer_user[peer] = user
	var shown: String = String(acc.get("display_name", "Jogador")).substr(0, 16)
	print("[servidor] conta: %s #%04d entrou (peer %d, %s)" % [shown, int(acc.get("name_tag", 0)), peer,
			"convidado" if bool(r["anonymous"]) else "conta"])
	if on_logged_in.is_valid():
		on_logged_in.call(peer, user, shown)
	_send(peer, "s_welcome", [Protocol.VERSION, peer, JSON.stringify(gs.profile),
			JSON.stringify(client_view(user, bool(r["anonymous"]), acc))])
	if int(_rev[user]) == 0:
		mark_dirty(user)                                 # new account: the first save goes to the database now


## What the client may see of its own account (no internal ids besides its own user id).
static func client_view(user: String, anonymous: bool, acc: Dictionary) -> Dictionary:
	return {
		"user_id": user, "anonymous": anonymous,
		"display_name": String(acc.get("display_name", "")), "name_tag": int(acc.get("name_tag", 0)),
		"friend_code": String(acc.get("friend_code", "")), "role": String(acc.get("role", "player")),
		"status": String(acc.get("status", "active")), "onboarded": bool(acc.get("onboarded", false)),
		"entitlements": acc.get("entitlements", []), "gems": int(acc.get("gems", 0)),
		"deletion_pending": bool(acc.get("deletion_pending", false)),
	}


## T-456: account actions (sign-up, rename) that arrive through c_action. true = handled here.
func on_action(peer: int, action: String, arg: String) -> bool:
	if not AccountActions.handles(action):
		return false
	if _actions == null:
		_actions = AccountActions.new(self)
	_actions.run(peer, action, arg)
	return true


## T-496: the game server accepted a name change (VipActions): the database follows, without its 30-day rule.
func force_rename(peer: int, name: String) -> void:
	if _actions == null:
		_actions = AccountActions.new(self)
	_actions.force_rename(peer, name)


func forget(peer: int) -> void:
	_pending.erase(peer)
	_peer_user.erase(peer)


# ---------------------------------------------------------------- saves

## The server changed this player's profile (action, race result): write it to the database.
func mark_dirty(user: String) -> void:
	if user == "" or not _rev.has(user):
		return
	_dirty[user] = true
	_flush(user)


func _flush(user: String) -> void:
	if _saving.has(user) or not _dirty.has(user):
		return
	_dirty.erase(user)
	_saving[user] = true
	var gs: Node = store.get_profile(user)
	service.put_save(user, int(_rev[user]), gs.profile.duplicate(true), _on_saved.bind(user))


func _on_saved(r: Dictionary, user: String) -> void:
	_saving.erase(user)
	if bool(r["ok"]):
		_rev[user] = int(r["rev"])
		_flush(user)                                     # changed again while writing
		return
	var err: String = String(r["error"])
	if err == "rev_conflict":
		# somebody else wrote this save (another server?): never overwrite it blindly; the next login reloads it
		push_warning("conta: save de %s NAO gravado (rev_conflict: banco %d, servidor %d)" % [user, int(r.get("rev", -1)), int(_rev[user])])
		_rev.erase(user)
		return
	push_warning("conta: save de %s nao gravado (%s); nova tentativa em %d s" % [user, err, int(RETRY_S)])
	_dirty[user] = true


func _process(delta: float) -> void:
	_retry_acc += delta
	if _retry_acc < RETRY_S:
		return
	_retry_acc = 0.0
	for user in _dirty.keys():
		_flush(String(user))


func _send(peer: int, method: String, args: Array) -> void:
	if send.is_valid():
		send.call(peer, method, args)
