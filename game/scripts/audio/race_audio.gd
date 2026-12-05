class_name RaceAudio
extends Node
## Todo o audio de uma corrida (P52): motor do jogador em camadas, motores dos rivais com volume pela
## distancia, ambiente (vento, pneus, cascalho, carga), efeitos de batida por forca, peca quebrando,
## marcha, Passing (farol + buzina da peca instalada), contagem e musica por tela.

var player_engine: EngineAudio
var _loops: Dictionary = {}           # nome -> AudioStreamPlayer
var _last_gear: int = 1
var _shift_idx: int = 0
var _bump_idx: int = 0
var _crash_idx: int = 0
var _countdown_last: int = 4
var _scrape: AudioStreamPlayer
var _works_loop: AudioStreamPlayer     # T-139: ruido das obras (so se o arquivo existir)
## T-370: musica da FASE (campanha). Toca uma vez, junto com o semaforo verde, seguindo o relogio da corrida; quando acaba
## nao repete e nao pune: so fica o som ambiente (vento, estrada), que ja vem baixo por baixo da musica e sobe devagar.
var _stage_player: AudioStreamPlayer
var _stage_len: float = 0.0
var _music_clock: float = 0.0
var _music_started: bool = false
var _music_over: bool = false
var _ambient_up: float = 0.0           # 0 = por baixo da musica, 1 = ambiente sozinho
const AMBIENT_UNDER_DB: float = -7.0   # ambiente por baixo da musica
const AMBIENT_RISE_S: float = 6.0      # tempo para o ambiente assumir depois do fim da musica
const AMBIENT_LOOPS: Array[String] = ["wind_speed_loop", "tyre_road_loop"]   # T-463: on the Ambient bus (EQ)
const AMBIENT_BED: float = 0.22        # peso minimo do vento/estrada depois do verde (sempre um "leito" de som)
## T-463: level of the stage music = AudioMixDef.music_player_db + the track gain (MusicGainDef, -14 LUFS). Was -4 dB.
var music_db: float = -2.0
var extra_wind_db: float = 0.0        # T-606: RaceCinematic (corrida_cinematica): wind up in the slipstream
var slip_wind_db: float = 0.0         # T-606: RaceIntense (corrida_intensa): the same wind (the larger of the two counts)
var _duck_db: float = 0.0              # T-380: light ducking of the stage music (thunder), back to 0 by itself
const DUCK_BACK_DB_S: float = 6.0      # dB per second the duck recovers
var sim: RaceSim                       # T-141: para o volume das batidas dos outros pela distancia (null = so as do jogador)
const CRASH_HEAR_M: float = 150.0      # m: batida de outro caminhao mais longe que isto nao se ouve
## T-139: sons dos eventos de pista. Os nomes novos (docs/AUDIO_ELEVENLABS.md) entram quando o arquivo existir;
## ate la toca o som de reserva que ja existe.
const EVENT_SOUNDS: Dictionary = {
	"cone": ["cone_hit", "bump_light_1", -8.0],
	"scrape": ["barrier_scrape", "bump_light_2", -7.0],
	"plates": ["steel_plate_clank", "bump_light_1", -9.0],
	"alert": ["event_alert_chime", "countdown_beep", -9.0],
}
const AUDIO_DIRS: Array[String] = ["res://assets/audio/sfx/crash/", "res://assets/audio/sfx/truck/", "res://assets/audio/sfx/ui/",
	"res://assets/audio/sfx/ambient/"]


## `engine_spec` = EngineSounds.spec()/from_descriptor() (T-173: perfil do escapamento + turbo dele).
func setup(truck: TruckSim, engine_spec: Dictionary, music_name: String, stage_stream: AudioStream = null) -> void:
	var audio: Node = get_node("/root/AudioBus")
	player_engine = EngineAudio.new()
	add_child(player_engine)
	player_engine.setup_spec(engine_spec, truck.engine.has_jake)
	for n in ["wind_speed_loop", "tyre_road_loop", "tire_screech_loop", "tire_gravel_loop", "cargo_rattle_loop"]:
		var p := AudioStreamPlayer.new()
		p.bus = AudioMixDef.ambient_bus() if n in AMBIENT_LOOPS else "SFX"     # T-463: wind and road on Ambient
		p.stream = audio.stream(n)
		p.volume_db = -80.0
		add_child(p)
		if p.stream != null:
			p.play()
		_loops[n] = p
	_last_gear = truck.gear
	if stage_stream != null:                         # T-370: a musica da fase so comeca no verde
		if stage_stream is AudioStreamMP3:
			(stage_stream as AudioStreamMP3).loop = false
		elif stage_stream is AudioStreamOggVorbis:
			(stage_stream as AudioStreamOggVorbis).loop = false
		_stage_player = AudioStreamPlayer.new()
		_stage_player.bus = "Music"
		_stage_player.stream = stage_stream
		music_db = AudioMixDef.current().music_player_db + MusicGainDef.gain_of_stream(stage_stream)
		_stage_player.volume_db = music_db
		add_child(_stage_player)
		_stage_len = stage_stream.get_length()
		audio.stop_music(0.6)
	else:
		audio.play_music(music_name)


