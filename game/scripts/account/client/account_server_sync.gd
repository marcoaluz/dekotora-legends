class_name AccountServerSync
extends RefCounted
## T-456: what the game tells an ACCOUNT server (T-454) after s_welcome, through c_action (protocol 35 unchanged):
## - the account is not onboarded yet and this device finished the sign-up -> "account_onboard" with the choices
##   saved at the end of the sign-up (AccountState.onboard) and the newest name;
## - already onboarded and a name change is waiting -> "account_rename" (the server applies the 30-day rule).
## `send` = Callable(action: String, arg: String).


static func on_account(state: AccountState, acc: Dictionary, gs: Node, current_name: String, send: Callable) -> void:
	if not state.onboarding_done:
		return
	if bool(acc.get("onboarded", false)):
		send_rename(state, true, send)
		return
	var msg: Dictionary = state.onboard.duplicate()
	if msg.is_empty():
		msg = OnboardingChoice.payload(gs, current_name, false)
	if NameRules.check(current_name) == "":
		msg["name"] = NameRules.clean(current_name)          # the name may have changed after the sign-up
	send.call("account_onboard", JSON.stringify(msg))
	state.pending_rename = ""                                # the sign-up already carries the newest name
	state.save_state()


static func send_rename(state: AccountState, can_send: bool, send: Callable) -> void:
	if not can_send or state.pending_rename == "":
		return
	send.call("account_rename", JSON.stringify({"name": state.pending_rename}))
	state.pending_rename = ""
	state.save_state()
