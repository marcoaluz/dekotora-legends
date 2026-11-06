extends TestCase
## T-328 etapa 2/3: the UI kit (game/scripts/ui/kit/, game/scenes/ui/kit/), the theme (game/data/ui/theme.tres), the
## crests (game/assets/ui/kamon/) and the "Reduzir efeitos da interface" option. Every piece builds without error,
## the palette in the theme is the one of the code, the materials draw in every kind, the LED bar / counter / neon /
## switch / stamp behave, every crest exists in 2 sizes and nothing of the kit carries Japanese script.

const IN_TREE := true
const SCENES: Array[String] = ["metal_plate", "engraved_tag", "status_led", "led_bar", "metal_switch", "keycap",
	"paper_slip", "gold_frame", "title_band", "ribbon_banner", "hanko", "gold_text", "count_up_label", "kamon_icon",
	"neon_button", "brand_mark", "result_seal"]


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _settings() -> Node:
	return _root().get_node("Settings")


static func _has_japanese(text: String) -> bool:
	for ch in text:
		var c: int = ch.unicode_at(0)
		if (c >= 0x3040 and c <= 0x30ff) or (c >= 0x4e00 and c <= 0x9fff):
			return true
	return false


func test_theme_has_the_palette_and_fonts() -> void:
	var t: Theme = load(KitPalette.THEME_PATH) as Theme
	check(t != null, "theme.tres existe")
	if t == null:
		return
	for k in KitPalette.ALL:
		check(t.has_color(String(k), "Kit"), "cor %s no tema" % k)
		check(t.get_color(String(k), "Kit").is_equal_approx(KitPalette.ALL[k]), "cor %s igual ao codigo" % k)
	for f in ["display", "display_black", "text", "text_bold", "mono"]:
		check(t.has_font(f, "Kit"), "fonte %s no tema" % f)
	check(KitPalette.mono().get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x == KitPalette.mono().get_string_size("8", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x,
			"numeros de painel monoespacados")
	for txt in ["VITÓRIA ¥ 1º · ação", "Direção"]:
		check(KitPalette.display().has_char("Ó".unicode_at(0)) and KitPalette.text().has_char("ç".unicode_at(0)), "acentos do portugues (%s)" % txt)


func test_every_scene_instantiates() -> void:
	for n in SCENES:
		var p: String = "res://scenes/ui/kit/%s.tscn" % n
		check(ResourceLoader.exists(p), "cena %s" % n)
		var node: Node = (load(p) as PackedScene).instantiate()
		_root().add_child(node)
		check(node.get_script() != null, "%s com script" % n)
		check((node as Control).get_combined_minimum_size().x >= 0.0, "%s monta" % n)
		node.get_parent().remove_child(node)
		node.free()


func test_materials_draw_in_every_kind() -> void:
	var c := Control.new()
	_root().add_child(c)
	for k in KitStyle.Kind.values():
		var st: KitStyle = KitStyle.make(k)
		st.draw(c.get_canvas_item(), Rect2(0, 0, 160, 60))
		st.draw(c.get_canvas_item(), Rect2(0, 0, 3, 3))          # too small: nothing, no error
		check(st.get_minimum_size().x > 0.0, "margens do material %d" % k)
	var key: KitStyle = KitStyle.make(KitStyle.Kind.KEYCAP)
	var top0: float = key.content_margin_top
	key.pressed = true
	check(key.content_margin_top > top0, "tecla apertada afunda o texto")
	c.get_parent().remove_child(c)
	c.free()


func test_led_bar_lights_segment_by_segment() -> void:
	var b: LedBar = LedBar.make("Motor", 71, 14)
	_root().add_child(b)
	b.set_fill(0.0)
	check_eq(b.lit_segments(), 0, "apagada no comeco")
	check_eq(b.shown_pct(), 0, "0% no comeco")
	b.set_fill(1.0)
	check_eq(b.lit_segments(), roundi(14 * 0.71), "segmentos ate 71%")
	check_eq(b.shown_pct(), 71, "71% no fim")
	check_eq(b.colour(), KitPalette.LED_AMBER, "71% = ambar")
	b.pct = 92
	check_eq(b.colour(), KitPalette.LED_GREEN, ">= 80 verde")
	b.pct = 40
	check_eq(b.colour(), KitPalette.LED_RED, "< 50 vermelho")
	b.get_parent().remove_child(b)
	b.free()


func test_counter_formats_and_counts_up() -> void:
	var c: CountUpLabel = CountUpLabel.make(75020.0, CountUpLabel.Fmt.YEN)
	c.set_k(0.0)
	check_eq(c.text, Tr.yen(0), "comeca em 0")
	var last: float = -1.0
	for i in 11:
		c.set_k(float(i) / 10.0)
		check(c.shown_value() >= last, "so sobe")
		last = c.shown_value()
	check_eq(c.text, Tr.yen(75020), "termina no valor exato")
	check_eq(CountUpLabel.format(184.37, CountUpLabel.Fmt.CLOCK), "3:04,37", "relogio")
	check_eq(CountUpLabel.format(118.0, CountUpLabel.Fmt.PLUS_INT), "+118", "Fama")
	check_eq(CountUpLabel.format(0.0, CountUpLabel.Fmt.PLUS_YEN), Tr.yen(0), "zero sem +")
	c.free()


func test_neon_switch_stamp_and_reduced_effects() -> void:
	check_eq(NeonButton.flicker(1.0), 1.0, "neon aceso no fim")
	check(NeonButton.flicker(0.22) < 0.3, "pisca ao acender")
	check_near(NeonButton.flicker(0.22, true), 0.22, 0.001, "reduzido: so sobe")
	var nb: NeonButton = NeonButton.make("Continuar")
	nb.set_power(0.0)
	nb.set_power(1.0)
	check_eq(nb.text, "CONTINUAR", "texto do botao")
	nb.free()
	var sw: MetalSwitch = MetalSwitch.make("Chuva", false)
	_root().add_child(sw)
	sw.button_pressed = true
	for i in 30:
		sw._process(1.0 / 30.0)
	check_near(sw.lever(), 1.0, 0.001, "alavanca sobe ao ligar")
	sw.get_parent().remove_child(sw)
	sw.free()
	var h: Hanko = Hanko.make(Tr.t("result.stamp_unpaid").split("|"))
	h.set_stamp(0.0)
	h.set_stamp(1.0)
	check(not _has_japanese(h.text()), "carimbo sem japones (%s)" % h.text())
	check(h.text().length() > 0, "carimbo com texto")
	h.free()
	var st: Node = _settings()
	var old: bool = bool(st.get("fx_ui_reduce"))
	st.set("fx_ui_reduce", true)
	check(KitPalette.reduced_fx(), "opcao Reduzir efeitos lida pelo kit")
	st.set("fx_ui_reduce", false)
	check(not KitPalette.reduced_fx(), "opcao desligada")
	st.set("fx_ui_reduce", old)


func test_crests_exist_in_two_sizes_without_letters() -> void:
	var gen: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../tools/gen_kamon_t328.py"))
	check(gen != "", "gerador dos brasoes encontrado")
	for n in KamonIcon.NAMES:
		for big in [false, true]:
			var p: String = KamonIcon.path(String(n), big)
			check(ResourceLoader.exists(p), "brasao %s" % p)
			var tx: Texture2D = KamonIcon.tex(String(n), big)
			check(tx != null and tx.get_width() == (256 if big else 48), "%s carrega no tamanho certo (grande importado a 2x: nitido ate 128 px)" % p)
			var svg: String = FileAccess.get_file_as_string(p)
			check(not svg.contains("<text") and not _has_japanese(svg), "%s sem letras" % p)
		if gen != "":
			check(gen.contains('"%s": ' % n), "gerador tem %s" % n)


func test_kit_sources_have_no_japanese() -> void:
	for f in DirAccess.get_files_at("res://scripts/ui/kit/"):
		if f.ends_with(".gd") or f.ends_with(".gdshader"):
			check(not _has_japanese(FileAccess.get_file_as_string("res://scripts/ui/kit/" + f)), "%s sem japones" % f)
