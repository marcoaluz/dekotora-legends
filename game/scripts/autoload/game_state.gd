extends Node
## GameState (autoload): perfil do jogador (dinheiro, Fama, pecas, montagem, dano, progresso),
## save em user://profile.json (escrita atomica) e as contas da garagem (preco, reparo, pesos).
## Fase 6 em diante: o servidor passa a ser a fonte; este arquivo vira cache (docs/MULTIPLAYER.md).

signal profile_changed
## Acao de perfil feita (compra, reparo...). A rede escuta e repassa ao servidor quando online.
signal action_performed(action: String, arg: String)
var _mute_actions: bool = false


func _act(action: String, arg: String) -> void:
	if not _mute_actions:
		action_performed.emit(action, arg)

const SAVE_PATH := "user://profile.json"
const START_MONEY: int = 50000
const REPAIR_FACTOR: float = 0.5                 # reparo = preco x %dano x 0,5  (BALANCEAMENTO)
const REPAINT_FACTOR: float = 0.3                # murais riscados: repintar = 30% do preco
const SYSTEM_REPAIR_PRICE: Dictionary = {"engine": 30000, "steering": 20000}   # suposicao: ver DECISOES
const DEFAULT_PARTS: Array[String] = ["fb_basic", "rb_basic"]
const SAVE_VERSION: int = 2                       # T-434: 2 = economia nova (profile.eco); o 1 migra (EcoProfile)

var profile: Dictionary = {}
var save_path: String = SAVE_PATH               # o servidor usa user://profiles/<codigo>.json
var backups_root: String = "user://backups/"     # T-389: backup do perfil antes de migracao que tira pecas (testes: outro)

# Preenchido pelo menu antes de iniciar uma corrida
var pending_route: RouteDef = null
var pending_contract: Dictionary = {}          # contrato aceito no Mercado (vazio = corrida sem contrato)
## T-354: clima escolhido na corrida rapida (RaceClimate: night, night_rain, day, dusk); "" = o da rota. So memoria;
## a Campanha e o Mercado nao usam (limpam ao preparar a corrida).
var pending_climate: String = ""
## T-354: a proxima corrida e a CORRIDA RAPIDA (trecho opcional em pending_route): 1 + 3 bots, sem rival, sem prazo,
## frete fixo, nao grava recorde nem encontro. So memoria.
var pending_quick: bool = false
var last_result: Dictionary = {}
## Last face-to-face opening shown ("route:rival", T-156): the same duel again = rematch = short version (memory only).
var last_duel_key: String = ""
## T-313: etapa da Campanha em andamento (null = corrida comum/frete) e o que a tela da Campanha mostra na volta
## (dialogo de depois e premio): {stage, won, reward}. So memoria.
var pending_stage: CampaignStageDef = null
var campaign_outro: Dictionary = {}
## T-314: teste rapido do editor de rivais {rival, level, time, intro_only, back}: a corrida usa esse rival/nivel, nao
## conta encontro e nao mexe no perfil (dinheiro, dano, recordes). So memoria; vazio = corrida normal.
var rival_test: Dictionary = {}

var _part_cache: Dictionary = {}
## T-485: Carreira > tempo de jogo. Only the game on a screen counts (never the server's profiles nor the tests).
var count_play_time: bool = false
var _play_mark: int = -1


func _ready() -> void:
	count_play_time = DisplayServer.get_name() != "headless" and not "--server" in OS.get_cmdline_user_args()
	_play_mark = Time.get_ticks_msec()
	load_profile()


## T-485: closing / leaving the app keeps the play time of this session (saved only when it is worth it).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if count_play_time and _play_mark >= 0 and Time.get_ticks_msec() - _play_mark > 20000 and not profile.is_empty():
			save_profile()


func _fold_play_time() -> void:
	if not count_play_time or _play_mark < 0:
		return
	var now: int = Time.get_ticks_msec()
	CareerStats.add_play_time(profile, float(now - _play_mark) / 1000.0)
	_play_mark = now


# ---------------------------------------------------------------- perfil

func new_profile() -> void:
	profile = {
		"version": SAVE_VERSION,
		"money": EcoGame.start_money(),                # T-434: 50.000 (curva_preco desligada) ou 20.000
		"fame": 0,
		"owned": {},                                   # id -> {dur, broken, scratch}
		"installed": {},                               # slot -> id
		"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std",
		"jake_brake": false, "sport_tires": false,
		"owned_mech": {"eng_i6_std": true, "turbo_none": true, "exh_std": true},   # motores/turbos/escapes/upgrades comprados
		"systems": {"engine": 100.0, "steering": 100.0},
		"paint": "#e9eef5",                            # cor da CARGA (T-273: a cabine tem "cab_paint")
		"cab_paint": "#e9eef5",
		"builds": {"cab": {}, "body": {}},             # T-273: montagem guardada de cada cabine/carga fora de uso
		"presets": {"cab": [], "body": []},            # T-273: modelos salvos (ProfileBuilds)
		"decals": [],                                  # adesivos: [{id, slot, x, y, size, color}]
		"light_pattern": "steady",
		"cab": CabCatalog.DEFAULT,                     # cabine do caminhao grande (CabCatalog.IDS)
		"routes_done": {},                             # id -> {best_time, best_position}
		"campaign": {"stages": {}, "rewarded": {}, "migrated": 1},   # T-313: CampaignProgress (nada a migrar)
		"player_code": _make_player_code(),
		ChromePaint.KEY: 1,                            # T-510: frisos/trilhos cromados ja nascem pintaveis (nada a migrar)
		FreightPlays.KEY: {"v": FreightPlays.VERSION, "routes": {}},   # T-518: rotas de frete ja jogadas (nada a migrar)
	}
	EcoProfile.ensure(profile)                         # T-434: tanque cheio, contadores do dia, relogio
	ProfileInfo.ensure(profile)                        # T-485: avatar, trocas de nome, campos reservados
	CareerStats.fresh(profile)                         # T-485: Carreira conta tudo desde o comeco
	Wallet.ensure(profile)                             # T-489: carteira (gemas 0, historico vazio)
	TutorialProgress.fresh(profile)                    # T-630: tutorial guiado ainda nao visto (nada a migrar)
	for id in DEFAULT_PARTS:
		var d: PartDef = part(id)
		if d != null:
			add_owned(d)
			profile["installed"][String(d.slot)] = id
	save_profile()
	profile_changed.emit()


func _make_player_code() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var letters: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code: String = ""
	for i in 8:
		code += letters[rng.randi_range(0, letters.length() - 1)]
	return code


