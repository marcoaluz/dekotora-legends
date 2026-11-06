class_name KitPalette
extends RefCounted
## T-328: the UI palette of docs/DIRECAO_UI.md (section 3) and the three kit fonts (section 4). The same values are
## saved in game/data/ui/theme.tres (type "Kit", tools_dev/gen_kit_theme_t328.gd) for screens that use the Theme;
## the test compares both. No other colour should be used by the kit.

const NIGHT := Color("#07080c")
const NAVY := Color("#0b1222")
const NAVY_LIGHT := Color("#14234a")
const WINE := Color("#5a0f22")
const WINE_LIGHT := Color("#a8343f")
const LACQUER := Color("#2a120c")
const WOOD_LIGHT := Color("#6e4528")
const STEEL_DARK := Color("#1b2233")
const STEEL := Color("#8a93a8")
const CHROME := Color("#e3e8f2")
const GOLD := Color("#f5cc5a")
const GOLD_LIGHT := Color("#fff1b8")
const GOLD_DARK := Color("#8a5a12")
const BRONZE := Color("#cf8a4c")
const NEON := Color("#ff2e88")
const NEON_CORE := Color("#ffe1ef")
const CYAN := Color("#21e6ff")
const LED_AMBER := Color("#ffb347")
const LED_GREEN := Color("#3fe07a")
const LED_RED := Color("#ff3b30")
const PAPER := Color("#f1e8d2")
const INK := Color("#2b2a33")
const STAMP := Color("#c8202f")
const TEXT := Color("#e9eef5")
const TEXT_DIM := Color("#9aa3c0")

## Name -> colour (theme.tres keys, tests, contact sheet).
const ALL: Dictionary = {
	"night": NIGHT, "navy": NAVY, "navy_light": NAVY_LIGHT, "wine": WINE, "wine_light": WINE_LIGHT,
	"lacquer": LACQUER, "wood_light": WOOD_LIGHT, "steel_dark": STEEL_DARK, "steel": STEEL, "chrome": CHROME,
	"gold": GOLD, "gold_light": GOLD_LIGHT, "gold_dark": GOLD_DARK, "bronze": BRONZE, "neon": NEON,
	"neon_core": NEON_CORE, "cyan": CYAN, "led_amber": LED_AMBER, "led_green": LED_GREEN, "led_red": LED_RED,
	"paper": PAPER, "ink": INK, "stamp": STAMP, "text": TEXT, "text_dim": TEXT_DIM,
}

const FONT_DISPLAY := "res://assets/fonts/kit_display.tres"          # Saira ExtraCondensed ExtraBold
const FONT_DISPLAY_BLACK := "res://assets/fonts/kit_display_black.tres"   # Saira ExtraCondensed Black
const FONT_TEXT := "res://assets/fonts/kit_text.tres"                # Barlow Semi Condensed Medium
const FONT_TEXT_BOLD := "res://assets/fonts/kit_text_bold.tres"      # Barlow Semi Condensed Bold
const FONT_MONO := "res://assets/fonts/kit_mono.tres"                # Share Tech Mono
const THEME_PATH := "res://data/ui/theme.tres"


static func display(black: bool = false) -> Font:
	return load(FONT_DISPLAY_BLACK if black else FONT_DISPLAY) as Font


static func text(bold: bool = false) -> Font:
	return load(FONT_TEXT_BOLD if bold else FONT_TEXT) as Font


static func mono() -> Font:
	return load(FONT_MONO) as Font


## The kit Theme (game/data/ui/theme.tres); built in memory if the file is missing (first run of the generator).
static func theme() -> Theme:
	if ResourceLoader.exists(THEME_PATH):
		return load(THEME_PATH) as Theme
	return KitTheme.build()


## LED colour of a percentage (same thresholds as the T-310 bars: >= 80 good, >= 50 warning, else bad).
static func led_for(pct: float) -> Color:
	if pct >= 80.0:
		return LED_GREEN
	if pct >= 50.0:
		return LED_AMBER
	return LED_RED


## "Reduzir efeitos da interface" (Opções > Gráficos; T-328): read from the Settings autoload when it exists.
static func reduced_fx() -> bool:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var st: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	return st != null and bool(st.get("fx_ui_reduce"))


## Label in a kit font (no theme needed).
static func label(txt: String, font: Font, px: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	return l
