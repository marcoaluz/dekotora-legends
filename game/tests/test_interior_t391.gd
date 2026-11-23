extends TestCase
## T-391: seat, steering wheel, instrument cluster (digital and analogue + screen), centre console and the hanging CB
## radio as INTERIOR parts: data and slots, off the shop (economy frozen, only the rival editor shows them), fit in the
## 7 cabs without overlapping each other / the kit / the lever / the wheel, LOD on Baixa, never mounted outside, the inside
## camera is an option (never the default), the wheel turns with the steering and the dash shows speed and gear.

const IN_TREE := true
const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const IDS: Array[String] = ["int_seat_t390", "int_steer_t390", "int_cluster_digital_t390", "int_cluster_hybrid_t390",
		"int_console_t390", "int_cb_radio_t390"]
const ALL_DIGITAL: Dictionary = {"int_seat": "int_seat_t390", "int_wheel": "int_steer_t390",
		"int_cluster": "int_cluster_digital_t390", "int_console": "int_console_t390", "int_hang": "int_cb_radio_t390"}
const SHRINK_M: float = 0.015             # a vertex this deep inside another solid = overlap (contact is fine)
const OVERLAP_MAX: float = 0.01           # at most 1% of the vertices of a part inside another solid


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _truck(cab: String) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = "canter" if cab == "canter" else "base"
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	return t


func _view(cab: String, fit: Dictionary, q: int) -> Array:
	var t: TruckNode = _truck(cab)
	var v := CockpitView.new()
	v.setup(t, "", q, null, 2400.0, fit)
	return [t, v]


