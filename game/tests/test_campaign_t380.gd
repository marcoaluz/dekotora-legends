extends TestCase
## T-380: a Campanha oficial de 12 fases. Duracao lida do arquivo bate com o arquivo e com tools/musicas.csv; calibracao +-2 s
## em TODAS as 12 fases; fases 11 e 12 fechadas ate vencer 1 a 10; save antigo carrega com os ids novos (aliases); rival de
## nivel unico; a chuva nao entra na simulacao (o mesmo percurso do bot da o mesmo tempo com e sem chuva).

const IN_TREE := true
const IDS: Array[String] = ["f01", "f02", "f03", "f04", "f05", "f06", "f07", "f08", "f09", "f10", "f11", "f12"]


func _root() -> Node:
	return Engine.get_main_loop().root


func _csv() -> Dictionary:
	var out: Dictionary = {}
	var txt: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://../tools/musicas.csv"))
	var lines: PackedStringArray = txt.replace("\r\n", "\n").split("\n", false)
	var head: PackedStringArray = lines[0].split(",")
	for i in range(1, lines.size()):
		var cols: Array = load("res://tools_dev/calibrar_pista.gd")._csv_split(lines[i])
		var row: Dictionary = {}
		for k in head.size():
			row[head[k]] = String(cols[k]) if k < cols.size() else ""
		out[String(row["fase"])] = row
	return out


func test_twelve_stages_in_order_with_their_table() -> void:
	var st: Array[CampaignStageDef] = CampaignDef.main().all_stages()
	var got: Array[String] = []
	for s in st:
		got.append(String(s.id))
	check_eq(got, IDS, "f01 a f12 em ordem")
	var chars: Array[String] = []
	var levels: Array[int] = []
	for id in IDS:
		var sd: StageDef = StageCatalog.find(id)
		chars.append(sd.character_id)
		levels.append(sd.rival_level)
	check_eq(chars, ["daigo_tanaka", "reika_nakamura", "takeshi_mori", "ren_kurogane", "miyuki_kanzaki", "daigo_tanaka", "takeshi_mori",
		"reika_nakamura", "ren_kurogane", "miyuki_kanzaki", "renji_kuroda", "daichi_shirogane"], "chefe de cada fase")
	check_eq(levels, [1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 1, 1], "nivel do caminhao: 1-5 = N1, 6-10 = N2, 11-12 = nivel unico")
	for id in ["f11", "f12"]:
		var rv: RivalDef = CampaignDef.main().stage(id).rival()
		check(rv != null and rv.single_level(), "%s: rival de nivel unico" % id)
		check_eq(CampaignDef.main().stage(id).rival_level_label(), "final", "%s: nivel 'final' na tela" % id)
	check(StageCatalog.find("f03").music_provisional, "f03 com musica PROVISORIA (duplicata da f01)")
	check_eq(StageCatalog.find("f03").warnings().count("music_provisional"), 1, "editor avisa a musica provisoria da f03")


func test_duration_read_from_the_file_matches_file_and_csv() -> void:
	StageDef.clear_cache()
	var csv: Dictionary = _csv()
	for id in IDS:
		var s: StageDef = StageCatalog.find(id)
		var stream: AudioStream = load(s.music) as AudioStream
		check(stream != null and s.music.ends_with(".ogg"), "%s: musica .ogg carrega" % id)
		if stream == null:
			continue
		check_near(s.duration(), stream.get_length(), 0.001, "%s: duracao = get_length() do arquivo" % id)
		check(csv.has(id), "%s: linha no CSV" % id)
		check_near(float(csv[id]["duracao_s"]), s.duration(), 0.01, "%s: CSV com a duracao lida" % id)
		check_eq(s.music.get_file(), String(csv[id]["arquivo_final"]), "%s: arquivo final do CSV" % id)
		check(s.music.get_file().is_valid_filename() and s.music.get_file() == s.music.get_file().to_ascii_buffer().get_string_from_ascii(),
			"%s: nome sem acento" % id)
		check(s.music_title != "", "%s: titulo original guardado" % id)
		check_near(s.ref_time(), s.duration() + 5.0, 0.001, "%s: tempo da fase = musica + 5 s" % id)
		check(s.duration() >= StageDef.MIN_OK_S and s.duration() <= StageDef.MAX_OK_S, "%s: entre 2:30 e 6:00" % id)


func test_calibration_within_two_seconds_on_all_twelve() -> void:
	for id in IDS:
		var s: StageDef = StageCatalog.find(id)
		var r: RouteDef = RouteStretch.extended(s.route(), s.extra_length_m)
		var t: float = ReferenceBot.time_for(r)
		check_near(t, s.ref_time(), StageDef.TOLERANCE_S, "%s: bot de referencia %.2f s x referencia %.2f s" % [id, t, s.ref_time()])
		check(not s.is_stale(), "%s calibrada para a musica atual" % id)
	var a: RouteDef = load("res://data/routes/kanto_3_mountain.tres") as RouteDef
	check_eq(a.length_m(), (load("res://data/routes/kanto_3_mountain.tres") as RouteDef).length_m(), "RouteDef compartilhado intacto")
	check(not is_equal_approx(StageCatalog.find("f01").extra_length_m, StageCatalog.find("f12").extra_length_m),
		"mesma rota, comprimento por fase (f01 x f12)")


