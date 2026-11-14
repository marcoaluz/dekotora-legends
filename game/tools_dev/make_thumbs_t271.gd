extends SceneTree
## T-271: miniaturas da garagem renderizadas dos modelos 3D REAIS do jogo (PNG com transparencia, 320x200).
## Cada peca e montada de verdade num caminhao (TruckNode.apply_loadout, mesma montagem da garagem/corrida, com a
## variante de cor da peca), o caminhao some (camada escondida) e a camera enquadra so a peca. Angulo por lugar do
## caminhao (frente, teto, lateral, traseira, rodas, interior), mesma luz e mesma moldura para todas.
## Modelos (carrocerias) = caminhao inteiro com a cabine e a cor de fabrica; cabines = frente do bau medio.
## Precisa de janela (nao use --headless). Uso (raiz do projeto):
##   godot --path game --resolution 640x400 -s res://tools_dev/make_thumbs_t271.gd -- [--kind=parts|bodies|cabs|all]
##       [--only=id1,id2] [--out=ABS_PASTA] [--sheet=ABS.png]
## Saida padrao: game/assets/ui/thumbs/{parts,bodies,cabs}/<id>.png. Determinístico (mesma entrada, mesma imagem).
## Depois de gerar: `godot --headless --path game --import`.

const W: int = 320
const H: int = 200
const SS: int = 2                         # renderiza 2x e reduz (borda lisa)
const FOV: float = 22.0
const HIDDEN_LAYER: int = 1 << 19
## Direcao camera <- peca por lugar do caminhao (+X = lado direito do caminhao, -Z = frente).
const DIRS: Dictionary = {
	"front": Vector3(0.62, 0.30, -1.0), "roof": Vector3(0.62, 0.78, -0.9), "side": Vector3(1.0, 0.26, -0.42),
	"rear": Vector3(0.62, 0.30, 1.0), "wheels": Vector3(1.0, 0.10, -0.22), "interior": Vector3(0.30, 0.22, -1.0),
	"roof_long": Vector3(1.0, 0.55, -0.30), "body": Vector3(0.80, 0.30, -1.0), "cab": Vector3(0.70, 0.26, -1.0),
	"underglow": Vector3(1.0, 0.50, -0.55),        # T-291: de cima e de lado (a mancha de luz no chao aparece)
}
## Caminhoes tentados, em ordem, ate a peca caber (pinturas e foguetes so em bau fechado; buzina nao vai na americana).
## Pecas finas e em pe que se perdem sozinhas (escada, retrovisor, escapamento alto): o caminhao aparece como silhueta
## escura atras da peca, para dar contexto. (Testado tambem em saias/contornos/foguetes: a silhueta engolia a peca.)
const CONTEXT_SLOTS: Array[String] = ["ladder", "mirror_stay", "exhaust_stacks"]
# T-272: o baú rosa por ultimo (a peca de fabrica dele, PartDef.factory_of, so monta nele)
const TRUCKS: Array = [["base", "chata"], ["base", "jac"], ["longo", "chata"], ["alubox", "flat_wide"], ["graneleira", "chata"],
		["pinkbox", "flat_wide"], ["dump", "chata"]]   # T-283: lona da cacamba

var _vp: SubViewport
var _world: Node3D
var _cam: Camera3D
var _out: String = "res://assets/ui/thumbs"
var _done: Array[String] = []
var _failed: Array[String] = []


func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	_run.call_deferred()


