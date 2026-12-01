class_name GoogleInvite
extends RefCounted
## T-553 (Marco chose "B"): a guest is reminded on EVERY opening of the game to link the Google account, with "Depois".
## Once per session, after the title screen, over the menu. Never required to play. Never for: a linked account, the
## first opening (the welcome screen already asks), a player who deleted the account here (T-542), a minor without
## authorization (LegalGate), a build without the Supabase config, headless runs and debug captures. `--google-invite`
## forces it (captures).

const LINK := "link"
const LATER := "later"
const CANCEL := "cancel"

static var _asked: bool = false


static func reset_session() -> void:
	_asked = false


## The first opening asks by itself: no second question in the same session.
static func mark_asked() -> void:
	_asked = true


static func wanted(args: PackedStringArray, acc: Node, headless: bool) -> bool:
	if "--google-invite" in args:
		return not _asked
	if _asked or headless or acc == null:
		return false
	for a in args:
		for p in AccountGate.SKIP_PREFIXES:
			if a.begins_with(p):
				return false
	if bool(acc.call("needs_welcome")) or bool(acc.call("is_google")):
		return false
	if acc.has_method("cloud_declined") and bool(acc.call("cloud_declined")):   # T-542: deleted the account here
		return false
	return bool(acc.call("online_ready")) and LegalGate.online_ok()


## Shows it when it is due. Returns the dialog (null = not now).
static func maybe(parent: Node) -> DialogoDekotora:
	var acc: Node = parent.get_node_or_null("/root/Account")
	if not wanted(OS.get_cmdline_user_args(), acc, DisplayServer.get_name() == "headless"):
		return null
	return offer(parent, acc)


static func offer(parent: Node, acc: Node) -> DialogoDekotora:
	_asked = true
	var d: DialogoDekotora = Dialogos.mostrar({"nome": "GoogleInvite", "pai": parent,
		"titulo": Tr.t("invite.title"), "texto": Tr.t("invite.text"), "cancelar": LATER, "foco": LINK,
		"botoes": [{"id": LATER, "texto": Tr.t("welcome.later"), "estilo": "cancelar", "nome": "InviteLater"},
			{"id": LINK, "texto": Tr.t("account.link"), "estilo": "primario", "nome": "InviteLink"}]})
	d.answered.connect(func(id: String) -> void:
		if id == LINK:
			link.call_deferred(parent, acc))
	return d


## The sign-in with a "waiting" plate (Cancel stops it). Success: Account opens "CONTA VINCULADA" by itself.
static func link(parent: Node, acc: Node) -> void:
	if not is_instance_valid(parent):
		return
	var run: Dictionary = {"done": false, "wait": null}
	acc.call("sign_in_google", func(r: Dictionary) -> void:
		run["done"] = true
		var wait: Variant = run["wait"]
		if wait != null and is_instance_valid(wait):
			(wait as DialogoDekotora).dismiss()
		var why: String = "" if bool(r["ok"]) else String(r["error"])
		if why != "" and why != "cancelled" and is_instance_valid(parent):
			Dialogos.aviso(Tr.t("invite.fail_title"), AccountTexts.error(why), "", {"pai": parent, "nome": "InviteFail"}))
	if bool(run["done"]):                                    # answered at once (no config, no port): no waiting plate
		return
	var d: DialogoDekotora = Dialogos.mostrar({"nome": "GoogleInviteWait", "pai": parent,
		"titulo": Tr.t("invite.wait_title"),
		"texto": Tr.t("welcome.wait_native" if bool(acc.call("google_native")) else "welcome.wait"),
		"cancelar": CANCEL, "botoes": [{"id": CANCEL, "texto": Tr.t("welcome.cancel"), "estilo": "cancelar"}]})
	run["wait"] = d
	d.answered.connect(func(_id: String) -> void: acc.call("cancel_google"))
