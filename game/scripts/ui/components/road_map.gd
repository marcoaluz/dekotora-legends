class_name RoadMap
extends Control
## T-304: the road map of the campaign (Kanto) drawn in 2D for the CAMPANHA screen: sea and coast of Sagami / Tokyo bays
## and the Izu peninsula (simplified real geography), Mt Fuji, the cities of each stretch (RouteDef.places) and the
## three stretches as roads: won = gold, the current one = pink neon running, open = cream, locked by Fame = grey dashed
## with a padlock. The player's truck pin sits at the start of the current stretch (at the end of the last one when all
## is won) and the boss's face (Rival1 portrait) marks the end of his stretch. Only _draw: no 3D, cheap on the phone.

const LON0: float = 138.45
const LON1: float = 140.22
const LAT0: float = 34.86
const LAT1: float = 35.95
## City -> (longitude, latitude).
const CITY: Dictionary = {
	"Yokohama": Vector2(139.64, 35.44), "Fujisawa": Vector2(139.49, 35.34), "Chigasaki": Vector2(139.40, 35.33),
	"Odawara": Vector2(139.16, 35.26), "Atami": Vector2(139.07, 35.10), "Tóquio": Vector2(139.69, 35.69),
	"Kawasaki": Vector2(139.70, 35.53), "Shinagawa": Vector2(139.73, 35.61), "Chiba": Vector2(140.12, 35.61),
	"Saitama": Vector2(139.65, 35.86), "Hakone": Vector2(139.10, 35.23), "Gotemba": Vector2(138.93, 35.31),
	"Fujinomiya": Vector2(138.62, 35.22), "Numazu": Vector2(138.86, 35.10), "Kofu": Vector2(138.57, 35.66),
}
## Road of each stretch through its cities (map order, not the contract order).
const ROADS: Dictionary = {
	"kanto_1_coast": ["Yokohama", "Fujisawa", "Chigasaki", "Odawara", "Atami"],
	"kanto_2_viaduct": ["Saitama", "Tóquio", "Shinagawa", "Kawasaki", "Chiba"],
	"kanto_3_mountain": ["Hakone", "Gotemba", "Numazu", "Fujinomiya", "Kofu"],
}
const FUJI := Vector2(138.73, 35.36)
## Sea polygon (lon, lat), clockwise from the south-west corner: Suruga bay, Izu, Sagami bay, Miura, Tokyo bay, Boso.
const SEA: Array[Vector2] = [Vector2(138.40, 34.50), Vector2(138.40, 35.02), Vector2(138.62, 35.10), Vector2(138.78, 35.11),
	Vector2(138.88, 35.02), Vector2(138.80, 34.86), Vector2(138.93, 34.64), Vector2(139.12, 34.86), Vector2(139.08, 35.06),
	Vector2(139.15, 35.24), Vector2(139.40, 35.30), Vector2(139.56, 35.28), Vector2(139.64, 35.14), Vector2(139.73, 35.26),
	Vector2(139.66, 35.42), Vector2(139.76, 35.56), Vector2(139.90, 35.64), Vector2(140.06, 35.58), Vector2(139.95, 35.32),
	Vector2(139.82, 35.00), Vector2(139.95, 34.90), Vector2(140.20, 35.05), Vector2(140.35, 35.18), Vector2(140.35, 34.50)]
const SEA_COL := Color("#0b1630")
const LAND_COL := Color("#2a1a12")
const COAST_COL := Color("#c9a24a")
const PINK := Color("#ff2e88")
const CREAM := Color("#f3e3c0")
const GREY := Color("#7d7f8c")

## Per stretch: {id, number, state: "won" | "current" | "open" | "locked"}.
var stretches: Array[Dictionary] = []
var player_at: Vector2 = Vector2.INF      # lon/lat of the player's pin
var boss_at: Vector2 = Vector2.INF        # lon/lat of the boss mark
var boss_face: Texture2D
var _t: float = 0.0
var _font: Font
var _jp: Font


## State of every stretch for this profile (`next` = the CAMPANHA stretch, null = all won). Pure: tests use it.
static func states(gs: Node, next: RouteDef) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var n: int = 0
	for r in FreightMarket.all_routes():
		n += 1
		var st: String = "locked"
		if next != null and String(r.id) == String(next.id):
			st = "current"
		elif gs.route_won(String(r.id)):
			st = "won"
		elif gs.route_unlocked(r):
			st = "open"
		out.append({"id": String(r.id), "number": n, "state": st, "rival": String(r.rival_id)})
	return out


