class_name PerfCatalog
extends RefCounted
## T-600: reading the workshop data (data/performance/). Pure (no node, no Input): used by the garage, the profile, the
## server and the simulation setup. Numbers come only from the .tres (PerfLevelDef, PerfTuning).

const DIR := "res://data/performance/"

static var _defs: Dictionary = {}


## Categories in screen order.
static func categories() -> PackedStringArray:
	return PerfTuning.current().categories


static func is_category(cat: String) -> bool:
	return categories().has(cat)


## Level `n` of category `cat` (null if the file does not exist).
static func level_def(cat: String, n: int) -> PerfLevelDef:
	var key: String = "%s_n%d" % [cat, n]
	if not _defs.has(key):
		var path: String = "%s%s.tres" % [DIR, key]
		_defs[key] = load(path) as PerfLevelDef if ResourceLoader.exists(path) else null
	return _defs[key] as PerfLevelDef


## Highest level that exists in the data (5).
static func data_max() -> int:
	return PerfTuning.current().max_level


## Highest level this edition sells and uses (demo: 3, EditionDef.perf_max_level; full game: 5).
static func max_level() -> int:
	var cap: int = int(GameEdition.current().perf_max_level)
	return clampi(cap, 1, data_max()) if cap > 0 else data_max()


## Price in yen the player pays for level `n` (the .tres base price through the economy curve).
static func price(cat: String, n: int) -> int:
	var d: PerfLevelDef = level_def(cat, n)
	return EcoGame.mech_price(d.price) if d != null else 0


## Every category at level `n`.
static func uniform(n: int) -> Dictionary:
	var out: Dictionary = {}
	for c in categories():
		out[c] = n
	return out


## `levels` with every category filled (missing/invalid = 1) and held between 1 and `top` (0 = data_max()).
static func full(levels: Variant, top: int = 0) -> Dictionary:
	var src: Dictionary = levels as Dictionary if levels is Dictionary else {}
	var cap: int = top if top > 0 else data_max()
	var out: Dictionary = {}
	for c in categories():
		var v: Variant = src.get(c, 1)
		var n: int = int(v) if (v is int or v is float) else 1
		out[c] = clampi(n, 1, cap)
	return out


## Mean of the levels (the boss and the rivals follow it).
static func mean(levels: Dictionary) -> float:
	var f: Dictionary = full(levels)
	var s: float = 0.0
	for c in f:
		s += float(f[c])
	return s / maxf(float(f.size()), 1.0)


## Switches (data/economy/flags.tres; Options > Advanced; `--eco=` in debug builds). Off = the old MECANICA, as before.
static func on() -> bool:
	return EconomyFlags.is_on("progressao_desempenho")


static func locks_on() -> bool:
	return on() and EconomyFlags.is_on("progressao_travas_campanha")


static func equal_room_on() -> bool:
	return on() and EconomyFlags.is_on("progressao_sala_igual")
