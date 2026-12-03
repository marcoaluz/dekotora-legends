class_name GarageCategories
extends RefCounted
## Categorias do painel esquerdo da garagem (T-271). So o que existe nos dados do jogo (nada inventado):
##  MODELO    > Carroceria (BodyDef), Cabine (CabCatalog), Salvos (T-273: modelos salvos de cabine e de carga). "Chassi"
##              nao e escolha separada no jogo (vem com o modelo).
##  DECORACAO > Frente, Teto, Lateral, Traseira, Rodas, Interior (encaixes de GarageDecoNav.AREAS) + Pintura e
##              Adesivos (as secoes de antes). T-340: Luzes saiu: o modo das luzes e de cada peca (ficha da peca).
##  MECANICA  > Motor, Turbo, Escapamento, Extras (freio-motor, pneus esportivos), Som (T-506: sons de motor para
##              comprar, so som), Buzina. Nao ha cambio nem suspensao.
##  REPARO    > Tudo (pecas danificadas + motor/direcao).
## T-600 (progressao_desempenho ligado): OFICINA no lugar de MECANICA (as 6 categorias com niveis, GaragePerf, sem
## subcategorias) e Escapamento, Som e Buzina passam para DECORACAO (P3/P4 de docs/PROGRESSAO.md: so visual e som).
## Tocar numa categoria troca as subcategorias e a lista na hora (sem janela).

## [id, chave do texto, icone]
const TABS: Array = [["model", "garage.tab_model", "truck"], ["parts", "garage.deco", "paintbrush"],
		["mech", "garage.mechanics", "cog"], ["repair", "garage.repair", "hammer"]]
## T-333: brasao (kamon) de cada aba na tecla: caixa = modelo/carroceria, estrela = decoracao (Destaque),
## velocimetro = mecanica (desempenho), chaves cruzadas = reparo. As subcategorias ficam com icone de linha (utilidade).
const TAB_KAMON: Dictionary = {"model": "cargo", "parts": "star", "mech": "gauge", "repair": "wrench", "perf": "gauge"}
## T-600: a aba OFICINA (no lugar de MECANICA com a Oficina ligada) e o que vai de MECANICA para DECORACAO.
const PERF_TAB: Array = ["perf", "garage.workshop", "cog"]
const MOVED_TO_DECO: Array = [["exhaust", "garage.cat.exhaust", "waves"], ["sound", "garage.cat.sound", "volume-2"],
	["horn", "garage.cat.horn", "horn"]]
const MOVED_IDS: Array[String] = ["exhaust", "sound", "horn"]
## Subcategorias de cada aba: [id, chave do texto, icone]. A primeira e a padrao.
const SUBS: Dictionary = {
	"model": [["body", "garage.cat.body", "package"], ["cab", "garage.cat.cab", "car_front"], ["saved", "garage.cat.saved", "save"]],   # T-273: modelos salvos
	"parts": [["front", "garage.cat.front", "car_front"], ["roof", "garage.cat.roof", "roof"], ["side", "garage.cat.side", "side"],
		["rear", "garage.cat.rear", "rear"], ["wheels", "garage.cat.wheels", "wheel"], ["interior", "garage.cat.interior", "seat"],
		["paint", "garage.cat.paint", "paintbrush"], ["decals", "garage.cat.decals", "sticker"]],   # T-340: LUZES saiu (modo na ficha da peca)
	"mech": [["engine", "garage.cat.engine", "cog"], ["turbo", "garage.cat.turbo", "zap"], ["exhaust", "garage.cat.exhaust", "waves"],
		["upgrade", "garage.cat.upgrade", "wrench"], ["sound", "garage.cat.sound", "volume-2"], ["horn", "garage.cat.horn", "horn"]],
	"repair": [["all", "garage.cat.repair_all", "hammer"]],
	"perf": [],                                                    # T-600: as 6 categorias ficam na lista (GaragePerf)
}
## Subcategorias de DECORACAO que sao lugares do caminhao -> encaixes (rodas e interior sairam de "side"/"front").
const AREA_SUBS: Array[String] = ["front", "roof", "side", "rear", "wheels", "interior"]
const SPLIT: Dictionary = {"hubcaps": "wheels", "interior": "interior",
	"int_seat": "interior", "int_wheel": "interior", "int_cluster": "interior", "int_console": "interior", "int_hang": "interior", "int_shift": "interior"}   # T-391, T-416
