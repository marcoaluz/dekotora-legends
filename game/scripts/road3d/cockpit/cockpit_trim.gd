class_name CockpitTrim
extends RefCounted
## T-348: what each REGION of the cab interior is made of. Pure data/code (no nodes).
## Decision of Marco (T-348): BOTH styles. The factory cab is SOBER ("Euro Truck": plastics, fabric, leather, rubber
## mat, per dash family); the decorated dekotora style comes from the interior parts of the workshop (T-325: tufted
## velvet, curtains, chandelier), which repaint regions. The regions are separate on purpose so a future interior
## editor can change one at a time: `resolve(family, interior, overrides)` already takes
## overrides = {region: {"finish": String, "color": "#hex", "alt": "#hex"}} (not used by the game yet).
## Every mesh of the cab uses either a region name or a fixed key (rubber, chrome, atlas...) as its material key.

const REGIONS: Array[String] = ["dash", "dash_top", "trim", "liner", "door", "door_insert", "seat", "seat_side",
		"floor", "wheel", "bunk"]

## finish -> shader parameters (CockpitShaders.INTERIOR). ch = detail channel (R grain, G leather, B weave).
const FINISHES: Dictionary = {
	"plastic": {"id": 0, "rough": 0.72, "spec": 0.35, "scale": 9.0, "bump": 0.30, "tone": 0.08, "ch": 0},
	"soft": {"id": 1, "rough": 0.88, "spec": 0.22, "scale": 6.0, "bump": 0.20, "tone": 0.05, "ch": 0},
	"fabric": {"id": 2, "rough": 0.97, "spec": 0.10, "scale": 4.0, "bump": 0.55, "tone": 0.22, "ch": 2},
	"leather": {"id": 3, "rough": 0.52, "spec": 0.45, "scale": 3.0, "bump": 0.75, "tone": 0.12, "ch": 1},
	"carpet": {"id": 4, "rough": 1.0, "spec": 0.05, "scale": 7.0, "bump": 0.8, "tone": 0.30, "ch": 2},
	"mat": {"id": 5, "rough": 0.82, "spec": 0.25, "scale": 6.0, "bump": 0.4, "tone": 0.10, "ch": 0},
	"alu": {"id": 6, "rough": 0.34, "spec": 0.5, "scale": 6.0, "bump": 0.1, "tone": 0.05, "ch": 0, "metal": 0.6},
	"wood": {"id": 7, "rough": 0.30, "spec": 0.55, "scale": 5.0, "bump": 0.2, "tone": 0.15, "ch": 1},
	"tufted": {"id": 8, "rough": 0.82, "spec": 0.25, "scale": 1.0, "bump": 0.0, "tone": 0.0, "ch": 0},
	"velvet": {"id": 2, "rough": 0.95, "spec": 0.15, "scale": 5.0, "bump": 0.35, "tone": 0.25, "ch": 2},
	"quilt": {"id": 12, "rough": 0.5, "spec": 0.42, "scale": 3.0, "bump": 0.5, "tone": 0.10, "ch": 1},
}

