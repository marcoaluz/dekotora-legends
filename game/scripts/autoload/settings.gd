extends Node
## Settings autoload: opcoes do jogador (controles, volumes, idioma). Salvas em user://settings.cfg.

const PATH := "user://settings.cfg"

var touch_scale: float = 1.0        # tamanho dos controles na tela (0.7 .. 1.3)
var touch_overlay: int = 0          # T-362: controles na tela 0 auto (so quando o ultimo dispositivo foi toque), 1 sempre, 2 nunca
var touch_lefty: bool = false       # T-362: canhoto (pedais na esquerda, setas na direita)
var touch_safe: bool = true         # T-362: controles respeitam a area segura (entalhe)
var touch_click: bool = false       # T-362: vibracao curta (15 ms) ao apertar um controle
var touch_cockpit: bool = true      # T-514: botao do volante (visao de dentro da cabine) nos controles na tela
var throttle_progressive: bool = false   # T-362: a altura do dedo no pedal da 50-100% do acelerador
var auto_throttle: bool = false     # T-465: acelerar automatico (offline para todos; online so VIP: AutoThrottle)
var _android_back: bool = false     # T-362: o "cancelar" que esta chegando veio do Voltar do Android (BackNav)
var hint_races: int = 0             # T-362: em quantas corridas a dica de controles ja apareceu (ControlsHint.SHOW_RACES)
var use_tilt: bool = false          # direcao por inclinacao (acelerometro)
var tilt_invert: bool = false
var music_volume: float = AudioMixDef.default_of("music_volume")     # T-463: factory values in data/audio/audio_mix.tres
var engine_volume: float = AudioMixDef.default_of("engine_volume")   # T-463: own slider (the engine used to follow the effects)
var sfx_volume: float = AudioMixDef.default_of("sfx_volume")
var audio_touched: Array[String] = []   # T-463: sliders the player moved (the others follow the factory value)
var language: String = "pt-BR"
var player_name: String = "Jogador"
var server_address: String = "127.0.0.1:24600"   # IP:porta do servidor (campo manual de depuracao)
var show_touch_controls: bool = false   # forca os botoes na tela (teste no PC)
var quality: int = 2                    # 0 baixa, 1 media, 2 alta, 3 ultra (so PC/Forward+; celular comeca em media)
var show_fps: bool = false
var fx_speed: bool = true               # linhas de velocidade, tremor, FOV e clarao do Passing
var fx_reflections: bool = true         # reflexo falso das luzes no asfalto (noite/fim de tarde)
var fx_trails: bool = true              # rastro das lanternas traseiras
var fx_rain: bool = false               # chuva (opcional)
var fx_impact: bool = true              # faiscas, pedacos de cromo, chacoalhada e fumaca/marcas dos pneus (T-141/T-144)
var menu_bg: String = "a"               # fundo da tela inicial: "a" posto a noite, "b" rodovia (T-138; MenuBackdrop)
var explorer_mode: bool = false         # T-181: camera livre (F1 / pausa) tambem fora da build de debug
var fx_life: bool = true                # T-189: vida do cenario (vento, passaros, insetos, vapor, transito contrario, pessoas, som ambiente)
var fx_motion_blur: bool = false        # T-189: borrao de velocidade (so Ultra; opcional)
var fx_reduce_flash: bool = false       # T-204: reduzir claroes (raio da abertura, saida de tunel): sem tela branca
var fx_reduce_shake: bool = false       # T-219: reduzir tremor da camera (tremores x TruckFeel.reduced_shake_scale, sem congelar)
var haptics: bool = true                # T-219: vibracao do celular (batidas, curva, freada)
var engine_sound: String = ""           # T-220/T-298: som do motor "" padrao (data/audio/engine_audio.tres) | loops | rec | synth | mix | old | el (T-404)
var race_cam: String = "standard"       # T-198: camera da corrida (RaceCamRig.IDS); a ultima escolhida
var race_cam_routes: Dictionary = {}    # T-198: rota -> camera usada nela da ultima vez
var mirror_mode: int = 0                # T-198: retrovisor 0 automatico (RaceCamView.mirror_auto_on), 1 ligado, 2 desligado
var cam_letterbox: bool = true          # T-198: faixas pretas da camera cinema
var cockpit_view: bool = false          # T-325: camera de dentro da cabine (1a pessoa); a ultima escolha (tecla F / botao)
var cockpit_sway: int = 0               # T-325: balanco da cabine 0 normal, 1 suave, 2 parado (Reduzir tremor = no maximo suave)
var perf_probe: bool = false            # T-289: medidor de desempenho (so na build de debug; PerfProbe)
var dev_unlock: bool = false            # modo de teste: dinheiro/Fama infinitos e tudo liberado (GameState.set_dev_unlock)
var creator_code_hash: String = ""      # T-314: hash do codigo do Modo Criador (CreatorGate; o codigo nunca e gravado)
var voice_volume: float = AudioMixDef.default_of("voice_volume")   # T-276: volume das falas (barramento Voice)
var voice_strong: bool = true           # T-276: "Falas fortes" (desligado = so as educadas, de respeito e confiantes)
var boss_difficulty: int = 1           # T-313: Campanha, chefes 0 facil, 1 normal, 2 dificil (BossTuning)
var combo_hud: bool = true              # T-321: combo de estilo na tela da corrida (o combo e o bonus contam mesmo escondido)
var fx_drama: bool = true               # T-321: pausa dramatica (T-594: so soco da camera e clarao na ultrapassagem; a corrida nao para)
var fx_reduce_all: bool = false         # T-606: "Reduzir efeitos" (corrida_cinematica): liga todas as chaves de efeito de uma vez
var fx_ui_reduce: bool = false          # T-328: reduzir efeitos da interface (sem tremor, piscar de neon, reflexo que passeia)
var ui_size: int = 0                    # T-586: tamanho da interface (UiScale.SIZES): 0 automatico (celular maior, PC 1.0)
var voice_subs: int = 1                 # T-309: legenda das falas 0 desligada, 1 portugues, 2 ingles (nunca japones na tela)
## T-309: idiomas da interface (game/data/i18n/<id>.json). pt-BR e o padrao.
const LANGUAGES: Array[String] = ["pt-BR", "en"]
## T-189: versao do arquivo de opcoes. Quem vinha de antes (sem a chave) e estava em Alta num PC com Forward+ sobe uma vez para Ultra.
const GRAPHICS_VERSION: int = 2


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # T-362: Esc / Voltar funcionam tambem na pausa
	InputDevice.start(OS.has_feature("mobile"))
	if OS.has_feature("mobile"):
		quality = 1
		fx_life = false                          # T-189: celular fica igual a antes; o jogador pode ligar
	elif UltraLook.available():
		quality = UltraLook.ULTRA                # T-189: PC com Forward+ comeca no Ultra
	load_settings()
	for a in OS.get_cmdline_user_args():          # depuracao: --quality=0|1|2|3 (nao grava)
		if a.begins_with("--quality="):
			quality = clampi(int(a.substr(10)), 0, 3)
		elif a == "--no-impact-fx":                   # depuracao: mede o custo das faiscas/fumaca (nao grava)
			fx_impact = false
		elif a == "--rain":                           # T-189 depuracao: chuva ligada/desligada (nao grava)
			fx_rain = true
		elif a == "--no-rain":
			fx_rain = false
		elif a == "--life=off":                       # T-189 depuracao: sem a vida do cenario (nao grava)
			fx_life = false
		elif a == "--life=on":
			fx_life = true
		elif a == "--motion-blur":
			fx_motion_blur = true
		elif a == "--no-motion-blur":
			fx_motion_blur = false
		elif a == "--reduce-flash":                   # T-204 depuracao: claroes reduzidos (nao grava)
			fx_reduce_flash = true
		elif a == "--reduce-shake":                   # T-219 depuracao: tremor reduzido (nao grava)
			fx_reduce_shake = true
		elif a == "--reduce-ui-fx":                   # T-328 depuracao: efeitos da interface reduzidos (nao grava)
			fx_ui_reduce = true
		elif a.begins_with("--lang="):                # T-309 depuracao/capturas: --lang=pt-BR|en
			set_language(a.substr(7))
		elif a.begins_with("--opt="):                 # T-362 depuracao/medidas: --opt=fx_speed=false (qualquer opcao; nao grava)
			var kv: PackedStringArray = a.substr(6).split("=")
			if kv.size() == 2 and kv[0] in self:
				var cur: Variant = get(kv[0])
				if cur is bool:
					set(kv[0], kv[1] == "true" or kv[1] == "1")
				elif cur is int:
					set(kv[0], int(kv[1]))
				elif cur is float:
					set(kv[0], float(kv[1]))
				elif cur is String:
					set(kv[0], kv[1])
	quality = UltraLook.clamp_quality(quality)    # Ultra so com Forward+ (celular: Compatibility -> Alta no maximo)
	UiScale.watch(get_tree())                     # T-586: menus e garagem maiores no celular (um ponto so)


