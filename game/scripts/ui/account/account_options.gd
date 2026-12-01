class_name AccountOptions
extends RefCounted
## T-456: group "Conta" at the top of Opções > Conta: account state (Google / guest / guest only on this device),
## "Ligar ao Google" (guest -> Google, same account) or "Sair da conta Google", the driver name (NameRules; the
## account server applies the 30-day rule when online), "Trocar personagem" and, only in debug builds, "Ver o
## cadastro de novo (teste)" (opens the first opening again when the main menu comes back). T-542: friend code and
## "Excluir conta" (AccountDeleteUi) at the end of the group.


static func build(p: OptionsPanel, box: VBoxContainer) -> void:
	var acc: Node = p.get_node_or_null("/root/Account")
	if acc == null:
		return
	AccountDeleteDemo.prepare(acc)               # T-542: debug captures only (-- --account-demo=...)
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.account"))
	var state_line: Label = OptionsKit.hint(g, AccountTexts.status(_kind(acc)))
	state_line.name = "AccountState"
	var badge: PanelContainer = AccountLinked.plate("", OptionsKit.ROW_H, 15)   # T-553: stays marked as linked
	g.add_child(badge)
	var badge_text: Label = badge.find_children("*", "Label", true, false)[0] as Label
	var msg: Label = OptionsKit.message(g)
	var link: Button = _key(g, Tr.t("account.link"), "circle-user")
	link.name = "LinkGoogle"
	var out: Button = _key(g, Tr.t("account.sign_out"), "log-out")
	out.name = "SignOut"
	var refresh := func() -> void:
		state_line.text = AccountTexts.status(_kind(acc))
		link.visible = not bool(acc.call("is_google"))
		badge.visible = bool(acc.call("is_google"))
		var who: String = String(acc.call("display_name"))
		badge_text.text = Tr.t("title.account_google", [who]) + "  ·  " + Tr.t("account.linked_short") if who != "" \
				else Tr.t("title.linked_badge")
		out.visible = bool(acc.call("is_google"))
		link.disabled = not bool(acc.call("online_ready")) or not LegalGate.online_ok()   # T-541: minor w/o authorization
	refresh.call()
	if not bool(acc.call("online_ready")):
		msg.text = Tr.t("account.err.no_config")
	link.pressed.connect(func() -> void:
		link.disabled = true
		msg.text = Tr.t("welcome.wait_native" if bool(acc.call("google_native")) else "welcome.wait")
		acc.call("sign_in_google", func(r: Dictionary) -> void:
			if not is_instance_valid(msg):
				return
			msg.text = Tr.t("welcome.ok_google") if bool(r["ok"]) else AccountTexts.error(String(r["error"]))
			refresh.call()))
	out.pressed.connect(func() -> void:
		acc.call("sign_out")
		msg.text = Tr.t("account.signed_out")
		refresh.call())
	_name_and_character(p, g, acc)
	AccountDeleteUi.build(p, g, acc)             # T-542: código de amigo e "Excluir conta" (exigência da Play)
	AccountDeleteDemo.open_step(p, acc)


static func _name_and_character(p: OptionsPanel, g: VBoxContainer, acc: Node) -> void:
	var f: Array = OptionsKit.field(g, String(p._s.player_name), Tr.t("onboard.name_placeholder"),
			Tr.t("account.rename"), NameRules.MAX_LEN)
	(f[0] as LineEdit).name = "DriverName"
	(f[1] as Button).name = "Rename"
	var msg: Label = OptionsKit.message(g)
	(f[1] as Button).pressed.connect(func() -> void:
		var why: String = String(acc.call("rename", (f[0] as LineEdit).text))
		msg.text = Tr.t("account.renamed") if why == "" else Tr.t("account.name_why." + why))
	OptionsKit.hint(g, Tr.t("account.rename_hint"))
	var ch: Button = _key(g, Tr.t("account.change_char"), "user")
	ch.name = "ChangeCharacter"
	ch.pressed.connect(func() -> void:
		var picker: ProtagonistPicker = ProtagonistPicker.ask(p, true)       # T-466: DialogoDekotora; Esc / Back = keep the current one
		picker.chosen.connect(func(id: String) -> void:
			p._gs.set_protagonist(id)
			msg.text = Tr.t("account.char_changed", [Tr.t("character.%s.name" % id)])))
	if DevAccess.allowed():                      # T-555: not in the demo APK
		var redo: Button = _key(g, Tr.t("account.redo"), "rotate-ccw")
		redo.name = "RedoOnboarding"
		redo.pressed.connect(func() -> void:
			var st: AccountState = acc.get("state")
			st.welcome_done = false
			st.onboarding_done = false
			st.save_state()
			msg.text = Tr.t("account.redo_done"))
		OptionsKit.hint(g, Tr.t("account.redo_hint"))


## "google" | "guest" | "local", or "declined" after "Excluir conta" on this device (T-542: no account in the background).
static func _kind(acc: Node) -> String:
	if acc.has_method("cloud_declined") and bool(acc.call("cloud_declined")):
		return "declined"
	return String(acc.call("kind"))


static func _key(g: VBoxContainer, txt: String, icon_name: String) -> Button:
	var b: Button = GarageKeys.key(txt, icon_name, false, OptionsKit.ROW_H, 15, false)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size.x = 300
	g.add_child(b)
	return b
