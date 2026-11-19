class_name ProfileCareer
extends RefCounted
## T-485: the CARREIRA tab of the Profile, read from the save (CareerStats + campaign progress + garage). Groups =
## brass tag over glass; numbers = CountUpLabel (panel digits) that count up once when the tab opens ("Reduzir efeitos":
## final value at once); the bosses beaten = the 7 bosses' framed portraits (BossPortrait), the ones not beaten dark.
## A number that an old save could not count ends with "*" and the note "contado desde a versão X" closes the page.

const COUNT_S: float = 0.9
const BOSS_PX: float = 52.0


## Rows of the page, pure (tests): [{group, rows: [[key, value, fmt, partial_key]]}]. fmt: CountUpLabel.Fmt or -1 =
## text already formatted (value is a String).
static func groups(gs: Node) -> Array[Dictionary]:
	var p: Dictionary = gs.profile
	var st: Dictionary = CareerStats.data(p)
	var camp: CampaignDef = CampaignDef.main()
	var stages: Vector2i = CareerStats.stages(p, camp)
	var grade: int = int(st.get("best_grade", -1))
	var spent: int = int(st["spent_parts"]) + int(st["spent_trucks"]) + int(st["spent_repair"]) + int(st["spent_paint"])
	var lost: int = int(st["lost_cargo"]) + int(st["lost_damage"])
	var rar: Dictionary = st.get("parts_rarity", {})
	var rar_txt: PackedStringArray = []
	for r in CareerStats.RARITIES:
		if int(rar.get(r, 0)) > 0:
			rar_txt.append("%s %d" % [Tr.t("rarity." + r), int(rar.get(r, 0))])
	var play: int = int(float(st["play_s"]))
	var I: int = CountUpLabel.Fmt.INT
	var Y: int = CountUpLabel.Fmt.YEN
	return [
		{"group": "races", "rows": [["disputed", st["races"], I, "races"], ["wins", st["wins"], I, "wins"],
			["losses", st["losses"], I, "losses"], ["rate", roundi(CareerStats.win_rate(p) * 100.0), CountUpLabel.Fmt.PCT, "races"]]},
		{"group": "campaign", "rows": [["bosses", "", -2, ""], ["stages", "%d / %d" % [stages.x, stages.y], -1, ""],
			["best_grade", RaceGrade.letter(grade) if grade >= 0 else Tr.t("profile.career.none"), -1, "best_grade"]]},
		{"group": "freight", "rows": [["freights", st["freights"], I, "freights"], ["cargo_lost", st["freights_cargo_lost"], I, "freights_cargo_lost"],
			["clean", st["cargo_clean"], I, "cargo_clean"]]},
		{"group": "money", "rows": [["earned", st["earned"], Y, "earned"], ["spent", spent, Y, "spent_repair"],
			["spent_parts", st["spent_parts"], Y, "spent_parts"], ["spent_trucks", st["spent_trucks"], Y, "spent_trucks"],
			["spent_repair", st["spent_repair"], Y, "spent_repair"], ["spent_paint", st["spent_paint"], Y, "spent_paint"],
			["lost", lost, Y, "lost_cargo"], ["lost_cargo", st["lost_cargo"], Y, "lost_cargo"], ["lost_damage", st["lost_damage"], Y, "lost_damage"]]},
		{"group": "garage", "rows": [["trucks", trucks_owned(gs), I, ""], ["parts", st["parts_bought"], I, "parts_bought"],
			["parts_rarity", " · ".join(rar_txt) if not rar_txt.is_empty() else "-", -1, "parts_rarity"],
			["broken", st["parts_broken"], I, "parts_broken"]]},
		{"group": "road", "rows": [["km", "%s %s" % [_km(float(st["km_m"])), Tr.t("profile.career.km_unit")], -1, "km_m"],
			["play", Tr.t("profile.career.play_fmt", [play / 3600, (play / 60) % 60]), -1, "play_s"],
			["top", "%d %s" % [roundi(float(st["top_speed"]) * 3.6), Tr.t("profile.career.kmh_unit")], -1, "top_speed"],
			["crashes", st["crashes"], I, "crashes"]]},
	]


## Bodies the player can drive now (free models + the bought ones).
static func trucks_owned(gs: Node) -> int:
	var n: int = 0
	for f in DirAccess.get_files_at("res://data/bodies/"):
		var id: String = f.trim_suffix(".remap").trim_suffix(".tres")
		if f.contains(".tres") and bool(gs.call("body_owned", id)):
			n += 1
	return n


static func _km(m: float) -> String:
	var km: float = m / 1000.0
	return ("%.1f" % km).replace(".", ",") if Tr.language() == "pt-BR" else "%.1f" % km


