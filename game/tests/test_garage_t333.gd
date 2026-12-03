extends TestCase
## T-333: garagem refeita com o kit de UI da T-328 (docs/DIRECAO_UI.md). Confere o que o olho nao pode deixar
## passar: so as 3 fontes do kit e nenhum caractere sem desenho nelas (as fontes nao tem reserva), as placas de aco
## e o vidro do kit, teclas com a lampada na escolhida, UM neon por tela (a acao principal), etiqueta de papel com
## o preco e o carimbo INSTALADA ao comprar, nomes longos e ingles sem alargar os paineis, "Reduzir efeitos".

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _settle(n: Node) -> void:
	for pass_i in 3:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _open(money: int = 2000000, fame: int = 9999) -> Node:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = money
	gs.profile["fame"] = fame
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	_settle(scene)
	return scene


## Every screen state worth checking: each tab and subcategory, a part sheet in preview, the slot list, presets.
func _visit(scene: Node, each: Callable) -> void:
	for t in GarageCategories.TABS:
		scene.set_tab(String(t[0]))
		for s in GarageCategories.SUBS[String(t[0])]:
			scene._set_sub(String(s[0]), false)
			_settle(scene)
			each.call("%s>%s" % [t[0], s[0]])
	scene.set_tab("parts")
	scene._set_sub("side", false)
	scene._slot_list = true
	scene._refresh()
	_settle(scene)
	each.call("lista de encaixes")
	scene.preview_part("fb_wrap_lamps")
	_settle(scene)
	each.call("previa")


func _kit_font_paths() -> Dictionary:
	var out: Dictionary = {}
	for f in [KitPalette.display(), KitPalette.display(true), KitPalette.text(), KitPalette.text(true), KitPalette.mono()]:
		out[f.resource_path] = true
		if f is FontVariation and (f as FontVariation).base_font != null:
			out[(f as FontVariation).base_font.resource_path] = true
	return out


func _font_ok(f: Font, kit: Dictionary) -> bool:
	if f == null:
		return false
	if kit.has(f.resource_path):
		return true
	return f is FontVariation and (f as FontVariation).base_font != null and kit.has((f as FontVariation).base_font.resource_path)


func _texts_of(root: Node) -> Array:
	var out: Array = []
	for n in root.find_children("*", "Label", true, false):
		if (n as Label).is_visible_in_tree() and (n as Label).text.strip_edges() != "":
			out.append([n, (n as Label).text])
	for n in root.find_children("*", "Button", true, false):
		if (n as Button).is_visible_in_tree() and (n as Button).text.strip_edges() != "":
			out.append([n, (n as Button).text])
	return out


func test_only_kit_fonts_and_every_glyph_exists() -> void:
	var scene: Node = _open()
	var kit: Dictionary = _kit_font_paths()
	var bad_font: PackedStringArray = []
	var missing: Dictionary = {}
	var seen: Array = [0]
	var ui: Control = scene._ui["root"]
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		_visit(scene, func(where: String) -> void:
			for it in _texts_of(ui):
				var c: Control = it[0]
				var f: Font = c.get_theme_font("font")
				if not _font_ok(f, kit):
					bad_font.append("%s: %s (%s)" % [where, String(it[1]).left(24), f.resource_path if f != null else "?"])
					continue
				var txt: String = String(it[1])
				seen[0] += 1
				for i in txt.length():
					var code: int = txt.unicode_at(i)
					if code > 32 and not f.has_char(code):
						missing["%s '%s' em \"%s\"" % [where, txt.substr(i, 1), txt.left(30)]] = true)
	Settings.language = "pt-BR"
	check(int(seen[0]) > 400, "textos conferidos nas 2 linguas (%d)" % int(seen[0]))
	check(bad_font.is_empty(), "so as 3 fontes do kit na garagem: %s" % ", ".join(bad_font.slice(0, 6)))
	check(missing.is_empty(), "nenhum caractere sem desenho (fonte sem reserva): %s" % ", ".join(PackedStringArray(missing.keys()).slice(0, 8)))
	scene.free()


