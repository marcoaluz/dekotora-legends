class_name MeshyPropLayout
extends RefCounted
## T-427: where each Meshy prop of the route stands (no nodes; MeshyProps3D draws them). Deterministic: the plan of
## the route (MeshyPropThemes.PLANS) + a seed from the route id + what already stands there (MeshyPropClear).
## A group is tried around its planned spot (forward/back up to SEARCH_M, then other laterals); a spot is refused
## when any piece would be in a tunnel, on a bridge, in a 2-lane stretch, near the toll (except the toll booths),
## on the other carriageway, a stone wall, an apartment block, under an overpass, in the power wires (tall pieces),
## on a slope, or touching anything already built that is not vegetation. Vegetation in the way is cleared.

const SEARCH_M: float = 160.0
const STEP_M: float = 16.0
const SIGN_STEP_M: float = 4.0
const MAX_SOFT: int = 14                 # more trees than this in the way = it is a forest, look elsewhere
const SLOPE_M: float = 0.35              # ground height range allowed under one piece
const MARGIN: float = 0.45               # clearance kept around every piece (m)
const TALL_M: float = 4.5                # pieces this tall keep out of the power wire lanes

var path: TrackPath
var route_id: String
var kind: StringName
var tunnels: Array[Vector2] = []
var bridges: Array[Vector2] = []
var overpass_out: Array = []             # OverpassLayout.keep_out + rail crossings ([a, b, half width])
var field: TerrainField                  # ground beside the road (null = flat at road level / below the deck)
var pole_runs: Array = []                # PowerLineLayout.corridors
var wire_lane: Callable                  # Roadside3D.wire_lane(side) -> Vector2 (null = no wires)
var clear: MeshyPropClear
var items: Array = []                    # {"id", "xf", "z", "group", "tier", "face"}
var groups: Array = []                   # {"name", "z", "side", "lat", "tier"}
var refused: Array = []                  # plan entries that found no spot (tests/debug)
var reasons: Dictionary = {}             # why spots were refused (debug: --meshy-log)
var _sign_z: Array = []                  # [z, side] of the signs already placed (keep SIGN_GAP_M between them)
const SIGN_GAP_M: float = 45.0
var _rng := RandomNumberGenerator.new()
var _opp: OppositeLayout
var _cuts: CutLayout
var _danchi: DanchiLayout
var _deck: float = 0.0


func build() -> void:
	_rng.seed = hash(route_id + "#t427")
	_opp = OppositeLayout.of(path)
	_cuts = CutLayout.of(path)
	_danchi = DanchiLayout.of(path)
	_deck = RoadMesh.deck_height(kind)
	var L: float = path.track.length_m
	if path.track.toll != null and TollPlaza3D.enabled(path.track):
		_toll_booths(path.track.toll.z)
	for e in MeshyPropThemes.plan(route_id):
		var name: String = String(e[0])
		var z0: float = float(e[1]) * L
		var side: float = float(e[2])
		var tier: int = int(e[3])
		if name == MeshyPropThemes.SIGN:
			if not _sign(e[4], z0, side, tier):
				refused.append(e)
			continue
		var gz: float = _group(name, z0, side, tier)
		if gz < 0.0:
			refused.append(e)
		elif name == MeshyPropThemes.WORK:
			for ws in MeshyPropThemes.WORK_SIGNS:            # only BEFORE the yard (seen while approaching)
				_sign(ws[1], gz - float(ws[0]), side, tier, gz - 25.0)


# ---------------------------------------------------------------- groups
func _group(name: String, z0: float, side: float, tier: int) -> float:
	var spec: Array = MeshyPropThemes.GROUPS[name]
	var flip: float = -1.0 if _rng.randf() < 0.5 else 1.0          # mirrored along the road: less repetition
	var jitter: Array = []
	for _it in spec:
		jitter.append(_rng.randf_range(-0.07, 0.07))
	for lat in MeshyPropThemes.LATERALS[name]:
		var k: int = 0
		while k * STEP_M <= SEARCH_M * 2.0:
			var dz: float = ceilf(k / 2.0) * STEP_M * (1.0 if k % 2 == 0 else -1.0)
			k += 1
			var z: float = z0 + dz
			if not _stretch_ok(z, 9.0):
				continue
			var lat_z: float = float(lat) + _shift(z, side)
			var pieces: Array = []
			for i in spec.size():
				var it: Array = spec[i]
				var face: int = int(it[3])
				var p: Dictionary = _piece(String(it[0]), z + float(it[1]) * flip, side, lat_z + float(it[2]), face,
					float(it[4]) + float(jitter[i]), float(it[5]), float(it[7]), maxi(tier, int(it[6])))
				p["opt"] = int(it[6]) > 0                         # extra piece: dropped alone when it does not fit
				pieces.append(p)
			var kept: Array = _accept(pieces, name == MeshyPropThemes.DUNES)
			if not kept.is_empty():
				_commit(kept, name, z, side, lat_z, tier)
				return z
	return -1.0


