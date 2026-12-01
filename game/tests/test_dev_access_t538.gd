extends TestCase
## T-538: the owner's test tools exist only in the owner's build (debug, full game); public builds and the demo never
## offer them, whatever settings.cfg or the saved profile say; the demo never sells. No test writes Marco's settings
## or save (a temporary settings file; the profile is restored).

const IN_TREE := true
const TEST_CFG := "user://test_settings_t538.cfg"


func _root() -> Window:
	return Engine.get_main_loop().root


func _st() -> Node:
	return _root().get_node("Settings")


func _end() -> void:
	DevAccess.reset_tests()
	GameEdition.use_for_tests(null)
	ShopFlags.use_for_tests(null)
	ShopFlags.reset_cache()


func test_rule() -> void:
	DevAccess.reset_tests()
	GameEdition.use_for_tests(null)
	check_eq(DevAccess.allowed(), OS.is_debug_build(), "jogo completo: vale a build de depuracao")
	GameEdition.use_for_tests(GameEdition.demo_def())
	check(not DevAccess.allowed(), "demo: nunca, mesmo em depuracao")
	_end()


func test_public_build_ignores_saved_test_mode() -> void:
	var s: Node = _st()
	var was_dev: bool = s.dev_unlock
	var cfg := ConfigFile.new()
	cfg.set_value("advanced", "dev_unlock", true)
	cfg.save(TEST_CFG)
	DevAccess.use_for_tests(false)
	s.save_settings("user://test_settings_t538_keep.cfg")
	s.load_settings(TEST_CFG)
	check(not s.dev_unlock, "publica: o settings.cfg com dev_unlock=true nao liga o modo de teste")
	DevAccess.use_for_tests(true)
	s.load_settings(TEST_CFG)
	check(s.dev_unlock, "versao do Marco: le o modo de teste salvo")
	s.load_settings("user://test_settings_t538_keep.cfg")
	s.dev_unlock = was_dev
	DirAccess.remove_absolute(TEST_CFG)
	DirAccess.remove_absolute("user://test_settings_t538_keep.cfg")
	_end()


func test_public_build_cannot_turn_it_on_and_restores_money() -> void:
	var s: Node = _st()
	var gs: Node = _root().get_node("GameState")
	var was_dev: bool = s.dev_unlock
	var was_profile: Dictionary = gs.profile
	s.dev_unlock = false
	gs.profile = was_profile.duplicate(true)
	DevAccess.use_for_tests(false)
	var before: int = int(gs.profile.get("money", 0))
	gs.set_dev_unlock(true)
	check(not s.dev_unlock, "publica: set_dev_unlock(true) nao faz nada")
	check_eq(gs.money(), before, "publica: dinheiro real")
	gs.profile["money"] = 99_999_999
	gs.profile["money_real"] = 1234
	check(gs.migrate_profile(), "save em modo de teste e ajustado")
	check_eq(int(gs.profile["money"]), 1234, "volta o dinheiro real")
	check(not gs.profile.has("money_real"), "campo de teste some")
	DevAccess.use_for_tests(true)
	gs.profile["money_real"] = 50
	gs.migrate_profile()
	check(gs.profile.has("money_real"), "versao do Marco: o save em teste fica como esta")
	gs.profile = was_profile
	s.dev_unlock = was_dev
	_end()


func test_public_build_hides_options_and_creator() -> void:
	OptionsKit.save_path = TEST_CFG
	for owner_build in [false, true]:
		DevAccess.use_for_tests(owner_build)
		var holder := Control.new()
		holder.size = Vector2(960, 540)
		_root().add_child(holder)
		var op := OptionsPanel.new()
		holder.add_child(op)
		op._show("advanced")
		var texts: PackedStringArray = []
		for l in op.find_children("*", "Label", true, false):
			texts.append((l as Label).text)
		var all: String = "\n".join(texts)
		check_eq(all.contains(Tr.t("options.dev_unlock")), owner_build, "modo de teste na tela: %s" % owner_build)
		check_eq(op.find_child("Eco_combustivel", true, false) != null, owner_build, "interruptores: %s" % owner_build)
		check_eq(all.contains(Tr.t("options.explorer_mode")), owner_build, "T-555: camera livre so na versao do Marco")
		if not owner_build:
			check(not CreatorGate.menu_item_visible(), "publica: sem Modo Criador")
			check(not CreatorGate.allowed(PackedStringArray(["--creator"])), "publica: --creator nao abre")
			check(not EconomyFlags.reads_player_sources(), "publica: arquivo e --eco ignorados")
		_root().remove_child(holder)
		holder.free()
	OptionsKit.save_path = ""
	if FileAccess.file_exists(TEST_CFG):
		DirAccess.remove_absolute(TEST_CFG)
	_end()


func test_demo_never_sells() -> void:
	ShopFlags.use_for_tests(ShopFlags.all_on())
	GameEdition.use_for_tests(null)
	check(ShopFlags.is_on("vip") and ShopFlags.is_on("loja_gemas"), "completo: os interruptores valem")
	GameEdition.use_for_tests(GameEdition.demo_def())
	for n in ShopFlags.NAMES:
		check(not ShopFlags.is_on(n), "demo: %s desligado" % n)
	ShopFlags.reset_cache()
	check_eq(ShopFlags.current().summary(), "-", "demo: nada ligado")
	_end()
