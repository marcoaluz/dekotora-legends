class_name SceneFader
extends CanvasLayer
## Every scene change of the game goes through here: `SceneFader.go(get_tree(), "res://...tscn")`. It lives at the
## root of the tree (survives the change) and frees itself at the end.
## T-208: the new scene is read in a thread; `prefetch()` starts that read earlier (the menu asks for the race, so
## Continue finds it read). T-445: no sub-threads; the race build (one long _ready) reports how far it is through
## `progress()`, which draws one frame of the loading screen right there (RenderingServer.force_draw).
## T-473: the scene AND the extra resources (the rival's portrait) are read by a LoadJob with real progress; the
## loading screen (scenes/ui/TelaCarregamento.tscn, LoadingScreen) appears only if the wait passes 0,3 s
## (LoadPlan.SHOW_AFTER_S: quick changes just fade), then stays at least 0,6 s (MIN_SHOWN_S). A scene that cannot be
## loaded is reported on the screen and the game stays where it was (never hangs).

const FADE_S: float = 0.18
const SCREEN_SCENE := "res://scenes/ui/TelaCarregamento.tscn"
## Heavy scenes (the build takes seconds): black cover from the click, like the duel opening.
const HEAVY: Array[String] = ["res://scenes/race/race3d.tscn"]
const PROGRESS_DRAW_MS: int = 200
const ERROR_HOLD_S: float = 1.6
const STAGED_MAX_S: float = 120.0               # T-462: a staged build longer than this opens anyway

static var _requested: Dictionary = {}          # path -> true: background read asked and not used yet

var _cover: Control
var _screen: LoadingScreen
var _job: LoadJob
var _kind: LoadPlan.Kind = LoadPlan.Kind.OTHER
var _phase: LoadPlan.Phase = LoadPlan.Phase.READ
var _go_ms: int = 0
var _read_f: float = 0.0
var _progress: float = 0.0                      # build progress reported by the scene (0..1)
var _drawn_ms: int = 0
var _had_3d: bool = false                       # root viewport 3D switch before the read (restored for the new scene)
static var _shot_done: bool = false     # debug print: only the first real change


static func go(tree: SceneTree, path: String) -> void:
	if tree.root.has_node("SceneFader"):           # a change is already running
		return
	LoadClock.go()                                 # T-208: stopwatch from the click to the 1st frame (LOAD_T208)
	var f := SceneFader.new()
	f.name = "SceneFader"
	f.layer = 100
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(f)
	f._run(path)


## T-208: starts reading `path` in the background (no frozen screen); the next go() for it uses the result.
## T-445: WITHOUT sub-threads (with them any load() of the main thread waited for the whole race: 15 s on the PC).
static func prefetch(path: String) -> void:
	if _requested.has(path) or ResourceLoader.has_cached(path):
		return
	if ResourceLoader.load_threaded_request(path, "PackedScene", false) == OK:
		_requested[path] = true


## T-445: the heavy scene being built tells how far it is (0..1). The build runs inside one _ready (nothing is drawn
## until it returns), so this draws one frame of the loading screen right here. Only the screen is drawn: call it
## BEFORE the scene makes its camera. No fader (tests, --goto from a script) = nothing happens.
static func progress(tree: SceneTree, fraction: float) -> void:
	var f: SceneFader = tree.root.get_node_or_null("SceneFader") as SceneFader if tree != null else null
	if f != null:
		f._show_progress(fraction)


## T-462: a scene built in steps (StagedBuild: the main loop runs between them) reports its progress here; nothing is
## forced, the loading screen keeps animating by itself. No fader = nothing happens.
static func report(tree: SceneTree, fraction: float) -> void:
	var f: SceneFader = tree.root.get_node_or_null("SceneFader") as SceneFader if tree != null else null
	if f != null:
		f._phase = LoadPlan.Phase.BUILD
		f._progress = maxf(f._progress, clampf(fraction, 0.0, 1.0))


## T-445: the background read of `path` is over (or was never asked for).
static func prefetch_done(path: String) -> bool:
	return not _requested.has(path) or ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS


func _elapsed_s(now_ms: int) -> float:
	return float(now_ms - _go_ms) / 1000.0


