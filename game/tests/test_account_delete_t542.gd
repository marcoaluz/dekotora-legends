extends TestCase
## T-542: "Excluir conta" (Google Play rule) in Opções > Conta: the safety cover + danger dialog, the HTTPS call with the
## player's token (request_account_deletion('app')), DESISTIR (cancel_account_deletion), the session ended on this
## device, the local progress KEPT unless the player switches it on (one more confirmation), the age record never
## touched, no new guest account in the background, the offline fallback (page + e-mail), the pending rows, the
## server profile erase by code (ProfileStore.delete_profile) and "Créditos e licenças". Test files + fake HTTP only.

const IN_TREE := true
const DIR := "user://test_account_delete_t542/"
const UID := "00000000-0000-0000-0000-000000000542"

var _acc: Node
var _gs: Node
var _calls: Array[Dictionary] = []
var _offline: bool = false
var _pending_rows: bool = false


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _answer(r: Dictionary) -> Dictionary:
	_calls.append(r)
	if _offline:
		return HttpQueue.response(false, 0, "", "connect")
	var url: String = String(r["url"])
	var later: String = Time.get_datetime_string_from_unix_time(int(Time.get_unix_time_from_system()) + 7 * 86400) + "+00:00"
	if url.ends_with("/rpc/request_account_deletion"):
		return HttpQueue.response(true, 200, JSON.stringify({"ok": true, "requested_at": "2026-12-01T10:00:00+00:00",
				"delete_after": later}), "")
	if url.ends_with("/rpc/cancel_account_deletion"):
		return HttpQueue.response(true, 200, JSON.stringify({"ok": true, "canceled": true}), "")
	if url.contains("/player_profiles?"):
		return HttpQueue.response(true, 200, JSON.stringify([{"friend_code": "K7M2Q9XA"}]), "")
	if url.contains("/account_deletion_requests?"):
		var now: String = Time.get_datetime_string_from_system(true) + "+00:00"
		return HttpQueue.response(true, 200, JSON.stringify([{"requested_at": now}] if _pending_rows else []), "")
	return HttpQueue.response(false, 404, "{}", "http_404")


## A guest (or Google) with a session saved in the test folder and a ready config (fake project, no network).
func _begin(with_session: bool = true, anon: bool = true) -> void:
	_acc = _root().get_node("Account")
	_gs = _root().get_node("GameState")
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	var st := AccountState.new(DIR + "state.json")
	st.welcome_done = true
	st.onboarding_done = true
	st.mode = "guest" if anon else "google"
	st.save_state()
	if with_session:
		var s := AuthSession.new()
		s.access_token = "test-access"
		s.refresh_token = "test-refresh"
		s.expires_at = Time.get_unix_time_from_system() + 3600.0
		s.user_id = UID
		s.anonymous = anon
		s.provider = "anonymous" if anon else "google"
		SessionStore.new(DIR).save(s)
	_calls.clear()
	_offline = false
	_pending_rows = false
	var http := HttpQueue.new()
	http.fake = _answer
	var cfg: AuthClientConfig = AuthClientConfig.from_sources(func(n: String) -> String:
		return {"SUPABASE_URL": "https://example-ref.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEST_ONLY"
			}.get(n, ""), {}, {})
	_acc.setup(cfg, AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)
	_acc.demo = true
	LegalLinks.testing = true
	LegalLinks.test_opened.clear()
	Dialogos.fechar_todos()
	GoogleInvite.reset_session()


func _end() -> void:
	Dialogos.fechar_todos()
	GoogleInvite.reset_session()
	LegalLinks.testing = false
	_acc.demo = false
	_acc.setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)   # back to the real ones
	_gs.new_profile()


func _open() -> OptionsPanel:
	var op := OptionsPanel.new()
	_root().add_child(op)
	op._show("account")
	return op


func _urls() -> Array:
	return _calls.map(func(r: Dictionary) -> String: return String(r["url"]).get_slice("/rest/v1", 1))


func _answer_dialog(id: String) -> void:
	var d: DialogoDekotora = Dialogos.atual()
	if d != null and d.buttons.has(id):
		(d.buttons[id] as Button).pressed.emit()


# ---------------------------------------------------------------- the key, the dialog and the call

