class_name AccountLinked
extends RefCounted
## T-551: what the player sees when a Google sign-in ends. `come_back` brings the game window to the front (the PC login
## happens in the browser; Windows may only blink the taskbar icon). `announce` opens the "account linked" dialog.
## It does not promise cloud save: the campaign progress still stays on this device (docs/DECISOES.md, T-551).


static func come_back(window: Window) -> void:
	if window == null or DisplayServer.get_name() == "headless" or OS.has_feature("mobile"):
		return
	if window.mode == Window.MODE_MINIMIZED:
		window.mode = Window.MODE_WINDOWED
	window.move_to_foreground()
	window.grab_focus()
	window.request_attention()


static func text(who: String) -> String:
	return Tr.t("account.linked_text", [who]) if who != "" else Tr.t("account.linked_text_plain")


static func announce(who: String) -> DialogoDekotora:
	return Dialogos.aviso(Tr.t("account.linked_title"), text(who), "", {"nome": "AccountLinkedDialog"})
