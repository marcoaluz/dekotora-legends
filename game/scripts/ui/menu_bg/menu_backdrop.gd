class_name MenuBackdrop
extends Node3D
## Fundo 3D da tela inicial (T-138): o caminhao do jogador numa cena leve. Duas opcoes nas Opcoes > Graficos:
##   a  = patio do posto de caminhoneiros a noite, cena viva (MenuBgTruckStop, T-300) — padrao
##   a_old = o posto da T-138 (MenuBgRestStop; so por argumento, para comparar)
##   b  = rodovia a noite, caminhao passando em camera lenta (MenuBgHighway)
##   hall = galpao da garagem (o fundo antigo, MenuBgHall; so por argumento, para comparar)
## Escolha: Settings.menu_bg, ou o argumento `-- --menu-bg=a|b|hall` (manda). A base cuida do caminhao e da camera.
## T-300: a camera tambem vai a "lugares" da cena quando uma faixa do menu ganha o foco (`focus_spot(id)`, cada cena
## diz onde fica cada lugar em `spot_frame`), tem parallax leve (mouse no PC, inclinacao ou arrasto no celular) e o
## caminhao buzina e acende os farois ao ser tocado (`honk()`).

const DEFAULT_KIND: String = "a"
## Fundos que aparecem nas Opcoes (texto em options.menu_bg_<kind>).
const KINDS: Array[String] = ["a", "b"]

var truck: TruckNode
var cam: Camera3D
## Enquadramento atual: alvo, distancia, azimute/elevacao (graus) e deslocamento lateral (fracao da distancia;
## positivo = caminhao vai para a direita da tela, deixando a esquerda livre para o menu).
var _goal: Dictionary = {"target": Vector3(0, 1.6, -6.0), "dist": 15.0, "az": 36.0, "el": 6.0, "shift": 0.22}
var _cur: Dictionary = {}
var _t: float = 0.0
var spot: String = ""                    # T-300: lugar da cena em foco ("" = vitrine)
var _par: Vector2 = Vector2.ZERO          # T-300: parallax atual (-1..1) e o alvo vindo do mouse/inclinacao/toque
var _par_goal: Vector2 = Vector2.ZERO
var _drag: Vector2 = Vector2.ZERO
const PARALLAX_DEG := Vector2(3.2, 1.6)   # quanto o parallax gira a camera (graus de azimute e elevacao)


## Cria o fundo pedido por `--menu-bg=` (ou o padrao).
static func create(kind: String = "") -> MenuBackdrop:
	if kind == "":
		var s: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings")
		kind = String(s.menu_bg) if s != null else DEFAULT_KIND
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--menu-bg="):
			kind = a.substr(10)
	match kind:
		"b":
			return MenuBgHighway.new()
		"hall":
			return MenuBgHall.new()
		"a_old":
			return MenuBgRestStop.new()
	return MenuBgTruckStop.new()


func _ready() -> void:
	_build_scene()
	spawn_truck()
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.far = 600.0
	add_child(cam)
	cam.make_current()
	focus_hero()
	_cur = _goal.duplicate()
	_place_camera(0.0)


## Monta o cenario (subclasses).
func _build_scene() -> void:
	pass


## Cromo do caminhao nesta cena ("night" nas cenas de rua a noite).
func chrome_mode() -> String:
	return "night"


func spawn_truck() -> void:
	if truck != null:
		truck.queue_free()
	var prof: Dictionary = get_node("/root/GameState").profile
	truck = TruckNode.new()
	truck.body_kind = String(prof.get("body", "base"))
	truck.cab_kind = CabCatalog.normalize(prof.get("cab", ""))
	truck.chrome_mode = chrome_mode()
	add_child(truck)
	truck.set_lights_on(true)
	truck.set_headlights(true)
	truck.set_light_pattern(String(prof.get("light_pattern", "steady")))
	refresh_truck()


