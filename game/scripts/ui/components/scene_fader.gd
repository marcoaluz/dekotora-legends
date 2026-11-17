class_name SceneFader
extends CanvasLayer
## Transicao suave entre telas: escurece, troca a cena e clareia de novo. Fica na raiz da arvore
## (sobrevive a troca de cena) e se apaga sozinho no fim. Uso: `SceneFader.go(get_tree(), "res://...tscn")`.
## T-208: a cena nova e lida numa thread (ResourceLoader.load_threaded_request) enquanto a tela escura mostra a
## neblina roxa da abertura (LoadingFog) se a leitura passar de FOG_AFTER_S; `prefetch()` comeca a leitura antes
## (o menu principal pede a corrida em segundo plano, entao o clique em Continuar ja encontra a cena lida).

const FADE_S: float = 0.18
const FOG_AFTER_S: float = 0.2
const FOG_IN_S: float = 0.35
## Cenas pesadas (montar leva segundos e a tela congela): fundo preto e neblina desde o clique, igual a abertura.
const HEAVY: Array[String] = ["res://scenes/race/race3d.tscn"]
## T-445: a corrida e montada num _ready so (segundos no celular, tela parada). `progress()` redesenha a tela de
## carregamento no meio da montagem (neblina andando + barra fina), no maximo a cada PROGRESS_DRAW_MS.
const PROGRESS_DRAW_MS: int = 200
const BAR_H: float = 3.0

static var _requested: Dictionary = {}          # path -> true: leitura em segundo plano pedida e ainda nao usada

var _root: Control
var _fog: Control
var _fog_a: float = 0.0
var _wait: float = -1.0                         # s esperando a leitura (-1 = nao esta esperando)
var _bar: Control                               # T-445: barra de progresso da montagem (so nas cenas pesadas)
var _progress: float = 0.0
var _drawn_ms: int = 0


static func go(tree: SceneTree, path: String) -> void:
	if tree.root.has_node("SceneFader"):           # ja tem uma transicao em andamento
		return
	LoadClock.go()                                 # T-208: cronometro do clique ate o 1o quadro (LOAD_T208)
	var f := SceneFader.new()
	f.name = "SceneFader"
	f.layer = 100
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(f)
	f._run(path)


## T-208: comeca a ler `path` em segundo plano (sem travar a tela); o proximo go() para ela usa o resultado.
## T-445: SEM sub-threads. Com sub-threads, qualquer load() da thread principal durante a leitura (ex.: a tela da
## Campanha com o rival, 1 s depois de abrir o menu) esperava a corrida inteira: 15 s de tela parada no PC.
static func prefetch(path: String) -> void:
	if _requested.has(path) or ResourceLoader.has_cached(path):
		return
	if ResourceLoader.load_threaded_request(path, "PackedScene", false) == OK:
		_requested[path] = true


## T-445: the heavy scene being built tells how far it is (0..1). The build runs inside one _ready (nothing is drawn
## until it returns), so this draws one frame of the loading screen right here (fog moving + bar). Only the fader is
## drawn: call it BEFORE the scene makes its camera. No fader (tests, --goto) = nothing happens.
static func progress(tree: SceneTree, fraction: float) -> void:
	var f: SceneFader = tree.root.get_node_or_null("SceneFader") as SceneFader if tree != null else null
	if f != null:
		f._show_progress(fraction)


func _show_progress(fraction: float) -> void:
	_progress = maxf(_progress, clampf(fraction, 0.0, 1.0))
	var now: int = Time.get_ticks_msec()
	if _bar == null or now - _drawn_ms < PROGRESS_DRAW_MS:
		return
	_drawn_ms = now
	# Only positions here: a queue_redraw() / scale waits for the main loop (nothing would change on the screen).
	_bar.position.x = -_bar.size.x * (1.0 - _progress)            # the full line slides in from the left
	_fog.position.x = sin(float(now) / 1000.0 * 1.3) * 18.0      # the fog keeps drifting while the scene is built
	if DisplayServer.get_name() != "headless" and DisplayServer.window_can_draw():
		RenderingServer.force_draw(true, 0.0)


## T-445: the background read of `path` is over (or was never asked for).
static func prefetch_done(path: String) -> bool:
	return not _requested.has(path) or ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS


func _run(path: String) -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP     # bloqueia cliques durante a troca
	_root.modulate.a = 0.0
	add_child(_root)
	var heavy: bool = path in HEAVY
	if heavy:
		_fog_a = 1.0
	var rect := ColorRect.new()
	rect.color = Color.BLACK if heavy else UiTheme.NIGHT
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rect)
	_fog = Control.new()
	_fog.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fog.draw.connect(func() -> void: LoadingFog.draw_on(_fog, _fog.size, LoadingFog.now(), _fog_a))
	_root.add_child(_fog)
	if heavy:                                      # T-300: the game name in the corner of the loading screen
		var logo := ChromeLogo.new(0.42, false)
		logo.name = "LoadingLogo"
		logo.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		logo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		logo.grow_vertical = Control.GROW_DIRECTION_BEGIN
		logo.offset_right = -26.0
		logo.offset_bottom = -20.0
		_root.add_child(logo)
		_root.add_child(_bar_back())
		_bar = ColorRect.new()                         # T-445: progresso da montagem (a corrida chama progress())
		_bar.name = "LoadingBar"
		_bar.color = Color(UiTheme.GOLD, 0.85)
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bar.anchor_left = -1.0                        # one screen width, waiting off the screen at the left; drawn once
		_bar.anchor_top = 1.0                          # now, later only its position changes (_show_progress)
		_bar.anchor_bottom = 1.0
		_bar.offset_top = -BAR_H
		_root.add_child(_bar)
	var tw: Tween = create_tween()
	tw.tween_property(_root, "modulate:a", 1.0, FADE_S)
	await tw.finished
	LoadClock.mark("fader_escuro")
	var packed: PackedScene = null
	if not _requested.has(path) and not ResourceLoader.has_cached(path):
		prefetch(path)
	if _requested.has(path):
		_wait = 0.0
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		_requested.erase(path)
		packed = ResourceLoader.load_threaded_get(path) as PackedScene
		_wait = -1.0
	LoadClock.mark("cena_lida")
	if packed != null:
		get_tree().change_scene_to_packed(packed)
	else:
		get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2: Tween = create_tween()
	tw2.tween_property(_root, "modulate:a", 0.0, FADE_S * 1.5)
	await tw2.finished
	queue_free()


func _process(delta: float) -> void:
	if _wait >= 0.0:
		_wait += delta
		if _wait > FOG_AFTER_S:
			_fog_a = minf(_fog_a + delta / FOG_IN_S, 1.0)
	if _fog != null and _fog_a > 0.0:
		_fog.queue_redraw()


## T-445: the dim track of the progress line (bottom edge of the loading screen).
func _bar_back() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(1, 1, 1, 0.06)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	r.offset_top = -BAR_H
	return r
