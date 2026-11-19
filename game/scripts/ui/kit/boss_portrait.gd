class_name BossPortrait
extends Control
## T-479 kit: a boss portrait inside his frame (BossFrames): round (crest: map, cards, stage select, right side of the
## Campaign and Freight screens) or rect (dialogue, duel intro, cutscene). Layers: window (studio light + portrait cut to
## the shape, one shader) < frame < glow (N2, pulses) < kanji seal (N2) < moving details (N2). The frame keeps its
## proportions inside the control (centred). Missing portrait = only the studio light; missing frame = the generic kit
## frame: never an error. "Reduzir efeitos da interface" (KitPalette.reduced_fx) = no shine, no pulse, no details.
## Scene: scenes/ui/kit/BossPortrait.tscn. Code: BossPortrait.make("daigo_tanaka", 6, BossFrames.Shape.ROUND, 160.0).

const WINDOW_SHADER := preload("res://scripts/ui/kit/boss_portrait_window.gdshader")
const SHINE_SHADER := preload("res://scripts/ui/kit/boss_frame_shine.gdshader")

@export var character_id: String = ""
@export var stage: int = 1
@export var shape: BossFrames.Shape = BossFrames.Shape.ROUND
@export var expression: String = ""               # "" = base portrait; angry / win / lose / talk / neutral

var frame: BossFrames.Frame
var reduced: bool = false                         # read from the setting in setup(); tests may force it
var mobile: bool = false
var small: bool = false                           # using the small raster (map / cards)
var time: float = 0.0

var _window: ColorRect
var _frame_tr: TextureRect
var _glow: TextureRect
var _kanji: TextureRect
var _fx: Control
var _parts: Array[TextureRect] = []
var _built: bool = false


static func make(character: Variant, stage_n: int, shape_: BossFrames.Shape = BossFrames.Shape.ROUND, px: float = 128.0, expr: String = "") -> BossPortrait:
	var b := BossPortrait.new()
	var cv: Vector2 = BossFrames.canvas(shape_)
	b.custom_minimum_size = Vector2(px * cv.x / maxf(cv.x, cv.y), px * cv.y / maxf(cv.x, cv.y))
	b.setup(character, stage_n, shape_, expr)
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mobile = OS.has_feature("mobile")


func _ready() -> void:
	if frame == null:
		setup(character_id, stage, shape, expression)
	resized.connect(_layout)
	_layout()


## Character (id or CharacterDef), campaign stage (1..12: picks N1/N2), shape and expression.
func setup(character: Variant, stage_n: int, shape_: BossFrames.Shape = BossFrames.Shape.ROUND, expr: String = "") -> void:
	stage = stage_n
	set_frame(BossFrames.para(character, stage_n), shape_, expr)


## Same with a frame already chosen (BossFrames.for_level for screens that are not a stage).
func set_frame(f: BossFrames.Frame, shape_: BossFrames.Shape = BossFrames.Shape.ROUND, expr: String = "") -> void:
	frame = f
	character_id = f.character_id
	shape = shape_
	expression = expr
	reduced = KitPalette.reduced_fx()
	_build()
	if is_inside_tree():
		_layout()


func is_animating() -> bool:
	return frame != null and frame.animated() and not reduced and is_processing()


## Forces "Reduzir efeitos" on/off (tests, captures); applies at once.
func set_reduced(on: bool) -> void:
	reduced = on
	_build()
	_layout()


func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null


## Longest side on screen, in real pixels (the phone draws the 960x540 base at about 2x).
func _pixels() -> float:
	var box: Vector2 = size if size != Vector2.ZERO else custom_minimum_size
	var k: float = 1.0
	if is_inside_tree():                             # never below 1 (headless / small PC window): base units then
		k = maxf(get_viewport().get_final_transform().get_scale().x, 1.0)
	return maxf(box.x, box.y) * k


func _want_small() -> bool:
	return frame != null and _pixels() < BossFrames.SMALL_BELOW and ResourceLoader.exists(frame.texture_path(shape, true))


