extends TestCase
## T-272 etapa 4a (frente; docx do Marco, imagens 4, 5 e 6): grades por familia de cabine (P15), extensoes do para-choque
## e farois auxiliares que seguem o para-choque instalado (P14: so nos que tem lugar), frisos frontais nas linhas de chapa
## medidas (exclusivos com a grade, P9) e LED opcional na haste do retrovisor (P13 a).

const IN_TREE := true
const STEMS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad", "canter"]
const LIPS: Array[String] = ["bumper_extension_lip", "lip_checker_step", "lip_neon_splitter", "lip_led_wing", "lip_gold_bar"]
const AUXES: Array[String] = ["aux_round_lamps_pair", "aux_square_pair", "aux_twin_round", "aux_led_bar", "aux_cannon"]
const TRIMS: Array[String] = ["front_trim_set", "trim_chrome_triple", "trim_led_band"]
const GRILLES: Array[String] = ["grille_bars_led", "grille_honey_sun", "grille_slats_neon", "grille_frame_chrome", "kw_grille",
	"grille_panel_louver", "grille_panel_neon", "grille_rad_chrome"]
const MIRRORS: Array[String] = ["mirror_stay_l", "mirror_stay_truss", "mirror_stay_frame", "mirror_stay_box", "mirror_stay_chain", "mirror_stay_grand"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


func _model(stem: String) -> Array:
	var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
	var m: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", String(data["body"]), String(data["cab"]))
	return [m, data]


func _bumpers(c: AccessoryCatalog) -> Array[String]:
	var out: Array[String] = []
	for e in c.data.get("accessories", []):
		if e.has("aux_room"):
			out.append(String(e["id"]))
	return out


# ---------------------------------------------------------------- grades por familia de cabine (P15)

func test_every_cab_has_a_matching_grille_and_hayate_rejects_the_old_ones() -> void:
	for cab in Array(CabCatalog.IDS) + ["canter"]:
		var n: int = 0
		for id in GRILLES:
			var d: PartDef = TruckConfig.part_def(id)
			check(not d.fit_cabs.is_empty(), "%s tem a lista de cabines" % id)
			if PartRules.fits(d, "canter" if cab == "canter" else "base", cab):
				n += 1
		check(n >= 2, "cabine %s com pelo menos 2 grades (%d)" % [cab, n])
	var honey: PartDef = TruckConfig.part_def("grille_honey_sun")
	check_eq(PartRules.reason_key(honey, "base", "flat_wide"), "reason.unfit_cab", "colmeia da T-234 nao vai na plana larga (imagem 5)")
	check(PartRules.fits(TruckConfig.part_def("grille_panel_louver"), "alubox", "flat_quad"), "grade larga na HAYATE de 4 farois")
	check(not PartRules.fits(TruckConfig.part_def("grille_rad_chrome"), "base", "jac"), "radiador so na americana")


func test_hayate_grille_covers_the_stock_panel_above_the_headlights() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_flat_wide", "base_flat_quad", "alubox_flat_wide", "pinkbox_flat_quad"]:
		var md: Array = _model(stem)
		var s: Dictionary = TruckSockets.socket(md[1], "grille")
		check_eq(String(s.get("family", "")), "panel", "%s: grade no painel de fabrica" % stem)
		check(float(s["width"]) > 1.8, "%s: grade larga (%.2f m)" % [stem, float(s["width"])])
		for id in ["grille_panel_louver", "grille_panel_neon"]:
			var p: Array[String] = PartFit.check_part(md[0], md[1], c, id)
			check(p.is_empty(), "%s em %s: %s" % [id, stem, "; ".join(p)])
		(md[0] as Node3D).free()
	var am: Array = _model("base_americana")
	check(PartFit.check_part(am[0], am[1], c, "grille_rad_chrome").is_empty(), "radiador cabe na americana")
	(am[0] as Node3D).free()


# ---------------------------------------------------------------- extensao do para-choque (imagem 4)

func test_lips_fit_the_stock_bumper_of_every_truck() -> void:
	var c := AccessoryCatalog.get_instance()
	var n: int = 0
	for m in preload("res://tests/test_part_fit.gd").models():
		if m["body"] == "carreta":
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		for id in LIPS:
			var p: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(p.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(p)])
			n += 1
		model.free()
	check(n >= 55 * 5, "%d combinacoes conferidas" % n)


