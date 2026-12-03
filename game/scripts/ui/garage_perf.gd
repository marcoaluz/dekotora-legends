class_name GaragePerf
extends RefCounted
## T-600 item 6: the OFICINA tab of the garage (docs/PROGRESSAO.md section 10; replaces MECANICA when the switch
## progressao_desempenho is on). Left: the 6 categories as rows (icon, name, the level in 5 segments, next price or
## the padlock with the reason). Right: the sheet of the chosen category (name, "Nivel 2 -> 3", the 6 bars before/after
## with the real numbers measured by PerfStats on a scale from tuning.tres, what the decoration weight costs) and MELHORAR in the pinned bar
## (GarageActionBar, T-592). Oyassan comments the category. Texts only from data/i18n (perf.*).

const ICONS: Dictionary = {"tires": "wheel", "engine": "cog", "turbo": "zap", "brakes": "gauge", "suspension": "waves",
	"chassis": "shield"}
## The all-N1 truck still shows a sliver of bar (an empty bar reads as "nothing"); all-N5 = full bar.
const BAR_FLOOR: float = 0.12
const ROW_H: float = 42.0                  # ~44 dp on the phone with UiScale 1,3 (T-586)
## Attribute -> [i18n key, PerfStats field, lower is better]
const ATTRS: Array = [["perf.attr.accel", "zero100", true], ["perf.attr.pickup", "r60_120", true],
	["perf.attr.grip", "grip", false], ["perf.attr.brake", "brake_m", true], ["perf.attr.stability", "curve_kmh", false],
	["perf.attr.toughness", "damage_pct", true]]
## Main attribute of each category (the bar that the level moves the most is lit).
const MAIN: Dictionary = {"tires": ["grip", "curve_kmh"], "engine": ["zero100", "r60_120"], "turbo": ["r60_120", "zero100"],
	"brakes": ["brake_m"], "suspension": ["curve_kmh"], "chassis": ["damage_pct"]}


static func default_sel() -> String:
	return String(PerfCatalog.categories()[0])


## Descriptor of the truck in editing with the levels `lv` (the race descriptor clamps to the edition; the bars do too).
static func desc_with(gs: Node, lv: Dictionary) -> Dictionary:
	var d: Dictionary = (gs.call("editing_descriptor") as Dictionary).duplicate(true)
	d["perf"] = PerfCatalog.full(lv)
	d.erase("cargo_kg")
	return d


static func state(gs: Node, cat: String) -> String:
	return PerfOps.block(gs, cat)


# ---------------------------------------------------------------- list

static func build(box: VBoxContainer, scr: Node, sel: String, out: Dictionary) -> void:
	out.clear()
	var gs: Node = scr.gs
	if not UiScale.compact():                      # celular com interface grande: as 6 linhas primeiro (a dica vai na ficha)
		box.add_child(GarageStyle.text(Tr.t("perf.hint"), 12, GarageStyle.DIM))
	for c in PerfCatalog.categories():
		var cat: String = String(c)
		var row: Button = _row(gs, cat, cat == sel)
		row.pressed.connect(func() -> void: scr.call("_select", cat))
		box.add_child(row)
		out[cat] = row


static func _row(gs: Node, cat: String, on: bool) -> Button:
	var lv: int = PerfProfile.level(gs.profile, cat)
	var why: String = state(gs, cat)
	var b: Button = GarageKeys.key("", "", on, ROW_H, 13, false)
	b.name = "Perf_" + cat
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = Tr.t("perf.cat." + cat)
	b.set_meta("perf_cat", cat)
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 8.0
	hb.offset_right = -8.0
	hb.add_theme_constant_override("separation", 6)
	b.add_child(hb)
	var ic := TextureRect.new()
	ic.texture = UiKit.icon(String(ICONS.get(cat, "cog")))
	ic.custom_minimum_size = Vector2(16, 16)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.modulate = KitPalette.GOLD if on else KitPalette.TEXT
	hb.add_child(ic)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	hb.add_child(col)
	var name_l: Label = KitPalette.label(Tr.t("perf.cat." + cat).to_upper(), KitPalette.display(), 12, KitPalette.TEXT)
	name_l.name = "Name"
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_l.custom_minimum_size = Vector2(30, 0)
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(name_l)
	var seg: PerfSegments = PerfSegments.make(lv, PerfRules.max_level(), PerfCatalog.data_max(), why, 7.0)
	seg.name = "Segments"
	col.add_child(seg)
	var right: String = Tr.yen(PerfRules.price(cat, lv + 1)) if why in ["", "no_money"] else PerfOps.reason_text(gs, cat, why, false)
	var rc: Color = KitPalette.LED_AMBER
	match why:
		"lock":
			rc = KitPalette.LED_RED.lightened(0.2)
		"no_money":
			rc = KitPalette.LED_RED.lightened(0.2)
		"max", "edition":
			rc = KitPalette.TEXT_DIM
	var pl: Label = KitPalette.label(right, KitPalette.mono(), 12, rc)
	pl.name = "Price"
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if why == "lock":
		var lk := TextureRect.new()
		lk.texture = UiKit.icon("lock")
		lk.custom_minimum_size = Vector2(12, 12)
		lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lk.modulate = rc
		lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(lk)
	hb.add_child(pl)
	return b


