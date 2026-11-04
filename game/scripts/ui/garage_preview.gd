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


func active() -> bool:
	return part_id != "" or paint_hex != ""


func clear() -> void:
	part_id = ""
	paint_hex = ""
	pos_override = ""


## Mostra a peca `id` (a cor em previa sai: uma previa por vez).
func set_part(id: String) -> void:
	if id != part_id:
		pos_override = ""
	part_id = id
	paint_hex = ""


## T-282: estilos das pecas que o caminhao mostra (os do perfil + a posicao em previa da segunda parte do teto).
func styles(gs: Node) -> Dictionary:
	var st: Dictionary = gs.part_styles()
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
	var gone: Array = PartRules.conflicts_of(String(d.slot))   # T-272 etapa 3 (P9): a grade tira os frisos e vice-versa
	for x in defs:
		if x.slot != d.slot and not String(x.slot) in gone:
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
		if d == null or gs.installed_id(String(d.slot)) == part_id:
			part_id = ""
			return true
	if paint_hex != "" and ProfileBuilds.paint_of(gs.profile, paint_part).to_lower() == paint_hex:
		paint_hex = ""
		return true
	return false
