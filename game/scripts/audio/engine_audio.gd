class_name EngineAudio
extends Node
## Som do motor em camadas (GDD "Som do motor em camadas", P51): loops por motor (idle/low/mid/high, ou
## idle/mid/high nos perfis de escapamento da T-173) misturados por RPM com ajuste de tom, camada do turbo
## seguindo o boost, "pssh" ao soltar o acelerador com turbo cheio, freio-motor, escape direto e chacoalho de dano.
## Use: setup_spec(EngineSounds.spec("eng_v8", "turbo_single", "exh_stack"), jake) e update(...) a cada frame.
## setup("i6_std", "turbo_single", true, false) continua valendo (formato antigo, sem perfil de escapamento).
## T-197: spec com "voice" = diesel sintetizado (DieselMix): loops por RPM real com carga (ON/OFF), troca de marcha
## (queda e retomada, derivada do RPM), freio-motor por RPM, ronco de escape aberto, estalos, cabine e Doppler.
## T-220: modo do som (EngineSoundMode): "loops" (acima), "synth" (diesel procedural EngineSynthVoice no lugar dos
## loops ON/OFF) ou "mix" (procedural nos graves + loops so nos medios/agudos, barramento EngineLoopsHP). Gravacoes
## reais recortadas (rec_<voz>_<on|off>_<rpm>, tools/cut_loops.py) substituem os loops syn_ quando existem.
## T-260: modo "rec" = gravacoes reais (tools/rec_engine_t260.py); "loops" = so os sintetizados.
## T-298: padrao = "loops" (favoritos do Marco, docs/audio_t298); "old" = ElevenLabs no jogador (EngineSounds.player_legacy);
## com spec do diesel (rivais) "old" toca como "loops".
## T-418: padrao = "el" (loops do ElevenLabs afinados, T-404); "loops" continua opcao (Opcoes > Audio > Som do motor).
## T-347: cada escapamento tem som proprio (spec "exh_fx", ExhaustSound): as camadas do diesel passam pelo barramento do
## escape (ExhaustFx: EQ, abafador que abre com o acelerador, aspereza, eco do tunel); momentos (EngineEvents): "vruum"
## ao pisar, estalos ao tirar o pe, corte/estalo/pssh na troca, blip na reducao, lenta viva e assentando na chegada.
## Vale em rec/loops/synth/mix; "old" (ElevenLabs) fica igual.
## T-404: modo "el" = loops el_<voz>_<on|off>_<rpm> (ElevenLabs afinado pelo giro) no lugar dos ON/OFF; o resto igual.
## T-501: cada cabine tem o seu som, derivado deste (CabSound): a cor vem pelo barramento do escape (spec "exh_fx") e o
## spec "cab_fx" da o tom por faixa de giro, o equilibrio acelerando/soltando e o ronco grave uma oitava abaixo (so o
## caminhao do jogador, barramento EngineSub). Sem cabine = igual a antes.
## T-505: cabine com loops PROPRIOS (o motor padrao recriado no ElevenLabs, spec "cab_loops"): no modo "el", com os 10
## arquivos, eles tocam no lugar dos loops da voz (el_cab_<cabine>_*) e a cor da T-501 cai para "exh_fx_own"/"cab_fx_own"
## (quase nada). Faltou arquivo, outro modo ou rival sem "el" = loops da voz + a cor inteira (reserva).

const BANDS: Array[String] = ["idle", "low", "mid", "high"]
const CENTERS: Array[float] = [0.0, 0.3, 0.62, 0.95]       # rpm normalizado (0..1) onde cada camada e mais forte
const WIDTH: float = 0.34
const CENTERS_3: Array[float] = [0.0, 0.5, 0.95]            # perfis com 3 camadas (T-173)
const WIDTH_3: float = 0.5
## T-197: nivel do diesel sintetizado para ficar no mesmo volume medio dos loops antigos (medido nas gravacoes
## de docs/audio_t197: acelerando -22 dBFS, lenta -28/-30 dBFS).
const DIESEL_DB: float = -4.5