func load_profile() -> void:
	if FileAccess.file_exists(save_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
		if parsed is Dictionary and int(parsed.get("version", 0)) in range(1, SAVE_VERSION + 1):   # T-434: o v1 migra
			profile = parsed
			migrate_profile()
			profile_changed.emit()
			return
	new_profile()


## Ajusta um perfil salvo por uma versao anterior do jogo (sem mudar `rev`): a cabine guardada pode ser uma das
## 4 feitas por codigo retiradas na T-129 (padrao, classica, aero, alta) -> a nova mais parecida (CabCatalog);
## o modelo guardado pode nao existir nesta versao (perfil de um jogo mais novo, id errado) -> baú medio; um contrato
## pendente salvo antes da T-145 ganha o campo "needs" (tipo de carroceria) a partir da carga.
## Devolve true se mudou algo. Chamado ao carregar o perfil e quando o servidor adota o perfil de um cliente.
func migrate_profile() -> bool:
	var changed: bool = false
	if EcoProfile.migrate(profile):                  # T-434: save v1 -> v2 (dinheiro, pecas e dano iguais; tanque cheio)
		changed = true
	if not DevAccess.allowed() and profile.has("money_real"):   # T-538: save que ficou em modo de teste volta ao dinheiro real
		profile["money"] = int(profile["money_real"])
		profile.erase("money_real")
		changed = true
	if ProfileInfo.ensure(profile):                  # T-485: perfil (avatar, trocas de nome, titulo/moldura reservados)
		changed = true
	if CareerStats.migrate(profile):                 # T-485: Carreira (versao propria `stats.schema`; o resto parte do zero)
		changed = true
	if Wallet.migrate(profile):                      # T-489: carteira de gemas (versao propria `wallet.schema`; 0 gemas)
		changed = true
	if ProfileBuilds.migrate(profile):               # T-273: montagem por cabine/carga; a atual fica com as em uso
		changed = true
	if LegacyParts.needs(profile):                   # T-389: classicas -> substitutas da oficina (antes de tudo que
		_backup_profile("t389")                      # filtra peca retirada), com backup do perfil como estava
		if bool(LegacyParts.migrate(profile)["changed"]):
			changed = true
	var old: Variant = profile.get("cab", null)
	var cab: String = CabCatalog.normalize(old)
	if not (old is String and String(old) == cab):
		profile["cab"] = cab
		changed = true
	var body: String = String(profile.get("body", "base"))
	if BodyDef.find(body) == null:                   # id que nao existe nesta versao
		profile["body"] = "base"
		changed = true
	elif not body_owned(body):                       # T-218: modelo pago que o perfil nao comprou (T-273: guarda a montagem dele)
		BuildOps.switch_to(self, "base", cab)
		changed = true
	if _retire_old_parts():                          # T-215: pecas antigas de teto sairam do jogo
		changed = true
	if _migrate_light_modes():                       # T-340: o padrao das luzes passou a ser de cada peca
		changed = true
	if ChromePaint.migrate(profile):                 # T-510: cor antiga nos frisos/trilhos cromados sai (devolvida)
		changed = true
	if _grant_factory_parts():                       # T-272: mural da gueixa para quem ja tinha o baú rosa
		changed = true
	if not (profile.get(CampaignProgress.KEY, null) is Dictionary and int((profile[CampaignProgress.KEY] as Dictionary).get("migrated", 0)) >= 1):
		for pid in CampaignProgress.migrate(profile, CampaignDef.main()):   # T-313: Campanha antiga -> etapas
			var pd: PartDef = part(pid)
			if pd != null and not owns(pid):
				add_owned(pd)
		changed = true
	for pid in CampaignProgress.late_rewards(profile):   # T-337: pinturas novas do chefe para quem ja o tinha vencido
		var ld: PartDef = part(pid)
		if ld != null and not owns(pid):
			add_owned(ld)
		changed = true
	for key in BossRewards.due(profile, CampaignDef.main()):   # T-397: premios de chefe (N vitorias contra ele)
		grant_boss_item(key)
		changed = true
	var st: Variant = profile.get("contracts", null)
	if st is Dictionary and (st as Dictionary).get("list", null) is Array:
		for c in (st as Dictionary)["list"]:
			if c is Dictionary and not (c as Dictionary).has("needs"):
				(c as Dictionary)["needs"] = String(Contracts.needs_of(c))
				changed = true
	if EngineSoundShop.sanitize(profile):            # T-506: som de motor que nao existe nesta versao = o padrao
		changed = true
	if FreightPlays.migrate(profile):                # T-518: rotas de frete ja jogadas (do historico de entregas, uma vez)
		changed = true
	if TutorialProgress.migrate(profile):            # T-630: save antigo com progresso = tutorial marcado como visto (legacy)
		changed = true
	if PerfRules.on() and PerfProfile.migrate(profile):   # T-600: Oficina com niveis (versao propria perf.schema; itens antigos -> nivel)
		changed = true
	if FleetOps.ensure(self):                        # T-493: vagas de caminhao (so com vagas_caminhao; desligado nao mexe)
		changed = true
	if TruckFleet.on() and TruckFleet.editing_other(profile):   # T-500: ao carregar, o caminhao em edicao volta a ser o principal
		changed = TruckSwap.swap_edit(profile, TruckFleet.main_slot(profile)) or changed
	return changed


## T-340: o padrao das luzes era UM para o caminhao todo (`light_pattern`, secao LUZES da decoracao); agora e um modo de
## cada peca (estilo `pattern`, ficha da peca). Perfil com padrao diferente de "fixas": toda peca do jogador que tem luz
## e ainda nao tem modo proprio fica com o padrao antigo (o caminhao continua igual) e o padrao do caminhao volta a
## "steady" (peca comprada depois comeca fixa). Idempotente (depois da 1a vez o padrao ja e "steady"). Devolve true se mudou.
func _migrate_light_modes() -> bool:
	var old: String = String(profile.get("light_pattern", "steady"))
	if old == "steady":
		return false
	if old in LightPatterns.IDS:
		var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
		for id in (profile.get("owned", {}) as Dictionary).keys():
			var e: Dictionary = cat.entry(_acc_id(String(id)))
			if not e.is_empty() and PartLights.has_lights(e, part_style(String(id))) and not part_style(String(id)).has(PartLights.KEY):
				_style_of(String(id))[PartLights.KEY] = old
	profile["light_pattern"] = "steady"
	return true


## T-215 (+ T-272 etapa 3): tira do perfil as pecas que sairam do jogo (RetiredParts) e devolve o preco CHEIO de cada
## uma em ienes (a peca sai da garagem, do encaixe e das montagens guardadas de cada cabine/carga; o encaixe fica vazio;
## os modelos salvos continuam com ela e a listam como "saiu do jogo"). Soma o total em "retired_notice" para a garagem
## avisar uma vez. Com o modo de teste ligado (T-268) o dinheiro de verdade esta em "money_real": o reembolso vai para
## la (senao sumiria ao desligar). Idempotente: rodar de novo nao paga de novo (a peca ja saiu de "owned").
## Tambem separa grade e frisos frontais instalados juntos (P9: fica a grade, os frisos vao para a garagem).
## Devolve true se mudou algo.
func _retire_old_parts() -> bool:
	var owned: Dictionary = profile.get("owned", {}) as Dictionary
	var refund: int = 0
	var changed: bool = false
	for id in owned.keys():
		if RetiredParts.has(String(id)):
			var d: PartDef = part(String(id))
			refund += d.price if d != null else 0
			owned.erase(id)
			(profile.get("part_style", {}) as Dictionary).erase(id)
			changed = true
	var lists: Array = [profile.get("installed", {})]
	var builds: Variant = profile.get("builds", null)
	if builds is Dictionary:
		for k in (builds as Dictionary).values():
			if k is Dictionary:
				for b in (k as Dictionary).values():
					if b is Dictionary and (b as Dictionary).get("installed", null) is Dictionary:
						lists.append((b as Dictionary)["installed"])
	for inst in lists:
		if not (inst is Dictionary):
			continue
		for slot in (inst as Dictionary).keys():
			if RetiredParts.has(String(inst[slot])) or String(slot) in RetiredParts.SLOTS:
				(inst as Dictionary).erase(slot)
				changed = true
		if PartRules.drop_conflicts(inst):
			changed = true
	if refund > 0:
		var key: String = "money_real" if profile.has("money_real") else "money"
		profile[key] = int(profile.get(key, 0)) + refund
		profile["retired_notice"] = int(profile.get("retired_notice", 0)) + refund
	return changed


## T-272 (P5 do Marco): pecas de fabrica (BodyDef.factory_parts) de cada modelo comprado entram no perfil UMA vez por
## modelo ("factory_granted"; vender depois nao faz voltar). Instala so se o modelo esta em uso e o encaixe esta vazio.
## Idempotente. Devolve true se mudou algo.
func _grant_factory_parts() -> bool:
	var owned_b: Dictionary = profile.get("owned_bodies", {}) as Dictionary
	var done: Dictionary = profile.get("factory_granted", {}) as Dictionary
	var changed: bool = false
	for b in owned_b.keys():
		if not bool(owned_b[b]) or bool(done.get(b, false)):
			continue
		var bd: BodyDef = BodyDef.find(String(b))
		if bd == null:
			continue
		done[b] = true
		changed = true
		for pid in bd.factory_parts:
			var d: PartDef = part(pid)
			if d == null or owns(pid):
				continue
			add_owned(d)
			if String(profile.get("body", "")) == String(b) and installed_id(String(d.slot)) == "":
				(profile["installed"] as Dictionary)[String(d.slot)] = pid
	if changed:
		profile["factory_granted"] = done
	# T-283 (D3): tampas da graneleira com o mural de fabrica, pecas de fabrica NOVAS para quem ja tinha o modelo (uma vez)
	var done2: Dictionary = profile.get("factory_granted_t283", {}) as Dictionary
	var bodies: Array = owned_b.keys()
	for fb in GateFit.FACTORY_ART.keys():            # (a graneleira e gratis: nao aparece em owned_bodies)
		if not fb in bodies:
			bodies.append(fb)
	for b in bodies:
		if not body_owned(String(b)) or bool(done2.get(b, false)):
			continue
		var bd2: BodyDef = BodyDef.find(String(b))
		if bd2 == null:
			continue
		done2[b] = true
		profile["factory_granted_t283"] = done2
		changed = true
		for pid in bd2.factory_parts:
			var d2: PartDef = part(pid)
			if d2 == null or not GateFit.SLOTS.has(String(d2.slot)) or owns(pid):
				continue
			add_owned(d2)
			if String(profile.get("body", "")) == String(b) and installed_id(String(d2.slot)) == "":
				(profile["installed"] as Dictionary)[String(d2.slot)] = pid
	return changed


## T-389: copia do perfil COMO ESTA (antes de uma migracao que tira pecas) em user://backups/<tag>/<arquivo>_<data>.json.
## Nunca apaga backup antigo. Devolve o caminho gravado ("" = nao gravou).
func _backup_profile(tag: String) -> String:
	var dir: String = "%s%s/" % [backups_root, tag]
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	var path: String = "%s%s_%s.json" % [dir, save_path.get_file().get_basename(), stamp]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("GameState: nao consegui gravar o backup " + path)
		return ""
	f.store_string(JSON.stringify(profile, "\t"))
	f.close()
	return path


## T-389: aviso discreto da garagem (uma vez): {"refund": ienes devolvidos, "swapped": classicas trocadas}. Vazio = nada.
func take_legacy_notice() -> Dictionary:
	var v: Variant = profile.get(LegacyParts.NOTICE, null)
	if not (v is Dictionary):
		return {}
	profile.erase(LegacyParts.NOTICE)
	save_profile()
	return v as Dictionary


## Aviso da garagem (uma vez): quanto foi devolvido pelas pecas que sairam (0 = nada). Zera depois de ler.
func take_retired_notice() -> int:
	var v: int = int(profile.get("retired_notice", 0))
	if profile.has("retired_notice"):
		profile.erase("retired_notice")
		save_profile()
	return v


## Escrita atomica: grava num arquivo temporario e renomeia (nao corrompe se o app fechar no meio).
## Cada gravacao incrementa `rev` (usada para sincronizar perfil offline/online).
func save_profile() -> void:
	_fold_play_time()                                # T-485: tempo de jogo desta sessao
	profile["rev"] = int(profile.get("rev", 0)) + 1
	var tmp: String = save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("GameState: nao consegui salvar o perfil em " + save_path)
		return
	f.store_string(JSON.stringify(profile, "	"))
	f.close()
	var dir := DirAccess.open(save_path.get_base_dir())
	if dir != null:
		if FileAccess.file_exists(save_path):
			dir.remove(save_path.get_file())
		dir.rename(tmp.get_file(), save_path.get_file())


## Usa o codigo de jogador de OUTRO aparelho: o perfil local vira "vazio" (rev 0) e, ao conectar,
## o servidor manda a garagem guardada para esse codigo (MULTIPLAYER.md: perfil unico celular/PC).
func adopt_player_code(code: String) -> void:
	new_profile()
	profile["player_code"] = code.strip_edges().to_upper()
	profile["rev"] = 0
	save_profile_cache_only()
	profile_changed.emit()


## Grava o perfil vindo do servidor sem incrementar `rev` (o servidor ja incrementou).
func save_profile_cache_only() -> void:
	var rev: int = int(profile.get("rev", 0))
	save_profile()
	profile["rev"] = rev


## Modo de teste do Marco (Opcoes > Avancado): dinheiro e Fama infinitos, tudo liberado. So local: o servidor online nao muda.
const DEV_CASH: int = 99_999_999
const DEV_FAME: int = 99_999


func dev_unlock() -> bool:
	return Settings.dev_unlock


## Liga/desliga o modo de teste. Ao ligar guarda o dinheiro real; ao desligar devolve (os gastos do teste somem).
func set_dev_unlock(on: bool) -> void:
	if on == Settings.dev_unlock or (on and not DevAccess.allowed()):   # T-538: so na versao do Marco
		return
	if on:
		profile["money_real"] = int(profile.get("money", 0))
	else:
		profile["money"] = int(profile.get("money_real", profile.get("money", 0)))
		profile.erase("money_real")
	Settings.dev_unlock = on
	Settings.save_settings()
	save_profile()
	profile_changed.emit()


func money() -> int:
	if Settings.dev_unlock:
		return DEV_CASH
	return int(profile["money"])


func fame() -> int:
	if Settings.dev_unlock:
		return DEV_FAME
	return int(profile["fame"])


# ---------------------------------------------------------------- catalogo de dados

func part(id: String) -> PartDef:
	if not _part_cache.has(id):
		var path: String = "res://data/parts/%s.tres" % id
		_part_cache[id] = load(path) if ResourceLoader.exists(path) else null
	return _part_cache[id]


func all_parts() -> Array[PartDef]:
	var out: Array[PartDef] = []
	for f in DirAccess.get_files_at("res://data/parts/"):
		var name: String = f.trim_suffix(".remap")     # T-229: no APK exportado os .tres viram .tres.remap
		if name.ends_with(".tres") and not RetiredParts.has(name.get_basename()):   # T-215: pecas antigas de teto sairam
			var d: PartDef = part(name.get_basename())
			if d != null and PartUnlocks.listed(d):   # T-382: peca fora da loja so com a flag dela (editor de rivais)
				out.append(d)
	out.sort_custom(func(a: PartDef, b: PartDef) -> bool: return a.price < b.price)
	return out


func parts_for_slot(slot: String) -> Array[PartDef]:
	var out: Array[PartDef] = []
	for d in all_parts():
		if String(d.slot) == slot:
			out.append(d)
	return out


const SLOT_ORDER: Array[String] = ["front_bumper", "front_lip", "grille", "front_trim", "front_ornament", "aux_lights", "plate_front", "mirror_stay", "interior", "int_seat", "int_wheel", "int_cluster", "int_console", "int_hang", "int_shift", "visor",   # T-391: interior (T-416: int_shift)
	"roof_lights", "roof_frame", "roof_ornament", "roof_wing", "andon", "rocket", "box_light_top", "roof_paint", "cargo_sign", "horn", "body_ornament", "exhaust_stacks", "ladder", "side_skirts", "underglow", "fenders", "steps", "side_trim",
	"side_box", "side_ornament", "mural", "box_light_r", "box_light_l", "hubcaps", "rear_bumper", "rear_lamps", "plate", "box_light_rear", "mudflaps",
	"rear_ornament", "rear_paint"]


## Slots na ordem logica do caminhao (frente -> teto -> laterais -> traseira).
func slots() -> Array[String]:
	var seen: Array[String] = []
	for d in all_parts():
		if String(d.slot) not in seen:
			seen.append(String(d.slot))
	seen.sort_custom(func(a: String, b: String) -> bool:
		var ia: int = SLOT_ORDER.find(a)
		var ib: int = SLOT_ORDER.find(b)
		return (ia if ia >= 0 else 99) < (ib if ib >= 0 else 99))
	return seen


# ---------------------------------------------------------------- pecas possuidas

func owns(id: String) -> bool:
	return (profile["owned"] as Dictionary).has(id)


func add_owned(d: PartDef) -> void:
	(profile["owned"] as Dictionary)[String(d.id)] = {"dur": d.durability, "broken": false, "scratch": 0.0}


func can_buy(d: PartDef) -> String:
	if RetiredParts.has(String(d.id)):               # T-215: fora de linha
		return Tr.t("reason.retired")
	if owns(String(d.id)):
		return Tr.t("reason.owned")
	if d.shop_hidden:                                # T-382: fora da loja (nem o modo de teste libera; economia congelada)
		return Tr.t("reason.unavailable")
	if d.reward_of != "" and not Settings.dev_unlock:   # T-313: premio exclusivo da Campanha (T-337: modo de teste libera)
		return BossRewards.lock_text(d, false)          # T-397: pintura de chefe = "vença X pela 2ª vez"
	if d.factory_of != "" and not body_owned(d.factory_of):   # T-272: peca de fabrica so com o modelo dela
		return Tr.t("reason.factory_part", [Tr.t("body." + d.factory_of)])
	var unfit: String = fit_reason(d)                # T-272 etapa 3: nao se compra peca que nao cabe no caminhao atual
	if unfit != "" and not _fit_key(d) in ["reason.use_gates", "reason.needs_dump_tarp"]:   # (T-283: vale nas tampas; T-398: com a lona)
		return unfit
	if fame() < d.fame_required:
		return Tr.t("reason.needs_fame", [d.fame_required])
	if money() < EcoGame.part_price(d):              # T-434: curva de preco (interruptor curva_preco)
		return Tr.t("reason.no_money")
	return ""


func buy(d: PartDef) -> bool:
	if can_buy(d) != "":
		return false
	var price: int = EcoGame.part_price(d)
	profile["money"] = money() - price
	add_owned(d)
	(profile["owned"][String(d.id)] as Dictionary)["paid"] = price   # T-434: revenda = 50% do que pagou
	CareerStats.note_spend(profile, "parts", price)   # T-485
	CareerStats.note_part_bought(profile, String(d.rarity))
	save_profile()
	_act("buy_part", String(d.id))
	profile_changed.emit()
	return true


# ---------------------------------------------------------------- modelos pagos (T-218)

## O perfil pode usar o modelo? Os de preco 0 (os antigos) sempre; os de homenagem depois de comprados.
func body_owned(id: String) -> bool:
	var bd: BodyDef = BodyDef.find(id)
	if bd == null:
		return false
	return bd.price <= 0 or Settings.dev_unlock or bool((profile.get("owned_bodies", {}) as Dictionary).get(id, false))


## Motivo para nao poder comprar o modelo ("" = pode).
func can_buy_body(id: String) -> String:
	var bd: BodyDef = BodyDef.find(id)
	if bd == null:
		return "?"
	if body_owned(id) and not FleetOps.needs_unit(self, TruckUnits.BODY, id):   # T-500: baú pago em outro caminhao = comprar outro
		return Tr.t("reason.owned")
	if fame() < bd.fame_required:
		return Tr.t("garage.body_need_fame", [bd.fame_required])
	if money() < EcoGame.body_price(bd.price):
		return Tr.t("garage.body_no_money")
	return ""


## Compra o modelo, pinta na cor de fabrica dele e ja deixa escolhido.
func buy_body(id: String) -> bool:
	if can_buy_body(id) != "":
		return false
	var bd: BodyDef = BodyDef.find(id)
	FleetOps.ensure(self)                           # T-493: a frota (se ligada) existe ANTES da troca
	pay_body(id)
	# T-273: a carga nova comeca de fabrica (cor de fabrica + pecas de fabrica); a montagem da carga que sai fica guardada.
	# T-240: vem com a cabine de fabrica (a montagem guardada dela, ou de fabrica); depois troca na garagem.
	var cab: String = bd.factory_cab if bd.factory_cab != "" else String(profile.get("cab", CabCatalog.DEFAULT))
	if TruckFleet.on():                             # T-500: trocar so o baú (o tamanho) mantem a cabine do caminhao
		cab = String(profile.get("cab", CabCatalog.DEFAULT))
	BuildOps.switch_to(self, id, cab, true)
	FleetOps.ensure(self)                           # T-500 (so com vagas_caminhao): o caminhao em edicao leva o baú novo
	save_profile()
	_act("buy_body", id)
	profile_changed.emit()
	return true


## T-493: a parte do pagamento da compra do modelo (dinheiro, Carreira, posse, pecas de fabrica), sem trocar o caminhao.
## Usada por buy_body e pela vaga de caminhao (FleetOps: comprar o modelo direto para uma vaga livre). Nao confere nem grava.
func pay_body(id: String) -> void:
	var bd: BodyDef = BodyDef.find(id)
	profile["money"] = money() - EcoGame.body_price(bd.price)
	CareerStats.note_spend(profile, "trucks", EcoGame.body_price(bd.price))   # T-485
	if not profile.has("owned_bodies"):
		profile["owned_bodies"] = {}
	if TruckFleet.on():                             # T-500: mais uma unidade do baú pago (peca unica por caminhao)
		TruckUnits.add_unit(profile, TruckUnits.BODY, id, bool((profile["owned_bodies"] as Dictionary).get(id, false)))
	profile["owned_bodies"][id] = true
	if not profile.has("factory_granted"):
		profile["factory_granted"] = {}
	profile["factory_granted"][id] = true
	if not profile.has("factory_granted_t283"):
		profile["factory_granted_t283"] = {}
	profile["factory_granted_t283"][id] = true
	for pid in bd.factory_parts:                    # T-272: pecas de fabrica (mural da gueixa) de graca e instaladas
		var fd: PartDef = part(pid)
		if fd != null and not owns(pid):
			add_owned(fd)


func installed_id(slot: String) -> String:
	return String((profile["installed"] as Dictionary).get(slot, ""))


## Motivo para nao poder instalar a peca ("" = pode): fora de linha, nao comprada ou nao cabe neste caminhao.
func can_install(id: String) -> String:
	var d: PartDef = part(id)
	if d == null:
		return Tr.t("reason.unavailable")
	if RetiredParts.has(id):
		return Tr.t("reason.retired")
	if not owns(id):
		return Tr.t("reason.not_owned")
	return fit_reason(d)


## Motivo, em pt-BR, de o servidor recusar uma acao (para a mensagem de erro; "" = sem motivo conhecido).
func refusal_reason(action: String, arg: String) -> String:
	if ShopActions.handles(action):                  # T-489: loja (gemas, kits) validada aqui no servidor
		return ShopActions.reason(self, action, arg)
	if VipActions.handles(action):                   # T-496: vale da oficina, visual do mes, troca de nome (servidor)
		return VipActions.reason(self, action, arg)
	if FleetOps.handles(action):                     # T-493: vagas de caminhao
		return FleetOps.reason(self, action, arg)
	if EngineSoundShop.handles(action):              # T-506: sons de motor
		return EngineSoundShop.reason(self, action, arg)
	match action:
		"perf_up":                                    # T-600
			return PerfOps.reason(self, arg)
		"buy_part":
			var d: PartDef = part(arg)
			return Tr.t("reason.unavailable") if d == null else can_buy(d)
		"install":
			return can_install(arg)
	if TruckFleet.on():                              # T-500: baú/cabine paga em outro caminhao (desligado: como antes)
		match action:
			"select_body":
				return FleetOps.text(FleetOps.piece_block(self, TruckUnits.BODY, arg)) if body_owned(arg) else Tr.t("reason.not_owned")
			"select_cab":
				return FleetOps.text(FleetOps.piece_block(self, TruckUnits.CAB, arg))
			"buy_body":
				return can_buy_body(arg)
	return ""


## T-272 etapa 3 (P9): instalar a grade tira os frisos frontais e vice-versa (o outro continua comprado). Recusa peca que
## nao cabe no caminhao atual (cliente e servidor: o servidor roda este mesmo codigo).
func install(id: String) -> bool:
	var d: PartDef = part(id)
	if d == null or can_install(id) != "":
		return false
	PartRules.drop_conflicts(profile["installed"] as Dictionary, String(d.slot))
	(profile["installed"] as Dictionary)[String(d.slot)] = id
	_drop_dependents()                                # T-272 e4a (P14): para-choque sem lugar tira os farois auxiliares
	if top_id() == id:                               # a peca de cima desceu para o 1o nivel
		(profile["installed"] as Dictionary).erase(DeckStack.SLOT)
	save_profile()
	_act("install", id)
	profile_changed.emit()
	return true


func uninstall(slot: String) -> void:
	(profile["installed"] as Dictionary).erase(slot)
	_drop_dependents()                                # T-272 e4a: o para-choque de fabrica pode nao ter lugar
	if slot == DeckStack.LOWER_SLOT:                 # sem o deque de baixo, o de cima sai junto (continua comprado)
		(profile["installed"] as Dictionary).erase(DeckStack.SLOT)
	save_profile()
	_act("uninstall", slot)
	profile_changed.emit()


func sell(id: String) -> void:
	var d: PartDef = part(id)
	if d == null or not owns(id) or Wallet.part_from_gems(profile, id):   # T-489: peca de gema nao vira iene
		return
	profile["money"] = money() + EcoGame.sell_value(self, d)    # revenda a 50% (T-434: do que pagou)
	(profile["owned"] as Dictionary).erase(id)
	(profile.get("part_style", {}) as Dictionary).erase(id)       # T-211: a cor paga vai junto com a peca
	if installed_id(String(d.slot)) == id:
		(profile["installed"] as Dictionary).erase(String(d.slot))
	if top_id() == id or installed_id(DeckStack.LOWER_SLOT) == "":
		(profile["installed"] as Dictionary).erase(DeckStack.SLOT)
	save_profile()
	_act("sell", id)
	profile_changed.emit()


## Perfil de demonstracao (capturas de tela, loja): caminhao cheio de pecas, dinheiro e Fama de sobra.
func apply_demo_profile() -> void:
	new_profile()
	profile["money"] = 900000
	profile["fame"] = 500
	# T-272 etapa 3: sem as pecas que sairam do jogo (asa dourada, ornamentos, mural raios, lanternas, para-barro)
	# T-389: viseira, saia e grade classicas trocadas pelas substitutas da oficina (RetiredParts.T389)
	for id in ["fb_wrap_chrome", "visor_lamp_row", "deck_led_box", "skirt_neon_twin", "rb_chrome", "mural_ryu_nami", "hub_chrome",
			"grille_bars_led", "aux_round_lamps_pair", "rocket_led", "boxlight_dash_r", "boxlight_dash_l", "fender_extension", "rearpaint_hoo"]:
		var d: PartDef = part(id)
		if d != null and buy(d):
			install(id)
	profile["engine"] = "eng_v8"
	profile["turbo"] = "turbo_twin"


## Buzina tocada: a escolhida na garagem (perfil "horn", T-173); "" (automatica) = a da primeira peca instalada que
## traga uma; senao a buzina de ar basica.
func installed_horn() -> String:
	var part_horn: String = ""
	for d in installed_part_defs():
		if d.horn != "":
			part_horn = d.horn
			break
	return HornCatalog.resolve(String(profile.get("horn", HornCatalog.AUTO)), part_horn)


## Escolhe a buzina (HornCatalog.IDS ou HornCatalog.AUTO). Sem custo (T-173: so som, para validar).
func set_horn(id: String) -> void:
	profile["horn"] = id if HornCatalog.is_valid(id) else HornCatalog.AUTO
	save_profile()
	_act("set_horn", id)
	profile_changed.emit()


## T-276: voz do jogador (botao de voz; VoiceBank, data/voices/voices/). Perfil "voice".
## T-461: so vale voz com todas as falas geradas (VoiceReady); sem escolha (ou voz sem audio) = a padrao do
## protagonista (Kaito yankii_m35, Aiko cool_f30).
func player_voice() -> String:
	var v: String = String(profile.get("voice", ""))
	if VoiceReady.selectable(v):
		return v
	return VoiceReady.default_for("f" if protagonist() == "female_protagonist" else "m")


## T-461: o jogador ja escolheu a voz (cadastro ou garagem)?
func voice_chosen() -> bool:
	return VoiceReady.selectable(String(profile.get("voice", "")))


func set_voice(id: String) -> bool:
	if not VoiceReady.selectable(id):
		return false
	profile["voice"] = id
	save_profile()
	_act("set_voice", id)
	profile_changed.emit()
	return true


## T-485: avatar da galeria (Perfil > FOTO). E o unico dado de foto que vai ao servidor (so o id). Tira a foto propria.
func set_avatar(id: String) -> bool:
	if not ProfileInfo.set_avatar(profile, id):
		return false
	save_profile()
	_act("set_avatar", id)
	profile_changed.emit()
	return true


## T-485: mostra (ou nao) a foto do aparelho neste aparelho. A foto nunca vai ao servidor nem ao save.
func set_avatar_photo(on: bool) -> void:
	ProfileInfo.set_use_photo(profile, on)
	save_profile()
	profile_changed.emit()


# ---------------------------------------------------------------- cor L/R e letreiro (T-211)

## Estilo de uma peca da oficina: {"color": id de DecoColorDef, "sign": celula do letreiro}; vazio = de fabrica.
## Perfis antigos nao tem "part_style": vale vazio (nada a migrar).
func part_style(id: String) -> Dictionary:
	return (profile.get("part_style", {}) as Dictionary).get(id, {})


## Estilos de todas as pecas (para TruckNode.apply_loadout).
## T-215: a peca do 2o nivel ganha "top": true (copia; o perfil nao guarda isso).
func part_styles() -> Dictionary:
	var st: Dictionary = profile.get("part_style", {}) as Dictionary
	if not stack_ok():
		return st
	var out: Dictionary = st.duplicate(true)
	var t: String = top_id()
	var one: Dictionary = (out.get(t, {}) as Dictionary).duplicate()
	one["top"] = true
	out[t] = one
	return out


## Cor atual da peca (id de DecoColorDef): a escolhida ou a de fabrica do catalogo.
func part_color(id: String) -> String:
	var c: String = String(part_style(id).get("color", ""))
	if c != "":
		return c
	return DecoStyle.default_color(AccessoryCatalog.get_instance().entry(_acc_id(id)))


## Preco para trocar a cor da peca para `color` (0 = e a atual ou a de fabrica: voltar e de graca).
func color_price(id: String, color: String) -> int:
	var cd: DecoColorDef = DecoColorDef.find(color)
	if cd == null or color == part_color(id):
		return 0
	if color == DecoStyle.default_color(AccessoryCatalog.get_instance().entry(_acc_id(id))):
		return 0
	return cd.price


func set_part_color(id: String, color: String) -> bool:
	if not owns(id) or DecoColorDef.find(color) == null or not DecoStyle.is_deco(AccessoryCatalog.get_instance().entry(_acc_id(id))):
		return false
	var cost: int = color_price(id, color)
	if money() < cost:
		return false
	profile["money"] = money() - cost
	CareerStats.note_spend(profile, "paint", cost)     # T-485 (cor, luz, LED do retrovisor)
	_style_of(id)["color"] = color
	save_profile()
	_act("set_part_color", "%s:%s" % [id, color])
	profile_changed.emit()
	return true


## Letreiro (nome pronto, DecoStyle.SIGN_NAMES): de graca.
func set_part_sign(id: String, sign: int) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or not bool(e.get("has_sign", false)) or sign < 0 or sign >= DecoStyle.SIGN_NAMES.size():
		return false
	_style_of(id)["sign"] = sign
	save_profile()
	_act("set_part_sign", "%s:%d" % [id, sign])
	profile_changed.emit()
	return true


## T-256: disposicao das cornetas da buzina ("both" | "left" | "right"), de graca.
func set_part_side(id: String, side: String) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or String(e.get("fit", "")) != "horn" or not side in Lot5Fit.HORN_SIDES:
		return false
	if side == "both":
		_style_of(id).erase("side")
	else:
		_style_of(id)["side"] = side
	save_profile()
	_act("set_part_side", "%s:%s" % [id, side])
	profile_changed.emit()
	return true


## T-282: segunda parte do teto POR CIMA ("top", padrao) ou POR BAIXO ("under") do deque, de graca.
## T-339: placa do teto da carga na FRENTE, ATRAS ou nas DUAS pontas ("both", padrao), de graca.
func set_part_pos(id: String, pos: String) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id):
		return false
	var dflt: String = ""
	if RoofBox.is_roofbox(e) and pos in RoofBox.POSITIONS:
		dflt = RoofBox.POS_TOP
	elif CargoSign.handles(e) and pos in CargoSign.POSITIONS:
		dflt = CargoSign.POS_BOTH
	else:
		return false
	if pos == dflt:
		_style_of(id).erase("pos")
	else:
		_style_of(id)["pos"] = pos
	save_profile()
	_act("set_part_pos", "%s:%s" % [id, pos])
	profile_changed.emit()
	return true