## Motor de um rival: volume e tom proprios, posicional (cai com a distancia). `engine_spec` = EngineSounds.spec();
## `synth_boost` = a simulacao dele nao tem turbo (rival offline sorteado): o assobio segue acelerador e RPM.
func make_rival_engine(parent: Node3D, engine_spec: Dictionary, synth_boost: bool = false) -> EngineAudio:
	var e := EngineAudio.new()
	e.positional = true
	e.bus = "Engine"
	e.synth_boost = synth_boost
	parent.add_child(e)
	e.setup_spec(engine_spec, false)
	return e


func update(dt: float, t: TruckSim, countdown: float) -> void:
	var rpm01: float = clampf((t.rpm - EngineModel.IDLE_RPM) / (t.engine.redline_rpm - EngineModel.IDLE_RPM), 0.0, 1.0)
	# T-197: na troca de marcha o motor perde a carga (queda e retomada do ronco); so leitura do estado da sim
	var thr: float = 0.0 if t.engine.shifting > 0.0 else t.engine.throttle_now
	if t.gear != _last_gear:                         # T-347: antes do update (corte, estalo, pssh e blip da troca)
		player_engine.on_shift(signi(t.gear - _last_gear), t.boost)
	player_engine.update(dt, rpm01, thr, t.boost, float(t.systems["engine"]) / 100.0, t.speed)
	if t.engine.blowoff:
		player_engine.blowoff()
	if t.gear != _last_gear:
		_shift_idx = 1 - _shift_idx
		get_node("/root/AudioBus").play_sfx("gear_shift_%d" % (_shift_idx + 1), -6.0)
		if t.gear > _last_gear:
			get_node("/root/AudioBus").play_sfx("gear_air_pfft", -14.0, randf_range(0.95, 1.05))   # cambio a ar
		_last_gear = t.gear
	_update_stage_music(dt, countdown)
	var v01: float = clampf(t.speed / 38.9, 0.0, 1.0)
	var amb_db: float = ambient_db()
	var bed: float = AMBIENT_BED if _music_started else 0.0     # T-370: leito de ambiente (a transicao nao vira silencio)
	_set_loop("wind_speed_loop", maxf(v01 * 0.55, bed), -8.0 + TruckFeel.current().wind_gain_db + amb_db + maxf(extra_wind_db, slip_wind_db), 0.85 + 0.3 * v01)   # T-219: ganho no feel
	_set_loop("tyre_road_loop", maxf(clampf(t.speed / 6.0, 0.0, 1.0) * (0.25 + 0.5 * v01), bed * 0.7), -9.0 + amb_db, 0.75 + 0.55 * v01)   # T-197: rodagem dos pneus
	# pneu cantando: so quando passa da velocidade segura da curva (TruckSim.skid); escapando, no maximo
	_set_loop("tire_screech_loop", 1.0 if t.escaping else t.skid * 0.85, -6.0)
	_set_loop("tire_gravel_loop", (clampf(t.speed / 20.0, 0.0, 1.0) * 0.8) if t.offroad else 0.0, -4.0)
	var cargo_loss: float = 1.0 - t.cargo_integrity()
	_set_loop("cargo_rattle_loop", clampf(cargo_loss * 1.4, 0.0, 0.8) * clampf(t.speed / 20.0, 0.0, 1.0), -10.0)
	# contagem regressiva
	if countdown > 0.0:
		var n: int = int(ceil(countdown))
		if n != _countdown_last and n <= 3:
			_countdown_last = n
			get_node("/root/AudioBus").play_sfx("countdown_beep")
	elif _countdown_last != 0:
		_countdown_last = 0
		get_node("/root/AudioBus").play_sfx("countdown_go")


## T-370: starts at the green light, follows the race clock, ends once (no repeat, no punishment).
func _update_stage_music(dt: float, countdown: float) -> void:
	if _stage_player == null:
		return
	var paused: bool = get_tree().paused
	_stage_player.stream_paused = paused
	if not _music_started:
		if countdown <= 0.0 and not _music_over:
			_music_started = true
			_music_clock = 0.0
			_stage_player.volume_db = music_db
			_stage_player.play()
		return
	if _music_over:
		_ambient_up = minf(_ambient_up + dt / AMBIENT_RISE_S, 1.0)
		return
	if paused:
		return
	_music_clock += dt
	if _music_clock >= _stage_len or not _stage_player.playing:
		_music_over = true                           # acabou: fica so o ambiente
		return
	if absf(_stage_player.get_playback_position() - _music_clock) > 0.5:
		_stage_player.seek(_music_clock)             # o relogio da corrida manda
	_duck_db = minf(_duck_db + DUCK_BACK_DB_S * dt, 0.0)
	_stage_player.volume_db = music_db + _duck_db


