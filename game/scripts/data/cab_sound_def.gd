class_name CabSoundDef
extends Resource
## T-501: how one cab colours the MAIN engine sound (the T-404 "el" loops and every other diesel mode). One file per cab:
## game/data/audio/cabsnd_<cab>.tres (cab ids of CabCatalog.IDS + the Canter's own cab). No new recordings and no new
## audio files: every number drives a piece of the chain that already exists or a cheap bus effect:
##   pitch      -> pitch of the engine loops, by rpm band (idle -> redline), in semitones ("thin and fast" vs "deep")
##   tone       -> added to the exhaust bus EQ (boom 62-125 Hz, body 250-500 Hz, bark 1-2 kHz, air 4-8 kHz); the bus
##                 already takes the tone's loudness off, so a tone changes the COLOUR, not the level
##   muffler    -> the exhaust bus low-pass is multiplied by lp_mul (< 1 = muffled) and gets lp_res_add of resonance
##   rasp       -> distortion drive added on that bus (PC; on phones it turns into more bark / air, ExhaustSound.without_drive)
##   layers     -> load (on) / overrun (off) loop balance, open-pipe rasp layer, turbo whine, overall level
##   rumble     -> sub-octave rumble: the same "on" loops one octave down through a low-pass (only the player's truck)
## Rules and fallback: CabSound (scripts/audio/cab_sound.gd). Missing file / unknown cab / switched off = the sound of before.

@export var id: StringName
## One line about the personality (docs/audio_t501 has the table in Portuguese).
@export var note: String = ""
## Pitch offset (semitones) at idle and at the redline; in between it follows the rpm.
@export var pitch_idle_st: float = 0.0
@export var pitch_top_st: float = 0.0
## Tone (dB), added to the exhaust's.
@export var boom_db: float = 0.0
@export var body_db: float = 0.0
@export var bark_db: float = 0.0
@export var air_db: float = 0.0
## Muffler: low-pass cutoff multiplier (both closed and open) and extra resonance.
@export var lp_mul: float = 1.0
@export var lp_res_add: float = 0.0
## Rasp (distortion drive), added to the exhaust's.
@export var drive: float = 0.0
## Load / overrun loop balance (dB).
@export var on_db: float = 0.0
@export var off_db: float = 0.0
## Open-pipe rasp layer (dB, added only when the exhaust has that layer).
@export var open_db: float = 0.0
@export var turbo_db: float = 0.0
## Overall level (dB): evens out what the muffler / rasp / rumble take or add (measured, docs/audio_t501).
@export var gain_db: float = 0.0
## Sub-octave rumble level (dB; <= -60 = none) and its low-pass (Hz).
@export var sub_db: float = -80.0
@export var sub_hz: float = 140.0
## T-505: the cab's OWN engine loops (the standard engine recreated in ElevenLabs for this cab, tools/el_cab_t505.py):
## loop set "el_<loops>_<on|off>_<rpm>" ("" = none: the colouring above is the cab's sound). They replace the loops of
## `loops_voice` only (the standard engine i6, or the light truck i4); the tuned 6 cyl. and the V8 keep their own.
@export var loops: String = ""
@export var loops_voice: String = "i6"
## T-505: share of the colouring above still applied on top of the own loops (0 = none: the loops already carry the
## character). Missing loops / other mode / other engine = the whole colouring (fallback).
@export_range(0.0, 1.0) var own_fx_scale: float = 0.0
