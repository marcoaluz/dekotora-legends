class_name StockClean
extends RefCounted
## T-272 etapa 2 (pedido do Marco, P5/P6/P8): todo caminhao Dekotora vem LIMPO de fabrica. Feito no jogo, sem regerar os
## .glb (como a RearDoorLamps da T-239): os .glb juntam as lampadas de um material numa malha so (as luzinhas usam os
## MESMOS materiais das luzes de verdade), entao o corte e por peca solta (LampMesh) e pela forma/lugar dela.
## Sai (decoracao que os nossos scripts do Blender acrescentaram):
##   - luzinhas: as caixinhas de 7,5 cm (12 triangulos) das fileiras do bau, da "sobrancelha" abaixo do para-brisa, da grade
##     lateral das carrocerias abertas, da armacao da graneleira e as rosa em cima dos andons (deco.py, t218_bodies.py,
##     graneleira.py, build_t240_kits.py);
##   - marcadores laterais ambar (4 x 7 x 16 cm) no trilho de baixo do bau/chassi (body.py, variants.py, t218_bodies.py);
##   - andons (painel vermelho com kanji, a moldura cromada dele, as luzinhas e os pes cromados);
##   - neon ciano embaixo (tubos `underglow_*`, material lamp_cyan).
## Fica: farois, setas da frente (lanterna ambar da quina), lanternas de tras do para-choque, refletores, as luzes que vieram
## com os modelos de cabine/chassi de terceiros (pecas com mais de 12 triangulos ou lamp_white) e TODA a estrutura
## (trilhos, torii da graneleira, molduras). As zonas `front_lamp_*` dos encaixes NAO servem de guarda: foram medidas
## por raios e englobam as pontas da sobrancelha. O mural de fabrica vira a cor da pintura no TruckNode (a malha fica:
## os adesivos se posicionam por ela) e as placas saem (TruckNode.show_plates).

## Luzinha de decoracao: caixa de LAMP = 0,075 m (deco.py), sem chanfro = 12 triangulos. Girada na casca curva da cabine
## a caixa no espaco do caminhao cresce um pouco.
const DECO_TRIS: int = 12
const DECO_MAX: float = 0.12
const DECO_MIN: float = 0.015
## Marcador lateral (body.py side_marker_*): 0,04 x 0,07 x 0,16 m com chanfro, nas laterais.
const MARKER_DIMS := Vector3(0.04, 0.07, 0.16)
const MARKER_TOL: float = 0.025
const MARKER_MIN_X: float = 0.8
## Neon de baixo: tubo comprido e baixo.
const UNDERGLOW_LEN: float = 2.0
const UNDERGLOW_MAX_Y: float = 0.8
## Andon: o que fica dentro do painel crescido (kanji, luzinhas) e a moldura cromada (painel + 5 cm, 12 cm de fundo).
const ANDON_GROW := Vector3(0.12, 0.2, 0.18)
const FRAME_GROW := Vector3(0.1, 0.1, 0.16)
const LEG_MAX: float = 0.09               # pe do andon alto: 6 x 6 cm
const LEG_TOUCH: float = 0.08
## Zonas de luz que funciona (garantia so para os marcadores laterais).
const KEEP_ZONES: Array[String] = ["headlight_", "blinker_", "rear_lamp_"]
const KEEP_GROW: float = 0.02

static var _cache: Dictionary = {}          # malha + transform + tris tirados -> ArrayMesh limpa


## Limpa `model` (malhas do caminhao, LODs inclusive; ignora pecas montadas). `data` = encaixes do modelo
## (TruckSockets.for_model). Devolve quantas pecas sairam de cada tipo no modelo cheio: {lamps, markers, andon,
## underglow} + "lod" (pecas tiradas dos LODs). Chame uma vez, depois de _attach_lods e antes do cromo/materiais de luz
## (precisa dos nomes dos materiais).
static func strip(model: Node3D, data: Dictionary) -> Dictionary:
	return _scan(model, data, true)