func test_lips_and_aux_follow_the_installed_bumper() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in STEMS:
		for b in _bumpers(c):
			var md: Array = _model(stem)
			c.attach(md[0], b, "R")
			var face: Dictionary = BumperFace.of_model(md[0], md[1])
			check(not face.is_empty(), "%s/%s: frente do para-choque medida" % [stem, b])
			for id in ["bumper_extension_lip", "lip_checker_step"]:
				var p: Array[String] = PartFit.check_part(md[0], md[1], c, id)
				check(p.is_empty(), "%s com %s em %s: %s" % [id, b, stem, "; ".join(p)])
			if PartRules.cab_of(String(md[1]["body"]), String(md[1]["cab"])) in (c.entry(b).get("aux_room", []) as Array):
				for id in AUXES:
					var q: Array[String] = PartFit.check_part(md[0], md[1], c, id)
					check(q.is_empty(), "%s com %s em %s: %s" % [id, b, stem, "; ".join(q)])
			(md[0] as Node3D).free()


# ---------------------------------------------------------------- farois auxiliares (imagem 6, P14)

func test_aux_only_where_the_bumper_has_room() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in ["fb_wrap_lamps", "fb_wrap_tower", "fb_wrap_deck4", "fb_wrap_deck_wide", "fb_fan_amber", "fb_box_amber"]:
		check((c.entry(id).get("aux_room", [0]) as Array).is_empty(), "%s ja tem luzes: sem farol auxiliar" % id)
	for id in ["fb_smooth_chrome", "fb_wrap_chrome"]:
		check((c.entry(id).get("aux_room", []) as Array).size() == 7, "%s tem lugar nas 7 cabines" % id)
	check("chata" in (c.entry("fb_standard_chrome").get("aux_room", []) as Array), "o simples de fabrica tem lugar na chata")
	var aux: PartDef = TruckConfig.part_def("aux_round_lamps_pair")
	check_eq(PartRules.reason_key(aux, "base", "flat_wide", {}), "reason.unfit_bumper", "plana larga de fabrica: os farois de neblina dela ocupam o lugar")
	check_eq(PartRules.reason_key(aux, "base", "flat_wide", {"front_bumper": "fb_smooth_chrome"}), "", "com o cromado liso cabe")
	check_eq(PartRules.reason_key(aux, "base", "chata", {"front_bumper": "fb_wrap_lamps"}), "reason.unfit_bumper", "nao cabe no de paineis de luz")
	# na pratica: comprar, trocar o para-choque (sai, continua comprado), recusa no servidor (mesmo codigo)
	var gs: Node = _gs()
	gs.profile["cab"] = "chata"
	check(gs.buy(aux) and gs.install("aux_round_lamps_pair"), "farois no para-choque simples")
	var wl: PartDef = gs.part("fb_wrap_lamps")
	check(gs.buy(wl) and gs.install("fb_wrap_lamps"), "instala o de paineis de luz")
	check_eq(gs.installed_id("aux_lights"), "", "os farois sairam da montagem")
	check(gs.owns("aux_round_lamps_pair"), "e continuam comprados")
	check(gs.can_install("aux_round_lamps_pair") != "", "nao reinstala sem lugar")
	check(not gs.apply_action("install", "aux_round_lamps_pair"), "servidor recusa (apply_action)")
	gs.uninstall("front_bumper")
	check(gs.install("aux_round_lamps_pair"), "sem para-choque comprado: o de fabrica da chata tem lugar")
	gs.new_profile()


func test_aux_does_not_mount_on_a_bumper_without_room() -> void:
	var c := AccessoryCatalog.get_instance()
	var md: Array = _model("base_flat_wide")
	var n: Node3D = c.attach(md[0], "aux_round_lamps_pair")
	check(n != null and not bool(n.get_meta("front_ok", true)) and not n.visible, "sem lugar: nao monta (nada flutuando)")
	(md[0] as Node3D).free()


# ---------------------------------------------------------------- frisos frontais (P9)

