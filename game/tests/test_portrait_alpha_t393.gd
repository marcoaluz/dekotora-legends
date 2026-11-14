extends TestCase
## T-393: todo retrato de personagem que o jogo mostra é PNG com transparência (sem o fundo cinza da Meshy): tem canal
## alfa, não é todo opaco nem todo transparente, os cantos de cima são transparentes (fundo) e o meio de baixo é
## opaco (o corpo do personagem). Vale para os 9 personagens das imagens (5 rostos cada), para os retratos ligados nos
## personagens (CharacterDef.portrait, com as expressões) e para o Daigo (rival1, foto do 3D que já vinha com alfa).

const EXTRA: Array[String] = ["res://assets/ui/portraits/rival1.png", "res://assets/ui/portraits/rival1_taunt.png",
	"res://assets/ui/portraits/rival1_angry.png", "res://assets/ui/portraits/rival1_confident.png"]


func _paths() -> Array[String]:
	var out: Array[String] = []
	for id in CharacterPortrait.IDS:
		out.append(CharacterPortrait.path(id))
		for ex in CharacterPortrait.EXPRESSIONS:
			out.append(CharacterPortrait.expression_path(id, ex))
	for c in CharacterRegistry.all():
		if c.portrait != "":
			out.append(c.portrait)
			for ex in CharacterPortrait.EXPRESSIONS:
				var p: String = CharacterRegistry.portrait_of(String(c.id), ex)
				if p != "":
					out.append(p)
	for p in EXTRA:
		out.append(p)
	var uniq: Array[String] = []
	for p in out:
		if p != "" and not uniq.has(p):
			uniq.append(p)
	return uniq


## Fração de pixels com alfa <= lo e >= hi (amostra a cada 4 px).
func _alpha_stats(img: Image) -> Vector2:
	var clear: int = 0
	var solid: int = 0
	var n: int = 0
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var a: float = img.get_pixel(x, y).a
			clear += 1 if a <= 0.02 else 0
			solid += 1 if a >= 0.98 else 0
			n += 1
	return Vector2(float(clear) / n, float(solid) / n)


func test_every_portrait_has_transparency() -> void:
	var paths: Array[String] = _paths()
	check(paths.size() >= 9 * 5, "retratos encontrados: %d" % paths.size())
	for p in paths:
		check(ResourceLoader.exists(p), "existe: " + p)
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(p))
		check(img != null and not img.is_empty(), "abre o PNG: " + p)
		if img == null or img.is_empty():
			continue
		check(img.detect_alpha() != Image.ALPHA_NONE, "tem canal alfa usado: " + p)
		var st: Vector2 = _alpha_stats(img)
		check(st.x > 0.05, "não é todo opaco (%.0f%% transparente): %s" % [st.x * 100.0, p])
		check(st.y > 0.15, "não é todo transparente (%.0f%% opaco): %s" % [st.y * 100.0, p])
		var w: int = img.get_width()
		var h: int = img.get_height()
		check(img.get_pixel(2, 2).a < 0.1 and img.get_pixel(w - 3, 2).a < 0.1, "cantos de cima transparentes: " + p)
		check(img.get_pixel(w / 2, h - 3).a > 0.9, "meio de baixo opaco (o corpo): " + p)


func test_cutout_tool_prefers_semfundo() -> void:
	var tool: GDScript = load("res://tools_dev/make_portraits_t366.gd")
	# docs/Personagens fica fora do Git: num clone novo não há o que conferir
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://../docs/Personagens")):
		return
	for id in CharacterPortrait.IDS:
		var p: String = tool.pick(id + "_neutral.png")
		check(p.ends_with("_semfundo.png"), "o recorte do jogo usa a versão sem fundo: " + p.get_file())
