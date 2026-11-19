extends TestCase
## T-479: molduras dos chefes. Cada chefe tem as molduras certas (5 com N1 e N2, Renji e Daichi só N2), a função
## BossFrames.para escolhe a moldura certa nas 12 fases, sem arquivo cai na genérica sem erro, retrato ausente não trava,
## "Reduzir efeitos" para as animações, as partes animadas ficam dentro do quadro e os SVGs só usam cores do kit.

const IN_TREE := true
const TWO: Array[String] = ["daigo_tanaka", "reika_nakamura", "takeshi_mori", "ren_kurogane", "miyuki_kanzaki"]
const ONE: Array[String] = ["renji_kuroda", "daichi_shirogane"]
## Paleta do kit (docs/DIRECAO_UI.md) + ouro rosado da Miyuki (docs/DECISOES.md, T-479).
const EXTRA_COLORS: Array[String] = ["#e8a48a"]


func _set_files(pre: String, n2: bool) -> Array[String]:
	var out: Array[String] = [pre + "_round.svg", pre + "_rect.svg", pre + "_round_s.png", pre + "_rect_s.png"]
	if n2:
		out.append_array([pre + "_round_glow.svg", pre + "_rect_glow.svg", pre + "_fx.svg"])
	return out


func test_every_boss_has_the_right_frames() -> void:
	for id in TWO:
		var c: CharacterDef = CharacterRegistry.find(id)
		check(c != null, "personagem %s" % id)
		if c == null:
			continue
		check_eq(c.frame_n1, BossFrames.DIR + id + "_n1", "%s frame_n1" % id)
		check_eq(c.frame_n2, BossFrames.DIR + id + "_n2", "%s frame_n2" % id)
		for p in _set_files(c.frame_n1, false) + _set_files(c.frame_n2, true):
			check(ResourceLoader.exists(p), "%s: falta %s" % [id, p])
		check(ResourceLoader.exists(BossFrames.DIR + id + "_kanji.svg"), "%s: falta o kanji" % id)
	for id in ONE:
		var c2: CharacterDef = CharacterRegistry.find(id)
		check(c2 != null and c2.frame_n1 == "", "%s só tem N2 (frame_n1 vazio)" % id)
		check(c2 != null and c2.frame_n2 == BossFrames.DIR + id + "_n2", "%s frame_n2" % id)
		for p in _set_files(BossFrames.DIR + id + "_n2", true):
			check(ResourceLoader.exists(p), "%s: falta %s" % [id, p])
		check(not ResourceLoader.exists(BossFrames.DIR + id + "_n1_round.svg"), "%s não deve ter N1" % id)
	for c3 in CharacterRegistry.all():
		if not c3.is_boss():
			check(c3.frame_n1 == "" and c3.frame_n2 == "", "%s não é chefe e não tem moldura" % c3.id)
	check(BossFrames.has_files(BossFrames.GENERIC), "moldura genérica do kit")


func test_para_picks_the_frame_of_each_of_the_12_stages() -> void:
	for n in range(1, 13):
		var sd: StageDef = StageCatalog.find("f%02d" % n)
		check(sd != null, "fase f%02d" % n)
		if sd == null:
			continue
		var f: BossFrames.Frame = BossFrames.para(sd.character_id, n)
		var want: int = 1 if n <= 5 else 2
		check(not f.generic, "f%02d (%s): não pode cair na genérica" % [n, sd.character_id])
		check_eq(f.level, want, "f%02d nível da moldura" % n)
		check_eq(f.single, n >= 11, "f%02d moldura única" % n)
		check_eq(f.prefix, BossFrames.DIR + "%s_n%d" % [sd.character_id, want], "f%02d arquivo" % n)
		check_eq(f.animated(), n >= 6, "f%02d animada só na N2/única" % n)
	check_eq(BossFrames.level_of_stage(5), 1, "fase 5 = N1")
	check_eq(BossFrames.level_of_stage(6), 2, "fase 6 = N2")
	check_eq(BossFrames.for_level("daichi_shirogane", 1).level, 2, "chefe de nível único usa a N2 em qualquer nível")


func test_missing_frame_falls_back_to_generic() -> void:
	var c := CharacterDef.new()
	c.id = &"teste_sem_arquivo"
	c.role = &"boss"
	c.frame_n1 = "res://assets/ui/boss_frames/nao_existe_n1"
	c.frame_n2 = ""
	var f1: BossFrames.Frame = BossFrames.para(c, 1)
	check(f1.generic and f1.prefix == BossFrames.GENERIC, "arquivo que falta = genérica")
	check(BossFrames.para(c, 7).generic, "N2 vazia = genérica")
	check(BossFrames.para("ninguem_existe", 3).generic, "id desconhecido = genérica")
	check(BossFrames.para(null, 3).generic, "nulo = genérica")
	check(BossFrames.para("trovao_rosa", 2).generic, "rival comum = genérica")
	check(not f1.animated() and f1.glow_path(BossFrames.Shape.ROUND) == "" and f1.fx_path() == "", "genérica não anima")
	# component with no portrait and no frame: builds, shows the studio light and the generic frame
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var bp: BossPortrait = BossPortrait.make("ninguem_existe", 1, BossFrames.Shape.RECT, 300.0)
	root.add_child(bp)
	var mat: ShaderMaterial = bp.get_node("Window").material as ShaderMaterial
	check(not bool(mat.get_shader_parameter("has_portrait")), "sem retrato: só a luz de fundo")
	check((bp.get_node("Frame") as TextureRect).texture != null, "sem moldura: a genérica aparece")
	check(not bp.is_animating(), "genérica parada")
	bp.queue_free()


