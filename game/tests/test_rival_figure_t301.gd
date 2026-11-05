extends TestCase
## T-301: the Marco's Rival1 (Meshy + Mixamo) in the game: light model for the phone (triangles, bones, ETC2 weight),
## idle in a loop, portrait in the CAMPANHA and FRETES screens (photo of the 3D model for the boss, drawn driver for
## the others), photo on the duel band and the 3D figure next to the rival's truck in the opening (not on Baixa).

const IN_TREE := true
const GLB := "res://assets/people/rival1/rival1.glb"


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _rival(id: String) -> RivalDef:
	return load("res://data/rivals/%s.tres" % id) as RivalDef


func test_model_is_light_and_idles_in_a_loop() -> void:
	var f: RivalFigure = RivalFigure.create("rival1")
	check(f != null, "figura rival1 existe")
	_root().add_child(f)
	check(f.playing(), "animacao parada (idle) tocando")
	check_eq(f.anim.current_animation, "idle", "clipe idle")
	check(f.anim.get_animation("idle").loop_mode == Animation.LOOP_LINEAR, "idle em loop")
	var tris: int = f.triangles()
	check(tris > 5000 and tris <= 12000, "no maximo 12 mil triangulos (tem %d)" % tris)
	var skel: Array[Node] = f.model.find_children("*", "Skeleton3D", true, false)
	check(not skel.is_empty() and (skel[0] as Skeleton3D).get_bone_count() <= 80, "esqueleto leve")
	check(RivalFigure.create("nao_existe") == null, "figura desconhecida = nenhuma")
	_root().remove_child(f)
	f.free()


## Peso no APK: texturas do personagem em ETC2 (o que vai no Android) < 1,2 MB; retrato < 0,5 MB.
func test_apk_weight_budget() -> void:
	var total: int = 0
	for fname in DirAccess.get_files_at("res://assets/people/rival1/"):
		if not fname.ends_with(".jpg.import"):
			continue
		var cfg := ConfigFile.new()
		cfg.load("res://assets/people/rival1/" + fname)
		check(int(cfg.get_value("params", "compress/mode", 0)) == 2, "%s: VRAM (ETC2 no celular)" % fname)
		var p: String = String(cfg.get_value("remap", "path.etc2", ""))
		if p != "" and FileAccess.file_exists(p):
			total += FileAccess.open(p, FileAccess.READ).get_length()
	check(total > 0 and total < 1200 * 1000, "ETC2 do Rival1 < 1,2 MB (tem %.2f MB)" % (total / 1.0e6))
	var png: int = FileAccess.open("res://assets/ui/portraits/rival1.png", FileAccess.READ).get_length()
	check(png < 500 * 1000, "retrato < 0,5 MB (tem %.2f MB)" % (png / 1.0e6))


func test_boss_uses_the_figure_others_the_drawn_driver() -> void:
	check_eq(_rival("boss_kanto").figure, "rival1", "o chefe usa o Rival1")
	check(RivalFigure.portrait_path("rival1") != "", "retrato do Rival1")
	var boss := RivalPortrait.make(_rival("boss_kanto"), "x")
	_root().add_child(boss)
	check(boss.uses_figure and boss.picture.texture != null, "foto do Rival1 na placa do chefe")
	var coast := RivalPortrait.make(_rival("rival_coast"), "x")
	_root().add_child(coast)
	check(not coast.uses_figure and coast.picture.texture != null, "rival sem figura: desenho do piloto")
	var small := RivalPortrait.make(_rival("boss_kanto"), "x", 0.0, true)
	_root().add_child(small)
	check(small.picture.texture is AtlasTexture, "placa pequena mostra o rosto (recorte)")
	for n in [boss, coast, small]:
		_root().remove_child(n)
		n.free()
	var card: Dictionary = DuelCards.rival(_rival("boss_kanto"), TruckSim.new())
	check_eq(String(card.get("portrait", "")), RivalFigure.portrait_path("rival1"), "faixa do duelo com a foto")
	check_eq(String(DuelCards.rival(_rival("rival_coast"), TruckSim.new()).get("portrait", "")), "", "outros rivais: desenho")


func test_campaign_screen() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var first: RouteDef = FreightMarket.all_routes()[0]
	var b := CampaignBriefing.new()
	b.build(gs, first)
	_root().add_child(b)
	check(b.rival != null and String(b.rival.id) == String(first.rival_id), "rival do proximo trecho")
	check(not b.all_done and not b.refused, "perfil novo: pode correr o 1o trecho")
	check(b.main_button.text.to_upper().contains("CORRER"), "botao CORRER")
	var fired: Array[String] = []
	b.race_pressed.connect(func() -> void: fired.append("race"))
	b.main_button.pressed.emit()
	check_eq(fired, ["race"] as Array[String], "CORRER inicia a corrida")
	_root().remove_child(b)
	b.free()
	var done := CampaignBriefing.new()
	done.build(gs, null)
	_root().add_child(done)
	check(done.all_done and done.rival != null and done.rival.boss, "tudo vencido: mostra o chefe")
	check_eq(done.rival.figure, "rival1", "o chefe com o Rival1")
	_root().remove_child(done)
	done.free()
	var boss_route: RouteDef = null
	for r in FreightMarket.all_routes():
		if String(r.rival_id) == "boss_kanto":
			boss_route = r
	var refusal := CampaignBriefing.new()
	refusal.build(gs, boss_route)
	_root().add_child(refusal)
	check(refusal.refused or refusal.locked, "perfil novo: o trecho do chefe fechado (Fama) ou o chefe recusa")
	var to_market: Array[String] = []
	refusal.market_pressed.connect(func() -> void: to_market.append("m"))
	refusal.main_button.pressed.emit()
	check_eq(to_market.size(), 1, "recusa: o botao abre os fretes")
	_root().remove_child(refusal)
	refusal.free()


func test_freight_screen_shows_the_boss() -> void:
	_gs().new_profile()
	var fm := FreightMarket.new()
	_root().add_child(fm)
	var plates: Array[Node] = fm.find_children("BossPlate", "", true, false)
	check(plates.size() == 1, "placa do chefe no mercado de fretes")
	if plates.size() == 1:
		check((plates[0] as RivalPortrait).uses_figure, "com a foto do Rival1")
	_root().remove_child(fm)
	fm.free()


func test_figure_next_to_the_rival_truck_in_the_opening() -> void:
	var st: Node = _root().get_node("Settings")
	var old_q: int = int(st.get("quality"))
	for q in [0, 1]:
		st.set("quality", q)
		var di := DuelIntro.new()
		di.rival_figure = "rival1"
		_root().add_child(di)
		di.setup(DuelPlan.FULL, TimeOfDay.by_id(&"night"), [] as Array[TruckNode], [0, 1] as Array[int], [{}, {}] as Array[Dictionary], "")
		if q < DuelIntro.FIGURE_MIN_QUALITY:
			check(di.figure == null, "Baixa: sem a figura 3D (so a foto na faixa)")
		else:
			check(di.figure != null and di.figure.get_parent() == di.stage, "Media: figura 3D no estudio")
			check(di.figure != null and di.figure.position.x > DuelShots.SIDE_X + 1.5, "ao lado do caminhao do rival, por fora")
			check(di.figure != null and di.figure.playing(), "parado em idle")
		_root().remove_child(di)
		di.free()
	st.set("quality", old_q)
