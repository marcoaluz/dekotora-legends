class_name LoadingTipReel
extends Control
## T-473: the tips of the loading screen in gold (GoldText of the kit), one every SHOW_S seconds with a fade and a
## slight float. All the tips of this screen are made up front (alpha 0, so they are already drawn): changing tip
## is only a modulate/position change and works inside the long _ready of the race (force_draw, T-445 trap 2).
## "Reduzir efeitos": no float (GoldText already stops its passing light), the fade stays (it is the change itself).

const SHOW_S: float = 4.0
const FADE_S: float = 0.45
const FLOAT_PX: float = 3.0
const SIZES: Array[int] = [22, 20, 18, 16]

var reduced: bool = false
var order: PackedInt32Array = []
var _labels: Array[GoldText] = []
var _widths: PackedFloat32Array = []
var _caption: Label
var _current: int = -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption = KitPalette.label(Tr.t("loading.tip_label").to_upper(), KitPalette.text(true), 11, KitPalette.GOLD_DARK.lightened(0.25))
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_caption)
	resized.connect(_layout)


## Builds one GoldText per tip index (LoadingTips order), the biggest size that fits `max_w`.
func setup(tip_order: PackedInt32Array, max_w: float) -> void:
	order = tip_order
	for i in order:
		var txt: String = Tr.t(LoadingTips.key(i))
		var px: int = SIZES[SIZES.size() - 1]
		for s in SIZES:
			if GoldText.tight_font(s).get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x <= max_w:
				px = s
				break
		var g := GoldText.make(txt, px)
		g.modulate.a = 0.0
		add_child(g)
		_labels.append(g)
		_widths.append(GoldText.tight_font(px).get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	custom_minimum_size = Vector2(max_w, 44.0)
	_layout()


func _layout() -> void:
	_caption.position = Vector2(0.0, 0.0)
	_caption.size = Vector2(size.x, 14.0)
	for i in _labels.size():
		_labels[i].position = Vector2(roundf((size.x - _widths[i]) * 0.5), 18.0)


## Index (in LoadingTips) of the tip on screen at `t` seconds after the screen appeared.
func tip_at(t: float) -> int:
	if order.is_empty():
		return -1
	return order[int(floorf(maxf(t, 0.0) / SHOW_S)) % order.size()]


## Alpha of the tip on screen at `t`: fades in and out at the ends of its SHOW_S window.
static func alpha_at(t: float) -> float:
	var local: float = fposmod(maxf(t, 0.0), SHOW_S)
	return clampf(minf(local / FADE_S, (SHOW_S - local) / FADE_S), 0.0, 1.0)


## Shows the right tip for `t` (seconds since the screen appeared). Modulate/position only.
func tick(t: float) -> void:
	if _labels.is_empty():
		return
	var slot: int = int(floorf(maxf(t, 0.0) / SHOW_S)) % _labels.size()
	var a: float = alpha_at(t)
	if slot != _current:
		if _current >= 0:
			_labels[_current].modulate.a = 0.0
		_current = slot
	var g: GoldText = _labels[slot]
	g.modulate.a = a
	var bob: float = 0.0 if reduced else sin(t * 1.25) * FLOAT_PX
	g.position.y = 18.0 + roundf(bob) + (1.0 - a) * (0.0 if reduced else 4.0)
	LoadingTips.last_shown = order[slot]


func shown_label() -> GoldText:
	return _labels[_current] if _current >= 0 else null
