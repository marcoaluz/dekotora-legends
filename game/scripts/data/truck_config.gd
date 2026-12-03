class_name TruckConfig
extends RefCounted
## Descricao serializavel de um caminhao (pecas com dano, motor, turbo, escape, sistemas) e a
## funcao que aplica isso a um TruckSim. Usada pelo perfil local (GameState) e pelo servidor
## (que monta os caminhoes dos jogadores a partir do que o perfil manda).
##
## descritor = {
##   "parts": [{"id": "fb_basic", "dur": 80.0, "broken": false}, ...],   # da mais externa para a interna
##   "engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std", "jake": false,
##   "systems": {"engine": 100.0, "steering": 100.0},
##   "body": "base",     # BodyDef (data/bodies/): massa vazia, comprimento, agilidade, torque; sem = caminhao padrao
##   "perf": {"tires": 3, "engine": 2, ...}   # T-600 (opcional): niveis da Oficina; no lugar de engine/turbo/escape/jake
## }

const OUTER_ORDER: Array[String] = ["front_bumper", "rear_bumper", "side_skirts", "fenders", "front_lip", "grille", "visor"]


static func part_def(id: String) -> PartDef:
	var path: String = "res://data/parts/%s.tres" % id
	return load(path) as PartDef if ResourceLoader.exists(path) else null


## Aplica o descritor a um TruckSim (massa, motor, pecas e dano). A carga sempre comeca nova.
static func apply(t: TruckSim, desc: Dictionary) -> void:
	var loadout: Array[Dictionary] = []
	var weight: float = 0.0
	var defs: Array = []
	for p in desc.get("parts", []):
		var d: PartDef = part_def(String(p["id"]))
		if d != null:
			defs.append({"def": d, "state": p})
	defs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ia: int = OUTER_ORDER.find(String((a["def"] as PartDef).slot))
		var ib: int = OUTER_ORDER.find(String((b["def"] as PartDef).slot))
		return (ia if ia >= 0 else 99) < (ib if ib >= 0 else 99))
	for entry in defs:
		var d: PartDef = entry["def"]
		var st: Dictionary = entry["state"]
		var sp: Dictionary = d.to_sim_part()
		sp["dur"] = float(st.get("dur", d.durability))
		sp["broken"] = bool(st.get("broken", false))
		if not bool(sp["broken"]):
			weight += float(sp["weight"])
		loadout.append(sp)
	t.loadout = loadout
	var eng: EngineDef = load("res://data/engines/%s.tres" % desc.get("engine", "eng_i6_std")) as EngineDef
	var tur: TurboDef = load("res://data/engines/%s.tres" % desc.get("turbo", "turbo_none")) as TurboDef
	var exh: ExhaustDef = load("res://data/engines/%s.tres" % desc.get("exhaust", "exh_std")) as ExhaustDef
	t.engine.configure(eng, tur, exh, bool(desc.get("jake", false)))
	var body: BodyDef = BodyDef.find(String(desc.get("body", "base")))
	t.base_mass = body.base_mass_kg if body != null else TruckSim.BASE_MASS
	t.length = body.length_m if body != null else Collision.LEN
	t.agility = body.agility if body != null else 1.0
	t.engine.body_torque = body.torque_mult if body != null else 1.0
	var default_cargo: float = body.default_cargo_kg if body != null else TruckSim.DEFAULT_CARGO
	t.engine_kg = eng.weight_kg if eng != null else 0.0
	t.set_mass(weight + t.engine_kg, float(desc.get("cargo_kg", default_cargo)))
	t.cargo_fragility = float(desc.get("cargo_fragility", 1.0))
	t.style_points = int(desc.get("style_points", 0))
	t.cargo_trait = String(desc.get("cargo_trait", "normal"))
	t.cargo_penalty = 0.0
	var sys: Dictionary = desc.get("systems", {})
	t.systems["engine"] = float(sys.get("engine", 100.0))
	t.systems["steering"] = float(sys.get("steering", 100.0))
	t.systems["cargo"] = 100.0
	t.refresh_damage_effects()
	PerfApply.apply(t, desc.get("perf", null))      # T-600: niveis da Oficina (sem "perf" = de fabrica, como antes)


