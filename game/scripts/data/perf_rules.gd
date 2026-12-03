class_name PerfRules
extends RefCounted
## T-600: workshop rules that read the switches, the economy and the edition (not the simulation: see PerfCatalog).

## Switches (data/economy/flags.tres; Options > Advanced; `--eco=` in debug builds). Off = the old MECANICA, as before.
static func on() -> bool:
	return EconomyFlags.is_on("progressao_desempenho")


static func locks_on() -> bool:
	return on() and EconomyFlags.is_on("progressao_travas_campanha")


static func equal_room_on() -> bool:
	return on() and EconomyFlags.is_on("progressao_sala_igual")


## Highest level this edition sells and uses (demo: 3, EditionDef.perf_max_level; full game: 5).
static func max_level() -> int:
	var cap: int = int(GameEdition.current().perf_max_level)
	return clampi(cap, 1, PerfCatalog.data_max()) if cap > 0 else PerfCatalog.data_max()


## Price in yen the player pays for level `n` (the .tres base price through the economy curve).
static func price(cat: String, n: int) -> int:
	var d: PerfLevelDef = PerfCatalog.level_def(cat, n)
	return EcoGame.mech_price(d.price) if d != null else 0
