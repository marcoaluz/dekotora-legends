class_name Contracts
extends RefCounted
## Contratos do Mercado de fretes (codigo puro, sem tela: roda nos testes).
## Um contrato = trecho (RouteDef) + origem/destino (cidades do trecho) + tipo de carga (CargoDef) + peso + valor.
## Regras (docs/DECISOES.md):
## - capacidade do bau (BodyDef.capacity_t): Canter 4 t, leve 6 t, medio 12 t, longo 16 t (mais pesado nao pode ser aceito);
## - valor = frete do trecho x multiplicador da carga x (0,8 + 0,6 x peso relativo na faixa da carga), de 50 em 50;
## - o peso entra na massa do caminhao na corrida (mais pesado = mais lento) e a fragilidade multiplica o dano na carga;
## - o quadro e sorteado com semente: muda ao concluir um frete ou ao tocar ATUALIZAR;
## - tipo de carroceria (T-145, CargoDef.needs x BodyDef.cargo_kind): eletronicos, refrigerados e louca so no bau
##   fechado; graos e brita (granel) so na graneleira; madeira, aco e pecas industriais em qualquer uma.
## - T-513: o contrato corre numa ROTA DE FRETE ("froute" = id de FreightRouteDef, r01..r10) do seu trecho ("route"
##   continua = o trecho base: Fama, rival, cidades, cansaco e recordes nao mudam); o prazo sai do tempo de referencia da
##   rota (musica + 2 s) x 1,2 (perecivel x 0,8).
## - T-518: a rota NAO e mais sorteada: o quadro traz so as cargas (as mesmas, mesma semente) e o jogador escolhe a rota
##   no mercado; `with_route` devolve o contrato com a rota escolhida (e o prazo dela). A economia nao muda (o valor nao
##   depende da rota; continuam 2 contratos por trecho).

const CAPACITY_T: Dictionary = {"leve": 6.0, "base": 12.0, "longo": 16.0, "canter": 4.0, "graneleira": 14.0}   # reserva (sem data/bodies)
const PER_ROUTE: int = 2                     # contratos por trecho liberado
const CARGO_DIR := "res://data/cargo/"
const PERISHABLE_DEADLINE: float = 0.8       # perecivel: prazo 20% menor


static func capacity_t(body: String) -> float:
	var d: BodyDef = BodyDef.find(body)
	return d.capacity_t if d != null else float(CAPACITY_T.get(body, 12.0))


## Tipo de carroceria do modelo: &"box" (bau fechado) ou &"open" (graneleira).
static func body_kind(body: String) -> StringName:
	var d: BodyDef = BodyDef.find(body)
	return d.cargo_kind if d != null else &"box"


## O que a carga exige (&"any", &"box" ou &"open"); contrato salvo antes da T-145 nao tem "needs": vem do CargoDef.
static func needs_of(contract: Dictionary) -> StringName:
	if contract.has("needs"):
		return StringName(String(contract["needs"]))
	var path: String = CARGO_DIR + String(contract.get("cargo", "")) + ".tres"
	var cargo: CargoDef = load(path) as CargoDef if contract.has("cargo") and ResourceLoader.exists(path) else null
	return cargo.needs if cargo != null else &"any"


## Carroceria que falta para levar a carga: &"" (serve), &"box" (precisa de bau) ou &"open" (precisa de graneleira).
static func missing_body(contract: Dictionary, body: String) -> StringName:
	var need: StringName = needs_of(contract)
	return &"" if need == &"any" or need == body_kind(body) else need


## Cabe no modelo (tipo de carroceria e peso)? Nao olha o rival (GameState.contract_block_reason).
static func fits(contract: Dictionary, body: String) -> bool:
	return missing_body(contract, body) == &"" and float(contract.get("weight_t", 0.0)) <= capacity_t(body)


static func _cargo_fits(cargo: CargoDef, body: String, cap: float) -> bool:
	return cargo.weight_min_t <= cap and (cargo.needs == &"any" or cargo.needs == body_kind(body))


static func all_cargos() -> Array[CargoDef]:
	var out: Array[CargoDef] = []
	for f in DirAccess.get_files_at(CARGO_DIR):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			out.append(load(CARGO_DIR + name) as CargoDef)
	out.sort_custom(func(a: CargoDef, b: CargoDef) -> bool: return String(a.id) < String(b.id))
	return out


static func reward(route: RouteDef, cargo: CargoDef, weight_t: float) -> int:
	var span: float = maxf(cargo.weight_max_t - cargo.weight_min_t, 0.001)
	var rel: float = clampf((weight_t - cargo.weight_min_t) / span, 0.0, 1.0)
	var v: float = float(route.freight) * cargo.pay_mult * (0.8 + 0.6 * rel)
	return int(round(v / 50.0)) * 50


