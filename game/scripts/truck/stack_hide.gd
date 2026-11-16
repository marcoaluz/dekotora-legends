class_name StackHide
extends RefCounted
## T-428 (T-408 fatia 3a, opcao b do Marco): o protetor perfurado do escapamento de fabrica da cacamba (tubo `mesh_perf`,
## 2 aneis e a ponta cromada, todos mais largos que o escapamento) sai quando ha escapamento alto da oficina NAQUELE
## ponto: a peca substitui o escapamento de fabrica (como o espelho, o para-lama e o para-choque traseiro de fabrica).
## Caixas medidas no Blender (`blender/scripts/lib/t428_measure.py`, `hide_parts` dos encaixes exhaust_stacks_r/l, so na
## cacamba com cabine chata, americana e HAYATE; na JAC e na curta o escapamento alto fica na frente do protetor).
## Codigo puro de dados: o TruckNode junta as caixas no `FrameFit.hide_stock`.

const SLOT: String = "exhaust_stacks"


## Ha escapamento alto montado nesta lista de pecas (as de fabrica de outro modelo nao contam)?
static func wants(defs: Array[PartDef], body: String) -> bool:
	for d in defs:
		if String(d.slot) == SLOT and (d.factory_of == "" or d.factory_of == body):
			return true
	return false


## Junta as caixas (e o material de cada uma) do protetor de fabrica, se `has_part`.
static func add_hidden(data: Dictionary, has_part: bool, boxes: Array[AABB], mats: Array[String]) -> void:
	if not has_part:
		return
	for side in ["r", "l"]:
		var s: Dictionary = TruckSockets.socket(data, SLOT + "_" + String(side))
		for d in s.get("hide_parts", []):
			boxes.append(TruckSockets.aabb_of(d["b"]))
			mats.append(String(d.get("m", "")).trim_prefix("truck_"))
