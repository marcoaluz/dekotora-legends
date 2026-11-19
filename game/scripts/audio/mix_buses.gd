class_name MixBuses
extends RefCounted
## T-463: the buses of the mix that AudioBus does not need to know in detail (AudioMixDef has the numbers):
##   Ambient -> SFX (fixed trim): wind, road, rain, scenery life, trains. Follows the Effects slider.
##   EQ6 "t463_eq" at the start of Engine and Ambient: a few dB less in the low mids (100-1000 Hz bands) where the
##   engine and the road noise cover the music, instead of lowering them whole. Measured in docs/audio_t463/.
##   HardLimiter "t463_limiter" on Master: the music is louder now; nothing clips when everything plays together.
## Cheap on the phone: two EQ6 (6 biquads per channel) and one limiter, all native code.

const AMBIENT: String = "Ambient"
const EQ_TAG: String = "t463_eq"
const LIMITER_TAG: String = "t463_limiter"


## Creates what is missing and (re)applies the numbers of `mix`. Safe to call again (tests, data changed).
static func setup(mix: AudioMixDef) -> void:
	if AudioServer.get_bus_index(AMBIENT) < 0:
		AudioServer.add_bus()
		var a: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(a, AMBIENT)
		AudioServer.set_bus_send(a, "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master")
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(AMBIENT), mix.ambient_trim_db)
	ensure_eq(AMBIENT, mix.ambient_eq_db)
	ensure_eq("Engine", mix.engine_eq_db)
	var master: int = AudioServer.get_bus_index("Master")
	var at: int = tagged(master, LIMITER_TAG)
	var lim: AudioEffectHardLimiter
	if at < 0:
		lim = AudioEffectHardLimiter.new()
		lim.resource_name = LIMITER_TAG
		AudioServer.add_bus_effect(master, lim)
	else:
		lim = AudioServer.get_bus_effect(master, at) as AudioEffectHardLimiter
	lim.ceiling_db = mix.limiter_ceiling_db


## EQ6 at the START of the bus (before the voice duck of Music/Engine); band gains from `gains`.
static func ensure_eq(bus_name: String, gains: PackedFloat32Array) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var at: int = tagged(idx, EQ_TAG)
	var eq: AudioEffectEQ6
	if at < 0:
		eq = AudioEffectEQ6.new()
		eq.resource_name = EQ_TAG
		AudioServer.add_bus_effect(idx, eq, 0)
	else:
		eq = AudioServer.get_bus_effect(idx, at) as AudioEffectEQ6
	for b in AudioMixDef.EQ_BANDS:
		eq.set_band_gain_db(b, gains[b] if b < gains.size() else 0.0)


## Index of the effect named `tag` on bus `bus` (-1 = none).
static func tagged(bus: int, tag: String) -> int:
	if bus < 0:
		return -1
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i).resource_name == tag:
			return i
	return -1


## The EQ6 of a bus (null = none): tests and the measuring tool.
static func eq_of(bus_name: String) -> AudioEffectEQ6:
	var idx: int = AudioServer.get_bus_index(bus_name)
	var at: int = tagged(idx, EQ_TAG)
	return null if at < 0 else AudioServer.get_bus_effect(idx, at) as AudioEffectEQ6
