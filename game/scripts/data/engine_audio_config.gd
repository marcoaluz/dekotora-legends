class_name EngineAudioConfig
extends Resource
## T-220: which engine sound the player's truck uses (game/data/audio/engine_audio.tres). Options > Audio and
## `-- --engine-sound=rec|loops|synth|mix|old` override it.
##   loops = T-298 default (Marco's favourites, docs/audio_t298): synthesized loops (T-197, 6 cyl. retuned in T-298)
##   rec   = real recordings (T-260, rec_*, tools/rec_engine_t260.py) mixed by RPM; voices without them use syn_*
##   old   = the ElevenLabs loops (T-173/T-178) on the player's truck (rivals stay on the synthesized loops)
##   synth = procedural diesel (DieselSynth) for the engine core; turbo, jake brake, pops and rattle stay loops
##   mix   = procedural below `crossover_hz` + loops above it (body from the synth, texture from the loops)
## Rivals and other trucks always use loops (cost).

@export_enum("rec", "loops", "synth", "mix", "old") var mode: String = "loops"
@export_enum("rec", "loops", "synth", "mix", "old") var mode_mobile: String = "loops"
@export var crossover_hz: float = 300.0
## Synth sample rate on PC and in the light version (phones).
@export var rate_pc: int = 22050
@export var rate_light: int = 11025
## Light version on phones (lower rate, fewer bus effects, no pipe echo).
@export var light_on_mobile: bool = true
## Generator buffer (s). Longer = safer against hitches, slower reaction.
@export var buffer_s: float = 0.08
## Synth level against the loops (dB), measured with tools/render_t220_audio.sh.
@export var synth_db: float = 0.0
