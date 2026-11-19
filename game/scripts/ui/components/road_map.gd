class_name RoadMap
extends Control
## T-304 -> T-313: the "Choose the highway" map of the CAMPANHA screen. Two relief textures made from PUBLIC data
## (Natural Earth coast + SRTM/ETOPO1 relief, docs/CREDITOS_MAPA.md; blender/scripts/build_t313_map.py): the Japan view
## (Kansai to Tōhoku) and the chapter view (Kantō). It opens on Japan with the region plates (blue signs, romaji;
## future chapters with a padlock) and zooms into the chapter: the road of each stage (won = gold, current = pink neon
## dots running, locked = grey dashes + padlock), the stop cities, the boss's face at the end of his road and the
## player's truck, which drives from the last stop to the current one. Tap toggles Japan / chapter. Only _draw.

## Bounds (lon0, lat0, dlon, dlat) of the two textures: the SAME numbers as their .json (the test compares).
const JAPAN_TEX := "res://assets/ui/map/japan_relief.png"
const JAPAN_RECT := Rect2(129.8, 32.6, 14.0, 8.0)
const KANTO_TEX := "res://assets/ui/map/kanto_relief.png"
const KANTO_RECT := Rect2(138.25, 34.85, 2.1, 1.2)
const LAT_REF: float = 36.0                     # cos(lat) of the equirectangular textures
## City -> (longitude, latitude) (public geography).
const CITY: Dictionary = {
	"Yokohama": Vector2(139.64, 35.44), "Fujisawa": Vector2(139.49, 35.34), "Chigasaki": Vector2(139.40, 35.33),
	"Odawara": Vector2(139.16, 35.26), "Atami": Vector2(139.07, 35.10), "Tóquio": Vector2(139.69, 35.69),
	"Kawasaki": Vector2(139.70, 35.53), "Shinagawa": Vector2(139.73, 35.61), "Chiba": Vector2(140.12, 35.61),
	"Saitama": Vector2(139.65, 35.86), "Hakone": Vector2(139.10, 35.23), "Gotemba": Vector2(138.93, 35.31),
	"Fujinomiya": Vector2(138.62, 35.22), "Numazu": Vector2(138.86, 35.10), "Kofu": Vector2(138.57, 35.66),
	"Osaka": Vector2(135.50, 34.69), "Nagoya": Vector2(136.91, 35.18), "Sendai": Vector2(140.87, 38.27),
	"Niigata": Vector2(139.04, 37.92), "Nagano": Vector2(138.19, 36.65),
}
## Road of each route through its cities (map order).
const ROADS: Dictionary = {
	"kanto_1_coast": ["Yokohama", "Fujisawa", "Chigasaki", "Odawara", "Atami"],
	"kanto_2_viaduct": ["Saitama", "Tóquio", "Shinagawa", "Kawasaki", "Chiba"],
	"kanto_3_mountain": ["Hakone", "Gotemba", "Numazu", "Fujinomiya", "Kofu"],
}
const PINK := Color("#ff2e88")
const CREAM := Color("#f3e3c0")
const GREY := Color("#8a8c99")
const SEA := Color("#123a6b")
const PLATE_BLUE := Color("#0f4f9c")
const ZOOM_DELAY: float = 0.7
const ZOOM_S: float = 1.3
const DRIVE_S: float = 1.6

## Per stage: {id, number, boss, state, route, from, to, rival}.
var stops: Array[Dictionary] = []
var chapter: CampaignChapterDef
var future: Array[Dictionary] = []
var player_at: Vector2 = Vector2.INF        # lon/lat where the truck stops
var drive_from: Vector2 = Vector2.INF       # lon/lat where it starts driving (INF = no drive)
var boss_at: Vector2 = Vector2.INF
var boss_face: Texture2D
var player_avatar: Dictionary = {}          # T-485: the Profile photo (AvatarDraw.local) in a round badge over the truck
var zoom: float = 0.0                       # 0 = Japan view .. 1 = chapter view
var want_chapter: bool = true
var _t: float = 0.0
var _font: Font
var _japan: Texture2D
var _kanto: Texture2D


