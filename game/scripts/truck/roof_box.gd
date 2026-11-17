class_name RoofBox
extends RefCounted
## T-282 (pedido do Marco: "precisamos colocar a segunda parte do teto com bau ou cilindro ... podemos escolher se vai por
## cima ou por baixo"): pecas do lugar `roof_box` ("Segunda parte do teto", vai com a CABINE). Usam o encaixe do deque
## (`andon`) e o 2o nivel do deque (T-215, DeckStack/SocketSeat.place_upper):
##  - sem deque instalado: a peca fica no teto, assentada como um deque (SocketSeat.seat; nas planas HAYATE os baus esticam
##    ate o fim do teto, DeckTail);
##  - POR CIMA ("top", padrao): em cima do deque instalado (o deque continua no teto);
##  - POR BAIXO ("under"): a peca no teto e o deque em cima dela.
## A escolha e um estilo da peca comprada (`part_style.pos`, GameState.set_part_pos, acao de rede `set_part_pos`). Ocupa o
## 2o nivel: instalar tira a peca de cima do deque (andon_top) e vice-versa. Codigo puro (perfil, servidor, garagem,
## TruckNode e testes).

const SLOT := "roof_box"
const POS_TOP := "top"
const POS_UNDER := "under"
const POSITIONS: Array[String] = ["top", "under"]


static func is_roofbox(entry: Dictionary) -> bool:
	return entry.has("roofbox")


## Posicao escolhida no estilo da peca ("top" sem escolha).
static func pos_of(style: Dictionary) -> String:
	return POS_UNDER if String(style.get("pos", "")) == POS_UNDER else POS_TOP


## POR CIMA possivel: o deque aceita peca em cima (ou a leva em pes, T-450 RoofPerch) e a pilha cabe no caminhao.
static func top_ok(data: Dictionary, deck_acc: String, box_acc: String) -> bool:
	if deck_acc == "":
		return false
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	if not DeckStack.accepts_top(deck_acc) and not RoofPerch.applies(cat.entry(deck_acc), cat.entry(box_acc)):
		return false
	return DeckStack.fits(data, deck_acc, box_acc)


## T-450: por que a posicao `pos` NAO vale com este deque ("" = vale). Chaves de texto da garagem:
## no_deck (sem deque frontal), top_shape (o deque nao leva nada em cima), too_tall (passa da altura maxima do caminhao),
## under_shape (o deque nao vai em cima da peca).
static func why_not(data: Dictionary, deck_acc: String, box_acc: String, pos: String) -> String:
	if deck_acc == "":
		return "no_deck"
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	var de: Dictionary = cat.entry(deck_acc)
	var be: Dictionary = cat.entry(box_acc)
	if pos == POS_TOP:
		if top_ok(data, deck_acc, box_acc):
			return ""
		if not DeckStack.accepts_top(deck_acc) and not RoofPerch.applies(de, be):
			return "top_shape"
		return "too_tall"
	if under_ok(data, deck_acc, box_acc):
		return ""
	var lo: Dictionary = SocketSeat.stack_info(be)
	if CrestStack.is_crest(de) or (not lo.is_empty() and bool(lo.get("base", false)) and not SocketSeat.stack_info(de).is_empty()):
		return "too_tall"
	return "under_shape"


## POR BAIXO possivel: o deque cabe em cima da peca.
static func under_ok(data: Dictionary, deck_acc: String, box_acc: String) -> bool:
	return deck_acc != "" and DeckStack.fits(data, box_acc, deck_acc)


## Como fica montado: {lower, upper (acc ids; upper "" sem deque), pos (a que vale de fato)} ou {} (nao cabe com este
## deque). A posicao pedida vale se couber; senao a outra (o deque que nao aceita nada em cima leva a peca por baixo).
static func arrange(data: Dictionary, deck_acc: String, box_acc: String, pos: String) -> Dictionary:
	if box_acc == "":
		return {}
	if deck_acc == "":
		return {"lower": box_acc, "upper": "", "pos": pos}
	var order: Array[String] = [POS_TOP, POS_UNDER]
	if pos == POS_UNDER:
		order.reverse()
	for p in order:
		if p == POS_TOP and top_ok(data, deck_acc, box_acc):
			return {"lower": deck_acc, "upper": box_acc, "pos": POS_TOP}
		if p == POS_UNDER and under_ok(data, deck_acc, box_acc):
			return {"lower": box_acc, "upper": deck_acc, "pos": POS_UNDER}
	return {}


## A peca do teto cabe junto com o deque `deck_id` (PartDef id; "" = sem deque) neste caminhao?
static func fits_with_deck(body: String, cab: String, deck_id: String, box_id: String) -> bool:
	if deck_id == "":
		return true
	var dd: PartDef = TruckConfig.part_def(deck_id)
	var bd: PartDef = TruckConfig.part_def(box_id)
	if dd == null or bd == null:
		return true
	return not arrange(DeckStack.truck_data(body, cab), dd.accessory_id, bd.accessory_id, POS_TOP).is_empty()


## Papeis na montagem (TruckNode.apply_loadout): de `defs`, qual e a peca do teto, qual o deque e quem vai no 2o nivel.
## Devolve {box: PartDef|null, deck: PartDef|null, upper: PartDef|null (vai por place_upper), skip: PartDef|null (nao monta)}.
static func roles(defs: Array[PartDef], styles: Dictionary, data: Dictionary) -> Dictionary:
	var out: Dictionary = {"box": null, "deck": null, "upper": null, "skip": null, "pos": ""}
	for d in defs:
		if String(d.slot) == SLOT:
			out["box"] = d
		elif String(d.slot) == DeckStack.LOWER_SLOT and not bool((styles.get(String(d.id), {}) as Dictionary).get("top", false)):
			out["deck"] = d
	var box: PartDef = out["box"]
	if box == null:
		return out
	var deck: PartDef = out["deck"]
	var pos: String = pos_of(styles.get(String(box.id), {}))
	var arr: Dictionary = arrange(data, deck.accessory_id if deck != null else "", box.accessory_id, pos)
	if arr.is_empty():
		out["skip"] = box                            # (descritor de outro jogador com um deque que nao combina)
		return out
	out["pos"] = String(arr["pos"])
	if deck != null:
		out["upper"] = box if String(arr["pos"]) == POS_TOP else deck
	return out