## Reaplica pecas, pintura, adesivos e estado das pecas do perfil.
func refresh_truck() -> void:
	var gs: Node = get_node("/root/GameState")
	truck.apply_loadout(gs.installed_part_defs(), gs.part_styles())
	truck.set_paint_colors(Color(gs.paint_of("body")), Color(gs.paint_of("cab")))   # T-273: cabine e carga
	truck.apply_decals(gs.profile.get("decals", []) as Array)
	for d in gs.installed_part_defs():
		var own: Dictionary = gs.profile["owned"][String(d.id)]
		var st: String = "broken" if bool(own["broken"]) else ("dent" if d.durability > 0.0 and float(own["dur"]) < d.durability * 0.6 else "ok")
		truck.set_part_state(String(d.id), st)


func set_body(kind: String) -> void:
	get_node("/root/GameState").profile["body"] = kind
	spawn_truck()


## Vitrine da tela inicial: caminhao a direita (menu a esquerda).
func focus_hero() -> void:
	spot = ""
	_goal = _norm(hero_frame())
	_spot_changed("")


## T-300: leva a camera ao lugar da cena ligado a faixa `id` do menu (sem lugar = vitrine).
func focus_spot(id: String) -> void:
	var f: Dictionary = spot_frame(id)
	if f.is_empty():
		focus_hero()
		return
	spot = id
	_goal = _norm(f)
	_spot_changed(id)


## Campos de todo enquadramento: `len_k` = 1 segue o comprimento do caminhao (vitrine), 0 = lugar fixo da cena.
static func _norm(f: Dictionary) -> Dictionary:
	var g: Dictionary = f.duplicate()
	if not g.has("len_k"):
		g["len_k"] = 1.0
	return g


## Enquadramento de cada lugar (subclasses). Vazio = vitrine.
func spot_frame(_id: String) -> Dictionary:
	return {}


## A camera foi para outro lugar (subclasses: abrir a porta da oficina etc.). "" = vitrine.
func _spot_changed(_id: String) -> void:
	pass


## T-323: uma tela abriu por cima da cena ("market" = mercado de fretes); as subclasses reagem (o atendente se curva).
func on_screen(_id: String) -> void:
	pass


## T-300: buzina do caminhao do jogador (a escolhida na oficina) e farois acesos por alguns segundos.
func honk() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		SoundPreview.horn(gs, String(gs.installed_horn()))
	if truck != null:
		truck.set_headlights(true)


## T-300: o ponto da tela (pixels da janela) esta em cima do caminhao do jogador?
func truck_hit(screen_pos: Vector2) -> bool:
	if truck == null or cam == null:
		return false
	var from: Vector3 = cam.project_ray_origin(screen_pos)
	var dir: Vector3 = cam.project_ray_normal(screen_pos)
	var front: float = -11.8 - truck.front_delta()
	var box := AABB(truck.global_position + Vector3(-1.45, 0.0, front), Vector3(2.9, 4.2, -front + 0.3))
	return box.intersects_ray(from, dir) != null


## T-392: true when the screen point falls on a clickable map of the scene (opens the Campaign). None here.
func map_hit(_screen_pos: Vector2) -> bool:
	return false


## T-494: true when the screen point falls on the shop building (opens the shop door). None here.
func shop_hit(_screen_pos: Vector2) -> bool:
	return false


func _input(event: InputEvent) -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if event is InputEventMouseMotion and not OS.has_feature("mobile"):
		var m: Vector2 = (event as InputEventMouseMotion).position
		_par_goal = ((m / vs) * 2.0 - Vector2.ONE).clamp(-Vector2.ONE, Vector2.ONE)
	elif event is InputEventScreenDrag:
		_drag += (event as InputEventScreenDrag).relative / (vs * 0.5)
		_drag = _drag.clamp(-Vector2.ONE, Vector2.ONE)
		_par_goal = _drag


## Painel grande aberto (mercado, opcoes): o caminhao fica centralizado e mais longe, atras do vidro.
func focus_default() -> void:
	var g: Dictionary = hero_frame()
	g["dist"] = float(g["dist"]) * 1.25
	g["shift"] = 0.0
	spot = ""
	_goal = _norm(g)
	_spot_changed("")


## Enquadramento de vitrine de cada cena (subclasses podem trocar).
func hero_frame() -> Dictionary:
	return {"target": Vector3(-0.6, 1.7, -6.4), "dist": 15.5, "az": 34.0, "el": 6.0, "shift": 0.2}


