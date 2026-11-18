class_name LoadingTips
extends RefCounted
## T-473: the bank of tips of the loading screen. The texts live in game/data/i18n/<lang>.json under
## "loading.tip.01".."loading.tip.NN" (pt-BR first, then en); this file only knows how many there are and in which
## order to show them: a shuffled run with no tip twice, and never starting with the tip the previous screen ended on.

const COUNT: int = 30
const MAX_CHARS: int = 84         # one line of GoldText at the base 960x540 (the test checks every language)

static var last_shown: int = -1   # tip on screen when the previous loading screen closed


static func key(i: int) -> String:
	return "loading.tip.%02d" % (i + 1)


static func keys() -> PackedStringArray:
	var out := PackedStringArray()
	for i in COUNT:
		out.append(key(i))
	return out


## Any tip except `prev` (-1 = any).
static func next(prev: int, rng: RandomNumberGenerator) -> int:
	if COUNT <= 1:
		return 0
	if prev < 0 or prev >= COUNT:
		return rng.randi_range(0, COUNT - 1)
	var n: int = rng.randi_range(0, COUNT - 2)
	return n + 1 if n >= prev else n


## `n` different tips (n <= COUNT) in random order; the first one is never `avoid`. Shown in a loop, the last and the
## first are different too (all different), so the same tip never shows twice in a row.
static func sequence(n: int, rng: RandomNumberGenerator, avoid: int = -1) -> PackedInt32Array:
	var bag: Array[int] = []
	for i in COUNT:
		bag.append(i)
	for i in range(COUNT - 1, 0, -1):          # Fisher-Yates with the given rng (deterministic in tests)
		var j: int = rng.randi_range(0, i)
		var t: int = bag[i]
		bag[i] = bag[j]
		bag[j] = t
	if bag[0] == avoid and COUNT > 1:
		bag[0] = bag[1]
		bag[1] = avoid
	var out := PackedInt32Array()
	for i in mini(n, COUNT):
		out.append(bag[i])
	return out
