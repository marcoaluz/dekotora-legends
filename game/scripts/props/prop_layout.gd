class_name PropLayout
extends RefCounted
## T-392: where each workshop prop goes, placed by hand. Pure data (tests read it without building anything).
##
## Entry: {"id": prop id or a code-built piece ("frame" = tool wall + shelf + lamp cables, see PropFrame),
##         "p": Vector3 (pivot position), "yaw": degrees (0 = front to -Z), "tier": lowest Settings.quality that shows it,
##         "big": casts a shadow on the PC (only big floor pieces), "role": "clock" | "map" | "lamp" | ""}.
## GARAGE is in world space of GarageStage (truck centre (0, 0, -6), front to -Z). OFFICE is local to the shop-front
## node of the menu yard (MenuStopT323.store_front: glass line at x = 0.05, yard to +X, terrace deck top y = 0.06).
## Quality tiers: 0 = Baixa (only the pieces that make the place), 1 = Media/phone (no tiny props, no lamp light),
## 2+ = PC (everything, lamp light, shadows on the big pieces).

## Tool wall of the garage: a free-standing steel partition west of the turntable (front face at x = WALL_X).
const WALL_X: float = -12.5
const WALL_Z: Vector2 = Vector2(-9.6, -2.4)      # z from .. to
const WALL_H: float = 2.4
const WALL_T: float = 0.12
## Gap between a prop and what it leans on / stands on (m): keeps the boxes apart in the overlap test.
const GAP: float = 0.012
## Office: deck top and the terrace table (store-front space, from blender/scripts/lib/t323_store.py).
const DECK_Y: float = 0.06
const TABLE_TOP: Vector3 = Vector3(2.6, 0.79, -4.5)
const MULLION_X: float = 0.14                    # outer face of the aluminium mullions (z = -8, -4, 0, 4, 8)
const GLASS_X: float = 0.055


## Yaw (degrees) that turns a prop's front (-Z) to `dir` (unit vector on the floor).
static func yaw_to(dir: Vector3) -> float:
	return rad_to_deg(atan2(-dir.x, -dir.z))


## Pivot for a prop whose BACK leans on the wall plane x = `wall_x` (front to +X), its box centred on `z`, bottom at `y`.
static func on_wall_px(id: String, wall_x: float, z: float, y: float) -> Vector3:
	var b: AABB = PropCatalog.box(id)
	# yaw -90: local x -> world z, local z -> world -x. Back of the box (max local z) touches the wall.
	var back: float = b.end.z
	var cz: float = b.position.x + b.size.x * 0.5
	return Vector3(wall_x + back + GAP, y - b.position.y, z - cz)


static func entry(id: String, p: Vector3, yaw: float, tier: int, big: bool = false, role: String = "") -> Dictionary:
	return {"id": id, "p": p, "yaw": yaw, "tier": tier, "big": big, "role": role}


