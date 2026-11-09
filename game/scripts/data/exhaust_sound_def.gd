class_name ExhaustSoundDef
extends Resource
## T-347: how one exhaust sounds (game/data/audio/exhsnd_*.tres, listed in exhaust_sounds.tres). Few numbers, each one
## mapped to a piece of the chain that already exists (no new recordings):
##   tone       -> EQ of the truck's exhaust bus (boom 62-125 Hz, body 250-500 Hz, bark 1-2 kHz, air 4-8 kHz)
##   muffler    -> resonant low-pass on that bus that OPENS with the throttle and the rpm (closed at idle / lifted)
##   rasp       -> distortion on that bus (straight / cut pipes)
##   layers     -> open-pipe rasp loop level, overall level, turbo whine level
##   overrun    -> pops / cracks / low "bwap" after lifting and on the torque cut of an upshift
## kind "base" = the mechanical exhaust (exh_* in data/engines, the MECHANICS tab). kind "outlet" = a visible exhaust part
## (slot exhaust_stacks, the DECORATION side): it is ADDED on top of the base (dB add up, low-pass is multiplied,
## pops add up), so every base x outlet pair sounds different. Combination rules: ExhaustSound.resolve().

@export var id: StringName
@export_enum("base", "outlet") var kind: String = "base"
## Exhaust ids (base) or part ids (outlet) that use this profile (parts of the same family can share one).
@export var applies_to: PackedStringArray = PackedStringArray()
## Tone (dB, 0 = as the engine loops are).
@export var boom_db: float = 0.0
@export var body_db: float = 0.0
@export var bark_db: float = 0.0
@export var air_db: float = 0.0
## Muffler low-pass (Hz) closed (idle, foot off) and fully open (foot down at the top). Outlet: lp_mul scales both.
@export var lp_closed_hz: float = 6000.0
@export var lp_open_hz: float = 16000.0
@export var lp_mul: float = 1.0
## Resonance of that low-pass: 0.5 = flat; higher = the pipe "honks" at the cutoff (tall stacks, bends). Outlet: added.
@export var lp_res: float = 0.5
## Rasp (distortion drive 0..0.6). Outlet: added.
@export var drive: float = 0.0
## Open-pipe rasp loop level (dB; <= -60 = none). Outlet: added to the base (only when the base has the layer).
@export var open_db: float = -80.0
## Only on the player's truck (the stock exhaust: rivals far away would not hear it; saves voices).
@export var open_near_only: bool = false
@export var gain_db: float = 0.0
@export var turbo_db: float = 0.0
## Extra loudness of the "vruum" when the throttle is stamped (dB at the peak of the swell, fades in ~0.45 s).
@export var tip_in_db: float = 0.0
## Overrun: pops per second right after lifting at speed (0 = none), for how long, level, pitch and sample family.
@export var pop_rate: float = 0.0
@export var pop_time: float = 0.9
@export var pop_db: float = -4.0
@export var pop_pitch: float = 1.0
@export_enum("pop", "crack", "bwap") var pop_kind: String = "pop"
## Chance (0..1) of a crack on the torque cut of each upshift.
@export var shift_pop: float = 0.0
