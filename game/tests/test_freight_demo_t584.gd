extends TestCase
## T-584: on the DEMO the freight market hides freight routes without a music file (EditionDef.freight_needs_music);
## today the 10 routes have music, so the demo shows all 10. The full game never hides. And a Campaign stage left
## halfway (pause > menu) no longer turns the next freight race into the stage (it lost the freight route music).

const IN_TREE := true
const TMP := "user://t584_froutes/"


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _ids(list: Array[FreightRouteDef]) -> Array[String]:
	var out: Array[String] = []
	for r in list:
		out.append(String(r.id))
	return out


func test_every_freight_route_has_its_music_file() -> void:
	StageDef.clear_cache()
	var all: Array[FreightRouteDef] = FreightRouteCatalog.all()
	check_eq(all.size(), 10, "10 rotas de frete")
	for fr in all:
		check(fr.has_music() and FreightRace.stream_of(fr) != null, "%s: musica %s existe e toca" % [fr.id, fr.music])


func test_demo_shows_the_ten_routes_and_hides_a_silent_one() -> void:
	var demo: EditionDef = GameEdition.demo_def()
	check(demo != null and demo.freight_needs_music, "demo.tres esconde rota de frete sem musica")
	check(not EditionDef.new().freight_needs_music, "jogo completo nunca esconde")
	var silent := FreightRouteDef.new()
	silent.id = &"r99"
	silent.route_id = &"kanto_1_coast"
	silent.music = "res://assets/audio/music/frete/nao_existe_t584.ogg"
	check(not demo.allows_freight(silent), "demo: rota sem musica fica fora")
	check(EditionDef.new().allows_freight(silent), "completo: rota sem musica continua")
	var stretches: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
	GameEdition.use_for_tests(demo)
	var n: int = 0
	for s in stretches:
		n += FreightRouteCatalog.shown_of_stretch(s).size()
	check_eq(n, 10, "demo hoje: as 10 rotas aparecem (todas tem musica)")
	# a silent route in a test catalog: the demo hides it, the full game keeps it
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TMP))
	var real: FreightRouteDef = FreightRouteCatalog.find("r01")
	FreightRouteCatalog.root = TMP
	var copy: FreightRouteDef = real.duplicate() as FreightRouteDef
	check_eq(FreightRouteCatalog.save(copy), OK, "copia da r01 gravada")
	check_eq(FreightRouteCatalog.save(silent), OK, "rota sem musica gravada")
	check_eq(_ids(FreightRouteCatalog.shown_of_stretch("kanto_1_coast")), ["r01"] as Array[String], "demo: so a rota com musica")
	GameEdition.use_for_tests(EditionDef.new())
	check_eq(_ids(FreightRouteCatalog.shown_of_stretch("kanto_1_coast")), ["r01", "r99"] as Array[String], "completo: as duas")
	GameEdition.use_for_tests(null)
	FreightRouteCatalog.root = FreightRouteCatalog.DIR
	for f in DirAccess.get_files_at(TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))


func test_market_on_the_demo_lists_the_ten_routes() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = 500
	GameEdition.use_for_tests(GameEdition.demo_def())
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	var fm := FreightMarket.new()
	holder.add_child(fm)
	check_eq(fm.cards.size(), 10, "mercado da demo: 10 rotas de frete")
	holder.free()
	GameEdition.use_for_tests(null)
	gs.new_profile()


func test_freight_after_an_abandoned_stage_keeps_its_music() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var camp: CampaignDef = CampaignDef.main()
	check(camp != null, "campanha existe")
	if camp == null:
		return
	var coast: RouteDef = load("res://data/routes/kanto_1_coast.tres") as RouteDef
	var c: Dictionary = {}
	for b in gs.contract_board():
		if String((b as Dictionary)["route"]) == "kanto_1_coast" and gs.contract_block_reason(b) == "":
			c = Contracts.with_route(b, "r02")
			break
	check(not c.is_empty(), "um frete da costa na rota r02")
	for sid in ["f01", "f03"]:                         # f01 = other stretch (mountain); f03 = the same stretch (coast)
		gs.start_stage(camp.stage(sid))                # the player pressed CORRER on the stage and then left (pause > menu)
		gs.pending_contract = {}                        # what MainMenu._ready does on the way back
		gs.accept_contract(c)
		check(gs.pending_stage == null, "%s abandonada: o frete nao vira a fase" % sid)
		var fr: FreightRouteDef = FreightRace.route_for(gs, coast, false)
		check(fr != null and String(fr.id) == "r02", "%s abandonada: o frete corre a rota r02" % sid)
		check(FreightRace.stream_of(fr) != null, "%s abandonada: com a musica da rota" % sid)
	gs.pending_contract = {}
	gs.pending_route = null
	gs.new_profile()
