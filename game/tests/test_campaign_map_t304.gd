extends TestCase
## T-304 (updated in T-313: stages instead of routes): the map of the CAMPANHA screen: every city and road of the
## routes on the map, the state of each stage from the profile (won / current / fame / locked), the player's truck at
## the start of the current stage (at the end of the last one when all is won), the boss's face at the end of his
## road, and the screen cases: new profile (CORRER), rival refuses (FRETES), stage locked by Fame (FRETES), all won
## (REVANCHE).

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _stages() -> Array[CampaignStageDef]:
	return _gs().campaign().all_stages()


func _ch() -> CampaignChapterDef:
	return _gs().campaign().chapters[0]


func _won(n: int, fame: int) -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = fame
	for i in n:
		CampaignProgress.record(gs.profile, _stages()[i], {"outcome": "win", "position": 1, "time": 120.0})


func test_every_city_and_road_is_on_the_map() -> void:
	for r in FreightMarket.all_routes():
		check(RoadMap.ROADS.has(String(r.id)), "estrada do %s no mapa" % r.id)
		for c in r.places:
			check(RoadMap.CITY.has(c), "cidade %s no mapa" % c)
	for f in _gs().campaign().future_plates:
		var ll := Vector2(float(f["lon"]), float(f["lat"]))
		check(RoadMap.JAPAN_RECT.has_point(ll), "placa %s dentro da vista do Japao" % f["key"])
		check(Tr.t(String(f["key"])) != String(f["key"]), "placa %s com texto" % f["key"])
	check(RoadMap.KANTO_RECT.encloses(_ch().map_view) or _ch().map_view == RoadMap.KANTO_RECT, "vista do capitulo dentro da textura de Kanto")


func test_states_follow_the_profile() -> void:
	_won(0, 0)
	var st: Array[Dictionary] = RoadMap.states(_gs(), _ch())
	check_eq(st.size(), _stages().size(), "uma parada por etapa")
	check_eq(String(st[0]["state"]), "current", "perfil novo: etapa 1 atual")
	check_eq(String(st[3]["state"]), "locked", "chefe fechado")
	_won(1, 30)
	st = RoadMap.states(_gs(), _ch())
	check_eq([String(st[0]["state"]), String(st[1]["state"]), String(st[2]["state"])], ["won", "current", "locked"], "meio da campanha")
	_won(1, 0)
	check_eq(String(RoadMap.states(_gs(), _ch())[1]["state"]), "fame", "etapa 2 sem Fama")
	_won(_stages().size(), 120)
	for s in RoadMap.states(_gs(), _ch()):
		check_eq(String(s["state"]), "won", "tudo vencido")


func test_player_truck_and_boss_face() -> void:
	_won(1, 30)
	var m := RoadMap.new()
	m.setup(_gs(), _ch())
	check_eq(m.player_at, RoadMap.CITY[_stages()[1].from_city], "voce no inicio da etapa atual")
	check_eq(m.boss_at, RoadMap.CITY["Kofu"], "o chefe no fim da estrada dele")
	check(m.boss_face != null, "carinha do chefe (retrato do Rival1) no mapa")
	check(m.drive_from == Vector2.INF, "sem acabar de vencer: o caminhao fica parado")
	m.free()
	_won(_stages().size(), 120)
	var m2 := RoadMap.new()
	m2.setup(_gs(), _ch())
	check_eq(m2.player_at, m2.boss_at, "tudo vencido: voce chegou ao chefe")
	m2.free()


func _screen() -> CampaignBriefing:
	var b := CampaignBriefing.new()
	b.quiet = true
	b.build(_gs())
	_root().add_child(b)
	return b


func _close(b: CampaignBriefing) -> void:
	_root().remove_child(b)
	b.free()


func test_screen_cases() -> void:
	var st: Node = _root().get_node("Settings")
	st.set("dev_unlock", false)
	_won(0, 0)
	var b: CampaignBriefing = _screen()
	check(b.road_map != null and b.boss != null and b.boss.figure == "rival1", "mapa e carinha do chefe")
	check(b.main_button.text.to_upper().contains("CORRER"), "perfil novo: CORRER")
	_close(b)
	_won(1, 30)                                      # rival da etapa 2 pede Destaque 40: recusa
	b = _screen()
	check(b.refused and not b.locked, "rival recusa")
	check(not b.main_button.text.to_upper().contains("CORRER"), "recusa: botao FRETES")
	_close(b)
	_won(3, 35)                                      # o chefe abre com Fama 60
	b = _screen()
	check(b.locked and b.stage.boss, "chefe fechado por Fama")
	check(not b.main_button.text.to_upper().contains("CORRER"), "fechado: botao FRETES")
	_close(b)
	_won(_stages().size(), 120)
	b = _screen()
	check(b.all_done and b.main_button.text.to_upper().contains(Tr.t("campaign.replay_boss").to_upper()), "tudo vencido: REVANCHE")
	_close(b)
	_gs().new_profile()
