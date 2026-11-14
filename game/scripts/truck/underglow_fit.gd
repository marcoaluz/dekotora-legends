class_name UnderglowFit
extends RefCounted
## T-291 (auditoria T-272 etapa 6, imagem 3 do Marco: "quando tiver a opcao de colocar [neon de chao]... nao ficar sobre
## pneu"; 4 modelos aprovados na folha da T-288): neon de chao ENTRE AS RODAS, feito no jogo em cada caminhao a partir da
## medida que ja existe do baixo da lateral (encaixe `side_skirts_r/l`, blender/scripts/lib/truck_measure.py):
##  - `runs` = trechos livres da frente da carga ate a traseira (tanque, bateria, degraus de fabrica e postes da lona ja
##    ficam de fora), cortados aqui pelo pneu de CADA roda daquele lado (zona protegida `wheel_*` com `round`: cilindro do
##    pneu + 3 cm) medido NA ALTURA da peca, mais TYRE_GAP (algumas cargas tem um trecho so que passa atras dos pneus);
##  - a peca fica INSET para dentro da face de fora da saia (embaixo da lataria, atras de uma saia comprada) e LIFT acima
##    do fundo dela, com o topo sempre AXLE_GAP abaixo do centro da roda (para-lamas de fabrica e comprados ficam acima
##    do eixo: nunca se cruzam);
##  - mancha de luz no asfalto (material glow_*: AccessoryGlow, a cor vem da 1a lampada da peca).
## T-386 (decisao 2 do Marco: "subir ate o chassi"): a linha sobe ate RENTE ao fundo da carroceria/chassi que esta em
## cima dela (TOP_GAP abaixo do `ceil` medido por caminhao na tabela TABLE: a altura que cobre a maior parte da linha);
## o que fica mais baixo que isso na linha (para-lama de fabrica, tanque, travessa) sai pelos bloqueios medidos nessa
## altura. Cada desenho sobe ate o topo dele encostar (KIND_TOP), entao o tubo/LED continua por baixo do canal (o "fio de
## luz" visto de baixo e a mancha no asfalto ficam). Sem `ceil` na tabela: a linha de antes (LIFT/AXLE_GAP).
## Desenho no catalogo (`underglow.kind`): tube (neon continuo num canal), dash (tracejado), twin (2 linhas) ou led
## (trilho cromado com LEDs). Cor da estrutura e da luz pela garagem (DecoStyle: deco_body, deco_neon, deco_led).
## O que estiver na linha (suporte do tanque, para-barro de fabrica...) sai pela tabela TABLE (medida por
## UnderglowCheck). Conferencia: UnderglowCheck.problems. Estas pecas NAO substituem a underglow_neon_dx (Marco).

const FIT := "underglow"
const INSET: float = 0.20            # m para dentro da face de fora da saia (proposta T-288 aprovada)
## T-386: subida ate o fundo, a linha vai mais 8 cm para dentro: na altura nova as saias classicas (skirt_chrome,
## skirt_light_bar, side_bumper_dx, ponto fixo) chegam ate 1,08 m do centro e o LED sai 6,5 cm da linha.
const INSET_LIFTED: float = 0.28
const LIFT: float = 0.12             # m acima do fundo da saia (floor_y)
const AXLE_GAP: float = 0.05         # m: topo da peca abaixo do centro da roda mais baixa daquele lado
const TYRE_GAP: float = 0.04         # m alem do cilindro do pneu (+3 cm da zona) na altura da peca
const END_GAP: float = 0.10          # m livres nas pontas que NAO sao de roda (tanque, bateria, fim da carga)
const MIN_RUN: float = 0.30          # trecho menor que isto fica sem neon
const Y_LO: float = -0.05            # extensao vertical da peca em volta da linha do neon (todos os modelos)
const Y_HI: float = 0.09
const FLOOR_MIN: float = 0.15        # m: nada da peca (fora a mancha no chao) abaixo disto
const FADE_M: float = 120.0
const GLOW_W: float = 1.3            # m: largura da mancha de luz no asfalto (para fora)
const GLOW_OUT: float = 0.25         # m: centro da mancha para fora da linha do neon
const GLOW_END: float = 0.25         # m alem de cada ponta do trecho
const GLOW_Y: float = 0.012
## T-399: "uroko" (escamas de ouro, Daichi) e "deco" (risca de giz cromada, Renji): pecas exclusivas dos chefes.
const KINDS: Array[String] = ["tube", "dash", "twin", "led", "uroko", "deco"]
## Topo de cada desenho acima da linha (segment): sobe (Y_HI - topo) para o topo de todos ficar em y + Y_HI.
const KIND_TOP: Dictionary = {"tube": 0.06, "dash": 0.051, "twin": 0.085, "led": 0.045, "uroko": 0.06, "deco": 0.05}
const TOP_GAP: float = 0.003         # m: topo da peca abaixo do fundo medido (`ceil`) - encosta sem entrar
const NO_LIFT: float = -1.0          # layout(..., ceil_y = NO_LIFT): a linha de antes (para medir)
## Medida do que esta na linha do neon em cada caminhao (tools_dev/measure_underglow_t291.gd; o teste acusa se esquecer).
const TABLE := "res://assets/vehicles/dekotora/truck/underglow_fit.json"
const GLOW_MAT := "glow_floor_ug"
const GLOW_SUFFIX := "_floor"             # no da mancha: "<id>_floor_glow_floor_ug"


