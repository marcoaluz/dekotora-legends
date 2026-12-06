class_name RouteStretch
extends RefCounted
## T-370: makes a route longer (or shorter) WITHOUT moving anything that is tied to meters: tunnels, bridges, 2-lane
## sections, fixed events, the toll plaza and the scenery layouts (rail, overpass...) keep their z. The extra length is
## ADDED AT THE END of the route (after the last section) by repeating the route's own plain sections (same curves and
## slopes as the ones it already has, so the identity of the stretch stays); a shorter route loses sections from the end,
## never beyond the last feature. Slopes of the added part are balanced so the road does not climb or sink for ever.
## Pure and deterministic: the calibration tool, the race and the server build the same track from (route, extra_m).

const EDGE_START_M: float = 400.0        # no repeated section comes from the toll / start area
const EDGE_END_M: float = 300.0          # nor from the arrival area
const MIN_SECTION_M: float = 40.0
const KEEP_AFTER_FEATURE_M: float = 250.0
const MIN_ROUTE_M: float = 800.0


## Intervals (start z, end z) of everything tied to meters. T-380: `with_events` = false leaves out the fixed EVENTS (road works,
## an accident): a stage shorter than its route may end before one of them (the event is simply dropped from that stage),
## but never before a tunnel, a bridge or a 2-lane section (the structure of the stretch).
static func feature_intervals(route: RouteDef, with_events: bool = true) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for t in route.tunnels:
		out.append(Vector2(t.x, t.x + t.y))
	for b in route.bridges:
		out.append(Vector2(b.x, b.x + b.y))
	for ls in route.lane_sections:
		out.append(Vector2(float(ls.get("start", 0.0)), float(ls.get("end", 0.0))))
	if with_events:
		for e in route.events:
			out.append(Vector2(float(e.get("z", 0.0)), float(e.get("z", 0.0)) + float(e.get("length", 0.0))))
	return out


static func feature_end(route: RouteDef, with_events: bool = false) -> float:
	var m: float = 0.0
	for iv in feature_intervals(route, with_events):
		m = maxf(m, iv.y)
	return m


## The shortest length the route can be cut to (after its last tunnel / bridge / 2-lane section, with a margin; T-380: the
## fixed events past the cut are dropped from the shorter copy).
static func min_length(route: RouteDef) -> float:
	return maxf(feature_end(route, false) + KEEP_AFTER_FEATURE_M, MIN_ROUTE_M)


## Sections of the route that touch no feature (and are away from the start and the arrival): the pool that is repeated.
static func plain_pool(route: RouteDef) -> Array[Dictionary]:
	var ivs: Array[Vector2] = feature_intervals(route)
	var total: float = route.length_m()
	var out: Array[Dictionary] = []
	var z: float = 0.0
	for s in route.sections:
		var l: float = float(s["length"])
		var z0: float = z
		var z1: float = z + l
		z = z1
		if l < MIN_SECTION_M or z0 < EDGE_START_M or z1 > total - EDGE_END_M:
			continue
		var clear: bool = true
		for iv in ivs:
			if z0 < iv.y and z1 > iv.x:
				clear = false
				break
		if clear:
			out.append((s as Dictionary).duplicate())
	return out


## A copy of `route` with `extra_m` meters more (negative = cut). `limit_s` > 0 sets the deadline of the copy.
static func extended(route: RouteDef, extra_m: float, limit_s: float = 0.0) -> RouteDef:
	var r: RouteDef = route.duplicate() as RouteDef
	var secs: Array[Dictionary] = []
	for s in route.sections:
		secs.append((s as Dictionary).duplicate())
	if extra_m > 1.0:
		var pool: Array[Dictionary] = plain_pool(route)
		if pool.is_empty():
			pool.append({"length": 400.0, "curve": 0.0, "hill": 0.0})
		var added: Array[Dictionary] = []
		var left: float = extra_m
		var i: int = 0
		while left > 1.0:
			var src: Dictionary = pool[i % pool.size()]
			i += 1
			var l: float = minf(float(src["length"]), left)
			if left - l < MIN_SECTION_M:
				l = left                                   # the last crumbs go into this one
			var c: Dictionary = src.duplicate()
			c["length"] = l
			added.append(c)
			left -= l
		var net: float = 0.0                               # slope x length: balanced to zero over the added part
		for c in added:
			net += float(c.get("hill", 0.0)) * float(c["length"])
		var off: float = net / extra_m
		for c in added:
			c["hill"] = float(c.get("hill", 0.0)) - off
			secs.append(c)
	elif extra_m < -1.0:
		var cut: float = minf(-extra_m, maxf(route.length_m() - min_length(route), 0.0))
		while cut > 1.0 and secs.size() > 1:
			var last: Dictionary = secs[secs.size() - 1]
			var l2: float = float(last["length"])
			if l2 <= cut + 0.5:
				cut -= l2
				secs.pop_back()
			else:
				last["length"] = l2 - cut
				cut = 0.0
	r.sections = secs
	if absf(extra_m) > 1.0:                                # T-621: fixed traffic groups follow the new length
		r.traffic_groups = TrafficGroups.for_stretch(route.traffic_groups, route.length_m(), r.length_m(), EDGE_END_M)
	if extra_m < -1.0:                                     # T-380: events past the new end (minus the arrival area) leave
		var end_ok: float = r.length_m() - EDGE_END_M
		var evs: Array[Dictionary] = []
		for e in route.events:
			if float(e.get("z", 0.0)) + float(e.get("length", 0.0)) <= end_ok:
				evs.append((e as Dictionary).duplicate())
		r.events = evs
	if limit_s > 0.0:
		r.deadline_s = limit_s
	return r
