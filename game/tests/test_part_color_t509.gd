extends TestCase
## T-509 (Marco: "mudo a cor da peca e nao muda nada"). Monta cada peca da oficina sozinha num caminhao, troca a cor /
## o LED / o neon e confere pelo material final de cada superficie (depois de DecoStyle, AccessoryGlow, ChromeMatcap e
## LightPatterns) que:
## - toda cor que a garagem oferece (PartColorRoles.offered) da um visual diferente das outras oferecidas;
## - a grade de LED/neon so aparece quando trocar a luz muda algo;
## - a tabela PartColorRoles.TABLE esta em dia com as pecas montadas (senao: rodar
##   godot --headless --path game -s res://tools_dev/audit_color_t509.gd -- --write-roles).
## Leva ~1 min (monta ~200 pecas, ~25 vezes cada). Na arvore (IN_TREE): fora dela a montagem fica muito mais lenta.

const IN_TREE := true
const CORE := preload("res://tools_dev/color_audit_t509.gd")
const TOL: float = 0.02

var _trucks: Dictionary = {}


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _truck(combo: Array) -> TruckNode:
	var key: String = "%s|%s" % combo
	if not _trucks.has(key):
		var t := TruckNode.new()
		t.body_kind = String(combo[0])
		if String(combo[1]) != "":
			t.cab_kind = String(combo[1])
		Engine.get_main_loop().root.add_child(t)    # _ready monta o modelo
		_trucks[key] = t
	return _trucks[key]


## Monta, mede e tira a peca na hora (sem esperar o fim do quadro: o executor nao roda quadros).
func _measure(t: TruckNode, d: PartDef, style: Dictionary) -> Array:
	var s: Array = CORE.mount(t, d, style)
	for n in t._acc_nodes.get(String(d.id), []):
		if is_instance_valid(n):
			if (n as Node).get_parent() != null:
				(n as Node).get_parent().remove_child(n)
			(n as Node).free()
	t._acc_nodes.clear()
	_flush(t)
	return s


## O executor nao roda quadros: o que a montagem manda apagar no fim do quadro (setas, placas, assentos) ficaria na
## arvore e cada montagem seguinte varreria mais nos. Apaga ja.
func _flush(t: TruckNode) -> void:
	for n in t.find_children("*", "", true, false):
		if is_instance_valid(n) and (n as Node).is_queued_for_deletion():
			if (n as Node).get_parent() != null:
				(n as Node).get_parent().remove_child(n)
			(n as Node).free()


func _sig(list: Array) -> String:
	var out: String = ""
	for x in list:
		out += String(x["sig"]) + ";"
	return out


## Pecas da oficina (todas as .tres, tambem as fora da loja), com o catalogo.
func _deco_parts() -> Array:
	var out: Array = []
	var files: Array = Array(DirAccess.get_files_at("res://data/parts/"))
	files.sort()
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	for f in files:
		var pid: String = String(f).trim_suffix(".remap")
		if not pid.ends_with(".tres"):
			continue
		pid = pid.trim_suffix(".tres")
		if RetiredParts.has(pid):
			continue
		var d: PartDef = _gs().part(pid)
		if d == null:
			continue
		var e: Dictionary = cat.entry(d.accessory_id)
		if DecoStyle.is_deco(e):
			out.append([d, e])
	return out