## T-283 (D3): o que aparece na tampa da graneleira/lona: "color" (cor lisa L/R), "factory" (mural de fabrica) ou o id de um
## mural (tampas dos lados) / pintura da traseira (tampa de tras) que o jogador tem. De graca.
func set_part_img(id: String, img: String) -> bool:
	var d: PartDef = part(id)
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if d == null or not owns(id) or not GateFit.handles(e) or not GateFit.image_ok(img, String(d.slot), owns):
		return false
	_style_of(id)["img"] = img
	save_profile()
	_act("set_part_img", "%s:%s" % [id, img])
	profile_changed.emit()
	return true


## T-256: arte na lata da cabine acima da grade (celula do atlas, -1 = sem arte), de graca.
func set_part_art(id: String, cell: int) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or String(e.get("fit", "")) != "grille" or not (cell == -1 or cell in Lot5Grille.ART_CELLS):
		return false
	if cell < 0:
		_style_of(id).erase("art")
	else:
		_style_of(id)["art"] = cell
	save_profile()
	_act("set_part_art", "%s:%d" % [id, cell])
	profile_changed.emit()
	return true


## T-272 etapa 4a (P13 a): LED na haste do retrovisor, opcao da propria peca. A primeira vez que liga paga o preco do
## catalogo (`led_option.price`, proposta); depois liga/desliga de graca. Estilo "ledopt": 1 ligado, 0 desligado.
func ledopt_price(id: String) -> int:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not MirrorLed.has_option(e) or part_style(id).has("ledopt"):
		return 0
	return MirrorLed.price(e)


