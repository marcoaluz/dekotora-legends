class_name AccountGate
extends RefCounted
## T-456: decides, when the main menu opens, whether the first opening shows (welcome + sign-up) and opens it.
## - New player (welcome never answered): WelcomeScreen -> OnboardingFlow -> the Campaign (first race).
## - Player who already had a profile: WelcomeScreen "accounts exist now" (Ligar ao Google / Depois) -> menu.
## - Never in headless runs, screenshots or debug screens (--shot=, --screen=, demo profiles, --no-welcome).
## Debug: -- --onboarding (whole flow) or --onboarding=name|character|cab|body|colors|summary (that step), always on a
## demo profile (user://demo_profile.json) and a demo account state: Marco's profile, name and session stay untouched.

const SKIP_PREFIXES: Array[String] = ["--shot=", "--screen=", "--demo-body=", "--campaign-demo=", "--menu-tour",
		"--menu-focus=", "--no-welcome"]


## "" = no debug request; "welcome" = whole flow; else the step id.
static func forced(args: PackedStringArray) -> String:
	for a in args:
		if a == "--onboarding":
			return "welcome"
		if a.begins_with("--onboarding="):
			return a.substr(13)
	return ""


static func wanted(args: PackedStringArray) -> bool:
	if forced(args) != "":
		return true
	if DisplayServer.get_name() == "headless":
		return false
	for a in args:
		for p in SKIP_PREFIXES:
			if a.begins_with(p):
				return false
	var acc: Node = _account()
	return acc != null and bool(acc.call("needs_welcome"))


static func _account() -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null("Account") if loop != null else null


## Opens the right screen over the menu. `on_campaign` = end of the sign-up; `on_menu` = returning player done.
static func open(parent: Control, gs: Node, stage: MenuBackdrop, args: PackedStringArray, on_campaign: Callable,
		on_menu: Callable) -> void:
	var acc: Node = _account()
	var step: String = forced(args)
	stage.focus_hero()                                     # truck on the right, the plates on the left
	if step != "":
		gs.save_path = "user://demo_profile.json"             # never the real profile
		gs.new_profile()
		stage.set_body(String(gs.profile.get("body", "base")))
		acc.call("use_demo")
	var refresh := func() -> void: stage.set_body(String(gs.profile.get("body", "base")))
	var st: AccountState = acc.get("state")
	if step == "" and st.welcome_done:
		step = "name"                                         # welcome answered, sign-up left in the middle
	if step in OnboardingFlow.STEPS:
		_flow(parent, gs, refresh, step, on_campaign)
		return
	# a profile with progress and no account file yet = played before accounts existed ("Ver o cadastro de novo"
	# writes the file, so it shows the whole sign-up even on a profile with progress)
	var returning: bool = step == "" and OnboardingChoice.is_returning(gs.profile) and not st.exists()
	var w: WelcomeScreen = WelcomeScreen.make(returning)
	parent.add_child(w)
	w.done.connect(func(_google: bool) -> void:
		w.queue_free()
		if returning:
			acc.call("mark_returning_done")
			on_menu.call()
		else:
			_flow(parent, gs, refresh, "name", on_campaign))


static func _flow(parent: Control, gs: Node, refresh: Callable, step: String, on_campaign: Callable) -> void:
	var f: OnboardingFlow = OnboardingFlow.make(gs, refresh, step)
	parent.add_child(f)
	f.finished.connect(on_campaign)
