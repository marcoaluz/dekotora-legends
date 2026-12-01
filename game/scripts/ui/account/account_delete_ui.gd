class_name AccountDeleteUi
extends RefCounted
## T-542: the "Excluir conta" rows of Opções > Conta (group Conta online, after name and character):
##   FriendCode        the account's friend code (a guest quotes it by e-mail), when known
##   DeletionPending   amber line while a deletion is pending (with the date)
##   CancelDeletion    "Desistir da exclusão" (pending + session on this device)
##   LeaveAfterDeletion "Sair da conta neste aparelho" (pending + session: the choice of the dialog, done later)
##   DeleteAccount     SafetyKey "EXCLUIR CONTA" (guest with a session or Google; not while pending)
## With a session and the Supabase config, the friend code and the pending state are read from the server when the tab
## opens (AccountDeletion.info). After every action the tab is built again.


static func build(p: OptionsPanel, g: VBoxContainer, acc: Node) -> void:
	var st: AccountState = acc.get("state")
	var code: Label = OptionsKit.hint(g, "")
	code.name = "FriendCode"
	var pending: Label = OptionsKit.hint(g, "")
	pending.name = "DeletionPending"
	pending.add_theme_color_override("font_color", KitPalette.LED_AMBER)
	var cancel: Button = _key(g, Tr.t("account.delete.cancel_key"), "rotate-ccw")
	cancel.name = "CancelDeletion"
	var leave: Button = _key(g, Tr.t("account.delete.leave_key"), "log-out")
	leave.name = "LeaveAfterDeletion"
	var del: SafetyKey = SafetyKey.make(Tr.t("account.delete.key"), 44.0)
	del.name = "DeleteAccount"
	del.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	del.custom_minimum_size.x = 300
	g.add_child(del)
	var hint: Label = OptionsKit.hint(g, Tr.t("account.delete.hint"))
	hint.name = "DeleteHint"
	var msg: Label = OptionsKit.message(g)
	msg.name = "DeleteMessage"
	var refresh := func() -> void:
		var has: bool = acc.get("session") != null
		var now: float = Time.get_unix_time_from_system()
		var is_pending: bool = st.deletion_after > now
		code.text = "%s\n%s" % [Tr.t("account.friend_code", [st.friend_code]), Tr.t("account.friend_code_hint")]
		code.visible = st.friend_code != "" and (has or is_pending)
		pending.text = pending_text(st, has)
		pending.visible = is_pending
		cancel.visible = is_pending and has
		leave.visible = is_pending and has
		del.visible = has and not is_pending
		hint.visible = del.visible
	refresh.call()
	var end := func(what: String) -> void:
		if not is_instance_valid(p):
			return
		var left: String = AccountDeleteDialogs.date_text(st.deletion_after)
		match what:
			"left":
				_after(p, Tr.t("account.delete.left", [left]))
			"left_wiped":
				p.profile_changed.emit()
				_after(p, Tr.t("account.delete.left_wiped", [left]))
			"canceled", "pending":
				_after(p, "")
			_:
				if is_instance_valid(del):
					del.close_cover()
	del.opened.connect(func() -> void: AccountDeleteDialogs.ask(p, acc, end))
	cancel.pressed.connect(func() -> void: AccountDeleteDialogs.undo(p, acc, end))
	leave.pressed.connect(func() -> void: AccountDeleteDialogs.done(p, acc, end))
	if acc.get("session") != null and bool(acc.call("online_ready")):
		acc.call("fetch_account_info", func(r: Dictionary) -> void:
			if bool(r["ok"]) and is_instance_valid(code):
				refresh.call())


## The amber line: while signed in here, or after leaving (a guest cannot come back; Google can, to give up).
static func pending_text(st: AccountState, has_session: bool) -> String:
	var when: String = AccountDeleteDialogs.date_text(st.deletion_after)
	if has_session:
		return Tr.t("account.delete.pending", [when])
	return Tr.t("account.delete.pending_google_off" if st.deletion_kind == "google" else "account.delete.pending_guest_off",
			[when])


## Builds the tab again (the rows follow the new state) and shows a message under the account group.
static func _after(p: OptionsPanel, text: String) -> void:
	if not is_instance_valid(p) or not p.is_inside_tree():
		return
	p._show(p.current)
	if text != "":
		var m: Label = p.find_child("DeleteMessage", true, false) as Label
		if m != null:
			m.text = text
			(p.ui["scroll"] as ScrollContainer).ensure_control_visible.call_deferred(m)


static func _key(g: VBoxContainer, txt: String, icon_name: String) -> Button:
	var b: Button = GarageKeys.key(txt, icon_name, false, OptionsKit.ROW_H, 15, false)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size.x = 300
	g.add_child(b)
	return b