## T-380: the thunder lowers the stage music a little (`db` < 0), which comes back by itself in about a second.
func duck_music(db: float) -> void:
	_duck_db = minf(_duck_db, db)


func duck_db() -> float:
	return _duck_db


## Ambient gain offset (dB): under the music while it plays, rising to 0 dB after it ends.
func ambient_db() -> float:
	if _stage_player == null:
		return 0.0
	return lerpf(AMBIENT_UNDER_DB, 0.0, _ambient_up) if _music_started else AMBIENT_UNDER_DB


func stage_music_on() -> bool:
	return _stage_player != null and _music_started and not _music_over


func music_over() -> bool:
	return _music_over


func music_clock() -> float:
	return _music_clock


## T-347: the player's truck inside a tunnel (echo of the concrete on its exhaust bus).
func set_tunnel(on: bool) -> void:
	if player_engine != null:
		player_engine.set_tunnel(on)


## Face-to-face opening (T-156): the parked player's engine revving (rpm 0..1 given by DuelIntro), no road noise.
func intro_engine(dt: float, rpm01: float, throttle: float) -> void:
	player_engine.update(dt, rpm01, throttle, 0.0, 1.0, 0.0)
	for n in _loops:
		_set_loop(String(n), 0.0, 0.0)


func _set_loop(name: String, weight: float, gain_db: float, pitch: float = 1.0) -> void:
	var p: AudioStreamPlayer = _loops.get(name)
	if p == null or p.stream == null:
		return
	p.volume_db = (linear_to_db(clampf(weight, 0.0, 1.0)) + gain_db) if weight > 0.01 else -80.0
	p.pitch_scale = pitch


## Evento da simulacao (RaceSim.drain_events). `me` = indice do jogador.
func on_event(e: Dictionary, me: int) -> void:
	var audio: Node = get_node("/root/AudioBus")
	match String(e["type"]):
		"truck":
			var db: float = maxf(_dist_db(int(e["a"]), me), _dist_db(int(e["b"]), me))
			if db <= -60.0:
				return
			var broken: bool = not (e["broken_a"] as Array).is_empty() or not (e["broken_b"] as Array).is_empty()
			_truck_crash(float(e["force"]), db, String(e["zone_a"]) in ["left", "right"], broken)
		"traffic":
			var db2: float = _dist_db(int(e["truck"]), me)
			if db2 <= -60.0:
				return
			_traffic_crash(e, db2)
		"overtake":
			if int(e["truck"]) == me:
				audio.play_sfx("fame_up", -8.0)
		"passing_scare":
			if int(e["to"]) == me:
				audio.play_sfx("horn_air_basic", -3.0)
		"event_cone", "event_scrape", "event_plates":     # T-139
			if int(e["truck"]) == me:
				_event_sfx(String(e["type"]).substr(6))
		"event_obstacle":
			if int(e["truck"]) == me:
				audio.play_sfx("car_hit", -1.0)
				_crash_sound(float(e["force"]))
				if not (e["broken"] as Array).is_empty():
					audio.play_sfx("chrome_part_break", -2.0)


## Aviso de evento de pista no HUD (T-139).
func event_alert() -> void:
	_event_sfx("alert")


func _event_sfx(kind: String) -> void:
	var s: Array = EVENT_SOUNDS[kind]
	get_node("/root/AudioBus").play_sfx(String(s[0]) if has_sound(String(s[0])) else String(s[1]), float(s[2]))


## O arquivo de som existe (sem aviso de "som nao encontrado")?
static func has_sound(name: String) -> bool:
	for d in AUDIO_DIRS:
		for ext in [".mp3", ".ogg", ".wav"]:
			if ResourceLoader.exists(d + name + ext):
				return true
	return false


## Ruido das obras pela distancia ate a obra mais perto (T-139; so toca se `roadworks_loop` existir).
func update_events(evs: TrackEvents, z: float) -> void:
	if evs.is_empty():
		return
	if _works_loop == null:
		if not has_sound("roadworks_loop"):
			return
		_works_loop = AudioStreamPlayer.new()
		_works_loop.bus = AudioMixDef.ambient_bus()
		_works_loop.stream = get_node("/root/AudioBus").stream("roadworks_loop")
		_works_loop.volume_db = -80.0
		add_child(_works_loop)
		_works_loop.play()
	var best: float = INF
	for ev in evs.list:
		if ev.kind == TrackEvents.Kind.WORKS:
			best = minf(best, maxf(maxf(ev.z - z, z - ev.end_z()), 0.0))
	var wgt: float = clampf(1.0 - best / 160.0, 0.0, 1.0)
	_works_loop.volume_db = (linear_to_db(wgt) - 6.0) if wgt > 0.01 else -80.0


