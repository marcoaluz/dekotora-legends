class_name RivalBehaviorView
extends RefCounted
## T-606 (editor only; docs/CORRIDA_E_CHEFES.md 10 "Editor de rivais"): the COMPORTAMENTO part of the rival sheet.
## Base profile (the 4 common ones, or "estradeiro" by the aggression of the sheet), the knobs of RivalBehavior as
## adjustments over it (RivalDef.behavior_tweaks: a value equal to the base is not stored), the states he may use
## (Bloquear) and the second phase; for a boss, his BossProfile (style, hint, the 3 bars of his truck) is the base.
## ▶ Testar runs 60 s of a bot race on the chosen stage (RivalBehaviorTest) and draws the distance and the events.
## Nothing here changes a race while the switch ritmo_disputa is off (the brain is what reads the profile).

const TEMPERAMENTS: Array[String] = ["balanced", "cold", "hot", "precise", "provoker"]
## field -> [i18n key, scale to the spin box, min, max] (the spin box shows value x scale as an integer)
const KNOBS: Array = [["aggression", 100.0, 0, 100], ["lane_defense", 100.0, 0, 100], ["patience", 100.0, 0, 100],
	["draft_use", 100.0, 0, 100], ["risk", 100.0, 0, 8], ["error_pressure", 100.0, 0, 100], ["horn_reaction", 100.0, -100, 100],
	["persistence_s", 1.0, 0, 120], ["phase2_at", 100.0, 0, 95]]

static var test_stage: String = ""


## The profile the adjustments start from (boss: his BossProfile Level 1; else the chosen common one / estradeiro).
static func base_of(rv: RivalDef) -> RivalBehavior:
	var prof: BossProfile = BossProfile.find(rv.id) if rv.boss else null
	if prof != null:
		return prof.behavior(1)
	var b: RivalBehavior = RivalBehavior.find(rv.behavior) if rv.behavior != &"" else null
	return b if b != null else RivalBehavior.from_aggression(rv.aggression)


static func build(box: VBoxContainer, ed: Node, rv: RivalDef) -> void:
	box.add_child(RivalSheetView._section("creator.sec.behavior"))
	var base: RivalBehavior = base_of(rv)
	var eff: RivalBehavior = RivalBehavior.with_tweaks(base, rv.behavior_tweaks)
	var prof: BossProfile = BossProfile.find(rv.id) if rv.boss else null
	box.add_child(RivalSheetView._cap(Tr.t("creator.bh.hint"), GarageStyle.DIM, 11))
	if prof != null:
		box.add_child(RivalSheetView._cap(Tr.t("creator.bh.boss", [String(rv.id), Tr.t(prof.style_key), Tr.t(prof.hint_key)]),
			GarageStyle.GOLD, 11))
		box.add_child(_bars(prof.bars))
	var g := GridContainer.new()
	g.name = "BehaviorGrid"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 4)
	box.add_child(g)
	if prof == null:
		var ids: Array = [""] + RivalBehavior.COMMON.map(func(s: StringName) -> String: return String(s))
		RivalSheetView._choice(g, ed, "creator.bh.base", ids.map(func(s: Variant) -> String:
				return Tr.t("creator.bh.base_aggr") if String(s) == "" else Tr.t("creator.bh.p." + String(s))),
			maxi(ids.find(String(rv.behavior)), 0), func(r: RivalDef, i: int) -> void: r.behavior = StringName(String(ids[i])))
	for k in KNOBS:
		var field: String = String(k[0])
		var sc: float = float(k[1])
		RivalSheetView._number(g, ed, "creator.bh." + field, roundi(float(eff.get(field)) * sc), int(k[2]), int(k[3]),
			func(r: RivalDef, v: int) -> void: _tweak(r, field, float(v) / sc, float(base.get(field))))
	RivalSheetView._choice(g, ed, "creator.bh.temperament", TEMPERAMENTS.map(func(t: String) -> String: return Tr.t("creator.bh.t." + t)),
		maxi(TEMPERAMENTS.find(String(eff.temperament)), 0),
		func(r: RivalDef, i: int) -> void: _tweak(r, "temperament", TEMPERAMENTS[i], String(base.temperament)))
	RivalSheetView._check(g, ed, "creator.bh.can_block", eff.can_block,
		func(r: RivalDef, on: bool) -> void: _tweak(r, "can_block", on, base.can_block))
	var p2: Array = [""] + RivalBehavior.COMMON.map(func(s: StringName) -> String: return String(s))
	var p2_now: String = String(eff.phase2.id) if eff.phase2 != null else ""
	RivalSheetView._choice(g, ed, "creator.bh.phase2_id", p2.map(func(s: Variant) -> String:
			return Tr.t("creator.none") if String(s) == "" else Tr.t("creator.bh.p." + String(s))),
		maxi(p2.find(p2_now), 0), func(r: RivalDef, i: int) -> void:
			_tweak(r, "phase2_id", String(p2[i]), String(base.phase2.id) if base.phase2 != null else ""))
	var reset: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t("creator.bh.reset"), "", false, 26))
	reset.name = "BehaviorReset"
	reset.disabled = rv.behavior_tweaks.is_empty()
	reset.pressed.connect(func() -> void: ed.change_rival(func(r: RivalDef) -> void: r.behavior_tweaks = {}, true))
	box.add_child(reset)
	_test_block(box, rv)


