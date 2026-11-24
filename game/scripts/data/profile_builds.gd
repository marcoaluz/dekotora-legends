class_name ProfileBuilds
extends RefCounted
## T-273: montagem POR CABINE e POR CARGA + modelos salvos (presets). Contas puras sobre o Dictionary do perfil
## (sem arvore de cena, sem rede); quem chama (GameState) confere posse/encaixe, grava e avisa a rede.
##
## Divisao (P17 do Marco): frente, teto da cabine, retrovisor, degraus, escada, escapamento do vao e buzina = CABINE;
## o resto (lateral, traseira, pinturas da carga, saias, para-lamas, calotas, LEDs/contornos do bau, foguete) = CARGA.
## Mecanica (motor, turbo, escape, buzina tocada), cores das pecas (part_style) e padrao das luzes ficam do perfil.
##
## Perfil (campos novos, todos opcionais; SAVE_VERSION continua 1):
##   "cab_paint": "#rrggbb"                       cor da cabine ("paint" = cor da carga, como antes)
##   "builds":  {"cab": {cab: build}, "body": {modelo: build}}   montagem guardada de cada cabine/carga que SAIU de uso
##   "presets": {"cab": [preset], "body": [preset]}             modelos salvos pelo jogador (ate MAX_PRESETS de cada)
##   build  = {"installed": {encaixe: id}, "paint": "#hex", "decals": [adesivos do lugar]}
##   preset = build + {"name": texto, "from": cabine/modelo de onde saiu}
## A montagem EM USO continua nos campos de sempre ("installed", "paint", "cab_paint", "decals"): o descritor de rede, a
## simulacao e a garagem nao mudam. "builds" so guarda as que nao estao no caminhao agora.

const CAB := "cab"
const BODY := "body"
const KINDS: Array[String] = [CAB, BODY]
## Encaixes da CABINE (o resto e da carga; encaixe novo cai na carga). `andon_top` = 2o nivel do deque (T-215).
const CAB_SLOTS: Array[String] = ["front_bumper", "front_lip", "grille", "front_trim", "front_ornament", "aux_lights", "plate_front",
	"mirror_stay", "interior", "int_seat", "int_wheel", "int_cluster", "int_console", "int_hang", "int_shift", "visor", "roof_lights", "roof_frame", "roof_ornament", "roof_wing", "andon", "andon_top", "roof_box",
	"horn", "steps", "ladder", "exhaust_stacks"]
## Lugares de adesivo da cabine (DecalCatalog.SLOTS); laterais e traseira sao da carga.
const CAB_DECALS: Array[String] = ["cab"]
const MAX_PRESETS: int = 10
## T-496: VIP +5 (VipState.extra_presets). Cancelled: the saved ones above the limit stay to see and load; new ones
## only after going back under the limit (a save with the SAME name replaces and still works).
const NAME_MAX: int = 24
const DEFAULT_PAINT := "#e9eef5"


static func kind_of_slot(slot: String) -> String:
	return CAB if slot in CAB_SLOTS else BODY


static func kind_of_decal(d: Variant) -> String:
	return CAB if d is Dictionary and String((d as Dictionary).get("slot", "")) in CAB_DECALS else BODY


static func is_kind(kind: String) -> bool:
	return kind in KINDS


static func valid_hex(v: Variant) -> bool:
	if not (v is String):
		return false
	var s: String = String(v)
	return s.length() == 7 and s.begins_with("#") and s.substr(1).is_valid_hex_number()


## Cria os campos novos num perfil antigo. A montagem em uso ("installed") NAO muda: ela passa a ser a montagem da
## cabine e da carga que estao no caminhao; as outras cabines/cargas comecam no padrao (sem montagem guardada).
## A cabine ganha a mesma cor da carga (o caminhao fica igual ao de antes). Idempotente. Devolve true se mudou algo.
static func migrate(p: Dictionary) -> bool:
	var changed: bool = false
	for field in ["builds", "presets"]:
		var cur: Variant = p.get(field, null)
		if not (cur is Dictionary):
			cur = {}
			p[field] = cur
			changed = true
		for k in KINDS:
			var want_list: bool = field == "presets"
			var v: Variant = (cur as Dictionary).get(k, null)
			if (want_list and not (v is Array)) or (not want_list and not (v is Dictionary)):
				(cur as Dictionary)[k] = [] if want_list else {}
				changed = true
	if not valid_hex(p.get("cab_paint", null)):
		p["cab_paint"] = String(p.get("paint", DEFAULT_PAINT)) if valid_hex(p.get("paint", null)) else DEFAULT_PAINT
		changed = true
	return changed


## Cor de uma parte no perfil.
static func paint_of(p: Dictionary, kind: String) -> String:
	if kind == CAB:
		return String(p.get("cab_paint", p.get("paint", DEFAULT_PAINT)))
	return String(p.get("paint", DEFAULT_PAINT))


static func set_paint(p: Dictionary, kind: String, hex: String) -> void:
	p["cab_paint" if kind == CAB else "paint"] = hex.to_lower()


