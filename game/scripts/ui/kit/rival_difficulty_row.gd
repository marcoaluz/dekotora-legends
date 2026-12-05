class_name RivalDifficultyRow
extends RefCounted
## T-606: the "Dificuldade dos rivais" choice (RivalDifficulty) as a row of LED blocks, the same in Opções > Controles, in
## CORRIDA RÁPIDA and in the Campaign briefing. Chefão is a dimmed, disabled block (tooltip says why) until the Campaign is won. Choosing
## saves the profile at once (GameState.save_profile). Only with the switch dificuldade_ajustavel (callers check enabled()).

const COLS: Array[Color] = [Color("#3fe07a"), Color("#ffb52e"), Color("#ff4a3a"), Color("#c03cff")]


static func names() -> Array:
	return RivalDifficulty.NAMES.map(func(k: String) -> String: return Tr.t(k))


## LevelSelector with the 4 levels; Chefão disabled while locked. `on_change` (optional) after the profile is saved.
static func selector(gs: Node, on_change: Callable = Callable()) -> LevelSelector:
	var prof: Dictionary = gs.get("profile") if gs != null and gs.get("profile") is Dictionary else {}
	var cols: Array[Color] = []
	cols.assign(COLS)
	var lv: LevelSelector = LevelSelector.make(names(), RivalDifficulty.option(prof), cols)
	lv.name = "RivalDifficulty"
	var locked: bool = not RivalDifficulty.chefao_unlocked(prof)
	if locked and lv.cells.size() > RivalDifficulty.CHEFAO:
		var c: Button = lv.cells[RivalDifficulty.CHEFAO]
		c.disabled = true
		c.modulate.a = 0.35
		c.tooltip_text = Tr.t("options.rival_diff_locked")
	lv.chosen.connect(func(i: int) -> void:
		RivalDifficulty.choose(prof, i)
		if gs != null and gs.has_method("save_profile"):
			gs.call("save_profile")
		if on_change.is_valid():
			on_change.call(i))
	return lv


## A labelled row (caption + selector) for screens without OptionsKit (Campaign briefing). Null when the switch is off.
static func row(gs: Node) -> Control:
	if not RivalDifficulty.enabled():
		return null
	var v := VBoxContainer.new()
	v.name = "RivalDifficultyRow"
	v.add_theme_constant_override("separation", 2)
	var cap: Label = UiTheme.label(Tr.t("options.rival_difficulty"), 12, UiTheme.TEXT_DIM)
	v.add_child(cap)
	var lv: LevelSelector = selector(gs)
	lv.custom_minimum_size = Vector2(0, 32)
	v.add_child(lv)
	return v
