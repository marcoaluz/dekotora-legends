class_name PartRules
extends RefCounted
## T-272 etapa 3: regras de "a peca cabe neste caminhao?" e de encaixes que se excluem (grade x frisos frontais), sem
## arvore de cena nem rede. Usadas pelo GameState (cliente E servidor: compra/instalacao recusadas com motivo), pelos
## bots/rivais (pecas sorteadas que nao cabem ficam de fora: nem aparecem nem pesam) e pelos modelos salvos.
##
## Uma peca cabe quando: (1) nao e peca de fabrica de outro modelo (PartDef.factory_of); (2) a lista de cabines/modelos
## dela (PartDef.fit_cabs / fit_bodies; vazia = todos) aceita o caminhao; (3) se e peca da oficina com encaixe medido
## ("socket" no catalog.json), o caminhao tem esse encaixe (foguete/contorno/pinturas so em bau fechado, buzina sem lugar
## na americana, escada sem lugar no tanque com americana). Pecas classicas sem encaixe medido: sempre cabem.

## P9 do Marco (a): instalar um tira o outro (o outro continua comprado).
const EXCLUSIVE: Dictionary = {"grille": ["front_trim"], "front_trim": ["grille"],
	"roof_box": ["andon_top"]}                     # T-282: a segunda parte do teto ocupa o 2o nivel do deque
## Quando um perfil antigo tem os dois instalados, fica este (o outro vai para a garagem).
const KEEP_ON_CONFLICT: Array[String] = ["grille"]

## Encaixes medidos que so existem em bau fechado (motivo "so para bau fechado").
const BOX_ONLY_PREFIX: Array[String] = ["box_light_", "mural_", "rear_paint", "rocket_", "roof_paint", "cargo_sign"]   # T-339: placas do teto da carga


## Cabine usada para a regra (o Canter tem cabine fixa: "canter").
static func cab_of(body: String, cab: String) -> String:
	return String(TruckNode.FIXED_CAB.get(body, CabCatalog.normalize(cab)))


static func fits(d: PartDef, body: String, cab: String, installed: Dictionary = {}) -> bool:
	return reason_key(d, body, cab, installed) == ""


## Chave de i18n do motivo de nao caber ("" = cabe). Para "reason.factory_only" o argumento e o modelo (factory_of).
## `installed` (encaixe -> id; opcional): T-272 etapa 4a (P14 do Marco), os farois auxiliares so cabem se o para-choque
## instalado (ou o de fabrica, sem para-choque) tem lugar para eles.
static func reason_key(d: PartDef, body: String, cab: String, installed: Dictionary = {}) -> String:
	if d == null:
		return "reason.unavailable"
	if d.factory_of != "" and d.factory_of != body:
		return "reason.factory_only"
	if not d.fit_bodies.is_empty() and not body in d.fit_bodies:
		return "reason.unfit"
	if not d.fit_cabs.is_empty() and not cab_of(body, cab) in d.fit_cabs:
		return "reason.unfit_cab"                      # T-272 etapa 4a (P15): grade de outra familia de cabine
	var e: Dictionary = AccessoryCatalog.get_instance().entry(d.accessory_id)
	if not e.has("socket"):
		return ""
	var sock: String = String(e["socket"])
	var data: Dictionary = DeckStack.truck_data(body, cab)
	if (data.get("sockets", {}) as Dictionary).has(sock):
		if String(e.get("fit", "")) == "aux" and not aux_room(data, String(installed.get("front_bumper", "")), cab_of(body, cab)):
			return "reason.unfit_bumper"
		if String(e.get("fit", "")) == "aux" and lip_blocks_aux(installed, cab_of(body, cab)):
			return "reason.unfit_bumper_lip"            # T-281: extensao no para-choque de fabrica tira o lugar
		if UnderglowFit.handles(e) and not UnderglowFit.has_room(data):
			return "reason.unfit"                       # T-291: neon de chao sem trecho livre entre as rodas
		if String(d.slot) == RoofBox.SLOT and not RoofBox.fits_with_deck(body, cab, String(installed.get("andon", "")), String(d.id)):
			return "reason.unfit_stack"                 # T-282: alto demais com o deque instalado (nem por cima nem por baixo)
		return ""
	if sock == "front_trim":
		return "reason.unfit_trim"
	if String(e.get("fit", "")) == PaintFit.FIT and TarpSkin.takes(body, String(d.slot)):
		if TarpSkin.needs_cover(body, String(d.slot)) and String(installed.get("dump_cover", "")) == "":
			return "reason.needs_dump_tarp"            # T-398: na cacamba o teto vai em cima da lona (Lona da cacamba)
		return ""                                      # T-398: Lona verde/graneleira: a pintura vai NA LONA
	if (sock.begins_with("mural_") or sock == "rear_paint") and (data.get("sockets", {}) as Dictionary).has("gate_r"):
		return "reason.use_gates"                      # T-283 (D3): na graneleira/lona a imagem vai nas Tampas
	for p in BOX_ONLY_PREFIX:
		if sock.begins_with(p):
			return "reason.unfit_box"
	if sock.begins_with("horn_"):
		return "reason.unfit_horn"
	return "reason.unfit"


