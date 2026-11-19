class_name CareerConfirm
extends RefCounted
## T-335 / T-466: the confirmation of NOVA CARREIRA, now a DialogoDekotora (Dialogos.confirmar with `perigo`): wine band,
## warning tape, the warning in a dark window with a red lamp, CANCELAR (focused first, also Esc / Android Back) and
## SIM, RECOMEÇAR as a wine key (never neon: erasing the career is not what the screen invites). Same logic as before:
## the main menu resets the profile on "sim"; "nao" only closes (and the Diary closes the cover of its key).

const YES := "sim"
const NO := "nao"


## Opens the question over `parent` (the screen). Answers "sim" or "nao" through `answered`.
static func ask(parent: Node = null) -> DialogoDekotora:
	var extra: Dictionary = {"nome": "CareerConfirm", "alerta": Tr.t("menu.new_career_warn"), "icone": "rotate-ccw"}
	if parent != null:
		extra["pai"] = parent
	return Dialogos.confirmar(Tr.t("menu.new_career_q"), "", Tr.t("menu.confirm"), Tr.t("menu.cancel"), true, extra)
