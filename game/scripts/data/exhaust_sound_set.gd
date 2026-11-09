class_name ExhaustSoundSet
extends Resource
## T-347: index of the exhaust sound profiles (game/data/audio/exhaust_sounds.tres). One list so the lookup works in
## exported builds too (no folder scan). ExhaustSound.def_for() reads it.

@export var profiles: Array = []         # ExhaustSoundDef
