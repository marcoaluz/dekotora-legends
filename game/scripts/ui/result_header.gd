class_name ResultHeader
extends VBoxContainer
## T-328: the top of the result plate in the UI kit (docs/DIRECAO_UI.md, section 10):
##   [ TitleBand: crest + VITÓRIA in gold (DERROTA / TEMPO ESGOTADO in red lacquer on wine) ]  [ seal ]  [ grade ]
##   [ NOVO RECORDE neon sign (only when there is a highlight) ] [ level stars slot, hidden ]
##   the short line of why (ResultText.lines()[0]).
## The seal is the animated medal + ribbon with the position ("1º LUGAR"); the grade is the GoldFrame plate S/A/B/C.
## Same data as always (result Dictionary); nothing recalculated. No Japanese script (T-309).

const RED := Color("#e03a3a")                   # same red as the T-310 headline (GoldText.Metal.RED)

var won: bool = true
var title_holder: PopHolder
var title_text: GoldText
var band: TitleBand
var seal: ResultSeal
var plate: ResultGradePlate
var highlight: ResultHighlight
var level_slot: HBoxContainer                    # economy not made yet (level stars): ready, hidden by a flag
var why: Label


static func make(res: Dictionary, show_level_stars: bool = false) -> ResultHeader:
	var h := ResultHeader.new()
	h._build(res, show_level_stars)
	return h


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)


func _build(res: Dictionary, show_level_stars: bool) -> void:
	var outcome: String = String(res.get("outcome", "win"))
	won = outcome == "win"
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 8)
	add_child(top)
	var left := VBoxContainer.new()
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	top.add_child(left)
	left.add_child(_title(res, outcome))
	highlight = ResultHighlight.new()
	highlight.setup(res.get("highlights", []) as Array)
	highlight.visible = not highlight.items.is_empty()          # no highlight = no empty frame
	left.add_child(highlight)
	level_slot = _level_stars(int(res.get("level_stars", 0)))
	level_slot.visible = show_level_stars
	left.add_child(level_slot)
	seal = ResultSeal.make(won, ResultText.position_text(res))
	seal.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(seal)
	plate = ResultGradePlate.new()
	plate.setup(int(res.get("grade", RaceGrade.of(res))))
	plate.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(plate)
	why = KitPalette.label(ResultText.lines(res)[0], KitPalette.text(), 14, KitPalette.TEXT)
	why.name = "Why"
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	why.custom_minimum_size = Vector2(200, 0)
	add_child(why)


## The lacquer band with the crest and the metal headline. Long headlines (TEMPO ESGOTADO) get a smaller size.
func _title(res: Dictionary, outcome: String) -> PopHolder:
	var crest: String = "laurel" if won else ("clock" if outcome == "timeout" else "cracked")
	band = TitleBand.make(KitPalette.NAVY_LIGHT if won else KitPalette.WINE, KitPalette.GOLD if won else KitPalette.STEEL)
	band.row.add_child(KamonIcon.make(crest, 32, KitPalette.GOLD if won else KitPalette.CHROME))
	var txt: String = ResultText.headline(res)
	var px: int = 40 if txt.length() <= 9 else 30
	title_text = GoldText.make(txt, px, GoldText.Metal.GOLD if won else GoldText.Metal.RED)
	title_text.name = "Headline"
	band.row.add_child(title_text)
	title_holder = PopHolder.wrap(band, "fade" if KitPalette.reduced_fx() else "impact")
	return title_holder


## Slot for the level stars (economy not made yet, docs/DIRECAO_UI.md): 3 star crests, `lit` of them in gold.
static func _level_stars(lit: int) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "LevelStars"
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	for i in 3:
		h.add_child(KamonIcon.make("star", 22, KitPalette.GOLD if i < lit else Color(KitPalette.STEEL, 0.5)))
	h.add_child(KitPalette.label(Tr.t("result.level_stars"), KitPalette.text(), 12, KitPalette.TEXT_DIM))
	return h