static func build(s: ProfileScreen, box: VBoxContainer) -> void:
	var counters: Array[CountUpLabel] = []
	var any_partial: bool = false
	for grp in groups(s.gs):
		var g: VBoxContainer = OptionsKit.group(box, Tr.t("profile.career." + String(grp["group"])))
		g.name = "Career_" + String(grp["group"])
		for r in grp["rows"]:
			var key: String = String(r[0])
			var partial: bool = String(r[3]) != "" and CareerStats.is_partial(s.gs.profile, String(r[3]))
			any_partial = any_partial or partial
			if int(r[2]) == -2:
				_bosses(s, g)
				continue
			var row := HBoxContainer.new()
			row.name = "Row_" + key
			row.add_theme_constant_override("separation", 8)
			g.add_child(row)
			var cap: Label = KitPalette.label("" if key == "parts_rarity" else Tr.t("profile.career." + key), KitPalette.text(), 14,
				KitPalette.TEXT if not key.begins_with("spent_") and not key.begins_with("lost_") else KitPalette.TEXT_DIM)
			if key.begins_with("spent_") or key.begins_with("lost_"):
				cap.text = "   " + cap.text
			cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(cap)
			var val: Label
			if int(r[2]) >= 0:
				var cu: CountUpLabel = CountUpLabel.make(float(r[1]), int(r[2]), 16, KitPalette.LED_AMBER)
				counters.append(cu)
				val = cu
			else:
				val = KitPalette.label(String(r[1]), KitPalette.mono(), 15, KitPalette.LED_AMBER)
				val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				if key == "best_grade" and int(CareerStats.data(s.gs.profile).get("best_grade", -1)) >= 0:
					val.add_theme_font_override("font", KitPalette.display(true))   # S/A/B/C: in mono the S reads as 5
					val.add_theme_font_size_override("font_size", 20)
					val.add_theme_color_override("font_color", KitPalette.GOLD)
			val.name = "Value"
			if key == "parts_rarity":
				val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				val.add_theme_font_size_override("font_size", 13)
			row.add_child(val)
			var star: Label = KitPalette.label("*" if partial else " ", KitPalette.mono(), 14, KitPalette.TEXT_DIM)
			star.custom_minimum_size.x = 10
			row.add_child(star)
	if any_partial:
		var st: Dictionary = CareerStats.data(s.gs.profile)
		var note: Label = OptionsKit.hint(box, Tr.t("profile.career.since", [String(st.get("since", CareerStats.GAME_VERSION)),
			String(st.get("since_date", ""))]))
		note.name = "SinceNote"
	_count_up(s, counters)


static func _bosses(s: ProfileScreen, g: VBoxContainer) -> void:
	var camp: CampaignDef = CampaignDef.main()
	var beaten: Array[String] = CareerStats.bosses_beaten(s.gs.profile, camp)
	var head := HBoxContainer.new()
	head.name = "Row_bosses"
	g.add_child(head)
	var cap: Label = KitPalette.label(Tr.t("profile.career.bosses"), KitPalette.text(), 14, KitPalette.TEXT)
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(cap)
	var order: Array[String] = boss_order(camp)
	var val: Label = KitPalette.label("%d / %d" % [beaten.size(), order.size()], KitPalette.mono(), 15, KitPalette.LED_AMBER)
	val.name = "Value"
	head.add_child(val)
	head.add_child(KitPalette.label(" ", KitPalette.mono(), 14, KitPalette.TEXT_DIM))
	var flow := HFlowContainer.new()
	flow.name = "Bosses"
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	g.add_child(flow)
	for i in order.size():
		var id: String = order[i]
		var pic: Control = BossPortrait.make(id, first_stage_of(camp, id), BossFrames.Shape.ROUND, BOSS_PX)
		pic.name = "Boss_" + id
		var won: bool = id in beaten
		pic.modulate = Color.WHITE if won else Color(0.28, 0.3, 0.38, 0.85)
		pic.tooltip_text = String(CharacterRegistry.find(id).display_name) if CharacterRegistry.find(id) != null else id
		pic.set_meta("beaten", won)
		flow.add_child(pic)


## The bosses in the order they first appear in the Campaign (stage characters).
static func boss_order(camp: CampaignDef) -> Array[String]:
	var out: Array[String] = []
	for st in camp.all_stages():
		var sd: StageDef = st.stage_def()
		if st.boss and sd != null and sd.character_id != "" and not sd.character_id in out:
			out.append(sd.character_id)
	return out


static func first_stage_of(camp: CampaignDef, id: String) -> int:
	var n: int = 0
	for st in camp.all_stages():
		n += 1
		var sd: StageDef = st.stage_def()
		if sd != null and sd.character_id == id:
			return n
	return 1


## The numbers count up once (0.9 s, ease-out) unless "Reduzir efeitos" is on.
static func _count_up(s: ProfileScreen, counters: Array[CountUpLabel]) -> void:
	if counters.is_empty() or KitPalette.reduced_fx() or not s.is_inside_tree():
		return
	for c in counters:
		c.set_k(0.0)
	var tw: Tween = s.create_tween()
	tw.tween_method(func(k: float) -> void:
		for c in counters:
			if is_instance_valid(c):
				c.set_k(k), 0.0, 1.0, COUNT_S)                      # (CountUpLabel already eases out)