## The garage hall (GarageStage).
static func garage() -> Array[Dictionary]:
	var w: float = WALL_X
	var e: float = -90.0                                             # front to +X (towards the truck)
	var out: Array[Dictionary] = []
	out.append(entry("frame", Vector3.ZERO, 0.0, 0, true))
	# along the tool wall, north to south: shelf (in the frame), cabinet, bench, compressor
	out.append(entry("tool_cabinet", on_wall_px("tool_cabinet", w, -7.55, 0.0), e, 0, true))
	out.append(entry("worktable", on_wall_px("worktable", w, -5.75, 0.0), e, 0, true))
	out.append(entry("air_compressor", on_wall_px("air_compressor", w, -3.95, 0.0), e, 0, true))
	out.append(entry("pegboard", on_wall_px("pegboard", w, -5.75, 1.2), e, 0))
	out.append(entry("route_map", on_wall_px("route_map", w, -7.55, 1.22), e, 1, false, "map"))
	out.append(entry("wall_clock", on_wall_px("wall_clock", w, -3.95, 1.78), e, 0, false, "clock"))
	out.append(entry("wall_fan", on_wall_px("wall_fan", w, -2.95, 1.62), e, 2))
	out.append(entry("fire_ext", on_wall_px("fire_ext", w, -2.85, 0.3), e, 1))
	# on the bench (top at 0.91 m): PC only
	var top: float = PropCatalog.box("worktable").end.y + GAP
	out.append(entry("desk_lamp", Vector3(w + 0.45, top, -6.4), -120.0, 2))
	out.append(entry("enamel_mug", Vector3(w + 0.55, top, -5.35), -60.0, 2))
	out.append(entry("ashtray", Vector3(w + 0.5, top, -5.0), 0.0, 2))
	out.append(entry("soda_can", Vector3(w + 0.62, top, -6.0), 30.0, 2))
	# on the floor in front of the wall, and the drums / jugs at the north end
	out.append(entry("floor_jack", Vector3(-11.0, 0.0, -3.2), -70.0, 1))
	for p in [Vector3(-12.1, 0.0, -10.25), Vector3(-12.1, 0.0, -10.87), Vector3(-11.5, 0.0, -10.56)]:
		out.append(entry("oil_drum", p, 15.0 + p.z * 40.0, 0))
	out.append(entry("fuel_jug", Vector3(-11.25, 0.0, -11.2), 170.0, 1))
	out.append(entry("fuel_jug", Vector3(-10.75, 0.0, -11.1), 150.0, 1))
	# on the shelf (decks 1 and 3): jugs side by side, front to the truck
	var sx: float = PropFrame.shelf_box().get_center().x
	for k in [[1, -9.1], [1, -8.6], [3, -8.85]]:
		out.append(entry("fuel_jug", Vector3(sx, PropFrame.deck_top(int(k[0])) + GAP, float(k[1])), e, 2))
	# east corner, ahead of the truck on the other side (seen from the rear / left side views)
	for p in [Vector3(11.6, 0.0, -14.2), Vector3(12.2, 0.0, -14.5)]:
		out.append(entry("oil_drum", p, p.x * 30.0, 2))
	out.append(entry("fuel_jug", Vector3(11.3, 0.0, -13.55), -80.0, 2))
	out.append(entry("floor_jack", Vector3(10.7, 0.0, -15.2), 120.0, 2))
	# lamps hanging over the bench (pivot = top of the chain; the cables up to the roof are in the frame)
	for z in [-7.4, -4.4]:
		out.append(entry("factory_lamp", Vector3(w + 1.1, PropFrame.LAMP_TOP, z), 0.0, 1, false, "lamp"))
	return out


## The Campaign "office": the drive-in terrace with the route-map table where Oyassan plans the campaign.
static func office() -> Array[Dictionary]:
	var e: float = -90.0
	var out: Array[Dictionary] = []
	# both on the shop window, next to each other, low enough for the 20:9 phone framing of the Campaign spot
	out.append(entry("wall_clock", on_wall_px("wall_clock", GLASS_X, -4.95, 1.45), e, 0, false, "clock"))
	out.append(entry("route_map", on_wall_px("route_map", GLASS_X, -5.85, 1.12), e, 0, false, "map"))
	out.append(entry("enamel_mug", Vector3(2.62, TABLE_TOP.y + GAP, -5.22), 200.0, 1))
	out.append(entry("fire_ext", Vector3(0.3, DECK_Y + GAP, -3.45), -90.0, 1))
	out.append(entry("oil_drum", Vector3(0.48, DECK_Y + GAP, -7.05), 20.0, 1))
	out.append(entry("fuel_jug", Vector3(1.0, DECK_Y + GAP, -7.2), -60.0, 2))
	out.append(entry("soda_can", Vector3(3.2, DECK_Y + GAP, -6.1), 40.0, 2))
	return out


## Entries of `place` ("garage" | "office") shown at quality `q`.
static func for_quality(place: String, q: int) -> Array[Dictionary]:
	var all: Array[Dictionary] = garage() if place == "garage" else office()
	var out: Array[Dictionary] = []
	for d in all:
		if int(d["tier"]) <= q:
			out.append(d)
	return out


static func xform(d: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(d["yaw"]))), d["p"])