## A malha e a mancha de luz no chao (nao conta como peca solida nas conferencias)?
static func is_floor_glow(mi: Node) -> bool:
	return String(mi.name).ends_with(GLOW_SUFFIX + "_" + GLOW_MAT)


static var _table: Dictionary = {}


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) == FIT


static func socket_name(entry: Dictionary, side: String) -> String:
	if side == "L" and entry.has("socket_left"):
		return String(entry["socket_left"])
	return String(entry.get("socket", "side_skirts_r"))


## Linha do neon de um lado: {x, y, spans: [Vector2(z0, z1)], lifted} no espaco do modelo (vazio se o caminhao nao tem
## o encaixe). Contas puras sobre os encaixes medidos (servidor/PartRules tambem usam).
## `blocked` = tira tambem o que a medida achou na linha (tabela TABLE; UnderglowCheck.measure usa false para medir).
## `ceil_y` = fundo do que esta em cima (NAN: o da tabela; NO_LIFT: a linha de antes, sem subir).
static func layout(data: Dictionary, side: String, blocked: bool = true, ceil_y: float = NAN) -> Dictionary:
	var s: Dictionary = TruckSockets.socket(data, "side_skirts_" + side.to_lower())
	if s.is_empty() or not s.has("anchor"):
		return {}
	var sx: float = -1.0 if side.to_upper() == "L" else 1.0
	var tyres: Array = wheels(data, sx)
	var y: float = base_y(s, tyres)
	var top: float = ceil_of(String(data.get("model", ""))) if is_nan(ceil_y) else ceil_y
	var lifted: bool = top > 0.0 and top - TOP_GAP - Y_HI > y
	if lifted:
		y = top - TOP_GAP - Y_HI
	var x: float = line_x(s, sx, lifted)
	var holes: Array = []
	for w in tyres:
		var hw: float = tyre_half(w, y + Y_LO, y + Y_HI, TYRE_GAP)
		if hw > 0.0:
			holes.append(Vector2(float(w[0]) - hw, float(w[0]) + hw))
	if blocked:
		for b in blocks(String(data.get("model", "")), side):
			holes.append(Vector2(float(b[0]), float(b[1])))
	var spans: Array = []
	for r in s.get("runs", []):
		var z0: float = minf(float(r[0]), float(r[1]))
		var z1: float = maxf(float(r[0]), float(r[1]))
		spans.append_array(cut(z0 + END_GAP, z1 - END_GAP, holes))
	return {"x": x, "y": y, "sx": sx, "spans": spans, "lifted": lifted}


## x da linha do neon (encaixe da saia `s`, lado `sx`): INSET para dentro da face de fora; INSET_LIFTED se subiu.
static func line_x(s: Dictionary, sx: float, lifted: bool) -> float:
	var a: Array = s["anchor"]
	return float(a[0]) - sx * (float(s.get("depth", 0.06)) + (INSET_LIFTED if lifted else INSET))


## Altura da linha antes da T-386 (LIFT acima do fundo da saia, topo AXLE_GAP abaixo do eixo mais baixo).
static func base_y(s: Dictionary, tyres: Array) -> float:
	var y: float = float(s.get("floor_y", 0.22)) + LIFT
	for w in tyres:
		y = minf(y, float(w[1]) - AXLE_GAP - Y_HI)
	return y


## Fundo medido do que esta em cima da linha no modelo `stem` (tabela TABLE, "ceil"); NAN se nao tem.
static func ceil_of(stem: String) -> float:
	_load()
	var m: Dictionary = (_table.get("models", {}) as Dictionary).get(stem, {})
	return float(m["ceil"]) if m.has("ceil") else NAN