func _toll_booths(tz: float) -> void:
	for side in [-1.0, 1.0]:
		var p: Dictionary = _piece("toll_booth_t420", tz, side, MeshyPropThemes.TOLL_LAT, MeshyPropThemes.Face.ROAD,
			0.0, 1.0, 0.0, 0, true)
		if not _accept([p], false, true).is_empty():
			_commit([p], MeshyPropThemes.TOLL, tz, side, MeshyPropThemes.TOLL_LAT, 0)


## One sign alone. `spec`: id, face, lines/atlas, barrier (stands on the barrier: viaduct).
func _sign(spec: Dictionary, z0: float, side: float, tier: int, max_z: float = INF) -> bool:
	var id: String = String(spec["id"])
	var on_barrier: bool = bool(spec.get("barrier", false))
	var lat: float = RoadMesh.BARRIER_IN + RoadMesh.BARRIER_W * 0.5 if on_barrier else MeshyPropThemes.SIGN_LAT
	var sc: float = MeshyPropThemes.GUIDE_SCALE if id == "sign_blue_guide_t420" else 1.0
	var bx: AABB = MeshyPropCatalog.box(id)
	if id == "sign_green_arm_t420":
		lat = 14.2 - bx.position.x                  # post near the road on the left; on the right the panel end is
	elif not on_barrier:
		lat = maxf(lat, 13.9 + bx.size.x * sc * 0.5)
	var sides: Array = [side, -side] if id == "sign_green_arm_t420" else [side]
	for sd in sides:
		if _sign_at(spec, id, z0, float(sd), lat, sc, tier, on_barrier, max_z):
			return true
	return false


func _near_sign(z: float, side: float) -> bool:
	for zs in _sign_z:
		if absf(float(zs[0]) - z) < SIGN_GAP_M and float(zs[1]) == side:
			return true
	return false


func _sign_at(spec: Dictionary, id: String, z0: float, side: float, lat: float, sc: float, tier: int,
		on_barrier: bool, max_z: float = INF) -> bool:
	var k: int = 0
	var reach: float = SEARCH_M * (2.0 if on_barrier else 1.0)    # viaduct: past a whole sound-wall block (300 m)
	while k * SIGN_STEP_M <= reach * 2.0:
		var z: float = z0 + ceilf(k / 2.0) * SIGN_STEP_M * (1.0 if k % 2 == 0 else -1.0)
		k += 1
		if not _stretch_ok(z, 1.0):
			continue
		if _near_sign(z, side) or z > max_z:
			continue
		var lat_z: float = lat + (0.0 if on_barrier else _shift(z, side))
		var p: Dictionary = _piece(id, z, side, lat_z, MeshyPropThemes.Face.BACK, 0.0, sc, 0.0, tier, on_barrier)
		p["face"] = spec
		if not _accept([p], false, false, on_barrier).is_empty():
			_commit([p], MeshyPropThemes.SIGN, z, side, lat_z, tier)
			_sign_z.append([z, side])
			return true
	return false


# ---------------------------------------------------------------- one piece
## Piece at road z, side, lateral (m), standing on the ground (or `y` m above it); `turn` = extra yaw (rad).
func _piece(id: String, z: float, side: float, lat: float, face: int, turn: float, sc: float, y: float, tier: int,
		on_deck: bool = false) -> Dictionary:
	var right: Vector3 = path.right_at(z)
	var fwd: Vector3 = Vector3.UP.cross(right).normalized()
	var to_road: Vector3 = -right * side
	var dir: Vector3
	if face == MeshyPropThemes.Face.BACK:
		dir = (-fwd * cos(0.12) + to_road * sin(0.12)).normalized()
	else:
		dir = (to_road * cos(0.35) - fwd * sin(0.35)).normalized()
	var b: Basis = Basis(Vector3.UP, turn) * Basis.looking_at(dir, Vector3.UP)
	if id == "sign_green_arm_t420":                   # facing the traffic exactly (big panel)
		b = Basis.looking_at(-fwd, Vector3.UP)
	b = b * Basis.from_scale(Vector3.ONE * sc)
	var base: Vector3 = path.world_point(z, side * lat / Track.ROAD_HALF_WIDTH_M, 0.0 if on_deck else -_deck)
	return {"id": id, "z": z, "side": side, "lat": lat, "xf": Transform3D(b, base), "tier": tier, "y": y,
		"deck": on_deck, "face": {}}


func _box(p: Dictionary) -> AABB:
	return (p["xf"] as Transform3D) * MeshyPropCatalog.box(String(p["id"]))


## T-217: on the right, where the other carriageway runs beside us, the roadside starts beyond it.
func _shift(z: float, side: float) -> float:
	return OppositeLayout.SHIFT + 3.5 if side > 0.0 and _opp != null and _opp.has(z) else 0.0


## Cheap test of a road stretch z +- half (m) before building the pieces (same rules as _check).
func _stretch_ok(z: float, half: float) -> bool:
	var L: float = path.track.length_m
	if z - half < 60.0 or z + half > L - 80.0:
		return false
	for zz in [z - half, z, z + half]:
		if RoadMesh.in_tunnel(zz, tunnels, 30.0) or RoadMesh.in_tunnel(zz, bridges, 20.0) 				or LaneSections.at(path.track.events, zz, 30.0) != null:
			return false
		if path.track.toll != null and absf(zz - path.track.toll.z) < 110.0:
			return false
	return true