var engine_set: String = "i6_std"
var turbo_set: String = ""            # loop do turbo ("turbo_single_whine", "exh_stack_turbo_whine"...) ou ""
var straight_exhaust: bool = false
var has_jake: bool = false
var bus: String = "Engine"
var positional: bool = false          # true = AudioStreamPlayer3D (outros caminhoes, volume pela distancia)
var max_distance: float = 120.0
## Rival offline: a simulacao dele nao tem turbo, entao o boost do som e estimado pelo acelerador e RPM (T-173).
var synth_boost: bool = false
var spec: Dictionary = {}
## T-197: som de dentro da cabine (barramento EngineCab: abafado, grave). So vale antes do setup_spec.
var interior: bool = false

var _bands: Array[String] = []
var _centers: Array[float] = CENTERS
var _width: float = WIDTH
var _pitch_mul: float = 1.0
var _turbo_pitch: float = 1.0
var _turbo_db: float = 0.0
var _gains: Dictionary = {}
var _blowoffs: Array = ["turbo_blowoff_1", "turbo_blowoff_2"]
var _players: Dictionary = {}         # nome da camada -> AudioStreamPlayer(3D)
var _smooth_throttle: float = 0.0
var _smooth_rpm: float = 0.0
var _synth: float = 0.0
var _blowoff_idx: int = 0
# T-197 (diesel sintetizado)
var _voice: String = ""
var _redline: float = 2400.0
var _open_db: float = -80.0
var _gain_db: float = 0.0
var _pops: bool = false
var _lazy: Dictionary = {}            # camadas que so tocam com peso > 0 (economiza vozes)
var _load: float = 0.0
var _jake: float = 0.0
var _shift_t: float = 0.0
var _prev_rpm: float = -1.0
var _prev_throttle: float = 0.0
var _pop_rng := RandomNumberGenerator.new()
var _doppler: float = 1.0
var _prev_dist: float = -1.0
# T-220
## "" = EngineSoundMode.current(); "rec" | "loops" | "synth" | "mix" | "old" forca (cena de teste). Vale antes do setup_spec.
var mode_override: String = ""
var sound_mode: String = "loops"
var proc: EngineSynthVoice = null
var _src: String = "syn"
var _health: float = 1.0
# T-347
var _fx: Dictionary = {}
var _ev := EngineEvents.new()
var _exh: ExhaustFx = null            # barramento do escape do caminhao do jogador
var _exh_bus: String = ""             # barramento das camadas do diesel ("" = o de sempre)
var _pop_names: Array = []
var _boost_now: float = 0.0
# T-501
const SUB_BUS: String = "EngineSub"
const SUB_PREFIX: String = "sub:"
var _cab_fx: Dictionary = {}
var _cab_on_db: float = 0.0
var _cab_off_db: float = 0.0
var _sub_db: float = -80.0
var _sub_bus: String = ""
# T-505
var _loop_voice: String = ""          # conjunto dos loops ON/OFF (= _voice, ou o da cabine: "cab_jac"...)
var _own_cab: bool = false            # loops proprios da cabine tocando (a cor da T-501 reduzida)
## T-347: estalos e pssh da troca tocados (conferencia: cena de teste com --synth-log imprime EXH_EVENTOS).
var pops_fired: int = 0
var shift_blowoffs: int = 0


## Formato antigo (engine_set = prefixo dos loops de 4 camadas).
func setup(engine_set_: String, turbo_id: String = "turbo_none", straight: bool = false, jake: bool = false, positional_: bool = false) -> void:
	var s: Dictionary = {"set": engine_set_, "bands": BANDS, "pitch": 1.0, "straight": straight,
		"turbo": {"turbo_single": "turbo_single_whine", "turbo_twin": "turbo_twin_whine"}.get(turbo_id, "")}
	positional = positional_
	setup_spec(s, jake)


