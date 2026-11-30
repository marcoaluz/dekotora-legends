class_name GarageStage
extends Node3D
## Palco 3D do menu e da garagem: plataforma com neon, caminhao com os acessorios instalados,
## camera que gira sozinha (ou pelo arraste do dedo/mouse). O destino da camera muda por foco (slot).
## T-138: camera mais perto (caminhao ~60% da largura da tela), cromo neutro de estudio (sem o azul da noite)
## e rodas paradas ate o jogador pedir "Ver em movimento" (botao, toque na roda ou roda nova instalada).

const HALL_PATH := "res://assets/scenery/garage_hall.glb"
const FOCUS: Dictionary = {   # alvo no mundo Godot (x, y, -z do Blender), distancia e azimute
	"default": {"target": Vector3(0.0, 1.8, -6.2), "dist": 18.0, "az": 38.0, "el": 10.0},   # antes 22 x zoom 1,5 (= 33)
	"front": {"target": Vector3(0, 1.6, -10.5), "dist": 9.5, "az": 28.0, "el": 9.0},
	"roof": {"target": Vector3(0, 3.0, -8.5), "dist": 12.0, "az": 35.0, "el": 18.0},
	"side": {"target": Vector3(0.6, 1.5, -6.0), "dist": 15.5, "az": 95.0, "el": 7.0},
	"rear": {"target": Vector3(0, 1.8, -0.8), "dist": 10.0, "az": 158.0, "el": 11.0},
	"wheel": {"target": Vector3(1.0, 0.8, -9.6), "dist": 7.0, "az": 100.0, "el": 5.0},
	"top": {"target": Vector3(0, 2.6, -6.0), "dist": 17.0, "az": 20.0, "el": 58.0},     # T-211: conferencia de cima
	"box_roof": {"target": Vector3(0, 3.0, -3.5), "dist": 13.0, "az": 150.0, "el": 32.0}, # T-231: teto do bau por tras
	"side_l": {"target": Vector3(-0.6, 1.8, -5.0), "dist": 15.5, "az": -95.0, "el": 7.0},  # T-231: lado esquerdo
	"inside": {"target": Vector3(0, 1.6, -10.5), "dist": 9.5, "az": 28.0, "el": 9.0},    # T-391: camera dentro da cabine (GarageInterior)
}
const SLOT_FOCUS: Dictionary = {
	"front_bumper": "front", "front_lip": "front", "grille": "front", "front_trim": "front", "front_ornament": "front",
	"aux_lights": "front", "visor": "front", "roof_lights": "roof", "roof_ornament": "roof", "roof_frame": "roof", "roof_wing": "roof",
	"exhaust_stacks": "side", "underglow": "side",
	"body_ornament": "roof", "andon": "roof", "roof_box": "roof", "side_skirts": "side", "fenders": "side", "steps": "side", "side_trim": "side",
	"side_box": "side", "side_ornament": "side", "mural": "side", "hubcaps": "wheel", "rear_bumper": "rear",
	"rear_lamps": "rear", "plate": "rear", "mudflaps": "rear", "rear_ornament": "rear",
	"mirror_stay": "front", "ladder": "side", "rocket": "box_roof", "box_light_top": "box_roof", "box_light_r": "side", "box_light_l": "side_l",
	"roof_paint": "box_roof", "rear_paint": "rear",                                      # T-232
	"plate_front": "front", "box_light_rear": "rear",                                    # T-272 e6
	"cargo_sign": "box_roof",                                                            # T-339
	"int_seat": "inside", "int_wheel": "inside", "int_cluster": "inside", "int_console": "inside", "int_hang": "inside", "int_shift": "inside",   # T-391, T-416
}
## Velocidade de mentira das rodas em "Ver em movimento" (m/s; ~1 volta a cada 3 s).
const WHEEL_VIEW_SPEED: float = 1.0
## Proporcao de referencia (16:9). Tela mais comprida (celular 20:9) aproxima um pouco para o caminhao
## continuar ocupando a mesma fracao da largura.
const REF_ASPECT: float = 16.0 / 9.0
## Malha do galpao onde o caminhao fica (plataforma giratoria, 10 cm acima do piso; T-171).
const PLATFORM_MESH: String = "turntable"
## T-405: the hall roof is a 14 m slab (blender/scripts/build_garage_env.py, H = 14). A camera above it (TETO / top view, high
## orbit + zoom out) used to see the black top face of the slab. While the camera is above ROOF_HIDE_Y the slab is hidden.
const ROOF_MESH_HINT: String = "roof"
## T-526: the hanging LED panels of the hall ceiling. The studio key light (_studio_lights) sits right behind one of them,
## so its rays grazed the 12 cm edge of the panel and the shadow map drew wide zigzag stripes on the box roof and the floor.
const LED_PANEL_HINT: String = "led_panel"
const ROOF_HIDE_Y: float = 13.2
## Topo da plataforma se o galpao nao tiver a malha (m).
const PLATFORM_TOP_FALLBACK: float = 0.1

