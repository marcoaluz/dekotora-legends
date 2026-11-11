class_name GaragePreview
extends RefCounted
## Previa da garagem (T-171): mostra no caminhao uma peca (ou uma cor) ANTES de comprar/equipar, sem tocar no
## perfil nem no dinheiro. Guarda so a escolha temporaria; o palco (GarageStage.refresh_truck) pede a montagem
## "como ficaria" aqui. Sair do cartao/encaixe/aba chama clear() e o caminhao volta ao que esta equipado.
## Mecanica (motor, turbo, escape, upgrades) nao tem peca visivel: a previa dela continua sendo o texto do efeito.

## Peca em previa ("" = nenhuma). Substitui a peca instalada no MESMO encaixe.
var part_id: String = ""
## Cor em previa ("" = nenhuma; ex.: cor ainda travada por Fama).
var paint_hex: String = ""
## T-273: parte pintada na previa ("body" = carga | "cab" = cabine).
var paint_part: String = "body"
## T-282: posicao da segunda parte do teto em previa ("top" | "under"; "" = a do perfil ou POR CIMA).
var pos_override: String = ""
## T-352: a peca em previa e um deque no 2o nivel (em cima do deque instalado, lista da Segunda parte do teto).
var top: bool = false


func active() -> bool:
	return part_id != "" or paint_hex != ""


func clear() -> void:
	part_id = ""
	paint_hex = ""
	pos_override = ""
	top = false


## Mostra a peca `id` (a cor em previa sai: uma previa por vez). `on_top` = deque posto em cima do deque (T-352).
func set_part(id: String, on_top: bool = false) -> void:
	if id != part_id or on_top != top:
		pos_override = ""
	part_id = id
	top = on_top
	paint_hex = ""


## Deque que esta no 2o nivel agora ("" = nenhum ou nao cabe neste caminhao).
static func _top_now(gs: Node) -> String:
	return gs.top_id() if gs.stack_ok() else ""


## T-282: estilos das pecas que o caminhao mostra (os do perfil + a posicao em previa da segunda parte do teto).
## T-352: deque do 2o nivel em previa ganha "top" (e o de cima de agora perde).
func styles(gs: Node) -> Dictionary:
	var st: Dictionary = gs.part_styles()
	if part_id != "" and top:
		var res: Dictionary = st.duplicate(true)
		var now: String = _top_now(gs)
		if now != "" and now != part_id and res.has(now):
			var old: Dictionary = (res[now] as Dictionary).duplicate()
			old.erase("top")
			res[now] = old
		var mine: Dictionary = (res.get(part_id, {}) as Dictionary).duplicate()
		mine["top"] = true
		res[part_id] = mine
		return res
	if part_id == "" or pos_override == "":
		return st
	var out: Dictionary = st.duplicate(true)
	var one: Dictionary = (out.get(part_id, {}) as Dictionary).duplicate()
	one["pos"] = pos_override
	out[part_id] = one
	return out


func set_paint(hex: String, part: String = "body") -> void:
	paint_hex = hex.to_lower()
	paint_part = part if ProfileBuilds.is_kind(part) else "body"
	part_id = ""
	top = false


## Encaixe da peca em previa ("" sem peca).
func slot(gs: Node) -> String:
	var d: PartDef = gs.part(part_id) if part_id != "" else null
	return String(d.slot) if d != null else ""


## Pecas que o caminhao mostra: as instaladas, com a peca da previa no lugar da do mesmo encaixe.
func loadout(gs: Node) -> Array[PartDef]:
	var defs: Array[PartDef] = gs.installed_part_defs()
	var d: PartDef = gs.part(part_id) if part_id != "" else null
	if d == null:
		return defs
	var out: Array[PartDef] = []
	var now: String = _top_now(gs)
	if top:                                            # T-352: deque em cima do deque: sai o de cima de agora e o
		for x in defs:                                 # bau/cilindro (o 2o nivel e um so); o deque de baixo fica
			if String(x.slot) != RoofBox.SLOT and String(x.id) != now:
				out.append(x)
		out.append(d)
		return out
	var gone: Array = PartRules.conflicts_of(String(d.slot))   # T-272 etapa 3 (P9): a grade tira os frisos e vice-versa
	for x in defs:
		if x.slot != d.slot and not String(x.slot) in gone \
				and not (DeckStack.SLOT in gone and String(x.id) == now):   # T-352: bau/cilindro tira o deque de cima
			out.append(x)
	out.append(d)
	return out                                         # (farois auxiliares sem lugar no para-choque da previa: o
	                                                   #  caminhao nao os monta, FrontFit; a ficha avisa, AuxDrop)


## Cor que o caminhao mostra na CARGA (a da previa ou a do perfil).
func paint(gs: Node) -> Color:
	return _color(gs, "body")


## T-273: cor que o caminhao mostra na CABINE.
func cab_paint(gs: Node) -> Color:
	return _color(gs, "cab")


func _color(gs: Node, part: String) -> Color:
	if paint_hex != "" and paint_part == part:
		return Color(paint_hex)
	return Color(ProfileBuilds.paint_of(gs.profile, part))


## Depois de qualquer mudanca no perfil: previa que virou realidade (peca instalada, cor aplicada) ou que nao
## existe mais acaba sozinha. Devolve true se acabou.
func settle(gs: Node) -> bool:
	if part_id != "":
		var d: PartDef = gs.part(part_id)
		var done: bool = d == null
		if not done:
			done = _top_now(gs) == part_id if top else gs.installed_id(String(d.slot)) == part_id
		if done:
			part_id = ""
			top = false
			return true
	if paint_hex != "" and ProfileBuilds.paint_of(gs.profile, paint_part).to_lower() == paint_hex:
		paint_hex = ""
		return true
	return false
