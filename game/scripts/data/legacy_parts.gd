class_name LegacyParts
extends RefCounted
## T-389 (decisao 1 do Marco, opcao a): migracao das pecas classicas que sairam da loja COM substituta da oficina
## (RetiredParts.T389). Contas puras sobre o Dictionary do perfil (sem arvore de cena, sem rede, sem arquivo): o
## GameState chama ao carregar o perfil (cliente) e ao adotar o perfil de um jogador (servidor), e faz o backup antes.
##
## O que faz (idempotente; rodar de novo nao muda nada):
##  1. Toda montagem do perfil (a em uso "installed", as guardadas "builds" de cada cabine/carga e os modelos salvos
##     "presets") troca a classica pela substituta (substitute(): a que deixa o caminhao com a mesma cara; nenhuma =
##     a 1a, que fica guardada como qualquer peca que nao cabe, P19).
##  2. A substituta entra de graca no perfil onde ela ficou montada (em uso ou guardada) e nos modelos salvos de uma
##     classica que o jogador tinha. Sem isso a montagem teria peca que o jogador nao tem.
##  3. Cada classica que o jogador tinha sai de "owned" e devolve o PRECO CHEIO de loja (o perfil nao guarda quanto foi
##     pago; mesma regra da T-215/T-272). O modo das luzes escolhido nela passa para a substituta.
##  4. Registro no perfil (KEY): o que foi devolvido (id -> ienes), dado e trocado. Uma classica que ja esta no registro
##     nunca paga de novo, mesmo se voltar ao perfil (copia antiga vinda da rede, por exemplo).
##  5. Aviso discreto da garagem (NOTICE): total devolvido e quantas trocas, mostrado uma vez.
## Nao cria regra de economia: o reembolso e o preco do .tres, como nas retiradas anteriores.

const KEY := "legacy_t389"
const NOTICE := "legacy_notice"


## O perfil tem alguma classica da T-389 (em "owned" ou em qualquer montagem)? Usado para decidir o backup.
static func needs(p: Dictionary) -> bool:
	for id in (p.get("owned", {}) as Dictionary).keys():
		if RetiredParts.has_substitute(String(id)):
			return true
	for ctx in _contexts(p):
		for slot in (ctx["inst"] as Dictionary).keys():
			if RetiredParts.has_substitute(String((ctx["inst"] as Dictionary)[slot])):
				return true
	return false


## Substituta de `id` neste caminhao (`body`/`cab`; "" = sem caminhao conhecido = a 1a da lista). O caminhao fica com
## a MESMA cara: se a classica aparecia nele, vale a 1a substituta que cabe; se ela estava so guardada (nao cabia, ex.:
## grade de cabine japonesa na HAYATE), vale a 1a que tambem nao cabe (continua guardada, nao aparece do nada). Sem
## nenhuma assim = a 1a. "" se `id` nao e classica da T-389 ou se nenhuma substituta existe nos dados.
static func substitute(id: String, body: String = "", cab: String = "") -> String:
	var first: String = ""
	var old: PartDef = TruckConfig.part_def(id)
	var want: bool = old == null or body == "" or PartRules.fits(old, body, cab)
	for s in RetiredParts.T389.get(id, []) as Array:
		var d: PartDef = TruckConfig.part_def(String(s))
		if d == null or RetiredParts.has(String(s)):
			continue
		if first == "":
			first = String(s)
		if body == "" or PartRules.fits(d, body, cab) == want:
			return String(s)
	return first