## T-362: the last device used (keyboard/mouse, gamepad, touch) is known in every screen.
func _input(event: InputEvent) -> void:
	InputDevice.note(event)


## T-362: Esc = the VOLTAR button of the screen on top (BackNav). Screens that use Esc themselves handle it first.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		var android: bool = _android_back
		_android_back = false
		if BackNav.go_back(get_tree(), android) != "":
			get_viewport().set_input_as_handled()


## T-362: the Back button / gesture of Android (it no longer closes the game by itself). It goes in as a "cancel"
## like Esc, so a screen that uses cancel itself (garage preview) answers first; what is left reaches BackNav.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_android_back = true
		var ev := InputEventAction.new()
		ev.action = "ui_cancel"
		ev.pressed = true
		Input.parse_input_event(ev)
		get_tree().create_timer(0.25, true, false, true).timeout.connect(func() -> void: _android_back = false)


## Subtitle mode that matches a UI language (1 Portuguese, 2 English).
static func sub_for(lang: String) -> int:
	return 2 if lang == "en" else 1


## T-309: switch the UI language; the voice subtitle follows it (unless it is off). Returns true if it changed.
func set_language(lang: String, follow_subs: bool = true) -> bool:
	if not lang in LANGUAGES or lang == language:
		return false
	language = lang
	if follow_subs and voice_subs != 0:
		voice_subs = sub_for(lang)
	return true