## Quantas pecas de decoracao de fabrica ainda sobram no modelo (testes): a mesma regra do strip, sem cortar.
static func left(model: Node3D, data: Dictionary) -> Dictionary:
	return _scan(model, data, false)


## LODs (T-218, malhas com meta "lod") tem as luzinhas simplificadas (1 a 10 triangulos): uma peca de LOD sai quando o
## centro dela esta a menos de LOD_NEAR de uma peca tirada do modelo cheio (mesmo material).
const LOD_NEAR: float = 0.07


static func _scan(model: Node3D, data: Dictionary, apply: bool) -> Dictionary:
	var counts: Dictionary = {"lamps": 0, "markers": 0, "andon": 0, "underglow": 0, "lod": 0}
	var keep: Array[AABB] = keep_zones(data)
	var full: Array[MeshInstance3D] = []
	var lods: Array[MeshInstance3D] = []
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or FrameFit._in_part(m, model):
			continue
		if m.has_meta("lod"):
			lods.append(m)
		else:
			full.append(m)
	var drop: Dictionary = {}                   # MeshInstance3D -> {superficie: PackedInt32Array de triangulos}
	# 1) andons: o painel (andon_panel) marca o lugar; sai inteiro (modelo cheio e LODs)
	var panels: Array[AABB] = []
	for m in full + lods:
		for s in m.mesh.get_surface_count():
			if _mat_name(m, s) == "andon_panel":
				for p in LampMesh.pieces(m, s, model):
					if p.box.size.length() <= 0.001:
						continue                    # triangulo degenerado que segura a superficie ja vazia
					if not m.has_meta("lod"):
						panels.append(p.box)
					_mark(drop, m, s, p.tris)
					counts["lod" if m.has_meta("lod") else "andon"] += 1
	# 2) lampadas do modelo cheio: luzinhas, marcadores, neon de baixo, kanji e luzinhas do andon
	var gone: Array = []                        # [centro, material] das pecas tiradas (para achar as dos LODs)
	for m in full:
		for s in m.mesh.get_surface_count():
			var nm: String = _mat_name(m, s)
			if not nm.begins_with("lamp_"):
				continue
			for p in LampMesh.pieces(m, s, model):
				if p.box.size.length() <= 0.001:
					continue
				var kind: String = classify(p.box, p.tris.size(), nm, panels, keep)
				if kind != "":
					_mark(drop, m, s, p.tris)
					gone.append([p.box.get_center(), nm])
					counts[kind] += 1
	# 3) lampadas dos LODs: perto de uma tirada do modelo cheio, ou dentro do andon, ou tubo de neon
	for m in lods:
		for s in m.mesh.get_surface_count():
			var nm: String = _mat_name(m, s)
			if not nm.begins_with("lamp_"):
				continue
			for p in LampMesh.pieces(m, s, model):
				if p.box.size.length() <= 0.001:
					continue
				if _near_gone(p.box.get_center(), nm, gone) or classify(p.box, -1, nm, panels, keep) != "":
					_mark(drop, m, s, p.tris)
					counts["lod"] += 1
	# 4) moldura cromada e pes dos andons
	if not panels.is_empty():
		for m in full + lods:
			for s in m.mesh.get_surface_count():
				if _mat_name(m, s) != "chrome":
					continue
				for p in LampMesh.pieces(m, s, model, _andon_reach(panels)):
					if p.box.size.length() > 0.001 and _is_andon_chrome(p.box, panels):
						_mark(drop, m, s, p.tris)
						counts["lod" if m.has_meta("lod") else "andon"] += 1
	if apply:
		for m in drop:
			var mi: MeshInstance3D = m
			var key: String = "%d|%s|%s" % [mi.mesh.get_rid().get_id(), str(PartFit.rel_xform(mi, model)), str(drop[m].size())]
			if not _cache.has(key):
				_cache[key] = LampMesh.without(mi.mesh, drop[m])
			mi.mesh = _cache[key]
	return counts


