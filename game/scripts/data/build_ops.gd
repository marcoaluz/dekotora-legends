class_name BuildOps
extends RefCounted
## T-273: operacoes de montagem por cabine/carga e dos modelos salvos que precisam das regras do GameState (posse da
## peca, encaixe no caminhao, Fama para a cor). `gs` = um GameState (o autoload ou o perfil de um jogador no servidor).
## As contas sobre o Dictionary do perfil ficam em ProfileBuilds. Nada aqui grava nem avisa a rede: o GameState faz.


## Cabine usada como chave da montagem: a mostrada no caminhao (o Canter tem cabine fixa: as pecas de cabine dele ficam
## na montagem "canter", e nao na da cabine escolhida para os outros modelos).
static func cab_key(gs: Node) -> String:
	var p: Dictionary = gs.profile
	var body: String = String(p.get("body", "base"))
	return String(TruckNode.FIXED_CAB.get(body, CabCatalog.normalize(p.get("cab", ""))))


## Montagem de fabrica: carga = pecas de fabrica do modelo que o jogador tem (gueixa do baú rosa) e a cor de fabrica
## dele; cabine = sem pecas, na cor de fabrica do modelo em uso (baús antigos: branco). `id` = modelo ou cabine.
static func default_build(gs: Node, kind: String, id: String) -> Dictionary:
	var inst: Dictionary = {}
	var body: String = id if kind == ProfileBuilds.BODY else String(gs.profile.get("body", "base"))
	var bd: BodyDef = BodyDef.find(body)
	if kind == ProfileBuilds.BODY and bd != null:
		for pid in bd.factory_parts:
			var d: PartDef = gs.part(pid)
			if d != null and gs.owns(pid):
				inst[String(d.slot)] = String(pid)
	var hex: String = bd.default_paint.to_lower() if bd != null and ProfileBuilds.valid_hex(bd.default_paint) else ProfileBuilds.DEFAULT_PAINT
	return {"installed": inst, "paint": hex, "decals": []}


## Copia da montagem so com as pecas que o jogador ainda tem (vendida/retirada some; continua guardada no modelo salvo).
static func owned_only(gs: Node, b: Dictionary) -> Dictionary:
	var out: Dictionary = b.duplicate(true)
	var inst: Dictionary = {}
	var src: Dictionary = b.get("installed", {}) as Dictionary
	for slot in src:
		var id: String = String(src[slot])
		if gs.part(id) != null and gs.owns(id) and not RetiredParts.has(id):
			inst[String(slot)] = id
	out["installed"] = inst
	return out


## Troca o caminhao para `body` + `cab`: guarda a montagem da cabine e da carga em uso e poe a guardada (ou a de
## fabrica) da parte que mudou. `fresh_body` = a carga comeca de fabrica mesmo que haja montagem guardada (compra).
## Nao grava.
static func switch_to(gs: Node, body: String, cab: String, fresh_body: bool = false) -> void:
	var p: Dictionary = gs.profile
	ProfileBuilds.migrate(p)
	var old_body: String = String(p.get("body", "base"))
	var old_cab: String = cab_key(gs)
	ProfileBuilds.store(p, ProfileBuilds.BODY, old_body, ProfileBuilds.capture(p, ProfileBuilds.BODY))
	ProfileBuilds.store(p, ProfileBuilds.CAB, old_cab, ProfileBuilds.capture(p, ProfileBuilds.CAB))
	p["body"] = body
	p["cab"] = CabCatalog.normalize(cab)
	if body != old_body or fresh_body:
		_put(gs, ProfileBuilds.BODY, body, fresh_body)
	if cab_key(gs) != old_cab:
		_put(gs, ProfileBuilds.CAB, cab_key(gs), false)


static func _put(gs: Node, kind: String, id: String, fresh: bool) -> void:
	var b: Variant = null if fresh else ProfileBuilds.stored(gs.profile, kind, id)
	var src: Dictionary = b as Dictionary if b is Dictionary else default_build(gs, kind, id)
	ProfileBuilds.put(gs.profile, kind, owned_only(gs, src))


# ---------------------------------------------------------------- cor, adesivos

## A cor pode ir no caminhao? Cores da loja (StyleCatalog) liberadas pela Fama, ou a cor de fabrica de um modelo do
## jogador (baú rosa, tanque...).
static func paint_allowed(gs: Node, hex: String) -> bool:
	if not ProfileBuilds.valid_hex(hex):
		return false
	for pp in StyleCatalog.PAINTS:
		if String(pp["hex"]).to_lower() == hex.to_lower():
			return gs.fame() >= int(pp["fame_required"])
	for k in BodyDef.BOT_POOL + ["canter"]:              # todos os modelos jogaveis
		var bd: BodyDef = BodyDef.find(String(k))
		if bd != null and bd.default_paint.to_lower() == hex.to_lower() and gs.body_owned(String(k)):
			return true
	return false