## T-325: camera inside the cab = the engine goes through the "EngineCab" bus (muffled, like inside), outside = back to
## `bus`. Re-routes the players already playing (no restart, no click) and the procedural voice's send.
func set_interior(on: bool) -> void:
	if on == interior:
		return
	interior = on
	if AudioServer.get_bus_index("EngineCab") < 0:
		return
	var to: String = "EngineCab" if on else bus
	var from: String = bus if on else "EngineCab"
	if _exh != null:                                  # T-347: o diesel passa pelo barramento do escape -> cabine/fora
		_exh.set_send(to)
	elif _sub_bus != "":                              # T-501: ronco grave direto para cabine/fora
		AudioServer.set_bus_send(AudioServer.get_bus_index(_sub_bus), to)
	for c in get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).bus == from:
			(c as AudioStreamPlayer).bus = to
		elif c is AudioStreamPlayer3D and (c as AudioStreamPlayer3D).bus == from:
			(c as AudioStreamPlayer3D).bus = to
	if proc != null and _exh == null:
		var syn: int = AudioServer.get_bus_index(proc.bus)
		if syn >= 0:
			AudioServer.set_bus_send(syn, to)
		var hp: int = AudioServer.get_bus_index("EngineLoopsHP")
		if hp >= 0:
			AudioServer.set_bus_send(hp, to)


## Spec de EngineSounds.spec() (T-173).
func setup_spec(s: Dictionary, jake: bool = false) -> void:
	spec = s
	engine_set = String(s.get("set", "i6_std"))
	_bands.assign(s.get("bands", BANDS))
	if _bands.size() == 3:
		_centers = CENTERS_3
		_width = WIDTH_3
	else:
		_centers = CENTERS
		_width = WIDTH
	_pitch_mul = float(s.get("pitch", 1.0))
	turbo_set = String(s.get("turbo", ""))
	_turbo_pitch = float(s.get("turbo_pitch", 1.0))
	_turbo_db = float(s.get("turbo_db", 0.0))
	_gains = s.get("gains", {})
	_blowoffs = s.get("blowoffs", ["turbo_blowoff_1", "turbo_blowoff_2"])
	straight_exhaust = bool(s.get("straight", false))
	has_jake = jake
	for c in get_children():
		c.queue_free()
	proc = null
	sound_mode = "loops"
	_players.clear()
	_lazy.clear()
	_voice = String(s.get("voice", ""))
	_loop_voice = _voice
	_own_cab = false
	_fx = s.get("exh_fx", {}) as Dictionary
	_cab_fx = s.get("cab_fx", {}) as Dictionary
	var own: String = own_cab_loops(s, _diesel_mode(), positional)
	if own != "":
		_own_cab = true                                       # T-505: loops proprios da cabine; a cor da T-501 vira reserva
		_loop_voice = own
		_fx = s.get("exh_fx_own", _fx) as Dictionary
		_cab_fx = s.get("cab_fx_own", _cab_fx) as Dictionary
		_turbo_db = float(s.get("turbo_db_own", _turbo_db))
	_ev = EngineEvents.new()
	_ev.setup(_fx, hash(_voice + String(s.get("exhaust", ""))) + get_instance_id())
	_exh = null
	_exh_bus = ""
	_pop_names = []
	_cab_on_db = float(_cab_fx.get("on_db", 0.0))
	_cab_off_db = float(_cab_fx.get("off_db", 0.0))
	_sub_db = -80.0
	_sub_bus = ""
	if _voice != "":
		_setup_diesel(s)
	else:
		for b in _bands:
			_add_layer("%s_%s" % [engine_set, b])
		if straight_exhaust:
			_add_layer("exhaust_straight_layer")
		if has_jake:
			_add_layer("jake_brake")
	if turbo_set != "":
		_add_layer(turbo_set)
	_add_layer("engine_damaged_rattle")


