class_name TrafficGroups
extends RefCounted
## T-621 (PROMPT 32 Parte 2, etapa 3; question 3 of docs/CORRIDA_E_CHEFES.md): FIXED traffic of a route stretch, the
## same for everyone. A group = a few slow vehicles written in the route data (RouteDef.traffic_groups) that enter the
## road at a fixed z when the LEADING truck comes within `appear_m` of it (the ordinary traffic is also always placed
## ahead of the leader), each in its own lane and at its own speed. They never change lane on their own, never yield to a
## horn, never respawn: once every truck is past them they are parked for good. Nothing depends on the gap between the
## trucks, on who leads or on the difficulty: only on the road position of the leading truck. No RNG (the ordinary
## traffic's random sequence is untouched while no group is on the road). Server and clients build the same list.
##
## Group (Dictionary, all numbers in m and km/h):
##   {"z": 1800.0, "appear_m": 320.0, "cars": [{"lane": 2, "dz": 0.0, "kind": "bus", "kmh": 50.0}, ...]}
##   lane 1..3 (as the track events), dz = offset of the car's tail from z, kind car|bus|sport, kmh = its speed.

const PARK_Z: float = -100000.0          # parked car (waiting to enter, or done): far behind everything
const PARKED_BELOW: float = PARK_Z * 0.5
const DEFAULT_APPEAR_M: float = 320.0
const MIN_KMH: float = 30.0
const MAX_KMH: float = 100.0
const KINDS: Dictionary = {"car": 0, "bus": 1, "sport": 2}   # = TrafficSim.Kind

var defs: Array[Dictionary] = []
var entered: PackedByteArray = PackedByteArray()   # per group: 1 = already on the road (or done)
var first: int = 0                                 # index in TrafficSim.cars of the first group car
var count: int = 0                                 # group cars (all groups)
var entries: int = 0                               # groups that entered the road (tests)


## The groups of a route, cleaned: bad lanes/speeds are clamped, cars without a lane dropped, sorted by z.
static func sanitize(list: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g in list:
		if not g is Dictionary:
			continue
		var cars: Array[Dictionary] = []
		for c in (g as Dictionary).get("cars", []):
			if not c is Dictionary or not (c as Dictionary).has("lane"):
				continue
			cars.append({"lane": clampi(int(c["lane"]), Lanes.FIRST, Lanes.LAST), "dz": float(c.get("dz", 0.0)),
				"kind": String(c.get("kind", "car")) if KINDS.has(String(c.get("kind", "car"))) else "car",
				"kmh": clampf(float(c.get("kmh", 50.0)), MIN_KMH, MAX_KMH)})
		if cars.is_empty():
			continue
		out.append({"z": float(g.get("z", 0.0)), "appear_m": maxf(float(g.get("appear_m", DEFAULT_APPEAR_M)), 0.0), "cars": cars})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["z"]) < float(b["z"]))
	return out


## Groups of a stretch `length_m` long made from a route `base_m` long (RouteStretch): the ones past the arrival area
## leave; on a longer copy the route's own groups repeat every `base_m` (the added road repeats the route's sections).
static func for_stretch(list: Array, base_m: float, length_m: float, end_gap_m: float) -> Array[Dictionary]:
	var src: Array[Dictionary] = sanitize(list)
	var out: Array[Dictionary] = []
	var k: int = 0
	while base_m > 1.0 and k < 8:
		var off: float = base_m * k
		var any: bool = false
		for g in src:
			var z: float = float(g["z"]) + off
			if z + span_m(g) <= length_m - end_gap_m:
				var c: Dictionary = g.duplicate(true)
				c["z"] = z
				out.append(c)
				any = true
		if not any or base_m * (k + 1) >= length_m:
			break
		k += 1
	return out


## Length of the group along the road (m): from z to the nose of its farthest car.
static func span_m(g: Dictionary) -> float:
	var s: float = 0.0
	for c in g.get("cars", []):
		s = maxf(s, float(c["dz"]) + TrafficSim.KIND_LEN[int(KINDS.get(String(c["kind"]), 0))])
	return s


## Appends the (parked) cars of every group to `traffic.cars`. Returns how many.
func build(traffic: TrafficSim, list: Array[Dictionary]) -> int:
	defs = list
	first = traffic.cars.size()
	entered = PackedByteArray()
	entered.resize(defs.size())
	for gi in defs.size():
		for cd in defs[gi]["cars"]:
			var c := TrafficSim.Car.new()
			c.group = gi
			c.kind = int(KINDS[String(cd["kind"])])
			c.length = TrafficSim.KIND_LEN[c.kind]
			c.width_x = TrafficSim.KIND_WIDTH_X[c.kind]
			c.mass = TrafficSim.KIND_MASS[c.kind]
			c.color_id = (gi * 3 + count) % 6
			c.lane = int(cd["lane"]) - 1
			c.x = TrafficSim.LANES[c.lane]
			c.cruise = float(cd["kmh"]) / 3.6
			c.speed = c.cruise
			c.timer = INF
			c.z = PARK_Z
			traffic.cars.append(c)
			count += 1
	return count


static func is_parked(c: TrafficSim.Car) -> bool:
	return c.z < PARKED_BELOW


## Each tick (TrafficSim.step): the groups the leading truck has come close to enter the road.
func update(traffic: TrafficSim, leader_z: float) -> void:
	for gi in defs.size():
		if entered[gi] != 0 or leader_z < float(defs[gi]["z"]) - float(defs[gi]["appear_m"]):
			continue
		entered[gi] = 1
		entries += 1
		var cars: Array = defs[gi]["cars"]
		var k: int = 0
		var placed: Array[TrafficSim.Car] = []
		for i in range(first, first + count):
			var c: TrafficSim.Car = traffic.cars[i]
			if c.group != gi:
				continue
			var cd: Dictionary = cars[k]
			k += 1
			c.lane = int(cd["lane"]) - 1
			c.x = TrafficSim.LANES[c.lane]
			c.z = float(defs[gi]["z"]) + float(cd["dz"])
			c.cruise = float(cd["kmh"]) / 3.6
			c.speed = c.cruise
			traffic.reseat(c)
			for o in placed:                 # moved by a closed lane onto another car of the group: drops in behind it
				if o.lane == c.lane and c.z < o.z + o.length + TrafficSim.FOLLOW_GAP and o.z < c.z + c.length + TrafficSim.FOLLOW_GAP:
					c.z = o.z - c.length - TrafficSim.LANE_GAP
					c.speed = minf(c.cruise, o.cruise)
			placed.append(c)


## Every truck went past it: parked for good (never respawns, unlike the ordinary traffic).
static func park(c: TrafficSim.Car) -> void:
	Wreck.clear(c)
	c.z = PARK_Z
	c.speed = 0.0
	c.out_t = 0.0
	c.vx = 0.0
	c.yaw = 0.0
	c.yaw_rate = 0.0
	c.y = 0.0
	c.vy = 0.0