func setup(gs: Node, next: RouteDef) -> void:
	stretches = states(gs, next)
	var last_won: String = ""
	for s in stretches:
		if s["state"] == "current":
			player_at = _city(String((ROADS.get(s["id"], [""]) as Array)[0]))
		elif s["state"] == "won":
			last_won = String(s["id"])
		var rv_id: String = String(s["rival"])
		if rv_id != "" and ResourceLoader.exists("res://data/rivals/%s.tres" % rv_id):
			var rv: RivalDef = load("res://data/rivals/%s.tres" % rv_id) as RivalDef
			if rv.boss:
				var road: Array = ROADS.get(s["id"], [])
				if not road.is_empty():
					boss_at = _city(String(road[road.size() - 1]))
				var p: String = RivalFigure.portrait_path(rv.figure)
				if p != "":
					boss_face = load(p) as Texture2D
	if player_at == Vector2.INF and last_won != "":
		var road2: Array = ROADS.get(last_won, [])
		player_at = _city(String(road2[road2.size() - 1])) if not road2.is_empty() else Vector2.INF


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = Vector2(360, 270)
	_font = UiTheme.heading_font(true)
	_jp = load(UiTheme.BODY_FONT) as Font


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


static func _city(name: String) -> Vector2:
	return CITY.get(name, Vector2.INF)


## lon/lat -> pixels of this control (keeps the real aspect, centred).
func to_px(ll: Vector2) -> Vector2:
	var w_deg: float = (LON1 - LON0) * cos(deg_to_rad(35.3))
	var h_deg: float = LAT1 - LAT0
	var k: float = minf(size.x / w_deg, size.y / h_deg)
	var off := (size - Vector2(w_deg, h_deg) * k) * 0.5
	return off + Vector2((ll.x - LON0) * cos(deg_to_rad(35.3)) * k, (LAT1 - ll.y) * k)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, LAND_COL)
	var sea := PackedVector2Array()
	for p in SEA:
		sea.append(to_px(p))
	if Geometry2D.triangulate_polygon(sea).is_empty():
		push_warning("RoadMap: sea polygon is not simple")
	draw_colored_polygon(sea, SEA_COL)
	for i in 3:                                               # wave lines on the sea
		var y: float = size.y * (0.78 + 0.07 * i)
		for x in range(0, int(size.x), 26):
			var c := Vector2(float(x) + 13.0 * (i % 2), y)
			if Geometry2D.is_point_in_polygon(c, sea):
				draw_arc(c, 7.0, PI * 1.1, PI * 1.9, 6, Color(0.25, 0.4, 0.7, 0.35), 1.0)
	var coast := sea.duplicate()
	coast.append(sea[0])
	draw_polyline(coast, Color(COAST_COL, 0.7), 1.5, true)
	_fuji(to_px(FUJI))
	for s in stretches:
		_road(s)
	for s in stretches:
		_badge(s)
	if boss_at != Vector2.INF:
		_boss_mark(to_px(boss_at))
	if player_at != Vector2.INF:
		var pp: Vector2 = to_px(player_at)
		if boss_at != Vector2.INF and pp.distance_to(to_px(boss_at)) < 30.0:
			pp += Vector2(34, 10)                                 # beside the boss (all won: the player reached him)
		_player_pin(pp)
	draw_rect(r, COAST_COL, false, 2.0)


func _fuji(p: Vector2) -> void:
	var h: float = 26.0
	draw_colored_polygon(PackedVector2Array([p + Vector2(-22, 6), p + Vector2(0, -h + 6), p + Vector2(22, 6)]), Color("#3b4a6b"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -h + 15), p + Vector2(0, -h + 6), p + Vector2(7, -h + 15),
		p + Vector2(3, -h + 13), p + Vector2(0, -h + 16), p + Vector2(-3, -h + 13)]), Color("#e8eef8"))


func _road(s: Dictionary) -> void:
	var road: Array = ROADS.get(s["id"], [])
	var pts := PackedVector2Array()
	for c in road:
		if CITY.has(c):
			pts.append(to_px(CITY[c]))
	if pts.size() < 2:
		return
	match String(s["state"]):
		"won":
			draw_polyline(pts, Color(0, 0, 0, 0.5), 6.0, true)
			draw_polyline(pts, UiTheme.GOLD, 3.5, true)
		"current":
			draw_polyline(pts, Color(PINK, 0.25), 11.0, true)                  # neon halo
			draw_polyline(pts, PINK, 4.0, true)
			_dashes(pts, Color(1, 0.85, 0.95), 6.0, 10.0, fmod(_t * 28.0, 16.0))   # light running along the road
		"open":
			draw_polyline(pts, Color(0, 0, 0, 0.5), 5.0, true)
			draw_polyline(pts, CREAM, 2.5, true)
		_:
			_dashes(pts, GREY, 6.0, 6.0, 0.0)
	for p in pts:
		draw_circle(p, 3.0, Color(0.05, 0.04, 0.06))
		draw_circle(p, 2.0, CREAM if s["state"] != "locked" else GREY)
	var first: String = String(road[0])
	var last: String = String(road[road.size() - 1])
	for c in [first, last]:
		if boss_at != Vector2.INF and CITY[c] == boss_at:
			continue                                          # the boss mark stands there
		var p2: Vector2 = to_px(CITY[c])
		_label(p2 + Vector2(5, -5), c, 9, CREAM if s["state"] != "locked" else GREY)