func _setup_diesel(s: Dictionary) -> void:
	_redline = float(s.get("redline", 2400.0))
	_open_db = float(s.get("open_db_own" if _own_cab else "open_db", s.get("open_db", -80.0)))
	_gain_db = float(s.get("gain_db_own" if _own_cab else "gain_db", s.get("gain_db", 0.0))) + DIESEL_DB
	_pops = bool(s.get("pops", false))
	_pop_rng.seed = hash(_voice) + get_instance_id()
	_setup_exhaust_bus()
	var m: String = _diesel_mode()
	# T-260: gravacoes reais (rec_*) em todo modo menos "loops" (= os sintetizados da T-197, para comparar)
	_src = "rec" if m != "loops" and m != "el" and recordings_complete(_voice) else "syn"
	if m == "el" and el_allowed(positional) and source_complete(_loop_voice, "el"):   # T-404; faltou arquivo = sintetizados
		_src = "el"
	sound_mode = _src if _src != "syn" else "loops"
	var vdef: EngineVoiceDef = null
	if not positional and (m == "synth" or m == "mix"):  # T-220: outros caminhoes ficam nos loops (custo)
		vdef = EngineSoundMode.voice_def(_voice)
		if vdef != null:
			sound_mode = m
	var loop_bus: String = "EngineLoopsHP" if sound_mode == "mix" and AudioServer.get_bus_index("EngineLoopsHP") >= 0 else ""
	if sound_mode != "synth":
		for r in DieselMix.RPM_POINTS:
			_add_layer(DieselMix.layer(_loop_voice, "on", r, _src), true, loop_bus, true)
			_add_layer(DieselMix.layer(_loop_voice, "off", r, _src), true, loop_bus, true)
		if not positional and CabSound.has_sub(_cab_fx):     # T-501: ronco grave da cabine (uma oitava abaixo)
			_setup_sub_bus(float(_cab_fx.get("sub_hz", 140.0)))
			_sub_db = float(_cab_fx["sub_db"])
			for r in DieselMix.RPM_POINTS:
				var n: String = DieselMix.layer(_loop_voice, "on", r, _src)
				_add_layer(n, true, _sub_bus, false, SUB_PREFIX + n)
	if sound_mode == "synth" or sound_mode == "mix":
		_add_proc(vdef)
	if not positional and "--synth-log" in OS.get_cmdline_user_args():
		print("ENGINE_SOUND voz=%s modo=%s fonte=%s cabine=%s ronco=%s loops=%s" % [_voice, sound_mode, _src,
			String(_cab_fx.get("cab", "-")), str(_sub_bus != ""), _loop_voice])
	if _open_db > -60.0 and positional and bool(s.get("open_near_only", false)):
		_open_db = -80.0                                 # T-298: ronco leve do escape padrao so no caminhao do jogador
	if _open_db > -60.0:
		for r in DieselMix.OPEN_POINTS:
			_add_layer(DieselMix.layer(_voice, "open", r), true, "", true)
	if has_jake:
		for r in DieselMix.JAKE_POINTS:
			_add_layer(DieselMix.layer(_voice, "jake", r), true, "", true)
	# T-347: estalos da familia do escape (pop / crack / bwap); tambem quando so estala na troca de marcha
	if _pops or float(_fx.get("shift_pop", 0.0)) > 0.0:
		for n in ExhaustSound.pop_samples(String(_fx.get("pop_kind", "pop"))):
			_add_layer(String(n), true, "", true)
			if _players.has(String(n)):
				_pop_names.append(String(n))


## T-347: barramento do escape. Jogador = proprio e dinamico (ExhaustFx.setup_player); outros = compartilhado por
## combinacao de escape, fixo (ExhaustFx.shared_bus). Sem perfil = sem barramento (som de antes).
func _setup_exhaust_bus() -> void:
	if _fx.is_empty() or not ExhaustSound.colours(_fx):
		return
	var send: String = "EngineCab" if interior and AudioServer.get_bus_index("EngineCab") >= 0 else bus
	if positional:
		_exh_bus = ExhaustFx.shared_bus(_fx, bus)
		return
	_exh = ExhaustFx.new()
	_exh_bus = _exh.setup_player(_fx, EngineSoundMode.light(), send)
	if "--synth-log" in OS.get_cmdline_user_args():
		print("EXH_SOUND escape=%s alto=%s barramento=%s leve=%s" % [String(_fx.get("id", "")), String(_fx.get("outlet", "")),
			_exh_bus, str(_exh.light)])


## T-501: barramento do ronco grave da cabine (passa-baixa forte) -> barramento do escape (ou o de sempre).
func _setup_sub_bus(hz: float) -> void:
	var idx: int = AudioServer.get_bus_index(SUB_BUS)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, SUB_BUS)
	while AudioServer.get_bus_effect_count(idx) > 0:
		AudioServer.remove_bus_effect(idx, 0)
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = hz
	lp.resonance = 0.5
	lp.db = AudioEffectFilter.FILTER_24DB
	AudioServer.add_bus_effect(idx, lp)
	var send: String = "EngineCab" if interior and AudioServer.get_bus_index("EngineCab") >= 0 else bus
	if _exh_bus != "":
		send = _exh_bus
	AudioServer.set_bus_send(idx, send if AudioServer.get_bus_index(send) >= 0 else "Master")
	_sub_bus = SUB_BUS