static func _near_gone(c: Vector3, mat: String, gone: Array) -> bool:
	for g in gone:
		if String(g[1]) == mat and (g[0] as Vector3).distance_to(c) < LOD_NEAR:
			return true
	return false


## Tipo de decoracao de uma peca de lampada ("" = fica). Puro (testes).
static func classify(box: AABB, tris: int, mat: String, panels: Array[AABB], keep: Array[AABB]) -> String:
	var c: Vector3 = box.get_center()
	if mat == "lamp_white":                      # farol, luz de re: nunca e decoracao
		return ""
	for pb in panels:
		if AABB(pb.position - ANDON_GROW, pb.size + 2.0 * ANDON_GROW).has_point(c):
			return "andon"
	var sz: Vector3 = box.size
	var big: float = maxf(sz.x, maxf(sz.y, sz.z))
	var small: float = minf(sz.x, minf(sz.y, sz.z))
	if mat == "lamp_cyan" and big > UNDERGLOW_LEN and c.y < UNDERGLOW_MAX_Y:
		return "underglow"
	if tris == DECO_TRIS and big <= DECO_MAX and small >= DECO_MIN:
		return "lamps"
	if mat == "lamp_amber" and absf(c.x) > MARKER_MIN_X and _sorted(sz).distance_to(MARKER_DIMS) < MARKER_TOL:
		for z in keep:                           # (marcador nunca fica numa zona de luz funcional; garantia)
			if z.has_point(c):
				return ""
		return "markers"
	return ""


## Zonas de luz funcional do caminhao (espaco do modelo), um pouco crescidas.
static func keep_zones(data: Dictionary) -> Array[AABB]:
	var out: Array[AABB] = []
	var prot: Dictionary = data.get("protected", {})
	for k in prot:
		for pre in KEEP_ZONES:
			if String(k).begins_with(pre):
				out.append(TruckSockets.aabb_of(prot[k]["box"]).grow(KEEP_GROW))
	return out


## Caixa que cobre todos os andons com a moldura e os pes (para separar so os triangulos de cromo dali).
static func _andon_reach(panels: Array[AABB]) -> AABB:
	var r: AABB = panels[0]
	for pb in panels:
		r = r.merge(pb)
	r = r.grow(0.2)
	return AABB(Vector3(r.position.x, r.position.y - 1.5, r.position.z), Vector3(r.size.x, r.size.y + 1.5, r.size.z))


static func _is_andon_chrome(b: AABB, panels: Array[AABB]) -> bool:
	for pb in panels:
		var frame: AABB = AABB(pb.position - FRAME_GROW, pb.size + 2.0 * FRAME_GROW)
		if frame.encloses(b):
			return true                          # moldura (caixa um pouco maior que o painel)
		var legs_x: bool = b.position.x >= frame.position.x and b.end.x <= frame.end.x
		var legs_z: bool = b.position.z >= frame.position.z - 0.05 and b.end.z <= frame.end.z + 0.05
		if b.size.x <= LEG_MAX and b.size.z <= LEG_MAX and legs_x and legs_z \
				and absf(b.end.y - frame.position.y) <= LEG_TOUCH:
			return true                          # pe cromado embaixo da moldura (andon alto da frente)
	return false


static func _sorted(v: Vector3) -> Vector3:
	var a: Array[float] = [v.x, v.y, v.z]
	a.sort()
	return Vector3(a[0], a[1], a[2])


static func _mat_name(m: MeshInstance3D, s: int) -> String:
	var mat: Material = m.mesh.surface_get_material(s)
	return mat.resource_name if mat != null else ""


static func _mark(drop: Dictionary, m: MeshInstance3D, s: int, tris: PackedInt32Array) -> void:
	if not drop.has(m):
		drop[m] = {}
	var d: Dictionary = drop[m]
	if not d.has(s):
		d[s] = PackedInt32Array()
	var a: PackedInt32Array = d[s]
	a.append_array(tris)
	d[s] = a
