extends "res://tools_dev/shot_t231.gd"
## T-288 (T-211+, proximo lote da oficina, SO PROPOSTA para a folha de contato; nada disto esta no jogo nem na loja):
## neon de chao comprável ENTRE AS RODAS (pedido do Marco na auditoria T-272, imagem 3: "quando tiver a opcao de
## colocar... nao ficar sobre pneu"; plano da etapa 6, item que ficou de fora). Monta, por cima do caminhao do
## shot_t231, os modelos propostos nos trechos livres medidos da saia (`side_skirts_r/l.runs`: tanque, bateria e
## degraus de fabrica ja ficam de fora; os arcos das rodas tambem), por baixo da lateral, perto do chao, com a mancha
## de luz no asfalto (o mesmo shader aditivo do neon de chao antigo, AccessoryGlow.FLOOR_SHADER).
## Uso (janela): godot --path game --resolution 960x540 -s res://tools_dev/proposal_underglow_t288.gd --
##   --batch=ABS.txt  (cada linha: os argumentos do shot_t231 + --ug=MODELO:cor_html; MODELO = tube|dash|twin|led|old)
## `old` = a peca de hoje (underglow_neon_dx, ponto fixo de 4,8 m que passa por fora dos pneus) para comparar.

const MODELS := {
	"tube": "Neon continuo (refeito)",
	"dash": "Neon tracejado",
	"twin": "Neon de 2 linhas",
	"led": "Trilho de LED cromado",
}
const END_GAP: float = 0.10       # m livres em cada ponta do trecho (longe do arco da roda e do tanque)
const MIN_RUN: float = 0.35       # trecho menor que isto fica sem neon
const INSET: float = 0.20         # m para dentro da face de fora da saia (fica embaixo da lataria)
const LIFT: float = 0.12          # m acima do fundo da saia (floor_y)


func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--batch="):
			for line in FileAccess.get_file_as_string(a.get_slice("=", 1)).split("\n"):
				var l: String = line.strip_edges()
				if l == "" or l.begins_with("#"):
					continue
				var toks: PackedStringArray = l.split(" ", false)
				var j: Dictionary = _parse(toks)
				for t in toks:
					if t.begins_with("--ug="):
						j["ug"] = t.substr(5)
				_jobs.append(j)


func _mount(j: Dictionary) -> void:
	var ug: String = String(j.get("ug", ""))
	if ug.begins_with("old"):                     # a peca de hoje, pela loja (para o "antes")
		var p: PackedStringArray = j["parts"]
		p.append("underglow_neon_dx")
		j["parts"] = p
	super._mount(j)
	if ug == "" or ug.begins_with("old"):
		return
	var t: TruckNode = j["truck"]
	var model: String = ug.get_slice(":", 0)
	var col: Color = Color.html("#" + ug.get_slice(":", 1)) if ug.get_slice_count(":") > 1 else Color("#22e6ff")
	var night: bool = bool(j["night"])
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(String(j["body"]), String(j["cab"])))
	var holder := Node3D.new()
	holder.name = "proposal_underglow"
	t.add_child(holder)
	var n_seg: int = 0
	var length: float = 0.0
	for side in ["side_skirts_r", "side_skirts_l"]:
		var s: Dictionary = TruckSockets.socket(data, side)
		if s.is_empty():
			continue
		var a: Array = s.get("anchor", [1.3, 1.0, 0.0])
		var sx: float = signf(float(a[0]))
		var x: float = float(a[0]) - sx * (float(s.get("depth", 0.07)) + INSET)
		var y: float = float(s.get("floor_y", 0.22)) + LIFT
		var holes: Array = _wheel_spans(t, sx)        # the real wheels of this side (some runs cross them)
		for r in s.get("runs", []):
			for piece in _cut(minf(float(r[0]), float(r[1])), maxf(float(r[0]), float(r[1])), holes):
				var z0: float = float(piece[0]) + END_GAP
				var z1: float = float(piece[1]) - END_GAP
				if z1 - z0 < MIN_RUN:
					continue
				_segment(holder, model, Vector3(x, y, z0), z1 - z0, sx, col, night)
				n_seg += 1
				length += z1 - z0
	print("UG_T288 %s %s_%s segmentos=%d comprimento=%.2f m" % [model, j["body"], j["cab"], n_seg, length])