signal wheel_spin_changed(on: bool)
## T-271: vista atual mudou (a barra de baixo da garagem destaca o botao da vista).
signal view_changed(view: String)

var truck: TruckNode
var day: bool = false                # previa de dia (luz clara) ou noite (luzes do caminhao em destaque)
## Cromo do palco: "studio" (garagem, neutro). A previa de dia usa o cromo "day" (como na corrida de dia).
const INERTIA_TIME: float = 0.3     # s: constante de tempo da inercia depois de soltar
const MAX_SPIN: float = 400.0       # graus/s maximos de inercia
const EL_MIN: float = -2.0
const EL_MAX: float = 70.0
const ZOOM_MIN: float = 0.5
const ZOOM_MAX: float = 2.0
var chrome: String = "studio"
var _env: Environment
var _key: SpotLight3D
var _rim: OmniLight3D
var _fill: OmniLight3D
var cam: Camera3D
var _az: float = 38.0
var _el: float = 11.0
var _dist: float = 17.0
var _target: Vector3 = Vector3(0, 1.7, -6.2)
var _goal: Dictionary = FOCUS["default"]
var _dragging: bool = false
var _seek: bool = false            # true so enquanto vai ao angulo de uma vista recem-escolhida
var _az_vel: float = 0.0           # inercia do arrasto (graus/s); morre em ~0,3 s
var _el_vel: float = 0.0
var _touches: Dictionary = {}      # indice do dedo -> posicao (pinca)
var _pinch_dist: float = 0.0
var _press_pos: Vector2 = Vector2.ZERO
var _moved: float = 0.0
var _shift: float = 0.0            # desloca o caminhao para a direita (fracao da distancia) ao liberar a tela
var _shift_goal: float = 0.0
var _zoom: float = 1.0
var _zoom_goal: float = 1.0
## T-271: area livre entre os paineis da garagem: o caminhao fica centrado nela e cabe na largura dela. 1.0 = tela toda.
var _frame_k: float = 1.0
var _frame_k_goal: float = 1.0
var _framed: bool = false          # a garagem chamou frame_area (paineis dos lados)
var _fit: float = 1.0
## Fracao da largura da tela que o caminhao (vista padrao, zoom 1) ocupa sem paineis; usada para caber na area livre.
const FRAME_REF: float = 0.5
## Vistas que mostram o caminhao inteiro de lado precisam de mais distancia para caber na area livre (T-271).
const VIEW_FIT: Dictionary = {"side": 1.22, "side_l": 1.22, "top": 1.1}
## Vista atual ("default", "front", "side", "rear", "roof", "wheel", "hero", "inside").
var view: String = "default"
## T-391: "ver por dentro" (camera dentro da cabine, com as pecas de interior mostradas).
var interior := GarageInterior.new()
## Rodas girando ("Ver em movimento"). Desliga ao trocar de vista.
var wheel_spin: bool = false
## Previa da garagem (T-171): peca/cor temporaria mostrada no caminhao sem mexer no perfil. null = sem previa.
var preview: GaragePreview
## Altura (m) do que o caminhao pisa: topo da plataforma giratoria do galpao (0 sem galpao). T-171: antes o
## caminhao nascia em y = 0 (piso) e os pneus afundavam 10 cm dentro da plataforma.
var floor_y: float = 0.0
## T-368: Oyassan walking around the hall (null with --no-mechanic or without the model) and the point he looks at (the truck).
var mechanic: GarageMechanic
var truck_look: Node3D
## T-392: workshop props around the turntable (tool wall, bench, shelf, clock with the real time...). null with --no-props.
var decor: PropDecor
var _roof: MeshInstance3D                           # T-405: ceiling slab of the hall (hidden when the camera passes above it)
## T-522: the hall is loaded: the chrome turned up reflects it (ChromeHall) instead of the matcap patch glued to the camera.
var in_hall: bool = false
static var _wheel_bottom_cache: Dictionary = {}     # caminho do .glb -> ponto mais baixo dos pneus (m)


