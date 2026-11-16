class_name MeshyPropThemes
extends RefCounted
## T-427: pure data. Which group of Meshy props goes where on each route, and how each group is arranged.
## Group item = [model id, along (m, + = forward along the road), out (m beyond the group lateral, + = away from the
## road), facing, extra yaw (rad), scale, tier, y (m above the ground: 0, or the top of the object below it)].
## Facing: ROAD = front to the road, turned a bit to the oncoming traffic; BACK = front to the oncoming traffic.
## Tier = lowest quality that shows the item (0 low, 1 medium, 2 high); the group itself also has a tier.

enum Face { ROAD, BACK }

const WORK := "work"          # road works yard (obras): rodovia, serra
const REST := "rest"          # roadside stop: vending machines, phone booth, street lamp (cidade/beira de estrada)
const SHRINE := "shrine"      # hokora with stone lanterns (templo/Kyoto feeling): serra, litoral
const PORT := "port"          # containers, crates, tyres (porto/industria): litoral perto de Yokohama
const DUNES := "dunes"        # sand mounds on the beach (praia/duna): litoral, lado do mar
const BILL := "billboard"     # billboard with the art of the route (KitProps art)
const TOLL := "toll"          # extra booths beside the toll plaza
const SIGN := "sign"          # one blank sign with its face from Godot