## [z0, z1] of every wheel of side `sx` (truck space), from the wheel mesh size: the neon never runs past a tyre.
static func _wheel_spans(t: TruckNode, sx: float) -> Array:
	var out: Array = []
	for w in t.wheels.wheels:
		var p: Vector3 = (t.global_transform.affine_inverse() * w.global_transform).origin
		if signf(p.x) != sx:
			continue
		var r: float = 0.55                            # fallback: the tyre of the 6 t trucks
		var meshes: Array = w.find_children("*", "MeshInstance3D", true, false)
		if w is MeshInstance3D:
			meshes.push_front(w)
		if not meshes.is_empty():
			var mi: MeshInstance3D = meshes[0]
			r = maxf(mi.get_aabb().size.y * 0.5 * mi.global_transform.basis.get_scale().y, 0.3)
		out.append([p.z - r, p.z + r])
	return out


## [a, b] minus every span in `holes`; returns the pieces left.
static func _cut(a: float, b: float, holes: Array) -> Array:
	var pieces: Array = [[a, b]]
	for h in holes:
		var nxt: Array = []
		for pc in pieces:
			var p0: float = float(pc[0])
			var p1: float = float(pc[1])
			if float(h[1]) <= p0 or float(h[0]) >= p1:
				nxt.append(pc)
				continue
			if float(h[0]) > p0:
				nxt.append([p0, float(h[0])])
			if float(h[1]) < p1:
				nxt.append([float(h[1]), p1])
		pieces = nxt
	return pieces


## One straight run of the proposal, from `p` (front end) along +Z for `ln` metres; `sx` = +1 right / -1 left.
func _segment(h: Node3D, model: String, p: Vector3, ln: float, sx: float, col: Color, night: bool) -> void:
	var lit: Color = col * (2.4 if night else 1.3)
	match model:
		"tube":
			_box(h, p + Vector3(0, 0.045, ln * 0.5), Vector3(0.075, 0.03, ln), _chrome())          # channel
			_tube(h, p + Vector3(sx * 0.005, 0.0, ln * 0.5), 0.024, ln, lit)
		"dash":
			_box(h, p + Vector3(0, 0.04, ln * 0.5), Vector3(0.06, 0.022, ln), _black())
			var n: int = maxi(1, int(floor((ln + 0.12) / 0.40)))
			var step: float = ln / float(n)
			for i in n:
				_tube(h, p + Vector3(0, 0.0, step * (float(i) + 0.5)), 0.026, step - 0.12, lit)
		"twin":
			_box(h, p + Vector3(0, 0.07, ln * 0.5), Vector3(0.09, 0.03, ln), _chrome())
			_tube(h, p + Vector3(sx * 0.012, 0.03, ln * 0.5), 0.02, ln, lit)
			_tube(h, p + Vector3(sx * 0.012, -0.025, ln * 0.5), 0.014, ln, lit * 0.85)
		"led":
			_box(h, p + Vector3(0, 0.01, ln * 0.5), Vector3(0.09, 0.07, ln), _chrome())
			var m: int = int(floor(ln / 0.085))
			for k in m:
				_box(h, p + Vector3(sx * 0.047, 0.01, (float(k) + 0.5) * ln / float(m)), Vector3(0.012, 0.036, 0.04),
					_emit(lit))
	var glow := MeshInstance3D.new()                       # pool of light on the asphalt, spreading outwards
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.3, ln + 0.5)
	glow.mesh = pm
	glow.position = Vector3(p.x + sx * 0.25, 0.012, p.z + ln * 0.5)
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = AccessoryGlow.FLOOR_SHADER
	sm.shader = sh
	sm.set_shader_parameter("color", col)
	sm.set_shader_parameter("level", 1.0 if night else 0.35 * AccessoryGlow.FLOOR_DAY_CUT * 2.0)
	glow.material_override = sm
	h.add_child(glow)


func _tube(h: Node3D, c: Vector3, r: float, ln: float, lit: Color) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = ln
	cm.radial_segments = 10
	cm.rings = 1
	mi.mesh = cm
	mi.rotation_degrees = Vector3(90, 0, 0)
	mi.position = c
	mi.material_override = _emit(lit)
	h.add_child(mi)


func _box(h: Node3D, c: Vector3, size: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = c
	mi.material_override = mat
	h.add_child(mi)


func _emit(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	return m


func _chrome() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.82, 0.84, 0.88)
	m.metallic = 1.0
	m.roughness = 0.18
	return m


func _black() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.05, 0.06)
	m.roughness = 0.6
	return m
