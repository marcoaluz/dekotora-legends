class_name AccountActions
extends RefCounted
## T-456: the account actions a logged player sends through the existing c_action (same protocol 35, no new RPC):
##   account_onboard  {name, protagonist, cab, body, cab_paint, body_paint, apply}  -> srv_complete_onboarding
##   account_rename   {name}                                                       -> srv_set_display_name
## The name passes NameRules here (the database only checks length and dangerous characters). With `apply`, a fresh
## sign-up also sets the character, cab, first truck and colours on the server profile (same GameState rules as the
## garage: colour only if free at this Fame, paid cab never) and the profile goes back with s_profile.
## Only a server in account mode handles these (ServerAccounts.on_action); the client only sends them to such a server.

const NAMES: Array[String] = ["account_onboard", "account_rename"]

var acc: ServerAccounts


func _init(acc_: ServerAccounts) -> void:
	acc = acc_


static func handles(action: String) -> bool:
	return action in NAMES


func run(peer: int, action: String, arg: String) -> void:
	var user: String = acc.user_of(peer)
	if user == "":
		return
	if action == "account_onboard":
		var c: Dictionary = OnboardingChoice.parse(arg)
		if c.is_empty():
			_error(peer, "bad_choice")
			return
		if not _name_ok(peer, String(c["name"])):
			return
		acc.service.api.call_srv("srv_complete_onboarding", {"p_user": user, "p_name": c["name"],
				"p_protagonist": c["protagonist"], "p_cab": c["cab"], "p_body": c["body"]},
				_on_onboarded.bind(peer, user, c))
		return
	var d: Variant = JSON.parse_string(arg) if arg.length() <= 512 else null
	var name: String = NameRules.clean(String((d as Dictionary).get("name", ""))) if d is Dictionary else ""
	if not _name_ok(peer, name):
		return
	acc.service.api.call_srv("srv_set_display_name", {"p_user": user, "p_name": name, "p_force": false},
			_on_renamed.bind(peer, user, name))


## T-496: a name change the GAME server already accepted (VipActions "name_change": the wait of 30 days / VIP 7 days and
## the gems were checked against its profile) goes to the database without the database's own 30-day rule (p_force).
func force_rename(peer: int, name: String) -> void:
	var user: String = acc.user_of(peer)
	if user == "" or NameRules.check(name) != "":
		return
	acc.service.api.call_srv("srv_set_display_name", {"p_user": user, "p_name": name, "p_force": true},
			_on_renamed.bind(peer, user, name))


func _name_ok(peer: int, name: String) -> bool:
	var why: String = NameRules.check(name)
	if why == "":
		return true
	acc._send(peer, "s_error", [Tr.t("account.name_refused", [Tr.t("account.name_why." + why)])])
	return false


func _on_onboarded(r: Dictionary, peer: int, user: String, c: Dictionary) -> void:
	var e: String = AccountService._rpc_error(r)
	if e == "already_onboarded":
		return                                        # sent twice (reconnect): the first one counted
	if e != "":
		_error(peer, e)
		return
	print("[servidor] conta: cadastro de %s concluido (%s, %s)" % [user.substr(0, 8), c["cab"], c["body"]])
	_shown_name(peer, user, String(c["name"]))
	if not bool(c["apply"]):
		return
	var gs: Node = acc.store.get_profile(user)
	gs.set_protagonist(String(c["protagonist"]))
	if gs.body_owned(String(c["body"])):
		gs.select_body(String(c["body"]))
	if not OnboardingChoice.is_premium_cab(String(c["cab"])):
		gs.select_cab(String(c["cab"]))
	if String(c["cab_paint"]) != "":
		gs.set_paint("cab", String(c["cab_paint"]))       # refused (no change) when the colour asks for Fame
	if String(c["body_paint"]) != "":
		gs.set_paint("body", String(c["body_paint"]))
	acc.mark_dirty(user)
	acc._send(peer, "s_profile", [JSON.stringify(gs.profile)])


func _on_renamed(r: Dictionary, peer: int, user: String, name: String) -> void:
	var e: String = AccountService._rpc_error(r)
	if e != "":
		_error(peer, e)
		return
	_shown_name(peer, user, name)


func _shown_name(peer: int, user: String, name: String) -> void:
	if acc.on_logged_in.is_valid():
		acc.on_logged_in.call(peer, user, name.substr(0, 16))


func _error(peer: int, code: String) -> void:
	var key: String = "account.server_error." + code
	var text: String = Tr.t(key)
	acc._send(peer, "s_error", [text if text != key else Tr.t("account.server_error", [code])])
