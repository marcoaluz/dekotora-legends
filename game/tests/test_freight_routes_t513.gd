extends TestCase
## T-513: as 10 ROTAS DE FRETE com as musicas dos fretes. Confere: duracao LIDA do arquivo (bate com o .ogg e com o
## tools/musicas.csv), referencia = musica + 2 s, calibracao dentro de +-2 s (bot de referencia de verdade nas 10), nenhuma
## repete a combinacao trecho + hora + clima de uma fase de chefe, a corrida usa a rota do contrato (e so fora da Campanha),
## sem musica cai na musica de antes sem erro, as musicas dos chefes nunca aparecem nos fretes e a aba do editor.
## T-518: amanhecer liberado nas rotas; ESCOLHA LIVRE da rota (o quadro nao sorteia mais), rotas ja jogadas no perfil e a
## tela com as 10 rotas (no lugar dos testes "nunca todos na mesma rota" e "rota recem-feita nao volta").

const IN_TREE := true
const TMP := "user://t513_froutes/"


func _root() -> Window:
	return Engine.get_main_loop().root


func _gs() -> Node:
	return _root().get_node("GameState")


func _csv_durations() -> Dictionary:
	var out: Dictionary = {}
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://../tools/musicas.csv"), FileAccess.READ)
	if f == null:
		return out
	for ln in f.get_as_text().split("\n"):
		var cols: PackedStringArray = ln.split(",")
		if cols.size() >= 5 and cols[0].begins_with("r"):
			out[cols[0]] = float(cols[cols.size() - 2])
	return out


func test_ten_routes_with_their_music_read_from_the_file() -> void:
	StageDef.clear_cache()
	var all: Array[FreightRouteDef] = FreightRouteCatalog.all()
	check_eq(all.size(), 10, "10 rotas de frete (uma por musica de docs/Fretes)")
	var csv: Dictionary = _csv_durations()
	var files: Dictionary = {}
	for fr in all:
		var s: AudioStream = load(fr.music) as AudioStream
		check(s != null, "%s: arquivo de musica existe (%s)" % [fr.id, fr.music])
		if s == null:
			continue
		check_near(fr.duration(), s.get_length(), 0.01, "%s: duracao lida do arquivo" % fr.id)
		check(csv.has(String(fr.id)), "%s: linha no tools/musicas.csv" % fr.id)
		check_near(float(csv.get(String(fr.id), -1.0)), fr.duration(), 0.05, "%s: musicas.csv = duracao do arquivo" % fr.id)
		check_near(fr.ref_time(), fr.duration() + 2.0, 0.001, "%s: referencia = musica + 2 s" % fr.id)
		check_near(fr.margin_s, FreightRouteDef.FREIGHT_MARGIN_S, 0.001, "%s: margem dos fretes" % fr.id)
		check(fr.duration() >= StageDef.MIN_OK_S and fr.duration() <= StageDef.MAX_OK_S, "%s: entre 2:30 e 6:00" % fr.id)
		check(not fr.is_stale(), "%s: calibrada para esta musica" % fr.id)
		check(fr.music.ends_with(".ogg") and fr.music_title != "", "%s: .ogg com o titulo original guardado" % fr.id)
		check(not files.has(fr.music), "%s: musica so desta rota" % fr.id)
		files[fr.music] = true
	var stage: StageDef = StageCatalog.find("f01")
	check_near(stage.margin_s, StageDef.DEFAULT_MARGIN_S, 0.001, "as fases dos chefes continuam com a margem delas (5 s)")


func test_boss_music_never_in_freight() -> void:
	var boss: Dictionary = {}
	for s in StageCatalog.all():
		boss[s.music] = true
	for fr in FreightRouteCatalog.all():
		check(fr.music_is_freight(), "%s: musica da pasta dos fretes" % fr.id)
		check(not boss.has(fr.music), "%s: nao usa musica de chefe" % fr.id)
		check(not "not_freight_music" in fr.warnings(), "%s: sem aviso de musica errada" % fr.id)
	var wrong := FreightRouteDef.new()
	wrong.route_id = &"kanto_1_coast"
	wrong.music = StageCatalog.find("f01").music
	check("not_freight_music" in wrong.warnings(), "musica de chefe numa rota de frete = aviso no editor")