## Modo do diesel deste motor (sobrescrito pela cena de teste; "old" com spec do diesel = "loops", T-298).
func _diesel_mode() -> String:
	var m: String = mode_override if mode_override in EngineSoundMode.MODES else EngineSoundMode.current()
	return "loops" if m == "old" else m


## T-505: conjunto de loops proprios da cabine que este spec toca ("" = nenhum: loops da voz + cor da T-501). So no modo
## "el", com o "el" liberado para este caminhao e os 10 arquivos do conjunto presentes.
static func own_cab_loops(s: Dictionary, mode: String, other_truck: bool) -> String:
	var own: String = String(s.get("cab_loops", ""))
	if own == "" or String(s.get("voice", "")) == "" or mode != "el" or not el_allowed(other_truck):
		return ""
	return own if source_complete(own, "el") else ""


## T-505: conjunto dos loops ON/OFF em uso (a voz, ou o da cabine: "cab_jac"...).
func loop_voice() -> String:
	return _loop_voice


## T-501: cabine do som ("" = nenhuma, som de antes) e numeros dela por quadro (testes / cena de teste).
func cab_id() -> String:
	return String(_cab_fx.get("cab", ""))


func cab_fx() -> Dictionary:
	return _cab_fx


func sub_bus() -> String:
	return _sub_bus


## T-347: numeros do escape em uso ({} = sem perfil) e barramento das camadas do diesel (testes / cena de teste).
func exhaust_fx() -> Dictionary:
	return _fx


func exhaust_bus() -> String:
	return _exh_bus


func exhaust_effects() -> ExhaustFx:
	return _exh


func events() -> EngineEvents:
	return _ev


## T-347: troca de marcha vista pela corrida/cena de teste (dir +1 sobe, -1 reduz). Chame ANTES do update do quadro.
func on_shift(dir: int, boost: float = -1.0) -> void:
	if _voice == "":
		return
	_ev.on_shift(dir, boost if boost >= 0.0 else _boost_now, turbo_set != "", not positional)


## T-347: dentro de um tunel = eco do concreto no barramento do escape (so o caminhao do jogador; fora = desligado).
func set_tunnel(on: bool) -> void:
	if _exh != null:
		_exh.set_room(1.0 if on else 0.0)


## Camadas tocando (testes / ferramenta de teste).
func layer_names() -> Array[String]:
	var out: Array[String] = []
	for k in _players:
		out.append(String(k))
	return out


## Camadas com volume agora (T-197: as do diesel so tocam com peso > 0). Vale tambem sem audio (testes).
func active_layers() -> Array[String]:
	var out: Array[String] = []
	for k in _players:
		if float(_players[k].get("volume_db")) > -79.0:
			out.append(String(k))
	return out


## T-260: origem dos loops ON/OFF do diesel: "rec" (gravacoes reais), "el" (T-404) ou "syn" (sintetizados da T-197).
func loop_source() -> String:
	return _src


## T-220: gravacoes reais recortadas (tools/cut_loops.py) so entram com TODOS os pontos ON e OFF (sem buracos).
## T-260: tools/rec_engine_t260.py gera os 10 de i4, i6 e i6t a partir das gravacoes do Iveco Daily (CC0).
static func recordings_complete(voice: String) -> bool:
	return source_complete(voice, "rec")


## T-404: os 10 loops ON/OFF de uma fonte ("rec" gravacao real, "el" ElevenLabs afinado) existem para a voz?
static func source_complete(voice: String, src: String) -> bool:
	for r in DieselMix.RPM_POINTS:
		for k in ["on", "off"]:
			if not EngineSounds.has_engine_file(DieselMix.layer(voice, k, r, src)):
				return false
	return true


## T-404: no modo "el" os outros caminhoes tambem tocam os loops novos? (dado: engine_audio.tres; no celular, desligado)
static func el_allowed(other_truck: bool) -> bool:
	if not other_truck:
		return true
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	return cfg.el_rivals_mobile if OS.has_feature("mobile") else cfg.el_rivals