## Stores one adjustment (equal to the base = removed, so the rival keeps following his profile).
static func _tweak(r: RivalDef, field: String, v: Variant, base_v: Variant) -> void:
	var d: Dictionary = r.behavior_tweaks.duplicate()
	var same: bool = (absf(float(v) - float(base_v)) < 0.0005) if (v is float or v is int) and (base_v is float or base_v is int) else v == base_v
	if same:
		d.erase(field)
	else:
		d[field] = v
	r.behavior_tweaks = d


static func _bars(bars: Vector3) -> GridContainer:
	var g := GridContainer.new()
	g.name = "TruckBars"
	g.columns = 2
	for i in 3:
		g.add_child(GarageStyle.text(Tr.t(DuelStyleCard.LABELS[i]), 11, GarageStyle.DIM, false))
		var pb := ProgressBar.new()
		pb.min_value = 0.0
		pb.max_value = 1.0
		pb.value = bars[i]
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(160, 10)
		g.add_child(pb)
	return g


## ▶ Testar: stage picker + key; the result (chart, summary, events) below, replaced at each run.
static func _test_block(box: VBoxContainer, rv: RivalDef) -> void:
	var row := HBoxContainer.new()
	row.name = "BehaviorTest"
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var ids: Array[String] = StageCatalog.ids()
	var planned: String = test_stage if test_stage in ids else (rv.planned_stage if rv.planned_stage in ids else (ids[0] if not ids.is_empty() else ""))
	var ob := OptionButton.new()
	ob.name = "TestStage"
	for s in ids:
		ob.add_item(s)
	ob.selected = maxi(ids.find(planned), 0)
	EditorLayout.slim(ob, 90.0)
	row.add_child(GarageStyle.text(Tr.t("creator.bh.stage"), 12, GarageStyle.DIM, false))
	row.add_child(ob)
	var go: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t("creator.bh.test"), "play", false, 26))
	go.name = "TestBehavior"
	row.add_child(go)
	var out := VBoxContainer.new()
	out.name = "TestResult"
	box.add_child(out)
	go.pressed.connect(func() -> void:
		test_stage = ids[ob.selected] if ob.selected >= 0 and ob.selected < ids.size() else planned
		show_result(out, RivalBehaviorTest.run(RivalCatalog.find(String(rv.id)), test_stage)))


## Draws a RivalBehaviorTest result into `out` (chart, one summary line, the events in order).
static func show_result(out: VBoxContainer, res: Dictionary) -> void:
	for c in out.get_children():
		c.queue_free()
	var gaps: PackedFloat32Array = res.get("gaps", PackedFloat32Array())
	if gaps.is_empty():
		out.add_child(GarageStyle.text(Tr.t("creator.bh.no_result"), 11, GarageStyle.DIM))
		return
	var ch := RivalBehaviorTest.Chart.new()
	ch.name = "TestChart"
	ch.gaps = gaps
	ch.events = res["events"]
	ch.seconds = maxf(float(res["seconds"]), 1.0)
	out.add_child(ch)
	var top: float = 0.0
	for gp in gaps:
		top = maxf(top, absf(gp))
	out.add_child(GarageStyle.text(Tr.t("creator.bh.summary", [String(res["stage"]), roundi(float(res["seconds"])), roundi(top),
		(res["events"] as Array).size(), int(res["player_pos"])]), 11, GarageStyle.TEXT))
	var parts: PackedStringArray = []
	for e in res["events"]:
		parts.append("%.0f s %s" % [float(e["t"]), Tr.t("creator.bt." + String(e["what"]))])
	var ev: Label = GarageStyle.text(" · ".join(parts) if not parts.is_empty() else Tr.t("creator.bh.no_events"), 11, GarageStyle.DIM)
	ev.name = "TestEvents"
	ev.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.add_child(ev)