## T-231: pecas da oficina que os bots sorteiam (para-choque traseiro com lanternas sempre; foguete em 1 de 3).
const BOT_REAR: Array[String] = ["rb_square_row", "rb_round_twin", "rb_square_grid", "rb_neon_rows", "rb_target", "rb_bullet"]
const BOT_ROCKET: Array[String] = ["rocket_round", "rocket_neon_dash", "rocket_led"]
## T-232: pinturas que os bots sorteiam (mural em 1 de 2, traseira em 1 de 2, teto em 1 de 4). Peso 0: so visual.
const BOT_MURAL: Array[String] = ["mural_nami_fuji", "mural_koi", "mural_tora_take", "mural_hoo", "mural_kabuki", "mural_men"]
const BOT_REAR_PAINT: Array[String] = ["rearpaint_koi", "rearpaint_noh", "rearpaint_kitsune", "rearpaint_tengu", "rearpaint_oni"]
const BOT_ROOF_PAINT: Array[String] = ["roofpaint_01", "roofpaint_03", "roofpaint_06", "roofpaint_09"]
## T-233: para-choque da frente (sempre; 1 em 5 fica com o basico), saia em 1 de 2, retrovisor em 1 de 3.
const BOT_FRONT: Array[String] = ["fb_fan_plate", "fb_fan_amber", "fb_fan_red", "fb_fan_stripe", "fb_box_amber", "fb_smooth_chrome",
		"fb_wrap_lamps", "fb_wrap_deck4"]   # T-264: 2 grandes (abas ate a roda)
const BOT_SKIRT: Array[String] = ["skirt_neon_twin", "skirt_neon_dash", "skirt_chrome_rails", "skirt_neon_green"]
const BOT_MIRROR: Array[String] = ["mirror_stay_l", "mirror_stay_frame", "mirror_stay_truss"]
## T-234: calota nova em 1 de 3 e grade nova em 1 de 4 (o resto do lote 5 fica so para o jogador).
const BOT_HUB: Array[String] = ["hub_led_ring", "hub_star_gold", "hub_neon_spinner"]
const BOT_GRILLE: Array[String] = ["grille_bars_led", "grille_honey_sun", "grille_slats_neon"]
## T-272 e4a: grades das cabines planas HAYATE e da americana (as de cima sao das cabines japonesas)
const BOT_GRILLE_FAMILY: Array[String] = ["grille_panel_louver", "grille_panel_neon", "grille_rad_chrome"]
## T-272 etapa 3 (P7 do Marco): o caminhao de fabrica ficou limpo (sem luzinhas, andons, neon), entao os bots ganham mais
## pecas da loja com luz: viseira sempre, deque em 2 de 3 e o contorno de LED do bau (teto + 2 lados) em 1 de 2. Pecas
## leves (35 a 55 kg cada; contornos 12 kg): so as que ja existem na loja, sem mudar preco nem formula.
const BOT_VISOR: Array[String] = ["visor_dash_long", "visor_twin_line", "visor_lamp_row", "visor_morse", "visor_split_bars",
		"visor_v_band"]
const BOT_DECK: Array[String] = ["deck_cap_trio", "deck_pods_round", "deck_pods_square", "deck_pods_long", "deck_led_panel"]
const BOT_BOXLIGHT: Array[String] = ["boxlight_dash_top", "boxlight_dash_r", "boxlight_dash_l"]