## Quanto o desenho `kind` sobe acima da linha para o topo dele ficar em y + Y_HI (so com a linha subida).
static func kind_raise(kind: String) -> float:
	return Y_HI - float(KIND_TOP.get(kind, Y_HI))


## Trechos de z bloqueados no lado `side` do modelo `stem` (tabela medida; vazio = nada no caminho).
static func blocks(stem: String, side: String) -> Array:
	_load()
	return ((_table.get("models", {}) as Dictionary).get(stem, {}) as Dictionary).get(side.to_lower(), [])


static func _load() -> void:
	if _table.is_empty() and FileAccess.file_exists(TABLE):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
		_table = parsed if parsed is Dictionary else {"models": {}}


## Parametros da linha do neon gravados com a tabela (mudou algum: medir de novo).
static func params() -> Dictionary:
	return {"inset": INSET, "inset_lifted": INSET_LIFTED, "lift": LIFT, "axle_gap": AXLE_GAP, "y_lo": Y_LO, "y_hi": Y_HI,
		"slab_x": UnderglowCheck.SLAB_X, "slab_y": UnderglowCheck.SLAB_Y, "gap": UnderglowCheck.BLOCK_GAP,
		"top_gap": TOP_GAP, "slab_top": UnderglowCheck.SLAB_TOP, "ceil_bin": UnderglowCheck.CEIL_BIN,
		"band_y": [UnderglowCheck.BAND_Y.x, UnderglowCheck.BAND_Y.y]}


## Recarrega a tabela (depois de medir de novo).
static func reload_table() -> void:
	_table = {}


## Rodas do lado `sx` (+1 direita, -1 esquerda): [zc, yc, raio do cilindro da zona protegida].
static func wheels(data: Dictionary, sx: float) -> Array:
	var out: Array = []
	var prot: Dictionary = data.get("protected", {})
	for k in prot:
		var zv: Dictionary = prot[k]
		var rd: Array = zv.get("round", [])
		if not String(k).begins_with("wheel_") or rd.size() != 3:
			continue
		if signf(TruckSockets.aabb_of(zv["box"]).get_center().x) != sx:
			continue
		out.append([float(rd[0]), float(rd[1]), float(rd[2])])
	return out


## Meia largura (em z) que o pneu `w` [zc, yc, r] ocupa entre as alturas y0 e y1, mais `gap` (0 = nao alcanca).
static func tyre_half(w: Array, y0: float, y1: float, gap: float) -> float:
	var r: float = float(w[2]) + gap
	var dy: float = clampf(float(w[1]), y0, y1) - float(w[1])
	if absf(dy) >= r:
		return 0.0
	return sqrt(r * r - dy * dy)


## [z0, z1] menos os buracos (Vector2); so os pedacos de pelo menos MIN_RUN.
static func cut(z0: float, z1: float, holes: Array) -> Array:
	var pieces: Array = [Vector2(z0, z1)] if z1 > z0 else []
	for h in holes:
		var hv: Vector2 = h
		var nxt: Array = []
		for pc in pieces:
			var p: Vector2 = pc
			if hv.y <= p.x or hv.x >= p.y:
				nxt.append(p)
				continue
			if hv.x > p.x:
				nxt.append(Vector2(p.x, hv.x))
			if hv.y < p.y:
				nxt.append(Vector2(hv.y, p.y))
		pieces = nxt
	return pieces.filter(func(p: Vector2) -> bool: return p.y - p.x >= MIN_RUN)


## Cabe neste caminhao? (algum trecho em algum lado)
static func has_room(data: Dictionary) -> bool:
	for side in ["R", "L"]:
		if not (layout(data, side).get("spans", []) as Array).is_empty():
			return true
	return false


