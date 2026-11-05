extends TestCase
## T-304: road map of the campaign on the CAMPANHA screen: state of each stretch (won / current / open / locked) from
## the profile, the player's pin at the start of the current stretch (next to the boss when all is won), the boss's
## face at the end of his road, every city of the routes on the map, the sea drawn as a simple polygon, and the screen
## cases: new profile (CORRER), rival refuses (FRETES), stretch locked by Fame (FRETES), all won (FRETES).

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _routes() -> Array[RouteDef]:
	return FreightMarket.all_routes()


func _won(n: int, fame: int) -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = fame
	for i in n:
		gs.profile["routes_done"][String(_routes()[i].id)] = {"won": true, "best_time": 120.0, "best_position": 1}


func _first_unwon() -> RouteDef:
	for r in _routes():
		if not _gs().route_won(String(r.id)):
			return r
	return null


func test_every_city_and_road_is_on_the_map() -> void:
	for r in _routes():
		check(RoadMap.ROADS.has(String(r.id)), "estrada do %s no mapa" % r.id)
		for c in r.places:
			check(RoadMap.CITY.has(c), "cidade %s no mapa" % c)
	var m := RoadMap.new()
	m.size = Vector2(400, 300)
	var sea := PackedVector2Array()
	for p in RoadMap.SEA:
		sea.append(m.to_px(p))
	check(not Geometry2D.triangulate_polygon(sea).is_empty(), "mar = poligono simples (desenha no celular)")
	m.free()


func test_states_follow_the_profile() -> void:
	_won(0, 0)
	var st: Array[Dictionary] = RoadMap.states(_gs(), _first_unwon())
	check_eq(st.size(), _routes().size(), "um trecho por rota")
	check_eq(String(st[0]["state"]), "current", "perfil novo: trecho 1 atual")
	check_eq(String(st[2]["state"]), "locked", "trecho do chefe fechado por Fama")
	_won(1, 30)
	st = RoadMap.states(_gs(), _first_unwon())
	check_eq([String(st[0]["state"]), String(st[1]["state"]), String(st[2]["state"])], ["won", "current", "locked"], "meio da campanha")
	_won(_routes().size(), 120)
	st = RoadMap.states(_gs(), null)
	for s in st:
		check_eq(String(s["state"]), "won", "tudo vencido")


func test_player_pin_and_boss_face() -> void:
	_won(1, 30)
	var m := RoadMap.new()
	m.setup(_gs(), _first_unwon())
	check_eq(m.player_at, RoadMap.CITY[RoadMap.ROADS["kanto_2_viaduct"][0]], "voce no inicio do trecho atual")
	check_eq(m.boss_at, RoadMap.CITY["Kofu"], "o chefe no fim da estrada dele")
	check(m.boss_face != null, "carinha do chefe (retrato do Rival1) no mapa")
	m.free()
	_won(_routes().size(), 120)
	var m2 := RoadMap.new()
	m2.setup(_gs(), null)
	check_eq(m2.player_at, m2.boss_at, "tudo vencido: voce chegou ao chefe")
	m2.free()


func _screen(next: RouteDef) -> CampaignBriefing:
	var b := CampaignBriefing.new()
	b.build(_gs(), next)
	_root().add_child(b)
	return b


func _close(b: CampaignBriefing) -> void:
	_root().remove_child(b)
	b.free()


func test_screen_cases() -> void:
	var st: Node = _root().get_node("Settings")
	st.set("dev_unlock", false)
	_won(0, 0)
	var b: CampaignBriefing = _screen(_first_unwon())
	check(b.road_map != null and b.boss != null and b.boss.figure == "rival1", "mapa e carinha do chefe")
	check(b.main_button.text.to_upper().contains("CORRER"), "perfil novo: CORRER")
	_close(b)
	_won(1, 30)                                      # rival do trecho 2 pede Destaque 40: recusa
	b = _screen(_first_unwon())
	check(b.refused and not b.locked, "rival recusa")
	check(not b.main_button.text.to_upper().contains("CORRER"), "recusa: botao FRETES")
	_close(b)
	_won(2, 35)                                      # trecho do chefe abre com Fama 60
	b = _screen(_first_unwon())
	check(b.locked, "trecho fechado por Fama")
	check(not b.main_button.text.to_upper().contains("CORRER"), "fechado: botao FRETES")
	_close(b)
	_won(_routes().size(), 120)
	b = _screen(null)
	check(b.all_done and not b.main_button.text.to_upper().contains("CORRER"), "tudo vencido: FRETES")
	_close(b)
	_gs().new_profile()
