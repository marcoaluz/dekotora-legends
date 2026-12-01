class_name AccountState
extends RefCounted
## T-456: what this DEVICE remembers about the account flow (plain JSON, nothing secret): whether the welcome screen
## and the sign-up were done, the chosen mode and a name change waiting to reach the account server.
## Kept apart from the game profile on purpose: an account server replaces the profile (s_welcome), and the welcome
## screen must never come back because of that.

const PATH := "user://account/state.json"

var path: String = PATH
var welcome_done: bool = false
var onboarding_done: bool = false
var mode: String = ""                    # "" (never chose) | "guest" | "google"
var pending_rename: String = ""          # new name to send to the account server (srv_set_display_name)
## Sign-up choices to send to the account server once (OnboardingChoice.payload), taken when the sign-up ended: the
## profile may be replaced by the server's before the message goes.
var onboard: Dictionary = {}
## T-542: "Excluir conta". friend_code = the account's code (shown in Opções > Conta, so a guest can quote it by e-mail);
## deletion_after = unix time when the pending deletion ends (0 = none); deletion_kind = "guest" | "google" when asked;
## no_cloud = the player deleted the account here: no automatic guest account again until a Google sign-in on purpose.
var friend_code: String = ""
var deletion_after: float = 0.0
var deletion_kind: String = ""
var no_cloud: bool = false


func _init(path_: String = PATH) -> void:
	path = path_


func load_state() -> void:
	if not FileAccess.file_exists(path):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary):
		return
	welcome_done = bool(d.get("welcome_done", false))
	onboarding_done = bool(d.get("onboarding_done", false))
	mode = String(d.get("mode", ""))
	pending_rename = String(d.get("pending_rename", ""))
	var ob: Variant = d.get("onboard", {})
	onboard = ob if ob is Dictionary else {}
	friend_code = String(d.get("friend_code", ""))
	deletion_after = float(d.get("deletion_after", 0.0))
	deletion_kind = String(d.get("deletion_kind", ""))
	no_cloud = bool(d.get("no_cloud", false))


func save_state() -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"welcome_done": welcome_done, "onboarding_done": onboarding_done, "mode": mode,
			"pending_rename": pending_rename, "onboard": onboard, "friend_code": friend_code,
			"deletion_after": deletion_after, "deletion_kind": deletion_kind, "no_cloud": no_cloud}, "  "))
	f.close()


func exists() -> bool:
	return FileAccess.file_exists(path)