## Monta o neon deste lado no `node` (filho do SOCKET_side_skirts_*). Devolve false se nao coube nenhum trecho.
static func apply(node: Node3D, data: Dictionary, entry: Dictionary, side: String) -> bool:
	var src: Dictionary = FrontFit._take(node)
	node.scale = Vector3.ONE                       # (o lado esquerdo vem medido do lado dele: sem espelho)
	node.set_meta("no_tilt", true)                # (peca comprida rente ao chao: amassada nao gira, T-291)
	var lay: Dictionary = layout(data, side)
	var spans: Array = lay.get("spans", [])
	node.set_meta("underglow_spans", spans.size())
	if spans.is_empty():
		node.visible = false
		return false
	var kind: String = String((entry.get("underglow", {}) as Dictionary).get("kind", "tube"))
	var mesh := FrontMesh.new()
	var glow := FrontMesh.new()
	var length: float = 0.0
	var y: float = float(lay["y"]) + (kind_raise(kind) if bool(lay.get("lifted", false)) else 0.0)
	node.set_meta("underglow_top", y + float(KIND_TOP.get(kind, Y_HI)))
	for sp in spans:
		var v: Vector2 = sp
		segment(mesh, kind, float(lay["x"]), y, v.x, v.y, float(lay["sx"]))
		_glow(glow, float(lay["x"]), v.x, v.y, float(lay["sx"]))
		length += v.y - v.x
	var pivot: Vector3 = FrontFit._center(mesh)
	FrontFit._shift(mesh, -pivot)
	FrontFit._shift(glow, -pivot)
	node.position = pivot - FrontFit._socket_pos(node)
	var mats: Dictionary = src["mats"]
	for m in mesh.order + glow.order:
		if not mats.has(m):
			mats[m] = AccessoryMaterials.make(m) if AccessoryMaterials.DEFS.has(m) else _named(m)
	var pid: String = String(entry.get("id", "underglow"))
	var floor: Array[MeshInstance3D] = glow.commit(node, mats, pid + GLOW_SUFFIX)
	for mi in mesh.commit(node, mats, pid) + floor:
		mi.visibility_range_end = FADE_M
		mi.visibility_range_end_margin = 10.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for mi in floor:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta("underglow_tris", mesh.tris + glow.tris)
	node.set_meta("underglow_len", length)
	return true


static func _named(n: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = n
	return m


## Um trecho reto do neon, de z0 a z1, na linha (x, y); `sx` = +1 direita / -1 esquerda. Medidas da proposta T-288.
static func segment(mesh: FrontMesh, kind: String, x: float, y: float, z0: float, z1: float, sx: float) -> void:
	var ln: float = z1 - z0
	match kind:
		"tube":                                      # neon continuo num canal (estrutura na cor da peca)
			box(mesh, "deco_body", Vector3(x - 0.0375, y + 0.03, z0), Vector3(x + 0.0375, y + 0.06, z1))
			tube(mesh, "deco_neon", Vector2(x + sx * 0.005, y), 0.024, z0, z1)
		"dash":                                      # tracos de ~0,28 m numa base estreita
			box(mesh, "deco_body", Vector3(x - 0.03, y + 0.029, z0), Vector3(x + 0.03, y + 0.051, z1))
			var n: int = maxi(1, int(floor((ln + 0.12) / 0.40)))
			var step: float = ln / float(n)
			for i in n:
				var zc: float = z0 + step * (float(i) + 0.5)
				var h: float = maxf(step - 0.12, 0.08) * 0.5
				tube(mesh, "deco_neon", Vector2(x, y), 0.026, zc - h, zc + h)
		"twin":                                      # 2 linhas (a de baixo mais fina) num canal largo
			box(mesh, "deco_body", Vector3(x - 0.045, y + 0.055, z0), Vector3(x + 0.045, y + 0.085, z1))
			tube(mesh, "deco_neon", Vector2(x + sx * 0.012, y + 0.03), 0.02, z0, z1)
			tube(mesh, "deco_neon", Vector2(x + sx * 0.012, y - 0.025), 0.014, z0, z1)
		"led":                                       # trilho cromado com LEDs virados para fora
			box(mesh, "chrome", Vector3(x - 0.045, y - 0.025, z0), Vector3(x + 0.045, y + 0.045, z1))
			var m: int = maxi(1, int(floor(ln / 0.085)))
			for k in m:
				mesh.led("deco_led", Vector3(x + sx * 0.047, y + 0.01, z0 + (float(k) + 0.5) * ln / float(m)), Vector3(sx, 0, 0), 0.036)
		"uroko":                                       # T-399 (Daichi): canal de ouro, neon e escamas de ouro por baixo
			box(mesh, "paint_gold", Vector3(x - 0.04, y + 0.03, z0), Vector3(x + 0.04, y + 0.06, z1))
			tube(mesh, "deco_neon", Vector2(x + sx * 0.006, y), 0.022, z0, z1)
			var ns: int = maxi(1, int(floor(ln / 0.16)))
			for k in ns:
				_scale(mesh, x + sx * 0.008, y - 0.016, z0 + (float(k) + 0.5) * ln / float(ns), sx)
		"deco":                                      # T-399 (Renji): trilho cromado fino, 2 riscas de neon e presilhas
			box(mesh, "chrome", Vector3(x - 0.035, y + 0.036, z0), Vector3(x + 0.035, y + 0.05, z1))
			tube(mesh, "deco_neon", Vector2(x + sx * 0.010, y + 0.016), 0.010, z0, z1)
			tube(mesh, "deco_neon", Vector2(x + sx * 0.010, y - 0.016), 0.010, z0, z1)
			var nc: int = maxi(2, int(floor(ln / 0.5)) + 1)
			for k in nc:
				var zc: float = z0 + 0.02 + (ln - 0.04) * float(k) / float(nc - 1)
				box(mesh, "chrome", Vector3(x - 0.024, y - 0.030, zc - 0.012), Vector3(x + 0.024, y + 0.036, zc + 0.012))


## T-399: escama de ouro (cunha apontando para baixo) embaixo do neon "uroko": 0,10 m ao longo da linha, ate y - 0,045.
static func _scale(mesh: FrontMesh, x: float, y: float, zc: float, sx: float) -> void:
	var w: float = 0.05
	var a := Vector3(x - 0.018, y, zc - w)
	var b := Vector3(x - 0.018, y, zc + w)
	var c := Vector3(x + sx * 0.02, y, zc + w)
	var d := Vector3(x + sx * 0.02, y, zc - w)
	var tip := Vector3(x + sx * 0.004, y - 0.029, zc)
	mesh.tri_n("paint_gold", a, b, tip, Vector3(-sx, -0.5, 0).normalized())
	mesh.tri_n("paint_gold", c, d, tip, Vector3(sx, -0.5, 0).normalized())
	mesh.tri_n("paint_gold", b, c, tip, Vector3(0, -0.5, 1).normalized())
	mesh.tri_n("paint_gold", d, a, tip, Vector3(0, -0.5, -1).normalized())
	mesh.quad_n("paint_gold", a, d, c, b, Vector3.UP)


## Mancha de luz no asfalto, para fora da linha do neon (UV: x atravessa, y ao longo; shader do AccessoryGlow).
static func _glow(mesh: FrontMesh, x: float, z0: float, z1: float, sx: float) -> void:
	var xa: float = x + sx * (GLOW_OUT - GLOW_W * 0.5)
	var xb: float = x + sx * (GLOW_OUT + GLOW_W * 0.5)
	var za: float = z0 - GLOW_END
	var zb: float = z1 + GLOW_END
	mesh.quad_n(GLOW_MAT, Vector3(xa, GLOW_Y, za), Vector3(xb, GLOW_Y, za), Vector3(xb, GLOW_Y, zb), Vector3(xa, GLOW_Y, zb),
			Vector3.UP, PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]))


