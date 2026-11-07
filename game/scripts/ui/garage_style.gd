class_name GarageStyle
extends RefCounted
## Paleta e pecas visuais da garagem. T-271 criou; T-333 passou para o kit da T-328 (docs/DIRECAO_UI.md): as cores
## sao as da KitPalette (os nomes antigos continuam, para a garagem e o editor de rivais nao mudarem de logica), as
## fontes sao as 3 do kit, o painel e a placa de aco rebitada, os "chips" viraram teclas de painel (GarageKeys).
## Animacoes curtas e baratas (tween de modulate); com "Reduzir efeitos da interface" so o fade curto fica.

const PINK := KitPalette.NEON
const CYAN := KitPalette.CYAN
const BG := KitPalette.NIGHT
const PANEL := KitPalette.NAVY
const PANEL2 := KitPalette.STEEL_DARK
const TEXT := KitPalette.TEXT
const DIM := KitPalette.TEXT_DIM
const GOLD := KitPalette.GOLD
const BAD := KitPalette.LED_RED
const GOOD := KitPalette.LED_GREEN
const WARN := KitPalette.LED_AMBER
const EDGE := Color(1, 1, 1, 0.08)
## Raridade: cor do metal da plaquinha gravada (comum = aco, incomum = verde, rara = ciano, lendaria = ouro).
const RARITY_COLOR: Dictionary = {"comum": KitPalette.STEEL, "incomum": Color("#4fae6c"), "rara": Color("#3fb6c8"),
		"lendaria": Color("#c9a13d")}


## Caixa de vidro escuro (LCD) do kit. `border` diferente da borda neutra vira o anel (destaque) da caixa.
static func box(bg: Color, border: Color = EDGE, _bw: int = 1, _radius: int = 8, pad: int = 8) -> StyleBox:
	var s: GarageKitStyle = GarageKit.glass_box(Color(bg, 1.0))
	if border.a > 0.2 and not border.is_equal_approx(EDGE):
		s.ring = Color(border, 1.0)
	return s.pad(pad, pad * 0.6, pad, pad * 0.6)


## Painel lateral: placa de aco escovado com rebites de latao (1 de cada lado da tela, regra do kit: 2 no maximo).
static func panel_box() -> StyleBox:
	var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.PLATE, KitPalette.STEEL_DARK)
	s.rivets = 8
	s.shadow = 4.0
	return s.pad(15, 15, 15, 15)


static func panel() -> PanelContainer:
	return GarageKit.plate()


## Rotulo pequeno em caixa alta (titulo de grupo): fonte de titulos do kit, cor do aco com a sombra da gravacao.
static func caption(text: String, color: Color = DIM, size: int = 11) -> Label:
	var l: Label = KitPalette.label(text.to_upper(), KitPalette.display(), maxi(size, 10), color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l


## Texto corrido (fonte de texto do kit, minimo 12 na base 960x540).
static func text(t: String, size: int = 13, color: Color = TEXT, wrap: bool = true) -> Label:
	var l: Label = KitPalette.label(t, KitPalette.text(), maxi(size, 12), color)
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(40, 0)
	return l


## Titulo (nome da secao, da peca, do caminhao): fonte de titulos do kit, sem quebra por padrao.
static func heading(t: String, size: int = 18, color: Color = TEXT, wrap: bool = false) -> Label:
	var l: Label = KitPalette.label(t, KitPalette.display(), size, color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 1)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(60, 0)
	return l


## Tecla de painel (categoria, vista da camera, opcao). `on` = escolhida (afundada, letras douradas, lampada acesa).
static func chip_button(t: String, icon_name: String = "", on: bool = false, h: float = 30.0) -> Button:
	var b: Button = GarageKeys.key(t, icon_name, on, maxf(h, 28.0), 12, false)
	GarageKeys.fit(b, 12, 9)                          # o texto encolhe antes de cortar (nunca alarga o painel)
	return b


static func style_chip(b: Button, on: bool) -> void:
	GarageKeys.style(b, on)


## Plaquinha gravada da raridade (texto, nao so cor) no metal da raridade; "" = Classica (aco).
static func rarity_tag(rarity: String, size: int = 10) -> Control:
	var key: String = "rarity." + rarity if rarity != "" else "garage.classic_short"
	var t: EngravedTag = EngravedTag.make(Tr.t(key), maxi(size, 10), RARITY_COLOR.get(rarity, KitPalette.STEEL))
	t.name = "Rarity"
	t.style.content_margin_left = 13
	t.style.content_margin_right = 13
	t.style.content_margin_top = 1
	t.style.content_margin_bottom = 1
	t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	return t


## Brilho rapido (selecao, compra): modulate claro -> normal. "Reduzir efeitos": nada.
static func pulse(n: CanvasItem, strength: float = 0.45, time: float = 0.28) -> void:
	if n == null or not n.is_inside_tree() or KitPalette.reduced_fx():
		return
	n.modulate = Color(1.0 + strength, 1.0 + strength, 1.0 + strength, 1.0)
	n.create_tween().tween_property(n, "modulate", Color.WHITE, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Entrada suave (troca de categoria): transparente -> visivel (curta; tambem com "Reduzir efeitos").
static func fade_in(n: CanvasItem, time: float = 0.18) -> void:
	if n == null or not n.is_inside_tree():
		return
	n.modulate.a = 0.0
	n.create_tween().tween_property(n, "modulate:a", 1.0, minf(time, 0.12) if KitPalette.reduced_fx() else time)