const GROUPS: Dictionary = {
	WORK: [
		["jersey_t420", -1.05, 0.45, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["jersey_t420", 1.05, 0.45, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["barricade_t420", -3.6, 0.9, Face.BACK, 0.2, 1.0, 0, 0.0],
		["cone_t420", -5.2, 0.5, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["cone_t420", -6.6, 1.0, Face.ROAD, 0.4, 1.0, 1, 0.0],
		["cone_t420", 3.0, 0.5, Face.ROAD, 0.0, 1.0, 1, 0.0],
		["drum_t420", 3.1, 1.8, Face.ROAD, 0.6, 1.0, 1, 0.0],
		["drum_t420", -2.4, 2.3, Face.ROAD, 1.1, 1.0, 2, 0.0],
		["sand_dune_t420", 0.6, 3.7, Face.ROAD, 0.7, 0.55, 2, 0.0],
		["tire_stack_t420", 5.2, 1.6, Face.ROAD, 0.3, 1.0, 2, 0.0],
	],
	REST: [
		["vending_t420", -0.4, 0.6, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["vending_t420", 0.35, 0.6, Face.ROAD, 0.0, 1.0, 1, 0.0],
		["phone_booth_t420", 1.75, 0.75, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["street_lamp_t420", -2.3, 1.4, Face.ROAD, 0.0, 1.0, 1, 0.0],
		["crates_t420", 4.2, 1.4, Face.ROAD, 0.15, 1.0, 2, 0.0],
		["sign_stop_t420", -4.2, 0.4, Face.ROAD, -0.35, 1.0, 1, 0.0],
	],
	SHRINE: [
		["shrine_t420", 0.0, 1.5, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["stone_lantern_t420", -1.9, 0.5, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["stone_lantern_t420", 1.9, 0.5, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["stone_lantern_t420", -3.3, 0.5, Face.ROAD, 0.0, 0.85, 2, 0.0],
		["stone_lantern_t420", 3.3, 0.5, Face.ROAD, 0.0, 0.85, 2, 0.0],
	],
	PORT: [
		["container_t420", 0.0, 1.7, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["container_t420", 0.25, 1.7, Face.ROAD, 0.05, 1.0, 1, 2.59],
		["container_t420", -0.4, 4.6, Face.ROAD, -0.03, 1.0, 2, 0.0],
		["crates_t420", 4.6, 1.2, Face.ROAD, 0.1, 1.0, 0, 0.0],
		["tire_stack_t420", -4.4, 0.9, Face.ROAD, 0.0, 1.0, 1, 0.0],
		["tire_stack_t420", -5.8, 1.5, Face.ROAD, 0.9, 1.0, 2, 0.0],
		["drum_t420", 4.3, 3.1, Face.ROAD, 0.4, 1.0, 2, 0.0],
	],
	DUNES: [
		["sand_dune_t420", 0.0, 0.0, Face.ROAD, 0.0, 1.0, 0, 0.0],
		["sand_dune_t420", 6.0, 2.2, Face.ROAD, 1.3, 0.7, 1, 0.0],
		["sand_dune_t420", -5.5, 1.4, Face.ROAD, 2.2, 0.8, 2, 0.0],
	],
	BILL: [
		["billboard_t420", 0.0, 0.0, Face.ROAD, 0.0, 1.0, 0, 0.0],
	],
}

## Lateral (m from the centre line) where each group starts (its "out" = 0), tried in this order.
const LATERALS: Dictionary = {
	WORK: [14.9, 16.5, 18.0], REST: [14.9, 16.0, 18.5], SHRINE: [15.0, 17.0, 19.5], PORT: [15.2, 17.5, 20.5],
	DUNES: [27.0, 29.0, 31.0], BILL: [24.0, 27.5, 21.5],
}

## Per route: [group, position (fraction of the length), side (-1 left, +1 right), tier, sign spec ({} unless SIGN)].
## Japan drives on the left: signs and most roadside stops are on the left; the coast has the sea on the right.
const PLANS: Dictionary = {
	"kanto_1_coast": [
		[PORT, 0.10, -1, 0], [SIGN, 0.16, -1, 0, {"id": "sign_blue_guide_t420", "face": "guide"}],
		[REST, 0.22, -1, 0], [DUNES, 0.30, 1, 1], [BILL, 0.36, -1, 1], [WORK, 0.545, -1, 0],
		[SIGN, 0.52, 1, 0, {"id": "sign_green_arm_t420", "face": "green"}], [SHRINE, 0.57, -1, 1], [DUNES, 0.63, 1, 0],
		[SIGN, 0.67, -1, 1, {"id": "sign_message_t420", "face": "msg", "lines": ["この先 渋滞", "2km"]}],
		[PORT, 0.72, -1, 2], [REST, 0.79, -1, 1], [SIGN, 0.84, -1, 1, {"id": "sign_blue_guide_t420", "face": "guide"}],
		[DUNES, 0.90, 1, 2],
	],
	"kanto_3_mountain": [
		[SHRINE, 0.09, -1, 0], [SIGN, 0.15, -1, 0, {"id": "sign_message_t420", "face": "msg", "lines": ["霧 注意", "速度落とせ"]}],
		[REST, 0.21, -1, 0], [WORK, 0.31, 1, 0], [SIGN, 0.37, -1, 1, {"id": "sign_blue_guide_t420", "face": "guide"}],
		[SHRINE, 0.43, 1, 1], [BILL, 0.50, -1, 1], [WORK, 0.62, -1, 1],
		[SIGN, 0.69, 1, 0, {"id": "sign_green_arm_t420", "face": "green"}], [SHRINE, 0.76, -1, 0], [REST, 0.86, 1, 2],
		[SHRINE, 0.93, 1, 2],
	],
	"kanto_2_viaduct": [
		[SIGN, 0.22, -1, 0, {"id": "sign_diamond_t420", "face": "text", "lines": ["渋滞", "注意"], "barrier": true}],
		[SIGN, 0.47, -1, 1, {"id": "sign_round_t420", "face": "atlas", "atlas": "spd_50", "barrier": true}],
		[SIGN, 0.66, -1, 0, {"id": "sign_diamond_t420", "face": "text", "lines": ["合流", "注意"], "barrier": true}],
	],
}
## Signs put before every road works yard (same side): [distance before the yard (m), sign spec].
const WORK_SIGNS: Array = [
	[170.0, {"id": "sign_diamond_t420", "face": "text", "lines": ["工事", "中"]}],
	[95.0, {"id": "sign_round_t420", "face": "atlas", "atlas": "spd_50"}],
]
const SIGN_LAT: float = 14.4            # ground signs: just behind the barrier
const GUIDE_SCALE: float = 1.5          # the blue guide sign from Meshy is small (2,4 m): 3,6 m wide in the game
const TOLL_LAT: float = 10.4            # extra booths: between the outer island (7,6 m) and the barrier (13 m)


static func plan(route_id: String) -> Array:
	return PLANS.get(route_id, PLANS["kanto_1_coast"])


## Every model this route may use (prefetch: MeshyProps3D.prefetch).
static func models_of(route_id_: String) -> Array[String]:
	var out: Array[String] = ["toll_booth_t420"]
	for e in plan(route_id_):
		var ids: Array = []
		if String(e[0]) == SIGN:
			ids.append(String(e[4]["id"]))
		else:
			for it in GROUPS[String(e[0])]:
				ids.append(String(it[0]))
			if String(e[0]) == WORK:
				for ws in WORK_SIGNS:
					ids.append(String(ws[1]["id"]))
		for id in ids:
			if not id in out:
				out.append(id)
	return out