## State of every stage of `ch` for this profile. Pure (tests).
static func states(gs: Node, ch: CampaignChapterDef) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in ch.stages:
		var rv: RivalDef = s.rival()
		out.append({"id": String(s.id), "number": s.number, "boss": s.boss, "state": gs.campaign_status(s),
			"route": String(s.route_id), "from": s.from_city, "to": s.to_city, "rival": String(rv.id) if rv != null else ""})
	return out


## `moved_from` = stage id whose end the truck drives from (just won), "" = no drive.
func setup(gs: Node, ch: CampaignChapterDef, moved_from: String = "") -> void:
	chapter = ch
	stops = states(gs, ch)
	player_avatar = AvatarDraw.local(gs) if gs.get("profile") is Dictionary else {}
	future = CampaignDef.main().future_plates
	var last_end: String = ""
	for s in stops:
		if s["state"] in ["current", "fame"] and player_at == Vector2.INF:
			player_at = _city(String(s["from"]))
		elif s["state"] == "won":
			last_end = String(s["to"])
		if bool(s["boss"]):
			boss_at = _city(String(s["to"]))
			var rv: RivalDef = RivalCatalog.find(String(s["rival"])) if String(s["rival"]) != "" else null
			var p: String = RivalFigure.portrait_path(rv.figure) if rv != null else ""
			if p != "":
				boss_face = load(p) as Texture2D
		if String(s["id"]) == moved_from:
			drive_from = _city(String(s["to"]))
	if player_at == Vector2.INF and last_end != "":
		player_at = _city(last_end)
	if drive_from == player_at:
		drive_from = Vector2.INF


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	custom_minimum_size = Vector2(360, 260)
	_font = UiTheme.heading_font(true)
	_japan = load(JAPAN_TEX) as Texture2D if ResourceLoader.exists(JAPAN_TEX) else null
	_kanto = load(KANTO_TEX) as Texture2D if ResourceLoader.exists(KANTO_TEX) else null
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _process(delta: float) -> void:
	_t += delta
	var target: float = 1.0 if want_chapter and _t > ZOOM_DELAY else 0.0
	zoom = move_toward(zoom, target, delta / ZOOM_S)
	queue_redraw()


## Skips the opening animation (tests / prints).
func settle() -> void:
	_t = ZOOM_DELAY + ZOOM_S + DRIVE_S + 1.0
	zoom = 1.0 if want_chapter else 0.0


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
		want_chapter = not want_chapter
		_t = maxf(_t, ZOOM_DELAY)
		accept_event()


static func _city(name: String) -> Vector2:
	return CITY.get(name, Vector2.INF)


## The lon/lat rectangle on screen now (Japan -> chapter, eased).
func view() -> Rect2:
	var a: Rect2 = JAPAN_RECT
	var b: Rect2 = chapter.map_view if chapter != null else KANTO_RECT
	var e: float = zoom * zoom * (3.0 - 2.0 * zoom)
	# zoom in log space (feels like a camera moving down)
	var sz := Vector2(exp(lerpf(log(a.size.x), log(b.size.x), e)), exp(lerpf(log(a.size.y), log(b.size.y), e)))
	var c: Vector2 = a.get_center().lerp(b.get_center(), e)
	return Rect2(c - sz * 0.5, sz)


## lon/lat -> pixels of this control (keeps the real aspect, centred on the view).
func to_px(ll: Vector2) -> Vector2:
	var v: Rect2 = view()
	var k_lon: float = cos(deg_to_rad(LAT_REF))
	var w_deg: float = v.size.x * k_lon
	var k: float = maxf(size.x / w_deg, size.y / v.size.y)          # cover: no empty band at the sides
	var c: Vector2 = v.get_center()
	return size * 0.5 + Vector2((ll.x - c.x) * k_lon * k, (c.y - ll.y) * k)