func _run() -> void:
	var kind: String = "all"
	var only: PackedStringArray = []
	var sheet: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="):
			kind = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--out="):
			_out = a.get_slice("=", 1)
		elif a.begins_with("--sheet="):
			sheet = a.get_slice("=", 1)
	_setup()
	var gs: Node = root.get_node("GameState")
	gs.save_path = "user://thumbs_profile.json"       # nunca o perfil real
	if kind in ["parts", "all"]:
		var plist: Array[PartDef] = gs.all_parts()
		if not only.is_empty():                       # T-382: --only tambem acha as pecas fora da loja (PartDef.shop_hidden)
			plist.clear()
			for oid in only:
				if gs.part(String(oid)) != null:
					plist.append(gs.part(String(oid)))
		for d in plist:
			await _part(gs, d)
	if kind in ["bodies", "all"]:
		for b in ["canter", "leve", "base", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump"]:
			if only.is_empty() or b in only:
				await _body(b)
	if kind in ["cabs", "all"]:
		for c in CabCatalog.IDS:
			if only.is_empty() or c in only:
				await _cab(c)
	print("THUMBS ok=%d falhou=%d %s" % [_done.size(), _failed.size(), ",".join(_failed)])
	if sheet != "":
		_contact_sheet(sheet)
	quit()


func _setup() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(W * SS, H * SS)
	_vp.transparent_bg = true
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.64, 0.72)
	e.ambient_light_energy = 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	_vp.add_child(env)
	_cam = Camera3D.new()
	_cam.fov = FOV
	_cam.cull_mask = 0xFFFFF & ~HIDDEN_LAYER
	_vp.add_child(_cam)
	_cam.make_current()


## Luz padrao presa a camera: principal de cima/esquerda, preenchimento a direita, recorte por tras.
func _lights(parent: Node3D) -> void:
	var specs: Array = [[Vector3(-0.6, 0.9, 0.5), 1.7, Color(1, 0.98, 0.95)], [Vector3(0.9, 0.2, 0.4), 0.6, Color(0.95, 0.97, 1.0)],
			[Vector3(0.0, 0.6, -1.0), 0.8, Color(1.0, 0.75, 0.9)]]
	for s in specs:
		var l := DirectionalLight3D.new()
		l.light_energy = float(s[1])
		l.light_color = s[2]
		l.shadow_enabled = false
		parent.add_child(l)
		var dir: Vector3 = _cam.global_transform.basis * (s[0] as Vector3)
		l.look_at_from_position(Vector3.ZERO, -dir, Vector3.UP if absf(dir.normalized().y) < 0.95 else Vector3.FORWARD)


func _new_truck(body: String, cab: String) -> TruckNode:
	if _world != null:
		_vp.remove_child(_world)
		_world.free()
	_world = Node3D.new()
	_vp.add_child(_world)
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	t.chrome_mode = "studio"
	_world.add_child(t)
	return t


func _part(gs: Node, d: PartDef) -> void:
	var id: String = String(d.id)
	for tc in TRUCKS:
		var t: TruckNode = _new_truck(String(tc[0]), String(tc[1]))
		var defs: Array[PartDef] = [d]
		t.apply_loadout(defs, {})
		await process_frame
		await process_frame
		var nodes: Array = t._acc_nodes.get(id, [])
		if nodes.is_empty() or not is_instance_valid(nodes[0]):
			continue
		var keep: Node3D = _right_most(nodes)
		var ctx: bool = String(d.slot) in CONTEXT_SLOTS
		var box: AABB = _isolate(t, keep, ctx)
		if box.size.length() < 0.01:
			continue
		if ctx:
			box = box.grow(0.35)
		t.set_lights_on(true, false)
		t.set_mural_glow(0.35)
		var area: String = String((load("res://scripts/ui/garage_deco_nav.gd") as GDScript).call("area_of", String(d.slot)))
		if String(d.slot) == "hubcaps":
			area = "wheels"
		elif String(d.slot) == "interior":
			area = "interior"
		elif String(d.slot) in ["rocket", "box_light_top"]:      # compridos no teto do bau: de lado e de cima
			area = "roof_long"
		if UnderglowFit.handles(AccessoryCatalog.get_instance().entry(d.accessory_id)):   # T-291: o trecho mais comprido
			box = _underglow_box(t, box)
			area = "underglow"
		await _shoot(box, DIRS.get(area, DIRS["front"]) as Vector3, "parts", id)
		return
	_failed.append(id)