## T-220: diesel procedural do caminhao do jogador (so cliente; o no nao toca sem janela).
func _add_proc(vdef: EngineVoiceDef) -> void:
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	var send: String = "EngineCab" if interior and AudioServer.get_bus_index("EngineCab") >= 0 else bus
	if _exh_bus != "":
		send = _exh_bus                                   # T-347: o sintetizador tambem passa pelo escape
	var hp: int = AudioServer.get_bus_index("EngineLoopsHP")
	if hp >= 0:
		AudioServer.set_bus_send(hp, send)
	proc = EngineSynthVoice.new()
	proc.name = "DieselSynth"
	proc.redline = _redline
	proc.configure(vdef, EngineSoundMode.light(), send, cfg.crossover_hz if sound_mode == "mix" else 0.0, cfg)
	proc.base_db += _gain_db
	add_child(proc)


## `exh` = camada do diesel: vai pelo barramento do escape (T-347) quando ha um. `key` = nome da camada quando o mesmo
## som toca duas vezes (T-501: ronco grave "sub:<camada>"); "" = o nome do som.
func _add_layer(sound: String, lazy: bool = false, bus_override: String = "", exh: bool = false, key: String = "") -> void:
	var audio: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")   # vale fora da arvore tambem
	if audio == null:
		return
	var s: AudioStream = audio.stream(sound)
	if s == null:
		return
	var p: Node
	var b: String = "EngineCab" if interior and AudioServer.get_bus_index("EngineCab") >= 0 else bus
	if exh and _exh_bus != "":
		b = _exh_bus
	if bus_override != "":
		b = bus_override
	if positional:
		var p3 := AudioStreamPlayer3D.new()
		p3.max_distance = max_distance
		p3.unit_size = 14.0
		p3.bus = b
		p = p3
	else:
		var p2 := AudioStreamPlayer.new()
		p2.bus = b
		p = p2
	p.stream = s
	p.volume_db = -80.0
	add_child(p)
	var k: String = key if key != "" else sound
	_players[k] = p
	if lazy:
		_lazy[k] = true
	else:
		p.play()


## Pesos das camadas para um RPM normalizado (0..1). Funcao pura (testavel). Sem `centers` = as 4 camadas antigas.
static func band_weights(rpm01: float, centers: Array[float] = CENTERS, width: float = WIDTH) -> Array[float]:
	var out: Array[float] = []
	var total: float = 0.0
	for c in centers:
		var w: float = clampf(1.0 - absf(rpm01 - c) / width, 0.0, 1.0)
		w = w * w * (3.0 - 2.0 * w)            # smoothstep: crossfade suave
		out.append(w)
		total += w
	if total <= 0.0001:
		out[0] = 1.0
		total = 1.0
	for i in out.size():
		out[i] = out[i] / total
	return out


## Tom (pitch_scale) para o RPM: sobe com a rotacao.
static func pitch_for(rpm01: float) -> float:
	return 0.78 + clampf(rpm01, 0.0, 1.0) * 0.62


## Tom da turbina pelo boost (T-178): sobe so ~6 semitons (0,85 -> 1,2). Antes ia de 0,8 a 1,5 (quase uma oitava),
## e o assobio subindo soava como o "riser" de sintetizador de musica eletronica.
const TURBO_PITCH_MIN: float = 0.85
const TURBO_PITCH_MAX: float = 1.2


static func turbo_pitch_for(boost: float) -> float:
	return lerpf(TURBO_PITCH_MIN, TURBO_PITCH_MAX, clampf(boost, 0.0, 1.0))


func _set_layer(name: String, weight: float, pitch: float, gain_db: float = 0.0) -> void:
	var p: Node = _players.get(name)
	if p == null:
		return
	gain_db += float(_gains.get(name, 0.0))
	var on: bool = weight > 0.003
	p.volume_db = linear_to_db(clampf(weight, 0.0, 1.0)) + gain_db if on else -80.0
	p.pitch_scale = pitch * _doppler
	if _lazy.has(name) and on != bool(p.get("playing")) and p.is_inside_tree():
		if on:
			p.call("play")
		else:
			p.call("stop")


