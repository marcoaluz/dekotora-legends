class_name CampaignBriefing
extends PanelContainer
## T-301 / T-304 / T-313: the CAMPANHA screen ("Choose the highway"): the chapter's boss face on the left (plate of the
## menu), the map in the middle (RoadMap: Japan -> chapter zoom, the stage roads, padlocks, the player's truck) and,
## on the right, the stages of the chapter and the CURRENT one (route, time of day, rival, record, prize of the first
## win). CORRER plays the dialogue BEFORE the stage (DialogueBox) and then starts the race (GameState.start_stage).
## Back from a stage race (GameState.campaign_outro) it plays the dialogue AFTER it (win or lose) and shows the prize.
## When the rival refuses (Fame / Destaque) or the stage needs more Fame, the button opens FRETES (the career of
## deliveries, where Fame is earned). With everything won: REVANCHE against the boss (no prize).
## T-380: the right column is the STAGE SELECT of the 12 stages (StageCard: name, duration = music + 5 s on a metal plate, boss
## face, truck level 1/2/final, drawn time/weather icon, best time, padlock + reason). Won and current stages can be picked
## (a won one is raced again without the prize).

signal back_pressed
signal race_pressed
signal market_pressed
signal quick_pressed                                       # T-434: empty tank -> the free quick race

var stage: CampaignStageDef               # stage of the button (the current one, or the boss for a rematch)
var chapter: CampaignChapterDef
var rival: RivalDef
var boss: RivalDef
var refused: bool = false
var locked: bool = false                  # the current stage still needs more Fame (stage.fame_required)
var all_done: bool = false
var main_button: Button
var road_map: RoadMap
var dialogue: DialogueBox
var quiet: bool = false                   # tests: no voices
var _gs: Node
var _reward_box: DialogoDekotora
var picked_id: String = ""                # T-380: stage chosen in the list ("" = the current one)
var stage_list: VBoxContainer


## Boss of the chapter of `route_def`'s region (or of the first chapter): RivalDef or null. (Kept for FRETES.)
static func rival_for(_route_def: RouteDef) -> RivalDef:
	var camp: CampaignDef = CampaignDef.main()
	for c in camp.chapters:
		var b: CampaignStageDef = c.boss_stage()
		if b != null:
			return b.rival()
	return null


