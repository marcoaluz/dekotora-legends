extends TestCase
## T-366: o retrato de cada personagem e a IMAGEM do conceito (Meshy), nao o 3D: existe, tem 512x640 (4:5),
## o RivalFigure devolve esse caminho (dialogo, duelo e mapa usam ele) e sem imagem volta para "" (retrato desenhado).


func test_every_character_has_image_portrait() -> void:
	for id in CharacterPortrait.IDS:
		check(CharacterPortrait.has(id), "retrato existe: " + id)
		var t: Texture2D = CharacterPortrait.texture(id)
		check(t != null, "carrega: " + id)
		if t != null:
			check_eq(t.get_width(), 512, "largura 512: " + id)
			check_eq(t.get_height(), 640, "altura 640: " + id)


func test_rival_figure_uses_the_image() -> void:
	for id in CharacterPortrait.IDS:
		check_eq(RivalFigure.portrait_path(id), CharacterPortrait.path(id), "RivalFigure.portrait_path = imagem: " + id)
		check_eq(RivalFigure.expression_path(id, "angry"), CharacterPortrait.DIR + id + "_angry.png", "expressao: bravo (T-367): " + id)
		check_eq(RivalFigure.expression_path(id, "xyz"), CharacterPortrait.path(id), "expressao desconhecida cai no retrato: " + id)
	# o rival 1 continua com o retrato dele (foto do 3D) e sem figura nao tem retrato
	check(RivalFigure.portrait_path("rival1").ends_with("chefe1.png"), "rival1 usa o retrato novo do Daigo (T-420)")
	check_eq(RivalFigure.portrait_path("nao_existe"), "", "sem imagem = vazio")
	check_eq(CharacterPortrait.path("nao_existe"), "", "sem imagem = vazio (CharacterPortrait)")


func test_source_images_exist_in_docs() -> void:
	# docs/Personagens fica fora do Git (originais pesados): num clone novo nao ha o que conferir
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://../docs/Personagens")):
		return
	for id in CharacterPortrait.IDS:
		var p: String = load("res://tools_dev/make_portraits_t366.gd").src_of(id + ".png")   # T-380: also in the per-character folders
		check(FileAccess.file_exists(p), "imagem de origem em docs/Personagens: " + id)


## T-367: os chefes e demais personagens nao tem animacao 3D: o rosto muda por imagem (falando, ganhou, perdeu, bravo).
func test_every_character_has_expression_faces() -> void:
	var seen: Dictionary = {}
	for id in CharacterPortrait.IDS:
		var base: String = CharacterPortrait.path(id)
		for ex in CharacterPortrait.EXPRESSIONS:
			var p: String = CharacterPortrait.expression_path(id, ex)
			check(p != base and p.ends_with("_%s.png" % ex), "expressao %s existe: %s" % [ex, id])
			var t: Texture2D = load(p) as Texture2D
			check(t != null and t.get_width() == 512 and t.get_height() == 640, "512x640: " + p)
			check(not seen.has(p), "arquivo diferente por expressao: " + p)
			seen[p] = true
		# nomes antigos do dialogo (T-313) e as novas
		check_eq(CharacterPortrait.expression_path(id, "confident"), base, "confident = rosto calmo: " + id)
		check_eq(CharacterPortrait.expression_path(id, "neutral"), base, "neutral = rosto calmo: " + id)
		check_eq(CharacterPortrait.expression_path(id, "taunt"), CharacterPortrait.expression_path(id, "win"), "taunt = sorriso de quem ganhou: " + id)
		check_eq(CharacterPortrait.expression_path(id, "xyz"), base, "expressao desconhecida cai no calmo: " + id)
		check_eq(CharacterPortrait.for_result(id, true), CharacterPortrait.expression_path(id, "win"), "ganhou: " + id)
		check_eq(CharacterPortrait.for_result(id, false), CharacterPortrait.expression_path(id, "lose"), "perdeu: " + id)
		# o RivalFigure (dialogo, duelo) devolve o mesmo
		check_eq(RivalFigure.expression_path(id, "angry"), CharacterPortrait.expression_path(id, "angry"), "RivalFigure usa as faces: " + id)


func test_rival1_keeps_its_own_expressions() -> void:
	check(RivalFigure.expression_path("rival1", "angry").ends_with("chefe1_angry.png"), "rival1 bravo: imagem nova (T-420)")
	check(RivalFigure.expression_path("rival1", "talk").ends_with("chefe1_talk.png"), "rival1 falando: imagem nova (T-420)")
	check(RivalFigure.expression_path("rival1", "lose").ends_with("chefe1_lose.png"), "rival1 derrota: imagem nova (T-420)")
