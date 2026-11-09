class_name CockpitDeco
extends RefCounted
## T-325: the interior part of the workshop (slot "interior", one at a time) seen from the driver's seat, in 3D:
##  interior_tufted     -> button-tufted burgundy velvet on the dash top, headliner, doors and seat + pink neon lines
##                         (CockpitShell skin) — the same look as the part's windshield art;
##  interior_curtain    -> red pleated valance over the top of the windshield with gold piping and gold bead tassels,
##                         gathered side curtains at the A-pillars with gold tie-backs;
##  interior_chandelier -> crystal chandelier hanging from the header (swings with the truck: CockpitView).
## No interior part = the factory cab (plain plastic and cloth).

const PARTS: Array[String] = ["interior_tufted", "interior_curtain", "interior_chandelier"]


## Flags for CockpitShell. T-348: the colours / finishes of the regions come from CockpitTrim.PARTS (tufted velvet on
## the dash top, headliner, door inserts, seats, bunk; gold trim...), not from here.
static func skin(interior: String) -> Dictionary:
	match interior:
		"interior_curtain":
			return {"curtain": true}
	return {}


static func build(mb: CockpitMesh, lay: Dictionary, interior: String, quality: int) -> void:
	match interior:
		"interior_tufted":
			_neon(mb, lay)
		"interior_curtain":
			_curtain(mb, lay, quality)


static func _neon(mb: CockpitMesh, lay: Dictionary) -> void:
	var iw: float = lay["half_w"]
	var wt: Vector3 = lay["ws_top"]
	var wb: Vector3 = lay["ws_bot"]
	var dd: float = lay["dash_depth"]
	mb.tube("neon", PackedVector3Array([Vector3(-iw + 0.05, wt.y + 0.01, wt.z + 0.03), Vector3(iw - 0.05, wt.y + 0.01, wt.z + 0.03)]),
			PackedFloat32Array([0.006]), 6, false, true)
	mb.tube("neon", PackedVector3Array([Vector3(-iw + 0.05, wb.y - 0.03, wb.z + dd - 0.015),
			Vector3(iw - 0.05, wb.y - 0.03, wb.z + dd - 0.015)]), PackedFloat32Array([0.005]), 6, false, true)


## Pleated valance across the header: hangs `drop` m over the glass, scalloped hem with gold piping and beads.
static func _curtain(mb: CockpitMesh, lay: Dictionary, quality: int) -> void:
	var iw: float = lay["half_w"]
	var wt: Vector3 = lay["ws_top"]
	var top_y: float = wt.y + 0.02
	var nx: int = 72 if quality >= 1 else 40
	var scallop: float = 0.14
	var pleat: float = 0.055
	var rows: int = 4
	var grid: Array = []
	for i in nx + 1:
		var x: float = lerpf(-iw + 0.02, iw - 0.02, float(i) / nx)
		var hem: float = 0.20 + 0.045 * absf(sin(PI * (x + iw) / scallop))
		var col: Array = []
		for j in rows + 1:
			var v: float = float(j) / rows
			var y: float = top_y - hem * v
			var z: float = CockpitShell.zf(lay, y) + 0.035 + 0.011 * sin(TAU * x / pleat) * (0.4 + 0.6 * v)
			col.append(Vector3(x, y, z))
		grid.append(col)
	for i in nx:
		for j in rows:
			var a: Vector3 = grid[i][j]
			var b: Vector3 = grid[i + 1][j]
			var c: Vector3 = grid[i + 1][j + 1]
			var d: Vector3 = grid[i][j + 1]
			var n: Vector3 = (b - a).cross(d - a).normalized()
			if n.z < 0.0:
				n = -n
			mb.tri("curtain", a, b, c, n, n, n, Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y))
			mb.tri("curtain", a, c, d, n, n, n, Vector2(a.x, a.y), Vector2(c.x, c.y), Vector2(d.x, d.y))
	var hem_pts := PackedVector3Array()
	for i in nx + 1:
		hem_pts.append((grid[i][rows] as Vector3) + Vector3(0, 0, 0.004))
	mb.tube("gold", hem_pts, PackedFloat32Array([0.0055]), 6)
	var top_pts := PackedVector3Array()
	for i in range(0, nx + 1, 4):
		top_pts.append((grid[i][0] as Vector3) + Vector3(0, -0.006, 0.006))
	mb.tube("gold", top_pts, PackedFloat32Array([0.008]), 6)
	# gold bead tassels where two scallops meet
	var x: float = -iw + scallop
	while x < iw - 0.05:
		var y: float = top_y - 0.20
		var p := Vector3(x, y - 0.012, CockpitShell.zf(lay, y) + 0.04)
		mb.tube("gold", PackedVector3Array([p + Vector3(0, 0.012, 0), p - Vector3(0, 0.02, 0)]), PackedFloat32Array([0.0018]), 3)
		mb.ellipsoid("gold", p - Vector3(0, 0.03, 0), Vector3(0.009, 0.012, 0.009), 4, 8)
		x += scallop
	# gathered side curtains at the A-pillars, tied back with gold cord
	var wb: Vector3 = lay["ws_bot"]
	for s in [-1.0, 1.0]:
		for k in 4:
			var px: float = s * (iw - 0.03 - k * 0.032)
			var pts := PackedVector3Array()
			var rr := PackedFloat32Array()
			for j in 7:
				var v: float = float(j) / 6.0
				var y: float = lerpf(top_y, wb.y + 0.03, v)
				var pinch: float = 1.0 - 0.55 * exp(-pow((v - 0.55) / 0.12, 2.0))
				var zz: float = CockpitShell.zf(lay, y) + 0.05
				pts.append(Vector3(px + s * 0.03 * (1.0 - pinch), y, zz))
				rr.append(0.019 * pinch + 0.004)
			mb.tube("curtain", pts, rr, 7 if quality >= 1 else 5)
		var ty: float = lerpf(top_y, wb.y + 0.03, 0.55)
		var tie := PackedVector3Array()
		var tc := Vector3(s * (iw - 0.065), ty, CockpitShell.zf(lay, ty) + 0.05)
		for i in 15:
			var a: float = TAU * i / 14.0
			tie.append(tc + Vector3(cos(a) * 0.06, sin(a) * 0.012, sin(a) * 0.03))
		mb.tube("gold", tie, PackedFloat32Array([0.005]), 5, true)
		mb.ellipsoid("gold", tc + Vector3(-s * 0.06, -0.03, 0.0), Vector3(0.012, 0.03, 0.012), 5, 8)