func set_part_ledopt(id: String, on: bool) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or not MirrorLed.has_option(e):
		return false
	var cost: int = ledopt_price(id) if on else 0
	if not on and not part_style(id).has("ledopt"):
		return false                                 # (nunca comprado: ja esta sem LED)
	if money() < cost:
		return false
	profile["money"] = money() - cost
	CareerStats.note_spend(profile, "paint", cost)     # T-485 (cor, luz, LED do retrovisor)
	_style_of(id)["ledopt"] = 1 if on else 0
	save_profile()
	_act("set_part_ledopt", "%s:%d" % [id, 1 if on else 0])
	profile_changed.emit()
	return true


## Luz atual de um papel ("led" | "neon") da peca (id de DecoLightDef): a escolhida ou a de fabrica da cor (T-214).
func part_light(id: String, role: String) -> String:
	var l: String = String(part_style(id).get(role, ""))
	return l if l != "" else _factory_light(id, role)


## Luz de fabrica de um papel: a da cor da peca da oficina, ou a lampada da peca classica que troca de cor (T-340).
func _factory_light(id: String, role: String) -> String:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not DecoStyle.is_deco(e) and PartLights.recolor_role(e) == role:
		return PartLights.factory_light(e)
	return DecoStyle.default_light(part_color(id), role)


## Preco para trocar a luz `role` da peca para `light` (0 = e a atual ou a de fabrica da cor da peca).
func light_price(id: String, role: String, light: String) -> int:
	var ld: DecoLightDef = DecoLightDef.find(light)
	if ld == null or light == part_light(id, role) or light == _factory_light(id, role):
		return 0
	return ld.price


## Troca a cor dos LEDs ou do neon de uma peca da oficina (T-214), separada da cor da estrutura. T-340: tambem o neon
## de chao original (peca classica com PartLights.recolor_role).
func set_part_light(id: String, role: String, light: String) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or not role in DecoLightDef.ROLES or DecoLightDef.find(light) == null 			or not (DecoStyle.is_deco(e) or PartLights.recolor_role(e) == role):
		return false
	var cost: int = light_price(id, role, light)
	if money() < cost:
		return false
	profile["money"] = money() - cost
	CareerStats.note_spend(profile, "paint", cost)     # T-485 (cor, luz, LED do retrovisor)
	if light == _factory_light(id, role):
		_style_of(id).erase(role)                   # de volta a luz de fabrica da cor
	else:
		_style_of(id)[role] = light
	save_profile()
	_act("set_part_light", "%s:%s:%s" % [id, role, light])
	profile_changed.emit()
	return true


## T-340: modo das luzes de uma peca que tem luz ("steady" | "sequential" | "alternate" | "breathing"), de graca.
## "steady" (o padrao) tira a chave do estilo.
func part_light_mode(id: String) -> String:
	return PartLights.mode_of(part_style(id))


func set_part_pattern(id: String, pattern: String) -> bool:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(_acc_id(id))
	if not owns(id) or not pattern in LightPatterns.IDS or e.is_empty() or not PartLights.has_lights(e, part_style(id)):
		return false
	if pattern == "steady":
		_style_of(id).erase(PartLights.KEY)
	else:
		_style_of(id)[PartLights.KEY] = pattern
	save_profile()
	_act("set_part_pattern", "%s:%s" % [id, pattern])
	profile_changed.emit()
	return true


func _style_of(id: String) -> Dictionary:
	if not profile.has("part_style"):
		profile["part_style"] = {}
	if not (profile["part_style"] as Dictionary).has(id):
		profile["part_style"][id] = {}
	return profile["part_style"][id]


func _acc_id(id: String) -> String:
	var d: PartDef = part(id)
	return d.accessory_id if d != null else id


# ---------------------------------------------------------------- montagem -> simulacao

