extends TestCase
## T-585 (Marco, 2026-12-03: "depois que escolho uma cabine eu so consigo trocar comprando outra; mesmo para bau"):
## a cabine e o bau que o jogador JA TEM voltam ao caminhao de graca, quantas vezes quiser, pela garagem (cartao +
## botao USAR da ficha), no jogo completo e na demo, e a escolha continua depois de fechar e abrir o jogo.

const IN_TREE := true                            # monta a garagem de verdade (cartoes e ficha)
const SAVE := "user://test_t585_profile.json"


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _new_state(path: String) -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = path
	return gs


func _open(demo: bool) -> Node:
	GameEdition.use_for_tests(GameEdition.demo_def() if demo else null)
	ShopFlags.reset_cache()
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 3000000
	gs.profile["fame"] = 900
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


func _close(scr: Node) -> void:
	scr.queue_free()
	GameEdition.use_for_tests(null)
	ShopFlags.reset_cache()


func _primary(scr: Node) -> Button:
	return (scr.get("_right") as Node).find_child("Primary", true, false) as Button


## Toca no cartao e aperta o botao principal da ficha (o que o jogador faz). Devolve o texto do botao apertado.
func _tap_and_use(scr: Node, id: String) -> String:
	scr._select(id)
	var b: Button = _primary(scr)
	if b == null or b.disabled:
		return ""
	var t: String = b.text
	b.pressed.emit()
	return t


func _cab_round_trip(demo: bool) -> void:
	var tag: String = "demo" if demo else "completo"
	var scr: Node = _open(demo)
	var gs: Node = _gs()
	scr.set_tab("model")
	scr._set_sub("cab", false)
	var money: int = gs.money()
	for c in ["jac", "curta", "chata", "jac", "flat_quad", "chata"]:
		var used: String = _tap_and_use(scr, c)
		check_eq(used, Tr.t("garage.use_cab"), "%s: cabine %s tem USAR ESTA CABINE (nao COMPRAR)" % [tag, c])
		check_eq(CabCatalog.normalize(gs.profile.get("cab", "")), c, "%s: cabine %s voltou ao caminhao" % [tag, c])
	check_eq(gs.money(), money, "%s: trocar de cabine nao custa nada" % tag)
	_close(scr)


func _body_round_trip(demo: bool) -> void:
	var tag: String = "demo" if demo else "completo"
	var scr: Node = _open(demo)
	var gs: Node = _gs()
	scr.set_tab("model")
	scr._set_sub("body", false)
	check_eq(_tap_and_use(scr, "alubox"), Tr.t("garage.buy"), "%s: o bau pago comeca em COMPRAR" % tag)
	check(gs.body_owned("alubox"), "%s: comprado" % tag)
	var money: int = gs.money()
	for k in ["base", "alubox", "leve", "alubox", "longo", "alubox"]:
		var used: String = _tap_and_use(scr, k)
		check_eq(used, Tr.t("garage.use_body"), "%s: bau %s ja do jogador tem USAR ESTE MODELO" % [tag, k])
		check_eq(String(gs.profile.get("body", "")), k, "%s: bau %s voltou ao caminhao" % [tag, k])
	check_eq(gs.money(), money, "%s: voltar a um bau que voce ja tem nao cobra de novo" % tag)
	check_eq(int((gs.profile.get("stats", {}) as Dictionary).get("spent_trucks", -1)) > 0, true, "%s: so a 1a compra conta na Carreira" % tag)
	_close(scr)


func test_owned_cab_comes_back_for_free_full_game() -> void:
	_cab_round_trip(false)


func test_owned_cab_comes_back_for_free_demo() -> void:
	_cab_round_trip(true)


func test_owned_box_comes_back_for_free_full_game() -> void:
	_body_round_trip(false)


func test_owned_box_comes_back_for_free_demo() -> void:
	_body_round_trip(true)


## A escolha fica gravada: fechar e abrir o jogo (outro GameState lendo o mesmo arquivo) mostra a mesma cabine e o
## mesmo bau, e o bau comprado continua do jogador (volta de graca depois de abrir de novo).
func test_choice_survives_reload() -> void:
	var gs: Node = _new_state(SAVE)
	gs.new_profile()
	gs.profile["money"] = 3000000
	gs.profile["fame"] = 900
	check(gs.buy_body("alubox"), "comprou o bau pago")
	check(gs.select_cab("jac"), "cabine jac")
	check(gs.select_body("leve"), "bau leve (gratis)")
	var money: int = gs.money()
	gs.free()
	var gs2: Node = _new_state(SAVE)
	gs2.load_profile()
	check_eq(CabCatalog.normalize(gs2.profile.get("cab", "")), "jac", "cabine gravada")
	check_eq(String(gs2.profile.get("body", "")), "leve", "bau gravado")
	check(gs2.body_owned("alubox"), "o bau comprado continua seu depois de abrir o jogo")
	check(gs2.select_body("alubox"), "volta ao bau comprado")
	check(gs2.select_cab("chata"), "e troca a cabine")
	check_eq(gs2.money(), money, "sem cobrar de novo")
	gs2.free()
	var gs3: Node = _new_state(SAVE)
	gs3.load_profile()
	check_eq(String(gs3.profile.get("body", "")), "alubox", "bau comprado gravado de novo")
	check_eq(CabCatalog.normalize(gs3.profile.get("cab", "")), "chata", "cabine gravada de novo")
	gs3.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
