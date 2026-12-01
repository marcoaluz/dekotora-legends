class_name AccountDeleteDialogs
extends RefCounted
## T-542: the dialogs of "Excluir conta" (Opções > Conta), all DialogoDekotora like the screens of the start (T-546):
##   ask      danger plate: what is deleted, what may stay by law, 7 days, can give up      -> "sim" sends the request
##   wait     "ENVIANDO PEDIDO" while the HTTPS call runs (HttpQueue answers in 8 s at most)
##   done     "PEDIDO REGISTRADO" + the date; DESISTIR (cancel_account_deletion) or SAIR DA CONTA with the switch
##            "Apagar também o progresso deste aparelho" (off by default; on = one more danger confirmation)
##   offline  no answer: the web page and the e-mail (and the friend code when known)
## `on_end` receives one word for Opções > Conta: "cancel" (nothing asked), "left", "left_wiped", "canceled",
## "pending" (asked, still signed in) or "failed".

const SIM := "sim"
const UNDO := "undo"
const LEAVE := "leave"
const PAGE := "page"
const WIDE: float = 620.0


static func ask(parent: Node, acc: Node, on_end: Callable) -> DialogoDekotora:
	if not is_instance_valid(parent):
		return null
	var d: DialogoDekotora = Dialogos.confirmar(Tr.t("account.delete.q"), Tr.t("account.delete.text"),
			Tr.t("account.delete.yes"), Tr.t("menu.cancel"), true, {"nome": "DeleteAccountConfirm", "pai": parent,
			"alerta": Tr.t("account.delete.alert"), "icone": "trash", "largura": WIDE})
	d.answered.connect(func(id: String) -> void:
		if id == SIM:
			_later(parent, func() -> void: send(parent, acc, on_end))
		else:
			on_end.call("cancel"))
	return d


## The request (HTTPS with the player's token), with the waiting plate while it runs.
static func send(parent: Node, acc: Node, on_end: Callable) -> void:
	if not is_instance_valid(parent):
		return
	var run: Dictionary = {"done": false, "wait": null}
	acc.call("request_deletion", func(r: Dictionary) -> void:
		run["done"] = true
		var wait: Variant = run["wait"]
		if wait != null and is_instance_valid(wait):
			(wait as DialogoDekotora).dismiss()
		if not is_instance_valid(parent):
			return
		if bool(r["ok"]):
			done(parent, acc, on_end)
		else:
			failure(parent, acc, String(r["error"]), on_end))
	if bool(run["done"]):
		return
	run["wait"] = Dialogos.mostrar({"nome": "DeleteAccountWait", "pai": parent, "titulo": Tr.t("account.delete.wait_title"),
		"texto": Tr.t("account.delete.wait"), "cancelar": "", "botoes": []})


## "PEDIDO REGISTRADO": give up now, or leave the account on this device (keeping the progress unless switched on).
static func done(parent: Node, acc: Node, on_end: Callable) -> DialogoDekotora:
	if not is_instance_valid(parent):
		return null
	var st: AccountState = acc.get("state")
	var choice: Dictionary = {"wipe": false}
	var box := VBoxContainer.new()
	box.name = "DeleteDoneBody"
	OptionsKit.toggle(box, Tr.t("account.delete.wipe"), false, func(on: bool) -> void: choice["wipe"] = on) \
			.get_parent().name = "WipeLocal"
	var txt: String = Tr.t("account.delete.done_text", [date_text(st.deletion_after)]) + "\n" + \
			Tr.t("account.delete.done_google" if bool(acc.call("is_google")) else "account.delete.done_guest")
	var d: DialogoDekotora = Dialogos.mostrar({"nome": "DeleteAccountDone", "pai": parent, "largura": WIDE,
		"titulo": Tr.t("account.delete.done_title"), "texto": txt, "corpo": box, "cancelar": "", "foco": LEAVE,
		"icone": "trash",
		"botoes": [{"id": UNDO, "texto": Tr.t("account.delete.undo"), "estilo": "secundario", "nome": "DeleteUndo"},
			{"id": LEAVE, "texto": Tr.t("account.delete.leave"), "estilo": "primario", "nome": "DeleteLeave"}]})
	d.answered.connect(func(id: String) -> void:
		if id == UNDO:
			_later(parent, func() -> void: undo(parent, acc, on_end))
		elif bool(choice["wipe"]):
			_later(parent, func() -> void: confirm_wipe(parent, acc, on_end))
		else:
			AccountDeletion.leave(acc, false)
			on_end.call("left"))
	return d


