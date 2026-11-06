class_name NeonButton
extends Button
## T-328 kit: the MAIN action of a screen as a neon sign (the pink of the logo seal): tube outline with a light core and
## layered halo on a dark backing, the text as neon letters. One lit neon per screen. `set_power(k)` switches it on
## like a real tube (k 0..1: two quick flickers, then steady; with "Reduzir efeitos" it just fades in). On hover/focus
## the halo grows and a gold ring shows the keyboard focus. Text and focus are the Button's own (works with touch,
## mouse, keyboard and controller like any Button).

var colour: Color = KitPalette.NEON
var power: float = 1.0
var _styles: Array[KitStyle] = []
var _focus_style: KitStyle


static func make(txt: String, min_size: Vector2 = Vector2(230, 50), col: Color = KitPalette.NEON) -> NeonButton:
	var b := NeonButton.new()
	b.colour = col
	b.text = txt.to_upper()
	b.custom_minimum_size = min_size
	b._build()
	return b


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	add_theme_font_override("font", KitPalette.display(true))
	add_theme_font_size_override("font_size", 24)
	_build()


func _build() -> void:
	_styles.clear()
	var normal := KitStyle.make(KitStyle.Kind.NEON, KitPalette.NIGHT, colour)
	var hover := KitStyle.make(KitStyle.Kind.NEON, KitPalette.NIGHT, colour)
	var down := KitStyle.make(KitStyle.Kind.NEON, KitPalette.NIGHT, colour)
	_focus_style = KitStyle.make(KitStyle.Kind.NEON, KitPalette.NIGHT, colour)
	_focus_style.focus_ring = true
	_styles = [normal, hover, down, _focus_style]
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", down)
	add_theme_stylebox_override("hover_pressed", down)
	add_theme_stylebox_override("disabled", KitStyle.make(KitStyle.Kind.NEON, KitPalette.NIGHT, KitPalette.STEEL))
	var ring := StyleBoxFlat.new()                 # focus = gold ring drawn over the normal box
	ring.draw_center = false
	ring.border_color = KitPalette.GOLD
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(6)
	add_theme_stylebox_override("focus", ring)
	set_power(power)


## Tube brightness for a switch-on curve k (pure: two short dips then steady). Reduced effects = plain ramp.
static func flicker(k: float, reduced: bool = false) -> float:
	k = clampf(k, 0.0, 1.0)
	if reduced:
		return k
	if k < 0.18:
		return k / 0.18 * 0.8
	if k < 0.26:
		return 0.12
	if k < 0.4:
		return 0.85
	if k < 0.46:
		return 0.25
	return lerpf(0.9, 1.0, (k - 0.46) / 0.54)


func set_power(k: float) -> void:
	power = clampf(k, 0.0, 1.0)
	var lit: float = power
	if _styles.size() == 4:
		_styles[0].lit = lit * 0.8
		_styles[1].lit = lit
		_styles[2].lit = lit * 0.55
		_styles[3].lit = lit
	var core: Color = KitPalette.NEON_CORE.lerp(Color(0.45, 0.4, 0.45), 1.0 - lit)
	add_theme_color_override("font_color", core)
	add_theme_color_override("font_hover_color", core.lerp(Color.WHITE, 0.5))
	add_theme_color_override("font_focus_color", core.lerp(Color.WHITE, 0.5))
	add_theme_color_override("font_pressed_color", Color(colour, 1.0))
	add_theme_color_override("font_outline_color", Color(colour, 0.55 * lit))
	add_theme_constant_override("outline_size", 6 if lit > 0.05 else 0)