func test_calibrated_within_two_seconds_on_the_ten_routes() -> void:
	for fr in FreightRouteCatalog.all():
		var t: float = ReferenceBot.time_for(fr.race_route())
		check(absf(t - fr.ref_time()) <= StageDef.TOLERANCE_S, "%s: bot %.2f s x referencia %.2f s (+-2 s)" % [fr.id, t, fr.ref_time()])
		check_near(fr.calibrated_time_s, t, 0.5, "%s: o tempo gravado e o do bot de hoje" % fr.id)


func test_cargo_does_not_change_the_track() -> void:
	var fr: FreightRouteDef = FreightRouteCatalog.find("r01")
	var a: float = fr.race_route().length_m()
	var c1: Dictionary = {"froute": "r01", "route": "kanto_1_coast", "trait": "heavy", "weight_t": 14.0}
	var c2: Dictionary = {"froute": "r01", "route": "kanto_1_coast", "trait": "fragile", "weight_t": 2.0}
	check_near(Contracts.freight_route_of(c1).race_route().length_m(), a, 0.01, "carga pesada: mesma pista")
	check_near(Contracts.freight_route_of(c2).race_route().length_m(), a, 0.01, "carga fragil: mesma pista")
	check_near(Contracts.deadline_of(c1), roundf(fr.ref_time() * 1.2), 0.5, "prazo = referencia x 1,2")
	c2["trait"] = "perishable"
	check_near(Contracts.deadline_of(c2), roundf(fr.ref_time() * 1.2 * Contracts.PERISHABLE_DEADLINE), 0.5, "perecivel: prazo 20% menor")


func test_variety_and_never_a_boss_combination() -> void:
	var boss: Dictionary = {}
	for s in StageCatalog.all():
		var cl: String = s.climate if s.climate != "" else String(s.time_of_day)
		boss["%s|%s" % [s.route_id, cl]] = String(s.id)
	var seen: Dictionary = {}
	var pairs: Dictionary = {}
	var repeats: int = 0
	var rain: int = 0
	var times: Dictionary = {}
	var stretches: Dictionary = {}
	for fr in FreightRouteCatalog.all():
		var key: String = "%s|%s" % [fr.route_id, fr.climate_id()]
		check(not boss.has(key), "%s: %s nao e a combinacao da fase %s" % [fr.id, key, boss.get(key, "")])
		var full: String = "%s|%d" % [key, fr.traffic_level()]
		check(not seen.has(full), "%s: diferente das outras rotas (%s)" % [fr.id, full])
		seen[full] = true
		if pairs.has(key):
			repeats += 1
		pairs[key] = true
		if RaceClimate.rain(fr.climate_id()):
			rain += 1
		times[String(RaceClimate.time_id(fr.climate_id()))] = true
		stretches[String(fr.route_id)] = int(stretches.get(String(fr.route_id), 0)) + 1
		check(fr.climate_id() in RaceClimate.FREIGHT_IDS, "%s: clima conhecido (%s)" % [fr.id, fr.climate_id()])
		check(Tr.t(RaceClimate.key(fr.climate_id())) != Tr.t("climate.route"), "%s: nome do clima na tela" % fr.id)
	# T-518: com o amanhecer so a costa a noite repete (4 rotas na costa, 3 combinacoes livres; "Noite de Atami" e noite)
	check(repeats <= 1, "trecho + hora/clima repete no maximo uma vez (%d)" % repeats)
	check(rain >= 1 and rain <= 3, "chuva em 1 a 3 rotas (%d)" % rain)
	for t in ["day", "dusk", "night", "dawn"]:
		check(times.has(t), "%s entre as rotas" % t)
	check(not RaceClimate.rain("dawn") and RaceClimate.time_id("dawn") == &"dawn", "amanhecer: seco, hora dawn")
	check(not "dawn" in RaceClimate.IDS and not "dawn" in RaceClimate.CAMPAIGN_IDS, "amanhecer so nos fretes (sala/corrida rapida/fases iguais)")
	check(TimeOfDay.by_id(&"dawn") != null and String(TimeOfDay.by_id(&"dawn").id) == "dawn", "data/time/dawn.tres existe")
	for rid in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		check(int(stretches.get(rid, 0)) >= 3, "%s: 3+ rotas para escolher" % rid)