func _tex_rect(r: Rect2) -> Rect2:
	var a: Vector2 = to_px(Vector2(r.position.x, r.end.y))
	var b: Vector2 = to_px(Vector2(r.end.x, r.position.y))
	return Rect2(a, b - a)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, SEA)
	if _japan != null:
		draw_texture_rect(_japan, _tex_rect(JAPAN_RECT), false)
	else:
		draw_rect(r, Color("#5d6b3a"))                              # no texture yet: plain land
	if _kanto != null and zoom > 0.0:
		draw_texture_rect(_kanto, _tex_rect(KANTO_RECT), false, Color(1, 1, 1, clampf(zoom * 1.6 - 0.3, 0.0, 1.0)))
	draw_rect(r, Color(0.02, 0.03, 0.08, 0.12))                   # a little darker: the neon reads better
	var drawn: Dictionary = {}
	for i in range(stops.size() - 1, -1, -1):                       # one road per route: the latest stage decides
		var s: Dictionary = stops[i]
		if drawn.has(s["route"]):
			continue
		drawn[s["route"]] = true
		_road(s, _road_state(String(s["route"])))
	for s in stops:
		_stop_labels(s)
	for s in stops:
		if not bool(s["boss"]):
			_badge(s)
	if boss_at != Vector2.INF:
		_boss_mark(to_px(boss_at), _boss_state())
	_plates()
	var tp: Vector2 = _truck_pos()
	if tp != Vector2.INF:
		_truck(tp)
	draw_rect(r, UiTheme.GOLD, false, 2.0)
	_view_chip()


## State shown for a road shared by several stages (Kanto 3 + boss): current/fame wins, then locked, then won.
func _road_state(route_id: String) -> String:
	var st: Array[String] = []
	for s in stops:
		if String(s["route"]) == route_id:
			st.append(String(s["state"]))
	if "current" in st or "fame" in st:
		return "current"
	return "locked" if "locked" in st else "won"


func _boss_state() -> String:
	for s in stops:
		if bool(s["boss"]):
			return String(s["state"])
	return "locked"


func _road(s: Dictionary, st: String) -> void:
	var pts := PackedVector2Array()
	for c in ROADS.get(s["route"], []):
		if CITY.has(c):
			pts.append(to_px(CITY[c]))
	if pts.size() < 2:
		return
	var w: float = lerpf(2.0, 4.0, zoom)
	match st:
		"won":
			draw_polyline(pts, Color(0, 0, 0, 0.55), w + 3.0, true)
			draw_polyline(pts, UiTheme.GOLD, w, true)
		"current":
			draw_polyline(pts, Color(PINK, 0.22), w * 3.2, true)        # neon halo
			_dots(pts, PINK, w * 0.85, 11.0, fmod(_t * 30.0, 11.0))     # dotted line, running
		_:
			_dashes(pts, GREY, w * 0.7, 6.0, 6.0)
	for p in pts:
		draw_circle(p, w * 0.9 + 1.0, Color(0.04, 0.03, 0.06))
		draw_circle(p, w * 0.9, CREAM if st != "locked" else GREY)


func _stop_labels(s: Dictionary) -> void:
	if zoom < 0.5:
		return
	var a: float = clampf((zoom - 0.5) * 2.0, 0.0, 1.0)
	for c in [String(s["from"]), String(s["to"])]:
		if not CITY.has(c) or (bool(s["boss"]) and c == String(s["to"])):
			continue
		var p: Vector2 = to_px(CITY[c])
		draw_circle(p, 5.0, Color(0, 0, 0, 0.6 * a))
		draw_circle(p, 3.5, Color(CREAM, a))
		var tw: float = _font.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var lp: Vector2 = p + Vector2(7, -6) if p.x + 9.0 + tw < size.x else p + Vector2(-tw - 7.0, -6)   # stays inside
		_label(lp, c, 11, Color(CREAM, a))


## Dotted polyline with a phase (the running neon of the current road).
func _dots(pts: PackedVector2Array, col: Color, rad: float, step: float, phase: float) -> void:
	var acc: float = -phase
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var len: float = a.distance_to(b)
		var d: float = fposmod(-acc, step)
		while d < len:
			var p: Vector2 = a.lerp(b, d / len)
			draw_circle(p, rad + 1.5, Color(col, 0.35))
			draw_circle(p, rad, col.lerp(Color.WHITE, 0.35))
			d += step
		acc += len


func _dashes(pts: PackedVector2Array, col: Color, w: float, on: float, off: float) -> void:
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var len: float = a.distance_to(b)
		var d: float = 0.0
		while d < len:
			draw_line(a.lerp(b, d / len), a.lerp(b, minf(d + on, len) / len), col, w, true)
			d += on + off


