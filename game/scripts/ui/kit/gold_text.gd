class_name GoldText
extends Label
## T-328 kit: one line of text in metal (gold by default; chrome, steel or red lacquer) with a light that passes over
## it every few seconds (the same trick as the ChromeLogo of the menu: the letter face is drawn in a TAG colour and a
## small canvas shader paints the metal from the local height of the letters; outline and shadow keep their colours).
## With "Reduzir efeitos" the light does not pass. `--logo-shine=S` freezes it (screenshots).
## `metal_colour()` = the main colour of the metal (tests, other widgets that need to match it).

enum Metal { GOLD, CHROME, STEEL, RED }

const TAG := Color(1, 0, 1)
const SHADER_PATH := "res://scripts/ui/kit/gold_text.gdshader"

var metal: Metal = Metal.GOLD
var px: int = 40
var _mat: ShaderMaterial


static func make(txt: String, px_: int = 40, metal_: Metal = Metal.GOLD, black: bool = true) -> GoldText:
	var g := GoldText.new()
	g.metal = metal_
	g.px = px_
	g.text = txt
	g.add_theme_font_override("font", tight_font(px_, black))
	g.add_theme_font_size_override("font_size", px_)
	g._setup()
	return g


## The display font with the empty room above the capitals and below the baseline cut (Saira's line is 1.6 x the
## size): a big title takes ~45 px of height at 40 px instead of 64. Accents (Ó, Ã) still fit above the capitals.
static func tight_font(px_: int, black: bool = true) -> FontVariation:
	var fv := FontVariation.new()
	var base: Font = KitPalette.display(black)
	fv.base_font = (base as FontVariation).base_font if base is FontVariation else base
	fv.spacing_top = -roundi(float(px_) * 0.24)
	fv.spacing_bottom = -roundi(float(px_) * 0.22)
	return fv


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vertical_alignment = VERTICAL_ALIGNMENT_TOP
	add_theme_color_override("font_color", TAG)
	add_theme_color_override("font_outline_color", KitPalette.NIGHT)
	add_theme_constant_override("outline_size", 6)
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	add_theme_constant_override("shadow_offset_x", 2)
	add_theme_constant_override("shadow_offset_y", 4)
	resized.connect(_uniforms)


func _ready() -> void:
	if _mat == null:                          # instanced from the .tscn (no make())
		add_theme_font_override("font", tight_font(px))
		add_theme_font_size_override("font_size", px)
		_setup()


static func shader() -> Shader:
	return load(SHADER_PATH) as Shader


func _setup() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = shader()
	_mat.set_shader_parameter("metal", int(metal))
	_mat.set_shader_parameter("offset", float(hash(text) % 97) / 31.0)
	material = _mat
	_uniforms()
	set_shine(not KitPalette.reduced_fx())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--logo-shine="):
			_mat.set_shader_parameter("still", float(a.substr(13)))


func set_shine(on: bool) -> void:
	if _mat != null:
		_mat.set_shader_parameter("shine_on", 1.0 if on else 0.0)


## Main colour of the metal (the middle band), for widgets drawn next to the text.
func metal_colour() -> Color:
	match metal:
		Metal.CHROME:
			return KitPalette.CHROME
		Metal.STEEL:
			return KitPalette.STEEL
		Metal.RED:
			return Color("#e03a3a")
	return KitPalette.GOLD


func _uniforms() -> void:
	if _mat == null:
		return
	var f: Font = get_theme_font("font")
	var asc: float = f.get_ascent(px)
	var cap: float = float(px) * 0.7
	_mat.set_shader_parameter("face_top", asc - cap)
	_mat.set_shader_parameter("face_h", cap)
	_mat.set_shader_parameter("width", maxf(f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, 1.0))