func installed_part_defs() -> Array[PartDef]:
	var out: Array[PartDef] = []
	var inst: Dictionary = profile["installed"]
	var shop_t: int = EcoGame.now(self) if EcoGame.on("reparo_tempo") else -1   # T-434: peca na oficina fica fora
	for slot in inst:
		if String(slot) == DeckStack.SLOT or RetiredParts.has(String(inst[slot])):
			continue
		if shop_t >= 0 and RepairQueue.in_shop((profile["owned"] as Dictionary).get(String(inst[slot]), {}), shop_t):
			continue
		var blocked: bool = false                     # T-272 etapa 3 (P9): grade e frisos nunca juntos (fica a grade)
		for s in PartRules.conflicts_of(String(slot)):
			if inst.has(s) and String(s) in PartRules.KEEP_ON_CONFLICT:
				blocked = true
		if blocked:
			continue
		var d: PartDef = part(String(inst[slot]))
		if d != null and part_fits_truck(d):         # T-231: foguete/contorno so em bau fechado (guardado nos outros)
			out.append(d)
	if stack_ok():                                   # T-215: 2o nivel do deque, so se cabe neste caminhao
		var t: PartDef = part(top_id())
		if t != null and not (shop_t >= 0 and RepairQueue.in_shop((profile["owned"] as Dictionary).get(top_id(), {}), shop_t)):
			out.append(t)
	return out


# ---------------------------------------------------------------- deque de 2 niveis (T-215)

## Peca guardada no 2o nivel do deque ("" = nenhuma). Pode estar guardada sem caber (outra cabine): ver stack_ok().
func top_id() -> String:
	return String((profile["installed"] as Dictionary).get(DeckStack.SLOT, ""))


## A peca tem lugar neste caminhao? Pecas da oficina so montam se o encaixe existe (T-231: foguete e contorno so
## em bau fechado; na graneleira/lona/tanque/cacamba ficam guardadas, sem aparecer nem contar). Regra em PartRules
## (T-272 etapa 3: tambem as listas de cabines/modelos da peca). Classicas sem lista: sempre.
func part_fits_truck(d: PartDef) -> bool:
	return PartRules.fits(d, String(profile.get("body", "base")), String(profile.get("cab", "")), profile["installed"] as Dictionary)


## T-272 etapa 4a (P14): tira da montagem o que deixou de caber por causa de outra peca (farois auxiliares).
func _drop_dependents() -> Array[String]:
	return PartRules.drop_dependents(profile["installed"] as Dictionary, String(profile.get("body", "base")),
			String(profile.get("cab", "")))


func _fit_key(d: PartDef) -> String:
	return PartRules.reason_key(d, String(profile.get("body", "base")), String(profile.get("cab", "")),
			profile["installed"] as Dictionary)


## Motivo, em pt-BR, de a peca nao caber no caminhao atual ("" = cabe).
func fit_reason(d: PartDef) -> String:
	var key: String = PartRules.reason_key(d, String(profile.get("body", "base")), String(profile.get("cab", "")),
			profile["installed"] as Dictionary)
	if key == "reason.factory_only":
		return Tr.t(key, [Tr.t("body." + d.factory_of)])
	return Tr.t(key) if key != "" else ""


## Dados de encaixe do caminhao do perfil (carroceria + cabine).
func truck_sockets() -> Dictionary:
	return DeckStack.truck_data(String(profile.get("body", "base")), CabCatalog.normalize(profile.get("cab", "")))


## A peca `upper` (padrao: a guardada) cabe em cima do deque instalado, neste caminhao?
func stack_ok(upper: String = "") -> bool:
	var top: String = upper if upper != "" else top_id()
	var low: String = installed_id(DeckStack.LOWER_SLOT)
	if top == "" or low == "" or top == low or not owns(top) or not owns(low):
		return false
	return DeckStack.fits(truck_sockets(), _acc_id(low), _acc_id(top))


## Pecas da loja que cabem em cima do deque instalado neste caminhao (a garagem so mostra estas).
func stack_candidates() -> Array[PartDef]:
	var out: Array[PartDef] = []
	var low: String = installed_id(DeckStack.LOWER_SLOT)
	if low == "":
		return out
	var data: Dictionary = truck_sockets()
	for d in parts_for_slot(DeckStack.LOWER_SLOT):
		if String(d.id) != low and DeckStack.fits(data, _acc_id(low), d.accessory_id):
			out.append(d)
	return out


## Poe a peca (comprada) em cima do deque instalado. Recusa se nao cabe.
func install_top(id: String) -> bool:
	if not stack_ok(id):
		return false
	(profile["installed"] as Dictionary).erase(RoofBox.SLOT)    # T-282: o 2o nivel e um so (peca do teto sai, continua comprada)
	(profile["installed"] as Dictionary)[DeckStack.SLOT] = id
	save_profile()
	_act("install_top", id)
	profile_changed.emit()
	return true


## Lista de pecas para TruckSim.set_loadout, com o DANO atual (durabilidade e quebra) do perfil.
## Ordem: da mais externa para a interna (para-choques primeiro, teto por ultimo).
func build_sim_loadout() -> Array[Dictionary]:
	var defs: Array[PartDef] = installed_part_defs()
	var order: Array[String] = ["front_bumper", "rear_bumper", "side_skirts", "fenders", "front_lip", "grille", "visor"]
	defs.sort_custom(func(a: PartDef, b: PartDef) -> bool:
		var ia: int = order.find(String(a.slot))
		var ib: int = order.find(String(b.slot))
		return (ia if ia >= 0 else 99) < (ib if ib >= 0 else 99))
	var out: Array[Dictionary] = []
	for d in defs:
		var sp: Dictionary = d.to_sim_part()
		var own: Dictionary = profile["owned"][String(d.id)]
		sp["dur"] = float(own["dur"])
		sp["broken"] = bool(own["broken"])
		out.append(sp)
	return out


## Tipos de item mecanico: kind -> pasta e chave do perfil
const MECH_KINDS: Dictionary = {
	"engine": {"dir": "res://data/engines/", "key": "engine", "ids": ["eng_i6_std", "eng_i6_tuned", "eng_v8"]},
	"turbo": {"dir": "res://data/engines/", "key": "turbo", "ids": ["turbo_none", "turbo_single", "turbo_twin"]},
	"exhaust": {"dir": "res://data/engines/", "key": "exhaust", "ids": ["exh_std", "exh_straight", "exh_stack", "exh_chrome_cut"]},
	"upgrade": {"dir": "res://data/upgrades/", "key": "", "ids": ["jake_brake", "tires_sport"]},
}


func mech_def(id: String) -> Resource:
	for kind in MECH_KINDS:
		if id in MECH_KINDS[kind]["ids"]:
			return load("%s%s.tres" % [MECH_KINDS[kind]["dir"], id])
	return null


func mech_kind(id: String) -> String:
	for kind in MECH_KINDS:
		if id in MECH_KINDS[kind]["ids"]:
			return kind
	return ""


func owns_mech(id: String) -> bool:
	return (profile["owned_mech"] as Dictionary).has(id)


func mech_installed(id: String) -> bool:
	match mech_kind(id):
		"engine", "turbo", "exhaust":
			return String(profile[MECH_KINDS[mech_kind(id)]["key"]]) == id
		"upgrade":
			return bool(profile["jake_brake"]) if id == "jake_brake" else bool(profile["sport_tires"])
	return false


func can_buy_mech(id: String) -> String:
	var d: Resource = mech_def(id)
	if d == null:
		return Tr.t("reason.unavailable")
	if owns_mech(id):
		return Tr.t("reason.owned")
	if money() < EcoGame.mech_price(int(d.get("price"))):
		return Tr.t("reason.no_money")
	return ""


func buy_mech(id: String) -> bool:
	if can_buy_mech(id) != "":
		return false
	profile["money"] = money() - EcoGame.mech_price(int(mech_def(id).get("price")))
	CareerStats.note_spend(profile, "parts", EcoGame.mech_price(int(mech_def(id).get("price"))))   # T-485
	(profile["owned_mech"] as Dictionary)[id] = true
	save_profile()
	_act("buy_mech", id)
	profile_changed.emit()
	return true


## Instala (ou liga) um item mecanico ja comprado. Upgrades alternam ligado/desligado.
func install_mech(id: String) -> bool:
	if not owns_mech(id):
		return false
	match mech_kind(id):
		"engine", "turbo", "exhaust":
			profile[MECH_KINDS[mech_kind(id)]["key"]] = id
		"upgrade":
			if id == "jake_brake":
				profile["jake_brake"] = not bool(profile["jake_brake"])
			else:
				profile["sport_tires"] = not bool(profile["sport_tires"])
	save_profile()
	_act("install_mech", id)
	profile_changed.emit()
	return true


## Estatisticas de uma montagem hipotetica sem alterar o perfil. changes: {"install": part_id,
## "install_top": part_id (deque no 2o nivel, T-352), "uninstall": slot, "engine": id, "turbo": id, "exhaust": id, "jake_brake": bool}.
func preview(changes: Dictionary) -> Dictionary:
	var backup: Dictionary = profile
	profile = backup.duplicate(true)
	if changes.has("install"):
		var d: PartDef = part(String(changes["install"]))
		if d != null:
			if not owns(String(d.id)):
				add_owned(d)
			PartRules.drop_conflicts(profile["installed"] as Dictionary, String(d.slot))   # P9: grade tira os frisos
			(profile["installed"] as Dictionary)[String(d.slot)] = String(d.id)
	if changes.has("install_top"):                   # T-352: deque posto no 2o nivel (o bau/cilindro do teto sai)
		var td: PartDef = part(String(changes["install_top"]))
		if td != null:
			if not owns(String(td.id)):
				add_owned(td)
			(profile["installed"] as Dictionary).erase(RoofBox.SLOT)
			(profile["installed"] as Dictionary)[DeckStack.SLOT] = String(td.id)
	if changes.has("uninstall"):
		(profile["installed"] as Dictionary).erase(String(changes["uninstall"]))
	_drop_dependents()
	for k in ["engine", "turbo", "exhaust"]:
		if changes.has(k):
			profile[k] = changes[k]
	if changes.has("jake_brake"):
		profile["jake_brake"] = changes["jake_brake"]
	if changes.has("paint"):
		profile["paint"] = changes["paint"]
	if changes.has("decals"):
		profile["decals"] = changes["decals"]
	var out: Dictionary = {"mass": total_mass(), "zero100": estimate_zero_to_100(), "rating": total_fame_rating()}
	profile = backup
	return out


## Descritor do caminhao do jogador (para TruckConfig.apply e para o servidor).
## T-500: com outro caminhao em edicao (vagas_caminhao), o descritor e sempre o do PRINCIPAL (o das corridas).
func truck_descriptor() -> Dictionary:
	if TruckFleet.on() and TruckFleet.editing_other(profile):
		var backup: Dictionary = profile
		profile = TruckSwap.as_principal(backup)
		var d: Dictionary = _descriptor()
		profile = backup
		return d
	return _descriptor()


## T-600: descritor do caminhao EM EDICAO (a garagem mede as barras da Oficina com ele; a corrida usa truck_descriptor).
func editing_descriptor() -> Dictionary:
	return _descriptor()


## T-600: motor/turbo que o caminhao em edicao usa de verdade: com a Oficina, o do nivel; sem, o instalado (como antes).
func effective_mech(kind: String) -> String:
	if PerfRules.on() and kind in ["engine", "turbo"]:
		var d: PerfLevelDef = PerfCatalog.level_def(kind, mini(PerfProfile.level(profile, kind), PerfRules.max_level()))
		var id: String = (d.engine_id if kind == "engine" else d.turbo_id) if d != null else ""
		if id != "":
			return id
	return String(profile.get(kind, "eng_i6_std" if kind == "engine" else "turbo_none"))


## T-600: compra o proximo nivel de uma categoria da Oficina (offline aqui; online o servidor confere pelo apply_action).
func perf_up(cat: String) -> bool:
	return PerfOps.upgrade(self, cat)


