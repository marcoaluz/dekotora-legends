class_name LoadingBackdrop
extends Control
## T-473: the background of the loading screen. Always: night base, seigaiha waves (JpPattern, the menu shader; drifts
## slowly unless "Reduzir efeitos"), a breathing light behind a neon dekotora drawn by code (LoadingArt) and the purple
## ground fog of the duel opening (LoadingFog, drawn once and slid by position). With a rival (campaign stage / freight):
## the portrait on the right (PNG with transparency, loaded in the background by the LoadJob) and the rival's colour
## in the halo. Missing portrait = the seigaiha alone: never waits for anything.

var reduced: bool = false
var _waves: ColorRect
var _glow: TextureRect
var _halo: Control
var _tube: Control
var _fog: Control
var _portrait: TextureRect
var _shade: TextureRect
var _tube_colour: Color = KitPalette.NEON
var _halo_colour: Color = KitPalette.NEON
var _has_portrait: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func build(paint: Color, fx_reduced: bool) -> void:
	reduced = fx_reduced
	if paint.a > 0.0 and paint.get_luminance() > 0.18:      # the rival's colour tints the halo (dark paint = brand pink)
		_halo_colour = paint.lerp(KitPalette.NEON, 0.35)
	var base := ColorRect.new()
	base.color = KitPalette.NIGHT
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	_waves = JpPattern.rect(JpPattern.Kind.SEIGAIHA, KitPalette.NIGHT, Color(KitPalette.NAVY_LIGHT, 0.85), KitPalette.GOLD, 54.0, 0.12)
	_waves.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat: ShaderMaterial = _waves.material as ShaderMaterial
	mat.set_shader_parameter("fade_top", 0.0)
	mat.set_shader_parameter("opacity", 0.75)
	if not reduced:
		mat.set_shader_parameter("drift", Vector2(5.0, -1.5))
	add_child(_waves)
	_portrait = TextureRect.new()
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.modulate = Color(0.82, 0.84, 0.92, 0.0)
	_portrait.material = LoadingArt.portrait_material()          # soft edges (no studio rectangle around the bust)
	add_child(_portrait)
	_shade = TextureRect.new()                                 # night fading up from the bottom (bar area stays readable)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.texture = _vertical_shade()
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_shade)
	_glow = TextureRect.new()
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.texture = LoadingArt.glow_texture()
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.modulate = Color(_halo_colour, 0.32)
	add_child(_glow)
	_fog = Control.new()
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fog.draw.connect(func() -> void: LoadingFog.draw_on(_fog, _fog.size, 12.0, 0.55))
	add_child(_fog)
	_halo = _layer(true)
	_tube = _layer(false)
	resized.connect(_layout)


func _layer(halo: bool) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: LoadingArt.draw_truck(c, Rect2(Vector2.ZERO, c.size), _halo_colour if halo else _tube_colour, halo))
	add_child(c)
	return c


## The rival's portrait (null = keep the seigaiha alone).
func set_portrait(tex: Texture2D) -> void:
	_has_portrait = tex != null
	_portrait.texture = tex
	_portrait.modulate.a = 1.0 if tex != null else 0.0
	_layout()


func has_portrait() -> bool:
	return _has_portrait


func _layout() -> void:
	var s: Vector2 = size
	var truck_w: float = minf(s.x * 0.5, 470.0)
	var truck_h: float = truck_w * LoadingArt.TRUCK_H / LoadingArt.TRUCK_LEN
	var truck_x: float = s.x * (0.08 if _has_portrait else 0.5 - 0.5 * truck_w / maxf(s.x, 1.0))
	var truck_y: float = s.y * 0.60 - truck_h
	for c in [_halo, _tube]:
		(c as Control).position = Vector2(truck_x, truck_y)
		(c as Control).size = Vector2(truck_w, truck_h)
		(c as Control).queue_redraw()
	_glow.size = Vector2(truck_w * 1.5, truck_h * 2.6)
	_glow.position = Vector2(truck_x + truck_w * 0.5, truck_y + truck_h * 0.55) - _glow.size * 0.5
	var ph: float = s.y * 0.86
	_portrait.size = Vector2(ph * 0.8, ph)
	_portrait.position = Vector2(s.x - _portrait.size.x - s.x * 0.03, s.y * 0.04)
	_shade.position = Vector2(0.0, s.y * 0.55)
	_shade.size = Vector2(s.x, s.y * 0.45)
	_fog.size = s * Vector2(1.3, 1.0)
	_fog.queue_redraw()


## Breathing light and drifting fog at `t` seconds. Modulate/position only (works during force_draw).
func tick(t: float) -> void:
	if reduced:
		return
	var breath: float = 0.5 + 0.5 * sin(t * TAU / 3.6)
	_glow.modulate.a = 0.22 + 0.2 * breath
	_halo.modulate.a = 0.65 + 0.35 * breath
	_fog.position.x = -size.x * 0.15 + sin(t * 0.35) * size.x * 0.06


func breath_alpha() -> float:
	return _glow.modulate.a


static func _vertical_shade() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(KitPalette.NIGHT, 0.0))
	g.set_color(1, Color(KitPalette.NIGHT, 0.96))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.5, 0.0)
	t.fill_to = Vector2(0.5, 1.0)
	t.width = 4
	t.height = 64
	return t