## T-291: neon de chao = ~2,6 m em volta do trecho mais comprido do lado direito (o lado inteiro some de tao fino).
func _underglow_box(t: TruckNode, box: AABB) -> AABB:
	var lay: Dictionary = UnderglowFit.layout(TruckSockets.for_model(TruckNode.model_path(t.body_kind, t.cab_kind)), "R")
	var best := Vector2.ZERO
	for v in lay.get("spans", []):
		if (v as Vector2).y - (v as Vector2).x > best.y - best.x:
			best = v
	if best == Vector2.ZERO:
		return box
	var zc: float = t.global_position.z + (best.x + best.y) * 0.5
	return AABB(Vector3(box.position.x, box.position.y, zc - 1.3), Vector3(box.size.x, box.size.y, 2.6))


## Peca do lado direito (+X): pares R/L e calotas (uma por roda) mostram so a da direita, vista de fora.
func _right_most(nodes: Array) -> Node3D:
	var best: Node3D = null
	var bx: float = -INF
	for n in nodes:
		if is_instance_valid(n):
			var x: float = (n as Node3D).global_position.x
			if best == null or x > bx + 0.01:
				best = n
				bx = x
	return best


## Esconde (camada que a camera nao ve) tudo do caminhao que nao for a peca `keep`; devolve a caixa da peca no mundo.
func _isolate(t: TruckNode, keep: Node3D, silhouette: bool = false) -> AABB:
	var box := AABB()
	var first: bool = true
	for n in t.find_children("*", "VisualInstance3D", true, false):
		var vi: VisualInstance3D = n as VisualInstance3D
		if keep == vi or keep.is_ancestor_of(vi):
			vi.layers = 1
			if vi.is_visible_in_tree() and (vi is GeometryInstance3D):
				var b: AABB = vi.global_transform * vi.get_aabb()
				box = b if first else box.merge(b)
				first = false
		elif silhouette and vi is MeshInstance3D and _is_body(vi as MeshInstance3D, t):
			(vi as GeometryInstance3D).material_override = _sil_mat()
			vi.layers = 1
		else:
			vi.layers = HIDDEN_LAYER
	for n in t.find_children("*", "Light3D", true, false):
		if not keep.is_ancestor_of(n):
			(n as Light3D).visible = false
	return box


var _sil: StandardMaterial3D


func _sil_mat() -> StandardMaterial3D:
	if _sil == null:
		_sil = StandardMaterial3D.new()
		_sil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sil.albedo_color = Color(0.17, 0.17, 0.22)
	return _sil


## Malha da lataria (nao luzinha/brilho, nao outra peca, nao LOD de longe): vira silhueta.
func _is_body(mi: MeshInstance3D, t: TruckNode) -> bool:
	if mi.visibility_range_begin > 0.0 or not mi.is_visible_in_tree() or mi.mesh == null:
		return false
	for id in t._acc_nodes:
		for n in t._acc_nodes[id]:
			if is_instance_valid(n) and (n as Node).is_ancestor_of(mi):
				return false
	var m: Material = mi.get_active_material(0)
	return not (m is ShaderMaterial)


func _body(b: String) -> void:
	var bd: BodyDef = BodyDef.find(b)
	var cab: String = String(TruckNode.FIXED_CAB.get(b, "")) if TruckNode.FIXED_CAB.has(b) else ""
	if cab == "" and bd != null and bd.factory_cab != "":
		cab = bd.factory_cab
	if cab == "":
		cab = "curta" if b == "canter" else CabCatalog.DEFAULT
	var t: TruckNode = _new_truck(b, cab)
	await process_frame
	if bd != null and bd.default_paint != "":
		t.set_paint_color(Color(bd.default_paint))
	else:
		t.set_paint_color(Color("#e9eef5"))
	t.set_lights_on(true, true)
	await process_frame
	var box := AABB()
	var first: bool = true
	for n in t.model.find_children("*", "GeometryInstance3D", true, false):
		var gi: GeometryInstance3D = n as GeometryInstance3D
		if gi.is_visible_in_tree() and gi.visibility_range_begin <= 0.0:
			var bb: AABB = gi.global_transform * gi.get_aabb()
			box = bb if first else box.merge(bb)
			first = false
	_hide_lights(t)
	await _shoot(box, DIRS["body"], "bodies", b, 1.04)


