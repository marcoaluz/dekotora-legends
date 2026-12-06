extends TestCase
## T-313: Campaign by chapters: data (chapter 1 = T-380: 12 stages, the first boss Daigo Tanaka at night on the mountain), progress in the
## profile (order, Fame, prize only on the first win, migration of the old Campaign), the dialogue with portrait
## (3 expressions), the boss (exclusive parts, black/red truck, stronger engine, aggressive AI, CHEFE band), the
## "Choose the highway" map (public-data textures, states, truck driving) and the APK weight.

const IN_TREE := true
const DT: float = RaceSim.FIXED_DT


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _camp() -> CampaignDef:
	return CampaignDef.main()


func _stages() -> Array[CampaignStageDef]:
	return _camp().all_stages()


const EXPRS: Array[String] = ["taunt", "angry", "confident", "talk", "win", "lose"]
const BOSSES: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_kanto_02", "boss_veteran",
	"boss_punk", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]   # T-380: 5 chefes, as 5 revanches e os 2 ultimos


func test_chapter_one_data() -> void:
	var c: CampaignDef = _camp()
	check_eq(c.chapters.size(), 1, "1 capitulo jogavel")
	var ch: CampaignChapterDef = c.chapters[0]
	check_eq(ch.stages.size(), 12, "T-380: 12 fases em sequencia")
	var rids: Array[String] = []
	for s in ch.stages:
		rids.append(String(s.rival_id))
		check(s.boss, "%s: e chefe" % s.id)
	check_eq(rids, BOSSES, "ordem: Daigo, Nakamura, Takeshi, Ren, Miyuki, as 5 revanches, Renji, Daichi")
	var b: CampaignStageDef = ch.boss_stage()
	check(b != null and b == ch.stages[0], "o 1o chefe e o Daigo Tanaka")
	check_eq(String(b.route_id), "kanto_3_mountain", "duelo do Daigo na montanha")
	check_eq(String(b.time_id()), "night", "a noite")
	check(b.rival() != null and b.rival().boss and String(b.rival().id) == "boss_kanto_02", "o chefe e o boss_kanto_02")
	check(ch.final_stage() == ch.stages.back() and String(ch.final_stage().rival_id) == "boss_oyabun", "o ultimo e o Oyabun")
	# T-397: as 5 pinturas do Daigo sairam do premio da f01: pintura de chefe so na 2a vitoria (f06, BossRewards)
	check(b.reward_parts().is_empty(), "f01 sem pecas no premio (pinturas do chefe na revanche)")
	check_eq(BossRewards.paints_of("boss_kanto_02"), ["mural_ryu_naniwa", "mural_ryu_t337", "rearpaint_ryu_naniwa", "rearpaint_ryu_t337",
		"roofpaint_ryu_t337"], "as 5 pinturas do Daigo seguem a regra das pinturas de chefe")
	var fame_prev: int = -1
	var money_prev: int = 0
	for s in ch.stages:
		check(s.route() != null and s.rival() != null, "%s: rota e rival existem" % s.id)
		check(RoadMap.CITY.has(s.from_city) and RoadMap.CITY.has(s.to_city), "%s: paradas no mapa" % s.id)
		check(Tr.t("camp.%s.name" % s.id) != "camp.%s.name" % s.id, "%s: nome" % s.id)
		check(s.fame_required > fame_prev, "%s: Fama exigida cresce" % s.id)
		if s.number <= 5 or s.number >= 11:              # T-380: as revanches (6 a 10) pedem mais Fama que o 1o duelo do chefe
			check_eq(s.fame_required, s.rival().min_fame, "%s: Fama da etapa = Fama que o chefe exige" % s.id)
		check(s.reward_money > money_prev, "%s: premio cresce" % s.id)
		fame_prev = s.fame_required
		money_prev = s.reward_money
		for lines in [s.intro, s.outro_win, s.outro_lose, s.reaction_win, s.reaction_lose]:
			check(not lines.is_empty(), "%s: dialogo" % s.id)
			for ln in lines:
				var key: String = String(ln.get("key", ""))
				check(Tr.t(key) != key, "texto %s" % key)
				check(String(ln.get("expr", "")) in EXPRS, "%s: expressao valida" % key)
				var v: String = String(ln.get("voice", ""))
				if v != "":                                # T-461: a line OF THE RIVAL'S VOICE with a file (not just a bank id)
					check(VoiceBank.audio_path(s.rival().voice, v) != "", "%s: fala de voz %s com arquivo na voz %s" % [key, v, s.rival().voice])
		# T-369: ao ganhar o chefe fica BRAVO e depois SERIO; ao perder ele debocha
		check(s.reaction_win.size() >= 2 and String(s.reaction_win[0]["expr"]) == "angry" and String(s.reaction_win[1]["expr"]) == "confident",
			"%s: ganhou = chefe bravo e depois serio" % s.id)
		for ln in s.reaction_win:
			check(String(ln["who"]) == "rival", "%s: so o chefe fala na reacao" % s.id)
		check(String(s.reaction_lose[0]["expr"]) == "taunt", "%s: perdeu = chefe debocha" % s.id)
		check(s.intro.size() >= 4, "%s: abertura com pelo menos 4 falas" % s.id)
		# o chefe tem rosto de imagem (retrato com expressoes) e voz
		var rv: RivalDef = s.rival()
		check(rv.figure != "" and RivalFigure.portrait_path(rv.figure) != "", "%s: retrato do chefe" % s.id)
		check(VoiceBank.is_valid(rv.voice), "%s: voz do chefe" % s.id)