## Chame todo frame. rpm01 = (rpm - marcha lenta)/(corte - marcha lenta); throttle 0..1; boost 0..1;
## engine_health 0..1 (1 = saudavel).
func update(dt: float, rpm01: float, throttle: float, boost: float, engine_health: float = 1.0, speed: float = 0.0) -> void:
	boost = clampf(boost, 0.0, 1.0)                                # T-178: boost fora de 0..1 dava guincho agudo
	_health = engine_health
	_smooth_throttle = lerpf(_smooth_throttle, throttle, minf(6.0 * dt, 1.0))
	_smooth_rpm = lerpf(_smooth_rpm, rpm01, minf(10.0 * dt, 1.0))
	if synth_boost:
		var target: float = 1.0 if throttle > 0.6 and rpm01 > 0.45 else 0.0
		_synth = move_toward(_synth, target, dt / (1.0 if target > _synth else 0.6))
		boost = maxf(boost, _synth)
	_boost_now = boost
	if positional:
		_update_doppler(dt)
	if _voice != "":
		_update_diesel(dt, throttle, speed)
	else:
		_update_legacy(throttle, speed)
	if turbo_set != "":
		_set_layer(turbo_set, boost * 0.75 * _ev.turbo_mul(), turbo_pitch_for(boost) * _turbo_pitch, -6.0 + _turbo_db)
	_set_layer("engine_damaged_rattle", clampf((0.65 - engine_health) / 0.65, 0.0, 1.0) * 0.9, 1.0 + (1.0 - engine_health) * 0.1, -4.0)


## Loops do ElevenLabs (T-173/T-178): camadas por faixa de RPM normalizado com ajuste de tom.
func _update_legacy(throttle: float, speed: float) -> void:
	var w: Array[float] = band_weights(_smooth_rpm, _centers, _width)
	var load: float = lerpf(0.55, 1.0, _smooth_throttle)          # soltando o acelerador o motor "abaixa"
	var pitch: float = pitch_for(_smooth_rpm) * _pitch_mul
	for i in _bands.size():
		_set_layer("%s_%s" % [engine_set, _bands[i]], w[i] * load, pitch, -2.0)
	if straight_exhaust:
		_set_layer("exhaust_straight_layer", _smooth_throttle * (0.3 + 0.7 * _smooth_rpm), 0.85 + _smooth_rpm * 0.4, -5.0)
	if has_jake:
		var braking: bool = throttle < 0.05 and _smooth_rpm > 0.35 and speed > 3.0
		_set_layer("jake_brake", 0.8 if braking else 0.0, 0.9 + _smooth_rpm * 0.3, -4.0)