## Vista da camera de cada lugar.
const AREA_VIEW: Dictionary = {"front": "front", "roof": "roof", "side": "side", "rear": "rear", "wheels": "wheel", "interior": "front"}


## T-493: VAGAS (as vagas de caminhao) entra como a 1a subcategoria de MODELO so com o interruptor `vagas_caminhao`.
const FLEET_SUB: Array = ["slots", "garage.cat.slots", "truck"]


## Abas como o jogo mostra agora (T-600: OFICINA no lugar de MECANICA com a Oficina ligada).
static func tabs() -> Array:
	if not PerfRules.on():
		return TABS
	var out: Array = []
	for t in TABS:
		out.append(PERF_TAB if String(t[0]) == "mech" else t)
	return out


## Subcategorias de uma aba como o jogo mostra agora (SUBS + VAGAS quando ligada).
static func subs_of(tab: String) -> Array:
	var subs: Array = SUBS.get(tab, [])
	if tab == "model" and TruckFleet.on():
		return [FLEET_SUB] + subs
	if tab == "parts" and PerfRules.on():                          # T-600: escape, som e buzina vao para a decoracao
		return subs + MOVED_TO_DECO
	return subs


## T-600: subcategoria de mecanica mostrada na DECORACAO (escape, som, buzina com a Oficina ligada)?
static func is_moved_mech(tab: String, sub: String) -> bool:
	return tab == "parts" and sub in MOVED_IDS


static func default_sub(tab: String) -> String:
	var subs: Array = subs_of(tab)
	return String(subs[0][0]) if not subs.is_empty() else ""


static func has_sub(tab: String, sub: String) -> bool:
	for s in subs_of(tab):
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
	for t in tabs():
		var id: String = String(t[0])
		var on: bool = id == current
		var b: Button = GarageKeys.key(Tr.t(String(t[1])), "", false, 44, 12)
		b.name = "Tab_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("kit_top", 18.0)                    # espaco do brasao em cima do texto (dentro da face da tecla)
		GarageKeys.style(b, on)
		GarageKeys.fit(b, 12, 9)
		# O brasao fica por cima da face (filho desenhado), nao como icone do Button: o icone em cima fazia a tecla
		# pedir ~60 de altura (o Button soma o tamanho original da textura) e a coluna nao cabia em 540.
		var k: KamonIcon = KamonIcon.make(String(TAB_KAMON.get(id, "wheel")), 17.0, KitPalette.GOLD if on else KitPalette.STEEL.lightened(0.25))
		k.name = "Kamon"
		k.anchor_left = 0.5
		k.anchor_right = 0.5
		k.offset_left = -8.5
		k.offset_right = 8.5
		k.offset_top = 5.0 + (KitStyle.KEY_DEPTH - 1.0 if on else 0.0)   # afunda junto com a face da tecla escolhida
		k.offset_bottom = k.offset_top + 17.0
		b.add_child(k)
		b.tooltip_text = Tr.t(String(t[1]))
		b.pressed.connect(func() -> void: on_pick.call(id))
		row.add_child(b)
		buttons[id] = b


## Subcategorias em grade de 3 colunas (fixa, fora da rolagem). `badge` = {sub: true} marca o que tem algo instalado.
static func build_subs(grid: GridContainer, tab: String, current: String, on_pick: Callable, badge: Dictionary = {}) -> void:
	for n in grid.get_children():
		grid.remove_child(n)
		n.queue_free()
	var subs: Array = subs_of(tab)
	grid.columns = 3 if subs.size() > 3 else 2       # T-273: MODELO tem 3 (Carroceria, Cabine, Salvos): 2 colunas, sem cortar o nome
	var dense: bool = UiScale.compact() and subs.size() > 6   # T-586: celular com interface grande: 2 linhas, sem icone
	if dense:
		grid.columns = 4
	grid.visible = subs.size() > 1
	for s in subs:
		var id: String = String(s[0])
		var label: String = Tr.t(String(s[1])).to_upper()
		if bool(badge.get(id, false)):
			label = "• " + label
		var b: Button = GarageKeys.key(label, "" if dense else String(s[2]), id == current, 26, 11, false)
		b.name = "Sub_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("h_separation", 4)
		b.add_theme_constant_override("icon_max_width", 13)
		GarageKeys.fit(b, 11, 9)
		b.tooltip_text = Tr.t(String(s[1]))
		b.pressed.connect(func() -> void: on_pick.call(id))
		grid.add_child(b)