## T-518: a rota nao e mais sorteada. O quadro traz so as cargas (mesma semente, mesmas cargas); o jogador escolhe a rota
## e `Contracts.with_route` poe a rota e o prazo dela numa COPIA (o quadro salvo nunca muda).
func test_board_has_no_drawn_route_and_takes_the_chosen_one() -> void:
	var routes: Array[RouteDef] = FreightMarket.all_routes()
	var all := func(_r: RouteDef) -> bool: return true
	for seed_ in range(1, 60):
		var board: Array[Dictionary] = Contracts.generate(seed_, routes, all, "base")
		check_eq(JSON.stringify(Contracts.generate(seed_, routes, all, "base")), JSON.stringify(board), "semente %d: mesmo quadro" % seed_)
		for c in board:
			check(not c.has("froute"), "semente %d: o quadro nao sorteia a rota" % seed_)
			var frs: Array[FreightRouteDef] = FreightRouteCatalog.of_stretch(String(c["route"]))
			check(frs.size() >= 3, "semente %d: %s tem rotas para escolher" % [seed_, c["route"]])
			for fr in frs:
				var w: Dictionary = Contracts.with_route(c, String(fr.id))
				check_eq(String(w.get("froute", "")), String(fr.id), "semente %d: contrato com a rota escolhida" % seed_)
				check_near(float(w["deadline_s"]), fr.deadline(String(c.get("trait", "")) == "perishable"), 0.01, "prazo da rota %s" % fr.id)
				for k in ["route", "cargo", "weight_t", "reward", "origin", "destination", "trait", "needs"]:
					check(w[k] == c[k], "semente %d: %s igual ao do quadro" % [seed_, k])
			check(not c.has("froute"), "o contrato do quadro nao muda")
	var coast: Dictionary = {"route": "kanto_1_coast", "cargo": "madeira", "weight_t": 3.0, "reward": 100, "trait": "normal", "froute": "r01"}
	check(not Contracts.with_route(coast, "r08").has("froute"), "rota de outro trecho: nao vale")
	check(not Contracts.with_route(coast, "r99").has("froute"), "rota que nao existe: nao vale")
	check_eq(String(Contracts.with_route(coast, "r03")["froute"]), "r03", "quadro antigo (com rota sorteada): a escolhida manda")


## T-518: rotas ja jogadas no perfil (FreightPlays): contagem de corridas, entregas e melhor tempo da entrega; corrida de
## depuracao nao conta; save antigo sem a chave = nada jogado, e o historico de entregas (com "froute") vira contagem.
func test_played_routes_saved_in_the_profile() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	for fr in FreightRouteCatalog.all():
		check_eq(FreightPlays.count(gs.profile, String(fr.id)), 0, "%s: perfil novo nao jogou" % fr.id)
	var r02: FreightRouteDef = FreightRouteCatalog.find("r02")
	var runs: Array = [["win", 240.0], ["lose", 100.0], ["win", 260.0], ["win", 236.5]]
	for run in runs:
		var c: Dictionary = {}
		for b in gs.contract_board():
			if String((b as Dictionary)["route"]) == "kanto_1_coast" and gs.contract_block_reason(b) == "":
				c = Contracts.with_route(b, "r02")
				break
		check(not c.is_empty(), "um frete da costa para a rota r02")
		gs.accept_contract(c)
		var t := TruckSim.new()
		gs.configure_truck(t)
		gs.apply_race_result({"pay": 1000, "fame": 1, "time": float(run[1]), "position": 1, "outcome": String(run[0])}, "kanto_1_coast", t)
		gs.pending_route = null
	check_eq(FreightPlays.count(gs.profile, "r02"), 4, "4 corridas na r02 (ganhou ou nao)")
	check_eq(int(FreightPlays.entry(gs.profile, "r02").get("won", 0)), 3, "3 entregas")
	check_near(FreightPlays.best(gs.profile, r02), 236.5, 0.01, "melhor tempo = a entrega mais rapida (a derrota nao conta)")
	check_eq(FreightPlays.played_count(gs.profile, ["r01", "r02", "r03"]), 1, "1 de 3 rotas jogada")
	check(not FreightPlays.note(gs.profile, {"froute": "r02"}, {"outcome": "win", "time": 200.0, "debug_start": true}), "--start= nao conta")
	check(not FreightPlays.note(gs.profile, {"route": "kanto_1_coast"}, {"outcome": "win", "time": 200.0}), "sem rota (Campanha): nao conta")
	gs.save_profile()
	gs.load_profile()
	check_eq(FreightPlays.count(gs.profile, "r02"), 4, "gravado no perfil (salvar e abrir)")
	(gs.profile[FreightPlays.KEY]["routes"]["r02"] as Dictionary)["len"] = 10.0
	check_eq(FreightPlays.best(gs.profile, r02), -1.0, "tempo de outra pista (musica nova) fica escondido")
	var old: Dictionary = {"version": 2, "contracts": {"seed": 3, "list": [], "done": [
		{"route": "kanto_2_viaduct", "froute": "r05", "paid": 100}, {"route": "kanto_2_viaduct", "froute": "r05", "paid": 100},
		{"route": "kanto_1_coast", "paid": 100}]}}
	check_eq(FreightPlays.count(old, "r05"), 0, "save antigo sem a chave: nada jogado (sem erro)")
	check(FreightPlays.migrate(old), "save antigo: migra uma vez")
	check_eq(FreightPlays.count(old, "r05"), 2, "entregas do historico viram FEITA x2")
	check(not FreightPlays.migrate(old), "nao migra de novo")
	check(not FreightPlays.migrate(gs.profile), "perfil novo ja nasce migrado")
	gs.new_profile()


