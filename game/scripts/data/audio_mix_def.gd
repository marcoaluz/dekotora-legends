class_name AudioMixDef
extends Resource
## T-463 "a musica e a energia do jogo": the mix of the buses in one data file (game/data/audio/audio_mix.tres).
## Factory volumes of the 4 sliders (Music, Engine, Effects, Voices), level of the music player, Ambient bus under the
## effects, light EQ on Engine/Ambient (cuts the low mids that cover the music instead of lowering everything), soft
## ducking while someone talks and a limiter on Master. Numbers measured in docs/audio_t463/README.md.
##
## Saved options: a slider the player never moved follows the factory value (also when it changes in a future version);
## one he moved keeps his value. Old files (before T-463, no `mix_version`) count as "moved" only when the saved value
## differs from the old factory value (OLD_DEFAULTS).

const PATH: String = "res://data/audio/audio_mix.tres"
const VERSION: int = 2                         # [audio] mix_version written by Settings.save_settings
const SLIDERS: Array[String] = ["music_volume", "engine_volume", "sfx_volume", "voice_volume"]
## Factory values before T-463 (the engine had no slider: it followed the effects).
const OLD_DEFAULTS: Dictionary = {"music_volume": 0.8, "sfx_volume": 1.0, "voice_volume": 0.9}
const SAME_EPS: float = 0.001
## AudioEffectEQ6 bands: 32, 100, 320, 1000, 3200, 10000 Hz.
const EQ_BANDS: int = 6

@export_group("Factory volumes (0..1)")
@export var music_volume: float = 1.0
@export var engine_volume: float = 0.75
@export var sfx_volume: float = 0.85
@export var voice_volume: float = 1.0
@export_group("Players")
@export var music_player_db: float = -2.0      # every music player (menu, stage, editor); was -4
@export var jingle_db: float = 0.0             # win/lose jingle (SFX bus) + the track gain; was -2
@export var voice_trim_db: float = 2.0         # added to the Voice bus (lines stay clear over the louder music)
@export_group("Ambient bus")
@export var ambient_trim_db: float = -3.0      # Ambient -> SFX: wind, road, rain, life, trains
@export_group("EQ (dB per EQ6 band)")
@export var engine_eq_db: PackedFloat32Array = PackedFloat32Array([0.0, -1.5, -4.0, -2.5, -1.0, 0.0])
@export var ambient_eq_db: PackedFloat32Array = PackedFloat32Array([0.0, -2.0, -4.0, -1.5, 0.0, 0.0])
@export_group("Ducking while someone talks")
@export var duck_max_db: float = -4.0          # never deeper than this (Music and Engine)
@export var duck_attack_s: float = 0.10
@export var duck_release_s: float = 0.25
@export_group("Master")
@export var limiter_ceiling_db: float = -0.5

static var _cached: AudioMixDef = null


static func current() -> AudioMixDef:
	if _cached == null:
		if old_mode():
			_cached = old_mix()
		else:
			_cached = load(PATH) as AudioMixDef if ResourceLoader.exists(PATH) else null
		if _cached == null:
			_cached = AudioMixDef.new()
	return _cached


## `-- --mix=old` (only for listening before x after; nothing is saved differently): the mix of before T-463 and no
## gain per track (MusicGainDef). Sliders the player moved keep his values in both modes.
static func old_mode() -> bool:
	return "--mix=old" in OS.get_cmdline_user_args()


static func old_mix() -> AudioMixDef:
	var m := AudioMixDef.new()
	m.music_volume = 0.8
	m.engine_volume = 1.0
	m.sfx_volume = 1.0
	m.voice_volume = 0.9
	m.music_player_db = -4.0
	m.jingle_db = -2.0
	m.voice_trim_db = 0.0
	m.ambient_trim_db = 0.0
	m.engine_eq_db = PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	m.ambient_eq_db = PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	m.duck_max_db = -7.0
	m.duck_attack_s = 0.12
	m.duck_release_s = 0.45
	m.limiter_ceiling_db = 0.0
	return m


## Factory value of a slider (Settings initial values).
static func default_of(key: String) -> float:
	return float(current().get(key))


## Ducking limited to duck_max_db (0 = none). Any caller of AudioBus.set_duck goes through this.
static func clamp_duck(db: float) -> float:
	return clampf(db, current().duck_max_db, 0.0)


## Bus for an ambient loop: "Ambient" (under the effects, with its EQ), else "SFX", else "Master" (tests).
static func ambient_bus() -> String:
	for b in ["Ambient", "SFX"]:
		if AudioServer.get_bus_index(b) >= 0:
			return b
	return "Master"


## Reads the 4 sliders from a saved options file. Returns {key: value} for every slider plus "touched" (Array of the
## keys the player moved). Untouched sliders get the factory value of `mix` (migration: only who never moved them).
static func read_saved(cfg: ConfigFile, mix: AudioMixDef = null) -> Dictionary:
	if mix == null:
		mix = current()
	var out: Dictionary = {}
	var touched: Array[String] = []
	var version: int = int(cfg.get_value("audio", "mix_version", 1))
	if version >= VERSION:
		var saved: Variant = cfg.get_value("audio", "touched", [])
		if saved is Array:
			for k in saved:
				if String(k) in SLIDERS and cfg.has_section_key("audio", String(k)):
					touched.append(String(k))
	else:
		for k in OLD_DEFAULTS:
			if cfg.has_section_key("audio", k) and absf(float(cfg.get_value("audio", k)) - float(OLD_DEFAULTS[k])) > SAME_EPS:
				touched.append(k)
	for k in SLIDERS:
		var v: float = float(mix.get(k))
		if k in touched:
			v = float(cfg.get_value("audio", k, v))
		elif k == "engine_volume" and version < VERSION and "sfx_volume" in touched:
			v = float(cfg.get_value("audio", "sfx_volume", v))     # the engine used to follow the effects
			touched.append(k)
		out[k] = clampf(v, 0.0, 1.0)
	out["touched"] = touched
	return out