func _ready() -> void:
	WorldEnv.create(self, true)
	var hall: PackedScene = load(HALL_PATH) as PackedScene if ResourceLoader.exists(HALL_PATH) else null
	if hall != null:                                  # galpao industrial (blender/scripts/build_garage_env.py)
		var h: Node3D = hall.instantiate() as Node3D
		add_child(h)
		floor_y = platform_top(h)
		in_hall = true
		_roof = find_roof(h)
		no_panel_shadow(h)                            # T-526
		decor = PropDecor.make(self, "garage", int(get_node("/root/Settings").quality))   # T-392
	for n in get_children():
		if n is WorldEnvironment:
			_env = (n as WorldEnvironment).environment
	_studio_lights()
	_spawn_truck()
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.make_current()
	_apply_goal(true)
	refresh_truck()
	_spawn_mechanic()


## Luz de estudio: principal branca de cima/frente (com sombra quando a qualidade permite), recorte rosa atras
## (o neon do galpao) e preenchimento branco quente do outro lado. Poucas luzes para caber no celular.
func _studio_lights() -> void:
	var q: int = int(get_node("/root/Settings").quality)
	var key := SpotLight3D.new()
	key.position = Vector3(9, 12, 4)
	key.look_at_from_position(key.position, Vector3(0, 1, -6), Vector3.UP)
	key.spot_range = 40.0
	key.spot_angle = 42.0
	key.light_energy = 5.0
	key.light_color = Color(1.0, 0.98, 0.95)
	key.shadow_enabled = q >= 1
	add_child(key)
	_key = key
	var rim := OmniLight3D.new()
	rim.position = Vector3(-6, 5, -16)
	rim.omni_range = 16.0
	rim.light_energy = 1.5
	rim.light_color = UiTheme.PINK
	add_child(rim)
	_rim = rim
	var fill := OmniLight3D.new()
	fill.position = Vector3(-9, 4, 3)
	fill.omni_range = 18.0
	fill.light_energy = 1.1
	fill.light_color = Color("#fff1e2")              # antes ciano (#9fd8ff): deixava o cromo azulado
	add_child(fill)
	_fill = fill


## T-368: Oyassan on a ring around the turntable; the head looks at a point over the middle of the truck.
func _spawn_mechanic() -> void:
	if not MechanicActor.available() or OS.get_cmdline_user_args().has("--no-mechanic"):
		return
	truck_look = Node3D.new()
	truck_look.name = "TruckLook"
	truck_look.position = Vector3(0.0, 1.7, -6.0)
	add_child(truck_look)
	mechanic = GarageMechanic.new()
	mechanic.camera = cam
	mechanic.truck = truck_look
	add_child(mechanic)
	mechanic.watch = truck_look


## T-493: caminhao de OUTRA vaga mostrado na plataforma (FleetOps.view: body, cab, installed, paint, cab_paint, decals).
## Vazio = o caminhao do perfil (o principal), como sempre. So visual: o perfil nao muda.
var fleet_view: Dictionary = {}


func set_fleet_view(v: Dictionary) -> void:
	if JSON.stringify(v) == JSON.stringify(fleet_view):
		return
	fleet_view = v
	refresh_truck()


func _shown_body(prof: Dictionary) -> String:
	return String(fleet_view["body"]) if not fleet_view.is_empty() else String(prof.get("body", "base"))


func _shown_cab(prof: Dictionary) -> String:
	return CabCatalog.normalize(fleet_view["cab"] if not fleet_view.is_empty() else prof.get("cab", ""))


