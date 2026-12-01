extends TestCase
## T-553: the guest is reminded once per opening to link Google ("Depois" always there); a linked account is never asked
## again and shows as linked on the title (bottom left) and in Options > Account. Test files and fake HTTP only.

const IN_TREE := true
const DIR := "user://test_invite_t553/"

var _acc: Node
var _calls: Array[int] = [0]


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


## `anon` false = a linked Google session saved on "disk".
func _begin(ready: bool, done: bool, anon: bool) -> void:
	_acc = _root().get_node("Account")
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
	DirAccess.make_dir_recursive_absolute(DIR)
	var st := AccountState.new(DIR + "state.json")
	st.welcome_done = done
	st.onboarding_done = done
	st.mode = "guest" if anon else "google"
	st.save_state()
	var s := AuthSession.new()
	s.access_token = "test-access"
	s.refresh_token = "test-refresh"
	s.expires_at = Time.get_unix_time_from_system() + 3600.0
	s.user_id = "00000000-0000-0000-0000-000000000553"
	s.anonymous = anon
	s.provider = "anonymous" if anon else "google"
	s.display_name = "" if anon else "Rafaela Lima"
	SessionStore.new(DIR).save(s)
	_calls[0] = 0
	var http := HttpQueue.new()
	http.fake = func(_r: Dictionary) -> Dictionary:
		_calls[0] += 1
		return HttpQueue.response(false, 0, "", "connect")
	var cfg := AuthClientConfig.new()
	if ready:
		cfg = AuthClientConfig.from_sources(func(n: String) -> String:
			return {"SUPABASE_URL": "https://example-ref.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TEST_ONLY"
				}.get(n, ""), {}, {})
	_acc.setup(cfg, AccountState.new(DIR + "state.json"), SessionStore.new(DIR), http)
	_acc.demo = true
	GoogleInvite.reset_session()


func _end() -> void:
	Dialogos.fechar_todos()
	GoogleInvite.reset_session()
	_acc.demo = false
	_acc.setup(AuthClientConfig.load_default(), AccountState.new(), SessionStore.new(), null)   # back to the real ones


func test_guest_is_asked_once_per_opening() -> void:
	_begin(true, true, true)
	var none := PackedStringArray()
	check(GoogleInvite.wanted(none, _acc, false), "guest: asked on a new opening")
	check(not GoogleInvite.wanted(none, _acc, true), "never headless")
	check(not GoogleInvite.wanted(PackedStringArray(["--shot=x.png"]), _acc, false), "never in captures")
	GoogleInvite.mark_asked()
	check(not GoogleInvite.wanted(none, _acc, false), "not twice in the same opening")
	GoogleInvite.reset_session()
	check(GoogleInvite.wanted(none, _acc, false), "next opening asks again")
	_end()


func test_linked_account_is_never_asked() -> void:
	_begin(true, true, false)
	check(not GoogleInvite.wanted(PackedStringArray(), _acc, false), "linked: no question")
	_end()


func test_not_on_first_opening_nor_without_config() -> void:
	_begin(true, false, true)
	check(not GoogleInvite.wanted(PackedStringArray(), _acc, false), "first opening: the welcome asks")
	_end()
	_begin(false, true, true)
	check(not GoogleInvite.wanted(PackedStringArray(), _acc, false), "no Supabase config: nothing that cannot work")
	_end()


func test_later_closes_without_network() -> void:
	_begin(true, true, true)
	var holder := Node.new()
	_root().add_child(holder)
	var d: DialogoDekotora = GoogleInvite.offer(holder, _acc)
	check(d.buttons.has(GoogleInvite.LINK) and d.buttons.has(GoogleInvite.LATER), "link and later")
	check_eq(d.cancel_id, GoogleInvite.LATER, "Esc / Back = later")
	d.choose(GoogleInvite.LATER)
	check_eq(_calls[0], 0, "later: nothing sent")
	check(not GoogleInvite.wanted(PackedStringArray(), _acc, false), "and not asked again now")
	holder.free()
	_end()


func test_linked_shows_on_the_left_and_in_options() -> void:
	_begin(true, true, false)
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	_root().add_child(holder)
	var t: TitleScreen = TitleScreen.make()
	holder.add_child(t)
	t._layout()
	check(t.linked_badge.visible and t.linked_badge.get_parent() == t._left, "linked plate at the bottom left")
	check(not t.google_button.visible, "no link key any more")
	check(t._left.position.x + t._left.size.x < t.enter_button.position.x, "does not cover ENTRAR")
	holder.free()
	var op := OptionsPanel.new()
	_root().add_child(op)
	op._show("account")
	var plate: Control = op.find_child("LinkedBadge", true, false) as Control
	check(plate != null and plate.visible, "Options: linked plate")
	check(not (op.find_child("LinkGoogle", true, false) as Button).visible, "Options: no link key")
	op.free()
	TitleScreen.reset_session()
	_end()


func test_guest_has_no_linked_plate_in_options() -> void:
	_begin(true, true, true)
	var op := OptionsPanel.new()
	_root().add_child(op)
	op._show("account")
	check(not (op.find_child("LinkedBadge", true, false) as Control).visible, "guest: no linked plate")
	check((op.find_child("LinkGoogle", true, false) as Button).visible, "guest: link key")
	op.free()
	_end()