func test_progress_order_and_prize_once() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var st: Array[CampaignStageDef] = _stages()
	check_eq(gs.campaign_next(), st[0], "perfil novo: etapa 1")
	check_eq(gs.campaign_status(st[0]), "current", "etapa 1 atual")
	check_eq(gs.campaign_status(st[1]), "locked", "etapa 2 fechada")
	var lose: Dictionary = CampaignProgress.record(gs.profile, st[0], {"outcome": "lose", "position": 2, "time": 200.0})
	check(not bool(lose["won"]) and not bool(lose["first"]), "derrota nao vence")
	check_eq(gs.campaign_next(), st[0], "continua na 1")
	var money0: int = int(gs.profile["money"])
	var fame0: int = int(gs.profile["fame"])
	gs.pending_stage = st[0]
	var rw: Dictionary = gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 150.0})
	check(bool(rw["first"]), "1a vitoria paga o premio")
	check_eq(int(gs.profile["money"]), money0 + st[0].reward_money, "dinheiro do premio")
	check_eq(int(gs.profile["fame"]), fame0 + st[0].reward_fame, "Fama do premio")
	check(gs.pending_stage == null and String(gs.campaign_outro.get("stage", "")) == String(st[0].id), "outro para a tela")
	gs.pending_stage = st[0]
	var again: Dictionary = gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 140.0})
	check(not bool(again["first"]), "2a vitoria nao paga de novo")
	check_near(float(CampaignProgress.stats(gs.profile, String(st[0].id))["best_time"]), 140.0, 0.01, "recorde da etapa")
	check_eq(gs.campaign_next(), st[1], "agora a etapa 2")
	gs.profile["fame"] = 0
	check_eq(gs.campaign_status(st[1]), "fame", "etapa 2 espera Fama")
	gs.new_profile()


## T-397: as pinturas do Daigo vem na 2a vitoria contra ele (f01 + revanche f06), nao na 1a.
func test_boss_prize_gives_exclusive_parts() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var st: Array[CampaignStageDef] = _stages()
	var paints: Array[String] = BossRewards.paints_of("boss_kanto_02")
	for pid in paints:
		var d: PartDef = gs.part(pid)
		check(d != null and d.reward_of == "boss_kanto_02", "%s exclusiva do chefe" % pid)
		check(gs.can_buy(d) != "", "%s nao se compra na loja" % pid)
	gs.pending_stage = st[0]
	gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 180.0})
	for pid in paints:
		check(not gs.owns(pid), "%s: 1a vitoria contra o Daigo ainda nao da" % pid)
	gs.pending_stage = st[5]
	gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 180.0})
	for pid in paints:
		check(gs.owns(pid), "%s na garagem depois de vencer o Daigo pela 2a vez" % pid)
	gs.campaign_outro = {}
	gs.new_profile()