func test_key_only_with_a_session_and_friend_code_shown() -> void:
	_begin(true)
	var op: OptionsPanel = _open()
	var key: SafetyKey = op.find_child("DeleteAccount", true, false) as SafetyKey
	check(key != null and key.visible, "guest with a session: EXCLUIR CONTA (tampa de seguranca)")
	var code: Label = op.find_child("FriendCode", true, false) as Label
	check(code != null and code.visible and code.text.contains("K7M2Q9XA"), "friend code read from the server and shown")
	check_eq(_urls(), ["/player_profiles?select=friend_code&limit=1",
			"/account_deletion_requests?select=requested_at&status=eq.pending&limit=1"], "only the own reads (RLS)")
	check(not (op.find_child("CancelDeletion", true, false) as Button).visible, "nothing pending: no Desistir")
	op.free()
	_begin(false)
	op = _open()
	check(not (op.find_child("DeleteAccount", true, false) as SafetyKey).visible, "guest only on this device: no key")
	check(_calls.is_empty(), "and no network")
	op.free()
	_begin(true, false)
	op = _open()
	check((op.find_child("DeleteAccount", true, false) as SafetyKey).visible, "Google account: the key too")
	op.free()
	_end()


func test_cancel_in_the_danger_dialog_sends_nothing() -> void:
	_begin(true)
	var op: OptionsPanel = _open()
	_calls.clear()
	var key: SafetyKey = op.find_child("DeleteAccount", true, false) as SafetyKey
	key.pressed.emit()
	var d: DialogoDekotora = Dialogos.atual()
	check(d != null and d.name == "DeleteAccountConfirm", "1st press: the danger dialog")
	if d != null:
		check(d.text_label.text.contains("7 dias") and d.text_label.text.contains("O que pode ficar"),
				"explains what goes, what may stay and the 7 days")
		check(String(d.spec.get("tom", "")) == "perigo" and d.focus_id == "nao", "danger plate, focus on CANCELAR")
	_answer_dialog("nao")
	check(_calls.is_empty() and key.cover == 0.0, "CANCELAR: no request, cover closed")
	check(_acc.session != null, "still signed in")
	op.free()
	_end()


func test_request_goes_with_the_token_and_shows_the_date() -> void:
	_begin(true)
	var op: OptionsPanel = _open()
	_calls.clear()
	AccountDeleteDialogs.send(op, _acc, func(_w: String) -> void: pass)
	check_eq(_urls(), ["/rpc/request_account_deletion"], "one call")
	var req: Dictionary = _calls[0] if not _calls.is_empty() else {}
	check(String(req.get("url", "")).begins_with("https://example-ref.supabase.co/rest/v1/"), "HTTPS, project API")
	check_eq(JSON.parse_string(String(req.get("body", "{}"))), {"p_via": "app"}, "p_via = app")
	check("Authorization: Bearer test-access" in (req.get("headers", PackedStringArray()) as PackedStringArray),
			"the player's own token")
	check(int(req.get("method", -1)) == HTTPClient.METHOD_POST, "POST")
	var st: AccountState = _acc.state
	check(absf(st.deletion_after - (Time.get_unix_time_from_system() + 7.0 * 86400.0)) < 120.0, "ends in 7 days")
	check_eq(st.deletion_kind, "guest", "kind remembered")
	var d: DialogoDekotora = Dialogos.atual()
	check(d != null and d.name == "DeleteAccountDone", "PEDIDO REGISTRADO")
	if d != null:
		check(d.text_label.text.contains(AccountDeleteDialogs.date_text(st.deletion_after)), "with the date")
		check(d.buttons.has("undo") and d.buttons.has("leave"), "DESISTIR and SAIR DA CONTA")
		var sw: MetalSwitch = d.find_child("Switch", true, false) as MetalSwitch
		check(sw != null and not sw.button_pressed, "erase the progress too: OFF by default")
	op.free()
	_end()


func test_undo_cancels_on_the_server() -> void:
	_begin(true)
	var op: OptionsPanel = _open()
	AccountDeleteDialogs.send(op, _acc, func(_w: String) -> void: pass)
	_calls.clear()
	var got: Array = []
	AccountDeleteDialogs.undo(op, _acc, func(w: String) -> void: got.append(w))
	check_eq(_urls(), ["/rpc/cancel_account_deletion"], "cancel_account_deletion")
	check_eq(got, ["canceled"], "Options hears it")
	check_eq(_acc.state.deletion_after, 0.0, "nothing pending on the device")
	check(_acc.session != null, "still signed in")
	Dialogos.fechar_todos()
	op.free()
	_end()


# ---------------------------------------------------------------- the device after the request

