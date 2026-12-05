class_name ReduceEffects
extends RefCounted
## T-606 (docs/CORRIDA_E_CHEFES.md 6, pergunta 12): the single "Reduzir efeitos" key of Opções > Conforto. ON sets every
## effect key of the race table at once (speed lines/FOV, vibration, shake, sparks, dramatic pause, flashes, interface
## effects); OFF puts each one back to its default. The keys stay in Opções and can still be changed one by one.
## Only shown with the switch corrida_cinematica (off = the option does not exist, Settings untouched).

const ON_VALUES: Dictionary = {"fx_speed": false, "haptics": false, "fx_reduce_shake": true, "fx_impact": false,
	"fx_drama": false, "fx_reduce_flash": true, "fx_ui_reduce": true}
const OFF_VALUES: Dictionary = {"fx_speed": true, "haptics": true, "fx_reduce_shake": false, "fx_impact": true,
	"fx_drama": true, "fx_reduce_flash": false, "fx_ui_reduce": false}


static func enabled() -> bool:
	return EconomyFlags.is_on("corrida_cinematica")


## Writes the keys on Settings (or any object with these fields). Returns the values written.
static func apply(s: Object, on: bool) -> Dictionary:
	s.set("fx_reduce_all", on)
	var vals: Dictionary = ON_VALUES if on else OFF_VALUES
	for k in vals:
		s.set(k, vals[k])
	return vals