func test_migration_from_the_old_campaign() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile.erase("campaign")                        # profile saved before T-313
	gs.profile["routes_done"] = {"kanto_1_coast": {"won": true, "best_time": 131.0}, "kanto_3_mountain": {"won": true, "best_time": 160.0}}
	gs.migrate_profile()
	var st: Array[CampaignStageDef] = _stages()
	check(CampaignProgress.won(gs.profile, String(st[0].id)), "montanha vencida (chefe 1, hoje Daigo Tanaka) -> fase 1 vencida")
	check(not CampaignProgress.won(gs.profile, String(st[1].id)), "os outros chefes sao novos: nao vencidos")
	check(not gs.owns("mural_ryu_naniwa"), "T-397: 1 vitoria so contra o Daigo ainda nao da a pintura dele")
	check_eq(gs.campaign_next(), st[1], "segue no chefe 2")
	var before: String = JSON.stringify(gs.profile["campaign"])
	gs.migrate_profile()
	check_eq(JSON.stringify(gs.profile["campaign"]), before, "migrar de novo nao muda nada")
	gs.new_profile()
	gs.profile["routes_done"] = {"kanto_3_mountain": {"won": true}}   # won in FRETES after T-313: not campaign progress
	gs.migrate_profile()
	check(not CampaignProgress.won(gs.profile, String(st[0].id)), "frete vencido nao conta como etapa (perfil novo)")
	gs.new_profile()


func test_dialogue_box_lines_and_expressions() -> void:
	var boss: CampaignStageDef = _stages()[0]          # T-369: o chefe 1 (Daigo Tanaka, figura 3D, retratos "foto do 3D")
	var d := DialogueBox.make(boss.rival(), boss.intro)
	d.quiet = true
	var done: Array[int] = []
	d.finished.connect(func() -> void: done.append(1))
	_root().add_child(d)
	check_eq(d.index, 0, "primeira fala")
	check_eq(d.current_expression(), "taunt", "o chefe abre provocando")
	check(d._pic.texture != null and d._pic.texture.resource_path.ends_with("chefe1_win.png"), "retrato provocando")
	d.advance()                                          # completes the typing
	check_eq(d._text.visible_characters, -1, "1o toque completa a fala")
	d.advance()
	check_eq(d.index, 1, "2o toque: proxima fala")
	check_eq(d._name.text, Tr.t("dialog.you"), "fala do jogador")
	d.advance()
	d.advance()
	check_eq(d.current_expression(), "angry", "furioso")
	check(d._pic.texture.resource_path.ends_with("chefe1_angry.png"), "retrato furioso (T-420: imagens novas do Daigo)")
	for e in RivalFigure.EXPRESSION_IDS:
		check(RivalFigure.expression_path("rival1", e).contains("chefe1") and ResourceLoader.exists(RivalFigure.expression_path("rival1", e)), "retrato %s existe" % e)
	check(DialogueBox.mood_motion("angry", 0.05).x != 0.0 and DialogueBox.mood_motion("taunt", 0.5).z < 0.0, "cada humor mexe diferente")
	for n in 10:
		d.advance()
	check_eq(done.size(), 1, "terminou uma vez")
	var r := DialogueBox.make(RivalCatalog.find("rival_urban"), _stages()[0].intro)      # T-617: rival_urban tem foto (dragao_aco.png)
	r.quiet = true
	_root().add_child(r)
	check(r._pic.texture.resource_path.ends_with("dragao_aco.png"), "rival com foto (T-617) mostra o retrato")
	r.finish()