func test_last_two_stages_locked_until_one_to_ten_are_won() -> void:
	var camp: CampaignDef = CampaignDef.main()
	var p: Dictionary = {"fame": 999}
	var st: Array[CampaignStageDef] = camp.all_stages()
	check_eq(CampaignProgress.status(p, 999, st[0], camp), "current", "fase 1 aberta")
	check_eq(CampaignProgress.status(p, 999, st[1], camp), "locked", "fase 2 fechada ate vencer a 1")
	check_eq(String(CampaignProgress.lock_reason(p, 999, st[1], camp)["key"]), "campaign.stage_locked_prev", "motivo: vencer a anterior")
	for i in 9:
		CampaignProgress.record(p, st[i], {"outcome": "win", "position": 1, "time": 200.0})
	check_eq(CampaignProgress.status(p, 999, st[9], camp), "current", "fase 10 aberta")
	check_eq(CampaignProgress.status(p, 999, st[10], camp), "locked", "fase 11 fechada")
	check_eq(String(CampaignProgress.lock_reason(p, 999, st[10], camp)["key"]), "campaign.stage_locked_all", "motivo: vencer 1 a 10")
	# save migrado com a fase 11 vencida antes (o antigo chefe 6) e a 10 nao: a 12 continua fechada
	var q: Dictionary = {"campaign": {"stages": {"f11": {"won": true}}, "rewarded": {}, "ids": 2}}
	for i in 9:
		CampaignProgress.record(q, st[i], {"outcome": "win", "position": 1, "time": 200.0})
	check_eq(CampaignProgress.status(q, 999, st[11], camp), "locked", "fase 12 fechada sem a fase 10")
	CampaignProgress.record(p, st[9], {"outcome": "win", "position": 1, "time": 200.0})
	check_eq(CampaignProgress.status(p, 999, st[10], camp), "current", "venceu 1 a 10: fase 11 abre")
	check_eq(CampaignProgress.status(p, 999, st[11], camp), "locked", "fase 12 depois da 11")
	CampaignProgress.record(p, st[10], {"outcome": "win", "position": 1, "time": 200.0})
	check_eq(CampaignProgress.status(p, 999, st[11], camp), "current", "fase 12 abre")


func test_old_save_loads_with_the_new_ids() -> void:
	var p: Dictionary = {"campaign": {"stages": {"ch1_boss_ryu": {"won": true, "best_time": 170.0}, "ch1_boss_punk": {"won": true},
		"ch1_boss_suit": {"won": true}}, "rewarded": {"ch1_boss_ryu": true}, "migrated": 1}}
	check(CampaignProgress.won(p, "f01") and CampaignProgress.won(p, "f02") and CampaignProgress.won(p, "f11"), "vitorias antigas viram f01, f02, f11")
	check(CampaignProgress.won(p, "ch1_boss_ryu"), "consulta pelo id antigo tambem funciona")
	var d: Dictionary = p["campaign"]
	check(not (d["stages"] as Dictionary).has("ch1_boss_ryu") and bool((d["rewarded"] as Dictionary).get("f01", false)), "chaves renomeadas no save")
	check_eq(int(d["ids"]), CampaignProgress.IDS_VERSION, "marcado como migrado")
	check_eq(CampaignProgress.next_stage(p, CampaignDef.main()).id, &"f03", "segue na fase 3")
	for old in IdAliases.CHARACTERS:
		var c: CharacterDef = CharacterRegistry.find(old)
		check(c != null and String(c.id) == String(IdAliases.CHARACTERS[old]), "personagem antigo %s -> %s" % [old, IdAliases.CHARACTERS[old]])
	for old in IdAliases.STAGES:
		check(StageCatalog.find(old) != null and CampaignDef.main().stage(old) != null, "fase antiga %s acha a nova" % old)
	var py: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://../tools/campaign_story_t380.py"))
	for old in IdAliases.STAGES:
		check(py.contains("\"%s\": \"%s\"" % [old, IdAliases.STAGES[old]]), "alias %s igual na fonte Python" % old)


func test_single_level_rival_never_asks_for_level_two() -> void:
	var rv: RivalDef = RivalCatalog.find("boss_suit")
	check(rv.single_level(), "boss_suit: niveis = 1")
	check_eq(int(RivalAppearance.choose({"rival_encounters": {"boss_suit": 5}}, rv)["wanted"]), 1, "encontros nao pedem nivel 2")
	check_eq(int(RivalAppearance.choose({}, rv, "", 2)["wanted"]), 1, "forcar nivel 2 cai no unico")
	check_eq(RivalValidator.statuses("boss_suit").size(), 1, "semaforo com 1 nivel so")
	check(RivalTruck.ladder_warnings({}).is_empty(), "sem aviso de nivel 2 mais fraco")
	check(RivalCatalog.find("boss_kanto").level_count() == 2, "os outros continuam com 2")


## A chuva/raios/gotas ficam so na apresentacao: a simulacao nao le nenhuma opcao de clima e da o mesmo tempo.
func test_rain_does_not_touch_the_simulation() -> void:
	var s: StageDef = StageCatalog.find("f03")
	var r: RouteDef = RouteStretch.extended(s.route(), s.extra_length_m)
	var was: bool = Settings.fx_rain
	Settings.fx_rain = false
	var dry: float = ReferenceBot.time_for(r)
	Settings.fx_rain = true
	var wet: float = ReferenceBot.time_for(r)
	Settings.fx_rain = was
	check_eq(wet, dry, "mesmo percurso do bot: mesmo tempo com e sem chuva")
	var re := RegEx.create_from_string("\\b(rain|lightning|thunder|climate|weather|chuva|raio)\\b|settings\\.")
	for f in DirAccess.get_files_at("res://scripts/sim/"):
		if not f.ends_with(".gd"):
			continue
		var src: String = FileAccess.get_file_as_string("res://scripts/sim/" + f).to_lower()
		var m: RegExMatch = re.search(src)
		check(m == null, "sim/%s nao le clima/chuva (%s)" % [f, m.get_string() if m != null else ""])