func _spawn_truck() -> void:
	truck = TruckNode.new()
	var prof: Dictionary = get_node("/root/GameState").profile
	truck.body_kind = _shown_body(prof)
	truck.cab_kind = _shown_cab(prof)
	truck.chrome_mode = "day" if day else chrome
	truck.chrome_hall = in_hall                          # T-522
	add_child(truck)
	truck.position.y = floor_y - wheel_bottom(truck)   # pneus apoiados SOBRE a plataforma (T-171)
	truck.set_lights_on(true, day)
	truck.set_light_pattern(String(prof.get("light_pattern", "steady")))


## Previa dia/noite: luz do galpao, cromo (matcap dia/estudio) e luzes do caminhao. De dia as luzinhas ficam
## acesas mas fracas; a noite brilham com o padrao escolhido.
func set_daytime(on: bool) -> void:
	day = on
	if _env != null:
		_env.background_color = Color("#bcd5ee") if on else Color("#07080d")
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if on else Environment.AMBIENT_SOURCE_SKY
		_env.ambient_light_color = Color(0.85, 0.9, 1.0)
		_env.ambient_light_energy = 1.0 if on else 0.45
	if _key != null:
		_key.light_energy = 8.5 if on else 5.0
	if _rim != null:
		_rim.light_energy = 0.8 if on else 1.5
	if _fill != null:
		_fill.light_energy = 1.8 if on else 1.1
	if decor != null:
		decor.set_daytime(on)
	_respawn()


## Troca a carroceria do caminhao mostrado (recria o no e reaplica pecas e tinta).
func set_body(kind: String) -> void:
	get_node("/root/GameState").profile["body"] = kind
	_respawn()


## Troca a cabine do caminhao mostrado.
func set_cab(kind: String) -> void:
	get_node("/root/GameState").profile["cab"] = CabCatalog.normalize(kind)
	_respawn()


func _respawn() -> void:
	if truck != null:
		truck.queue_free()
	_spawn_truck()
	refresh_truck()


## T-405: true when the camera at height `cam_y` is above the roof slab of the hall (so the slab must not be drawn).
static func roof_hidden(cam_y: float) -> bool:
	return cam_y > ROOF_HIDE_Y


## T-405: the mesh of the hall made of the "roof" material (the slab), or null.
static func find_roof(hall: Node) -> MeshInstance3D:
	for n in hall.find_children("*", "MeshInstance3D", true, false):
		if String(n.name).contains(ROOF_MESH_HINT):
			return n as MeshInstance3D
	return null