func test_plates_glass_keys_and_lamps() -> void:
	var eco: EconomyFlags = EconomyFlags.current().duplicate() as EconomyFlags
	eco.progressao_desempenho = false               # T-600: a aba MECANICA de cartoes (com a Oficina ela vira OFICINA)
	EconomyFlags.use_for_tests(eco)
	var scene: Node = _open()
	for k in ["left_panel", "right_panel"]:
		var sb: StyleBox = (scene._ui[k] as Control).get_theme_stylebox("panel")
		check(sb is KitStyle and (sb as KitStyle).kind == KitStyle.Kind.PLATE, "%s = placa de aco rebitada" % k)
	scene.set_tab("mech")
	_settle(scene)
	var tab: Button = (scene._ui["tabs"] as Node).get_node("Tab_mech") as Button
	var other: Button = (scene._ui["tabs"] as Node).get_node("Tab_model") as Button
	var on_box: GarageKitStyle = tab.get_theme_stylebox("normal") as GarageKitStyle
	var off_box: GarageKitStyle = other.get_theme_stylebox("normal") as GarageKitStyle
	check(on_box != null and on_box.kind == KitStyle.Kind.KEYCAP, "aba = tecla de painel")
	check(on_box.pressed and on_box.led_on and not off_box.pressed and not off_box.led_on, "aba escolhida afundada com a lampada acesa (as outras nao)")
	check(tab.get_theme_color("font_color") == KitPalette.GOLD, "letras douradas na aba escolhida")
	var crest: KamonIcon = tab.get_node_or_null("Kamon") as KamonIcon
	check(crest != null and crest.kamon == "gauge", "aba com o brasao do jogo (velocimetro = mecanica)")
	check(tab.get_combined_minimum_size().y <= 50.0, "aba baixa (cabe na coluna): %.0f" % tab.get_combined_minimum_size().y)
	var card: PanelContainer = scene._left.find_child("Card_*", true, false) as PanelContainer
	check(card != null and card.get_theme_stylebox("panel") is GarageKitStyle, "cartao de vidro do kit")
	var view: Button = (scene._ui["views"] as Dictionary)[scene.stage.view] as Button
	check((view.get_theme_stylebox("normal") as GarageKitStyle).led_on, "vista atual da camera com a lampada acesa")
	check(scene._ui["day"] is MetalSwitch, "noite = interruptor de metal")
	scene.free()
	EconomyFlags.use_for_tests(null)


func test_one_neon_per_screen_and_the_price_tag() -> void:
	var scene: Node = _open(300000, 9999)
	var gs: Node = _gs()
	scene.set_tab("parts")
	scene._pick_slot("front_bumper", true)
	var d: PartDef = null
	for x in gs.parts_for_slot("front_bumper"):
		if not gs.owns(String(x.id)) and x.price > 0 and x.price < 300000 and gs.part_fits_truck(x):
			d = x
			break
	check(d != null, "peca compravel")
	if d == null:
		scene.free()
		return
	var id: String = String(d.id)
	scene._select(id)
	var neons: Array = (scene._ui["root"] as Node).find_children("*", "NeonButton", true, false)
	check_eq(neons.size(), 1, "um neon aceso por tela (a acao principal)")
	check(scene._right.find_child("Primary", true, false) is NeonButton, "o botao principal da ficha e o neon")
	var tag: PaperSlip = scene._right.find_child("PriceTag", true, false) as PaperSlip
	check(tag != null and tag.style is GarageKitStyle and (tag.style as GarageKitStyle).clip, "etiqueta de papel presa pelo clipe")
	var price: Label = tag.find_child("Price", true, false) as Label if tag != null else null
	check(price != null and price.text == Tr.yen(d.price), "preco em numero de painel na etiqueta")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check(gs.installed_id("front_bumper") == id, "comprou e instalou (logica igual)")
	var stamp: Hanko = scene._right.find_child("Stamp", true, false) as Hanko
	check(stamp != null and stamp.text() == Tr.t("garage.installed").to_upper(), "carimbo INSTALADA na etiqueta")
	scene.free()


