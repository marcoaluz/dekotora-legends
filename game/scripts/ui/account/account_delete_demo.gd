class_name AccountDeleteDemo
extends RefCounted
## T-542, debug captures only: `-- --screen=options --options-tab=account --account-demo=<step>` puts the Account
## autoload on a DEMO state (user://account/demo/, a fake session and a fake Supabase that never touches the network)
## and opens the step. Steps: guest | google (the rows), ask (danger dialog), done (request recorded), wipe (erase the
## progress too?), offline (no connection), pending (rows while pending), left (rows after leaving), credits.
## Release builds ignore it. The real account files and client_config.json are never used.

const DIR := "user://account/demo/"
const CODE := "K7M2Q9XA"

static var _prepared: bool = false
static var _opened: bool = false


static func step() -> String:
	if not OS.is_debug_build():
		return ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--account-demo="):
			return a.substr(15)
	return ""


static func prepare(acc: Node) -> void:
	var s: String = step()
	if s == "" or _prepared:
		return
	_prepared = true
	DirAccess.make_dir_recursive_absolute(DIR)
	DirAccess.remove_absolute(DIR + "state.json")
	var st := AccountState.new(DIR + "state.json")
	st.welcome_done = true
	st.onboarding_done = true
	st.mode = "google" if s == "google" else "guest"
	st.friend_code = CODE
	st.save_state()
	var ses := AuthSession.new()
	ses.access_token = "demo-access"
	ses.refresh_token = "demo-refresh"
	ses.expires_at = Time.get_unix_time_from_system() + 3600.0
	ses.user_id = "00000000-0000-0000-0000-000000000542"
	ses.anonymous = s != "google"
	ses.provider = "anonymous" if ses.anonymous else "google"
	ses.display_name = "" if ses.anonymous else "Rafaela Lima"
	SessionStore.new(DIR).save(ses)
	var http := HttpQueue.new()
	http.fake = func(r: Dictionary) -> Dictionary: return answer(r, s)
	var cfg: AuthClientConfig = AuthClientConfig.from_sources(func(n: String) -> String:
		return {"SUPABASE_URL": "https://example-ref.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_DEMO_ONLY"
			}.get(n, ""), {}, {})
	acc.set("active", false)
	acc.set("demo", true)
	acc.call("setup", cfg, AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)
	var state: AccountState = acc.get("state")
	if s in ["pending", "left"]:
		state.deletion_after = Time.get_unix_time_from_system() + 7.0 * 86400.0
		state.deletion_kind = "guest"
		state.save_state()
	if s == "left":
		AccountDeletion.leave(acc, false)


## The fake Supabase of the captures (same answers as PostgREST).
static func answer(r: Dictionary, s: String) -> Dictionary:
	if s == "offline":
		return HttpQueue.response(false, 0, "", "connect")
	var url: String = String(r["url"])
	var now: String = Time.get_datetime_string_from_system(true) + "+00:00"
	var later: String = Time.get_datetime_string_from_unix_time(int(Time.get_unix_time_from_system()) + 7 * 86400) + "+00:00"
	if url.ends_with("/rpc/request_account_deletion"):
		return HttpQueue.response(true, 200, JSON.stringify({"ok": true, "requested_at": now, "delete_after": later}), "")
	if url.ends_with("/rpc/cancel_account_deletion"):
		return HttpQueue.response(true, 200, JSON.stringify({"ok": true, "canceled": true}), "")
	if url.contains("/player_profiles?"):
		return HttpQueue.response(true, 200, JSON.stringify([{"friend_code": CODE}]), "")
	if url.contains("/account_deletion_requests?"):
		var rows: Array = [{"requested_at": now}] if s == "pending" else []
		return HttpQueue.response(true, 200, JSON.stringify(rows), "")
	return HttpQueue.response(false, 404, "{}", "http_404")


static func open_step(p: OptionsPanel, acc: Node) -> void:
	var s: String = step()
	if s == "" or _opened:
		return
	_opened = true
	var end := func(_what: String) -> void: pass
	match s:
		"ask":
			AccountDeleteDialogs.ask.call_deferred(p, acc, end)
		"done", "wipe":
			var st: AccountState = acc.get("state")
			st.deletion_after = Time.get_unix_time_from_system() + 7.0 * 86400.0
			if s == "done":
				AccountDeleteDialogs.done.call_deferred(p, acc, end)
			else:
				AccountDeleteDialogs.confirm_wipe.call_deferred(p, acc, end)
		"offline":
			AccountDeleteDialogs.offline.call_deferred(p, acc)
		"credits":
			CreditsView.open.call_deferred(p)
		_:
			p.get_tree().create_timer(0.6).timeout.connect(func() -> void:
				var k: Control = p.find_child("DeleteMessage", true, false) as Control
				if k != null and is_instance_valid(p):
					(p.ui["scroll"] as ScrollContainer).ensure_control_visible(k))