## T-526: the ceiling LED panels do not cast shadows (the invisible studio key light is not blocked by a ceiling fixture).
static func no_panel_shadow(hall: Node) -> void:
	for n in hall.find_children("*", "MeshInstance3D", true, false):
		if String(n.name).contains(LED_PANEL_HINT):
			(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Topo da plataforma giratoria do galpao `hall` (m). Sem a malha, PLATFORM_TOP_FALLBACK.
static func platform_top(hall: Node) -> float:
	var top: float = TruckGround.top_of(hall, PLATFORM_MESH)
	return top if top > -INF else PLATFORM_TOP_FALLBACK


## Ponto mais baixo dos pneus do caminhao (m, no espaco dele; os .glb atuais dao 0). Medido uma vez por modelo.
static func wheel_bottom(t: TruckNode) -> float:
	if t == null or t.model == null:
		return 0.0
	var key: String = TruckNode.model_path(t.body_kind, t.cab_kind)
	if not _wheel_bottom_cache.has(key):
		_wheel_bottom_cache[key] = TruckGround.wheel_bottom(t.model)
	return float(_wheel_bottom_cache[key])


## Monta o caminhao como esta no perfil; com previa ativa, com a peca/cor da previa (o perfil nao muda).
## T-273: se o perfil mudou de carga/cabine (troca na garagem, perfil vindo do servidor), recria o caminhao antes.
func refresh_truck() -> void:
	var gs: Node = get_node("/root/GameState")
	if truck == null or truck.body_kind != _shown_body(gs.profile) or truck.cab_kind != _shown_cab(gs.profile):
		if truck != null:
			truck.queue_free()
		_spawn_truck()
	if not fleet_view.is_empty():
		_show_fleet_truck(gs)
		return
	var shown: Array[PartDef] = preview.loadout(gs) if preview != null else gs.installed_part_defs()
	truck.apply_loadout(shown, preview.styles(gs) if preview != null else gs.part_styles())   # T-282: posicao em previa
	if view == "inside":                                 # T-391: a cabine por dentro acompanha a previa e a troca de caminhao
		_refresh_interior(shown)
	var col: Color = preview.paint(gs) if preview != null else Color(gs.paint_of("body"))
	var cab_col: Color = preview.cab_paint(gs) if preview != null else Color(gs.paint_of("cab"))
	truck.set_paint_colors(col, cab_col)                 # T-273: cabine e carga com cores proprias
	truck.apply_decals(gs.profile.get("decals", []) as Array)
	# pecas quebradas/amassadas do perfil (a peca da previa ainda nao comprada aparece nova)
	for d in shown:
		if not (gs.profile["owned"] as Dictionary).has(String(d.id)):
			continue
		var own: Dictionary = gs.profile["owned"][String(d.id)]
		var st: String = "broken" if bool(own["broken"]) else ("dent" if d.durability > 0.0 and float(own["dur"]) < d.durability * 0.6 else "ok")
		truck.set_part_state(String(d.id), st)


## T-493: monta o caminhao de outra vaga (pecas que o jogador ainda tem, cores e adesivos dele, dano das pecas).
func _show_fleet_truck(gs: Node) -> void:
	var shown: Array[PartDef] = []
	var inst: Dictionary = fleet_view.get("installed", {}) as Dictionary
	for slot in inst:
		var d: PartDef = gs.part(String(inst[slot]))
		if d != null:
			shown.append(d)
	truck.apply_loadout(shown, gs.part_styles())
	truck.set_paint_colors(Color(String(fleet_view.get("paint", ProfileBuilds.DEFAULT_PAINT))),
			Color(String(fleet_view.get("cab_paint", ProfileBuilds.DEFAULT_PAINT))))
	truck.apply_decals(fleet_view.get("decals", []) as Array)
	for d in shown:
		var own: Dictionary = (gs.profile["owned"] as Dictionary).get(String(d.id), {}) as Dictionary
		if own.is_empty():
			continue
		var st: String = "broken" if bool(own.get("broken", false)) else ("dent" if d.durability > 0.0 and float(own.get("dur", 0.0)) < d.durability * 0.6 else "ok")
		truck.set_part_state(String(d.id), st)


func focus_slot(slot: String) -> void:
	var key: String = String(SLOT_FOCUS.get(slot, "default"))
	_goal = FOCUS[key]
	_set_view(key)


## Vista pedida pelos botoes da garagem: "default", "front", "side", "rear", "roof" ou "wheel".
func focus_view(v: String) -> void:
	_goal = FOCUS.get(v, FOCUS["default"])
	_set_view(v if FOCUS.has(v) else "default")


## Layout da garagem: os paineis laterais sao de vidro; o caminhao fica no centro, grande (~60% da largura).
func set_layout(right_panel_open: bool) -> void:
	_shift_goal = 0.0 if right_panel_open else 0.12
	_zoom_goal = 1.0


## T-271: enquadra o caminhao na area livre entre os paineis. `center_frac` = centro da area em relacao ao centro da
## tela (-1 = borda esquerda, +1 = borda direita); `width_frac` = largura da area / largura da tela. Nao mexe no zoom
## do jogador (roda do mouse / pinca).
func frame_area(center_frac: float, width_frac: float) -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var aspect: float = vs.x / maxf(vs.y, 1.0)
	_shift_goal = center_frac * tan(deg_to_rad(cam.fov if cam != null else 42.0) * 0.5) * aspect
	_frame_k_goal = clampf(FRAME_REF / maxf(width_frac, 0.05), 0.8, 1.7)
	_framed = true


## Aproximacao fixa da camera (1.0 = normal; menor = mais perto). Usada nas capturas de depuracao.
func set_zoom(z: float) -> void:
	_zoom_goal = clampf(z, 0.2, 3.0)


## Enquadramento de vitrine da tela inicial: 3/4 frontal baixo, caminhao deslocado para a direita
## (o menu fica a esquerda), girando bem devagar.
func focus_hero(shift: float = 0.22, dist: float = 15.5) -> void:
	_goal = {"target": Vector3(-1.0, 1.6, -6.8), "dist": dist, "az": 36.0, "el": 5.0}
	_shift_goal = shift
	_zoom_goal = 1.0
	_set_view("hero")


func focus_default() -> void:
	_goal = FOCUS["default"]
	_set_view("default")


## Troca de vista: desliga o giro das rodas (o jogador liga de novo se quiser).
func _set_view(v: String) -> void:
	_seek = true
	if v != view:
		set_wheel_spin(false)
	if view == "inside" and v != "inside":
		interior.leave(cam)
	view = v
	if v == "inside":                                   # T-391
		var gs: Node = get_node("/root/GameState")
		_refresh_interior(preview.loadout(gs) if preview != null else gs.installed_part_defs())
		interior.enter(cam)
	view_changed.emit(v)


## T-391: monta (ou reaproveita) a cabine por dentro com as pecas de interior mostradas.
func _refresh_interior(shown: Array) -> void:
	interior.refresh(truck, InteriorParts.fit_of_defs(shown), _env, int(get_node("/root/Settings").quality))


## Liga/desliga o giro das rodas ("Ver em movimento").
func set_wheel_spin(on: bool) -> void:
	if on == wheel_spin:
		return
	wheel_spin = on
	wheel_spin_changed.emit(on)


func toggle_wheel_spin() -> void:
	set_wheel_spin(not wheel_spin)


func _apply_goal(snap: bool = false) -> void:
	if snap:
		_target = _goal["target"]
		_dist = float(_goal["dist"])
		_az = float(_goal["az"])
		_el = float(_goal["el"])


## Rodas (e calotas/rodas da loja) girando devagar so com "Ver em movimento" ligado (sem custo parado).
func spin_wheels(delta: float) -> void:
	if wheel_spin and truck != null:
		truck.animate(WHEEL_VIEW_SPEED, delta)


## true se o ponto da tela (coordenadas da viewport) cai sobre uma roda do caminhao.
func wheel_at(screen_pos: Vector2) -> bool:
	if truck == null or cam == null or not cam.is_inside_tree():
		return false
	var w: TruckWheels = truck.wheels
	for i in w.wheels.size():
		var n: Node3D = w.wheels[i]
		if not is_instance_valid(n) or not n.is_inside_tree() or cam.is_position_behind(n.global_position):
			continue
		var c: Vector2 = cam.unproject_position(n.global_position)
		var edge: Vector2 = cam.unproject_position(n.global_position + cam.global_transform.basis.y * w.radii[i])
		if c.distance_to(screen_pos) <= maxf(c.distance_to(edge) * 1.25, 14.0):
			return true
	return false


func _process(delta: float) -> void:
	spin_wheels(delta)
	if view == "inside" and interior.active:             # T-391: camera dentro da cabine
		interior.update(delta, cam, not day)
		return
	var k: float = 1.0 - exp(-4.0 * delta)
	_target = _target.lerp(_goal["target"], k)
	_dist = lerpf(_dist, float(_goal["dist"]), k)
	if not _dragging:
		# inercia curta do arrasto; depois disso a camera so vai ao angulo da vista (nunca gira sozinha)
		var decay: float = exp(-delta / INERTIA_TIME)
		_az_vel *= decay
		_el_vel *= decay
		if absf(_az_vel) < 4.0:
			_az_vel = 0.0
		if absf(_el_vel) < 4.0:
			_el_vel = 0.0
		_az += _az_vel * delta
		_el = clampf(_el + _el_vel * delta, EL_MIN, EL_MAX)
		if _seek and _az_vel == 0.0 and _el_vel == 0.0:
			_az = lerpf(_az, float(_goal["az"]), k * 0.6)
			_el = lerpf(_el, float(_goal["el"]), k * 0.6)
			if absf(_az - float(_goal["az"])) < 0.05 and absf(_el - float(_goal["el"])) < 0.05:
				_seek = false
	var a: float = deg_to_rad(_az)
	var e: float = deg_to_rad(_el)
	var dir := Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))
	_shift = lerpf(_shift, _shift_goal, k)
	_zoom = lerpf(_zoom, _zoom_goal, k)
	_frame_k = lerpf(_frame_k, _frame_k_goal, k)
	# modelos mais longos/curtos: recua a camera e acompanha o centro (partes da frente andam junto com o comprimento)
	var len_d: float = float(TruckNode.LENGTH_DELTA.get(truck.body_kind, 0.0))
	if mechanic != null:                              # T-368: his path follows the truck's length
		mechanic.set_length_delta(len_d)
		truck_look.position.z = GarageMechanic.TRUCK_MID_Z - len_d * 0.5
	var tg: Vector3 = _target
	tg.z -= len_d * clampf(-_target.z / 11.5, 0.0, 1.0)
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var aspect_k: float = clampf(REF_ASPECT / maxf(vs.x / maxf(vs.y, 1.0), 0.1), 0.8, 1.15)
	_fit = lerpf(_fit, float(VIEW_FIT.get(view, 1.0)) if _framed else 1.0, k)
	var reach: float = _dist * _zoom * _frame_k * _fit * aspect_k * (1.0 + len_d * 0.04)
	cam.global_position = tg + dir * reach
	if decor != null:                                 # T-392: never inside a prop (low camera next to the tool wall)
		cam.global_position.y = maxf(cam.global_position.y, decor.clear_height(cam.global_position))
	cam.look_at(tg, Vector3.UP)
	cam.global_position -= cam.global_transform.basis.x * (_shift * reach)
	if _roof != null:                                 # T-405: camera above the roof = roof off (no black screen)
		_roof.visible = not roof_hidden(cam.global_position.y)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_press(event.pressed, event.position)
	elif event is InputEventScreenTouch:
		_touch(event)
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_zoom_goal = clampf(_zoom_goal * (0.9 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), ZOOM_MIN, ZOOM_MAX)
	elif event is InputEventScreenDrag:
		_touches[event.index] = event.position
		if _touches.size() >= 2:
			_pinch_update()
		elif _dragging:
			_rotate(event.relative, event.velocity)
	elif event is InputEventMouseMotion and _dragging:
		_rotate(event.relative, event.velocity)