func _cab(c: String) -> void:
	var t: TruckNode = _new_truck("base", c)
	await process_frame
	t.set_paint_color(Color("#e9eef5"))
	t.set_lights_on(true, true)
	await process_frame
	var front: float = -11.5 - t.front_delta()
	var box := AABB(Vector3(-1.3, 0.0, front - 0.4), Vector3(2.6, 3.4, 3.4))
	_hide_lights(t)
	await _shoot(box, DIRS["cab"], "cabs", c, 1.02)


func _hide_lights(t: TruckNode) -> void:
	for n in t.find_children("*", "Light3D", true, false):
		(n as Light3D).visible = false


## Enquadra a caixa `box` vista da direcao `dir` (camera <- objeto) e grava o PNG.
func _shoot(box: AABB, dir: Vector3, sub: String, id: String, margin: float = 1.12) -> void:
	var f: Vector3 = -dir.normalized()
	var r: Vector3 = f.cross(Vector3.UP).normalized()
	var u: Vector3 = r.cross(f).normalized()
	var c: Vector3 = box.get_center()
	var x0: float = INF
	var x1: float = -INF
	var y0: float = INF
	var y1: float = -INF
	var zmin: float = INF
	for i in 8:
		var p: Vector3 = box.get_endpoint(i) - c
		x0 = minf(x0, p.dot(r))
		x1 = maxf(x1, p.dot(r))
		y0 = minf(y0, p.dot(u))
		y1 = maxf(y1, p.dot(u))
		zmin = minf(zmin, p.dot(f))
	c += r * (x0 + x1) * 0.5 + u * (y0 + y1) * 0.5
	var t: float = tan(deg_to_rad(FOV) * 0.5)
	var aspect: float = float(W) / float(H)
	var dist: float = maxf((y1 - y0) * 0.5 / t, (x1 - x0) * 0.5 / (t * aspect)) * margin - zmin
	_cam.near = maxf(dist * 0.02, 0.02)
	_cam.far = dist * 4.0 + 50.0
	_cam.look_at_from_position(c - f * dist, c, Vector3.UP)
	_lights(_world)
	for k in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = _vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(W, H, Image.INTERPOLATE_LANCZOS)
	var dir_abs: String = _out.path_join(sub)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_abs) if dir_abs.begins_with("res://") else dir_abs)
	var path: String = dir_abs.path_join(id + ".png")
	img.save_png(path)
	_done.append(sub + "/" + id)
	print("THUMB ", path)


## Folha de contato (fundo escuro como o painel da garagem) com todas as miniaturas geradas nesta rodada.
func _contact_sheet(path: String) -> void:
	var cols: int = 8
	var cw: int = W / 2
	var ch: int = H / 2
	var rows: int = int(ceil(float(_done.size()) / cols))
	var sheet := Image.create(cols * (cw + 4) + 4, rows * (ch + 4) + 4, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#191923"))
	for i in _done.size():
		var img := Image.load_from_file(ProjectSettings.globalize_path(_out.path_join(_done[i] + ".png")) if _out.begins_with("res://") else _out.path_join(_done[i] + ".png"))
		if img == null:
			continue
		img.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
		var bg := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
		bg.fill(Color("#242431"))
		bg.blend_rect(img, Rect2i(0, 0, cw, ch), Vector2i.ZERO)
		sheet.blit_rect(bg, Rect2i(0, 0, cw, ch), Vector2i(4 + (i % cols) * (cw + 4), 4 + (i / cols) * (ch + 4)))
	sheet.save_png(path)
	print("FOLHA ", path)
