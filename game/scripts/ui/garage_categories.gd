class_name GarageCategories
extends RefCounted
## Categorias do painel esquerdo da garagem (T-271). So o que existe nos dados do jogo (nada inventado):
##  MODELO    > Carroceria (BodyDef), Cabine (CabCatalog), Salvos (T-273: modelos salvos de cabine e de carga). "Chassi"
##              nao e escolha separada no jogo (vem com o modelo).
##  DECORACAO > Frente, Teto, Lateral, Traseira, Rodas, Interior (encaixes de GarageDecoNav.AREAS) + Pintura, Luzes,
##              Adesivos (as secoes de antes).
##  MECANICA  > Motor, Turbo, Escapamento, Extras (freio-motor, pneus esportivos), Buzina. Nao ha cambio nem suspensao.
##  REPARO    > Tudo (pecas danificadas + motor/direcao).
## Tocar numa categoria troca as subcategorias e a lista na hora (sem janela).

## [id, chave do texto, icone]
const TABS: Array = [["model", "garage.tab_model", "truck"], ["parts", "garage.deco", "paintbrush"],
		["mech", "garage.mechanics", "cog"], ["repair", "garage.repair", "hammer"]]
## Subcategorias de cada aba: [id, chave do texto, icone]. A primeira e a padrao.
const SUBS: Dictionary = {
	"model": [["body", "garage.cat.body", "package"], ["cab", "garage.cat.cab", "car_front"], ["saved", "garage.cat.saved", "save"]],   # T-273: modelos salvos
	"parts": [["front", "garage.cat.front", "car_front"], ["roof", "garage.cat.roof", "roof"], ["side", "garage.cat.side", "side"],
		["rear", "garage.cat.rear", "rear"], ["wheels", "garage.cat.wheels", "wheel"], ["interior", "garage.cat.interior", "seat"],
		["paint", "garage.cat.paint", "paintbrush"], ["lights", "garage.cat.lights", "lightbulb"], ["decals", "garage.cat.decals", "sticker"]],
	"mech": [["engine", "garage.cat.engine", "cog"], ["turbo", "garage.cat.turbo", "zap"], ["exhaust", "garage.cat.exhaust", "waves"],
		["upgrade", "garage.cat.upgrade", "wrench"], ["horn", "garage.cat.horn", "horn"]],
	"repair": [["all", "garage.cat.repair_all", "hammer"]],
}
## Subcategorias de DECORACAO que sao lugares do caminhao -> encaixes (rodas e interior sairam de "side"/"front").
const AREA_SUBS: Array[String] = ["front", "roof", "side", "rear", "wheels", "interior"]
const SPLIT: Dictionary = {"hubcaps": "wheels", "interior": "interior"}
## Vista da camera de cada lugar.
const AREA_VIEW: Dictionary = {"front": "front", "roof": "roof", "side": "side", "rear": "rear", "wheels": "wheel", "interior": "front"}


static func default_sub(tab: String) -> String:
	return String((SUBS.get(tab, [[""]]) as Array)[0][0])


static func has_sub(tab: String, sub: String) -> bool:
	for s in SUBS.get(tab, []):
		if String(s[0]) == sub:
			return true
	return false


## Subcategoria (lugar) de um encaixe: front | roof | side | rear | wheels | interior.
static func sub_of_slot(slot: String) -> String:
	if SPLIT.has(slot):
		return String(SPLIT[slot])
	var a: String = GarageDecoNav.area_of(slot)
	return a if a in AREA_SUBS else "side"


## Encaixes de um lugar, na ordem do caminhao (so os que tem pecas no jogo).
static func slots_of(gs: Node, sub: String) -> Array[String]:
	var out: Array[String] = []
	for s in gs.slots():
		if sub_of_slot(String(s)) == sub:
			out.append(String(s))
	return out


## Linha das 4 abas (icone em cima, texto embaixo). `on_pick.call(id)`.
static func build_tabs(row: HBoxContainer, current: String, on_pick: Callable, buttons: Dictionary) -> void:
	for n in row.get_children():
		row.remove_child(n)
		n.queue_free()
	buttons.clear()
	for t in TABS:
		var id: String = String(t[0])
		var on: bool = id == current
		var b: Button = UiTheme.button(Tr.t(String(t[1])), Vector2(0, 46))
		b.name = "Tab_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.icon = UiKit.icon(String(t[2]))
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 10)
		b.add_theme_constant_override("icon_max_width", 18)
		var n: StyleBoxFlat = GarageStyle.box(Color(GarageStyle.PINK, 0.16) if on else Color(GarageStyle.PANEL2, 0.9),
				GarageStyle.PINK if on else GarageStyle.EDGE, 1, 8, 2)
		n.content_margin_top = 5
		if on:
			n.border_width_bottom = 3
		var h: StyleBoxFlat = GarageStyle.box(Color(GarageStyle.PANEL2.lightened(0.08), 1.0), GarageStyle.CYAN, 1, 8, 2)
		h.content_margin_top = 5
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		b.add_theme_color_override("font_color", GarageStyle.PINK.lightened(0.3) if on else GarageStyle.TEXT)
		b.add_theme_color_override("icon_normal_color", GarageStyle.PINK if on else Color(GarageStyle.DIM, 1.0))
		b.pressed.connect(func() -> void: on_pick.call(id))
		row.add_child(b)
		buttons[id] = b


## Subcategorias em grade de 3 colunas (fixa, fora da rolagem). `badge` = {sub: true} marca o que tem algo instalado.
static func build_subs(grid: GridContainer, tab: String, current: String, on_pick: Callable, badge: Dictionary = {}) -> void:
	for n in grid.get_children():
		grid.remove_child(n)
		n.queue_free()
	var subs: Array = SUBS.get(tab, [])
	grid.columns = 3 if subs.size() > 3 else 2       # T-273: MODELO tem 3 (Carroceria, Cabine, Salvos): 2 colunas, sem cortar o nome
	grid.visible = subs.size() > 1
	for s in subs:
		var id: String = String(s[0])
		var label: String = Tr.t(String(s[1]))
		if bool(badge.get(id, false)):
			label = "• " + label
		var b: Button = GarageStyle.chip_button(label, String(s[2]), id == current, 28)
		b.name = "Sub_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 11)
		b.tooltip_text = Tr.t(String(s[1]))
		b.pressed.connect(func() -> void: on_pick.call(id))
		grid.add_child(b)