## Volume extra (dB) de um som que vem do caminhao `idx`: 0 para o jogador; os outros caem com a distancia.
func _dist_db(idx: int, me: int) -> float:
	if idx == me:
		return 0.0
	if sim == null or idx < 0 or idx >= sim.trucks.size() or me < 0 or me >= sim.trucks.size():
		return -100.0
	var d: float = absf(sim.trucks[idx].z - sim.trucks[me].z)
	return -100.0 if d > CRASH_HEAR_M else -6.0 - d / 10.0


## Batida entre caminhoes em camadas (T-141): pancada (leve ou pesada), estrondo grave de lataria nas fortes,
## lata com lata na lateral (empurrao), pedacos espalhando no asfalto e peca quebrando.
func _truck_crash(f: float, db: float, lateral: bool, broken: bool) -> void:
	var audio: Node = get_node("/root/AudioBus")
	_crash_sound(f, db)
	if f >= 7.0:
		_sfx("truck_body_slam", "crash_heavy_2", db - 1.0, randf_range(0.92, 1.05))
	if lateral and f >= Collision.SHOVE_DV:
		_sfx("truck_side_bang", "bump_light_2", db - 1.0, randf_range(0.95, 1.06))
	if f >= 5.0:
		_later(0.16, "chrome_debris_scatter", "chrome_part_break", db - 7.0 + minf(f - 5.0, 6.0))
	if broken:
		audio.play_sfx("chrome_part_break", db - 2.0)
		audio.play_sfx("lights_shatter", db - 6.0)


## Caminhao contra carro: lata fina amassando; arremessado = carro capotando + vidro; onibus = pancada pesada.
func _traffic_crash(e: Dictionary, db: float) -> void:
	var audio: Node = get_node("/root/AudioBus")
	var f: float = float(e["force"])
	audio.play_sfx("car_hit", db - 2.0, randf_range(0.94, 1.06))
	if int(e.get("car_kind", 0)) == TrafficSim.Kind.BUS:
		_crash_sound(maxf(f, 4.0), db)
		if f >= 6.0:
			_sfx("truck_body_slam", "crash_heavy_1", db - 2.0, 1.08)
	elif bool(e.get("thrown", false)):
		if f >= 9.0:
			_later(0.08, "car_tumble", "crash_heavy_1", db - 2.0)
		if f >= 12.0:
			audio.play_sfx("glass_break", db - 6.0)
		_later(0.25, "chrome_debris_scatter", "chrome_part_break", db - 9.0)
	elif f > 8.0:
		_crash_sound(f, db)
	if not (e["broken"] as Array).is_empty():
		audio.play_sfx("chrome_part_break", db - 2.0)


## Toca `name` (ou `fallback` enquanto o arquivo nao existe).
func _sfx(name: String, fallback: String, db: float, pitch: float = 1.0) -> void:
	get_node("/root/AudioBus").play_sfx(name if has_sound(name) else fallback, db, pitch)


func _later(delay: float, name: String, fallback: String, db: float) -> void:
	get_tree().create_timer(delay).timeout.connect(func() -> void: _sfx(name, fallback, db))


func _crash_sound(force: float, db: float = 0.0) -> void:
	var audio: Node = get_node("/root/AudioBus")
	if force < 4.0:
		_bump_idx = 1 - _bump_idx
		audio.play_sfx("bump_light_%d" % (_bump_idx + 1), db - 2.0)
	else:
		_crash_idx = 1 - _crash_idx
		audio.play_sfx("crash_heavy_%d" % (_crash_idx + 1), db)


## Botao Passing apertado: farol alto + buzina (a da peca instalada, se houver).
func passing_pressed(horn: String) -> void:
	var audio: Node = get_node("/root/AudioBus")
	audio.play_sfx("passing_flash", -2.0)
	audio.play_sfx(horn if horn != "" else "horn_air_basic", -4.0)


func finish_race(won: bool) -> void:
	if _stage_player != null and _stage_player.playing:       # T-370: chegou antes da musica acabar: crossfade para a vitoria
		var tw := create_tween()
		tw.tween_property(_stage_player, "volume_db", -40.0, 1.4)
		tw.tween_callback(_stage_player.stop)
	_music_over = true
	_ambient_up = maxf(_ambient_up, 0.0)
	var audio: Node = get_node("/root/AudioBus")
	audio.play_jingle("results_win" if won else "results_lose")
	for p in _loops.values():
		(p as AudioStreamPlayer).volume_db = -80.0
	player_engine.update(0.1, 0.0, 0.0, 0.0)