func build(gs: Node, _legacy: Variant = null) -> void:
	name = "CampaignBriefing"
	_gs = gs
	var camp: CampaignDef = gs.campaign()
	var nxt: CampaignStageDef = gs.campaign_next()
	all_done = nxt == null
	chapter = camp.chapter_of(String(nxt.id)) if nxt != null else (camp.chapters.back() if not camp.chapters.is_empty() else null)
	stage = nxt if nxt != null else (chapter.stages.back() if chapter != null and not chapter.stages.is_empty() else null)   # T-369: all won = rematch with the LAST boss
	if nxt == null and GameEdition.is_demo():             # T-519: demo all won = rematch with the last DEMO boss (f04)
		stage = GameEdition.last_allowed(chapter)
	var pk: CampaignStageDef = camp.stage(picked_id) if picked_id != "" else null
	if pk != null and gs.campaign_status(pk) != "locked":
		stage = pk                                        # T-380: chosen in the stage select
	rival = stage.rival() if stage != null else null
	boss = rival                                          # T-369: the plate shows the CURRENT boss (7 bosses, no spoiler of the last one)
	var vc: VoiceCache = VoiceCache.of()                  # T-461: the boss's lines read in the background for the dialogue
	if vc != null and rival != null:
		vc.warm([rival.voice])
	theme = UiTheme.make()
	add_theme_stylebox_override("panel", UiTheme.box(Color(0.05, 0.06, 0.11, 0.92), Color(UiTheme.GOLD, 0.35), 1, 12, 16))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 24.0
	offset_top = 16.0
	offset_right = -24.0
	offset_bottom = -16.0
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	add_child(root)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	root.add_child(head)
	var k: TextureRect = UiKit._icon_rect("flag", 26.0, UiTheme.GOLD)   # T-309: icon, no Japanese script
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(k)
	head.add_child(UiKit.heading(Tr.t("menu.campaign"), 26))
	var sub: Label = UiKit.heading(Tr.t("campaign.choose_highway"), 18, UiTheme.TEXT_DIM, false)
	sub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(sub)
	head.add_child(UiKit.spacer())
	var demo_tag: Control = DemoBadge.make()              # T-519: "Demo: chefes 1 a 4" (null in the full game)
	if demo_tag != null:
		demo_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(demo_tag)
	if chapter != null:
		var ch: Label = UiKit.heading(Tr.t(chapter.name_key), 18, UiTheme.GOLD)
		ch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(ch)
	var fuel: Control = EcoUi.fuel_plate(gs)              # T-434: combustivel (so com o interruptor)
	if fuel != null:
		fuel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(fuel)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	if boss != null:                                     # T-304: the boss's face, always well visible
		var bp: RivalPortrait = RivalPortrait.make(boss, Tr.t("briefing.boss"), 150.0)
		bp.name = "BossPlate"
		body.add_child(bp)
	road_map = RoadMap.new()
	road_map.name = "RoadMap"
	var moved: String = String(gs.campaign_outro.get("stage", "")) if bool(gs.campaign_outro.get("won", false)) else ""
	if chapter != null:
		road_map.setup(gs, chapter, moved)
	road_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	road_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(road_map)
	body.add_child(_info(gs))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	root.add_child(foot)
	var back: Button = UiKit.back_button()
	back.pressed.connect(func() -> void: back_pressed.emit())
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	if refused or locked:
		main_button = UiKit.primary_button(Tr.t("menu.freight"), "package", Vector2(220, 46))
		main_button.pressed.connect(func() -> void: market_pressed.emit())
	else:
		var label: String = Tr.t("briefing.race")
		if all_done and picked_id == "":
			label = Tr.t("campaign.replay_boss")
		elif gs.campaign_status(stage) == "won":
			label = Tr.t("campaign.replay")                   # T-380: a won stage again (no prize)
		main_button = UiKit.primary_button(label, "flag", Vector2(220, 46))
		main_button.pressed.connect(press_race)
	foot.add_child(main_button)
	if not gs.campaign_outro.is_empty():
		_outro.call_deferred(gs.campaign_outro.duplicate(true))
		gs.campaign_outro = {}
	elif not quiet and picked_id == "":
		_ask_protagonist.call_deferred()


## T-369: the first time the Campaign opens the player chooses the protagonist (Kaito or Aiko); `-- --protagonist=male|female`
## chooses by flag (prints, tests).
func _ask_protagonist() -> void:
	if _gs == null or String(_gs.call("protagonist")) != "":
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--protagonist="):
			_gs.call("set_protagonist", "%s_protagonist" % a.substr(14))
			return
	var picker: ProtagonistPicker = ProtagonistPicker.ask(get_parent() if get_parent() != null else self)   # T-466: in a DialogoDekotora
	picker.chosen.connect(func(id: String) -> void: _gs.call("set_protagonist", id))


