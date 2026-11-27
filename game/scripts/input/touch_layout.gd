class_name TouchLayout
extends RefCounted
## T-362: where every on-screen control goes, in HUD units (270 tall on a 16:9 / 20:9 phone; 1 unit = 1,6 dp on a
## 6,5" phone). Pure and tested. Right hand: throttle PEDAL in the bottom-right corner (~15% of the height), a smaller
## brake pedal on its left, PASSING above the throttle, CAMERA above the brake and (T-514) the steering wheel = view
## from the cab above CAMERA (off in Opções > Controles: `cockpit` false). Left hand: the two arrows (64 dp),
## HORN, VOICE and LOOK in an arc above them. PAUSE in the top-left corner. `lefty` mirrors left and right.
## Every control: {center, radius, shape "round"|"pedal", rect (what is drawn), hit (what a finger can touch)}.
## The touch area is bigger than the drawing (round: radius x HIT_MUL; pedals: `hit` reaches the screen edges).

const HIT_MUL: float = 1.25
const PEDALS: Array[String] = ["throttle", "brake"]
const STEER: Array[String] = ["left", "right"]
const HOLD: Array[String] = ["look", "voice"]          # a finger only takes these by landing on them
const TAPS: Array[String] = ["camera", "pause", "cockpit"]   # one-shot buttons (signal on release, near the button)
const EDGE: float = 10.0                               # from the screen / safe-area edge (does not scale)
const BOTTOM: float = 8.0
const THROTTLE := Vector2(34, 42)                      # visible plate at scale 1 (42 / 270 = 15,5% of the height)
const BRAKE := Vector2(28, 34)
const PEDAL_GAP: float = 12.0
const ARROW_R: float = 20.0                            # 64 dp
const ARROW_GAP: float = 14.0
const SMALL_R: float = 15.0                            # 48 dp (44-52 dp)
const PAUSE_R: float = 14.0                              # 45 dp
const PROGRESSIVE_MIN: float = 0.5                     # progressive throttle: bottom of the pedal = 50%
const SCALE_MIN: float = 0.7
const SCALE_MAX: float = 1.3


## `insets` = safe area as Rect2(left, top, right, bottom) in HUD units (RaceHud / SafeArea).
## `cockpit` = show the steering-wheel button (T-514, Settings.touch_cockpit).
static func build(hud: Vector2, s: float, insets: Rect2 = Rect2(), lefty: bool = false, cockpit: bool = true) -> Dictionary:
	var w: float = hud.x
	var h: float = hud.y
	var il: float = insets.size.x if lefty else insets.position.x      # canonical frame: steering left, pedals right
	var ir: float = insets.position.x if lefty else insets.size.x
	var y0: float = h - insets.size.y
	var out: Dictionary = {}
	# --- pedals (right)
	var thr := Rect2(w - ir - EDGE - THROTTLE.x * s, y0 - BOTTOM - THROTTLE.y * s, THROTTLE.x * s, THROTTLE.y * s)
	var brk := Rect2(thr.position.x - PEDAL_GAP * s - BRAKE.x * s, y0 - BOTTOM - BRAKE.y * s, BRAKE.x * s, BRAKE.y * s)
	var mid: float = (brk.end.x + thr.position.x) * 0.5
	var thr_hit := Rect2(mid, thr.position.y - 14.0 * s, w - mid, h - (thr.position.y - 14.0 * s))
	var brk_left: float = brk.position.x - 10.0 * s
	var brk_hit := Rect2(brk_left, brk.position.y - 14.0 * s, mid - brk_left, h - (brk.position.y - 14.0 * s))
	out["throttle"] = _pedal(thr, thr_hit)
	out["brake"] = _pedal(brk, brk_hit)
	out["passing"] = _round(Vector2(thr.get_center().x, thr_hit.position.y - 3.0 - (SMALL_R + 1.0) * s * HIT_MUL), (SMALL_R + 1.0) * s)
	out["camera"] = _round(Vector2(brk.get_center().x - 4.0 * s, brk_hit.position.y - 3.0 - SMALL_R * s * HIT_MUL), (SMALL_R - 1.0) * s)
	if cockpit:                                          # T-514: right above CAMERA (same column, clear of PASSING);
		var cam: Dictionary = out["camera"]              # touch areas 1 unit apart (drawn rims ~13 dp apart), so the
		var cr: float = (SMALL_R - 1.0) * s              # style combo under the clocks keeps its full size on 20:9
		out["cockpit"] = _round((cam["center"] as Vector2) - Vector2(0.0, float(cam["radius"]) * HIT_MUL + 1.0 + cr * HIT_MUL), cr)
	# --- steering (left)
	var ar: float = ARROW_R * s
	var lc := Vector2(il + EDGE + 2.0 + ar, y0 - EDGE - 2.0 - ar)
	var rc := Vector2(lc.x + ar * 2.0 + ARROW_GAP * s, lc.y)
	out["left"] = _round(lc, ar)
	out["right"] = _round(rc, ar)
	# small buttons in an arc over the arrows (never wider than the arrows: the truck's column stays free)
	var up: float = ar * HIT_MUL + 3.0 + SMALL_R * s * HIT_MUL
	out["horn"] = _round(Vector2(lc.x, lc.y - up), SMALL_R * s)
	out["look"] = _round(Vector2(rc.x, rc.y - up), (SMALL_R - 1.0) * s)
	out["voice"] = _round(Vector2((lc.x + rc.x) * 0.5, lc.y - up - 26.0 * s), (SMALL_R - 1.0) * s)
	if lefty:
		for id in out:
			out[id] = _mirror(out[id], w)
		var sw: Dictionary = out["left"]                     # the arrows keep their order: < on the left of >
		out["left"] = out["right"]
		out["right"] = sw
	# --- pause: always the top-left corner (the clocks own the top right)
	var pr: float = PAUSE_R * clampf(s, 0.9, 1.15)
	out["pause"] = _round(Vector2(insets.position.x + 6.0 + pr, insets.position.y + 6.0 + pr), pr)
	return out


