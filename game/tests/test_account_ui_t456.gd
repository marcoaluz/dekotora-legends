extends TestCase
## T-456: the first-opening screens in the scene tree (headless): welcome (guest always works, Google says why it
## is off without config), the whole sign-up (name rules, character, cab with the paid one locked, first truck
## small/medium, colours, summary) and Opções > Conta. The Account autoload runs on a test state + fake Supabase:
## the real account files and the player's name are never touched.

const IN_TREE := true
const DIR := "user://test_account_ui_t456/"

var _acc: Node
var _gs: Node


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _begin() -> void:
	_acc = _root().get_node("Account")
	_gs = _root().get_node("GameState")
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
	var http := HttpQueue.new()
	http.fake = func(_r: Dictionary) -> Dictionary: return HttpQueue.response(false, 0, "", "connect")
	_acc.setup(AuthClientConfig.new(), AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)
	_acc.demo = true
	_gs.new_profile()


func _end() -> void:
	_acc.demo = false
	_acc.setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)   # back to the real ones
	_gs.new_profile()


func _press(root: Node, name: String) -> bool:
	var b: Button = root.find_child(name, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


func test_welcome_guest_without_config() -> void:
	_begin()
	var w: WelcomeScreen = WelcomeScreen.make(false)
	_root().add_child(w)
	check(w.google_button.disabled, "Google off without the Supabase config")
	check_eq(w.status.text, Tr.t("account.err.no_config"), "and says why")
	var got: Array = []
	w.done.connect(func(g: bool) -> void: got.append(g))
	w.guest_button.pressed.emit()
	check_eq(got, [false], "guest goes on")
	check(_acc.state.welcome_done and _acc.state.mode == "guest", "choice remembered")
	check(bool(_acc.needs_welcome()), "sign-up still pending (comes back at its first step)")
	w.free()
	var r: WelcomeScreen = WelcomeScreen.make(true)
	_root().add_child(r)
	check_eq(r.guest_button.text, Tr.t("welcome.later"), "returning player: Depois")
	r.free()
	_end()


func test_whole_signup() -> void:
	_begin()
	var refreshed: Array = [0]
	var f: OnboardingFlow = OnboardingFlow.make(_gs, func() -> void: refreshed[0] += 1, "name")
	_root().add_child(f)
	var done: Array = []
	f.finished.connect(func() -> void: done.append(true))
	f.name_text = ""
	f.go_next()
	check_eq(f.step_id(), "name", "empty name stops")
	check(f.message.text != "", "and explains")
	f.name_text = "p0rra"
	f.go_next()
	check_eq(f.step_id(), "name", "blocked name stops")
	check(_press(f, "Random") and NameRules.check(f.name_text) == "", "Sortear gives a valid name")
	f.name_text = "Tigre de Osaka"
	f.go_next()
	check(f.step_id() == "character" and f.picker != null, "character picker")
	f.picker.pick("female_protagonist")
	check_eq(f.step_id(), "voice", "after the character: the voice (T-461)")
	check_eq(String(_gs.protagonist()), "female_protagonist", "character saved")
	check_eq(String(_gs.player_voice()), VoiceReady.default_for("f"), "Aiko without a choice: the female default voice")
	var vp: VoicePicker = f.content.find_child("VoicePicker", true, false) as VoicePicker   # T-484: kit component
	check(vp != null and vp.tab == "f" and vp.cards.has(VoiceReady.default_for("f")), "voice list (Aiko: female row open)")
	f.go_next()
	check_eq(f.step_id(), "cab", "then the cab")
	var cab_before: String = String(_gs.profile.get("cab", ""))
	check(_press(f, "Cab_americana"), "paid cab listed")
	check_eq(f.message.text, Tr.t("onboard.cab_locked"), "locked: only the message")
	check_eq(String(_gs.profile.get("cab", "")), cab_before, "paid cab not chosen")
	check(_press(f, "Cab_jac"), "free cab key")
	check(String(_gs.profile["cab"]) == "jac" and refreshed[0] >= 1, "cab chosen, truck refreshed")
	f.go_next()
	check(_press(f, "Body_leve") and String(_gs.profile["body"]) == "leve", "small box")
	check(_press(f, "Body_base") and String(_gs.profile["body"]) == "base", "medium box")
	check(f.content.find_child("Body_longo", true, false) == null, "only the two free starters")
	f.go_next()
	check(_press(f, "Colors_2b2f3a_e9eef5"), "colour pair key")
	check_eq(String(_gs.paint_of("cab")).to_lower(), "#2b2f3a", "cab colour")
	check_eq(String(_gs.paint_of("body")).to_lower(), "#e9eef5", "box colour")
	f.go_next()
	check_eq(f.step_id(), "summary", "summary")
	f.go_next()
	check_eq(done, [true], "finished -> first race")
	check(_acc.state.onboarding_done and not bool(_acc.needs_welcome()), "sign-up done, never shown again")
	var ob: Dictionary = _acc.state.onboard
	check_eq([ob["name"], ob["cab"], ob["body"], ob["protagonist"], ob["apply"]],
			["Tigre de Osaka", "jac", "base", "female_protagonist", true], "choices waiting for the account server")
	_end()


func test_gate_and_options() -> void:
	check(not AccountGate.wanted(PackedStringArray()), "never in headless runs without the debug flag")
	check(AccountGate.wanted(PackedStringArray(["--onboarding"])), "debug flag forces it")
	check_eq(AccountGate.forced(PackedStringArray(["--onboarding=cab"])), "cab", "step from the flag")
	_begin()
	var op := OptionsPanel.new()
	_root().add_child(op)
	op._show("account")
	var link: Button = op.find_child("LinkGoogle", true, false) as Button
	check(link != null and link.disabled, "Ligar ao Google off without config")
	check(op.find_child("DriverName", true, false) != null, "driver name field")
	var edit: LineEdit = op.find_child("DriverName", true, false) as LineEdit
	edit.text = "Al"
	_press(op, "Rename")
	var state_line: Label = op.find_child("AccountState", true, false) as Label
	check(state_line != null and state_line.text == Tr.t("account.status.local"), "state: guest on this device")
	op.free()
	_end()