## Caixa de `lo` a `hi` (6 faces viradas para fora).
static func box(mesh: FrontMesh, mat: String, lo: Vector3, hi: Vector3) -> void:
	var c: Array[Vector3] = []
	for i in 8:
		c.append(Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	mesh.quad_n(mat, c[0], c[2], c[6], c[4], Vector3.LEFT)
	mesh.quad_n(mat, c[1], c[3], c[7], c[5], Vector3.RIGHT)
	mesh.quad_n(mat, c[0], c[1], c[5], c[4], Vector3.DOWN)
	mesh.quad_n(mat, c[2], c[3], c[7], c[6], Vector3.UP)
	mesh.quad_n(mat, c[0], c[1], c[3], c[2], Vector3.FORWARD)
	mesh.quad_n(mat, c[4], c[5], c[7], c[6], Vector3.BACK)


## Tubo de 8 lados ao longo de z (centro `c` = (x, y)), com tampas.
static func tube(mesh: FrontMesh, mat: String, c: Vector2, r: float, z0: float, z1: float) -> void:
	const SIDES: int = 8
	var ring: Array[Vector2] = []
	for k in SIDES:
		var ang: float = TAU * (float(k) + 0.5) / float(SIDES)
		ring.append(c + Vector2(cos(ang), sin(ang)) * r)
	for k in SIDES:
		var p: Vector2 = ring[k]
		var q: Vector2 = ring[(k + 1) % SIDES]
		var nm: Vector2 = ((p + q) * 0.5 - c).normalized()
		mesh.quad_n(mat, Vector3(p.x, p.y, z0), Vector3(q.x, q.y, z0), Vector3(q.x, q.y, z1), Vector3(p.x, p.y, z1), Vector3(nm.x, nm.y, 0))
	for k in range(1, SIDES - 1):
		for e in [[z0, Vector3.FORWARD], [z1, Vector3.BACK]]:
			var z: float = float(e[0])
			mesh.tri_n(mat, Vector3(ring[0].x, ring[0].y, z), Vector3(ring[k].x, ring[k].y, z), Vector3(ring[k + 1].x, ring[k + 1].y, z), e[1])
