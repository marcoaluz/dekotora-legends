class_name PassKinds
extends RefCounted
## T-606 (switch corrida_intensa; docs/CORRIDA_E_CHEFES.md 5 "Ultrapassagens e encostadas com peso"): the KIND of each
## overtake between two trucks, by the smallest side clearance while they were side by side:
##   clean  > 1.5 m · tight < 0.9 m without contact · forced = they touched during the pass · normal = in between.
## RaceSim calls observe() every tick (before counting the overtakes) and classify() on each "overtake" event, which
## gets "kind" and "clear_m". A forced overtake costs the one who passed a little cargo (FORCED_CARGO_LOSS of the prize,
## x his cargo fragility); a pass that did not happen costs nothing (only completed overtakes are classified).
## StyleCombo reads "kind" (tight is worth more, forced less). RaceSim.pass_kinds = null (switch off) = none of this.
## Pure simulation: no render, Input or audio; the same on the server.

const CLEAN_M: float = 1.5
const TIGHT_M: float = 0.9
const SIDE_PAD_M: float = 2.0              # beyond the half lengths: still "side by side" for the clearance
const FORGET_M: float = 30.0               # farther apart than this: the pair starts over
const FORCED_CARGO_LOSS: float = 0.01      # fraction of the prize (cargo_penalty), proposal (BALANCEAMENTO)
const NONE: float = 99.0

var _pairs: Dictionary = {}                # "i:j" (i < j) -> [min clearance m, touched]


static func clearance_m(a: TruckSim, b: TruckSim) -> float:
	return (absf(a.x - b.x) - TruckSim.WIDTH_X) * StyleCombo.X_TO_M


static func _key(i: int, j: int) -> String:
	return "%d:%d" % [mini(i, j), maxi(i, j)]


func observe(sim: RaceSim, evs: Array[Dictionary]) -> void:
	var n: int = sim.trucks.size()
	for i in n:
		for j in range(i + 1, n):
			var a: TruckSim = sim.trucks[i]
			var b: TruckSim = sim.trucks[j]
			var dz: float = absf(a.z - b.z)
			var reach: float = (a.length + b.length) * 0.5 + SIDE_PAD_M
			var key: String = _key(i, j)
			if dz <= reach:
				var p: Array = _pairs.get(key, [NONE, false])
				p[0] = minf(float(p[0]), clearance_m(a, b))
				_pairs[key] = p
			elif dz > reach + FORGET_M:
				_pairs.erase(key)
	for e in evs:
		if String(e.get("type", "")) == "truck":
			var key2: String = _key(int(e["a"]), int(e["b"]))
			var p2: Array = _pairs.get(key2, [NONE, false])
			p2[1] = true
			_pairs[key2] = p2


## Adds "kind" and "clear_m" to an "overtake" event (and charges the forced one). Starts the pair over.
func classify(sim: RaceSim, e: Dictionary) -> void:
	var i: int = int(e["truck"])
	var key: String = _key(i, int(e["over"]))
	var p: Array = _pairs.get(key, [NONE, false])
	var clear: float = float(p[0])
	var kind: String = "forced" if bool(p[1]) else ("tight" if clear < TIGHT_M else ("clean" if clear > CLEAN_M else "normal"))
	e["kind"] = kind
	e["clear_m"] = snappedf(clear, 0.01) if clear < NONE else -1.0
	if kind == "forced":
		var t: TruckSim = sim.trucks[i]
		t.cargo_penalty = minf(t.cargo_penalty + FORCED_CARGO_LOSS * t.cargo_fragility, TruckSim.MAX_CARGO_LOSS)
	_pairs.erase(key)