func test_trims_fit_on_the_measured_lines() -> void:
	var c := AccessoryCatalog.get_instance()
	var n: int = 0
	for m in preload("res://tests/test_part_fit.gd").models():
		if m["body"] == "carreta":
			continue
		var s: Dictionary = TruckSockets.socket(m["data"], "front_trim")
		if m["cab"] == "americana":
			check(s.is_empty(), "%s: capo sem chapa reta de frente (sem frisos)" % m["stem"])
			check_eq(PartRules.reason_key(TruckConfig.part_def("front_trim_set"), m["body"], "americana"), "reason.unfit_trim", "motivo dos frisos na americana")
			continue
		check(not (s.get("lines", []) as Array).is_empty(), "%s: linhas dos frisos medidas" % m["stem"])
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		for id in TRIMS:
			var p: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(p.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(p)])
			n += 1
		model.free()
	check(n >= 46 * 3, "%d combinacoes de frisos" % n)


func test_new_trims_and_grilles_stay_exclusive() -> void:
	var gs: Node = _gs()
	gs.profile["cab"] = "flat_wide"
	for id in ["grille_panel_neon", "trim_led_band"]:
		check(gs.buy(gs.part(id)), "compra " + id)
	check(gs.install("grille_panel_neon"), "grade larga")
	check(gs.install("trim_led_band") and gs.installed_id("grille") == "", "friso tira a grade")
	check(gs.install("grille_panel_neon") and gs.installed_id("front_trim") == "", "grade tira o friso")
	gs.new_profile()


# ---------------------------------------------------------------- LED do retrovisor (P13 a)

func test_mirror_led_option_paid_once_and_shown() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.get_instance()
	for id in MIRRORS:
		check(MirrorLed.has_option(c.entry(id)), "%s tem opcao de LED" % id)
		check(ResourceLoader.exists(String(c.entry(id)["led_option"]["model"])), "%s: .glb do LED" % id)
	var d: PartDef = gs.part("mirror_stay_frame")
	check(gs.buy(d), "compra a haste")
	var money: int = gs.money()
	var price: int = gs.ledopt_price("mirror_stay_frame")
	check(price > 0, "LED tem preco (%d)" % price)
	check(gs.set_part_ledopt("mirror_stay_frame", true), "liga o LED")
	check_eq(gs.money(), money - price, "pagou uma vez")
	check(gs.set_part_ledopt("mirror_stay_frame", false) and gs.set_part_ledopt("mirror_stay_frame", true), "desliga e liga")
	check_eq(gs.money(), money - price, "religar e de graca")
	check(gs.apply_action("set_part_ledopt", "mirror_stay_frame:0"), "acao do servidor")
	check(not gs.apply_action("set_part_ledopt", "visor_basic:1"), "so haste de retrovisor")
	gs.new_profile()
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = "jac"
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = [TruckConfig.part_def("mirror_stay_frame")]
	t.apply_loadout(defs, {"mirror_stay_frame": {"ledopt": 1}})
	var n: Node = t.model.find_child("acc_mirror_stay_frame_R", true, false)
	check(n != null and n.get_node_or_null(MirrorLed.NODE_NAME) != null, "LED montado na haste da direita")
	var nl: Node = t.model.find_child("acc_mirror_stay_frame_L", true, false)
	check(nl != null and nl.get_node_or_null(MirrorLed.NODE_NAME) != null, "e na da esquerda")
	t.apply_loadout(defs, {"mirror_stay_frame": {"ledopt": 0}})
	n = t.model.find_child("acc_mirror_stay_frame_R", true, false)
	check(n != null and n.get_node_or_null(MirrorLed.NODE_NAME) == null, "desligado: sem LED (desenho aprovado igual)")
	t.queue_free()


# ---------------------------------------------------------------- dano, luzes e LOD

func test_broken_front_parts_stay_and_go_dark() -> void:
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = "chata"
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ["fb_smooth_chrome", "lip_led_wing", "aux_cannon", "trim_led_band"]:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, {})
	for id in ["lip_led_wing", "aux_cannon", "trim_led_band"]:
		var node: Node3D = t.model.find_child("acc_%s_R" % id, true, false) as Node3D
		check(node != null and node.visible and bool(node.get_meta("front_ok", false)), "%s montada" % id)
		if node == null:
			continue
		var fade: bool = true
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			fade = fade and (mi as MeshInstance3D).visibility_range_end > 0.0
		check(fade, "%s some de longe (LOD)" % id)
		t.set_part_state(id, "broken")
		check(node.visible, "%s quebrada continua no lugar (sem buraco)" % id)
	t.queue_free()
