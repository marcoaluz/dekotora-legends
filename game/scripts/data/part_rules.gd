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
const EXCLUSIVE: Dictionary = {"grille": ["front_trim"], "front_trim": ["grille"]}
## Quando um perfil antigo tem os dois instalados, fica este (o outro vai para a garagem).
const KEEP_ON_CONFLICT: Array[String] = ["grille"]

## Encaixes medidos que so existem em bau fechado (motivo "so para bau fechado").
const BOX_ONLY_PREFIX: Array[String] = ["box_light_", "mural_", "rear_paint", "rocket_", "roof_paint"]


## Cabine usada para a regra (o Canter tem cabine fixa: "canter").
static func cab_of(body: String, cab: String) -> String:
	return String(TruckNode.FIXED_CAB.get(body, CabCatalog.normalize(cab)))


static func fits(d: PartDef, body: String, cab: String) -> bool:
	return reason_key(d, body, cab) == ""


## Chave de i18n do motivo de nao caber ("" = cabe). Para "reason.factory_only" o argumento e o modelo (factory_of).
static func reason_key(d: PartDef, body: String, cab: String) -> String:
	if d == null:
		return "reason.unavailable"
	if d.factory_of != "" and d.factory_of != body:
		return "reason.factory_only"
	if not d.fit_bodies.is_empty() and not body in d.fit_bodies:
		return "reason.unfit"
	if not d.fit_cabs.is_empty() and not cab_of(body, cab) in d.fit_cabs:
		return "reason.unfit"
	var e: Dictionary = AccessoryCatalog.get_instance().entry(d.accessory_id)
	if not e.has("socket"):
		return ""
	var sock: String = String(e["socket"])
	if (DeckStack.truck_data(body, cab).get("sockets", {}) as Dictionary).has(sock):
		return ""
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