func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_parts.clear()
	small = _want_small()
	var anim: bool = frame.animated() and not reduced
	_window = ColorRect.new()
	_window.name = "Window"
	_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.color = Color(1, 1, 1, 0)                 # a broken shader would draw nothing, never a white box
	var mat := ShaderMaterial.new()
	mat.shader = WINDOW_SHADER
	var pic: Texture2D = _tex(CharacterRegistry.portrait_of(character_id, expression))
	mat.set_shader_parameter("has_portrait", pic != null)
	if pic != null:
		mat.set_shader_parameter("portrait", pic)
	var reg: Rect2 = BossFrames.ROUND_REGION if shape == BossFrames.Shape.ROUND else BossFrames.RECT_REGION
	mat.set_shader_parameter("region", Vector4(reg.position.x, reg.position.y, reg.size.x, reg.size.y))
	mat.set_shader_parameter("shape", 0 if shape == BossFrames.Shape.ROUND else 1)
	var back: Array = frame.back_colors()
	mat.set_shader_parameter("back_inner", Color(String(back[0])))
	mat.set_shader_parameter("back_outer", Color(String(back[1])))
	_window.material = mat
	add_child(_window)
	_frame_tr = _layer("Frame", _tex(frame.texture_path(shape, small)))
	if _frame_tr.texture == null:
		_frame_tr.texture = _tex(frame.texture_path(shape, false))
	if anim:
		var sm := ShaderMaterial.new()
		sm.shader = SHINE_SHADER
		_frame_tr.material = sm
	_glow = _layer("Glow", null if small else _tex(frame.glow_path(shape)))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_kanji = _layer("Kanji", _tex(frame.kanji_path()) if BossFrames.show_kanji else null)
	_fx = Control.new()
	_fx.name = "Fx"
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
	var fx_tex: Texture2D = _tex(frame.fx_path()) if anim and not small else null
	if fx_tex != null:
		for i in BossPortraitFx.count_for(frame.fx_count(), mobile):
			var p := _layer("P%d" % i, fx_tex, _fx)
			p.modulate = Color.WHITE if i % 2 == 0 else Color(1.0, 0.82, 0.78)
			_parts.append(p)
	_built = true
	set_process(anim)
	apply_time(time)


func _layer(n: String, tex: Texture2D, parent: Node = self) -> TextureRect:
	var t := TextureRect.new()
	t.name = n
	t.texture = tex
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # project default is Nearest
	parent.add_child(t)
	return t


## Canvas -> control: scale and offset that keep the frame proportions, centred.
func _fit() -> Array:
	var cv: Vector2 = BossFrames.canvas(shape)
	var box: Vector2 = size if size != Vector2.ZERO else custom_minimum_size
	var k: float = minf(box.x / cv.x, box.y / cv.y)
	return [k, (box - cv * k) * 0.5]


func _layout() -> void:
	if not _built:
		return
	if _want_small() != small:                       # grew past / shrank below the small raster: swap the textures
		_build()
	var fit: Array = _fit()
	var k: float = fit[0]
	var off: Vector2 = fit[1]
	var win: Rect2 = BossFrames.window(shape).grow(3.0)
	_window.position = off + win.position * k
	_window.size = win.size * k
	var mat: ShaderMaterial = _window.material as ShaderMaterial
	mat.set_shader_parameter("box_px", win.size * k)
	mat.set_shader_parameter("chamfer_px", (BossFrames.RECT_CHAMFER + 3.0 * 0.4142) * k)
	for t in [_frame_tr, _glow]:
		t.position = off
		t.size = BossFrames.canvas(shape) * k
	var ks: float = BossFrames.SEAL_R * 1.5
	_kanji.position = off + (BossFrames.seal_center(shape) - Vector2(ks, ks) * 0.5) * k
	_kanji.size = Vector2(ks, ks) * k
	_fx.position = off
	_fx.size = BossFrames.canvas(shape) * k
	apply_time(time)


func _process(dt: float) -> void:
	time += dt
	apply_time(time)


## Puts every animated layer at instant t (also used by captures and tests).
func apply_time(t: float) -> void:
	time = t
	if not _built:
		return
	var anim: bool = frame.animated() and not reduced
	var sm: ShaderMaterial = _frame_tr.material as ShaderMaterial
	if sm != null:
		sm.set_shader_parameter("sweep", BossPortraitFx.shine(t) if anim else -1.0)
	_glow.modulate.a = BossPortraitFx.glow_alpha(t, frame.fx_kind()) if anim else 0.85
	var k: float = _fit()[0]
	for i in _parts.size():
		var st: Dictionary = BossPortraitFx.particle(frame.fx_kind(), i, _parts.size(), t, shape)
		var p: TextureRect = _parts[i]
		var s: float = BossPortraitFx.FX_SIZE * float(st["scale"]) * k
		p.size = Vector2(s, s)
		p.pivot_offset = p.size * 0.5
		p.position = (st["pos"] as Vector2) * k - p.size * 0.5
		p.rotation = float(st["rot"])
		p.modulate.a = float(st["alpha"]) if anim else 0.0