## Right column: the stages of the chapter and the details of the current one.
func _info(gs: Node) -> Control:
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(330, 0)               # T-380: room for the stage cards
	info.add_theme_constant_override("separation", 5)
	if chapter == null or stage == null:
		return info
	var n: Vector2i = CampaignProgress.counts(gs.profile, gs.campaign())
	info.add_child(UiTheme.label(Tr.t("menu.radio_campaign", [n.x, n.y]), 13, UiTheme.GOLD))
	var scroll := TouchScroll.new()                      # T-380: the 12 stages (StageCard); the list scrolls on the phone
	scroll.name = "StageScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, 150)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.add_child(scroll)
	stage_list = VBoxContainer.new()
	stage_list.name = "StageList"
	stage_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_list.add_theme_constant_override("separation", 3)
	scroll.add_child(stage_list)
	var sel_card: Control = null
	for s in chapter.stages:
		var card: StageCard = StageCard.make(gs, s, gs.campaign_status(s), s == stage)
		card.picked.connect(select_stage)
		stage_list.add_child(card)
		if s == stage:
			sel_card = card
	if sel_card != null and scroll.is_inside_tree():
		scroll.ensure_control_visible.call_deferred(sel_card)
	info.add_child(UiKit.divider())
	if all_done:
		var done_key: String = GameEdition.current().all_done_key if GameEdition.is_demo() else ""   # T-519
		var ad: Label = UiKit.heading(Tr.t(done_key if done_key != "" else "campaign.all_done"), 15, UiTheme.GOOD)
		ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(ad)
	var r: RouteDef = stage.route()
	var tag2: String = Tr.t("campaign.boss_n", [stage.number]) if stage.boss else Tr.t("campaign.stage_n", [stage.number])
	info.add_child(UiTheme.label(tag2.to_upper(), 12, Color("#ff2a2a") if stage.boss else UiTheme.GOLD))
	var rt: Label = UiKit.heading(Tr.t("camp.%s.name" % stage.id), 18)
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(rt)
	var when := HBoxContainer.new()                       # T-380: scenery + time/weather (drawn icon, drop + bolt when it rains)
	when.add_theme_constant_override("separation", 6)
	when.add_child(WeatherIcon.of_climate(stage.climate_id(), 22.0))
	when.add_child(UiTheme.label(Tr.t("campaign.at_time", [Tr.t("scenery." + String(r.scenery)) if r != null else "",
		Tr.t(RaceClimate.key(stage.climate_id())).to_lower()]), 13, UiTheme.TEXT_DIM))
	info.add_child(when)
	var diff_row: Control = RivalDifficultyRow.row(gs)  # T-606: Dificuldade dos rivais (switch dificuldade_ajustavel)
	if diff_row != null:
		info.add_child(diff_row)
	var lvl: String = stage.rival_level_label()
	if lvl != "":
		var ll2: Label = UiTheme.label(" · " + (Tr.t("campaign.level_final") if lvl == "final" else Tr.t("campaign.level_n", [lvl])), 13, UiTheme.TEXT_DIM)
		ll2.name = "TruckLevel"
		when.add_child(ll2)
	var cur: StageDef = stage.stage_def()                 # T-370: the big metal plate: how long the stage lasts
	if StageDef.ACTIVE_IN_RACE and cur != null and cur.has_music():
		var dr := HBoxContainer.new()
		dr.add_theme_constant_override("separation", 8)
		dr.add_child(UiTheme.label(Tr.t("stage.duration"), 12, UiTheme.TEXT_DIM))
		dr.add_child(StagePlate.make(cur, true))
		info.add_child(dr)
	if rival != null and rival != boss:
		info.add_child(RivalPortrait.make(rival, Tr.t("briefing.rival"), 0.0, true))
	var rec: Dictionary = CampaignProgress.stats(gs.profile, String(stage.id))
	if RaceRecord.best_time(rec, String(stage.route_id)) >= 0.0:        # T-328: m:ss,cc, no impossible debug times
		info.add_child(UiTheme.label(Tr.t("briefing.record", [RaceRecord.shown(rec, String(stage.route_id), "")]), 13, UiTheme.CYAN))
	if gs.campaign_status(stage) != "won":
		var prize: Label = UiTheme.label(Tr.t("campaign.reward", [_prize_text(stage)]), 12, UiTheme.GOLD.lerp(Color.WHITE, 0.3))
		prize.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(prize)
		locked = gs.campaign_status(stage) == "fame"
		if locked:
			var ll: Label = UiTheme.label(Tr.t("briefing.locked", [stage.fame_required, int(gs.fame())]), 13, UiTheme.WARN)
			ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(ll)
		var refusal: Dictionary = gs.stage_refusal(stage)
		refused = not locked and not bool(refusal.get("ok", true))
		if refused:
			var rl: Label = UiTheme.label("%s: “%s”" % [String(refusal["name"]), String(refusal["line"])], 13, UiTheme.WARN)
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(rl)
			info.add_child(UiTheme.label(Tr.t("briefing.needs", [int(refusal["min_fame"]), int(refusal["min_destaque"])]), 12, UiTheme.TEXT_DIM))
		elif not locked and rival != null and rival.taunt_key != "":
			var tl: Label = UiTheme.label("“%s”" % Tr.t(rival.taunt_key), 12, UiTheme.TEXT)
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tl.max_lines_visible = 2                      # T-380: the stage list needs the height
			info.add_child(tl)
	return info


