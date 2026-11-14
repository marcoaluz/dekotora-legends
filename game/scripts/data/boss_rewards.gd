class_name BossRewards
extends RefCounted
## T-397 (regra do Marco): o que um CHEFE da quando e vencido RivalDef.reward_wins vezes na Campanha (padrao 2 = o 2o
## encontro, a revanche f06-f10; Renji e Daichi tem um encontro so: 1, decisao do Marco 2026-11-14). A lista de itens =
##   - as PINTURAS do chefe (PartDef.reward_of = id do chefe nos encaixes de pintura: mural, traseira, teto), lendarias,
##     ligadas sozinhas (peca nova com reward_of entra na lista sem mexer aqui);
##   - mais RivalDef.win_rewards: outros itens, "part:<id da peca>" ou "mech:<id do item mecanico>".
## Vitoria = fase de chefe DIFERENTE desse rival ganha na Campanha (o `won` que o save ja guarda por fase; repetir a
## mesma fase nao conta de novo). Atingiu: os itens vao de graca UMA vez (`given` da Campanha, o mesmo da T-337: peca
## vendida nao volta). Antes disso a garagem mostra cadeado e "Venca <chefe> pela 2a vez" (GarageShop.boss_locked); o
## editor de rivais (tudo "possuido") e o modo de teste liberam. Codigo puro (sem cena): GameState chama `due` no fim da
## corrida da Campanha e ao abrir o perfil (idempotente) e entrega com `GameState.grant_boss_item`.
## Chave de item: id puro = peca; "mech:<id>" = item mecanico. Tipo desconhecido fica pendente (nao e marcado como dado).

const PARTS_DIR := "res://data/parts/"
const KINDS: Array[String] = ["part", "mech"]

static var _by_rival: Dictionary = {}               # rival id -> Array[String] (pinturas do chefe, ordem do disco)
static var _scanned: bool = false


## Pinturas do chefe (ids em ordem alfabetica do arquivo).
static func paints_of(rival_id: String) -> Array[String]:
	_scan()
	var out: Array[String] = []
	out.assign(_by_rival.get(rival_id, []))
	return out


## Todos os itens do chefe (chaves): as pinturas + RivalDef.win_rewards ("part:x" vira "x").
static func items_of(rival_id: String) -> Array[String]:
	var out: Array[String] = paints_of(rival_id)
	var rv: RivalDef = RivalCatalog.find(rival_id)
	if rv != null:
		for raw in rv.win_rewards:
			var k: String = key_of(String(raw))
			if k != "" and not k in out:
				out.append(k)
	return out


## "part:x" -> "x"; "mech:y" -> "mech:y"; "x" (sem tipo) = peca. "" se vazio.
static func key_of(raw: String) -> String:
	var s: String = raw.strip_edges()
	if s.begins_with("part:"):
		return s.substr(5).strip_edges()
	return s


## Tipo da chave ("part", "mech" ou o prefixo desconhecido).
static func kind_of(key: String) -> String:
	var i: int = key.find(":")
	return "part" if i < 0 else key.substr(0, i)


## Id sem o tipo.
static func id_of(key: String) -> String:
	var i: int = key.find(":")
	return key if i < 0 else key.substr(i + 1)


## Chefes com itens (pinturas ou win_rewards).
static func rivals() -> Array[String]:
	_scan()
	var out: Array[String] = []
	out.assign(_by_rival.keys())
	for rv in RivalCatalog.all():
		if rv != null and not rv.win_rewards.is_empty() and not String(rv.id) in out:
			out.append(String(rv.id))
	out.sort()
	return out


## A peca e pintura de chefe (cai nesta regra)?
static func is_boss_paint(d: PartDef) -> bool:
	return d != null and d.reward_of != "" and String(d.slot) in PaintFit.GROUP_SLOTS


## Vitorias necessarias contra o chefe (RivalDef.reward_wins; chefe desconhecido = 2).
static func wins_needed(rival_id: String) -> int:
	var rv: RivalDef = RivalCatalog.find(rival_id)
	return maxi(1, rv.reward_wins) if rv != null else 2


## Motivo da trava de uma peca de premio de chefe: "Venca <chefe>" (`short`, cartao da garagem) ou "premio da Campanha:
## venca <chefe>"; pintura de chefe que pede 2+ vitorias diz "pela Na vez".
static func lock_text(d: PartDef, short: bool) -> String:
	var rv: RivalDef = RivalCatalog.find(d.reward_of)
	var who: String = RivalDef.shown_name(rv) if rv != null else d.reward_of
	var n: int = wins_needed(d.reward_of) if is_boss_paint(d) else 1
	if n >= 2:
		return Tr.t("garage.boss_reward_short_n" if short else "reason.campaign_reward_n", [who, n])
	return Tr.t("garage.boss_reward_short" if short else "reason.campaign_reward", [who])


## Fases de chefe desse rival na Campanha, em ordem.
static func boss_stages(rival_id: String, campaign: CampaignDef) -> Array[CampaignStageDef]:
	var out: Array[CampaignStageDef] = []
	if campaign == null:
		return out
	for s in campaign.all_stages():
		if s.boss and String(s.rival_id) == rival_id:
			out.append(s)
	return out


## Vitorias contra o chefe = fases de chefe diferentes dele ganhas.
static func wins(profile: Dictionary, rival_id: String, campaign: CampaignDef) -> int:
	var n: int = 0
	for s in boss_stages(rival_id, campaign):
		if CampaignProgress.won(profile, String(s.id)):
			n += 1
	return n


## Itens que vencer ESTA fase libera (a fase da N-esima vitoria do chefe; para o resumo do premio).
static func unlocked_by(stage: CampaignStageDef, campaign: CampaignDef) -> Array[String]:
	var out: Array[String] = []
	if stage == null or not stage.boss:
		return out
	var rid: String = String(stage.rival_id)
	var st: Array[CampaignStageDef] = boss_stages(rid, campaign)
	var k: int = wins_needed(rid) - 1
	if k < st.size() and String(st[k].id) == String(stage.id):
		out = items_of(rid)
	return out


## Itens que o perfil acabou de ganhar (vitorias suficientes e ainda nao dados). Marca como dados: chamar de novo nao
## devolve nada. O chamador entrega (GameState.grant_boss_item). Tipo desconhecido: fica de fora e pendente.
static func due(profile: Dictionary, campaign: CampaignDef) -> Array[String]:
	var out: Array[String] = []
	if not (profile.get(CampaignProgress.KEY, null) is Dictionary):
		return out
	for rid in rivals():
		if wins(profile, rid, campaign) < wins_needed(rid):
			continue
		var given: Dictionary = CampaignProgress._given(CampaignProgress.data(profile))
		for key in items_of(rid):
			if given.has(key):
				continue
			if not kind_of(key) in KINDS:
				push_warning("BossRewards: tipo de item desconhecido '%s' (chefe %s): fica pendente" % [key, rid])
				continue
			given[key] = true
			out.append(key)
	return out


static func _scan() -> void:
	if _scanned:
		return
	_scanned = true
	var files: Array = Array(DirAccess.get_files_at(PARTS_DIR))
	files.sort()
	for f in files:
		var name: String = String(f).trim_suffix(".remap")
		if not name.ends_with(".tres"):
			continue
		var d: PartDef = TruckConfig.part_def(name.get_basename())
		if is_boss_paint(d):
			if not _by_rival.has(d.reward_of):
				_by_rival[d.reward_of] = []
			(_by_rival[d.reward_of] as Array).append(String(d.id))