static func _round(c: Vector2, r: float) -> Dictionary:
	var hr: float = r * HIT_MUL
	return {"center": c, "radius": r, "shape": "round", "rect": Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0),
		"hit": Rect2(c - Vector2(hr, hr), Vector2(hr, hr) * 2.0)}


static func _pedal(rect: Rect2, hit_rect: Rect2) -> Dictionary:
	return {"center": rect.get_center(), "radius": maxf(rect.size.x, rect.size.y) * 0.5, "shape": "pedal", "rect": rect,
		"hit": hit_rect}


static func _mirror(b: Dictionary, w: float) -> Dictionary:
	var o: Dictionary = b.duplicate()
	var c: Vector2 = b["center"]
	o["center"] = Vector2(w - c.x, c.y)
	for k in ["rect", "hit"]:
		var r: Rect2 = b[k]
		o[k] = Rect2(w - r.end.x, r.position.y, r.size.x, r.size.y)
	return o


## Is the point inside the touch area of the control?
static func hit(b: Dictionary, p: Vector2) -> bool:
	if String(b.get("shape", "round")) == "pedal":
		return (b["hit"] as Rect2).has_point(p)
	return p.distance_to(b["center"]) <= float(b["radius"]) * HIT_MUL


## Does the touch area of the control enter the rectangle `r`? (HUD layout: nothing goes under a finger.)
static func blocks(b: Dictionary, r: Rect2) -> bool:
	if String(b.get("shape", "round")) == "pedal":
		return (b["hit"] as Rect2).intersects(r)
	var c: Vector2 = b["center"]
	var q := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
	return q.distance_to(c) < float(b["radius"]) * HIT_MUL


## Control under `p` among `ids` (the nearest centre wins where two touch areas meet); "" = none.
static func pick(buttons: Dictionary, p: Vector2, ids: Array) -> String:
	var best: String = ""
	var best_d: float = INF
	for id in ids:
		if not buttons.has(id) or not hit(buttons[id], p):
			continue
		var d: float = p.distance_to(buttons[id]["center"])
		if d < best_d:
			best = id
			best_d = d
	return best


## Throttle from the finger height on the pedal: off = always 100%; progressive = 50% at the bottom of the plate
## up to 100% at its top (and above).
static func throttle_amount(b: Dictionary, p: Vector2, progressive: bool) -> float:
	if not progressive:
		return 1.0
	var r: Rect2 = b["rect"]
	var k: float = clampf((r.end.y - p.y) / maxf(r.size.y, 1.0), 0.0, 1.0)
	return lerpf(PROGRESSIVE_MIN, 1.0, k)


## Extra scale from the physical size of the screen (controls keep their size in dp): 1 on a 6,5" phone (2,7" tall
## in landscape), smaller on a tablet, never below 0,6. `px_h` = screen height in pixels (landscape), `dpi` = its DPI.
static func dp_scale(mobile: bool, px_h: float, dpi: float) -> float:
	if not mobile or dpi <= 0.0 or px_h <= 0.0:
		return 1.0
	return clampf(2.7 / (px_h / dpi), 0.6, 1.1)