func test_campaign_screen_flow() -> void:
	var gs: Node = _gs()
	var st: Node = _root().get_node("Settings")
	st.set("dev_unlock", false)
	gs.new_profile()
	var b := CampaignBriefing.new()
	b.quiet = true
	b.build(gs)
	_root().add_child(b)
	check(b.stage == _stages()[0] and b.road_map != null and b.boss != null, "etapa 1, mapa e o chefe")
	check(b.main_button.text.to_upper().contains("CORRER"), "CORRER")
	var raced: Array[int] = []
	b.race_pressed.connect(func() -> void: raced.append(1))
	b.press_race()
	check(b.dialogue != null, "CORRER abre o dialogo de antes")
	b.dialogue.finish()
	check_eq(raced.size(), 1, "fim do dialogo: corrida")
	check(gs.pending_stage == _stages()[0] and gs.pending_route == _stages()[0].route(), "etapa pronta para a corrida")
	_root().remove_child(b)
	b.free()
	gs.pending_stage = null
	gs.campaign_outro = {"stage": String(_stages()[0].id), "won": true, "reward": {"first": true, "money": 8000, "fame": 5, "part": ""}}
	CampaignProgress.record(gs.profile, _stages()[0], {"outcome": "win", "position": 1, "time": 150.0})
	var o := CampaignBriefing.new()
	o.quiet = true
	o.build(gs)
	_root().add_child(o)
	check(gs.campaign_outro.is_empty(), "o outro e usado uma vez")
	check(o.road_map.drive_from != Vector2.INF, "o caminhao anda da parada vencida ate a proxima")
	o._outro({"stage": String(_stages()[0].id), "won": true, "reward": {"first": true, "money": 8000, "fame": 5, "part": ""}})
	check(o.dialogue != null and o.dialogue.lines == _stages()[0].outro_win, "dialogo de depois (vitoria)")
	o.dialogue.finish()
	check(o.find_children("CampaignReward", "", true, false).size() == 1, "premio na tela")
	_root().remove_child(o)
	o.free()
	gs.new_profile()


func test_map_states_textures_and_truck() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = 80
	var st: Array[CampaignStageDef] = _stages()
	for i in 3:
		CampaignProgress.record(gs.profile, st[i], {"outcome": "win", "position": 1, "time": 150.0})
	var m := RoadMap.new()
	m.setup(gs, _camp().chapters[0], String(st[2].id))
	check_eq(m.stops.size(), 12, "12 paradas (T-380)")
	check_eq([String(m.stops[0]["state"]), String(m.stops[3]["state"])], ["won", "current"], "vencida / chefe atual")
	check_eq(m.boss_at, RoadMap.CITY["Kofu"], "o chefe no fim da estrada dele")
	check(m.boss_face != null, "carinha do chefe")
	check_eq(m.player_at, RoadMap.CITY["Hakone"], "voce no inicio da etapa do chefe")
	check_eq(m.drive_from, RoadMap.CITY["Atami"], "venceu o chefe 3 (costa): anda de Atami ate Hakone")
	m.size = Vector2(600, 420)
	m.zoom = 1.0
	var p: Vector2 = m.to_px(RoadMap.CITY["Yokohama"])
	check(Rect2(Vector2.ZERO, m.size).has_point(p), "Yokohama dentro do mapa do capitulo")
	m.zoom = 0.0
	check(not Rect2(Vector2.ZERO, m.size).has_point(m.to_px(Vector2(150.0, 35.0))) and Rect2(Vector2.ZERO, m.size).has_point(m.to_px(RoadMap.CITY["Osaka"])), "vista do Japao mostra Osaka")
	m.free()
	for pair in [[RoadMap.JAPAN_TEX, RoadMap.JAPAN_RECT], [RoadMap.KANTO_TEX, RoadMap.KANTO_RECT]]:
		check(ResourceLoader.exists(pair[0]), "%s existe" % pair[0])
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(pair[0]).replace(".png", ".json")))
		var r: Array = (meta as Dictionary)["rect"]
		var rr: Rect2 = pair[1]
		check(absf(float(r[0]) - rr.position.x) < 1e-4 and absf(float(r[3]) - rr.size.y) < 1e-4, "%s: limites = os do RoadMap" % pair[0])
	gs.new_profile()