func test_race_uses_the_contract_route_only_out_of_the_campaign() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var base: RouteDef = load("res://data/routes/kanto_1_coast.tres") as RouteDef
	gs.pending_stage = null
	gs.pending_contract = {"froute": "r03", "route": "kanto_1_coast", "weight_t": 3.0, "reward": 100}
	var fr: FreightRouteDef = FreightRace.route_for(gs, base, false)
	check(fr != null and String(fr.id) == "r03", "frete corre a rota do contrato")
	check_eq(fr.climate_id(), "night_rain", "hora e clima da rota")
	check_near(fr.race_route().length_m(), fr.calibrated_length_m, 1.0, "pista calibrada para a musica")
	check(FreightRace.route_for(gs, base, true) == null, "corrida rapida: sem rota de frete")
	check(FreightRace.route_for(gs, base, false, true) == null, "online: sem rota de frete")
	check(FreightRace.route_for(gs, load("res://data/routes/kanto_3_mountain.tres") as RouteDef, false) == null, "--route= de outro trecho desliga")
	var stage: CampaignStageDef = CampaignDef.main().stage("f03") if CampaignDef.main() != null else null
	if stage != null:
		gs.start_stage(stage)
		check(not gs.pending_contract.has("froute"), "fase da Campanha: o contrato nao leva rota de frete")
		check(FreightRace.route_for(gs, stage.route(), false) == null, "fase da Campanha corre a pista da fase")
	gs.pending_stage = null
	gs.pending_contract = {}
	gs.pending_route = null
	gs.new_profile()


func test_no_music_falls_back_to_the_ambient_music() -> void:
	var fr := FreightRouteDef.new()
	fr.id = &"rx"
	fr.route_id = &"kanto_1_coast"
	fr.music = "res://assets/audio/music/frete/nao_existe.ogg"
	check(not fr.has_music(), "sem arquivo = sem musica")
	check(FreightRace.stream_of(fr) == null, "sem musica: nada para tocar")
	check(FreightRace.stream_of(null) == null, "sem rota: nada para tocar")
	check_eq(fr.deadline(), 0.0, "sem musica: o prazo volta a ser o do trecho")
	check("no_music" in fr.warnings(), "editor avisa: rota sem musica")
	var sim := RaceSim.new(Track.make_test_track(), 0, 1)
	var idx: int = sim.add_truck(0.0, 0.0)
	var ra := RaceAudio.new()
	_root().add_child(ra)
	ra.setup(sim.trucks[idx], EngineSounds.from_descriptor({}, EngineSounds.player_legacy()), "race_night_synthwave", FreightRace.stream_of(fr))
	ra.update(0.1, sim.trucks[idx], 0.0)
	check(not ra.stage_music_on(), "sem musica de frete: sem musica de fase")
	check_near(ra.ambient_db(), 0.0, 0.01, "o ambiente fica como numa corrida comum")
	ra.queue_free()
	var real: FreightRouteDef = FreightRouteCatalog.find("r01")
	check(FreightRace.stream_of(real) is AudioStreamOggVorbis, "com musica: o .ogg da rota")