# ---------------------------------------------------------------- sheet

static func sheet(box: VBoxContainer, scr: Node, cat: String) -> void:
	var gs: Node = scr.gs
	if not PerfCatalog.is_category(cat):
		cat = default_sel()
	var lv: Dictionary = PerfProfile.levels(gs.profile)
	var cur: int = int(lv[cat])
	var top: int = PerfRules.max_level()
	var why: String = state(gs, cat)
	var nxt: int = cur + 1
	var has_next: bool = why != "max"
	box.add_child(GarageKit.engraved(Tr.t("perf.cat." + cat), "gauge", 13))
	var cur_def: PerfLevelDef = PerfCatalog.level_def(cat, cur)
	var nxt_def: PerfLevelDef = PerfCatalog.level_def(cat, nxt) if has_next else null
	var title: String = Tr.t("perf.level_to", [cur, nxt]) if has_next else Tr.t("perf.level_max", [cur])
	var sub: String = Tr.t(nxt_def.name_key) if nxt_def != null else (Tr.t(cur_def.name_key) if cur_def != null else "")
	box.add_child(GarageKitBars.tag(title, sub))
	var seg: PerfSegments = PerfSegments.make(cur, top, PerfCatalog.data_max(), why, 12.0)
	seg.name = "SheetSegments"
	box.add_child(seg)
	# bars: before / after (the next level of this category), on the fixed scale of tuning.tres (bar_ref)
	var lv_n: Dictionary = lv.duplicate()
	if has_next:
		lv_n[cat] = nxt
	var s_cur: Dictionary = PerfStats.measure(desc_with(gs, lv), false)
	var s_nxt: Dictionary = PerfStats.measure(desc_with(gs, lv_n), false)
	var ref: Dictionary = PerfTuning.current().bar_ref
	var bars := VBoxContainer.new()
	bars.name = "PerfBars"
	bars.add_theme_constant_override("separation", 4)
	box.add_child(bars)
	for a in ordered_attrs(cat):
		var key: String = String(a[1])
		var low_good: bool = bool(a[2])
		var v0: float = float(s_cur[key])
		var v1: float = float(s_nxt[key])
		var moves: bool = has_next and absf(v1 - v0) > 0.0005 * maxf(absf(v0), 1.0) and _better(v1, v0, low_good)
		var txt: String = fmt_pair(key, v0, v1) if moves else fmt(key, v0)
		var r: Vector2 = ref.get(key, Vector2(v0, v0)) as Vector2
		var bar: PerfBar = PerfBar.make(Tr.t(String(a[0])), txt, _frac(v0, r.x, r.y), _frac(v1, r.x, r.y), moves)
		bar.name = "Bar_" + key
		bars.add_child(bar)
	# what the truck has now and what the category does (below the bars: on the phone the bars come first, T-600)
	if cur_def != null:
		box.add_child(GarageStyle.text(Tr.t("perf.now", [Tr.t(cur_def.name_key)]), 11, GarageStyle.DIM))
	box.add_child(GarageStyle.text(Tr.t("perf.desc." + cat), 11, GarageStyle.DIM))
	_deco_cost(box, gs, lv, s_cur)
	if UiScale.compact():
		box.add_child(GarageStyle.text(Tr.t("perf.hint"), 11, GarageStyle.DIM))
	# action: MELHORAR · price in the pinned bar (T-592)
	var ab: VBoxContainer = GarageSheet.actions(box)
	if has_next:
		var price: int = PerfRules.price(cat, nxt)
		var b: Button = GarageSheet.primary(ab, Tr.t("perf.upgrade", [Tr.yen(price)]), "check")
		b.name = "Primary"
		b.disabled = why != ""
		b.pressed.connect(func() -> void: upgrade(scr, cat))
		GarageSheet.reason(ab, PerfOps.reason_text(gs, cat, why, true))
	else:
		var m: Button = GarageSheet.primary(ab, Tr.t("perf.max"), "check")
		m.name = "Primary"
		m.disabled = true