## Montagem em uso de uma parte (copia): encaixes dela, cor e adesivos dela.
static func capture(p: Dictionary, kind: String) -> Dictionary:
	var inst: Dictionary = {}
	var src: Dictionary = p.get("installed", {}) as Dictionary
	for slot in src:
		if kind_of_slot(String(slot)) == kind:
			inst[String(slot)] = String(src[slot])
	var decals: Array = []
	for d in p.get("decals", []) as Array:
		if kind_of_decal(d) == kind:
			decals.append((d as Dictionary).duplicate(true))
	return {"installed": inst, "paint": paint_of(p, kind), "decals": decals}


## Poe a montagem `b` no lugar da parte `kind` em uso: encaixes da parte trocados (os da outra parte ficam), cor e
## adesivos da parte. `b.installed` ja deve vir filtrado (so pecas do jogador); encaixe de outra parte e ignorado.
static func put(p: Dictionary, kind: String, b: Dictionary) -> void:
	var inst: Dictionary = p.get("installed", {}) as Dictionary
	for slot in inst.keys():
		if kind_of_slot(String(slot)) == kind:
			inst.erase(slot)
	var bi: Dictionary = b.get("installed", {}) as Dictionary
	for slot in bi:
		if kind_of_slot(String(slot)) == kind:
			inst[String(slot)] = String(bi[slot])
	p["installed"] = inst
	var decals: Array = []
	for d in p.get("decals", []) as Array:
		if kind_of_decal(d) != kind:
			decals.append(d)
	for d2 in b.get("decals", []) as Array:
		if d2 is Dictionary and kind_of_decal(d2) == kind:
			decals.append((d2 as Dictionary).duplicate(true))
	p["decals"] = decals
	var hex: Variant = b.get("paint", null)
	if valid_hex(hex):
		set_paint(p, kind, String(hex))


## Montagem guardada de `id` (cabine ou modelo) ou null.
static func stored(p: Dictionary, kind: String, id: String) -> Variant:
	var all: Dictionary = (p.get("builds", {}) as Dictionary).get(kind, {}) as Dictionary
	return all.get(id, null)


static func store(p: Dictionary, kind: String, id: String, b: Dictionary) -> void:
	migrate(p)
	((p["builds"] as Dictionary)[kind] as Dictionary)[id] = b


# ---------------------------------------------------------------- modelos salvos

## Nome limpo para um modelo salvo (sem quebras de linha, sem ":" no comeco, no maximo NAME_MAX letras).
static func clean_name(name: String) -> String:
	var s: String = name.replace("\n", " ").replace("\t", " ").strip_edges()
	while s.contains("  "):
		s = s.replace("  ", " ")
	return s.substr(0, NAME_MAX).strip_edges()


static func presets(p: Dictionary, kind: String) -> Array:
	var all: Variant = p.get("presets", null)
	if not (all is Dictionary) or not ((all as Dictionary).get(kind, null) is Array):
		return []
	return (all as Dictionary)[kind] as Array


## Posicao do modelo salvo com esse nome (sem diferenca de maiusculas) ou -1.
static func find_preset(p: Dictionary, kind: String, name: String) -> int:
	var want: String = clean_name(name).to_lower()
	var list: Array = presets(p, kind)
	for i in list.size():
		if list[i] is Dictionary and String((list[i] as Dictionary).get("name", "")).to_lower() == want:
			return i
	return -1


## T-496: quantos modelos de cada parte o perfil pode guardar (10; VIP 15).
static func max_presets(p: Dictionary) -> int:
	return MAX_PRESETS + VipState.extra_presets(p)


## Motivo para nao poder salvar ("" = pode). Mesmo nome = substitui (nao conta no limite).
static func save_block(p: Dictionary, kind: String, name: String) -> String:
	if not is_kind(kind):
		return "kind"
	if clean_name(name) == "":
		return "name"
	if find_preset(p, kind, name) < 0 and presets(p, kind).size() >= max_presets(p):
		return "full"
	return ""


## Salva a montagem em uso da parte como modelo `name` (substitui o de mesmo nome). `from` = cabine/modelo atual.
static func save_preset(p: Dictionary, kind: String, name: String, from: String) -> bool:
	if save_block(p, kind, name) != "":
		return false
	migrate(p)
	var entry: Dictionary = capture(p, kind)
	entry["name"] = clean_name(name)
	entry["from"] = from
	var list: Array = (p["presets"] as Dictionary)[kind] as Array
	var i: int = find_preset(p, kind, name)
	if i >= 0:
		list[i] = entry
	else:
		list.append(entry)
	return true


static func delete_preset(p: Dictionary, kind: String, name: String) -> bool:
	var i: int = find_preset(p, kind, name)
	if i < 0:
		return false
	(presets(p, kind)).remove_at(i)
	return true


## Sugestao de nome ainda livre: "<base> 1", "<base> 2"...
static func suggest_name(p: Dictionary, kind: String, base: String) -> String:
	var b: String = clean_name(base).substr(0, NAME_MAX - 3)
	for n in range(1, 100):
		var s: String = "%s %d" % [b, n]
		if find_preset(p, kind, s) < 0:
			return s
	return b


## Separa "kind:resto" dos argumentos das acoes de rede (o nome pode ter ":"). Devolve ["", ""] se invalido.
static func split_arg(arg: String) -> PackedStringArray:
	var i: int = arg.find(":")
	if i <= 0:
		return PackedStringArray(["", ""])
	return PackedStringArray([arg.substr(0, i), arg.substr(i + 1)])