func test_sheet_shows_route_name_duration_climate_and_listen() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	_root().add_child(holder)
	var fm := FreightMarket.new()
	holder.add_child(fm)
	var c: Dictionary = fm.selected
	var fr: FreightRouteDef = Contracts.freight_route_of(c)
	check(fr != null, "contrato escolhido tem rota de frete")
	var sheet: Node = fm.find_child("Sheet", true, false)
	var nm: Label = sheet.find_child("RouteName", true, false) as Label
	check(nm != null and fr != null and nm.text == Tr.t(fr.name_key), "folha: nome da rota")
	var plate: StagePlate = sheet.find_child("DurationPlate", true, false) as StagePlate
	check(plate != null and fr != null and plate.duration_label.text == fr.stage_time_text(), "folha: duracao (musica + 2 s) na placa de aco")
	var cl: Label = sheet.find_child("Climate", true, false) as Label
	check(cl != null and fr != null and cl.text.begins_with(Tr.t(RaceClimate.key(fr.climate_id()))), "folha: hora/clima")
	var sub: Label = (fm._rows[0] as Node).find_child("Sub", true, false) as Label
	check(sub != null and sub.text.contains(Tr.t(Contracts.freight_route_of(fm._rows[0].get_meta("contract")).name_key)), "etiqueta: nome da rota")
	var key: Button = fm.ui.get("listen") as Button
	check(key != null and not key.disabled, "OUVIR ligado (a rota tem musica)")
	check(fm.listen(), "OUVIR comeca a previa")
	check_eq(fm.preview.playing_id, String(fr.id), "previa da rota escolhida")
	fm.preview._process(MusicPreview.SECONDS + 0.1)
	check_eq(fm.preview.playing_id, "", "a previa para sozinha depois de 10 s")
	check(fm.listen() and not fm.listen(), "tocar de novo para (alterna)")
	_root().remove_child(holder)
	holder.free()
	gs.new_profile()


func test_editor_tab_lists_routes_and_exports_them() -> void:
	var ed: Control = (load("res://scenes/creator/freight_editor.tscn") as PackedScene).instantiate() as Control
	ed.set("quiet", true)
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	_root().add_child(holder)
	holder.add_child(ed)
	var rows: Node = ed.find_child("Rows", true, false)
	check_eq(rows.get_child_count(), 10, "uma linha por rota de frete")
	for id in ["Play", "Route", "Climate", "Traffic", "StagePlate"]:
		check(rows.get_child(0).find_child(id, true, false) != null, "linha tem " + id)
	check(ed.get_combined_minimum_size().x <= 960.0, "cabe em 960 de largura (%.0f)" % ed.get_combined_minimum_size().x)
	var md: String = load("res://scripts/creator/stage_editor.gd").map_markdown()
	check(md.contains("Rotas de frete") and md.contains("frete_01.ogg") and md.contains("| r10 |"), "Exportar mapa inclui as rotas de frete")
	# editing goes to a copy (user://): the game data never changes in the tests
	DirAccess.make_dir_recursive_absolute(TMP)
	var src: FreightRouteDef = FreightRouteCatalog.find("r01")
	var old_root: String = FreightRouteCatalog.root
	FreightRouteCatalog.root = TMP
	var copy: FreightRouteDef = src.duplicate() as FreightRouteDef
	check_eq(FreightRouteCatalog.save(copy), OK, "copia gravada em user://")
	check(ed.call("set_traffic", "r01", 2), "muda o transito")
	var back: FreightRouteDef = FreightRouteCatalog.find("r01")
	check(back.traffic == 2 and "stale" in back.warnings(), "transito gravado e aviso de recalibrar")
	check(ed.call("set_climate", "r01", "day_rain") and FreightRouteCatalog.find("r01").climate_id() == "day_rain", "hora/clima gravado")
	FreightRouteCatalog.root = old_root
	DirAccess.remove_absolute(TMP + "r01.tres")
	check_eq(FreightRouteCatalog.find("r01").traffic, src.traffic, "dados do jogo intactos")
	_root().remove_child(holder)
	holder.free()


func _market(fame: int) -> FreightMarket:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = fame
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	_root().add_child(holder)
	var fm := FreightMarket.new()
	holder.add_child(fm)
	return fm


func _close_market(fm: FreightMarket) -> void:
	var holder: Node = fm.get_parent()
	_root().remove_child(holder)
	holder.free()
	_gs().new_profile()