## Lista de adesivos limpa (um por lugar, campos conhecidos) ou null se invalida.
static func clean_decals(list: Variant) -> Variant:
	if not (list is Array) or (list as Array).size() > DecalCatalog.SLOTS.size():
		return null
	var out: Array = []
	var seen: Dictionary = {}
	for d in list as Array:
		if not (d is Dictionary):
			return null
		var dd: Dictionary = d
		var slot: String = String(dd.get("slot", ""))
		var id: String = String(dd.get("id", ""))
		if not slot in DecalCatalog.SLOTS or seen.has(slot) or id == "" or id.contains("/") or id.contains("\\"):
			return null
		seen[slot] = true
		var col: String = String(dd.get("color", DecalCatalog.COLORS[0]))
		out.append({"id": id, "slot": slot, "x": clampf(float(dd.get("x", 0.0)), -1.0, 1.0), "y": clampf(float(dd.get("y", 0.0)), -1.0, 1.0),
			"size": clampf(float(dd.get("size", 0.55)), 0.15, 1.1), "color": col if ProfileBuilds.valid_hex(col) else DecalCatalog.COLORS[0]})
	return out


# ---------------------------------------------------------------- modelos salvos

## O que carregar o modelo salvo faria, sem mudar nada:
## {"ok", "install": {encaixe: id}, "missing": [{"id", "why": gone|not_owned|unfit|locked|conflict}], "paint": hex (ou ""),
##  "decals": [...]}. So instala o que o jogador tem E cabe neste caminhao (P18); o resto vai para "missing".
static func plan(gs: Node, kind: String, name: String) -> Dictionary:
	var i: int = ProfileBuilds.find_preset(gs.profile, kind, name)
	if i < 0:
		return {"ok": false}
	var pr: Dictionary = ProfileBuilds.presets(gs.profile, kind)[i]
	var inst: Dictionary = {}
	var missing: Array = []
	var top: String = ""
	var src: Dictionary = pr.get("installed", {}) as Dictionary
	for slot in src:
		var id: String = String(src[slot])
		if ProfileBuilds.kind_of_slot(String(slot)) != kind:
			continue
		if String(slot) == DeckStack.SLOT:
			top = id
			continue
		var why: String = _why(gs, id)
		if why != "":
			missing.append({"id": id, "why": why})
		else:
			inst[String(slot)] = id
	for keep in PartRules.KEEP_ON_CONFLICT:            # T-272 etapa 3 (P9): grade e frisos nunca juntos (fica a grade)
		if inst.has(keep):
			for s in PartRules.conflicts_of(keep):
				if inst.has(s):
					missing.append({"id": String(inst[s]), "why": "conflict"})
					inst.erase(s)
	if top != "":
		var tw: String = _why(gs, top)
		var low: String = String(inst.get(DeckStack.LOWER_SLOT, ""))
		if tw == "" and (low == "" or not DeckStack.fits(gs.truck_sockets(), gs._acc_id(low), gs._acc_id(top))):
			tw = "unfit"
		if tw != "":
			missing.append({"id": top, "why": tw})
		else:
			inst[DeckStack.SLOT] = top
	var hex: String = String(pr.get("paint", ""))
	if hex != "" and not paint_allowed(gs, hex):
		missing.append({"id": "paint:" + hex, "why": "locked"})
		hex = ""
	var decals: Array = []
	var known: Array[String] = DecalCatalog.ids()
	for d in pr.get("decals", []) as Array:
		if d is Dictionary and ProfileBuilds.kind_of_decal(d) == kind:
			if String((d as Dictionary).get("id", "")) in known:
				decals.append((d as Dictionary).duplicate(true))
			else:
				missing.append({"id": "decal:" + String((d as Dictionary).get("id", "")), "why": "gone"})
	return {"ok": true, "name": String(pr.get("name", "")), "from": String(pr.get("from", "")), "install": inst,
		"missing": missing, "paint": hex, "decals": decals, "parts": src.size()}


static func _why(gs: Node, id: String) -> String:
	var d: PartDef = gs.part(id)
	if d == null or RetiredParts.has(id):
		return "gone"
	if not gs.owns(id):
		return "not_owned"
	if not gs.part_fits_truck(d):
		return "unfit"
	return ""


## Carrega o modelo salvo na parte `kind` em uso (troca as pecas dela pelas do modelo que dao; cor e adesivos dele).
## Devolve o plano (ver plan()). Nao grava.
static func load_preset(gs: Node, kind: String, name: String) -> Dictionary:
	var pl: Dictionary = plan(gs, kind, name)
	if not bool(pl.get("ok", false)):
		return pl
	var b: Dictionary = {"installed": pl["install"], "decals": pl["decals"]}
	if String(pl["paint"]) != "":
		b["paint"] = String(pl["paint"])
	ProfileBuilds.put(gs.profile, kind, b)
	return pl