## Gera o quadro: PER_ROUTE contratos para cada trecho liberado (sempre pelo menos um que caiba no modelo
## informado: peso e tipo de carroceria). Determinístico para a mesma semente. T-518: sem rota de frete (o jogador escolhe).
static func generate(seed_: int, routes: Array[RouteDef], unlocked: Callable, body: String) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var cargos: Array[CargoDef] = all_cargos()
	var cap: float = capacity_t(body)
	var out: Array[Dictionary] = []
	for r in routes:
		if not bool(unlocked.call(r)):
			continue
		for k in PER_ROUTE:
			var cargo: CargoDef = cargos[rng.randi() % cargos.size()]
			var hi: float = cargo.weight_max_t
			if k == 0:                                   # o primeiro de cada trecho sempre serve no modelo atual
				var tries: int = 0
				while not _cargo_fits(cargo, body, cap) and tries < 64:
					cargo = cargos[rng.randi() % cargos.size()]
					tries += 1
				if not _cargo_fits(cargo, body, cap):    # azar demais no sorteio: a primeira carga que serve
					for alt in cargos:
						if _cargo_fits(alt, body, cap):
							cargo = alt
							break
				hi =maxf(minf(hi, cap), cargo.weight_min_t)
			var w: float = snappedf(rng.randf_range(cargo.weight_min_t, hi), 0.5)
			var pl: PackedStringArray = r.places if r.places.size() >= 2 else PackedStringArray(["Origem", "Destino"])
			var a: int = rng.randi() % pl.size()
			var b: int = (a + 1 + rng.randi() % (pl.size() - 1)) % pl.size()
			out.append({
				"id": "%s_%d_%d" % [r.id, seed_ % 100000, k], "route": String(r.id),
				"origin": pl[a], "destination": pl[b], "cargo": String(cargo.id), "weight_t": w,
				"reward": reward(r, cargo, w), "fragility": cargo.fragility, "trait": String(cargo.trait_kind),
				"needs": String(cargo.needs),
				"deadline_s": roundf(r.deadline() * (PERISHABLE_DEADLINE if cargo.trait_kind == &"perishable" else 1.0)),
			})
	return out


## T-518: o contrato `c` do quadro corrido na rota de frete `froute_id` (escolha do jogador): uma COPIA com "froute" e o
## prazo da rota (perecivel x 0,8). Rota inexistente, sem musica ou de outro trecho = a copia sem rota (corre o trecho
## como antes, com o prazo do trecho). O quadro salvo nunca muda.
static func with_route(c: Dictionary, froute_id: String) -> Dictionary:
	var out: Dictionary = c.duplicate()
	out.erase("froute")
	var fr: FreightRouteDef = FreightRouteCatalog.find(froute_id)
	if fr == null or String(fr.route_id) != String(c.get("route", "")) or not fr.has_music():
		return out
	out["froute"] = froute_id
	out["deadline_s"] = fr.deadline(String(c.get("trait", "")) == "perishable")
	return out


## Descritor extra para a simulacao (TruckConfig.apply): massa e fragilidade da carga do contrato.
## T-354: prazo de um contrato do quadro. Um contrato guardado no perfil ANTES dos trechos ficarem mais longos traz o
## prazo do trecho curto (impossivel de cumprir): vale o maior entre o guardado e o do trecho de hoje. So leitura (o
## perfil nao muda); contrato sem trecho conhecido = o guardado.
static func deadline_of(c: Dictionary) -> float:
	var stored: float = float(c.get("deadline_s", 0.0))
	var fr: FreightRouteDef = freight_route_of(c)             # T-513: o prazo da rota de frete (musica de hoje)
	if fr != null and fr.has_music():
		return fr.deadline(String(c.get("trait", "")) == "perishable")
	var p: String = "res://data/routes/%s.tres" % String(c.get("route", ""))
	if String(c.get("route", "")) == "" or not ResourceLoader.exists(p):
		return stored
	var r: RouteDef = load(p) as RouteDef
	var k: float = PERISHABLE_DEADLINE if String(c.get("trait", "")) == "perishable" else 1.0
	return maxf(stored, roundf(r.deadline() * k))


## T-513: a rota de frete do contrato (null = contrato antigo, sem rota, ou rota apagada).
static func freight_route_of(c: Dictionary) -> FreightRouteDef:
	var id: String = String(c.get("froute", ""))
	return FreightRouteCatalog.find(id) if id != "" else null


static func sim_fields(contract: Dictionary) -> Dictionary:
	if contract.is_empty():
		return {}
	return {"cargo_kg": float(contract["weight_t"]) * 1000.0, "cargo_fragility": float(contract.get("fragility", 1.0)),
		"cargo_trait": String(contract.get("trait", "normal"))}