func test_disabled_neon_is_a_dead_tube() -> void:
	var scene: Node = _open(0, 0)
	scene.set_tab("parts")
	scene._pick_slot("front_bumper", true)
	scene._select("fb_wrap_deck_wide")
	var b: NeonButton = scene._right.find_child("Primary", true, false) as NeonButton
	check(b != null and b.disabled, "sem saldo/Fama: neon desligado")
	GarageKeys._light(b, "teste")
	check(b.power < 0.01, "tubo apagado (sem brilho) quando nao pode comprar")
	check(scene._right.find_child("Reason", true, false) is Label, "o motivo continua escrito")
	scene.free()


func test_long_names_and_english_do_not_widen_the_panels() -> void:
	var scene: Node = _open()
	var gs: Node = _gs()
	for pid in GarageDebug.DEMO_PARTS:                  # caminhao cheio (visto verde nos encaixes = menos largura)
		var pd: PartDef = gs.part(pid)
		if pd != null and gs.buy(pd):
			gs.install(pid)
	var longest: PartDef = null
	for d in gs.all_parts():
		if longest == null or Tr.t("part." + String(d.id)).length() > Tr.t("part." + String(longest.id)).length():
			longest = d
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		var states: Array = [["previa do nome mais longo", func() -> void:
				scene.set_tab("parts")
				scene.preview_part(String(longest.id))],
			["modelo", func() -> void: scene.set_tab("model")],
			["buzina", func() -> void:
				scene.set_tab("mech")
				scene._set_sub("horn", false)],
			["lista de encaixes", func() -> void:
				scene.set_tab("parts")
				scene._set_sub("side", false)
				scene._slot_list = true
				scene._refresh()]]
		for st in states:
			(st[1] as Callable).call()
			_settle(scene)
			var mid: float = (scene._ui["mid"] as Control).size.x
			var lw: float = (scene._ui["left_panel"] as Control).size.x / mid
			var rw: float = (scene._ui["right_panel"] as Control).size.x / mid
			check(absf(lw - 0.27) < 0.04 and absf(rw - 0.24) < 0.04, "%s %s: paineis na proporcao (%.2f / %.2f)" % [lang, st[0], lw, rw])
			var vp: Rect2 = scene.get_viewport().get_visible_rect()
			var bottom: Control = (scene._ui["back"] as Control).get_parent()
			check(vp.grow(1.0).encloses(bottom.get_global_rect()), "%s %s: barra de baixo dentro da tela" % [lang, st[0]])
			var col: Control = (scene._ui["mid"] as Control).get_parent()       # nada empurra a tela para baixo de 540
			check(col.get_combined_minimum_size().y + 16.0 <= 540.0, "%s %s: altura minima %.0f cabe em 540" % [lang, st[0], col.get_combined_minimum_size().y + 16.0])
	Settings.language = "pt-BR"
	scene.free()


func test_reduced_effects_skip_glow_and_pulse() -> void:
	var was: bool = bool(Settings.fx_ui_reduce)
	Settings.fx_ui_reduce = true
	var scene: Node = _open()
	var c: Control = scene._ui["right_panel"]
	GarageStyle.pulse(c, 0.6, 0.3)
	check(c.modulate == Color.WHITE, "Reduzir efeitos: sem o brilho rapido na escolha/compra")
	check(NeonButton.flicker(0.25, true) == 0.25, "neon so acende em rampa (sem piscar)")
	Settings.fx_ui_reduce = was
	scene.free()


func test_rival_editor_garage_title_and_bar() -> void:
	var scene: Node = _open()
	var title: Label = scene._ui.get("title") as Label
	check(title is GoldText and title.text == Tr.t("garage.title"), "titulo GARAGEM em ouro (a garagem do editor troca este texto)")
	check((scene._ui["chips"] as Node).get_node_or_null("Chip_money") != null, "placa do dinheiro (madeira laqueada)")
	var v: Label = (scene._ui["chips"] as Node).get_node("Chip_money").find_child("Value", true, false) as Label
	check(v != null and v.text == Tr.yen(_gs().money()), "dinheiro em numero de painel")
	scene.free()