## So os ids que existem e cabem neste caminhao (bots e rivais), na mesma ordem.
static func fitting_ids(ids: Array, body: String, cab: String) -> Array[String]:
	var out: Array[String] = []
	for id in ids:
		var d: PartDef = TruckConfig.part_def(String(id))
		if d != null and fits(d, body, cab):
			out.append(String(id))
	return out


## Encaixes que saem quando uma peca entra em `slot`.
static func conflicts_of(slot: String) -> Array:
	return EXCLUSIVE.get(slot, []) as Array


## Tira de `installed` (encaixe -> id) os encaixes que nao podem ficar juntos. `kept` = o que acabou de entrar (fica);
## sem ele, fica o de KEEP_ON_CONFLICT. Devolve true se tirou algo. O que sai continua comprado.
static func drop_conflicts(installed: Dictionary, kept: String = "") -> bool:
	var changed: bool = false
	if kept != "":
		for s in conflicts_of(kept):
			if installed.has(s):
				installed.erase(s)
				changed = true
		return changed
	for keep in KEEP_ON_CONFLICT:
		if installed.has(keep):
			for s in conflicts_of(keep):
				if installed.has(s):
					installed.erase(s)
					changed = true
	return changed


# ----------------------------------------------------------------------------- farois auxiliares (T-272 etapa 4a, P14)

static var _stock_room: Dictionary = {}           # modelo -> bool (para-choque de fabrica tem lugar?)


## O para-choque `bumper_id` (PartDef id; "" = o de fabrica) tem lugar para farois auxiliares neste caminhao? Peca:
## campo `aux_room` do catalogo = cabines com lugar (tools_dev/front_t272.gd + tools/apply_aux_room_t272.py); de fabrica: a mesma
## conta do jogo sobre a frente medida (FrontShape.aux_place com o menor farol; T-281: frente, embaixo ou apertada).
static func aux_room(data: Dictionary, bumper_id: String, cab: String = "") -> bool:
	if bumper_id != "":
		var bd: PartDef = TruckConfig.part_def(bumper_id)
		if bd != null:                               # (lista das cabines onde ha lugar)
			var room: Variant = AccessoryCatalog.get_instance().entry(bd.accessory_id).get("aux_room", [])
			return cab in (room as Array) if room is Array else bool(room)
	var key: String = String(data.get("model", ""))
	if not _stock_room.has(key):
		_stock_room[key] = not FrontShape.aux_place(BumperFace.stock(data), FrontShape.AUX_R_MIN, FrontShape.aux_cap(data), FrontShape.aux_x_cap(data)).is_empty()
	return bool(_stock_room[key])


## T-281: a extensao instalada no para-choque de FABRICA (sem para-choque comprado) tira o lugar dos farois nesta cabine?
## (catalogo `aux_stock_block` da extensao = cabines; tools_dev/front_t272.gd + tools/apply_aux_room_t272.py)
static func lip_blocks_aux(installed: Dictionary, cab: String) -> bool:
	if String(installed.get("front_bumper", "")) != "":
		return false
	var lip: String = String(installed.get("front_lip", ""))
	if lip == "":
		return false
	var ld: PartDef = TruckConfig.part_def(lip)
	if ld == null:
		return false
	return cab in (AccessoryCatalog.get_instance().entry(ld.accessory_id).get("aux_stock_block", []) as Array)


## Tira de `installed` o que deixou de caber por causa de outra peca (farois auxiliares sem lugar no para-choque novo).
## Devolve os encaixes tirados (a peca continua comprada).
static func drop_dependents(installed: Dictionary, body: String, cab: String) -> Array[String]:
	var out: Array[String] = []
	var aux: String = String(installed.get("aux_lights", ""))
	if aux != "":
		var d: PartDef = TruckConfig.part_def(aux)
		if d != null and reason_key(d, body, cab, installed) in ["reason.unfit_bumper", "reason.unfit_bumper_lip"]:
			installed.erase("aux_lights")
			out.append("aux_lights")
	var roof: String = String(installed.get("roof_paint", ""))         # T-398: cacamba aberta: a pintura do teto da lona sai
	if roof != "" and TarpSkin.needs_cover(body, "roof_paint") and String(installed.get("dump_cover", "")) == "":
		installed.erase("roof_paint")
		out.append("roof_paint")
	var box: String = String(installed.get(RoofBox.SLOT, ""))         # T-282: deque novo que nao combina com a peca do teto
	if box != "":
		var bd: PartDef = TruckConfig.part_def(box)
		if bd != null and reason_key(bd, body, cab, installed) == "reason.unfit_stack":
			installed.erase(RoofBox.SLOT)
			out.append(RoofBox.SLOT)
	return out