func test_leave_ends_the_session_keeps_progress_and_age() -> void:
	_begin(true)
	var legal: LegalState = LegalGate.use_for_tests(DIR + "legal.json", true)
	LegalGate.declare(5, 1990)
	var age_before: String = FileAccess.get_file_as_string(DIR + "legal.json")
	_gs.profile["money"] = 123456
	var code: String = String(_gs.profile["player_code"])
	var op: OptionsPanel = _open()
	AccountDeleteDialogs.send(op, _acc, func(_w: String) -> void: pass)
	var got: Array = []
	Dialogos.fechar_todos()
	var d: DialogoDekotora = AccountDeleteDialogs.done(op, _acc, func(w: String) -> void: got.append(w))
	(d.buttons["leave"] as Button).pressed.emit()
	check_eq(got, ["left"], "SAIR DA CONTA")
	check(_acc.session == null and not SessionStore.new(DIR).has_file(), "session gone from this device")
	check_eq(String(_acc.kind()), "local", "guest only on this device now")
	check(_acc.state.no_cloud and bool(_acc.cloud_declined()), "no automatic guest account any more")
	check(_acc.state.deletion_after > 0.0, "the date stays on the device (Options shows it)")
	check(int(_gs.profile["money"]) == 123456 and String(_gs.profile["player_code"]) == code, "progress KEPT (default)")
	check(FileAccess.file_exists(DIR + "legal.json") and FileAccess.get_file_as_string(DIR + "legal.json") == age_before,
			"age record untouched")
	check(LegalGate.state().has_age() and legal != null, "age still known (no new age screen)")
	_calls.clear()
	_acc.ensure_fresh(func(_ok: bool) -> void: pass)
	_acc.play_as_guest()
	check(_calls.is_empty(), "no new anonymous sign-up in the background")
	check(not GoogleInvite.wanted(PackedStringArray(), _acc, false), "no Google reminder after deleting")
	var op2: OptionsPanel = _open()
	var pend: Label = op2.find_child("DeletionPending", true, false) as Label
	check(pend != null and pend.visible and pend.text == AccountDeleteUi.pending_text(_acc.state, false),
			"Options: request recorded + date")
	check(not (op2.find_child("DeleteAccount", true, false) as SafetyKey).visible, "no key without a session")
	check_eq((op2.find_child("AccountState", true, false) as Label).text, Tr.t("account.status.declined"),
			"status: no online account here (not 'created when there is internet')")
	op.free()
	op2.free()
	LegalGate.reset_tests()
	_end()


func test_wipe_needs_the_switch_and_one_more_yes() -> void:
	_begin(true)
	_gs.profile["money"] = 777777
	var op: OptionsPanel = _open()
	AccountDeleteDialogs.send(op, _acc, func(_w: String) -> void: pass)
	Dialogos.fechar_todos()
	var got: Array = []
	var d: DialogoDekotora = AccountDeleteDialogs.done(op, _acc, func(w: String) -> void: got.append(w))
	OptionsKit.flip(d.find_child("Switch", true, false) as MetalSwitch)
	(d.buttons["leave"] as Button).pressed.emit()
	check(got.is_empty() and _acc.session != null, "switch on: nothing yet (one more question)")
	Dialogos.fechar_todos()
	var c: DialogoDekotora = AccountDeleteDialogs.confirm_wipe(op, _acc, func(w: String) -> void: got.append(w))
	check(String(c.spec.get("tom", "")) == "perigo", "danger plate")
	(c.buttons["sim"] as Button).pressed.emit()
	check_eq(got, ["left_wiped"], "left and wiped")
	check(_acc.session == null and int(_gs.profile["money"]) != 777777, "session gone, progress erased")
	op.free()
	_end()


func test_offline_shows_page_and_email() -> void:
	_begin(true)
	var op: OptionsPanel = _open()
	_offline = true
	var got: Array = []
	AccountDeleteDialogs.send(op, _acc, func(w: String) -> void: got.append(w))
	var d: DialogoDekotora = Dialogos.atual()
	check(d != null and d.name == "DeleteOffline", "SEM CONEXAO")
	if d != null:
		check(d.text_label.text.contains("excluir-conta.html") and d.text_label.text.contains(LegalLinks.contact_email()),
				"page address and e-mail")
		check(d.text_label.text.contains("K7M2Q9XA"), "with the friend code to quote")
		(d.buttons["page"] as Button).pressed.emit()
		check_eq(LegalLinks.test_opened, ["https://chrome-dynasty.vercel.app/legal/excluir-conta.html"], "opens the page")
	check_eq(got, ["failed"], "Options closes the cover")
	check(_acc.session != null and _acc.state.deletion_after == 0.0, "nothing changed")
	op.free()
	_end()


