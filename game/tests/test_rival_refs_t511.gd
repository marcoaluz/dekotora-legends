extends TestCase
## T-511: no campaign stage, character, route, boss paint, shop kit or menu yard truck points to a rival that does not
## exist (data/rivals/<id>/). A rival deleted or renamed in the editor used to crash the main menu ("Invalid access to
## property 'body' on Nil"). The game now falls back to a generic bot rival (RivalCatalog.find_or_stub) with a warning;
## this test lists every dangling reference (lines RIVAL_AUSENTE_T511) so it is fixed in the data.


func _files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		var n: String = String(f).trim_suffix(".remap")
		if n.ends_with(".tres") and not n in out:
			out.append(n)
	out.sort()
	return out


func _missing(id: String) -> bool:
	return id != "" and not RivalCatalog.exists(id)


## Every reference to a rival id in the game data: [{"id", "where"}].
func _refs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in CampaignDef.main().all_stages():
		out.append({"id": String(s.rival_id), "where": "fase %s (rival_id)" % s.id})
		var sd: StageDef = s.stage_def()
		if sd != null and sd.character_id != "":
			var c: CharacterDef = CharacterRegistry.find(sd.character_id)
			check(c != null, "fase %s: personagem %s existe" % [s.id, sd.character_id])
			if c != null:
				out.append({"id": c.rival_id, "where": "fase %s (personagem %s)" % [s.id, c.id]})
	for c in CharacterRegistry.all():
		out.append({"id": c.rival_id, "where": "personagem %s" % c.id})
	for f in _files("res://data/routes/"):
		var r: RouteDef = load("res://data/routes/" + f) as RouteDef
		if r != null:
			out.append({"id": String(r.rival_id), "where": "rota %s" % r.id})
	for f in _files("res://data/parts/"):
		var d: PartDef = load("res://data/parts/" + f) as PartDef
		if d != null:
			out.append({"id": d.reward_of, "where": "peca %s (reward_of)" % d.id})
	for f in _files("res://data/shop/kits/"):
		var k: KitDef = load("res://data/shop/kits/" + f) as KitDef
		if k != null:
			out.append({"id": k.boss, "where": "kit %s (boss)" % k.id})
	var yard: Array = load("res://scripts/ui/menu_bg/menu_bg_truck_stop.gd").get_script_constant_map().get("YARD_RIVALS", [])
	check(not yard.is_empty(), "o patio do menu tem rivais")
	for id in yard:
		out.append({"id": String(id), "where": "patio do menu (YARD_RIVALS)"})
	return out


func test_no_reference_to_a_missing_rival() -> void:
	var bad: Array[String] = []
	for r in _refs():
		if _missing(String(r["id"])):
			bad.append("%s -> %s" % [r["where"], r["id"]])
			print("RIVAL_AUSENTE_T511 %s aponta para '%s' (nao existe em data/rivals/)" % [r["where"], r["id"]])
	check(bad.is_empty(), "rivais inexistentes: %s" % ", ".join(bad))


func test_first_boss_is_boss_kanto_02() -> void:
	var f01: CampaignStageDef = CampaignDef.main().stage("f01")
	check_eq(String(f01.rival_id), "boss_kanto_02", "fase 1: o chefe 1 e o boss_kanto_02")
	check_eq(CharacterRegistry.find("daigo_tanaka").rival_id, "boss_kanto_02", "Daigo Tanaka corre como boss_kanto_02")
	check(f01.rival() != null and not RivalCatalog.is_stub(f01.rival()), "fase 1 acha o rival de verdade")


func test_missing_rival_gives_a_generic_bot() -> void:
	var rv: RivalDef = RivalCatalog.find_or_stub("t511_rival_apagado", "teste T-511")
	check(rv != null and RivalCatalog.is_stub(rv), "rival ausente vira bot generico")
	check(not rv.boss and rv.body == "" and rv.part_ids.is_empty(), "bot generico: sem chefe, sem pecas, modelo sorteado")
	check(RivalCatalog.find_or_stub("t511_rival_apagado", "outro lugar") == rv, "o mesmo bot para o mesmo id")
	check(RivalCatalog.find_or_stub("", "teste") == null, "id vazio = sem rival")
	check(not RivalCatalog.is_stub(RivalCatalog.find_or_stub("rival_coast", "teste")), "rival que existe volta ele mesmo")
	# what the race and the menu do with it (crashed before T-511 with a null rival)
	var lv: RivalLevelDef = RivalLevelDef.from_legacy(rv, 1, "base")
	check_eq(lv.body, "base", "caminhao antigo do bot generico")
	var ch: Dictionary = RivalAppearance.choose({}, rv, "f01", 0)
	check(ch.has("level"), "escolhe o nivel sem quebrar")
	check(RivalDef.shown_name(rv) != "", "tem nome na tela")


func test_character_and_stage_with_missing_rival_do_not_crash() -> void:
	var c := CharacterDef.new()
	c.id = &"t511_personagem"
	c.rival_id = "t511_rival_apagado"
	check(RivalCatalog.is_stub(c.rival()), "personagem com rival apagado = bot generico")
	var s := CampaignStageDef.new()
	s.id = &"t511_fase"
	s.rival_id = &"t511_rival_apagado"
	check(RivalCatalog.is_stub(s.rival()), "fase com rival apagado = bot generico")


func test_old_id_still_finds_the_rival() -> void:
	if not RivalCatalog.exists("boss_kanto_02"):
		check(false, "boss_kanto_02 existe")
		return
	if RivalCatalog.exists("boss_kanto"):
		return                                           # a real boss_kanto again: no alias in use
	check_eq(String(RivalCatalog.find("boss_kanto").id), "boss_kanto_02", "id antigo acha o chefe 1 renomeado")
	var p: Dictionary = {RivalAppearance.KEY: {"boss_kanto": 1}}
	check_eq(RivalAppearance.encounters(p, "boss_kanto_02"), 1, "encontro salvo com o id antigo conta")
	check_eq(RivalAppearance.record(p, "boss_kanto_02"), 2, "o proximo encontro soma")
	check(not (p[RivalAppearance.KEY] as Dictionary).has("boss_kanto"), "o id antigo sai do save")