func _descriptor() -> Dictionary:
	var parts: Array = []
	for d in installed_part_defs():
		var own: Dictionary = profile["owned"][String(d.id)]
		var pe: Dictionary = {"id": String(d.id), "dur": float(own["dur"]), "broken": bool(own["broken"])}
		var st: Dictionary = part_style(String(d.id)).duplicate()
		if String(d.id) == top_id() and stack_ok():                # T-215: 2o nivel do deque (protocolo 13)
			st["top"] = true
		if not st.is_empty():                                      # T-211: cor L/R, letreiro e luzes (protocolo 12/13)
			pe["style"] = st
		parts.append(pe)
	return {
		"parts": parts, "engine": profile["engine"], "turbo": profile["turbo"], "exhaust": profile["exhaust"],
		"jake": bool(profile["jake_brake"]), "paint": profile.get("paint", "#e9eef5"), "style_points": style_points(),
		"cab_paint": paint_of(ProfileBuilds.CAB),                  # T-273: cor da cabine (protocolo 24; sem campo = a da carga)
		"body": _usable_body(), "cab": CabCatalog.normalize(profile.get("cab", "")),
		"horn": installed_horn(),                                  # T-173: os outros ouvem a buzina certa (protocolo 7)
		"engine_sound": EngineSoundShop.playing(profile, dev_unlock()),   # T-506: som de motor comprado ("" = padrao; protocolo 38)
		"voice": player_voice(),                                   # T-276: voz do botao de voz (protocolo 27)
		"avatar": ProfileInfo.avatar(profile),                     # T-485: SO o id da galeria (nunca a foto; protocolo 37)
		"systems": {"engine": float(profile["systems"]["engine"]), "steering": float(profile["systems"]["steering"])},
	}.merged(Contracts.sim_fields(pending_contract)).merged(_perf_fields(), true)


## T-600: com a Oficina ligada o descritor leva os niveis (presos ao limite da edicao: demo N3) e o motor/turbo/freio-motor
## do nivel (som, ficha e bots online); o escape fica so visual/som (P3). Desligada: nada (descritor de antes).
func _perf_fields() -> Dictionary:
	if not PerfRules.on():
		return {}
	var lv: Dictionary = PerfCatalog.full(PerfProfile.levels(profile), PerfRules.max_level())
	var br: PerfLevelDef = PerfCatalog.level_def("brakes", int(lv["brakes"]))
	return {"perf": lv, "engine": effective_mech("engine"), "turbo": effective_mech("turbo"), "jake": br != null and br.jake}


# ---------------------------------------------------------------- montagem por cabine e por carga (T-273)

## Troca a carga (modelo ja do jogador): a montagem da carga que sai fica guardada e a desta volta (ou a de fabrica).
func select_body(id: String) -> bool:
	if BodyDef.find(id) == null or not body_owned(id):
		return false
	if FleetOps.piece_block(self, TruckUnits.BODY, id) != "":
		return false                                 # T-500: baú pago que esta em outro caminhao (compre outro)
	_grant_factory_parts()                           # T-283: tampas de fabrica da graneleira (gratis) antes da 1a vez nela
	if id != String(profile.get("body", "base")):
		BuildOps.switch_to(self, id, String(profile.get("cab", CabCatalog.DEFAULT)))
	FleetOps.ensure(self)                            # T-500: o caminhao em edicao acompanha o baú novo
	save_profile()
	_act("select_body", id)
	profile_changed.emit()
	return true


## Troca a cabine: a montagem da cabine que sai fica guardada e a desta volta (ou a de fabrica, sem pecas).
func select_cab(id: String) -> bool:
	if not CabCatalog.is_valid(id):
		return false
	if FleetOps.piece_block(self, TruckUnits.CAB, id) != "":
		return false                                 # T-500: cabine paga que esta em outro caminhao (compre outra)
	if id != CabCatalog.normalize(profile.get("cab", "")):
		FleetOps.ensure(self)                        # T-493 (so ligado): a frota existe antes da troca
		BuildOps.switch_to(self, String(profile.get("body", "base")), id)
	FleetOps.ensure(self)                            # T-500: o caminhao em edicao guarda a cabine nova
	save_profile()
	_act("select_cab", id)
	profile_changed.emit()
	return true


## Cor de uma parte ("cab" | "body"). Cor da loja liberada pela Fama ou a de fabrica de um modelo do jogador.
func set_paint(kind: String, hex: String) -> bool:
	if not ProfileBuilds.is_kind(kind) or not BuildOps.paint_allowed(self, hex):
		return false
	ProfileBuilds.set_paint(profile, kind, hex)
	save_profile()
	_act("set_paint", "%s:%s" % [kind, hex.to_lower()])
	profile_changed.emit()
	return true


func paint_of(kind: String) -> String:
	return ProfileBuilds.paint_of(profile, kind)


## Adesivos (lista inteira; cada parte guarda os seus na troca de cabine/carga).
func set_decals(list: Array) -> bool:
	var clean: Variant = BuildOps.clean_decals(list)
	if clean == null:
		return false
	profile["decals"] = clean
	save_profile()
	_act("set_decals", JSON.stringify(clean))
	profile_changed.emit()
	return true


func set_light_pattern(id: String) -> bool:
	if not id in LightPatterns.IDS:
		return false
	profile["light_pattern"] = id
	save_profile()
	_act("set_light_pattern", id)
	profile_changed.emit()
	return true


## Modelos salvos de uma parte (lista do perfil: nao altere direto).
func presets(kind: String) -> Array:
	return ProfileBuilds.presets(profile, kind)


## Salva a cabine ou a carga em uso como modelo `name` (substitui o de mesmo nome). Devolve "" ou o motivo
## ("name" | "full" | "kind").
func save_preset(kind: String, name: String) -> String:
	var why: String = ProfileBuilds.save_block(profile, kind, name)
	if why != "":
		return why
	var from: String = BuildOps.cab_key(self) if kind == ProfileBuilds.CAB else String(profile.get("body", "base"))
	ProfileBuilds.save_preset(profile, kind, name, from)
	save_profile()
	_act("save_preset", "%s:%s" % [kind, ProfileBuilds.clean_name(name)])
	profile_changed.emit()
	return ""


## O que carregar o modelo faria (sem mudar nada): BuildOps.plan.
func preset_plan(kind: String, name: String) -> Dictionary:
	return BuildOps.plan(self, kind, name)


## Carrega o modelo salvo: instala so o que o jogador tem e cabe; devolve o plano com a lista do que faltou.
func load_preset(kind: String, name: String) -> Dictionary:
	var pl: Dictionary = BuildOps.load_preset(self, kind, name)
	if bool(pl.get("ok", false)):
		save_profile()
		_act("load_preset", "%s:%s" % [kind, ProfileBuilds.clean_name(name)])
		profile_changed.emit()
	return pl


func delete_preset(kind: String, name: String) -> bool:
	if not ProfileBuilds.delete_preset(profile, kind, name):
		return false
	save_profile()
	_act("delete_preset", "%s:%s" % [kind, ProfileBuilds.clean_name(name)])
	profile_changed.emit()
	return true


## T-493: acao de vaga de caminhao (FleetOps.NAMES). Devolve "" (feito, gravado e avisado a rede) ou a chave do motivo.
func fleet_do(action: String, arg: String) -> String:
	var why: String = FleetOps.run(self, action, arg)
	if why == "":
		save_profile()
		_act(action, arg)
		profile_changed.emit()
	return why


## T-500: ao sair da garagem, o caminhao em edicao volta a ser o principal (acao de rede, o servidor faz igual).
## Devolve true se trocou. Desligado ou ja no principal: nao faz nada.
func fleet_end_edit() -> bool:
	if not TruckFleet.on() or not TruckFleet.editing_other(profile):
		return false
	return fleet_do("fleet_edit", str(TruckFleet.main_slot(profile))) == ""


## T-493: cria/acerta a frota (VIP que venceu, vaga estornada) e grava se mudou. Desligado: nao faz nada.
func fleet_refresh() -> bool:
	if not FleetOps.ensure(self):
		return false
	save_profile()
	return true


## Modelo do perfil, se ele pode usar (T-218: modelo pago nao comprado vira o baú medio no descritor).
func _usable_body() -> String:
	var body: String = String(profile.get("body", "base"))
	return body if body_owned(body) else "base"


func configure_truck(t: TruckSim) -> void:
	TruckConfig.apply(t, truck_descriptor())


## Protecao por zona das pecas instaladas: {zona: [durabilidade atual, durabilidade maxima]}.
func zone_protection() -> Dictionary:
	var out: Dictionary = {"front": [0.0, 0.0], "rear": [0.0, 0.0], "left": [0.0, 0.0], "right": [0.0, 0.0]}
	for d in installed_part_defs():
		if d.durability <= 0.0:
			continue
		var own: Dictionary = profile["owned"][String(d.id)]
		var cur: float = 0.0 if bool(own["broken"]) else float(own["dur"])
		for z in d.zones:
			if out.has(String(z)):
				out[String(z)][0] += cur
				out[String(z)][1] += d.durability
	return out


## Pontos de destaque da pintura e dos adesivos (StyleCatalog).
func style_points() -> int:
	return StyleCatalog.paint_points(String(profile.get("paint", "#e9eef5"))) + StyleCatalog.decal_points(profile.get("decals", []) as Array)


## Nota de DESTAQUE: pecas instaladas e inteiras (inclui murais e calotas) + escape + pintura + adesivos.
func destaque() -> int:
	return total_fame_rating()


## (nome antigo) mesma coisa que destaque().
func total_fame_rating() -> int:
	var f: int = style_points()
	for d in installed_part_defs():
		var own: Dictionary = profile["owned"][String(d.id)]
		if not bool(own["broken"]):
			f += roundi(float(d.fame) * (1.0 - clampf(float(own.get("scratch", 0.0)), 0.0, 1.0)))
	var exh: ExhaustDef = load("res://data/engines/%s.tres" % profile["exhaust"]) as ExhaustDef
	if exh != null:
		f += exh.fame
	return f


## Tempo estimado de 0 a 100 km/h (s) da montagem atual, rodando a propria simulacao numa reta.
func estimate_zero_to_100() -> float:
	var t := TruckSim.new()
	configure_truck(t)
	var track := Track.new()
	track.add_section(8000.0, 0.0)
	var cmd := Commands.make(0.0, 1.0, 0.0)
	var time: float = 0.0
	while t.speed < 100.0 / 3.6 and time < 90.0:
		t.step(RaceSim.FIXED_DT, cmd, track)
		time += RaceSim.FIXED_DT
	return time


func total_mass() -> float:
	var t := TruckSim.new()
	configure_truck(t)
	return t.mass


# ---------------------------------------------------------------- reparo (P43)

func part_repair_cost(id: String) -> int:
	var d: PartDef = part(id)
	if d == null or not owns(id):
		return 0
	if EcoGame.on("reparo_tempo"):                           # T-434: pagar na hora = preco x dano x 0,3
		return EcoGame.paid_repair_cost(self, id)
	var own: Dictionary = profile["owned"][id]
	if d.durability <= 0.0:                                  # mural: repintar
		return roundi(float(d.price) * REPAINT_FACTOR * clampf(float(own["scratch"]), 0.0, 1.0))
	var missing: float = 1.0 - float(own["dur"]) / d.durability
	if bool(own["broken"]):
		missing = 1.0
	return roundi(float(d.price) * missing * REPAIR_FACTOR)


