class_name BackNav
extends RefCounted
## T-362 fase 6: one "back" for the whole game. Esc on a PC and the Back button / gesture of Android do the same as
## the VOLTAR button drawn on the screen (before: Esc did nothing in the menus and Android's Back CLOSED the game,
## even in the middle of a race). Every VOLTAR button joins the group `back_nav`; the Settings autoload calls
## `go_back` (project setting quit_on_go_back is off).
##  1. a visible, enabled back button -> press it (the last one in the tree = the screen on top);
##  2. in a race: Android Back pauses / resumes; Esc resumes when paused (Esc already pauses through the Input Map);
##  3. nothing to go back to: Android Back closes the game (the home screen), Esc does nothing.

const GROUP := "back_nav"


## The back button that would be pressed now (null = none). Pure enough to test.
static func target(tree: SceneTree) -> Button:
	var best: Button = null
	for n in tree.get_nodes_in_group(GROUP):
		var b: Button = n as Button
		if b != null and b.is_visible_in_tree() and not b.disabled:
			best = b
	return best


## Returns what it did: "button", "pause", "quit" or "".
static func go_back(tree: SceneTree, android_back: bool) -> String:
	var b: Button = target(tree)
	if b != null:
		b.pressed.emit()
		return "button"
	var scene: Node = tree.current_scene
	if scene != null and scene.has_method("_toggle_pause") and (android_back or tree.paused):
		scene.call("_toggle_pause")
		return "pause"
	if android_back:
		tree.quit()
		return "quit"
	return ""