## Pecas de um bot pela semente (mesma semente = mesmas pecas no servidor e em todos os clientes). Com `body` (e `cab`),
## so as que cabem nesse caminhao (T-272 etapa 3: peca que nao cabe nao aparece nem pesa; ex.: contorno na cacamba).
static func bot_part_ids(seed_: int, body: String = "", cab: String = "") -> Array[String]:
	var all: Array[String] = _bot_pick(seed_)
	if body == "":
		return all
	var out: Array[String] = []
	for id in PartRules.fitting_ids(all, body, cab):     # T-398: bot nao estampa a lona (so o jogador escolhe isso)
		var pd: PartDef = part_def(id)
		if pd == null or not TarpSkin.takes(body, String(pd.slot)) or DeckStack.truck_data(body, cab).get("sockets", {}).has(
				String(AccessoryCatalog.get_instance().entry(pd.accessory_id).get("socket", ""))):
			out.append(id)
	for id in all:                                   # T-272 e4a (P15): grade da familia da cabine do bot
		if id in BOT_GRILLE and not id in out:
			var alt: Array[String] = PartRules.fitting_ids(BOT_GRILLE_FAMILY, body, cab)
			if not alt.is_empty():
				out.append(alt[(seed_ / 20) % alt.size()])
	return out


static func _bot_pick(seed_: int) -> Array[String]:
	var k: int = absi(seed_)
	var out: Array[String] = ["fb_basic" if k % 5 == 4 else BOT_FRONT[(k / 5) % BOT_FRONT.size()], BOT_REAR[k % BOT_REAR.size()]]
	if (k / 3) % 2 == 0:
		out.append(BOT_SKIRT[(k / 6) % BOT_SKIRT.size()])
	if k % 3 == 1:
		out.append(BOT_MIRROR[(k / 3) % BOT_MIRROR.size()])
	if k % 3 == 0:
		out.append(BOT_ROCKET[(k / 3) % BOT_ROCKET.size()])
	if k % 2 == 0:
		out.append(BOT_MURAL[(k / 2) % BOT_MURAL.size()])
	if (k / 2) % 2 == 0:
		out.append(BOT_REAR_PAINT[(k / 4) % BOT_REAR_PAINT.size()])
	if k % 4 == 1:
		out.append(BOT_ROOF_PAINT[(k / 4) % BOT_ROOF_PAINT.size()])
	if (k / 7) % 3 == 0:
		out.append(BOT_HUB[(k / 21) % BOT_HUB.size()])
	if (k / 5) % 4 == 2:
		out.append(BOT_GRILLE[(k / 20) % BOT_GRILLE.size()])
	out.append(BOT_VISOR[(k / 11) % BOT_VISOR.size()])      # T-272 etapa 3 (P7)
	if (k / 13) % 3 != 0:
		out.append(BOT_DECK[(k / 39) % BOT_DECK.size()])
	if (k / 17) % 2 == 0:
		out.append_array(BOT_BOXLIGHT)
	return out


## T-272 (P5): `ids` + as pecas de fabrica do modelo `body` (BodyDef.factory_parts) cujo encaixe esta livre. O bot com
## baú rosa sem mural sorteado continua com a gueixa (antes ela era a textura de fabrica). Peso 0: so visual.
static func with_factory_parts(ids: Array[String], body: String) -> Array[String]:
	var bd: BodyDef = BodyDef.find(body)
	if bd == null or bd.factory_parts.is_empty():
		return ids
	var used: Dictionary = {}
	for id in ids:
		var d: PartDef = part_def(id)
		if d != null:
			used[String(d.slot)] = true
	var out: Array[String] = ids.duplicate()
	for pid in bd.factory_parts:
		var fd: PartDef = part_def(pid)
		if fd != null and not used.has(String(fd.slot)):
			out.append(pid)
	return out


## Descritor de bot com as pecas sorteadas pela semente (T-231); com `body`/`cab`, so as que cabem (T-272 etapa 3).
static func bot_descriptor(seed_: int, body: String = "", cab: String = "") -> Dictionary:
	var d: Dictionary = basic_descriptor()
	var parts: Array = []
	for id in bot_part_ids(seed_, body, cab):
		parts.append({"id": id})
	d["parts"] = parts
	return d


## Caminhao basico de bot (para-choques simples).
static func basic_descriptor() -> Dictionary:
	return {"parts": [{"id": "fb_basic"}, {"id": "rb_basic"}], "engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std", "jake": false,
		"systems": {"engine": 100.0, "steering": 100.0}}