func test_parts_load_off_the_shop_and_only_in_the_editor() -> void:
	var gs: Node = _gs()
	PartUnlocks.leave_editor()
	var listed: Array = []
	for d in gs.all_parts():
		listed.append(String(d.id))
	var dev: bool = Settings.dev_unlock
	for id in IDS:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		check(InteriorParts.is_interior(d) and InteriorParts.has_model(id), "%s: peca de interior com modelo" % id)
		check(d.shop_hidden and String(d.unlock_flag) == InteriorParts.FLAG, "%s: fora da loja (shop_hidden + flag)" % id)
		check(InteriorParts.FLAG in PartUnlocks.EDITOR_FLAGS, "flag ligada pelo editor de rivais")
		var want_fame: int = 14 if id in ["int_seat_t390", "int_cb_radio_t390"] else 0  # T-497: banco e radio so visuais, Fama 14
		check(d.price == 0 and d.fame == want_fame and d.fame_required == 0 and d.fame_min == 0, "%s: sem preco nem ganho (Fama so visual)" % id)
		check(d.reward_of == "" and d.factory_of == "" and d.accessory_id == "", "%s: sem forma de obter, nada por fora" % id)
		check(String(d.rarity) == "comum" and not GarageCards.NEON_RARITIES.has(String(d.rarity)), "%s: raridade padrao, sem moldura" % id)
		check(not (id in listed), "%s nao aparece na loja" % id)
		check(gs.can_buy(d) != "", "%s nao se compra" % id)
		Settings.dev_unlock = true
		check(gs.can_buy(d) != "", "%s nao se compra nem no modo de teste" % id)
		Settings.dev_unlock = dev
		check(ResourceLoader.exists(InteriorParts.model_path(id, 2)) and ResourceLoader.exists(InteriorParts.model_path(id, 0)),
				"%s: modelo e LOD existem" % id)
		check(Tr.t("part." + id) != "part." + id and Tr.t("slot." + String(d.slot)) != "slot." + String(d.slot), "%s: nome em texto" % id)
	for s in InteriorParts.SLOTS:                 # T-416: banco, enfeite pendurado e cambio tem pecas da LOJA
		var shop: bool = s in [InteriorParts.SEAT, InteriorParts.HANG, InteriorParts.SHIFT]
		check((s in gs.slots()) == shop, "encaixe %s %s fora do editor" % [s, "na loja (T-416)" if shop else "escondido"])
	PartUnlocks.enter_editor()
	var in_ed: Array = []
	for d in gs.all_parts():
		in_ed.append(String(d.id))
	for id in IDS:
		check(id in in_ed, "%s aparece no editor de rivais" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s: nem no editor se compra (la ja vem possuida)" % id)
	for s in InteriorParts.SLOTS:
		check(s in gs.slots(), "encaixe %s na garagem do editor" % s)
	PartUnlocks.leave_editor()


func test_one_slot_each_two_clusters() -> void:
	var gs: Node = _gs()
	var per: Dictionary = {}
	for id in IDS:
		var s: String = String(gs.part(id).slot)
		per[s] = int(per.get(s, 0)) + 1
	check_eq(per.get("int_cluster", 0), 2, "digital e analogico+tela no mesmo encaixe")
	for s in ["int_seat", "int_wheel", "int_console", "int_hang"]:
		check_eq(per.get(s, 0), 1, "uma peca no encaixe %s" % s)
	var order: Array = gs.SLOT_ORDER
	for s in InteriorParts.SLOTS:
		check(order.find(s) > order.find("interior") and order.find(s) < order.find("visor"), "%s depois do Interior na lista" % s)
		check_eq(GarageCategories.sub_of_slot(s), "interior", "%s na subcategoria INTERIOR" % s)
		check_eq(ProfileBuilds.kind_of_slot(s), ProfileBuilds.CAB, "%s vai com a cabine" % s)
		check_eq(String(GarageStage.SLOT_FOCUS.get(s, "")), "inside", "%s abre a vista por dentro" % s)
	var inst: Dictionary = {"front_bumper": "fb_wrap_chrome", "int_seat": "int_seat_t390", "int_cluster": "int_cluster_hybrid_t390",
		"int_hang": "nao_existe"}
	check_eq(InteriorParts.fit_of(inst), {"int_seat": "int_seat_t390", "int_cluster": "int_cluster_hybrid_t390"},
			"so os encaixes de interior com modelo")


func test_never_mounted_outside() -> void:
	var gs: Node = _gs()
	var t: TruckNode = _truck("chata")
	var defs: Array[PartDef] = []
	for id in IDS:
		defs.append(gs.part(id))
	t.apply_loadout(defs, {})
	for id in IDS:
		check(t.part_nodes(id).is_empty(), "%s nao monta nada por fora do caminhao" % id)
		check(PartRules.fits(gs.part(id), "base", "chata"), "%s cabe em qualquer caminhao" % id)
	t.free()


## Vertices of a placed MeshInstance in the cab (model) space.
static func _verts(mi: MeshInstance3D, to_cab: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	for s in mi.mesh.get_surface_count():
		var v: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		for i in range(0, v.size(), 3):
			out.append(to_cab * v[i])
	return out


static func _mesh_box(m: Mesh) -> AABB:
	return m.get_aabb()


static func _module_box(kit: CockpitKit, module: String) -> AABB:
	var b := AABB()
	var first: bool = true
	for s in kit.modules.get(module, []):
		for p in (s[1] as Array)[Mesh.ARRAY_VERTEX]:
			if first:
				b = AABB(p, Vector3.ZERO)
				first = false
			else:
				b = b.expand(p)
	return b


## Fraction of `pts` inside the box `box` (local) placed at `xf`, shrunk by SHRINK_M.
static func _inside_frac(pts: PackedVector3Array, xf: Transform3D, box: AABB) -> float:
	if pts.is_empty():
		return 0.0
	var inv: Transform3D = xf.affine_inverse()
	var s: float = maxf(xf.basis.get_scale().x, 0.01)
	var sb: AABB = box.grow(-SHRINK_M / s)
	if sb.size.x <= 0.0 or sb.size.y <= 0.0 or sb.size.z <= 0.0:
		return 0.0
	var n: int = 0
	for p in pts:
		if sb.has_point(inv * p):
			n += 1
	return float(n) / float(pts.size())


func _check_cab(cab: String, fit: Dictionary, tag: String) -> void:
	var r: Array = _view(cab, fit, 2)
	var v: CockpitView = r[1]
	var lay: Dictionary = v.lay
	var parts: CockpitParts = v.parts
	var to_cab: Transform3D = Transform3D.IDENTITY          # parts / driver are children of the view (cab space)
	# solids: [name, xf, local box]
	var solids: Array = []
	var pts: Dictionary = {}
	for slot in parts.placed:
		var k: int = 0
		for mi in parts.placed[slot]:
			var nm: String = "%s#%d" % [slot, k]
			solids.append([nm, (mi as MeshInstance3D).transform, _mesh_box((mi as MeshInstance3D).mesh)])
			pts[nm] = _verts(mi, (mi as MeshInstance3D).transform)
			k += 1
	var wm: MeshInstance3D = v.driver.wheel.get_child(0) as MeshInstance3D
	check(String(wm.get_meta("part", "")) == String(fit.get("int_wheel", "")), "%s %s: volante instalado no aro" % [cab, tag])
	var wxf: Transform3D = v.driver.wheel.transform * wm.transform
	pts["wheel"] = _verts(wm, wxf)
	for e in v.placed_xf:
		solids.append(["kit:" + String(e[0]), e[1], _module_box(v.kit, String(e[0]))])
	var lb: AABB = CockpitFit.lever_box(lay)
	solids.append(["lever", Transform3D.IDENTITY, lb])
	var box: AABB = v.interior_box().grow(0.03)
	var scales: Array = []
	for nm in pts:
		var p: PackedVector3Array = pts[nm]
		var out_n: int = 0
		for q in p:
			if not box.has_point(q):
				out_n += 1
		check(float(out_n) / maxf(p.size(), 1.0) < 0.01, "%s %s: %s dentro da cabine (%d de %d fora)" % [cab, tag, nm, out_n, p.size()])
		for s in solids:
			if String(s[0]) == nm or (nm == "wheel" and String(s[0]) == "lever"):
				continue
			var f: float = _inside_frac(p, s[1], s[2])
			check(f <= OVERLAP_MAX, "%s %s: %s entra em %s (%.1f%% dos pontos)" % [cab, tag, nm, s[0], f * 100.0])
	# the parts never cross the steering wheel disc (wheel space: radius + rim, a few cm thick) nor its column
	var winv: Transform3D = v.driver.wheel.transform.affine_inverse()
	for nm in pts:
		if nm == "wheel":
			continue
		var hit: int = 0
		for q in pts[nm]:
			var l: Vector3 = winv * q
			if Vector2(l.x, l.y).length() < float(lay["wheel_r"]) + 0.02 and absf(l.z) < 0.03:
				hit += 1
		check(hit <= int(0.01 * (pts[nm] as PackedVector3Array).size()), "%s %s: %s nao corta o volante (%d pontos)" % [cab, tag, nm, hit])
	# the radio hangs behind the windshield glass; the cluster does not rise over the drawn face more than 3 cm
	if pts.has("int_hang#0"):
		var bad: int = 0
		for q in pts["int_hang#0"]:
			if q.z < CockpitShell.zf(lay, q.y) + 0.02:
				bad += 1
		check(bad == 0, "%s %s: radio atras do para-brisa (%d pontos)" % [cab, tag, bad])
	if pts.has("int_cluster#0"):
		var fr: Array = CockpitShell.face_frame(lay)
		var top: float = (fr[0] as Vector3).y + (fr[4] as Vector2).y * 0.5
		var my: float = -INF
		for q in pts["int_cluster#0"]:
			my = maxf(my, q.y)
		check(my <= top + 0.03, "%s %s: painel nao tapa a estrada (topo %.3f, desenho %.3f)" % [cab, tag, my, top])
	for slot in parts.placed:
		scales.append("%s=%.2f" % [slot, ((parts.placed[slot] as Array)[0] as MeshInstance3D).transform.basis.get_scale().x])
		check(((parts.placed[slot] as Array)[0] as MeshInstance3D).transform.basis.get_scale().x >= 0.5 or slot == "int_console",
				"%s %s: %s nao encolheu demais" % [cab, tag, slot])
	scales.append("wheel=%.2f" % wm.transform.basis.get_scale().x)
	print("T391_FIT %s %s %s tris=%d draw=%d" % [cab, tag, " ".join(scales), v.tris, v.surfaces])
	for k in ["seat", "cowl"]:
		check(not (k in v.placed), "%s %s: peca %s do kit saiu (trocada pela instalada)" % [cab, tag, k])
	(r[0] as Node).free()


func test_fit_in_the_seven_cabs_without_overlap() -> void:
	var hyb: Dictionary = ALL_DIGITAL.duplicate()
	hyb["int_cluster"] = "int_cluster_hybrid_t390"
	for cab in CABS:
		_check_cab(cab, ALL_DIGITAL, "digital")
		_check_cab(cab, hyb, "hibrido")


## The overlap rule does fail: the console moved into the passenger seat (same measure as above).
func test_overlap_rule_fails_when_it_should() -> void:
	var r: Array = _view("chata", ALL_DIGITAL, 2)
	var v: CockpitView = r[1]
	var con: MeshInstance3D = (v.parts.placed["int_console"] as Array)[0]
	var seat: MeshInstance3D = (v.parts.placed["int_seat"] as Array)[1]
	var moved: Transform3D = con.transform
	moved.origin = seat.transform.origin + Vector3(0.0, 0.2, -0.15)
	check(_inside_frac(_verts(con, moved), seat.transform, _mesh_box(seat.mesh)) > OVERLAP_MAX, "console dentro do banco reprova")
	check(_inside_frac(_verts(con, con.transform), seat.transform, _mesh_box(seat.mesh)) <= OVERLAP_MAX, "no lugar certo passa")
	(r[0] as Node).free()


func test_low_quality_uses_the_lod() -> void:
	var hi: Array = _view("chata", ALL_DIGITAL, 2)
	var lo: Array = _view("chata", ALL_DIGITAL, 0)
	var vh: CockpitView = hi[1]
	var vl: CockpitView = lo[1]
	for slot in vl.parts.placed:
		var mi: MeshInstance3D = (vl.parts.placed[slot] as Array)[0]
		check(InteriorParts.model_path(String(mi.get_meta("part")), 0).contains("/lod/"), "Baixa usa o LOD1 (%s)" % slot)
	check(vl.parts.tris * 3 < vh.parts.tris, "LOD bem mais leve (%d x %d)" % [vl.parts.tris, vh.parts.tris])
	check(vh.tris < 95000, "Alta com todas as pecas no orcamento do PC (%d)" % vh.tris)
	check(vl.tris < 42000, "Baixa com todas as pecas no orcamento do celular (%d)" % vl.tris)
	check(vl.surfaces <= 64, "chamadas de desenho na Baixa (%d)" % vl.surfaces)
	(hi[0] as Node).free()
	(lo[0] as Node).free()


func test_inside_camera_is_an_option_never_the_default() -> void:
	var fresh: Node = load("res://scripts/autoload/settings.gd").new()
	check(not bool(fresh.get("cockpit_view")), "camera de dentro desligada no padrao")
	fresh.free()
	check_eq(CockpitGlue.forced_from_args(PackedStringArray()), -1, "sem flag nada e forcado")
	var saved: bool = Settings.cockpit_view
	Settings.cockpit_view = false
	var t: TruckNode = _truck("chata")
	var g := CockpitGlue.new()
	Engine.get_main_loop().root.add_child(g)
	g.setup(t, "", 1, null, 2400.0, null, ALL_DIGITAL)
	check(not g.wanted, "a corrida comeca por fora")
	check(g.view == null or not g.view.active, "cabine invisivel por fora")
	g.toggle()
	check(g.wanted, "F/botao liga a camera de dentro")
	g.toggle()
	Settings.cockpit_view = saved
	g.free()
	t.free()


func _run(v: CockpitView, frames: int, d: Dictionary) -> void:
	for i in frames:
		v.update(1.0 / 30.0, d)


func test_wheel_turns_with_the_steering() -> void:
	for fit in [{}, {"int_wheel": "int_steer_t390"}]:
		var r: Array = _view("chata", fit, 1)
		var v: CockpitView = r[1]
		v.set_active(true)
		var base: Basis = v.driver.wheel.basis
		_run(v, 45, {"speed": 15.0, "steer": 1.0, "gear": 3})
		var right: float = (base.inverse() * v.driver.wheel.basis).get_euler().z
		_run(v, 90, {"speed": 15.0, "steer": -1.0, "gear": 3})
		var left: float = (base.inverse() * v.driver.wheel.basis).get_euler().z
		var tag: String = "volante instalado" if not fit.is_empty() else "volante padrao (wheel_t348)"
		check(absf(right) > 0.2 and absf(left) > 0.2 and signf(right) != signf(left), "%s gira com a direcao (%.2f / %.2f)" % [tag, right, left])
		check(v.driver.part_wheel == String(fit.get("int_wheel", "")), "%s: modelo certo" % tag)
		check(fit.is_empty() == v.driver.model_wheel, "%s: wheel_t348 continua o padrao" % tag)
		v.set_active(false)
		(r[0] as Node).free()


func test_dash_shows_speed_and_gear() -> void:
	for cl in ["", "int_cluster_digital_t390", "int_cluster_hybrid_t390"]:
		var fit: Dictionary = {} if cl == "" else {"int_cluster": cl}
		var r: Array = _view("jac", fit, 1)
		var v: CockpitView = r[1]
		v.set_active(true)
		var tag: String = cl if cl != "" else "mostrador de fabrica"
		_run(v, 2, {"speed": 25.0, "rpm": 1800.0, "gear": 4})
		var g: Dictionary = CockpitDisplay.shown(v.parts.readout("gear"))
		check_eq(g.get("ch"), 4, "%s: marcha 4" % tag)
		if cl != "":
			var sp: Dictionary = CockpitDisplay.shown(v.parts.readout("speed"))
			check_eq(sp.get("num"), 90, "%s: 90 km/h" % tag)
			check_near(float(sp.get("value01")), 90.0 / CockpitMotion.SPEEDO_MAX_KMH, 0.01, "%s: ponteiro/arco da velocidade" % tag)
			var rp: Dictionary = CockpitDisplay.shown(v.parts.readout("rpm"))
			check(float(rp.get("value01")) > 0.3, "%s: giro" % tag)
			check(v.parts.readout("speed").get_parent() == (v.parts.placed["int_cluster"] as Array)[0], "%s: no painel instalado" % tag)
		else:
			var ang: Vector4 = (v.look.mat("cluster") as ShaderMaterial).get_shader_parameter("ang_a")
			check_near(ang.x, CockpitMotion.needle(90.0, 0.0, CockpitMotion.SPEEDO_MAX_KMH), 0.01, "fabrica: ponteiro da velocidade")
		_run(v, 2, {"speed": 0.0, "rpm": 650.0, "gear": 1})
		check_eq(CockpitDisplay.shown(v.parts.readout("gear")).get("ch"), CockpitDisplay.GEAR_N, "%s: parado = N" % tag)
		_run(v, 2, {"speed": 3.0, "rpm": 900.0, "gear": -1})
		check_eq(CockpitDisplay.shown(v.parts.readout("gear")).get("ch"), CockpitDisplay.GEAR_R, "%s: re = r" % tag)
		v.set_active(false)
		(r[0] as Node).free()


func test_garage_inside_view() -> void:
	var t: TruckNode = _truck("flat_quad")
	var cam := Camera3D.new()
	Engine.get_main_loop().root.add_child(cam)
	var gi := GarageInterior.new()
	gi.refresh(t, ALL_DIGITAL, null, 1)
	check(gi.view != null and not gi.view.active, "cabine montada, ainda escondida")
	gi.enter(cam)
	check(gi.view.active and gi.view.visible, "por dentro: cabine visivel")
	for h in gi.view.driver.hands:
		check(not h.visible, "sem as maos na garagem")
	gi.update(0.016, cam, true)
	var ea: Array = GarageInterior.eye_and_aim(gi.view.lay)
	check(gi.view.interior_box().has_point(ea[0]), "camera dentro da cabine")
	check_near(cam.fov, GarageInterior.FOV, 0.01, "lente da vista de dentro")
	var key_before: String = gi._key
	gi.refresh(t, ALL_DIGITAL, null, 1)
	check_eq(gi._key, key_before, "mesmas pecas: nao remonta")
	var hyb: Dictionary = ALL_DIGITAL.duplicate()
	hyb["int_cluster"] = "int_cluster_hybrid_t390"
	gi.refresh(t, hyb, null, 1)
	check(gi.view.active and gi.view.parts.fit["int_cluster"] == "int_cluster_hybrid_t390", "previa de outra peca remonta por dentro")
	gi.leave(cam)
	check(not gi.view.active, "saiu: cabine escondida de novo")
	gi.free_all()
	cam.free()
	t.free()


func test_race_reads_installed_parts_and_debug_flag() -> void:
	check_eq(InteriorParts.forced_from_args(PackedStringArray(["--x"])), {}, "sem flag: nada")
	check_eq(InteriorParts.forced_from_args(PackedStringArray(["--interior-parts=all"])), ALL_DIGITAL, "--interior-parts=all")
	var h: Dictionary = InteriorParts.forced_from_args(PackedStringArray(["--interior-parts=int_cluster_hybrid_t390"]))
	check_eq(h, {"int_cluster": "int_cluster_hybrid_t390"}, "uma peca so")
	check(InteriorParts.model_path("int_seat_t390", 0).ends_with("lod/seat_t390_lod1.glb"), "LOD na Baixa")
	check(InteriorParts.model_path("int_seat_t390", 1).ends_with("meshy/seat_t390.glb"), "modelo cheio na Media")