func test_reduce_effects_stops_the_animation() -> void:
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var bp: BossPortrait = BossPortrait.make("daichi_shirogane", 12, BossFrames.Shape.ROUND, 420.0)
	root.add_child(bp)
	bp.size = Vector2(420, 420)
	bp.set_reduced(false)
	check(bp.is_animating(), "N2 anima sem 'Reduzir efeitos'")
	check(not bp.small, "420 px usa a moldura grande")
	check((bp.get_node("Glow") as TextureRect).texture != null, "camada de brilho")
	check((bp.get_node("Kanji") as TextureRect).texture != null or not BossFrames.show_kanji, "selo com kanji")
	check(bp.get_node("Fx").get_child_count() > 0, "detalhes que se mexem")
	bp.apply_time(0.4)
	var sm: ShaderMaterial = (bp.get_node("Frame") as TextureRect).material as ShaderMaterial
	check(sm != null and float(sm.get_shader_parameter("sweep")) > -0.5, "brilho passando em t=0,4")
	bp.set_reduced(true)
	check(not bp.is_animating(), "'Reduzir efeitos' para a animação")
	check((bp.get_node("Frame") as TextureRect).material == null, "sem brilho que passeia")
	check_eq(bp.get_node("Fx").get_child_count(), 0, "sem detalhes que se mexem")
	check_near((bp.get_node("Glow") as TextureRect).modulate.a, 0.85, 0.001, "brilho fixo, sem pulsar")
	bp.queue_free()
	var n1: BossPortrait = BossPortrait.make("daigo_tanaka", 1, BossFrames.Shape.ROUND, 420.0)
	root.add_child(n1)
	n1.set_reduced(false)
	check(not n1.is_animating(), "N1 nunca anima")
	n1.queue_free()
	var tiny: BossPortrait = BossPortrait.make("miyuki_kanzaki", 10, BossFrames.Shape.ROUND, 64.0)
	check(tiny.small and tiny.get_node("Fx").get_child_count() == 0, "pequeno (mapa): textura pequena, sem partículas")
	tiny.free()


func test_moving_details_stay_on_the_frame() -> void:
	for kind in ["rise", "fall", "orbit", "twinkle"]:
		for sh in [BossFrames.Shape.ROUND, BossFrames.Shape.RECT]:
			var cv: Rect2 = Rect2(Vector2.ZERO, BossFrames.canvas(sh))
			for i in 8:
				for k in 24:
					var st: Dictionary = BossPortraitFx.particle(kind, i, 8, k * 0.17, sh)
					check(cv.grow(-4.0).has_point(st["pos"]), "%s %d fora do quadro em %s" % [kind, i, str(st["pos"])])
					var a: float = float(st["alpha"])
					check(a >= 0.0 and a <= 1.0, "alfa entre 0 e 1")
	check_eq(BossPortraitFx.count_for(7, true), 4, "celular: metade das partículas")
	check_eq(BossPortraitFx.count_for(7, false), 7, "PC: todas")
	var off: int = 0
	for k in 90:
		off += 1 if BossPortraitFx.shine(k * 0.05) < -0.5 else 0
	check(off > 45, "o brilho passa de vez em quando, não o tempo todo (%d/90 parado)" % off)


func test_svg_files_load_and_use_only_kit_colours() -> void:
	var allowed: Array[String] = []
	for c in KitPalette.ALL.values():
		allowed.append("#" + (c as Color).to_html(false))
	allowed.append_array(EXTRA_COLORS)
	var rx := RegEx.new()
	rx.compile("#[0-9a-fA-F]{6}")
	var svgs: int = 0
	for f in DirAccess.get_files_at(BossFrames.DIR):
		if not f.ends_with(".svg"):
			continue
		svgs += 1
		var p: String = BossFrames.DIR + f
		var tex: Texture2D = load(p) as Texture2D
		check(tex != null, "SVG carrega: %s" % f)
		if tex != null and (f.ends_with("_round.svg") or f.ends_with("_rect.svg")):
			var want: Vector2 = BossFrames.ROUND_SIZE if f.ends_with("_round.svg") else BossFrames.RECT_SIZE
			check_eq(Vector2(tex.get_size()), want, "tamanho de %s" % f)
		for m in rx.search_all(FileAccess.get_file_as_string(p)):
			var hexs: String = m.get_string().to_lower()
			check(allowed.has(hexs), "%s usa cor fora da paleta: %s" % [f, hexs])
	check(svgs >= 5 * 6 + 2 * 4 + 2, "SVGs gerados: %d" % svgs)