## Inside the scene's _ready: only modulates/positions change, then one forced frame (at most every PROGRESS_DRAW_MS).
func _show_progress(fraction: float) -> void:
	_phase = LoadPlan.Phase.BUILD
	_progress = maxf(_progress, clampf(fraction, 0.0, 1.0))
	if _screen == null:
		return
	var now: int = Time.get_ticks_msec()
	var first: bool = not _screen.revealed and LoadPlan.should_show(_elapsed_s(now))
	if first:
		_screen.reveal(true)
	elif not _screen.revealed or now - _drawn_ms < PROGRESS_DRAW_MS:
		return
	if first:
		print("LOAD_T473 tela apareceu na montagem: %d ms" % (now - _go_ms))
	_screen.reveal(true)                           # a fade-in tween cannot run in here: full alpha now
	_drawn_ms = now
	_screen.show_state(LoadPlan.state_at(_kind, _phase, _progress), LoadPlan.overall(_kind, 1.0, _progress))
	if DisplayServer.get_name() != "headless" and DisplayServer.window_can_draw():
		var vp: Viewport = get_viewport()
		var hide_3d: bool = vp.get_camera_3d() != null and not vp.disable_3d   # half-built 3D under an opaque screen:
		if hide_3d:                                                            # draw only the 2D screen (cheap, no
			vp.disable_3d = true                                               # shader compile moved in here)
		RenderingServer.force_draw(true, 0.0)
		_debug_shot()
		if hide_3d:
			vp.disable_3d = false


## Debug: `-- --loading-shot=ABS.png` saves the loading screen of a REAL change once it passes 50 % (T-473 prints).
func _debug_shot() -> void:
	if _shot_done or _screen.fraction < 0.5:
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--loading-shot="):
			_shot_done = true
			get_viewport().get_texture().get_image().save_png(a.substr(15))
			print("CAPTURA: ", a.substr(15))


func _run(path: String) -> void:
	_go_ms = Time.get_ticks_msec()
	_kind = LoadPlan.kind_of(path)
	_cover = ColorRect.new()
	(_cover as ColorRect).color = Color.BLACK if path in HEAVY else UiTheme.NIGHT
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_STOP    # no clicks during the change
	_cover.modulate.a = 0.0
	add_child(_cover)
	var net: Node = get_tree().root.get_node_or_null("Net")
	var info: Dictionary = LoadPlan.info_for(path, get_tree().root.get_node_or_null("GameState"),
			net != null and bool(net.get("online")))
	_screen = _make_screen(info)
	_warm_voices(info)                             # T-461: the race's voices read in the background with the scene
	_job = LoadJob.new()
	var portrait: String = String(info.get("portrait", ""))
	_job.start(PackedStringArray([path, portrait]), PackedFloat32Array([1.0, 0.15]))
	_requested.erase(path)                         # the job owns the background read now
	var tw: Tween = create_tween()
	tw.tween_property(_cover, "modulate:a", 1.0, FADE_S)
	await tw.finished
	LoadClock.mark("fader_escuro")
	_had_3d = get_viewport().disable_3d
	get_viewport().disable_3d = true               # the old scene is behind an opaque cover: no 3D render while reading
	_read_f = _job.poll()
	while not _job.done():
		await get_tree().process_frame
		_read_f = _job.poll()
	LoadClock.mark("cena_lida")
	var packed: PackedScene = _job.resource(path) as PackedScene
	if packed == null:
		await _fail(path)
		return
	if _screen != null and portrait != "":
		_screen.set_portrait(_job.resource(portrait) as Texture2D)
	if _screen != null and not _screen.revealed and path in HEAVY:
		# the race build takes seconds (it passes 0,3 s for sure): show the screen now, while tweens still run,
		# instead of a black cover until the first progress() after 0,3 s (that was ~1,4 s of black on the PC)
		print("LOAD_T473 tela apareceu antes da montagem: %d ms" % (Time.get_ticks_msec() - _go_ms))
		_screen.reveal(false)
		await get_tree().create_timer(LoadingScreen.FADE_IN_S, true).timeout
	await get_tree().process_frame                 # the portrait is drawn once before the build blocks the loop
	_phase = LoadPlan.Phase.BUILD
	get_viewport().disable_3d = _had_3d
	UiScale.apply(get_tree(), path)                # T-586: the new scene is built already at its UI size
	get_tree().change_scene_to_packed(packed)
	await get_tree().process_frame
	await _wait_staged_build()
	LoadClock.mark("cena_montada")
	await get_tree().process_frame
	_phase = LoadPlan.Phase.DONE
	if _screen != null and _screen.revealed:
		_screen.show_state(LoadPlan.state_at(_kind, _phase, 1.0), 1.0)
		var hold: float = maxf(LoadPlan.hold_left(_screen.shown_s()), LoadPlan.READY_HOLD_S)
		await get_tree().create_timer(hold, true).timeout
	print("LOAD_T473 %s: total %d ms, tela %s" % [path.get_file(), Time.get_ticks_msec() - _go_ms,
			"%.2f s" % _screen.shown_s() if _screen != null and _screen.revealed else "nao apareceu (rapido)"])
	_job.release()
	await _fade_all()