func test_pending_rows_while_signed_in() -> void:
	_begin(true)
	_pending_rows = true
	var op: OptionsPanel = _open()
	check((op.find_child("DeletionPending", true, false) as Label).visible, "amber line with the date")
	check((op.find_child("CancelDeletion", true, false) as Button).visible, "Desistir da exclusao")
	check((op.find_child("LeaveAfterDeletion", true, false) as Button).visible, "Sair da conta neste aparelho")
	check(not (op.find_child("DeleteAccount", true, false) as SafetyKey).visible, "no second request")
	op.free()
	_end()


func test_times_and_errors() -> void:
	check_eq(AccountDeletion.parse_time("2026-12-08T13:05:22.123456+00:00"),
			float(Time.get_unix_time_from_datetime_string("2026-12-08T13:05:22")), "PostgREST time, UTC")
	check_eq(AccountDeletion.parse_time("2026-12-08T10:05:22-03:00"),
			float(Time.get_unix_time_from_datetime_string("2026-12-08T13:05:22")), "with an offset")
	check_eq(AccountDeletion.parse_time(""), 0.0, "empty")
	check_eq(AccountDeletion.error_of({"code": 0}), {"ok": false, "error": "offline"}, "no answer = offline")
	check_eq(AccountDeletion.error_of({"code": 401}), {"ok": false, "error": "session"}, "401 = session")
	for k in ["account.delete.text", "account.delete.done_text", "account.delete.offline_text"]:
		check(not Tr.t(k).contains("!"), "%s: no exclamation" % k)


# ---------------------------------------------------------------- server profiles and credits

func test_server_profile_erase_by_code() -> void:
	var root: String = DIR + "profiles/"
	var backups: String = DIR + "backups/"
	DirAccess.make_dir_recursive_absolute(backups + "t389/")
	var store := ProfileStore.new(root)
	store.get_profile("ABCD2345")
	var keep := ProfileStore.new(root)
	keep.get_profile("ZZZZ9999")
	var bk := FileAccess.open(backups + "t389/ABCD2345_2026-12-01T10-00-00.json", FileAccess.WRITE)
	bk.store_string("{}")
	bk.close()
	check(FileAccess.file_exists(root + "ABCD2345.json"), "profile file exists")
	check_eq(store.delete_profile("abcd2345", backups), "deleted", "erased (code cleaned)")
	check(not FileAccess.file_exists(root + "ABCD2345.json"), "file gone")
	check(not FileAccess.file_exists(backups + "t389/ABCD2345_2026-12-01T10-00-00.json"), "migration backup gone")
	check(FileAccess.file_exists(root + "ZZZZ9999.json"), "other profiles untouched")
	check(not store.has_profile("ABCD2345"), "not in the memory cache either")
	check_eq(store.delete_profile("ABCD2345", backups), "not_found", "twice: not found")
	check_eq(store.delete_profile("../x", backups), "invalid", "no path tricks")
	store.release_all()
	keep.release_all()


func test_credits_screen() -> void:
	var d: Dictionary = CreditsView.data()
	check((d.get("intro", []) as Array).size() >= 5, "credits lines (from tools/build_legal_pages.py)")
	var names: Array = (d.get("notices", []) as Array).map(func(n: Dictionary) -> String: return String(n["name"]))
	check("Godot Engine" in names and "Lucide" in names, "Godot and Lucide notices")
	Dialogos.fechar_todos()
	var dlg: DialogoDekotora = CreditsView.open(_root())
	check(dlg != null and dlg.name == "CreditsDialog", "dialog opens")
	var list: VBoxContainer = dlg.find_child("CreditsList", true, false) as VBoxContainer
	check(list != null and list.get_child_count() == (d["intro"] as Array).size() + 2, "credits page (T-595: logo + studio line first)")
	(dlg.find_child("CreditsTab_notices", true, false) as Button).pressed.emit()
	var godot: Button = dlg.find_child("Notice_Godot Engine", true, false) as Button
	check(godot != null, "one key per licence")
	Dialogos.fechar_todos()
	var op := OptionsPanel.new()
	_root().add_child(op)
	op._show("account")
	check(op.find_child("Credits", true, false) != null, "Opcoes > Conta > Idade e termos: Creditos e licencas")
	op.free()
