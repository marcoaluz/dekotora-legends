class_name GarageStyle
extends RefCounted
## Paleta e pecas visuais da garagem (T-271). So a garagem usa: as outras telas continuam com o UiTheme.
## Neon rosa/ciano so para selecao, precos especiais, raridade e acoes importantes; o resto e grafite.
## Animacoes curtas e baratas (tween de modulate): troca de categoria, selecao, compra.

const PINK := Color("#FF1685")
const CYAN := Color("#00DDF5")
const BG := Color("#101018")
const PANEL := Color("#191923")
const PANEL2 := Color("#242431")
const TEXT := Color("#F1F1F5")
const DIM := Color("#9299B0")
const GOLD := Color("#FFC83D")
const BAD := Color("#FF5468")
const EDGE := Color(1, 1, 1, 0.08)
const RARITY_COLOR: Dictionary = {"comum": Color("#C9D2E3"), "incomum": Color("#3DFF7A"), "rara": CYAN, "lendaria": GOLD}


static func box(bg: Color, border: Color = EDGE, bw: int = 1, radius: int = 8, pad: int = 8) -> StyleBoxFlat:
	return UiTheme.box(bg, border, bw, radius, pad)


## Painel lateral (vidro grafite, quase opaco: o texto fica legivel sobre o galpao).
static func panel_box() -> StyleBoxFlat:
	var s: StyleBoxFlat = box(Color(PANEL, 0.93), Color(1, 1, 1, 0.07), 1, 12, 10)
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box())
	return p


## Rotulo pequeno em caixa alta (titulo de grupo).
static func caption(text: String, color: Color = DIM, size: int = 11) -> Label:
	var l: Label = UiKit.heading(text.to_upper(), size, color)
	l.add_theme_constant_override("line_spacing", -2)
	return l


static func text(t: String, size: int = 13, color: Color = TEXT, wrap: bool = true) -> Label:
	var l: Label = UiTheme.label(t, size, color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(40, 0)
	return l


## Botao "chip" (categoria, vista da camera): plano; `on` = selecionado (contorno rosa + fundo).
static func chip_button(t: String, icon_name: String = "", on: bool = false, h: float = 30.0) -> Button:
	var b: Button = UiTheme.button(t, Vector2(0, h))
	if icon_name != "":
		b.icon = UiKit.icon(icon_name)
		b.add_theme_constant_override("icon_max_width", 15)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_constant_override("h_separation", 5)
	b.clip_text = true
	style_chip(b, on)
	return b


static func style_chip(b: Button, on: bool) -> void:
	var n: StyleBoxFlat = box(Color(PINK, 0.16) if on else Color(PANEL2, 0.9), PINK if on else EDGE, 1, 7, 7)
	var h: StyleBoxFlat = box(Color(PINK, 0.22) if on else Color(PANEL2.lightened(0.08), 1.0), CYAN if not on else PINK, 1, 7, 7)
	for s in [n, h]:
		(s as StyleBoxFlat).content_margin_top = 3
		(s as StyleBoxFlat).content_margin_bottom = 3
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", box(Color(0, 0, 0, 0), CYAN, 1, 7, 7))
	b.add_theme_color_override("font_color", PINK.lightened(0.35) if on else TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("icon_normal_color", PINK.lightened(0.2) if on else Color(DIM, 1.0))


## Etiqueta de raridade: texto (nao so cor) na cor da raridade; "" = Classica (cinza).
static func rarity_tag(rarity: String, size: int = 10) -> Label:
	var key: String = "rarity." + rarity if rarity != "" else "garage.classic_short"
	var col: Color = RARITY_COLOR.get(rarity, DIM)
	var l: Label = UiKit.heading(Tr.t(key).to_upper(), size, col)
	l.add_theme_stylebox_override("normal", box(Color(BG, 0.82), Color(col, 0.55), 1, 4, 4))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Brilho rapido (selecao, compra): modulate claro -> normal.
static func pulse(n: CanvasItem, strength: float = 0.45, time: float = 0.28) -> void:
	if n == null or not n.is_inside_tree():
		return
	n.modulate = Color(1.0 + strength, 1.0 + strength, 1.0 + strength, 1.0)
	n.create_tween().tween_property(n, "modulate", Color.WHITE, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Entrada suave (troca de categoria): transparente -> visivel.
static func fade_in(n: CanvasItem, time: float = 0.18) -> void:
	if n == null or not n.is_inside_tree():
		return
	n.modulate.a = 0.0
	n.create_tween().tween_property(n, "modulate:a", 1.0, time)