## T-462: the new scene may build in steps (`is_building()`): wait for it with the screen animating; never forever.
func _wait_staged_build() -> void:
	var t0: int = Time.get_ticks_msec()
	while true:
		var cs: Node = get_tree().current_scene
		if cs == null or not cs.has_method("is_building") or not bool(cs.call("is_building")):
			return
		if Time.get_ticks_msec() - t0 > int(STAGED_MAX_S * 1000.0):
			push_warning("LOAD_T462 montagem em etapas passou de %.0f s: abrindo assim mesmo" % STAGED_MAX_S)
			return
		await get_tree().process_frame


## The scene could not be read: say so on the screen, stay on the current scene, never hang.
func _fail(path: String) -> void:
	push_error("LOAD_T473 nao foi possivel carregar a cena %s (falhou: %s)" % [path, ", ".join(_job.failed)])
	_phase = LoadPlan.Phase.DONE
	get_viewport().disable_3d = _had_3d             # back to the scene we never left
	if _screen != null:
		_screen.show_state(LoadPlan.states(_kind, false).size() - 1, _read_f)
		_screen.reveal(false)
		await get_tree().create_timer(ERROR_HOLD_S, true).timeout
	await _fade_all()


## T-461: going to a race, the player's voice (voice button) and the rival's (opening, race lines) are read in the
## background into the VoiceCache, so no line is read from the disk in the middle of the race.
func _warm_voices(info: Dictionary) -> void:
	var vc: VoiceCache = VoiceCache.of()
	if vc == null or int(info.get("kind", -1)) != LoadPlan.Kind.RACE:
		return
	var ids: Array[String] = []
	var gs: Node = get_tree().root.get_node_or_null("GameState")
	if gs != null and gs.has_method("player_voice"):
		ids.append(String(gs.call("player_voice")))
	if String(info.get("voice", "")) != "":
		ids.append(String(info["voice"]))
	vc.warm(ids)


func _fade_all() -> void:
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(_cover, "modulate:a", 0.0, FADE_S * 1.5)
	if _screen != null and _screen.revealed:
		_screen.fade_out(FADE_S * 1.5)
	await tw.finished
	queue_free()


func _make_screen(info: Dictionary) -> LoadingScreen:
	var ps: PackedScene = load(SCREEN_SCENE) as PackedScene
	var s: LoadingScreen = ps.instantiate() as LoadingScreen if ps != null else null
	if s == null:
		push_warning("LOAD_T473 tela de carregamento ausente: so o escurecer")
		return null
	add_child(s)
	s.setup(info)
	return s


func _process(_delta: float) -> void:
	if _phase == LoadPlan.Phase.BUILD and _screen != null and _screen.revealed:   # T-462: staged build (loop running)
		_screen.show_state(LoadPlan.state_at(_kind, _phase, _progress), LoadPlan.overall(_kind, 1.0, _progress))
		return
	if _phase != LoadPlan.Phase.READ or _job == null or _screen == null:
		return
	if not _screen.revealed and LoadPlan.should_show(_elapsed_s(Time.get_ticks_msec())):
		print("LOAD_T473 tela apareceu na leitura: %d ms" % (Time.get_ticks_msec() - _go_ms))
		_screen.reveal(false)
	_screen.show_state(LoadPlan.state_at(_kind, _phase, 0.0), LoadPlan.overall(_kind, _read_f, 0.0))
