extends TestCase
## T-309: no Japanese script (kanji/kana) in the INTERFACE; texts in pt-BR (default) with the English translation.
## - pt-BR.json and en.json have exactly the same keys and the same "%d/%s" slots, and no Japanese script;
## - the voice subtitles exist in pt and en for every voice x line, with no Japanese script (the drivers still SPEAK
##   Japanese: data/voices keeps ja/romaji for the audio);
## - screens built for real in both languages (menu, campaign, diary, options) show no Japanese script;
## - UI scripts have no Japanese string literal, except the documented WORLD files (signs inside the game world) and
##   the logo seal (Marco: the 爆走 seal is identity of the logo and stays).

const IN_TREE := true
const PT := "res://data/i18n/pt-BR.json"
const EN := "res://data/i18n/en.json"
## UI scripts that may hold Japanese strings because they draw the WORLD or the logo (docs/DECISOES.md, T-309).
const WORLD_EXCEPTIONS: Array[String] = [
	"res://scripts/ui/menu_bg/",                       # 3D yard behind the main menu: neon/store/workshop signs
	"res://scripts/ui/components/neon_seal.gd",        # logo seal 爆走 (decision of the Marco: stays)
]
const SPEC := "%[-+0-9.]*[dsf%]"


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


static func has_japanese(text: String) -> bool:
	for ch in text:
		var c: int = ch.unicode_at(0)
		if (c >= 0x3040 and c <= 0x30ff) or (c >= 0x3400 and c <= 0x9fff) or (c >= 0xff66 and c <= 0xff9f) \
				or (c >= 0x3000 and c <= 0x303f) or (c >= 0xf900 and c <= 0xfaff):
			return true
	return false


func _json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _slots(s: String) -> Array:
	var re := RegEx.create_from_string(SPEC)
	var out: Array = []
	for m in re.search_all(s):
		out.append(m.get_string())
	out.sort()
	return out


func test_same_keys_and_slots_in_both_languages() -> void:
	var pt: Dictionary = _json(PT)
	var en: Dictionary = _json(EN)
	check(en.size() > 1000, "en.json carrega (%d chaves)" % en.size())
	var only_pt: PackedStringArray = []
	var only_en: PackedStringArray = []
	var bad: PackedStringArray = []
	for k in pt:
		if not en.has(k):
			only_pt.append(k)
		elif _slots(String(pt[k])) != _slots(String(en[k])):
			bad.append(k)
	for k in en:
		if not pt.has(k):
			only_en.append(k)
		elif String(en[k]).strip_edges() == "":
			bad.append(k + " (vazio)")
	check(only_pt.is_empty(), "chaves do pt-BR sem traducao no en.json: %s" % ", ".join(only_pt))
	check(only_en.is_empty(), "chaves do en.json que nao existem no pt-BR: %s" % ", ".join(only_en))
	check(bad.is_empty(), "%%d/%%s diferentes entre pt-BR e en: %s" % ", ".join(bad))


func test_no_japanese_in_any_ui_text() -> void:
	for path in [PT, EN]:
		var d: Dictionary = _json(path)
		var found: PackedStringArray = []
		for k in d:
			if has_japanese(String(d[k])):
				found.append(k)
		check(found.is_empty(), "%s com escrita japonesa: %s" % [path.get_file(), ", ".join(found)])


func test_voice_subtitles_pt_and_en_without_japanese() -> void:
	var n: int = 0
	for vid in VoiceBank.voice_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		for lid in v.lines:
			var tx: Dictionary = VoiceBank.text(vid, lid)
			check(String(tx["pt"]) != "" and String(tx["en"]) != "", "%s %s: legenda pt e en" % [vid, lid])
			check(not has_japanese(String(tx["pt"])) and not has_japanese(String(tx["en"])), "%s %s: legenda sem japones" % [vid, lid])
			check(String(tx["ja"]) != "", "%s %s: a fala continua em japones (audio)" % [vid, lid])
			for mode in [1, 2]:
				for row in VoiceSubtitle.lines_for(tx, mode):
					check(not has_japanese(row), "%s %s modo %d: legenda na tela sem japones" % [vid, lid, mode])
			n += 1
	check(n > 200, "falas conferidas (%d)" % n)
	check_eq(VoiceBank.en_text("yankii_m35", "01"), "I said move, hey!", "texto proprio da voz")
	check_eq(VoiceBank.en_text("kozo_f18", "29"), "Scared?", "sem texto proprio: o da fala")


func test_ui_scripts_have_no_japanese_literals() -> void:
	var files: Array[String] = []
	_scripts("res://scripts/ui/", files)
	for f in ["res://scripts/road3d/duel_cards.gd", "res://scripts/road3d/duel_intro.gd", "res://scripts/road3d/race_dopamine.gd"]:
		if FileAccess.file_exists(f):
			files.append(f)
	var lit := RegEx.create_from_string("\"([^\"\\\\]|\\\\.)*\"")
	var found: PackedStringArray = []
	for f in files:
		var skip: bool = false
		for ex in WORLD_EXCEPTIONS:
			if f.begins_with(ex):
				skip = true
		if skip:
			continue
		var n: int = 0
		for line in FileAccess.get_file_as_string(f).split("\n"):
			n += 1
			var code: String = line.strip_edges()
			if code.begins_with("#"):
				continue                                    # comments may name the old kanji
			for m in lit.search_all(line):
				if has_japanese(m.get_string()):
					found.append("%s:%d" % [f.get_file(), n])
	check(found.is_empty(), "texto japones em script de interface: %s" % ", ".join(found))
	for f in DirAccess.get_files_at("res://data/rivals/"):
		if f.ends_with(".tres"):
			var rv: RivalDef = load("res://data/rivals/" + f) as RivalDef
			check(rv.crest != "" and not has_japanese(rv.crest), "brasao do rival %s em letra" % rv.id)
	for c in DuelCards.HUMAN_CRESTS + [DuelCards.PLAYER_CREST]:
		check(not has_japanese(String(c)), "brasao %s sem kanji" % c)