func test_every_offered_color_and_light_changes_the_part() -> void:
	var parts: Array = _deco_parts()
	check(parts.size() >= 150, "pecas da oficina encontradas (%d)" % parts.size())
	var stale: Array = []
	for pe in parts:
		var d: PartDef = pe[0]
		var e: Dictionary = pe[1]
		var t: TruckNode = null
		var base: Array = []
		for combo in CORE.MOUNTS:
			t = _truck(combo)
			base = _measure(t, d, {})
			if not base.is_empty():
				break
		if base.is_empty():
			continue                                  # (nao monta em nenhum caminhao de teste: fora desta conta)
		# tabela em dia
		var have: Dictionary = CORE.role_share(base)
		check(PartColorRoles.known(e), "%s fora da tabela de cores (rodar audit_color_t509 --write-roles)" % d.id)
		for r in ["deco_body", "deco_trim", "deco_led", "deco_neon"]:
			var now: float = float(have.get(r, 0.0))
			var old: float = float(PartColorRoles.shares(e).get(r, 0.0))
			if (now > 0.0) != (old > 0.0) or absf(now - old) > TOL:
				stale.append("%s %s %.3f x tabela %.3f" % [d.id, r, now, old])
		# cores oferecidas: todas diferentes entre si
		if PartColorRoles.paintable(e):
			var seen: Dictionary = {}
			for cd in PartColorRoles.offered(e, DecoStyle.default_color(e)):
				var sg: String = _sig(_measure(t, d, {"color": String(cd.id)}))
				check(not seen.has(sg), "%s: cor %s oferecida e igual a %s (nao muda nada)" % [d.id, cd.id, seen.get(sg, "")])
				seen[sg] = String(cd.id)
			check(seen.size() >= 2, "%s: grade de cor com %d opcao(oes)" % [d.id, seen.size()])
		# grades de luz: trocar a luz muda algo
		for role in ["led", "neon"]:
			if not PartColorRoles.has_role(e, "deco_" + role):
				continue
			var a: String = _sig(_measure(t, d, {role: "rosa"}))
			var b: String = _sig(_measure(t, d, {role: "verde"}))
			check(a != b, "%s: grade de %s nao muda nada" % [d.id, role])
	check(stale.is_empty(), "tabela de cores desatualizada (rodar audit_color_t509 --write-roles): %s" % ", ".join(stale.slice(0, 8)))
	for t in _trucks.values():
		(t as TruckNode).get_parent().remove_child(t)
		(t as TruckNode).free()
	_trucks.clear()


func test_grid_dedupes_and_hides_what_does_not_change() -> void:
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	# para-choques da Meshy com textura: nada pintavel (sem grade; decisao do Marco na T-510)
	for id in ["fb_bullbar_led", "fb_samurai_daichi", "rb_uroko_daichi"]:
		check(not PartColorRoles.paintable(cat.entry(id)), "%s sem nada pintavel" % id)
	# T-510: frisos e trilhos cromados viraram pintaveis (corpo), 13 cores de estrutura, fabrica cromo
	for id in ChromePaint.IDS:
		var e: Dictionary = cat.entry(id)
		check(PartColorRoles.paintable(e), "%s pintavel (T-510)" % id)
		check_eq(PartColorRoles.offered(e, "").size(), 13, "%s: 13 cores" % id)
		check_eq(DecoColorDef.find(DecoStyle.default_color(e)).body, "chrome", "%s: cor de fabrica com corpo cromo" % id)
	# deque/viseira com neon: as 18 cores mudam algo
	check_eq(PartColorRoles.offered(cat.entry("visor_v_chevron"), "").size(), 18, "viseira com neon: 18 cores")
	# viseira sem luz: as 4 pretas (que so mudam a luz) viram uma so
	var ids: Array = []
	for cd in PartColorRoles.offered(cat.entry("visor_chrome_louver"), ""):
		ids.append(String(cd.id))
	var blacks: int = 0
	for c in ["preto_ciano", "preto_rosa", "preto_verde", "preto_vermelho"]:
		blacks += 1 if c in ids else 0
	check_eq(blacks, 1, "viseira sem luz: uma cor preta so (%s)" % str(ids))
	# so painel (sem corpo): 5 visuais (preto, marinho, branco, dourado, cromo); a atual fica na grade
	var trim_only: Array[DecoColorDef] = PartColorRoles.offered(cat.entry("fender_chrome_ribs"), "preto_rosa")
	check_eq(trim_only.size(), 5, "para-lama so com painel: 5 cores")
	check(trim_only.any(func(cd: DecoColorDef) -> bool: return String(cd.id) == "preto_rosa"), "a cor atual (paga) fica na grade")
	# a amostra mostra a cor que aparece: painel branco na rosa_branco, nao o rosa do corpo que a peca nao tem
	var sw: Array[Color] = PartColorRoles.swatch(cat.entry("fender_chrome_ribs"), DecoColorDef.find("rosa_branco"))
	check(sw[0].is_equal_approx(AccessoryMaterials.color_of("deco_white")), "amostra do painel = branco")
	# LED escolhido a parte: a cor nao muda mais o LED, entao cores que so mudavam o LED se juntam
	var e_led: Dictionary = cat.entry("deck_led_box")
	check(PartColorRoles.offered(e_led, "", {"led": "rosa"}).size() < PartColorRoles.offered(e_led, "").size(),
			"com LED escolhido, menos cores (as que so mudavam o LED)")