## Stage number in a circle at the middle of its road (check when won, padlock when locked / Fame missing).
func _badge(s: Dictionary) -> void:
	var road: Array = ROADS.get(s["route"], [])
	if road.size() < 2 or zoom < 0.35:
		return
	var p: Vector2 = to_px(CITY[road[road.size() / 2]]) + Vector2(0, -20)
	var st: String = String(s["state"])
	var col: Color = {"won": UiTheme.GOLD, "current": PINK, "fame": PINK}.get(st, GREY)
	draw_circle(p, 13.0, Color(0.03, 0.02, 0.05, 0.92))
	draw_arc(p, 13.0, 0.0, TAU, 28, col, 2.5, true)
	_label(p + Vector2(-13, 5), "✓" if st == "won" else str(int(s["number"])), 14, col, 26.0, HORIZONTAL_ALIGNMENT_CENTER)
	if st in ["locked", "fame"]:
		padlock(self, p + Vector2(13, 4), 1.0, GREY if st == "locked" else UiTheme.WARN)


## Padlock icon (drawn): body + shackle. `canvas` = any CanvasItem (the screen reuses it).
static func padlock(canvas: CanvasItem, p: Vector2, k: float, col: Color) -> void:
	canvas.draw_rect(Rect2(p + Vector2(-5, -1) * k, Vector2(10, 8) * k), Color(0.05, 0.05, 0.07))
	canvas.draw_rect(Rect2(p + Vector2(-4, 0) * k, Vector2(8, 6) * k), col)
	canvas.draw_arc(p + Vector2(0, -1) * k, 3.2 * k, PI, TAU, 10, col, 1.8 * k, true)


## The boss at the end of his road: his face in a ring (red: still to beat; gold: beaten), "CHEFE" under it.
func _boss_mark(p: Vector2, st: String) -> void:
	var rad: float = lerpf(9.0, 22.0, zoom)
	var c: Vector2 = p + Vector2(0, -rad - 8.0)
	var ring: Color = UiTheme.GOLD if st == "won" else Color("#ff2a2a")
	draw_line(p, c + Vector2(0, rad), ring, 2.0, true)
	draw_circle(c, rad + 6.0, Color(ring, 0.18 + 0.1 * sin(_t * 3.0)))
	draw_circle(c, rad, Color("#1a0606"))
	if boss_face != null:
		var tw: float = float(boss_face.get_width())
		draw_texture_rect_region(boss_face, Rect2(c - Vector2(rad, rad) * 0.92, Vector2(rad, rad) * 1.84), Rect2(tw * 0.3, tw * 0.15, tw * 0.4, tw * 0.4))
	draw_arc(c, rad, 0.0, TAU, 32, ring, 2.5, true)
	if zoom > 0.4:
		_label(c + Vector2(-40, rad + 15), Tr.t("briefing.boss_short"), 11, ring, 80.0, HORIZONTAL_ALIGNMENT_CENTER)
	if st == "locked" or st == "fame":
		padlock(self, c + Vector2(rad - 2.0, rad - 4.0), 1.1, UiTheme.WARN if st == "fame" else GREY)


## Blue highway-style plates with the region names (romaji). The chapter's own plate + the future ones (padlock).
## In the chapter view the plates outside it stick to the border, pointing to where the region is.
func _plates() -> void:
	if chapter != null and zoom < 0.5:                              # the chapter's own plate: only on the Japan view
		_plate(chapter.plate_at, Tr.t(chapter.region_key), false)
	for f in future:
		_plate(Vector2(float(f["lon"]), float(f["lat"])), Tr.t(String(f["key"])), true)


func _plate(ll: Vector2, txt: String, locked: bool) -> void:
	var p: Vector2 = to_px(ll)
	var sz: int = 13
	var tw: float = _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + (26.0 if locked else 14.0)
	var inner := Rect2(Vector2(tw * 0.5 + 6.0, 16.0), size - Vector2(tw + 12.0, 32.0))
	var edge: bool = not inner.has_point(p)
	if edge and zoom < 0.5:
		return                                                       # Japan view: plates off the texture are not drawn
	p = p.clamp(inner.position, inner.end)
	var a: float = 0.8 if edge else 1.0
	var r := Rect2(p - Vector2(tw * 0.5, 11.0), Vector2(tw, 22.0))
	draw_rect(r.grow(2.0), Color(0.9, 0.93, 1.0, a))                  # white border of a road sign
	draw_rect(r, Color(PLATE_BLUE, a))
	_label(r.position + Vector2(7, 16), txt, sz, Color(1, 1, 1, a))
	if locked:
		padlock(self, Vector2(r.end.x - 9.0, r.position.y + 10.0), 0.85, Color(0.9, 0.9, 0.95, a))


