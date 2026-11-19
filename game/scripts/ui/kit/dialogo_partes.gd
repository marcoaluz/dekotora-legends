class_name DialogoPartes
extends RefCounted
## T-466: the pieces of a DialogoDekotora (kit only: KitPalette colours and fonts, MetalPlate, TitleBand, GoldText,
## NeonButton, Keycap, BossPortrait). Pure helpers where possible, so the tests can check the rules without a window.

const EDGE: float = 14.0                 # nothing important in the 14 px border (DIRECAO_UI section 8)
const SCALE_FROM: float = 0.84           # the plate "drops" from 84% to 100% (back-out curve)
const ENTER_S: float = 0.22
const FADE_S: float = 0.12
const LEAVE_S: float = 0.09
const MIN_W: float = 300.0
const PORTRAIT_PX: float = 150.0
const KANJI_FONT := "res://assets/fonts/NotoSansJP.ttf"
const KAMON_DIR := "res://assets/ui/kamon/"


## Entry of the dialog: scale + fade, or (Reduzir efeitos) only a short fade, never a scale.
static func entry_plan(reduced: bool) -> Dictionary:
	return {"scale_from": 1.0 if reduced else SCALE_FROM, "scale_s": 0.0 if reduced else ENTER_S, "fade_s": FADE_S}


## Plate width for a viewport (base 960x540 or wider): the wanted width, never past the screen minus the border and
## the safe area (notch), never below MIN_W.
static func fit_width(vp: Vector2, want: float, insets: Rect2 = Rect2()) -> float:
	var room: float = vp.x - EDGE * 2.0 - insets.position.x - insets.size.x
	return clampf(minf(want, room), minf(MIN_W, room), maxf(room, MIN_W))


## Title size that fits `max_w` (one line of GoldText: the shine shader needs one line).
static func title_px(txt: String, max_w: float, px: int = 24, min_px: int = 16) -> int:
	var f: Font = KitPalette.display(true)
	while px > min_px and f.get_string_size(txt.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > max_w:
		px -= 1
	return px


## Band icon: a kamon of the game (assets/ui/kamon/<name>_s.svg) or a line icon (UiKit.icon), tinted gold.
static func icon(name_: String, tint: Color = KitPalette.GOLD) -> Control:
	if name_ == "":
		return null
	if ResourceLoader.exists(KAMON_DIR + name_ + "_s.svg"):
		return KamonIcon.make(name_, 22.0, tint)
	var tex: Texture2D = UiKit.icon(name_)
	if tex == null:
		return null
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(22, 22)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.modulate = tint
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Small lacquer seal with one kanji, at the start of the band (only while Dialogos.kanji_on).
static func kanji_seal(k: String) -> Control:
	var p := PanelContainer.new()
	p.name = "KanjiSeal"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", KitStyle.make(KitStyle.Kind.LACQUER, KitPalette.WINE, KitPalette.GOLD))
	var l: Label = KitPalette.label(k, load(KANJI_FONT) as Font, 20, KitPalette.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


## Portrait of the character talking: a CharacterDef id -> BossPortrait (T-479; frame of the boss, generic frame for the
## others); a Texture2D -> the picture on the studio light (PortraitBack). null = no portrait.
static func portrait(spec: Dictionary) -> Control:
	var r: Variant = spec.get("retrato", null)
	if r is Texture2D:
		var pic := TextureRect.new()
		pic.texture = r
		pic.custom_minimum_size = Vector2(PORTRAIT_PX * 0.8, PORTRAIT_PX)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var back: Control = PortraitBack.make(pic, PortraitBack.Look.LACQUER)
		back.name = "Portrait"
		return back
	if r is String and String(r) != "":
		var bp: BossPortrait = BossPortrait.make(String(r), int(spec.get("fase", 1)), BossFrames.Shape.RECT, PORTRAIT_PX,
				String(spec.get("expr", "")))
		bp.name = "Portrait"
		return bp
	return null


## One button of the dialog. Only the first "primario" is a neon (one neon per screen); "perigo" is a wine key.
static func button(b: Dictionary, neon_free: bool) -> Button:
	var id: String = String(b.get("id", ""))
	var est: String = String(b.get("estilo", "secundario"))
	var txt: String = String(b.get("texto", id))
	var btn: Button
	if est == "primario" and neon_free:
		btn = NeonButton.make(txt, Vector2(170, 48))
		btn.add_theme_font_size_override("font_size", 22)
	else:
		btn = Keycap.make(txt, "", Vector2(132, 46), KitPalette.WINE if est == "perigo" else KitPalette.STEEL_DARK)
		btn.add_theme_font_size_override("font_size", 18)
		if est == "perigo":
			btn.add_theme_color_override("font_color", KitPalette.NEON_CORE)
	btn.clip_text = false
	btn.name = String(b.get("nome", "Btn_" + id))
	btn.disabled = bool(b.get("desligado", false))
	if b.has("dica"):
		btn.tooltip_text = String(b["dica"])
	btn.set_meta("dlg_id", id)
	btn.set_meta("dlg_style", est)
	return btn


## Row or column: a row while the buttons fit side by side in `inner_w`, else one per line (full width).
static func vertical(btns: Array[Button], inner_w: float, sep: float = 10.0) -> bool:
	var w: float = 0.0
	for b in btns:
		w += b.get_combined_minimum_size().x
	return w + sep * float(maxi(btns.size() - 1, 0)) > inner_w


## Focus stays inside the buttons: every arrow goes to another button of the dialog (wraps at the ends).
static func link_focus(btns: Array[Button], column: bool) -> void:
	var live: Array[Button] = btns.filter(func(b: Button) -> bool: return not b.disabled)
	var n: int = live.size()
	for i in n:
		var b: Button = live[i]
		var prev: NodePath = b.get_path_to(live[(i - 1 + n) % n])
		var nxt: NodePath = b.get_path_to(live[(i + 1) % n])
		var same: NodePath = b.get_path_to(b)
		b.focus_neighbor_left = same if column else prev
		b.focus_neighbor_right = same if column else nxt
		b.focus_neighbor_top = prev if column else same
		b.focus_neighbor_bottom = nxt if column else same
		b.focus_previous = prev
		b.focus_next = nxt