func test_garage_sheet_shows_fixed_color_note() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var d: PartDef = gs.part("fb_samurai_daichi")
	gs.add_owned(d)
	var v := VBoxContainer.new()
	GarageDecoStyle.build(v, gs, d, func(_m: String) -> void: pass)
	check(v.find_child("ColorFixed_fb_samurai_daichi", true, false) != null, "para-choque da Meshy: aviso de cor fixa")
	check(v.find_child("Colors_fb_samurai_daichi", true, false) == null, "para-choque da Meshy: sem grade de cor")
	v.free()
	var d3: PartDef = gs.part("front_trim_set")
	gs.add_owned(d3)
	var v3 := VBoxContainer.new()
	GarageDecoStyle.build(v3, gs, d3, func(_m: String) -> void: pass)
	var g3: Node = v3.find_child("Colors_front_trim_set", true, false)
	check(g3 != null and g3.get_child_count() == 13, "frisos (T-510): grade com 13 cores")
	check(v3.find_child("Lights_led_front_trim_set", true, false) == null, "frisos: sem grade de LED (nao tem LED)")
	check(v3.find_child("LightMode_front_trim_set", true, false) == null, "frisos: sem modo das luzes (nao tem luz)")
	v3.free()
	var d2: PartDef = gs.part("fender_chrome_ribs")
	gs.add_owned(d2)
	var v2 := VBoxContainer.new()
	GarageDecoStyle.build(v2, gs, d2, func(_m: String) -> void: pass)
	var grid: Node = v2.find_child("Colors_fender_chrome_ribs", true, false)
	check(grid != null and grid.get_child_count() == 5, "para-lama so com painel: grade com 5 cores")
	v2.free()
	gs.new_profile()


## T-510: quem ja tinha a peca nao perde o cromo (cor antiga sai uma vez, com o preco de volta); rival antigo idem.
func test_chrome_paint_migration_keeps_the_old_look() -> void:
	var p: Dictionary = {"money": 1000, "part_style": {"front_trim_set": {"color": "preto_vermelho", "sign": 2},
			"skirt_chrome_rails": {"color": "cromo_ciano"}, "deck_lace": {"color": "rosa_branco"}}}
	check(ChromePaint.migrate(p), "perfil antigo migra")
	check(not (p["part_style"]["front_trim_set"] as Dictionary).has("color"), "frisos: cor antiga sai (volta ao cromo)")
	check_eq(int(p["part_style"]["front_trim_set"]["sign"]), 2, "o resto do estilo fica")
	check_eq(int(p["money"]), 1000 + DecoColorDef.find("preto_vermelho").price, "preco da cor antiga devolvido (fabrica nao)")
	check_eq(String(p["part_style"]["deck_lace"]["color"]), "rosa_branco", "outras pecas nao mudam")
	p["part_style"]["front_trim_set"]["color"] = "rosa_branco"     # escolhida depois da T-510
	check(not ChromePaint.migrate(p), "roda uma vez so")
	check_eq(String(p["part_style"]["front_trim_set"]["color"]), "rosa_branco", "cor nova fica")
	var gs: Node = _gs()
	gs.new_profile()
	check_eq(int(gs.profile.get(ChromePaint.KEY, 0)), 1, "perfil novo ja nasce migrado")
	var rv := RivalDef.new()
	rv.part_style = {"color": "grafite_violeta"}
	var st: Dictionary = rv.styles_for(PackedStringArray(["skirt_chrome_rails", "visor_twin_line"]))
	check(not (st["skirt_chrome_rails"] as Dictionary).has("color"), "rival antigo: trilhos continuam cromo")
	check_eq(String(st["visor_twin_line"]["color"]), "grafite_violeta", "rival antigo: as outras pecas com a cor dele")