func system_repair_cost(system: String) -> int:
	var health: float = float(profile["systems"][system])
	if EcoGame.on("reparo_tempo"):                           # T-434: 12.000 / 8.000 x dano
		return EcoGame.system_repair_cost(health, system)
	return roundi(float(SYSTEM_REPAIR_PRICE[system]) * (1.0 - health / 100.0))


func total_repair_cost() -> int:
	var c: int = 0
	for id in profile["owned"]:
		c += part_repair_cost(String(id))
	for s in SYSTEM_REPAIR_PRICE:
		c += system_repair_cost(String(s))
	return c


func repair_part(id: String) -> bool:
	var c: int = part_repair_cost(id)
	if c <= 0 or money() < c:
		return false
	var d: PartDef = part(id)
	profile["money"] = money() - c
	CareerStats.note_spend(profile, "repair", c)      # T-485
	(profile["owned"][id] as Dictionary).merge({"dur": d.durability, "broken": false, "scratch": 0.0}, true)   # T-434: guarda `paid`
	save_profile()
	_act("repair_part", id)
	profile_changed.emit()
	return true


func repair_system(system: String) -> bool:
	var c: int = system_repair_cost(system)
	if c <= 0 or money() < c:
		return false
	profile["money"] = money() - c
	CareerStats.note_spend(profile, "repair", c)      # T-485
	profile["systems"][system] = 100.0
	save_profile()
	_act("repair_system", system)
	profile_changed.emit()
	return true


## Repara tudo o que o dinheiro permitir, do mais barato ao mais caro. Devolve o total gasto.
func repair_all() -> int:
	var spent: int = 0
	_mute_actions = true
	var items: Array = []
	for id in profile["owned"]:
		var c: int = part_repair_cost(String(id))
		if c > 0:
			items.append({"kind": "part", "id": String(id), "cost": c})
	for s in SYSTEM_REPAIR_PRICE:
		var c2: int = system_repair_cost(String(s))
		if c2 > 0:
			items.append({"kind": "system", "id": String(s), "cost": c2})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["cost"]) < int(b["cost"]))
	for it in items:
		if money() < int(it["cost"]):
			continue
		var ok: bool = repair_part(String(it["id"])) if it["kind"] == "part" else repair_system(String(it["id"]))
		if ok:
			spent += int(it["cost"])
	_mute_actions = false
	if spent > 0:
		_act("repair_all", "")
	return spent


## T-434 (reparo_tempo): manda a peca para a oficina gratis (fila, sem pagar). Devolve false se nao ha o que fazer.
func repair_part_free(id: String) -> bool:
	if EcoGame.repair_free(self, id) <= 0:
		return false
	save_profile()
	_act("repair_free", id)
	profile_changed.emit()
	return true


## T-434: todas as pecas danificadas para a fila da oficina gratis (a mais rapida primeiro). Devolve quantas foram.
func repair_all_free() -> int:
	var n: int = 0
	_mute_actions = true
	for id in EcoGame.damaged_parts(self):
		if EcoGame.repair_free(self, id) > 0:
			n += 1
	_mute_actions = false
	if n > 0:
		save_profile()
		_act("repair_all_free", "")
		profile_changed.emit()
	return n


## Peca quebrada: comprar uma nova custa o preco cheio (alternativa ao reparo).
func buy_new_replacement(id: String) -> bool:
	var d: PartDef = part(id)
	if d == null or money() < EcoGame.part_price(d) or EcoGame.in_shop(self, id):
		return false
	var price: int = EcoGame.part_price(d)
	profile["money"] = money() - price
	CareerStats.note_spend(profile, "parts", price)   # T-485: peca nova no lugar da quebrada
	profile["owned"][id] = {"dur": d.durability, "broken": false, "scratch": 0.0, "paid": price}
	save_profile()
	_act("buy_new", id)
	profile_changed.emit()
	return true


## Executa uma acao de perfil pelo nome (o servidor usa isto para validar compras/reparos online).
func apply_action(action: String, arg: String) -> bool:
	if ShopActions.handles(action):                  # T-489: o cliente so pede; preco e saldo sao os do servidor
		return ShopActions.run(self, action, arg)
	if VipActions.handles(action):                   # T-496: VIP e troca de nome (o servidor confere com a carteira dele)
		return VipActions.run(self, action, arg)
	if FleetOps.handles(action):                     # T-493: vagas de caminhao (servidor confere com as mesmas regras)
		return fleet_do(action, arg) == ""
	if EngineSoundShop.handles(action):              # T-506: sons de motor (compra com iene e escolha por caminhao)
		return EngineSoundShop.run(self, action, arg)
	match action:
		"buy_part":
			var d: PartDef = part(arg)
			return d != null and buy(d)
		"install":
			return install(arg)
		"uninstall":
			uninstall(arg)
			return true
		"install_top":                                # T-215: 2o nivel do deque
			return install_top(arg)
		"sell":
			sell(arg)
			return true
		"buy_mech":
			return buy_mech(arg)
		"perf_up":                                    # T-600: proximo nivel da Oficina (preco, saldo e trava do perfil daqui)
			return PerfOps.upgrade(self, arg)
		"install_mech":
			return install_mech(arg)
		"repair_part":
			return repair_part(arg)
		"repair_system":
			return repair_system(arg)
		"repair_all":
			return repair_all() > 0
		"repair_free":                                # T-434: oficina gratis com espera
			return repair_part_free(arg)
		"repair_all_free":
			return repair_all_free() > 0
		"buy_new":
			return buy_new_replacement(arg)
		"buy_body":                                   # T-218: caminhao de homenagem
			return buy_body(arg)
		"set_horn":                                   # T-173
			set_horn(arg)
			return true
		"set_voice":                                  # T-276
			return set_voice(arg)
		"set_avatar":                                 # T-485: so ids da galeria (AvatarCatalog)
			return set_avatar(arg)
		"set_part_color":                             # T-211: "id:cor"
			var pc: PackedStringArray = arg.split(":")
			return pc.size() == 2 and set_part_color(pc[0], pc[1])
		"set_part_light":                             # T-214: "id:led|neon:luz"
			var pl: PackedStringArray = arg.split(":")
			return pl.size() == 3 and set_part_light(pl[0], pl[1], pl[2])
		"set_part_side":                              # T-256: "id:both|left|right"
			var pd: PackedStringArray = arg.split(":")
			return pd.size() == 2 and set_part_side(pd[0], pd[1])
		"set_part_img":                               # T-283: "id:color|factory|<id da pintura>" (tampa da graneleira/lona)
			var pg: PackedStringArray = arg.split(":")
			return pg.size() == 2 and set_part_img(pg[0], pg[1])
		"set_part_pos":                               # T-282: "id:top|under" (segunda parte do teto)
			var pp: PackedStringArray = arg.split(":")
			return pp.size() == 2 and set_part_pos(pp[0], pp[1])
		"set_part_art":                               # T-256: "id:celula" (-1 = sem arte)
			var pa: PackedStringArray = arg.split(":")
			return pa.size() == 2 and pa[1].is_valid_int() and set_part_art(pa[0], int(pa[1]))
		"set_part_ledopt":                            # T-272 e4a: "id:1|0" (LED do retrovisor)
			var lo: PackedStringArray = arg.split(":")
			return lo.size() == 2 and lo[1] in ["0", "1"] and set_part_ledopt(lo[0], lo[1] == "1")
		"set_part_pattern":                           # T-340: "id:steady|sequential|alternate|breathing" (modo das luzes)
			var pm: PackedStringArray = arg.split(":")
			return pm.size() == 2 and set_part_pattern(pm[0], pm[1])
		"set_part_sign":                              # T-211: "id:celula"
			var ps: PackedStringArray = arg.split(":")
			return ps.size() == 2 and ps[1].is_valid_int() and set_part_sign(ps[0], int(ps[1]))
		# T-273 (protocolo 24): troca de cabine/carga, cor de cada parte, adesivos, luzes e modelos salvos
		"select_body":
			return select_body(arg)
		"select_cab":
			return select_cab(arg)
		"set_paint":                                  # "cab|body:#hex"
			var sp: PackedStringArray = ProfileBuilds.split_arg(arg)
			return set_paint(sp[0], sp[1])
		"set_decals":                                 # lista em JSON
			var dl: Variant = JSON.parse_string(arg)
			return dl is Array and set_decals(dl)
		"set_light_pattern":
			return set_light_pattern(arg)
		"save_preset":                                # "cab|body:nome"
			var sv: PackedStringArray = ProfileBuilds.split_arg(arg)
			return save_preset(sv[0], sv[1]) == ""
		"load_preset":
			var lp: PackedStringArray = ProfileBuilds.split_arg(arg)
			return bool(load_preset(lp[0], lp[1]).get("ok", false))
		"delete_preset":
			var dp: PackedStringArray = ProfileBuilds.split_arg(arg)
			return delete_preset(dp[0], dp[1])
	return false


# ---------------------------------------------------------------- resultado da corrida

## Aplica o resultado: dinheiro, Fama, dano persistente (pecas e sistemas) e progresso da rota.
func apply_race_result(res: Dictionary, route_id: String, truck: TruckSim) -> void:
	res["grade"] = RaceGrade.of(res)                                  # T-308: grade and highlights for the result screen
	res["highlights"] = RaceHighlights.apply(profile, res, route_id)  # (before the route record below is overwritten)
	var stat_info: Dictionary = _race_stat_info(truck)                # T-485: Carreira (antes de gravar o dano)
	profile["money"] = money() + int(res["pay"])
	profile["fame"] = fame() + int(res["fame"])
	for p in truck.loadout:
		var id: String = String(p["id"])
		if owns(id):
			var own: Dictionary = profile["owned"][id]
			own["dur"] = float(p["dur"])
			own["broken"] = bool(p["broken"])
	profile["systems"]["engine"] = float(truck.systems["engine"])
	profile["systems"]["steering"] = float(truck.systems["steering"])
	for d in installed_part_defs():          # murais (sem durabilidade) riscam a cada batida lateral (T-436: encosto risca pouco)
		if d.durability <= 0.0:
			var own2: Dictionary = profile["owned"][String(d.id)]
			own2["scratch"] = minf(float(own2["scratch"]) + DamageModel.MURAL_SCRATCH_PER_HIT * truck.side_scuff, 1.0)
	if route_id != "" and not bool(res.get("debug_start", false)):   # T-328: `--start=` runs are not records
		var rec: Dictionary = (profile["routes_done"] as Dictionary).get(route_id, {})
		var t: float = float(res["time"])
		var won: bool = String(res.get("outcome", "win")) == "win"
		if won and RaceRecord.improves(rec, route_id, t):        # T-328: an impossible old "record" gets replaced
			RaceRecord.store(rec, route_id, t)                    # T-354: + comprimento do trecho (o antigo fica em old_best)
		rec["best_position"] = mini(int(rec.get("best_position", 9)), int(res["position"]))
		if won:
			rec["won"] = true
		(profile["routes_done"] as Dictionary)[route_id] = rec
	FreightPlays.note(profile, pending_contract, res)   # T-518: rota de frete ja jogada (FEITA x N, melhor tempo)
	if not pending_contract.is_empty() and String(res.get("outcome", "win")) != "win":
		pending_contract = {}                     # derrota: o contrato continua no quadro para tentar de novo
	if not pending_contract.is_empty():           # contrato concluido: historico + quadro novo
		var c: Dictionary = pending_contract.duplicate()
		c["paid"] = int(res["pay"])
		c["position"] = int(res["position"])
		var hist: Array = contracts_state()["done"]
		hist.push_front(c)
		if hist.size() > 10:
			hist.resize(10)
		refresh_contracts(false)
		pending_contract = {}
	stat_info["damage_yen"] = maxi(total_repair_cost() - int(stat_info["repair_before"]), 0)
	CareerStats.note_race(profile, res, stat_info)                    # T-485
	last_result = res
	save_profile()
	profile_changed.emit()