static func _prize_text(s: CampaignStageDef) -> String:
	var parts: PackedStringArray = [Tr.yen(EcoGame.stage_reward_money(s.reward_money)), "+%d %s" % [s.reward_fame, Tr.t("result.fame")]]
	var n_parts: int = s.reward_parts().size() + BossRewards.unlocked_by(s, CampaignDef.main()).size()   # T-397: pinturas do chefe
	if n_parts > 0:
		parts.append(Tr.t("campaign.reward_parts", [n_parts]))
	return " · ".join(parts)


## Prints (main_menu --dialog-line=N / --campaign-dialog=skip): jump to line N of the open dialogue / close it.
func debug_line(n: int) -> void:
	if dialogue != null:
		dialogue.index = n - 2
		dialogue.next()


func debug_skip() -> void:
	if dialogue != null:
		dialogue.finish()


## T-380: a stage picked in the list (won or current): the screen is rebuilt around it.
func select_stage(id: String) -> void:
	var s: CampaignStageDef = _gs.campaign().stage(id) if _gs != null else null
	if s == null or _gs.campaign_status(s) == "locked" or dialogue != null:
		return
	picked_id = id
	for c in get_children():
		remove_child(c)
		c.queue_free()
	refused = false
	locked = false
	build(_gs)
	if main_button != null:
		main_button.grab_focus.call_deferred()


## CORRER / REVANCHE: the dialogue BEFORE the stage, then the race.
func press_race() -> void:
	if stage == null or dialogue != null:
		return
	if not bool(EcoGame.race_gate(_gs, "stage")["ok"]):   # T-434: tanque vazio -> esperar ou corrida rapida gratis
		EcoUi.fuel_notice(get_parent() if get_parent() != null else self, _gs, func() -> void: quick_pressed.emit())
		return
	_show_dialogue(stage.intro, func() -> void:
		_gs.start_stage(stage)
		race_pressed.emit(), "intro")


func _show_dialogue(lines: Array[Dictionary], done: Callable, group: String = "intro") -> void:
	if lines.is_empty():
		done.call()
		return
	dialogue = DialogueBox.make(stage.rival() if stage != null else rival, lines, Color(String(_gs.profile.get("paint", "#e9eef5"))),
			group, CampaignVoice.context_of(stage))           # T-461: the boss's own line for each moment
	dialogue.quiet = quiet
	dialogue.finished.connect(func() -> void:
		dialogue = null
		done.call())
	if get_parent() != null:
		get_parent().add_child(dialogue)
	else:
		add_child(dialogue)


## Back from a stage race: the dialogue AFTER it (win / lose) and the prize of the first win.
func _outro(o: Dictionary) -> void:
	var s: CampaignStageDef = _gs.campaign().stage(String(o.get("stage", "")))
	if s == null:
		return
	var won: bool = bool(o.get("won", false))
	var keep: CampaignStageDef = stage
	stage = s                                             # the dialogue is with the rival of THAT stage
	_show_dialogue(s.outro_win if won else s.outro_lose, func() -> void:
		stage = keep
		var rw: Dictionary = o.get("reward", {}) as Dictionary
		var demo_end: bool = won and bool(rw.get("first", false)) and demo_finished(_gs)   # T-519: the last demo boss
		if bool(rw.get("first", false)):
			_show_reward(rw, demo_end)
		elif demo_end:
			show_demo_end(), "outro_win" if won else "outro_lose")