func load_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	touch_scale = clampf(float(cfg.get_value("controls", "touch_scale", touch_scale)), 0.7, 1.3)
	touch_overlay = clampi(int(cfg.get_value("controls", "touch_overlay", touch_overlay)), 0, 2)
	touch_lefty = bool(cfg.get_value("controls", "touch_lefty", touch_lefty))
	touch_safe = bool(cfg.get_value("controls", "touch_safe", touch_safe))
	touch_click = bool(cfg.get_value("controls", "touch_click", touch_click))
	touch_cockpit = bool(cfg.get_value("controls", "touch_cockpit", touch_cockpit))
	throttle_progressive = bool(cfg.get_value("controls", "throttle_progressive", throttle_progressive))
	auto_throttle = bool(cfg.get_value("controls", "auto_throttle", auto_throttle))
	hint_races = maxi(int(cfg.get_value("controls", "hint_races", hint_races)), 0)
	use_tilt = bool(cfg.get_value("controls", "use_tilt", use_tilt))
	tilt_invert = bool(cfg.get_value("controls", "tilt_invert", tilt_invert))
	var vol: Dictionary = AudioMixDef.read_saved(cfg)              # T-463: untouched sliders follow the factory value
	for k in AudioMixDef.SLIDERS:
		set(k, float(vol[k]))
	audio_touched.assign(vol["touched"])
	engine_sound = String(cfg.get_value("audio", "engine_sound", engine_sound))
	voice_strong = bool(cfg.get_value("audio", "voice_strong", voice_strong))
	language = String(cfg.get_value("general", "language", language))
	if not language in LANGUAGES:
		language = LANGUAGES[0]
	if cfg.has_section_key("audio", "voice_subtitles"):          # T-309: 0 desligada, 1 portugues, 2 ingles
		voice_subs = clampi(int(cfg.get_value("audio", "voice_subtitles", voice_subs)), 0, 2)
	else:                                                        # antes: 0 desligada, 1-3 portugues (+ romaji/kanji)
		voice_subs = 0 if int(cfg.get_value("audio", "voice_subs", 1)) == 0 else sub_for(language)
	player_name = String(cfg.get_value("net", "player_name", player_name))
	server_address = String(cfg.get_value("net", "server_address", server_address))
	quality = clampi(int(cfg.get_value("graphics", "quality", quality)), 0, 3)
	if int(cfg.get_value("graphics", "version", 1)) < GRAPHICS_VERSION and quality == 2 and UltraLook.available():
		quality = UltraLook.ULTRA                    # T-189: Alta de antes vira Ultra uma vez no PC
	show_fps = bool(cfg.get_value("graphics", "show_fps", show_fps))
	fx_speed = bool(cfg.get_value("graphics", "fx_speed", fx_speed))
	fx_reflections = bool(cfg.get_value("graphics", "fx_reflections", fx_reflections))
	fx_trails = bool(cfg.get_value("graphics", "fx_trails", fx_trails))
	fx_rain = bool(cfg.get_value("graphics", "fx_rain", fx_rain))
	fx_impact = bool(cfg.get_value("graphics", "fx_impact", fx_impact))
	menu_bg = String(cfg.get_value("graphics", "menu_bg", menu_bg))
	explorer_mode = bool(cfg.get_value("advanced", "explorer_mode", explorer_mode))
	dev_unlock = DevAccess.allowed() and bool(cfg.get_value("advanced", "dev_unlock", dev_unlock))   # T-538
	perf_probe = bool(cfg.get_value("advanced", "perf_probe", perf_probe))
	creator_code_hash = String(cfg.get_value("advanced", "creator_code_hash", creator_code_hash))
	fx_life = bool(cfg.get_value("graphics", "fx_life", fx_life))
	fx_motion_blur = bool(cfg.get_value("graphics", "fx_motion_blur", fx_motion_blur))
	fx_reduce_flash = bool(cfg.get_value("graphics", "fx_reduce_flash", fx_reduce_flash))
	fx_reduce_shake = bool(cfg.get_value("graphics", "fx_reduce_shake", fx_reduce_shake))
	haptics = bool(cfg.get_value("controls", "haptics", haptics))
	combo_hud = bool(cfg.get_value("graphics", "combo_hud", combo_hud))
	fx_drama = bool(cfg.get_value("graphics", "fx_drama", fx_drama))
	fx_ui_reduce = bool(cfg.get_value("graphics", "fx_ui_reduce", fx_ui_reduce))
	fx_reduce_all = bool(cfg.get_value("graphics", "fx_reduce_all", fx_reduce_all))
	race_cam = String(cfg.get_value("camera", "race_cam", race_cam))
	var per_route: Variant = cfg.get_value("camera", "race_cam_routes", {})
	race_cam_routes = per_route if per_route is Dictionary else {}
	mirror_mode = clampi(int(cfg.get_value("camera", "mirror_mode", mirror_mode)), 0, 2)
	cam_letterbox = bool(cfg.get_value("camera", "letterbox", cam_letterbox))
	cockpit_view = bool(cfg.get_value("camera", "cockpit_view", cockpit_view))
	cockpit_sway = clampi(int(cfg.get_value("camera", "cockpit_sway", cockpit_sway)), 0, 2)
	boss_difficulty = clampi(int(cfg.get_value("game", "boss_difficulty", boss_difficulty)), 0, 2)
	ui_size = clampi(int(cfg.get_value("graphics", "ui_size", ui_size)), 0, UiScale.SIZES.size() - 1)
	if not DevAccess.allowed():
		_drop_test_options()


