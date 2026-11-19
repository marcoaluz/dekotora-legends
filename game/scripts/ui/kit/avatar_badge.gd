class_name AvatarBadge
extends Control
## T-485: kit piece: the player's avatar in a round frame (menu chip, Profile, result header, gallery).
## Ring: steel; chosen = thick gold ring + green lamp (the kit's "chosen", never colour alone); keyboard focus = a cyan
## dot ring (cyan only as a point). `av` comes from AvatarDraw (of_id / local / of_loadout). Only _draw, no textures
## of its own.

var av: Dictionary = {}
var chosen: bool = false:
	set(v):
		chosen = v
		queue_redraw()
var focused: bool = false:
	set(v):
		focused = v
		queue_redraw()
var ring: Color = KitPalette.GOLD


static func make(av_: Dictionary, px: float = 64.0, ring_: Color = KitPalette.GOLD) -> AvatarBadge:
	var b := AvatarBadge.new()
	b.av = av_
	b.ring = ring_
	b.custom_minimum_size = Vector2(px, px)
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func set_avatar(av_: Dictionary) -> void:
	av = av_
	queue_redraw()


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var c: Vector2 = size * 0.5
	var rw: float = maxf(2.0, s * (0.06 if chosen else 0.035))
	var r: float = s * 0.5 - rw - (3.0 if focused else 1.0)
	draw_circle(c + Vector2(0, rw * 0.6), r + rw, Color(KitPalette.NIGHT, 0.55))           # shadow below
	AvatarDraw.circle(self, av, c, r)
	var col: Color = ring if chosen else KitPalette.STEEL
	draw_arc(c, r + rw * 0.5, 0.0, TAU, 64, col, rw, true)
	draw_arc(c, r + rw * 0.5, PI * 1.05, PI * 1.55, 16, Color(KitPalette.GOLD_LIGHT if chosen else KitPalette.CHROME, 0.7),
		maxf(1.0, rw * 0.35), true)                                                          # light from the top left
	if focused:
		draw_arc(c, r + rw + 2.0, 0.0, TAU, 64, KitPalette.CYAN, 1.5, true)
	if chosen:
		var lp: Vector2 = c + Vector2(0.70, 0.70) * (r + rw * 0.5)
		var lr: float = maxf(3.5, s * 0.07)
		draw_circle(lp, lr + 1.5, KitPalette.NIGHT)
		draw_circle(lp, lr, KitPalette.LED_GREEN)
		draw_circle(lp - Vector2(lr, lr) * 0.3, lr * 0.35, Color(1, 1, 1, 0.7))