## T-519: in the demo, is every demo stage won? (false in the full game)
static func demo_finished(gs: Node) -> bool:
	return GameEdition.is_demo() and gs != null and CampaignProgress.next_stage(gs.profile, gs.campaign()) == null


## T-519: the "end of the demo" box (after the 4th boss): what the full game brings; OK closes it (the game goes on:
## freights, garage, quick race and rematches stay open).
func show_demo_end() -> DialogoDekotora:
	var ed: EditionDef = GameEdition.current()
	var dlg: DialogoDekotora = Dialogos.aviso(GameEdition.text(ed.end_title_key), GameEdition.text(ed.end_text_key), "",
			{"nome": "DemoEnd", "pai": self, "icone": "laurel", "som": not quiet})
	dlg.answered.connect(func(_id: String) -> void:
		if is_instance_valid(main_button) and main_button.is_inside_tree():
			main_button.grab_focus())
	return dlg


## T-466: the prize of the first win as a DialogoDekotora (the full prize screen comes with T-467): money (LED amber),
## Fame (cyan dot) and each part with its garage miniature, PEGAR O PRÊMIO as the neon (also Esc / Back: it only closes).
static func reward_dialog(gs: Node, rw: Dictionary, parent: Node, quiet_: bool = false) -> DialogoDekotora:
	var v := VBoxContainer.new()
	v.name = "RewardBody"
	v.add_theme_constant_override("separation", 6)
	var money: Label = KitPalette.label("+ " + Tr.yen(int(rw.get("money", 0))), KitPalette.mono(), 26, KitPalette.LED_AMBER)
	money.name = "Money"
	v.add_child(money)
	var fame: Label = KitPalette.label("+%d %s" % [int(rw.get("fame", 0)), Tr.t("result.fame")], KitPalette.display(), 20, KitPalette.CYAN)
	fame.name = "Fame"
	v.add_child(fame)
	for pid in String(rw.get("part", "")).split(",", false):
		var pd: PartDef = gs.part(pid.strip_edges())
		if pd != null:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var thumb: Control = PartThumbs.frame("parts", String(pd.id), "wrench", 54.0) if PartThumbs.has("parts", String(pd.id)) 				else UiKit.part_thumb(pd, Vector2(96, 54))       # T-271 miniature of the garage (the exclusive mural)
			thumb.custom_minimum_size.x = 96.0
			row.add_child(thumb)
			var pl: Label = KitPalette.label(Tr.t("campaign.got_part", [Tr.t(pd.display_key)]), KitPalette.text(true), 15, KitPalette.GOLD)
			pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			pl.custom_minimum_size = Vector2(260, 0)
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(pl)
			v.add_child(row)
	return Dialogos.aviso(Tr.t("campaign.won_reward"), "", Tr.t("campaign.collect"),
			{"nome": "CampaignReward", "pai": parent, "icone": "laurel", "corpo": v, "som": not quiet_})


func _show_reward(rw: Dictionary, then_demo_end: bool = false) -> void:
	var dlg: DialogoDekotora = reward_dialog(_gs, rw, self, quiet)
	_reward_box = dlg
	dlg.answered.connect(func(_id: String) -> void:
		_reward_box = null
		if then_demo_end:                                 # T-519: after the prize of the 4th boss, the end of the demo
			show_demo_end()
		elif is_instance_valid(main_button) and main_button.is_inside_tree():
			main_button.grab_focus())
	if not quiet and get_node_or_null("/root/AudioBus") != null:
		AudioBus.play_sfx("record_sparkle")
