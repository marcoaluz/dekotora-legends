class_name BrandMark
extends Control
## T-328: the SHORT mark of the game for the corner of the screens (instead of the big logo): the chrome monogram "CD"
## (Chrome Dynasty) on a navy disc inside a gold crest ring that turns very slowly, with the passing light of GoldText
## on the letters. No Japanese script (the neon seal stays only in the big logo, ChromeLogo/NeonSeal).

var px: float = 48.0
var ring: KamonIcon
var letters: GoldText
var spin: float = 0.12                    # rad/s of the ring (0 with "Reduzir efeitos")


static func make(px_: float = 48.0) -> BrandMark:
	var b := BrandMark.new()
	b.px = px_
	b.custom_minimum_size = Vector2(px_, px_)
	b._build()
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _ready() -> void:
	if ring == null:                          # instanced from the .tscn (no make())
		custom_minimum_size = Vector2(px, px)
		_build()


func _build() -> void:
	ring = KamonIcon.make("ring", px, KitPalette.GOLD)
	add_child(ring)
	letters = GoldText.make("CD", int(px * 0.42), GoldText.Metal.CHROME)
	letters.add_theme_constant_override("outline_size", maxi(int(px * 0.06), 2))
	letters.add_theme_constant_override("shadow_offset_y", 1)
	letters.add_theme_constant_override("shadow_offset_x", 1)
	add_child(letters)
	resized.connect(_place)
	_place()
	set_process(not KitPalette.reduced_fx())


func _place() -> void:
	var s: Vector2 = size if size.x > 1.0 else custom_minimum_size
	ring.size = s
	ring.position = Vector2.ZERO
	ring.pivot_offset = s * 0.5
	var ls: Vector2 = letters.get_combined_minimum_size()
	letters.size = ls
	var f: Font = letters.get_theme_font("font")            # centre the CAPITALS (not the line box: the ascent of
	var lpx: int = letters.px                                # Saira has room for accents above the capitals)
	var cap_mid: float = f.get_ascent(lpx) - float(lpx) * 0.35
	letters.position = Vector2((s.x - ls.x) * 0.5, s.y * 0.5 - cap_mid).round()
	queue_redraw()


func _process(delta: float) -> void:
	ring.rotation = fmod(ring.rotation + spin * delta, TAU)


func _draw() -> void:
	var s: Vector2 = size if size.x > 1.0 else custom_minimum_size
	var c: Vector2 = s * 0.5
	var r: float = minf(s.x, s.y) * 0.5
	draw_circle(c + Vector2(0, 1.5), r * 0.78, Color(0, 0, 0, 0.5), true, -1.0, true)
	draw_circle(c, r * 0.74, KitPalette.NAVY, true, -1.0, true)
	draw_circle(c - Vector2(0, r * 0.12), r * 0.62, KitPalette.NAVY_LIGHT.darkened(0.3), true, -1.0, true)
	draw_arc(c, r * 0.74, 0.0, TAU, 40, Color(KitPalette.GOLD_DARK, 0.9), maxf(r * 0.05, 1.0), true)
