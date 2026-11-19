class_name VoicePicker
extends VBoxContainer
## T-484: the player's voice picker, a kit component (scenes/ui/kit/VoicePicker.tscn) used by the sign-up (step
## "SUA VOZ NO RÁDIO", right after the character), the garage (MECÂNICA > BUZINA) and the Profile (T-485).
##  - Two tab keys MASCULINAS / FEMININAS (opens on the row of the current voice); under them the cards of that row
##    (VoiceCard: speaker icon, "Voz N" or the approved name, ▶). Only voices of the common bank with every line
##    generated (PlayerVoiceCatalog.pickable): never a boss voice (block list), never an id on screen.
##  - ▶ plays the sample line and does not choose; the subtitle shows inside that card (VoiceCard.show_line), so it is
##    visible even deep in the garage's scrolled list.
##  - Tapping a card chooses: gs.set_voice (saved in the profile, sent as the id `voice` in multiplayer; the next race
##    line of the voice button / wheel uses it), plays the sample and emits `picked`.
## Usage: `var p := VoicePicker.make(GameState); box.add_child(p); p.picked.connect(...)`.

signal picked(vid: String)
signal listened(vid: String)

const SCENE := "res://scenes/ui/kit/VoicePicker.tscn"
const GENDERS: Array[String] = ["m", "f"]

var gs: Node = null
var px: int = 14
var tab: String = "m"
var cards: Dictionary = {}                     # vid -> VoiceCard (the open row only)
var tabs: Dictionary = {}                      # "m"/"f" -> Button
var grid: HFlowContainer
var last_line: String = ""                     # subtitle of the last sample played ("“...”")
var _built: bool = false


static func make(gs_: Node, px_: int = 14) -> VoicePicker:
	var p := VoicePicker.new()
	p.setup(gs_, px_)
	return p


func _ready() -> void:
	if not _built:                             # dropped in a scene from the editor: the real profile
		setup(get_node_or_null("/root/GameState"), px)


func setup(gs_: Node, px_: int = 14) -> void:
	gs = gs_
	px = px_
	_built = true
	name = "VoicePicker" if name == "" or name.begins_with("@") else name
	for c in get_children():
		c.queue_free()
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bar := HBoxContainer.new()
	bar.name = "Tabs"
	bar.add_theme_constant_override("separation", 8)
	add_child(bar)
	for g in GENDERS:
		var count: int = PlayerVoiceCatalog.pickable(g).size()
		var b: Button = GarageKeys.key(Tr.t("voice.pick.tab_" + g, [count]), "", false, 44.0, px + 1, true)
		b.name = "Tab_" + g
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = count == 0
		b.pressed.connect(show_tab.bind(g))
		bar.add_child(b)
		tabs[g] = b
	grid = HFlowContainer.new()
	grid.name = "Cards"
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	var cur: String = current()
	show_tab(PlayerVoiceCatalog.gender_of(cur) if cur != "" else "m")


## The voice the player has now (the profile's, or the default of the protagonist).
func current() -> String:
	return String(gs.call("player_voice")) if gs != null and gs.has_method("player_voice") else ""


func show_tab(g: String) -> void:
	if PlayerVoiceCatalog.pickable(g).is_empty():
		g = "f" if g == "m" else "m"
	tab = g
	for k in tabs:
		GarageKeys.style(tabs[k] as Button, String(k) == g)
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	cards.clear()
	var cur: String = current()
	var named: bool = PlayerVoiceCatalog.current().names_approved
	for vid in PlayerVoiceCatalog.pickable(g):
		var sub: String = Tr.t("voice.pick.number", [PlayerVoiceCatalog.number_of(vid)]) if named else ""
		var card: VoiceCard = VoiceCard.make(vid, VoicePickList.short_name(vid), sub, vid == cur, px)
		card.pressed.connect(choose.bind(vid))
		card.listen_pressed.connect(listen)
		grid.add_child(card)
		cards[vid] = card


## ▶: plays the sample of `vid` and shows its subtitle (does not choose).
func listen(vid: String) -> void:
	last_line = VoicePickList.preview(gs, vid)
	for k in cards:
		var c: VoiceCard = cards[k]
		if is_instance_valid(c):
			var me: bool = String(k) == vid
			c.set_playing(VoicePickList.sample_secs(vid) if me else 0.0)
			c.show_line(last_line if me else "")
	listened.emit(vid)


## Card tapped: chooses `vid` (saved), lights its card and plays the sample.
func choose(vid: String) -> void:
	if gs != null and current() != vid:
		gs.call("set_voice", vid)
	for k in cards:
		var c: VoiceCard = cards[k]
		if is_instance_valid(c):
			c.set_on(String(k) == current())
	listen(vid)
	picked.emit(vid)


## Screenshots (tools/capture_t484.sh): `--voice-names` = show the proposed names as if approved, `--voice-tab=f`
## = open the female row, `--voice-listen=N` = press ▶ on the N-th card of the open row (subtitle in the card + lit waves).
func apply_debug_args(args: PackedStringArray = OS.get_cmdline_user_args()) -> void:
	for a in args:
		if a == "--voice-names" and not PlayerVoiceCatalog.current().names_approved:
			var c: PlayerVoiceCatalog = PlayerVoiceCatalog.current().duplicate(true) as PlayerVoiceCatalog
			c.names_approved = true
			PlayerVoiceCatalog.use(c)
			show_tab(tab)
	for a in args:
		if a.begins_with("--voice-tab="):
			show_tab(a.substr(12))
	if "--voice-scroll" in args and is_inside_tree():          # garage: scroll the list so the tabs sit at the top
		get_tree().create_timer(4.2).timeout.connect(func() -> void:
			var sc: ScrollContainer = null
			var n: Node = get_parent()
			while n != null and sc == null:
				sc = n as ScrollContainer
				n = n.get_parent()
			var bar: Control = get_node_or_null("Tabs") as Control
			if sc != null and bar != null:
				sc.scroll_vertical = int(bar.global_position.y - sc.global_position.y) + sc.scroll_vertical - 30)
	for a in args:
		if a.begins_with("--voice-listen="):
			var ids: Array = cards.keys()
			var i: int = int(a.substr(15)) - 1
			if i >= 0 and i < ids.size() and is_inside_tree():
				var vid: String = String(ids[i])
				get_tree().create_timer(4.5).timeout.connect(func() -> void:   # still playing at the 6 s shot
					if is_instance_valid(self):
						listen(vid))


## Every text the picker shows now (tests: no technical id on screen).
func shown_texts() -> Array[String]:
	var out: Array[String] = []
	for n in find_children("*", "Control", true, false):
		if n is Label:
			out.append((n as Label).text)
		elif n is Button:
			out.append((n as Button).text)
		out.append((n as Control).tooltip_text)
	return out