## T-555: the demo and the public builds have no way to turn these off, so a value left on (an older version of the
## demo had the switches) is ignored.
func _drop_test_options() -> void:
	fx_rain = false
	show_fps = false
	engine_sound = ""
	explorer_mode = false
	perf_probe = false


func save_settings(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "touch_scale", touch_scale)
	cfg.set_value("controls", "use_tilt", use_tilt)
	cfg.set_value("controls", "tilt_invert", tilt_invert)
	cfg.set_value("controls", "touch_overlay", touch_overlay)
	cfg.set_value("controls", "touch_lefty", touch_lefty)
	cfg.set_value("controls", "touch_safe", touch_safe)
	cfg.set_value("controls", "touch_click", touch_click)
	cfg.set_value("controls", "touch_cockpit", touch_cockpit)
	cfg.set_value("controls", "throttle_progressive", throttle_progressive)
	cfg.set_value("controls", "auto_throttle", auto_throttle)
	cfg.set_value("controls", "hint_races", hint_races)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "engine_volume", engine_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "touched", audio_touched)
	cfg.set_value("audio", "mix_version", AudioMixDef.VERSION)
	cfg.set_value("audio", "engine_sound", engine_sound)
	cfg.set_value("audio", "voice_volume", voice_volume)
	cfg.set_value("audio", "voice_strong", voice_strong)
	cfg.set_value("audio", "voice_subtitles", voice_subs)
	cfg.set_value("general", "language", language)
	cfg.set_value("net", "player_name", player_name)
	cfg.set_value("net", "server_address", server_address)
	cfg.set_value("graphics", "quality", quality)
	cfg.set_value("graphics", "show_fps", show_fps)
	cfg.set_value("graphics", "fx_speed", fx_speed)
	cfg.set_value("graphics", "fx_reflections", fx_reflections)
	cfg.set_value("graphics", "fx_trails", fx_trails)
	cfg.set_value("graphics", "fx_rain", fx_rain)
	cfg.set_value("graphics", "fx_impact", fx_impact)
	cfg.set_value("graphics", "menu_bg", menu_bg)
	cfg.set_value("advanced", "explorer_mode", explorer_mode)
	cfg.set_value("advanced", "perf_probe", perf_probe)
	cfg.set_value("advanced", "dev_unlock", dev_unlock)
	if creator_code_hash != "":
		cfg.set_value("advanced", "creator_code_hash", creator_code_hash)
	cfg.set_value("graphics", "fx_life", fx_life)
	cfg.set_value("graphics", "fx_motion_blur", fx_motion_blur)
	cfg.set_value("graphics", "fx_reduce_flash", fx_reduce_flash)
	cfg.set_value("graphics", "fx_reduce_shake", fx_reduce_shake)
	cfg.set_value("controls", "haptics", haptics)
	cfg.set_value("graphics", "combo_hud", combo_hud)
	cfg.set_value("graphics", "fx_drama", fx_drama)
	cfg.set_value("graphics", "fx_ui_reduce", fx_ui_reduce)
	cfg.set_value("graphics", "fx_reduce_all", fx_reduce_all)
	cfg.set_value("graphics", "version", GRAPHICS_VERSION)
	cfg.set_value("camera", "race_cam", race_cam)
	cfg.set_value("camera", "race_cam_routes", race_cam_routes)
	cfg.set_value("camera", "mirror_mode", mirror_mode)
	cfg.set_value("camera", "letterbox", cam_letterbox)
	cfg.set_value("camera", "cockpit_view", cockpit_view)
	cfg.set_value("camera", "cockpit_sway", cockpit_sway)
	cfg.set_value("game", "boss_difficulty", boss_difficulty)
	cfg.set_value("graphics", "ui_size", ui_size)
	cfg.save(path)


## T-463: the player moved this volume slider (from now on it keeps his value instead of the factory one).
func touch_audio(key: String) -> void:
	if key in AudioMixDef.SLIDERS and not key in audio_touched:
		audio_touched.append(key)


## T-362: grava UMA chave no arquivo de opcoes sem tocar nas outras (contador da dica de controles: as demais
## opcoes na memoria podem estar com valores de depuracao, --quality= etc., e nao devem ir para o arquivo).
func save_value(section: String, key: String, value: Variant, path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value(section, key, value)
	cfg.save(path)


## Inclinacao do aparelho (paisagem) -> -1..+1. No Android o eixo y do acelerometro e o
## lado-a-lado quando o aparelho esta deitado; `tilt_invert` corrige se vier ao contrario.
func tilt_steer() -> float:
	if not use_tilt:
		return 0.0
	var v: float = clampf(Input.get_accelerometer().y / 4.0, -1.0, 1.0)
	if absf(v) < 0.08:
		return 0.0
	return -v if tilt_invert else v
