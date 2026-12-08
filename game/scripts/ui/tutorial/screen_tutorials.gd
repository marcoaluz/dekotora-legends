class_name ScreenTutorials
extends RefCounted
## T-630: where each MENU part of the guided tutorial opens, and how it finds what it points at. Keeps the screens'
## own files almost untouched (they call one function here).
##  - garage: the first time the garage opens (MODELO, DECORAÇÃO, PINTURA, then it points at MECÂNICA);
##  - mech: the first time the MECÂNICA tab opens (motor, turbo, escapamento, then it points at REPARO);
##  - result: on the result screen, after the ceremony (and the boss's reaction);
##  - modes: on the menu, the first time it shows after the result part (Campanha x Fretes).
## A part only opens when no dialog box is open; it waits for it (up to WAIT_S) and gives up for this visit otherwise.

const WAIT_S: float = 20.0
const GARAGE_DELAY_S: float = 1.2           # after the loading screen and the shed's first frames


# ---------------------------------------------------------------- garage

## Garage _ready: the garage part (or, forced by --tutorial=mech, the mechanics part on the MECÂNICA tab).
static func garage_opened(screen: Node) -> void:
	var gs: Node = screen.get_node("/root/GameState")
	var want_mech: bool = TutorialGate.forced(OS.get_cmdline_user_args()) == "mech" and TutorialGate.wants_now("mech", gs.profile)
	if not want_mech and not TutorialGate.wants_now("garage", gs.profile):
		return
	screen.set_meta("tutorial_busy", true)                  # the talk box waits (no "Opa, chegou!" under the coach)
	var go := func() -> void:
		if want_mech:
			screen.set_meta("tutorial_busy", false)
			if String(screen.get("_tab")) == "mech":
				screen.call("set_tab", "model")
			screen.call("set_tab", "mech")
		else:
			_open_garage_part(screen, "garage")
	_when_free(screen, GARAGE_DELAY_S, go)


## Garage set_tab: the first time on MECÂNICA the mechanics part opens. True = it opened (Oyassan's usual tab line
## is not said).
static func garage_tab(screen: Node, tab: String) -> bool:
	if tab != "mech" or busy(screen):
		return false
	var gs: Node = screen.get_node("/root/GameState")
	if not TutorialGate.wants_now("mech", gs.profile):
		return false
	screen.set_meta("tutorial_busy", true)
	_when_free(screen, 0.15, func() -> void: _open_garage_part(screen, "mech"))
	return true


## Is a tutorial part open (or about to open) on this screen?
static func busy(screen: Node) -> bool:
	return bool(screen.get_meta("tutorial_busy", false))


static func _open_garage_part(screen: Node, part_id: String) -> void:
	var talk: Variant = screen.get("_talk")
	if talk is MechanicTalkBox:
		(talk as MechanicTalkBox).skip()
	var ui: Dictionary = screen.get("_ui")
	var find := func(t: String) -> Control:
		return garage_target(ui, t)
	var act := func(a: String) -> void:
		garage_action(screen, a)
	var o: CoachOverlay = CoachOverlay.open(screen, TutorialCatalog.part(part_id), find, act)
	o.finished.connect(func(_s: bool) -> void:
		if is_instance_valid(screen):
			screen.set_meta("tutorial_busy", false))


static func garage_target(ui: Dictionary, t: String) -> Control:
	if t.begins_with("tab:") and ui.get("tabs") is Node:
		return (ui["tabs"] as Node).find_child("Tab_" + t.substr(4), true, false) as Control
	if t.begins_with("sub:") and ui.get("subs") is Node:
		return (ui["subs"] as Node).find_child("Sub_" + t.substr(4), true, false) as Control
	return null


static func garage_action(screen: Node, a: String) -> void:
	if a.begins_with("tab:") and String(screen.get("_tab")) != a.substr(4):
		screen.call("set_tab", a.substr(4))
	elif a.begins_with("sub:") and String(screen.get("_sub")) != a.substr(4):
		screen.call("_set_sub", a.substr(4))


# ---------------------------------------------------------------- result

## Result screen of a race: the result part after the ceremony. `allowed` = false online / editor test / debug.
static func result_opened(screen: ResultScreen, allowed: bool) -> void:
	var gs: Node = screen.get_node_or_null("/root/GameState")
	if not allowed or gs == null or not TutorialGate.wants_now("result", gs.profile):
		return
	var calm := func() -> bool:
		return screen.ceremony != null and screen.ceremony.done() and (screen.reaction == null or not screen.reaction.busy())
	var find := func(t: String) -> Control:
		return result_target(screen, t)
	var go := func() -> void:
		if screen.ceremony != null and not screen.ceremony.done():
			screen.skip()
		CoachOverlay.open(screen, TutorialCatalog.part("result"), find)
	_wait(screen, 0.8, calm, go, true)


static func result_target(screen: ResultScreen, t: String) -> Control:
	match t:
		"result:finance":
			return screen.finance_card
		"result:damage":
			return screen.damage_card
		"result:continue":
			return screen.continue_button
	return null


# ---------------------------------------------------------------- menu (Campanha x Fretes)

## Menu home shown: after the result part, the Campaign x Freights part pointing at the two banners.
static func menu_shown(menu: Node, home: Node) -> void:
	var gs: Node = menu.get_node("/root/GameState")
	var forced: bool = TutorialGate.forced(OS.get_cmdline_user_args()) == "modes"
	if not TutorialGate.wants_now("modes", gs.profile) or (not forced and not TutorialProgress.seen(gs.profile, "result")):
		return
	var find := func(t: String) -> Control:
		return home.call("banner", t.substr(5)) as Control if t.begins_with("menu:") and is_instance_valid(home) else null
	var go := func() -> void:
		if is_instance_valid(home) and home.is_inside_tree():
			CoachOverlay.open(menu, TutorialCatalog.part("modes"), find)
	_when_free(menu, 0.6, go)


# ---------------------------------------------------------------- helpers

## Runs `fn` after `delay` once no dialog box is open (gives up after WAIT_S and clears the screen's busy mark).
static func _when_free(host: Node, delay: float, fn: Callable) -> void:
	_wait(host, delay, func() -> bool: return true, fn, false)


## Runs `fn` on `host` once `ready` is true and no dialog box is open, `delay` seconds at the earliest. After WAIT_S:
## `fn` anyway when `late_ok`, else it gives up. A child node of the screen: it goes away with it.
static func _wait(host: Node, delay: float, ready: Callable, fn: Callable, late_ok: bool) -> void:
	var w := Waiter.new()
	w.delay = delay
	w.ready_fn = ready
	w.fn = fn
	w.late_ok = late_ok
	host.add_child(w)


class Waiter extends Node:
	var delay: float = 0.0
	var ready_fn: Callable
	var fn: Callable
	var late_ok: bool = false
	var _t: float = 0.0

	func _ready() -> void:
		name = "TutorialWait"
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(dt: float) -> void:
		_t += dt
		if _t < delay:
			return
		var ok: bool = bool(ready_fn.call()) and not Dialogos.aberto()
		if ok or _t > delay + ScreenTutorials.WAIT_S:
			set_process(false)
			if ok or late_ok:
				fn.call()
			else:
				get_parent().set_meta("tutorial_busy", false)
			queue_free()