## T-485: what the Carreira needs from a race, read BEFORE the profile gets the new damage: freight (a contract was
## being delivered), km, top speed, crashes, parts that break now and the repair bill before (damage = the difference).
func _race_stat_info(truck: TruckSim) -> Dictionary:
	var broke: int = 0
	if truck != null:
		for p in truck.loadout:
			var own: Variant = (profile["owned"] as Dictionary).get(String(p["id"]), null)
			if bool(p["broken"]) and own is Dictionary and not bool((own as Dictionary).get("broken", false)):
				broke += 1
	return {"freight": not pending_contract.is_empty(), "broke": broke, "repair_before": total_repair_cost(),
		"km_m": maxf(truck.z, 0.0) if truck != null else 0.0, "top_speed": truck.top_speed if truck != null else 0.0,
		"crashes": truck.side_hits + truck.jolts if truck != null else 0}


func route_unlocked(r: RouteDef) -> bool:
	return fame() >= r.fame_required


func route_won(id: String) -> bool:
	return bool(((profile["routes_done"] as Dictionary).get(id, {}) as Dictionary).get("won", false))


# ---------------------------------------------------------------- T-313: campanha por capitulos e etapas

## T-369: the protagonist the player chose for the Campaign ("male_protagonist" | "female_protagonist"; "" = not chosen yet).
func protagonist() -> String:
	var id: String = String(profile.get("protagonist", ""))
	return id if CharacterPortrait.PROTAGONISTS.has(id) else ""


func set_protagonist(id: String) -> void:
	if not CharacterPortrait.PROTAGONISTS.has(id):
		return
	profile["protagonist"] = id
	save_profile()
	profile_changed.emit()


func campaign() -> CampaignDef:
	return CampaignDef.main()


## Proxima etapa da campanha (a primeira nao vencida); null = tudo vencido.
func campaign_next() -> CampaignStageDef:
	return CampaignProgress.next_stage(profile, campaign())


func campaign_status(stage: CampaignStageDef) -> String:
	return CampaignProgress.status(profile, fame(), stage, campaign())


## O rival da etapa aceita o desafio? (Fama e Destaque minimos do RivalDef, como nos fretes.) {ok, name, line, ...}
func stage_refusal(stage: CampaignStageDef) -> Dictionary:
	var rv: RivalDef = stage.rival() if stage != null else null
	if rv == null:
		return {"ok": true}
	var ok: bool = Settings.dev_unlock or (fame() >= rv.min_fame and destaque() >= rv.min_destaque)
	var need: int = EcoGame.stage_min_destaque(String(stage.id))   # T-434: Destaque minimo da fase (curva_preco)
	if ok and not Settings.dev_unlock and destaque() < need:
		return {"ok": false, "name": RivalDef.shown_name(rv), "min_fame": rv.min_fame, "min_destaque": need,
			"line": Tr.t("eco.stage_needs_destaque", [need, need - destaque()])}
	return {"ok": ok, "name": RivalDef.shown_name(rv), "min_fame": rv.min_fame, "min_destaque": maxi(rv.min_destaque, need),
		"line": "" if ok else Tr.t(rv.refuse_key) if rv.refuse_key != "" else "..."}


## Prepara a corrida da etapa: rota, rival e hora vem da etapa; o frete e o melhor contrato do trecho que cabe no bau.
func start_stage(stage: CampaignStageDef) -> void:
	EcoGame.before_race(self, "stage")              # T-434: reparo de estrada e 1 de combustivel (a tela ja conferiu)
	pending_stage = stage
	pending_climate = ""                          # T-354: a etapa manda na hora
	pending_quick = false
	pending_route = stage.route()
	pending_contract = {}
	campaign_outro = {}
	for c in contract_board():
		if String(c["route"]) == String(stage.race_route_id()) and contract_block_reason_for_stage(c) == "":
			if pending_contract.is_empty() or int(c["reward"]) > int(pending_contract["reward"]):
				pending_contract = (c as Dictionary).duplicate()
	if pending_contract.has("froute"):            # T-513: a fase corre a pista e o prazo DELA (a rota de frete e so do Mercado)
		pending_contract.erase("froute")
		pending_contract["deadline_s"] = roundf(pending_route.deadline() * (Contracts.PERISHABLE_DEADLINE
			if String(pending_contract.get("trait", "")) == "perishable" else 1.0)) if pending_route != null else 0.0


## Como contract_block_reason, mas sem a recusa do rival da ROTA (na etapa o rival e o da etapa).
func contract_block_reason_for_stage(c: Dictionary) -> String:
	if Contracts.missing_body(c, String(profile.get("body", "base"))) != &"":
		return "body"
	if float(c["weight_t"]) > capacity_t():
		return "weight"
	return ""


## T-397: entrega um item de premio de chefe (chave de BossRewards: id = peca, "mech:<id>" = item mecanico), de graca.
func grant_boss_item(key: String) -> void:
	var id: String = BossRewards.id_of(key)
	match BossRewards.kind_of(key):
		"part":
			var d: PartDef = part(id)
			if d != null and not owns(id):
				add_owned(d)
		"mech":
			if mech_def(id) != null:
				if not (profile.get("owned_mech", null) is Dictionary):
					profile["owned_mech"] = {}
				(profile["owned_mech"] as Dictionary)[id] = true


## Depois de apply_race_result numa etapa: grava o progresso e paga o premio da PRIMEIRA vitoria (dinheiro, Fama e
## a peca exclusiva, que vai para a garagem sem instalar). Guarda `campaign_outro` para a tela da Campanha mostrar o
## dialogo de depois e o premio. Devolve o premio ({first, money, fame, part, won}).
func apply_campaign_result(res: Dictionary) -> Dictionary:
	if pending_stage == null:
		return {}
	var stage: CampaignStageDef = pending_stage
	var rw: Dictionary = CampaignProgress.record(profile, stage, res)
	if bool(rw.get("first", false)):
		rw["money"] = EcoGame.stage_reward_money(int(rw["money"]))   # T-434: premio x0,5 (o que a tela mostra = o creditado)
		var key: String = "money_real" if profile.has("money_real") else "money"   # modo de teste: o premio e real
		profile[key] = int(profile.get(key, 0)) + int(rw["money"])
		CareerStats.note_earned(profile, int(rw["money"]))   # T-485
		profile["fame"] = int(profile.get("fame", 0)) + int(rw["fame"])
		for pid in String(rw["part"]).split(",", false):
			var d: PartDef = part(pid.strip_edges())
			if d != null and not owns(String(d.id)):
				add_owned(d)
	var ids: PackedStringArray = String(rw.get("part", "")).split(",", false)
	var got: bool = false
	for key in BossRewards.due(profile, CampaignDef.main()):   # T-397: premios do chefe (2a vitoria; Renji/Daichi 1a)
		grant_boss_item(key)
		if BossRewards.kind_of(key) == "part":       # a tela do fim mostra "Peça exclusiva na garagem" de cada peca
			ids.append(key)
			got = true
	if got:
		rw["part"] = ",".join(ids)
	campaign_outro = {"stage": String(stage.id), "won": bool(rw.get("won", false)), "reward": rw}
	pending_stage = null
	save_profile()
	profile_changed.emit()
	return rw


# ---------------------------------------------------------------- contratos (Mercado de fretes)

## Estado salvo dos contratos: {"seed", "list", "done"} (cria se o perfil e antigo).
func contracts_state() -> Dictionary:
	if not profile.has("contracts") or not (profile["contracts"] is Dictionary):
		profile["contracts"] = {"seed": randi() % 1000000, "list": [], "done": []}
	return profile["contracts"]


## Quadro atual (gera se estiver vazio ou se nao tiver nenhum frete que o modelo atual possa levar em algum trecho
## liberado: trocar de bau para graneleira na garagem, por exemplo, sorteia um quadro novo; T-145).
func contract_board() -> Array:
	var st: Dictionary = contracts_state()
	if (st["list"] as Array).is_empty() or not board_serves_body(st["list"]):
		refresh_contracts(false)
	return st["list"]


## Todo trecho que aparece no quadro tem pelo menos um contrato que o modelo atual leva (peso e tipo de carroceria)?
func board_serves_body(list: Array) -> bool:
	var body: String = String(profile.get("body", "base"))
	var routes: Dictionary = {}
	for c in list:
		var rid: String = String((c as Dictionary).get("route", ""))
		routes[rid] = bool(routes.get(rid, false)) or Contracts.fits(c, body)
	for rid in routes:
		if not bool(routes[rid]):
			return false
	return true


## Sorteia um quadro novo (nova semente). `save` = gravar ja.
func refresh_contracts(save: bool = true) -> void:
	var st: Dictionary = contracts_state()
	st["seed"] = (int(st["seed"]) * 1103515245 + 12345) % 2147483647
	st["list"] = Contracts.generate(int(st["seed"]), FreightMarket.all_routes(), route_unlocked, String(profile.get("body", "base")))
	if save:
		save_profile()
		profile_changed.emit()


func capacity_t() -> float:
	return Contracts.capacity_t(String(profile.get("body", "base")))


## Motivo para nao poder aceitar ("" = pode).
func contract_block_reason(c: Dictionary) -> String:
	var missing: StringName = Contracts.missing_body(c, String(profile.get("body", "base")))
	if missing != &"":
		return Tr.t("reason.needs_" + String(missing))          # PRECISA DE BAÚ / PRECISA DE GRANELEIRA
	if float(c["weight_t"]) > capacity_t():
		var kind: StringName = Contracts.body_kind(String(profile.get("body", "base")))
		return Tr.t("reason.small_box" if kind == &"box" else "reason.small_" + String(kind))   # open / tank (T-218)
	if not bool(rival_refusal(String(c.get("route", ""))).get("ok", true)):
		return Tr.t("reason.rival_refuses")
	return ""


## O rival do trecho aceita o desafio? Exige Fama e destaque minimos. Devolve {ok, name, line, min_fame, min_destaque}.
## `line` e a fala curta de recusa (vazia se aceitou).
func rival_refusal(route_id: String) -> Dictionary:
	var rd: RouteDef = load("res://data/routes/%s.tres" % route_id) as RouteDef if ResourceLoader.exists("res://data/routes/%s.tres" % route_id) else null
	if rd == null or String(rd.rival_id) == "":
		return {"ok": true}
	var rv: RivalDef = RivalCatalog.find(String(rd.rival_id))
	if rv == null:
		return {"ok": true}
	var ok: bool = Settings.dev_unlock or (fame() >= rv.min_fame and destaque() >= rv.min_destaque)
	return {"ok": ok, "name": RivalDef.shown_name(rv), "min_fame": rv.min_fame, "min_destaque": rv.min_destaque,
		"line": "" if ok else Tr.t(rv.refuse_key) if rv.refuse_key != "" else "..."}


## Aceita o contrato: a proxima corrida usa o trecho, o valor e a carga dele.
func accept_contract(c: Dictionary) -> void:
	EcoGame.before_race(self, "freight")            # T-434: reparo de estrada e 1 de combustivel (a tela ja conferiu)
	pending_stage = null                          # T-584: fase abandonada (pausa > menu) nao vira esta corrida (perdia a musica do frete)
	pending_climate = ""                          # T-354: frete corre no horario do trecho
	pending_quick = false
	pending_contract = c.duplicate()
	pending_route = load("res://data/routes/%s.tres" % c["route"]) as RouteDef