## Aplica a migracao. Devolve {"changed", "refund", "granted": [ids], "swapped": {velha: nova}}.
static func migrate(p: Dictionary) -> Dictionary:
	var out: Dictionary = {"changed": false, "refund": 0, "granted": [], "swapped": {}}
	if not (p.get("owned", null) is Dictionary):
		return out
	var owned: Dictionary = p["owned"] as Dictionary
	var ledger: Dictionary = p.get(KEY, {}) as Dictionary if p.get(KEY, null) is Dictionary else {}
	var refunded: Dictionary = ledger.get("refunded", {}) as Dictionary if ledger.get("refunded", null) is Dictionary else {}
	var grant: Array[String] = []
	var swaps: int = 0
	# 1. montagens: troca pela substituta
	for ctx in _contexts(p):
		var inst: Dictionary = ctx["inst"] as Dictionary
		for slot in inst.keys():
			var old: String = String(inst[slot])
			if not RetiredParts.has_substitute(old):
				continue
			var nid: String = substitute(old, String(ctx["body"]), String(ctx["cab"]))
			if nid == "":
				inst.erase(slot)                     # (dados sem nenhuma substituta: so tira, como a T-272)
			else:
				inst[slot] = nid
				(out["swapped"] as Dictionary)[old] = nid
				var give: bool = bool(ctx["mounted"]) or owned.has(old)
				if give and not nid in grant:
					grant.append(nid)
			swaps += 1
			out["changed"] = true
	# 2. substitutas de graca
	for nid in grant:
		if owned.has(nid):
			continue
		var nd: PartDef = TruckConfig.part_def(nid)
		if nd == null:
			continue
		owned[nid] = {"dur": nd.durability, "broken": false, "scratch": 0.0}
		(out["granted"] as Array).append(nid)
		out["changed"] = true
	# 3. reembolso das classicas que o jogador tinha (uma vez so por peca)
	var styles: Dictionary = p.get("part_style", {}) as Dictionary if p.get("part_style", null) is Dictionary else {}
	var refund: int = 0
	for id in owned.keys():
		var sid: String = String(id)
		if not RetiredParts.has_substitute(sid):
			continue
		if not refunded.has(sid):
			var d: PartDef = TruckConfig.part_def(sid)
			var price: int = d.price if d != null else 0
			refunded[sid] = price
			refund += price
		var st: Variant = styles.get(sid, null)
		var nid2: String = String((out["swapped"] as Dictionary).get(sid, substitute(sid)))
		if st is Dictionary and (st as Dictionary).has(PartLights.KEY) and nid2 != "" and owned.has(nid2):
			var ns: Dictionary = styles.get(nid2, {}) as Dictionary if styles.get(nid2, null) is Dictionary else {}
			if not ns.has(PartLights.KEY):
				ns[PartLights.KEY] = (st as Dictionary)[PartLights.KEY]
				styles[nid2] = ns
		styles.erase(sid)
		owned.erase(id)
		out["changed"] = true
	if refund > 0:
		var key: String = "money_real" if p.has("money_real") else "money"   # modo de teste (T-268): o real fica la
		p[key] = int(p.get(key, 0)) + refund
		out["refund"] = refund
	if not bool(out["changed"]):
		return out
	# 4. registro e 5. aviso
	ledger["refunded"] = refunded
	ledger["total"] = int(ledger.get("total", 0)) + refund
	var given: Array = ledger.get("granted", []) as Array if ledger.get("granted", null) is Array else []
	for g in out["granted"] as Array:
		if not g in given:
			given.append(g)
	ledger["granted"] = given
	var sw: Dictionary = ledger.get("swapped", {}) as Dictionary if ledger.get("swapped", null) is Dictionary else {}
	sw.merge(out["swapped"] as Dictionary, true)
	ledger["swapped"] = sw
	ledger["v"] = 1
	p[KEY] = ledger
	if not styles.is_empty() or p.has("part_style"):
		p["part_style"] = styles
	var n: Dictionary = p.get(NOTICE, {}) as Dictionary if p.get(NOTICE, null) is Dictionary else {}
	n["refund"] = int(n.get("refund", 0)) + refund
	n["swapped"] = int(n.get("swapped", 0)) + swaps
	p[NOTICE] = n
	return out


## Montagens do perfil com o caminhao de cada uma: [{inst, body, cab, mounted}]. `mounted` = montagem do jogador (em
## uso ou guardada); modelo salvo = false. Cabine guardada: a carga atual; carga guardada: a cabine atual.
static func _contexts(p: Dictionary) -> Array:
	var body: String = String(p.get("body", "base"))
	var cab: String = String(p.get("cab", ""))
	var out: Array = []
	if p.get("installed", null) is Dictionary:
		out.append({"inst": p["installed"], "body": body, "cab": cab, "mounted": true})
	var builds: Variant = p.get("builds", null)
	if builds is Dictionary:
		for kind in (builds as Dictionary).keys():
			var all: Variant = (builds as Dictionary)[kind]
			if not (all is Dictionary):
				continue
			for k in (all as Dictionary).keys():
				var b: Variant = (all as Dictionary)[k]
				if b is Dictionary and (b as Dictionary).get("installed", null) is Dictionary:
					var is_cab: bool = String(kind) == ProfileBuilds.CAB
					out.append(_ctx((b as Dictionary)["installed"], is_cab, String(k), body, cab, true))
	var presets: Variant = p.get("presets", null)
	if presets is Dictionary:
		for kind in (presets as Dictionary).keys():
			var list: Variant = (presets as Dictionary)[kind]
			if not (list is Array):
				continue
			for pr in list as Array:
				if pr is Dictionary and (pr as Dictionary).get("installed", null) is Dictionary:
					var from: String = String((pr as Dictionary).get("from", ""))
					out.append(_ctx((pr as Dictionary)["installed"], String(kind) == ProfileBuilds.CAB, from, body, cab, false))
	return out


## Caminhao de uma montagem guardada/modelo salvo: `key` = cabine (is_cab) ou carga de onde ela e; "" = a atual. A
## montagem de cabine "canter" e a do Canter (cabine fixa: a carga tambem e o Canter).
static func _ctx(inst: Dictionary, is_cab: bool, key: String, body: String, cab: String, mounted: bool) -> Dictionary:
	if key == "":
		return {"inst": inst, "body": body, "cab": cab, "mounted": mounted}
	if is_cab:
		return {"inst": inst, "body": "canter" if key == "canter" else body, "cab": key, "mounted": mounted}
	return {"inst": inst, "body": key, "cab": cab, "mounted": mounted}