## Dashed polyline (dash on, gap off) with a phase (the running light of the current stretch).
func _dashes(pts: PackedVector2Array, col: Color, on: float, off: float, phase: float) -> void:
	var acc: float = -phase
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var len: float = a.distance_to(b)
		var d: float = 0.0
		while d < len:
			var cyc: float = fposmod(acc + d, on + off)
			var seg: float = minf((on - cyc) if cyc < on else (on + off - cyc), len - d)
			if cyc < on:
				draw_line(a.lerp(b, d / len), a.lerp(b, minf(d + seg, len) / len), col, 2.5, true)
			d += maxf(seg, 0.5)
		acc += len


## Stretch number in a circle at the middle of its road (lock when locked, check when won).
func _badge(s: Dictionary) -> void:
	var road: Array = ROADS.get(s["id"], [])
	if road.size() < 2:
		return
	var p: Vector2 = to_px(CITY[road[road.size() / 2]]) + Vector2(0, -16)
	var st: String = String(s["state"])
	var col: Color = {"won": UiTheme.GOLD, "current": PINK, "open": CREAM}.get(st, GREY)
	draw_circle(p, 10.0, Color(0.03, 0.02, 0.05, 0.9))
	draw_arc(p, 10.0, 0.0, TAU, 24, col, 2.0, true)
	var txt: String = str(int(s["number"]))
	if st == "won":
		txt = "✓"
	_label(p + Vector2(-10, 4), txt, 12, col, 20.0, HORIZONTAL_ALIGNMENT_CENTER)
	if st == "locked":
		draw_rect(Rect2(p + Vector2(6, 2), Vector2(8, 6)), GREY)
		draw_arc(p + Vector2(10, 2), 3.0, PI, TAU, 8, GREY, 1.5)


## The boss at the end of his road: his face (Rival1 portrait) in a gold ring, with the crest 王 under it.
func _boss_mark(p: Vector2) -> void:
	var c: Vector2 = p + Vector2(0, -26)
	var rad: float = 19.0
	draw_line(p, c + Vector2(0, rad), UiTheme.GOLD, 2.0, true)
	draw_circle(c, rad + 3.0, Color(0, 0, 0, 0.6))
	draw_circle(c, rad, Color("#2a120c"))
	if boss_face != null:
		var tw: float = float(boss_face.get_width())
		var src := Rect2(tw * 0.3, tw * 0.15, tw * 0.4, tw * 0.4)
		draw_texture_rect_region(boss_face, Rect2(c - Vector2(rad, rad) * 0.92, Vector2(rad, rad) * 1.84), src)
	draw_arc(c, rad, 0.0, TAU, 32, UiTheme.GOLD, 2.5, true)
	_label(c + Vector2(-30, rad + 14), Tr.t("briefing.boss_short"), 9, UiTheme.GOLD, 60.0, HORIZONTAL_ALIGNMENT_CENTER)


## The player's truck: a cyan pin with a small truck, pulsing.
func _player_pin(p: Vector2) -> void:
	var pulse: float = 0.5 + 0.5 * sin(_t * 4.0)
	draw_circle(p, 9.0 + pulse * 5.0, Color(UiTheme.CYAN, 0.18 * (1.0 - pulse) + 0.08))
	var head: Vector2 = p + Vector2(0, -18)
	draw_colored_polygon(PackedVector2Array([p, head + Vector2(-8, 4), head + Vector2(8, 4)]), UiTheme.CYAN)
	draw_circle(head, 10.0, UiTheme.CYAN)
	draw_rect(Rect2(head + Vector2(-6, -3), Vector2(8, 6)), Color(0.04, 0.05, 0.1))      # box
	draw_rect(Rect2(head + Vector2(2, -1), Vector2(4, 4)), Color(0.04, 0.05, 0.1))       # cab
	_label(head + Vector2(-30, -14), Tr.t("briefing.you"), 9, UiTheme.CYAN, 60.0, HORIZONTAL_ALIGNMENT_CENTER)


func _label(p: Vector2, txt: String, sz: int, col: Color, w: float = -1.0, al: int = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string_outline(_font, p, txt, al, w, sz, 3, Color(0, 0, 0, 0.85))
	draw_string(_font, p, txt, al, w, sz, col)