## Where the truck is drawn now: driving from the last stop to the current one after the zoom, then parked.
func _truck_pos() -> Vector2:
	if player_at == Vector2.INF:
		return Vector2.INF
	if drive_from == Vector2.INF:
		return to_px(player_at)
	var u: float = clampf((_t - ZOOM_DELAY - ZOOM_S) / DRIVE_S, 0.0, 1.0)
	u = u * u * (3.0 - 2.0 * u)
	return to_px(drive_from.lerp(player_at, u))


func driving_progress() -> float:
	return clampf((_t - ZOOM_DELAY - ZOOM_S) / DRIVE_S, 0.0, 1.0) if drive_from != Vector2.INF else 1.0


## The player's truck: a small cyan dekotora (cab + box) with a pulse under it and "VOCÊ".
func _truck(p: Vector2) -> void:
	var k: float = lerpf(0.7, 1.15, zoom)
	var pulse: float = 0.5 + 0.5 * sin(_t * 4.0)
	draw_circle(p, (10.0 + pulse * 6.0) * k, Color(UiTheme.CYAN, 0.16 * (1.0 - pulse) + 0.08))
	var b: Vector2 = p + Vector2(0, -14.0 * k + sin(_t * 9.0) * 0.8)
	var dir: float = -1.0 if drive_from != Vector2.INF and drive_from.x > player_at.x else 1.0   # faces where it drives
	draw_rect(Rect2(b + Vector2(-9.0, -7.0) * k, Vector2(20, 12) * k), Color(0.04, 0.05, 0.1))      # outline
	draw_rect(Rect2(b + Vector2(-8.0 - 3.0 * dir, -6.0) * k, Vector2(13, 9) * k), UiTheme.CYAN)    # box
	draw_rect(Rect2(b + Vector2(5.0 * dir - 3.0, -3.0) * k, Vector2(6, 6) * k), UiTheme.CYAN.lightened(0.35))   # cab
	draw_circle(b + Vector2(-5, 4) * k, 2.2 * k, Color(0.05, 0.05, 0.08))
	draw_circle(b + Vector2(5, 4) * k, 2.2 * k, Color(0.05, 0.05, 0.08))
	if player_avatar.get("tex", null) != null:            # T-485: the Profile photo in a round badge over the truck
		var ar: float = 11.0 * k
		var below: bool = b.y - 37.0 * k < 16.0                    # near the top edge: the badge goes under the truck
		var ac: Vector2 = b + Vector2(0, (22.0 if below else -22.0) * k)
		draw_circle(ac + Vector2(0, 1.5), ar + 2.5, Color(0, 0, 0, 0.6))
		AvatarDraw.circle(self, player_avatar, ac, ar)
		draw_arc(ac, ar + 1.0, 0.0, TAU, 32, UiTheme.CYAN, 2.0, true)
		_label(b + Vector2(-30, (44.0 if below else -37.0) * k), Tr.t("briefing.you"), 11, UiTheme.CYAN, 60.0, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_label(b + Vector2(-30, -12.0 * k), Tr.t("briefing.you"), 11, UiTheme.CYAN, 60.0, HORIZONTAL_ALIGNMENT_CENTER)


## Small chip in the corner: which view is on (tap the map to switch).
func _view_chip() -> void:
	var txt: String = Tr.t("map.japan") if zoom < 0.5 else (Tr.t(chapter.region_key) if chapter != null else "")
	_label(Vector2(size.x - 210.0, size.y - 10), txt.to_upper(), 12, Color(1, 1, 1, 0.75), 200.0, HORIZONTAL_ALIGNMENT_RIGHT)


func _label(p: Vector2, txt: String, sz: int, col: Color, w: float = -1.0, al: int = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string_outline(_font, p, txt, al, w, sz, 4, Color(0, 0, 0, 0.85 * col.a))
	draw_string(_font, p, txt, al, w, sz, col)
