extends RefCounted
## T-479: tiny SVG writer for the boss frames (only what Godot's ThorVG reads: path, circle, ellipse, g + transform,
## linear/radial gradients, clipPath, opacity, evenodd). No filters (no blur): the glow is layered strokes.

var w: float = 512.0
var h: float = 512.0
var defs: PackedStringArray = []
var body: PackedStringArray = []
var _n: int = 0


func _init(width: float, height: float) -> void:
	w = width
	h = height


static func f(x: float) -> String:
	var s: String = "%.1f" % x
	return "0" if s == "-0.0" or s == "0.0" else s.trim_suffix(".0")


static func pt(p: Vector2) -> String:
	return f(p.x) + " " + f(p.y)


## "M x y L ... Z" of a polygon.
static func poly_d(pts: PackedVector2Array, closed: bool = true) -> String:
	if pts.is_empty():
		return ""
	var s: PackedStringArray = ["M" + pt(pts[0])]
	for i in range(1, pts.size()):
		s.append("L" + pt(pts[i]))
	if closed:
		s.append("Z")
	return " ".join(s)


func uid(prefix: String) -> String:
	_n += 1
	return "%s%d" % [prefix, _n]


func _stops(stops: Array) -> String:
	var s: String = ""
	for st in stops:
		var op: float = float(st[2]) if st.size() > 2 else 1.0
		s += '<stop offset="%s" stop-color="%s" stop-opacity="%s"/>' % [f(float(st[0])), String(st[1]), f(op)]
	return s


## Linear gradient in canvas coordinates; returns the fill value "url(#id)".
func lin(a: Vector2, b: Vector2, stops: Array) -> String:
	var id: String = uid("lg")
	defs.append('<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="%s" y1="%s" x2="%s" y2="%s">%s</linearGradient>'
		% [id, f(a.x), f(a.y), f(b.x), f(b.y), _stops(stops)])
	return "url(#%s)" % id


func rad(c: Vector2, r: float, stops: Array) -> String:
	var id: String = uid("rg")
	defs.append('<radialGradient id="%s" gradientUnits="userSpaceOnUse" cx="%s" cy="%s" r="%s">%s</radialGradient>'
		% [id, f(c.x), f(c.y), f(r), _stops(stops)])
	return "url(#%s)" % id


## clipPath from a path (evenodd); returns the attribute ' clip-path="url(#id)"'.
func clip(d: String) -> String:
	var id: String = uid("cp")
	defs.append('<clipPath id="%s"><path d="%s" clip-rule="evenodd"/></clipPath>' % [id, d])
	return ' clip-path="url(#%s)"' % id


func add(s: String) -> void:
	body.append(s)


func open_g(attrs: String = "") -> void:
	body.append("<g%s>" % ((" " + attrs.strip_edges()) if attrs != "" else ""))


func close_g() -> void:
	body.append("</g>")


## Filled path. extra = more attributes (stroke, opacity...).
func path(d: String, fill: String, extra: String = "") -> void:
	if d != "":
		body.append('<path d="%s" fill="%s"%s/>' % [d, fill, (" " + extra) if extra != "" else ""])


func evenodd(d: String, fill: String, extra: String = "") -> void:
	path(d, fill, 'fill-rule="evenodd"' + ((" " + extra) if extra != "" else ""))


func stroke(d: String, col: String, width: float, opacity: float = 1.0, extra: String = "") -> void:
	if d != "":
		body.append('<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-opacity="%s" stroke-linecap="round" stroke-linejoin="round"%s/>'
			% [d, col, f(width), f(opacity), (" " + extra) if extra != "" else ""])


func poly(pts: PackedVector2Array, fill: String, extra: String = "") -> void:
	path(poly_d(pts), fill, extra)


func circle(c: Vector2, r: float, fill: String, extra: String = "") -> void:
	body.append('<circle cx="%s" cy="%s" r="%s" fill="%s"%s/>' % [f(c.x), f(c.y), f(r), fill, (" " + extra) if extra != "" else ""])


func ring(c: Vector2, r: float, col: String, width: float, opacity: float = 1.0) -> void:
	body.append('<circle cx="%s" cy="%s" r="%s" fill="none" stroke="%s" stroke-width="%s" stroke-opacity="%s"/>'
		% [f(c.x), f(c.y), f(r), col, f(width), f(opacity)])


func ellipse(c: Vector2, rx: float, ry: float, rot_deg: float, fill: String, extra: String = "") -> void:
	body.append('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" transform="rotate(%s %s %s)" fill="%s"%s/>'
		% [f(c.x), f(c.y), f(rx), f(ry), f(rot_deg), f(c.x), f(c.y), fill, (" " + extra) if extra != "" else ""])


func text(comment: String = "") -> String:
	var s: String = '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s">\n' % [f(w), f(h), f(w), f(h)]
	if comment != "":
		s += "  <!-- %s -->\n" % comment
	if not defs.is_empty():
		s += "  <defs>\n    " + "\n    ".join(defs) + "\n  </defs>\n"
	s += "  " + "\n  ".join(body) + "\n</svg>\n"
	return s