func _rotate(rel: Vector2, vel: Vector2) -> void:
	_moved += rel.length()
	if view == "inside":                                # T-391: arrastar vira a cabeca dentro da cabine
		interior.turn(rel)
		return
	_az -= rel.x * 0.4
	_el = clampf(_el + rel.y * 0.3, EL_MIN, EL_MAX)
	_az_vel = clampf(-vel.x * 0.4, -MAX_SPIN, MAX_SPIN)
	_el_vel = clampf(vel.y * 0.3, -MAX_SPIN, MAX_SPIN)


func _touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touches[event.index] = event.position
	else:
		_touches.erase(event.index)
	_pinch_dist = 0.0
	if _touches.size() >= 2:
		_dragging = false
		_az_vel = 0.0
		_el_vel = 0.0
		_pinch_dist = _pinch_span()
	elif not event.pressed and _touches.size() == 1:
		_dragging = false      # sobrou um dedo depois da pinca: so volta a girar num novo toque
	else:
		_press(event.pressed, event.position)


func _pinch_span() -> float:
	var pts: Array = _touches.values()
	return (pts[0] as Vector2).distance_to(pts[1] as Vector2)


func _pinch_update() -> void:
	var d: float = _pinch_span()
	if _pinch_dist > 1.0 and d > 1.0:
		_zoom_goal = clampf(_zoom_goal * _pinch_dist / d, ZOOM_MIN, ZOOM_MAX)
	_pinch_dist = d


## Arrastar gira a camera; um toque curto (sem arrastar) sobre uma roda liga/desliga o giro dela.
func _press(pressed: bool, pos: Vector2) -> void:
	_dragging = pressed
	if pressed:
		_seek = false
		_az_vel = 0.0
		_el_vel = 0.0
		_press_pos = pos
		_moved = 0.0
	elif _moved < 10.0 and wheel_at(pos):
		toggle_wheel_spin()
