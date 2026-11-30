class_name PlayClock
extends Node
## T-541: counts the time a MINOR plays (for the Painel do responsável: today and the last 7 days). One node under the
## root, added by the main menu; it keeps counting in every scene (also paused) and writes the minutes to the legal
## state every minute. Nothing is counted for adults, without an age, or when the rules are not enforced (tests,
## server, captures). No daily limit here (not in this version).

const SAVE_EVERY_S: float = 60.0

var _acc: float = 0.0


## Adds the clock once (the main menu calls it on every opening; later calls do nothing).
static func ensure(tree: SceneTree) -> void:
	if tree == null or tree.root.get_node_or_null("PlayClock") != null or not LegalGate.enforced():
		return
	var c := PlayClock.new()
	c.name = "PlayClock"
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(c)


func _process(delta: float) -> void:
	_acc += delta
	if _acc >= SAVE_EVERY_S:
		flush()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		flush()


## Writes the seconds counted so far (minors only).
func flush() -> void:
	var s: int = int(_acc)
	_acc -= float(s)
	if s <= 0 or not AgeRules.is_minor(LegalGate.band()):
		return
	LegalGate.state().add_play(s, LegalGate.local_unix())
	LegalGate.save()