## Chandelier, built around its own pivot (the hanging point) so the view can swing it. Returns the node.
static func chandelier(lay: Dictionary, look: CockpitLook, quality: int) -> Node3D:
	var wt: Vector3 = lay["ws_top"]
	var eye: Vector3 = lay["eye"]
	var cy: float = lay["ceil_y"]
	var hang := Vector3(eye.x * 0.3, cy, wt.z + 0.05)       # centre of the cab, a little towards the driver's view
	var short_cab: bool = eye.z - hang.z < 0.45               # American day cab: little room in front of the eyes
	var drop: float = maxf(cy - (eye.y + (0.28 if short_cab else 0.16)), 0.12)   # the crystals end just above the eye line
	var mb := CockpitMesh.new()
	if short_cab:                                              # 70% size; the chain still reaches the same point
		mb.xf = Transform3D(Basis.from_scale(Vector3.ONE * 0.7), Vector3.ZERO)
		drop /= 0.7
	var links: int = int(drop / 0.025)
	for i in links:                                            # chain
		var y: float = -0.02 - i * 0.025
		var ring := PackedVector3Array()
		for k in 9:
			var a: float = TAU * k / 8.0
			var off: Vector3 = Vector3(cos(a) * 0.006, sin(a) * 0.012, 0) if i % 2 == 0 else Vector3(0, sin(a) * 0.012, cos(a) * 0.006)
			ring.append(Vector3(0, y, 0) + off)
		mb.tube("gold", ring, PackedFloat32Array([0.0018]), 4, true)
	mb.ellipsoid("gold", Vector3(0, -0.006, 0), Vector3(0.03, 0.012, 0.03), 4, 10)   # ceiling cup
	var body := Vector3(0, -drop, 0)
	mb.ellipsoid("gold", body, Vector3(0.022, 0.03, 0.022), 5, 10)
	var tiers: Array = [[0.095, 0.0, 8], [0.06, -0.07, 6]]
	for t in tiers:
		var r: float = t[0]
		var dy: float = t[1]
		var n: int = t[2]
		var ring := PackedVector3Array()
		for k in 25:
			var a: float = TAU * k / 24.0
			ring.append(body + Vector3(cos(a) * r, dy, sin(a) * r))
		mb.tube("gold", ring, PackedFloat32Array([0.003]), 5, true)
		for k in n:
			var a: float = TAU * (k + 0.5) / n
			var p: Vector3 = body + Vector3(cos(a) * r, dy, sin(a) * r)
			mb.tube("gold", PackedVector3Array([body + Vector3(0, dy * 0.5, 0), p]), PackedFloat32Array([0.0022]), 4)
			mb.crystal("crystal", p - Vector3(0, 0.03, 0), 0.011, 0.012, 0.03, 6)
			if dy == 0.0:
				mb.ellipsoid("bulb", p + Vector3(0, 0.016, 0), Vector3(0.007, 0.012, 0.007), 4, 6)
	mb.crystal("crystal", body - Vector3(0, 0.13, 0), 0.02, 0.03, 0.06, 8)
	var res: Array = mb.commit()
	var pivot := Node3D.new()
	pivot.name = "Chandelier"
	pivot.position = hang
	var mi := MeshInstance3D.new()
	mi.mesh = res[0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var keys: Array = res[1]
	for s in keys.size():
		mi.set_surface_override_material(s, look.mat(String(keys[s])))
	pivot.add_child(mi)
	pivot.set_meta("tris", mb.tris)
	return pivot
