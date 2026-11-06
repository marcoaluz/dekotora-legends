class_name ResultSeal
extends Control
## T-328: the animated seal of the result: VICTORY = gold medal with a bead ring and the laurel-and-wheel crest; DEFEAT
## = steel medal, cracked, with the cracked-ring crest. A ribbon with VITÓRIA / DERROTA / TEMPO ESGOTADO under it (from
## i18n). `set_k(k)`: the medal drops in turning one full turn and lands, then the ribbon unfurls; `set_glint(s)` =
## seconds since it landed (a light crosses it every few seconds; none with "Reduzir efeitos").

const MEDAL: float = 92.0

var won: bool = true
var title: String = ""
var medal: Control
var crest: KamonIcon
var ribbon: RibbonBanner
var glint: ShineSweep
var k: float = 1.0


static func make(won_: bool, title_: String) -> ResultSeal:
	var s := ResultSeal.new()
	s.won = won_
	s.title = title_
	s._build()
	return s


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	if medal == null:                         # instanced from the .tscn (no make())
		title = Tr.t("result.headline_win")
		_build()


func _build() -> void:
	medal = Control.new()
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medal.size = Vector2(MEDAL, MEDAL)
	medal.pivot_offset = Vector2(MEDAL, MEDAL) * 0.5
	medal.draw.connect(_draw_medal)
	add_child(medal)
	crest = KamonIcon.make("laurel" if won else "cracked", MEDAL * 0.62, KitPalette.GOLD_LIGHT if won else KitPalette.CHROME)
	crest.size = crest.custom_minimum_size
	crest.position = (medal.size - crest.size) * 0.5
	medal.add_child(crest)
	glint = ShineSweep.new()
	glint.every = 3.4
	glint.alpha = 0.3 if won else 0.12
	glint.inset = MEDAL * 0.16
	glint.size = medal.size
	medal.add_child(glint)
	ribbon = RibbonBanner.make(title, 15, KitPalette.WINE if not won else Color("#7a1328"), KitPalette.GOLD_LIGHT if won else KitPalette.CHROME)
	add_child(ribbon)
	var rs: Vector2 = ribbon.custom_minimum_size
	custom_minimum_size = Vector2(maxf(MEDAL + 16.0, rs.x), MEDAL + rs.y * 0.62)
	resized.connect(_place)
	_place()
	set_k(k)


func _place() -> void:
	var w: float = maxf(size.x, custom_minimum_size.x)
	medal.position = Vector2((w - MEDAL) * 0.5, 0.0)
	var rs: Vector2 = ribbon.custom_minimum_size
	ribbon.size = rs
	ribbon.position = Vector2((w - rs.x) * 0.5, MEDAL - rs.y * 0.38)


## 0 = hidden .. 1 = landed with the ribbon open.
func set_k(v: float) -> void:
	k = clampf(v, 0.0, 1.0)
	if medal == null:
		return
	var m: float = clampf(k / 0.7, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - m, 3.0)
	medal.visible = k > 0.0
	var s: float = lerpf(1.8, 1.0, e)
	var reduced: bool = KitPalette.reduced_fx()               # "Reduzir efeitos": no turn, no zoom, only appears
	medal.scale = Vector2.ONE if reduced else Vector2(s, s)
	medal.rotation = 0.0 if reduced else TAU * (1.0 - e) * (1.0 if won else 0.35)
	medal.modulate.a = clampf(m * 2.5, 0.0, 1.0)
	ribbon.set_reveal(clampf((k - 0.62) / 0.38, 0.0, 1.0))
	glint.visible = k >= 1.0 and not KitPalette.reduced_fx()


func set_glint(s: float) -> void:
	if glint != null:
		glint.set_time(s)


func _draw_medal() -> void:
	var c: Vector2 = medal.size * 0.5
	var r: float = MEDAL * 0.5
	var rim_hi: Color = KitPalette.GOLD_LIGHT if won else KitPalette.CHROME
	var rim: Color = KitPalette.GOLD if won else KitPalette.STEEL
	var rim_lo: Color = KitPalette.GOLD_DARK if won else KitPalette.STEEL_DARK
	var face: Color = Color("#7a1328") if won else KitPalette.STEEL_DARK
	medal.draw_circle(c + Vector2(1, 3), r, Color(0, 0, 0, 0.5), true, -1.0, true)
	medal.draw_circle(c, r, rim_lo, true, -1.0, true)
	medal.draw_circle(c - Vector2(0, 1.2), r - 1.5, rim, true, -1.0, true)
	medal.draw_arc(c, r - 2.5, PI * 1.05, PI * 1.95, 24, Color(rim_hi, 0.9), 2.0, true)
	medal.draw_circle(c, r - 7.0, rim_lo, true, -1.0, true)
	medal.draw_circle(c, r - 8.5, face.darkened(0.2), true, -1.0, true)
	medal.draw_circle(c - Vector2(0, r * 0.18), r - 16.0, face, true, -1.0, true)
	for i in 24:                                   # bead ring
		var p: Vector2 = c + Vector2.from_angle(TAU * float(i) / 24.0) * (r - 4.4)
		medal.draw_circle(p, 1.3, rim_hi if i % 2 == 0 else rim_lo, true, -1.0, true)
	if not won:                                    # the crack across the face
		var crack := PackedVector2Array([c + Vector2(-r * 0.15, -r + 8.0), c + Vector2(r * 0.02, -r * 0.45), c + Vector2(-r * 0.12, -r * 0.1),
			c + Vector2(r * 0.18, r * 0.25), c + Vector2(r * 0.05, r * 0.55), c + Vector2(r * 0.22, r - 8.0)])
		medal.draw_polyline(crack, KitPalette.NIGHT, 3.0, true)
		medal.draw_polyline(crack, Color(KitPalette.LED_RED, 0.75), 1.0, true)