## Factory (sober) cab per dash family: region -> [finish, colour, second colour (stitch / grain / button)].
const FACTORY: Dictionary = {
	"jp": {     # Japanese cab-over: warm greys, beige headliner, grey fabric seats with black vinyl bolsters
		"dash": ["plastic", "#9a907f", "#7c7365"], "dash_top": ["soft", "#2e2f31", "#202122"],
		"trim": ["wood", "#4f2e1c", "#26140a"], "liner": ["fabric", "#b3ab9c", "#9a9285"],
		"door": ["plastic", "#4b4a47", "#3a3936"], "door_insert": ["fabric", "#9a907f", "#7c7365"],
		"seat": ["fabric", "#3e4049", "#2c2d30"], "seat_side": ["leather", "#212224", "#55565a"],
		"floor": ["mat", "#1d1d1e", "#121213"], "wheel": ["leather", "#1c1c1e", "#5a5a5e"],
		"bunk": ["fabric", "#2c3242", "#1f2430"]},
	"us": {     # American conventional: tan leather, brown plastics, wood-grain trim strip, carpet
		"dash": ["plastic", "#5b4734", "#3f3123"], "dash_top": ["soft", "#2a231e", "#1e1915"],
		"trim": ["wood", "#7a4523", "#3e1f0d"], "liner": ["fabric", "#9d8f7b", "#857866"],
		"door": ["plastic", "#4a3c30", "#352a21"], "door_insert": ["leather", "#8c6a48", "#d8c7a8"],
		"seat": ["quilt", "#80603f", "#d8c7a8"], "seat_side": ["leather", "#3d2b1f", "#8c6a48"],
		"floor": ["carpet", "#2a221c", "#1a1511"], "wheel": ["leather", "#3a281c", "#a88a62"],
		"bunk": ["fabric", "#4a3a2c", "#3a2c20"]},
	"hayate": { # modern flat cab: graphite, brushed aluminium trim, black leather with light stitching
		"dash": ["plastic", "#33353a", "#25272b"], "dash_top": ["soft", "#1c1e21", "#141518"],
		"trim": ["alu", "#8f959d", "#5c6168"], "liner": ["fabric", "#6c6f75", "#5a5d63"],
		"door": ["plastic", "#2e3034", "#222427"], "door_insert": ["leather", "#3c3f45", "#9aa3ad"],
		"seat": ["quilt", "#1f2023", "#8a5a3a"], "seat_side": ["leather", "#18191c", "#8a939e"],
		"floor": ["mat", "#17181a", "#0f1011"], "wheel": ["leather", "#16171a", "#7fb5ff"],
		"bunk": ["fabric", "#2a2d33", "#1e2126"]},
}

const TUFT_RED := "#6a1424"           # same burgundy as the windshield art of the part (interior_tufted.png)
const CURTAIN_RED := "#9c2a3a"
## Decorated style: what each interior part of the workshop repaints (dekotora: velvet, button tufting, gold).
const PARTS: Dictionary = {
	"interior_tufted": {
		"dash_top": ["tufted", TUFT_RED, "#120508"], "liner": ["tufted", TUFT_RED, "#120508"],
		"door_insert": ["tufted", TUFT_RED, "#120508"], "seat": ["tufted", TUFT_RED, "#120508"],
		"seat_side": ["velvet", "#4a0d18", "#2a070d"], "bunk": ["tufted", TUFT_RED, "#120508"],
		"wheel": ["velvet", "#5a1020", "#d9aa45"], "trim": ["alu", "#c9a04a", "#8a6a2a"]},
	"interior_curtain": {
		"bunk": ["velvet", CURTAIN_RED, "#5a1620"], "seat": ["velvet", "#7a2030", "#4a1018"],
		"trim": ["alu", "#c9a04a", "#8a6a2a"]},
	"interior_chandelier": {
		"trim": ["alu", "#d8dce2", "#9aa0a8"], "seat": ["velvet", "#3b2a4a", "#24182e"]},
}


static func family_ok(family: String) -> String:
	return family if FACTORY.has(family) else "jp"


## Region table for a cab: {region: {"finish", "color", "alt"}}.
static func resolve(family: String, interior: String = "", overrides: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {}
	var base: Dictionary = FACTORY[family_ok(family)]
	var deco: Dictionary = PARTS.get(interior, {})
	for r in REGIONS:
		var e: Array = deco.get(r, base[r])
		out[r] = {"finish": String(e[0]), "color": Color(String(e[1])), "alt": Color(String(e[2]))}
		var o: Dictionary = overrides.get(r, {}) as Dictionary
		if not o.is_empty():
			if FINISHES.has(String(o.get("finish", ""))):
				out[r]["finish"] = String(o["finish"])
			if o.has("color"):
				out[r]["color"] = Color(String(o["color"]))
			if o.has("alt"):
				out[r]["alt"] = Color(String(o["alt"]))
	return out


## True when the region is painted by the interior part (decorated), false = factory.
static func decorated(interior: String, region: String) -> bool:
	return (PARTS.get(interior, {}) as Dictionary).has(region)
