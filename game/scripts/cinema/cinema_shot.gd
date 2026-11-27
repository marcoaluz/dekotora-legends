class_name CinemaShot
extends RefCounted
## T-515: one shot of the cinema mode, read from a JSON file of tools/cinema/shots/ (the Marco edits them, no code).
## Keys (all optional except "scene"): see tools/cinema/README.md. Times of "cameras" and "events" are seconds of RACE
## time (0 = green light) in race shots and seconds since the screen opened in garage/menu shots.

var data: Dictionary = {}
var name: String = ""
var scene: String = "race"
var duration_s: float = 20.0
var pre_s: float = 0.0                     # seconds kept BEFORE the start mark (countdown, intro)
var start: String = "go"                   # go = green light | open = first frame of the scene
var cameras: Array = []                    # [{at, cam, ...}] sorted by "at"
var events: Array = []                     # [{at, do, ...}] sorted by "at"
var seed: int = 7


static func load_file(path: String) -> CinemaShot:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("CINEMA: nao abriu %s" % path)
		return null
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not parsed is Dictionary:
		push_error("CINEMA: JSON invalido em %s" % path)
		return null
	return from_dict(parsed as Dictionary, path.get_file().get_basename())


static func from_dict(d: Dictionary, fallback_name: String = "shot") -> CinemaShot:
	var s := CinemaShot.new()
	s.data = d
	s.name = String(d.get("name", fallback_name))
	s.scene = String(d.get("scene", "race"))
	s.duration_s = float(d.get("duration_s", 20.0))
	s.pre_s = float(d.get("pre_s", 0.0))
	s.start = String(d.get("start", "go" if s.scene == "race" else "open"))
	s.seed = int(d.get("seed", 7))
	s.cameras = _sorted(d.get("cameras", []) as Array)
	s.events = _sorted(d.get("events", []) as Array)
	return s


static func _sorted(a: Array) -> Array:
	var out: Array = []
	for e in a:
		if e is Dictionary:
			out.append(e)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x.get("at", 0.0)) < float(y.get("at", 0.0)))
	return out


func get_value(key: String, default: Variant) -> Variant:
	return data.get(key, default)


## Camera segment active at time t: {"cam": ..., "at", "end", "u" (0..1 progress), "index"}; {} before the first.
func camera_at(t: float) -> Dictionary:
	var idx: int = -1
	for i in cameras.size():
		if float(cameras[i].get("at", 0.0)) <= t:
			idx = i
	if idx < 0:
		return {}
	var c: Dictionary = (cameras[idx] as Dictionary).duplicate()
	var a: float = float(c.get("at", 0.0))
	var e: float = float(cameras[idx + 1].get("at", 0.0)) if idx + 1 < cameras.size() else duration_s
	c["at"] = a
	c["end"] = e
	c["u"] = clampf((t - a) / maxf(e - a, 0.001), 0.0, 1.0)
	c["index"] = idx
	return c


## Events whose window [at, at + dur] contains t (dur 0 = one instant, fired once by the caller).
func events_at(t: float) -> Array:
	var out: Array = []
	for e in events:
		var a: float = float(e.get("at", 0.0))
		if t >= a and t <= a + float(e.get("dur", 0.0)):
			out.append(e)
	return out
