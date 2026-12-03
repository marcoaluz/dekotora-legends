extends TestCase
## T-586: menus e garagem maiores no celular por UM ponto (UiScale -> content_scale_factor da janela raiz).
## PC fica 1.0; celular 2712x1220 (~440 dpi) fica ~1,3; tablet fica 1.0; a corrida fica sempre 1.0; a opcao
## "Tamanho da interface" grava em Settings.ui_size; nunca deixa a tela com menos de UiScale.MIN_UNITS_H de altura.

const IN_TREE := true


func _root() -> Window:
	return Engine.get_main_loop().root


func test_pc_stays_at_one() -> void:
	check_eq(UiScale.auto_factor(false, 1080.0, 96.0), 1.0, "PC automatico = 1.0")
	check_eq(UiScale.auto_factor(false, 2160.0, 160.0), 1.0, "PC 4K automatico = 1.0")
	check_eq(UiScale.factor_for(0, false, 1080.0, 96.0), 1.0, "opcao Automatico no PC = 1.0")


func test_phone_gets_bigger() -> void:
	var f: float = UiScale.auto_factor(true, 1220.0, 440.0)          # Xiaomi 2311DRK48G, 2712x1220
	check(f >= 1.25 and f <= 1.35, "celular 2712x1220 entre 1,25 e 1,35 (veio %.2f)" % f)
	check_eq(UiScale.auto_factor(true, 1600.0, 240.0), 1.0, "tablet (6,7\" de altura) fica 1.0")
	check_eq(UiScale.auto_factor(true, 720.0, 320.0), UiScale.AUTO_MAX, "celular pequeno para no maximo")
	check_eq(UiScale.auto_factor(true, 0.0, 0.0), 1.0, "sem tamanho de tela = 1.0")


func test_fixed_sizes_and_floor() -> void:
	check_eq(UiScale.factor_for(1, true, 1220.0, 440.0), 1.0, "100% no celular = 1.0")
	check_eq(UiScale.factor_for(2, false, 1080.0, 96.0), 1.15, "115% no PC = 1,15")
	check_eq(UiScale.factor_for(3, false, 1080.0, 96.0), 1.3, "130% no PC = 1,3")
	for id in UiScale.SIZES.size():
		var f: float = UiScale.factor_for(id, true, 700.0, 500.0)
		check(540.0 / f >= UiScale.MIN_UNITS_H - 0.01, "tamanho %d nao deixa a tela com menos de %d de altura" % [id, UiScale.MIN_UNITS_H])
	check_eq(UiScale.factor_for(99, false, 1080.0, 96.0), 1.0, "valor invalido = automatico")


func test_race_keeps_native_size() -> void:
	for p in UiScale.NATIVE_SCENES:
		check_eq(UiScale.factor_for_scene(p), 1.0, "%s fica 1.0" % p)


func test_apply_sets_root_and_restores() -> void:
	var root: Window = _root()
	var before: float = root.content_scale_factor
	UiScale.apply(root.get_tree(), "res://scenes/race/race3d.tscn")
	check_eq(root.content_scale_factor, 1.0, "corrida aplica 1.0")
	UiScale.apply(root.get_tree(), "res://scenes/menu/main_menu.tscn")
	check_eq(root.content_scale_factor, UiScale.menu_factor(), "menu aplica o fator do menu")
	root.content_scale_factor = before


func test_option_saved_and_loaded() -> void:
	var st: Node = _root().get_node("Settings")
	var old: int = int(st.ui_size)
	var path: String = "user://test_settings_t586.cfg"
	st.ui_size = 3
	st.save_settings(path)
	st.ui_size = 0
	st.load_settings(path)
	check_eq(int(st.ui_size), 3, "ui_size gravado e lido")
	st.ui_size = old
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_fit_lowers_only_what_is_needed() -> void:
	var base := Vector2(1200, 540)                   # celular 2712x1220 em unidades com fator 1
	check_near(UiScaleFit.fit_factor(1.3, base, Vector2(852, 425)), 1.27, 0.01, "menu: 1,3 -> 1,27")
	check_near(UiScaleFit.fit_factor(1.3, base, Vector2(948, 520)), 1.04, 0.01, "Campanha: cabe com 1,04")
	check_eq(UiScaleFit.fit_factor(1.3, base, Vector2(600, 300)), 1.3, "tela pequena fica no fator pedido")
	check_eq(UiScaleFit.fit_factor(1.3, base, Vector2(1300, 600)), 1.0, "nunca abaixo de 1.0")
	check_eq(UiScaleFit.fit_factor(1.0, base, Vector2.ZERO), 1.0, "PC continua 1.0")


func test_needed_size_reads_top_containers() -> void:
	var layer := CanvasLayer.new()
	var holder := Control.new()
	layer.add_child(holder)
	var box := VBoxContainer.new()
	holder.add_child(box)
	var tall := Control.new()
	tall.custom_minimum_size = Vector2(300, 480)
	box.add_child(tall)
	var hidden := VBoxContainer.new()                # escondido nao conta
	hidden.visible = false
	var huge := Control.new()
	huge.custom_minimum_size = Vector2(5000, 5000)
	hidden.add_child(huge)
	holder.add_child(hidden)
	_root().add_child(layer)
	var need: Vector2 = UiScaleFit.needed_size(layer)
	check_eq(need, Vector2(300, 480), "mede o container de cima (veio %s)" % need)
	layer.free()


func test_compact_follows_height() -> void:
	var root: Window = _root()
	var before: float = root.content_scale_factor
	root.content_scale_factor = 1.0
	var h1: float = root.get_visible_rect().size.y
	root.content_scale_factor = 1.3
	var h13: float = root.get_visible_rect().size.y
	if h1 >= UiScale.COMPACT_H:                  # headless may have no real window size: only check when it has one
		check(UiScale.compact() == (h13 < UiScale.COMPACT_H), "compacto so quando a tela fica baixa (%.0f)" % h13)
		root.content_scale_factor = 1.0
		check(not UiScale.compact(), "PC (540 de altura) nunca e compacto")
	root.content_scale_factor = before