func _process(delta: float) -> void:
	_t += delta
	if OS.has_feature("mobile"):                    # inclinacao do aparelho (sem sensor = 0: so o toque)
		var g: Vector3 = Input.get_gravity()
		if g.length() > 1.0:
			var tilt := Vector2(clampf(g.x / 4.0, -1.0, 1.0), clampf((g.z + 4.0) / 4.0, -1.0, 1.0))
			_par_goal = (tilt + _drag).clamp(-Vector2.ONE, Vector2.ONE)
		_drag = _drag.move_toward(Vector2.ZERO, delta * 0.15)
	_par = _par.lerp(_par_goal, 1.0 - exp(-2.5 * delta))
	_place_camera(1.0 - exp(-3.0 * delta))
	_animate(delta)


## Animacao propria da cena (subclasses).
func _animate(_delta: float) -> void:
	pass


## Camera orbital: segue o enquadramento com suavidade e "respira" bem devagar (deriva de poucos graus).
func _place_camera(k: float) -> void:
	for key in _goal:
		if _cur.has(key) and _goal[key] is float:
			_cur[key] = lerpf(float(_cur[key]), float(_goal[key]), k)
		elif _cur.has(key) and _goal[key] is Vector3:
			_cur[key] = (_cur[key] as Vector3).lerp(_goal[key], k)
		else:
			_cur[key] = _goal[key]
	var len_d: float = float(TruckNode.LENGTH_DELTA.get(truck.body_kind, 0.0)) * float(_cur.get("len_k", 1.0)) if truck != null else 0.0
	var tg: Vector3 = _cur["target"]
	# T-300: crane move: while the camera travels between places it rises and backs off (no clipping into the
	# truck or the buildings on the way), and settles when it arrives
	var travel: float = clampf((tg.distance_to(_goal["target"] as Vector3)) / 22.0, 0.0, 1.0)
	tg.z -= len_d * 0.5
	var az: float = deg_to_rad(float(_cur["az"]) + sin(_t * 0.12) * 3.0 + _par.x * PARALLAX_DEG.x)
	var el: float = deg_to_rad(float(_cur["el"]) + sin(_t * 0.09) * 0.8 - _par.y * PARALLAX_DEG.y + travel * 16.0)
	var dir := Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var aspect_k: float = clampf((16.0 / 9.0) / maxf(vs.x / maxf(vs.y, 1.0), 0.1), 0.8, 1.15)
	var reach: float = float(_cur["dist"]) * aspect_k * (1.0 + len_d * 0.04) * (1.0 + travel * 0.35)
	cam.global_position = tg + dir * reach
	cam.look_at(tg, Vector3.UP)
	cam.global_position -= cam.global_transform.basis.x * (float(_cur["shift"]) * reach)
	cam.global_position.y += sin(_t * 0.31) * 0.03 * reach / 15.0      # T-300: respiracao (sobe e desce bem pouco)


# ---------------------------------------------------------------- pecas simples (cenas leves)

## Caixa com material (sem colisao). `emit` > 0 = brilha (letreiros, lampadas).
static func box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, emit: float = 0.0, rough: float = 0.6) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(col, emit, rough)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func mat(col: Color, emit: float = 0.0, rough: float = 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit
	return m


## Letreiro de neon (texto 3D que brilha). Fonte com japones (Noto Sans JP).
static func neon(parent: Node3D, text: String, pos: Vector3, col: Color, px: float = 0.02, size: int = 96, rot_y: float = 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://assets/fonts/NotoSansJP.ttf") as Font
	l.font_size = size
	l.pixel_size = px
	l.modulate = col * 2.4
	l.outline_size = 10
	l.outline_modulate = Color(col.r, col.g, col.b, 0.35)
	l.shaded = false
	l.double_sided = true
	l.position = pos
	l.rotation_degrees.y = rot_y
	parent.add_child(l)
	return l


static func omni(parent: Node3D, pos: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = pos
	o.light_color = col
	o.light_energy = energy
	o.omni_range = rng
	parent.add_child(o)
	return o