## The pieces that fit (extra pieces that do not fit are dropped); [] = the spot is refused.
func _accept(pieces: Array, sand: bool, toll: bool = false, on_barrier: bool = false) -> Array:
	var soft := PackedInt32Array()
	var kept: Array = []
	for p in pieces:
		var r: Variant = _check(p, sand, toll, on_barrier)
		if r == null:
			if bool(p.get("opt", false)):
				continue
			return []
		soft.append_array(r)
		kept.append(p)
	if soft.size() > MAX_SOFT:
		_no("forest")
		return []
	clear.clear_soft(soft)
	return kept


## null = the piece cannot stand here; else the vegetation it would clear.
func _check(p: Dictionary, sand: bool, toll: bool, on_barrier: bool) -> Variant:
	var L: float = path.track.length_m
	if not MeshyPropCatalog.available(String(p["id"])):
		return _no("model")
	var z: float = float(p["z"])
	var side: float = float(p["side"])
	var lat: float = float(p["lat"])
	if z < 60.0 or z > L - 80.0 or RoadMesh.in_tunnel(z, tunnels, 30.0) or RoadMesh.in_tunnel(z, bridges, 20.0):
		return _no("tunnel_bridge_ends")
	if LaneSections.at(path.track.events, z, 30.0) != null:
		return _no("lane_section")
	if not toll and path.track.toll != null and absf(z - path.track.toll.z) < 110.0:
		return _no("toll")
	if not toll and _opp != null and _opp.occupies(z, side * lat, 3.0):
		return _no("opposite")
	if _cuts != null and (_cuts.height(z, side) > 0.05 or _cuts.blocks(z, side * lat)):
		return _no("cut")
	if _danchi != null and _danchi.blocks_at(z, side * lat, 3.0):
		return _no("danchi")
	var xf: Transform3D = p["xf"]
	if not overpass_out.is_empty() and OverpassLayout.blocked(overpass_out, xf.origin, 4.0):
		return _no("overpass")
	if not _ground(p, sand) and not toll and not on_barrier:
		return _no("slope")
	xf = p["xf"]
	var bx: AABB = _box(p)
	if bx.end.y - xf.origin.y > TALL_M and _in_wires(z, side, lat, bx):
		return _no("wires")
	var q: Dictionary = clear.query(bx, MARGIN)
	if int(q["hard"]) > 0:
		return _no("hard:%s<%s" % [String(p["id"]), ",".join(clear.last_hits)] if clear.debug else "hard:" + String(p["id"]))
	return q["soft"]


func _no(why: String) -> Variant:
	reasons[why] = int(reasons.get(why, 0)) + 1
	return null


## Puts the piece on the ground (TerrainField) and refuses a slope. Writes the new origin into the piece.
func _ground(p: Dictionary, sand: bool) -> bool:
	if bool(p["deck"]) or field == null:
		var xf0: Transform3D = p["xf"]
		xf0.origin.y += float(p["y"])
		p["xf"] = xf0
		return true
	var xf: Transform3D = p["xf"]
	var bx: AABB = MeshyPropCatalog.box(String(p["id"]))
	var lo: float = INF
	var hi: float = -INF
	var cxz: Vector2 = Vector2((bx.position.x + bx.end.x) * 0.5, (bx.position.z + bx.end.z) * 0.5)
	for pt in [Vector2(bx.position.x, bx.position.z), Vector2(bx.end.x, bx.position.z), Vector2(bx.position.x, bx.end.z),
			Vector2(bx.end.x, bx.end.z), cxz]:
		var w: Vector3 = xf * Vector3(pt.x, 0.0, pt.y)
		var h: float = field.height_at(Vector2(w.x, w.z))
		if is_nan(h):
			return false
		lo = minf(lo, h)
		hi = maxf(hi, h)
	if hi - lo > (0.9 if sand else SLOPE_M):
		return false
	xf.origin.y = lo - (0.12 if sand else 0.03) + float(p["y"])   # a hair into the ground: never floats
	p["xf"] = xf
	return true


func _in_wires(z: float, side: float, lat: float, bx: AABB) -> bool:
	if not wire_lane.is_valid() or pole_runs.is_empty():
		return false
	var wl: Vector2 = wire_lane.call(side)
	var r: float = maxf(bx.size.x, bx.size.z) * 0.5 + 2.0
	if lat + r < wl.x or lat - r > wl.y:
		return false
	for run in pole_runs:
		if z >= float(run[0]) - 25.0 and z <= float(run[1]) + 25.0 and signf(side) == float(run[2]):
			return true
	return false


func _commit(pieces: Array, name: String, z: float, side: float, lat: float, tier: int) -> void:
	var gi: int = groups.size()
	groups.append({"name": name, "z": z, "side": side, "lat": lat, "tier": tier})
	for p in pieces:
		clear.take(_box(p))
		items.append({"id": p["id"], "xf": p["xf"], "z": p["z"], "group": gi, "tier": int(p["tier"]), "face": p["face"]})