func test_boss_truck_and_ai() -> void:
	var rv: RivalDef = RivalCatalog.find("boss_kanto_02")
	check_eq(RivalDef.shown_name(rv), "Daigo Tanaka", "nome do chefe (T-380)")
	check(Tr.t(rv.title_key).contains("Naniwa"), "O Homem de Naniwa")
	check(rv.paint.v < 0.1, "caminhao preto")
	check_eq(String(rv.part_style.get("neon", "")), "vermelho", "neon vermelho")
	check("mural_ryu_naniwa" in rv.part_ids, "mural do dragao vermelho")
	check_eq(rv.voice, "chefe_01", "voz do Daigo (T-394: banco dos chefes)")
	var styles: Dictionary = rv.styles_for(PackedStringArray(["fb_wrap_tower"]))
	check_eq(String((styles["fb_wrap_tower"] as Dictionary)["color"]), "preto_vermelho", "pecas em preto/vermelho")
	var card: Dictionary = DuelCards.rival(rv, TruckSim.new())
	check(bool(card["boss"]) and String(card["title"]) != "", "faixa do duelo com CHEFE e o apelido")
	# engine above the player's: same engine/turbo/exhaust + bonus torque
	var player := TruckSim.new()
	TruckConfig.apply(player, {"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std"})
	var bt := TruckSim.new()
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 3, 0.0, true)
	var p: Dictionary = BossSetup.apply(bt, bot, {"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std"}, 1)
	check(bt.engine.max_torque > player.engine.max_torque * 1.05, "motor do chefe acima do jogador (%.0f > %.0f)" % [bt.engine.max_torque, player.engine.max_torque])
	var easy: Dictionary = BossTuning.current().params(0)
	var hard: Dictionary = BossTuning.current().params(2)
	check(float(hard["power_bonus"]) > float(p["power_bonus"]) and float(p["power_bonus"]) > float(easy["power_bonus"]), "dificuldade configuravel")
	# aggressive: on a straight, the boss pairs up, presses, boosts and cuts in front of the player
	var t := Track.new()
	t.add_section(9000.0, 0.0)
	var sim := RaceSim.new(t, -1, 77)
	var me := sim.add_truck(0.0, Lanes.X[Lanes.CENTER])
	var b := sim.add_truck(-30.0, Lanes.X[Lanes.CENTER + 1])
	sim.trucks[b].is_bot = true
	BossSetup.apply(sim.trucks[b], bot, {"engine": "eng_i6_std"}, 2)
	sim.trucks[b].passing_charge = 1.0
	for n in 30 * 70:
		var hm: TruckSim = sim.trucks[me]
		sim.set_command(me, Commands.make(0.0, 0.62 if hm.speed < 27.0 else 0.0, 0.0))
		sim.set_command(b, bot.command_for(sim, b, DT))
		sim.step()
		if not Lanes.is_road_lane(sim.trucks[me].lane):     # shoved onto the shoulder: the "player" drives back
			sim.trucks[me].lane = Lanes.CENTER
			sim.trucks[me].x = Lanes.X[Lanes.CENTER]
	check(bot.duel_count > 0 and bot.press_count > 0, "emparelha e empurra (duelos %d, fechadas %d)" % [bot.duel_count, bot.press_count])
	check(bot.boost_count > 0, "usa o Passing para alcancar (%d)" % bot.boost_count)
	check(bot.cut_in_count > 0, "corta na frente depois de passar (%d)" % bot.cut_in_count)


## Peso no APK do que a T-313 trouxe: mapa (ETC2), pinturas do chefe (ETC2), 3 retratos e 2 rostos (PNG) < 4 MB.
func test_apk_weight_budget() -> void:
	var total: int = 0
	for dir in ["res://assets/ui/map/", "res://assets/vehicles/dekotora/paint_t313/mural/", "res://assets/vehicles/dekotora/paint_t313/rear/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".png.import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			check(int(cfg.get_value("params", "compress/mode", 0)) == 2, "%s: VRAM (ETC2 no celular)" % f)
			var p: String = String(cfg.get_value("remap", "path.etc2", ""))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	for f in ["res://assets/ui/portraits/rival1_taunt.png", "res://assets/ui/portraits/rival1_angry.png",
			"res://assets/ui/portraits/rival1_confident.png", "res://assets/textures/duel/driver_base_taunt.png",
			"res://assets/textures/duel/driver_base_angry.png"]:
		check(FileAccess.file_exists(f), "%s existe" % f)
		total += FileAccess.open(f, FileAccess.READ).get_length() if FileAccess.file_exists(f) else 0
	check(total > 0 and total < 4 * 1000 * 1000, "T-313 < 4 MB no APK (tem %.2f MB)" % (total / 1.0e6))