## T-197: diesel sintetizado. RPM real (rpm01 -> marcha lenta..corte do motor), carga ON/OFF pelo acelerador, corte
## na troca de marcha, freio-motor e escape aberto em pontos proprios, estalos ao tirar o pe (cromado cortado).
func _update_diesel(dt: float, throttle: float, speed: float) -> void:
	var rpm: float = lerpf(DieselMix.IDLE_RPM, _redline, _smooth_rpm)
	var rate: float = (rpm - _prev_rpm) / maxf(dt, 0.001) if _prev_rpm > 0.0 else 0.0
	_prev_rpm = rpm
	if DieselMix.is_shift_drop(rate, throttle):               # rivais (e reserva do jogador): troca vista pelo giro
		_ev.on_shift(1, _boost_now, turbo_set != "", false)
	_ev.step(dt, throttle, rpm, _smooth_rpm, speed)            # T-347: vruum, estalos, corte, blip, lenta, chegada
	_shift_t = _ev.shift_cut
	var target: float = _ev.load_target(throttle)
	_load = move_toward(_load, target, dt * (5.0 if target > _load else 10.0))
	var wob: float = _ev.pitch_mul() * CabSound.pitch_mul(_cab_fx, _smooth_rpm)   # T-501: tom da cabine pelo giro
	var on_db: float = _ev.tip_db() + _cab_on_db
	_jake = move_toward(_jake, 1.0 if DieselMix.jake_active(has_jake, throttle, rpm, speed) else 0.0, dt * 8.0)
	var lw: Vector2 = DieselMix.load_weights(_load)
	var pw: Array[float] = DieselMix.point_weights(rpm, DieselMix.RPM_POINTS)
	for i in DieselMix.RPM_POINTS.size():
		var r: float = DieselMix.RPM_POINTS[i]
		var p: float = DieselMix.point_pitch(rpm, r) * _pitch_mul * wob
		_set_layer(DieselMix.layer(_loop_voice, "on", r, _src), pw[i] * lw.x, p, _gain_db + on_db)
		_set_layer(DieselMix.layer(_loop_voice, "off", r, _src), pw[i] * lw.y * (1.0 - _jake), p, _gain_db + _cab_off_db)
		if _sub_bus != "":                               # T-501: ronco grave forte puxando, mais leve na lenta / soltando
			_set_layer(SUB_PREFIX + DieselMix.layer(_loop_voice, "on", r, _src), pw[i] * (lw.x + 0.45 * lw.y) * (1.0 - _jake),
				p * 0.5, _gain_db + _sub_db + on_db - _cab_on_db)
	if proc != null:                                     # T-220: diesel procedural segue o RPM continuo
		proc.target_rpm = rpm * wob
		proc.target_load = _load
		proc.health = _health
		proc.master = 1.0 - _jake * (1.0 - _load)
	if _open_db > -60.0:
		var ow: Array[float] = DieselMix.point_weights(rpm, DieselMix.OPEN_POINTS)
		for i in DieselMix.OPEN_POINTS.size():
			var r2: float = DieselMix.OPEN_POINTS[i]
			_set_layer(DieselMix.layer(_voice, "open", r2), ow[i] * lw.x, DieselMix.point_pitch(rpm, r2) * wob, _gain_db + _open_db + on_db)
	if has_jake:
		var jw: Array[float] = DieselMix.point_weights(rpm, DieselMix.JAKE_POINTS)
		for i in DieselMix.JAKE_POINTS.size():
			var r3: float = DieselMix.JAKE_POINTS[i]
			_set_layer(DieselMix.layer(_voice, "jake", r3), jw[i] * _jake, DieselMix.point_pitch(rpm, r3), _gain_db - 2.0)
	for v in _ev.take_pops():                                  # T-347: estalos decididos pelo EngineEvents
		_fire_pop(v)
	if _ev.take_blowoff():
		shift_blowoffs += 1
		blowoff(-14.0)                                         # pssh bem mais baixo na troca (o do soltar e -4 dB)
	if _exh != null:
		_exh.set_cutoff(ExhaustSound.lp_cutoff(_fx, _smooth_rpm, _load, _ev.tip) * (0.8 if interior else 1.0))
		_exh.update(dt)
	_prev_throttle = throttle


## T-347: um estalo (v.x = dB a mais/menos, v.y = tom) com a amostra da familia do escape. Dentro da cabine, mais baixo.
func _fire_pop(v: Vector2 = Vector2(-3.0, 1.0)) -> void:
	if _pop_names.is_empty():
		return
	var p: Node = _players.get(String(_pop_names[_pop_rng.randi_range(0, _pop_names.size() - 1)]))
	if p == null or not p.is_inside_tree():
		return
	p.set("volume_db", _gain_db + float(_fx.get("pop_db", -3.0)) + v.x - (5.0 if interior else 0.0))
	p.set("pitch_scale", v.y * _doppler)
	p.call("play")
	pops_fired += 1


## Doppler dos outros caminhoes (T-197): pela velocidade com que a distancia ate a camera muda. Feito a mao (nao pelo
## doppler do Godot) para ignorar cortes de camera (salto grande = sem Doppler naquele quadro) e limitar a +-6%.
func _update_doppler(dt: float) -> void:
	var host: Node3D = get_parent() as Node3D
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if host == null or cam == null or dt <= 0.0:
		return
	var d: float = host.global_position.distance_to(cam.global_position)
	var target: float = 1.0
	if _prev_dist >= 0.0:
		var radial: float = (d - _prev_dist) / dt
		if absf(radial) < 90.0:
			target = DieselMix.doppler(radial)
	_prev_dist = d
	_doppler = lerpf(_doppler, target, minf(5.0 * dt, 1.0))


## "pssh" do turbo ao soltar o acelerador com boost cheio (o do perfil do escapamento, se houver).
func blowoff(db: float = -4.0) -> void:
	if _blowoffs.is_empty() or not is_inside_tree():
		return
	_blowoff_idx = (_blowoff_idx + 1) % _blowoffs.size()
	get_node("/root/AudioBus").play_sfx(String(_blowoffs[_blowoff_idx]), db, randf_range(0.95, 1.05))