## The 6 attributes with the ones this category moves first (on the phone the first bars show without scrolling).
static func ordered_attrs(cat: String) -> Array:
	var main: Array = MAIN.get(cat, []) as Array
	var first: Array = []
	var rest: Array = []
	for a in ATTRS:
		if String(a[1]) in main:
			first.append(a)
		else:
			rest.append(a)
	first.sort_custom(func(x: Array, y: Array) -> bool: return main.find(String(x[1])) < main.find(String(y[1])))
	return first + rest


static func _better(v1: float, v0: float, low_good: bool) -> bool:
	return v1 < v0 if low_good else v1 > v0


## 0..1 of the bar between the worst and the best reference (tuning.tres bar_ref), never below BAR_FLOOR.
static func _frac(v: float, worst: float, best: float) -> float:
	if absf(best - worst) < 0.0001:
		return 1.0
	return BAR_FLOOR + (1.0 - BAR_FLOOR) * clampf((v - worst) / (best - worst), 0.0, 1.0)


## Number with its unit as the bar shows it (decimal comma in Portuguese).
static func fmt(key: String, v: float) -> String:
	match key:
		"zero100", "r60_120":
			return Tr.t("perf.unit_s", [dec(v, 1)])
		"brake_m":
			return Tr.t("perf.unit_m", [dec(v, 1)])
		"grip":
			return "%d%%" % roundi(v * 100.0)
		"curve_kmh":
			return Tr.t("perf.unit_kmh", [roundi(v)])
		"damage_pct":
			return "%d%%" % roundi(v)
	return dec(v, 1)


## "before → after" with the unit once ("23,9 → 21,4 s"; percentages keep both signs).
static func fmt_pair(key: String, v0: float, v1: float) -> String:
	match key:
		"zero100", "r60_120", "brake_m":
			return dec(v0, 1) + " → " + fmt(key, v1)
		"curve_kmh":
			return str(roundi(v0)) + " → " + fmt(key, v1)
	return fmt(key, v0) + " → " + fmt(key, v1)


static func dec(v: float, digits: int) -> String:
	var s: String = String.num(v, digits)
	if digits > 0 and not s.contains("."):
		s += "." + "0".repeat(digits)
	return s.replace(".", ",") if Tr.language() != "en" else s


## "Ficha geral": what the decoration weight costs (same levels, the truck without the parts).
static func _deco_cost(box: VBoxContainer, gs: Node, lv: Dictionary, with_parts: Dictionary) -> void:
	var bare: Dictionary = desc_with(gs, lv)
	bare["parts"] = []
	var without: Dictionary = PerfStats.measure(bare, false, false)
	var kg: float = float(with_parts["mass"]) - float(without["mass"])
	GarageSheet.section(box, "perf.deco_title")
	if kg < 1.0:
		box.add_child(GarageStyle.text(Tr.t("perf.deco_none"), 11, GarageStyle.DIM))
		return
	var l1: BoxContainer = GarageSheet.stat(box, "weight", Tr.t("perf.deco_weight"), Tr.t("perf.unit_kg", [roundi(kg)]), GarageStyle.TEXT)
	l1.name = "DecoWeight"
	GarageSheet.stat(box, "gauge", Tr.t("perf.attr.accel"), "+" + fmt("zero100", float(with_parts["zero100"]) - float(without["zero100"])),
			KitPalette.LED_RED)
	var lost: float = (1.0 - float(with_parts["grip"]) / maxf(float(without["grip"]), 0.001)) * 100.0
	GarageSheet.stat(box, "wheel", Tr.t("perf.attr.grip"), "-%s%%" % dec(lost, 1), KitPalette.LED_RED)
	box.add_child(GarageStyle.text(Tr.t("perf.deco_hint"), 11, GarageStyle.DIM))


static func upgrade(scr: Node, cat: String) -> void:
	var gs: Node = scr.gs
	if bool(gs.call("perf_up", cat)):
		AudioBus.play_ui("ui_buy")
		scr.call("flash", Tr.t("perf.bought", [Tr.t("perf.cat." + cat), PerfProfile.level(gs.profile, cat)]))
		scr.call("mechanic_say", "perf_up", true)
	else:
		AudioBus.play_ui("ui_error")
