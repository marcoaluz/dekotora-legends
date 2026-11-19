class_name MusicGainDef
extends Resource
## T-463: loudness of every music track brought to the same level WITHOUT touching Marco's files. The gain (dB) of
## each track comes from `tools/music_loudness_t463.py` (EBU R128: target -14 LUFS, true peak <= -1 dBTP) and is
## added by whoever plays the music (AudioBus.play_music / play_jingle, RaceAudio stage music, stage editor).
## A track without an entry (new music, provisional silence) = 0 dB: never an error.

const PATH: String = "res://data/audio/music_gain.tres"
const LIMIT_DB: float = 12.0                 # safety: a broken entry never blows the speaker

@export var target_lufs: float = -14.0
@export var peak_dbtp: float = -1.0
@export var gains_db: Dictionary = {}        # track name (file without extension) -> dB

static var _cached: MusicGainDef = null


static func current() -> MusicGainDef:
	if _cached == null:
		_cached = null if AudioMixDef.old_mode() else (load(PATH) as MusicGainDef if ResourceLoader.exists(PATH) else null)
		if _cached == null:
			_cached = MusicGainDef.new()
	return _cached


## Gain (dB) of a track: name ("f05_miyuki_n1"), file name or res:// path. Unknown = 0.
static func gain_db(track: String) -> float:
	return current().gain_of(track)


## Same, from the stream being played (its resource path); a stream made in code = 0.
static func gain_of_stream(s: AudioStream) -> float:
	return 0.0 if s == null else gain_db(s.resource_path)


func gain_of(track: String) -> float:
	var key: String = track.get_file().get_basename() if track.contains("/") or track.contains(".") else track
	return clampf(float(gains_db.get(key, 0.0)), -LIMIT_DB, LIMIT_DB)