func _scripts(dir: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + f)
	for sub in DirAccess.get_directories_at(dir):
		_scripts(dir + sub + "/", out)


func _texts(n: Node, out: Array[String]) -> void:
	if n is Label:
		out.append((n as Label).text)
	elif n is Button:
		out.append((n as Button).text)
		if n is OptionButton:
			for i in (n as OptionButton).item_count:
				out.append((n as OptionButton).get_item_text(i))
	elif n is LineEdit:
		out.append((n as LineEdit).text)
	for c in n.get_children():
		_texts(c, out)


func _screens_text() -> Array[String]:
	var gs: Node = _root().get_node("GameState")
	var out: Array[String] = []
	var layer := CanvasLayer.new()
	_root().add_child(layer)
	var home := MenuHome.new()
	home.build(gs)
	layer.add_child(home)
	for b in home.banners:
		out.append(b.label_text)
	var cb := CampaignBriefing.new()
	cb.build(gs, FreightMarket.all_routes()[0])
	layer.add_child(cb)
	var dd := DrivingDiary.new()
	dd.build(gs)
	layer.add_child(dd)
	var op := OptionsPanel.new()
	layer.add_child(op)
	for tab in ["controls", "graphics", "audio", "account", "advanced"]:
		op._show(tab)
		_texts(op, out)
	_texts(layer, out)                                   # (the result screen has its own check in test_result_t308)
	_root().remove_child(layer)
	layer.free()
	return out


func test_screens_in_both_languages_have_no_japanese() -> void:
	var st: Node = _root().get_node("Settings")
	var was: String = String(st.language)
	var subs: int = int(st.voice_subs)
	for lang in ["pt-BR", "en"]:
		st.language = lang
		var texts: Array[String] = _screens_text()
		check(texts.size() > 60, "%s: textos coletados (%d)" % [lang, texts.size()])
		var bad: PackedStringArray = []
		for t in texts:
			if has_japanese(t):
				bad.append(t)
		check(bad.is_empty(), "%s: tela com escrita japonesa: %s" % [lang, ", ".join(bad)])
		if lang == "en":
			check("CAMPAIGN" in texts or "CAMPAIGN".to_upper() in texts, "menu em ingles (CAMPAIGN)")
			check(not "CAMPANHA" in texts, "nada do menu ficou em portugues")
	st.language = was
	st.voice_subs = subs


func test_language_switch_and_money_format() -> void:
	var st: Node = _root().get_node("Settings")
	var was: String = String(st.language)
	var subs: int = int(st.voice_subs)
	st.voice_subs = 1
	check(st.set_language("en"), "troca para ingles")
	check_eq(Tr.t("menu.garage"), "GARAGE", "texto em ingles")
	check_eq(Tr.yen(12345), "¥12,345", "dinheiro em ingles")
	check_eq(int(st.voice_subs), 2, "a legenda acompanha o idioma")
	check(not st.set_language("xx"), "idioma desconhecido nao troca")
	check(st.set_language("pt-BR"), "volta para portugues")
	check_eq(Tr.t("menu.garage"), "GARAGEM", "texto em portugues")
	check_eq(Tr.yen(12345), "12.345 ¥", "dinheiro em portugues")
	check_eq(int(st.voice_subs), 1, "legenda em portugues")
	st.voice_subs = 0
	st.set_language("en")
	check_eq(int(st.voice_subs), 0, "legenda desligada continua desligada")
	st.language = was
	st.voice_subs = subs


## Old settings file (pt + romaji / kanji = 2/3) opens as Portuguese subtitles; the new key is saved.
func test_old_subtitle_setting_migrates() -> void:
	var st: Node = _root().get_node("Settings")
	var was_lang: String = String(st.language)
	var was_subs: int = int(st.voice_subs)
	var path := "user://test_settings_t309.cfg"
	for old in [[0, 0], [1, 1], [2, 1], [3, 1]]:
		var cfg := ConfigFile.new()
		cfg.set_value("audio", "voice_subs", old[0])
		cfg.set_value("general", "language", "pt-BR")
		cfg.save(path)
		st.load_settings(path)
		check_eq(int(st.voice_subs), int(old[1]), "opcao antiga %d" % old[0])
	st.voice_subs = 2
	st.save_settings(path)
	var back := ConfigFile.new()
	back.load(path)
	check_eq(int(back.get_value("audio", "voice_subtitles", -1)), 2, "grava a chave nova")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	st.language = was_lang
	st.voice_subs = was_subs