## T-518: escolha livre. As 10 rotas na lista (nome, hora/clima, duracao, OUVIR); tocar numa abre as cargas do trecho dela
## com a rota escolhida; ACEITAR manda o contrato com a rota e o prazo dela; o carimbo FEITA xN e o melhor tempo aparecem
## nas rotas ja jogadas; a primeira rota ainda nao jogada abre sozinha.
func test_market_free_choice_and_played_seal() -> void:
	var fm: FreightMarket = _market(500)
	var gs: Node = _gs()
	check_eq(fm.cards.size(), FreightRouteCatalog.all().size(), "uma rota por cartao (10)")
	for id in fm.cards:
		var card: Node = fm.cards[id]
		for part in ["RouteName", "Climate", "DurationPlate", "Listen"]:
			check(card.find_child(part, true, false) != null, "%s: cartao tem %s" % [id, part])
		check(card.find_child("Played", true, false) == null, "%s: perfil novo sem carimbo" % id)
	check_eq(fm.open_route, "r01", "abre a primeira rota ainda nao jogada")
	var got: Array = []
	fm.contract_chosen.connect(func(c: Dictionary) -> void: got.append(c))
	fm._open("r03", true)
	check_eq(fm.open_route, "r03", "tocar na rota abre as cargas dela")
	var coast: int = 0
	for c in gs.contract_board():
		if String((c as Dictionary)["route"]) == "kanto_1_coast":
			coast += 1
	check_eq(fm._rows.size(), coast, "as cargas do trecho da rota (quadro igual)")
	for row in fm._rows:
		check_eq(String((row.get_meta("contract") as Dictionary).get("froute", "")), "r03", "carga com a rota escolhida")
	var nm: Label = fm.find_child("Sheet", true, false).find_child("RouteName", true, false) as Label
	check(nm != null and nm.text == Tr.t("froute.r03.name"), "folha mostra a rota escolhida")
	(fm.ui["accept"] as NeonButton).pressed.emit()
	var r03: FreightRouteDef = FreightRouteCatalog.find("r03")
	check(got.size() == 1 and String(got[0].get("froute", "")) == "r03", "ACEITAR: o frete corre na rota escolhida")
	if got.size() == 1:
		check_near(float(got[0]["deadline_s"]), r03.deadline(String(got[0].get("trait", "")) == "perishable"), 0.01, "prazo da rota escolhida")
		check_near(Contracts.deadline_of(got[0]), float(got[0]["deadline_s"]), 0.01, "o prazo da corrida e o mesmo")
	FreightPlays.note(gs.profile, {"froute": "r03"}, {"outcome": "win", "time": 250.0})
	FreightPlays.note(gs.profile, {"froute": "r01"}, {"outcome": "lose", "time": 99.0})
	fm._rebuild()
	var seal: Node = (fm.cards["r03"] as Node).find_child("Played", true, false)
	check(seal != null, "rota jogada: carimbo")
	var stamp: Hanko = seal.find_child("DoneStamp", true, false) as Hanko if seal != null else null
	check(stamp != null and stamp.words[0] == Tr.t("market.route_done", [1]).to_upper(), "carimbo FEITA x1")
	for ch in Tr.t("market.route_done", [1]).to_upper():
		check(KitPalette.display(true).has_char(ch.unicode_at(0)), "carimbo: a fonte tem '%s'" % ch)
	var best: Label = seal.find_child("Best", true, false) as Label if seal != null else null
	check(best != null and best.text.contains(StageDef.mmss(250.0)), "melhor tempo da rota")
	var s01: Node = (fm.cards["r01"] as Node).find_child("Played", true, false)
	check(s01 != null and s01.find_child("Best", true, false) == null, "jogada sem entrega: so FEITA (sem tempo)")
	check_eq(fm.open_route, "r03", "ATUALIZAR mantem a rota aberta")
	check_eq((fm.ui["count"] as Label).text, Tr.t("market.routes_count", [2, 10]), "contagem 2/10 feitas")
	_close_market(fm)
	fm = _market(500)
	FreightPlays.note(gs.profile, {"froute": "r01"}, {"outcome": "win", "time": 240.0})
	fm._rebuild()
	fm._fill_board(false)
	check_eq(fm.open_route, "r02", "r01 ja feita: abre a r02")
	check(fm._listen_route("r08"), "OUVIR no cartao de outra rota")
	check_eq(fm.preview.playing_id, "r08", "previa da rota do cartao")
	check(bool((fm.cards["r08"] as Node).get_meta("listen").get_meta("kit_on")), "tecla do cartao acesa enquanto toca")
	fm._open("r05", true)
	check_eq(fm.preview.playing_id, "", "abrir outra rota para a previa")
	_close_market(fm)
	fm = _market(0)
	var locked: int = 0
	for id in fm.cards:
		var card: Node = fm.cards[id]
		if bool(card.get_meta("locked")):
			locked += 1
			check(not (card.get_meta("listen") as Button).disabled, "%s: trecho bloqueado ainda deixa ouvir" % id)
			fm._open(String(id), true)
			check(fm.open_route != String(id), "%s: trecho bloqueado nao abre" % id)
	check(locked > 0, "perfil novo: rotas de trecho bloqueado em vidro")
	_close_market(fm)