## The local progress only goes after one more "yes" (danger plate, like Apagar perfil). "No" = back to the choice.
static func confirm_wipe(parent: Node, acc: Node, on_end: Callable) -> DialogoDekotora:
	if not is_instance_valid(parent):
		return null
	var d: DialogoDekotora = Dialogos.confirmar(Tr.t("account.delete.wipe_q"), Tr.t("account.delete.wipe_text"),
			Tr.t("account.delete.wipe_yes"), Tr.t("menu.cancel"), true, {"nome": "DeleteWipeConfirm", "pai": parent,
			"alerta": Tr.t("menu.new_career_warn"), "icone": "rotate-ccw"})
	d.answered.connect(func(id: String) -> void:
		if id == SIM:
			AccountDeletion.leave(acc, true)
			on_end.call("left_wiped")
		elif is_instance_valid(parent):
			_later(parent, func() -> void: done(parent, acc, on_end)))
	return d


static func undo(parent: Node, acc: Node, on_end: Callable) -> void:
	if not is_instance_valid(parent):
		return
	acc.call("cancel_deletion", func(r: Dictionary) -> void:
		if not is_instance_valid(parent):
			return
		if bool(r["ok"]):
			Dialogos.aviso(Tr.t("account.delete.canceled_title"), Tr.t("account.delete.canceled"), "",
					{"pai": parent, "nome": "DeleteCanceled"})
			on_end.call("canceled")
		else:
			Dialogos.aviso(Tr.t("account.delete.fail_title"), Tr.t("account.delete.cancel_fail", [String(r["error"])]), "",
					{"pai": parent, "nome": "DeleteCancelFail"})
			on_end.call("pending"))


static func failure(parent: Node, acc: Node, why: String, on_end: Callable) -> DialogoDekotora:
	on_end.call("failed")
	if why == "offline":
		return offline(parent, acc)
	var msg: String = Tr.t("account.delete.err." + why) if why in ["session", "no_profile"] \
			else Tr.t("account.delete.err.generic", [why, page_url()])
	return Dialogos.aviso(Tr.t("account.delete.fail_title"), msg, "", {"pai": parent, "nome": "DeleteFail"})


## No answer from the server: the page and the e-mail of the legal pages (the Play also accepts the request there).
static func offline(parent: Node, acc: Node) -> DialogoDekotora:
	var txt: String = Tr.t("account.delete.offline_text", [page_url(), LegalLinks.contact_email()])
	var code: String = (acc.get("state") as AccountState).friend_code
	if code != "":
		txt += "\n" + Tr.t("account.delete.code_line", [code])
	var d: DialogoDekotora = Dialogos.mostrar({"nome": "DeleteOffline", "pai": parent, "largura": WIDE,
		"titulo": Tr.t("account.delete.offline_title"), "texto": txt, "cancelar": "ok", "foco": "ok",
		"botoes": [{"id": PAGE, "texto": Tr.t("account.delete.open_page"), "estilo": "secundario", "nome": "DeletePage"},
			{"id": "ok", "texto": Tr.t("dlg.ok"), "estilo": "primario"}]})
	d.answered.connect(func(id: String) -> void:
		if id == PAGE:
			LegalLinks.open("delete"))
	return d


## The next step after the dialog closed (end of this frame), only while its screen is still there.
static func _later(parent: Node, step: Callable) -> void:
	var ref: WeakRef = weakref(parent)
	(func() -> void:
		if ref.get_ref() != null:
			step.call()).call_deferred()


static func page_url() -> String:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var st: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	return LegalLinks.url("delete", String(st.get("language")) if st != null else "pt-BR")


## "08/12/2026" (pt) / "8 Dec 2026" (en), in the device's local time. "" for 0.
static func date_text(unix: float) -> String:
	if unix <= 0.0:
		return ""
	var bias_s: int = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var t: Dictionary = Time.get_datetime_dict_from_unix_time(int(unix) + bias_s)
	if Tr.language().begins_with("en"):
		var months: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
		return "%d %s %d" % [int(t["day"]), months[clampi(int(t["month"]) - 1, 0, 11)], int(t["year"])]
	return "%02d/%02d/%04d" % [int(t["day"]), int(t["month"]), int(t["year"])]
