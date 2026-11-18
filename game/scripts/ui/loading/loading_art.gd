class_name LoadingArt
extends RefCounted
## T-473: the drawings of the loading screen, all by code (no image in the APK): a soft round glow texture (one small
## GradientTexture2D shared by every glow) and a dekotora truck seen from the side as neon tubes: cab-over cab with
## visor and roof deck, long box with marker lamps, big chrome bumper, three wheels. Drawn ONCE (static _draw); the
## screen makes it breathe by the modulate of the halo layer only.

const TRUCK_LEN: float = 12.6      # drawing units (x from -0.5 at the rear lamp to 12.1 at the bumper)
const TRUCK_H: float = 4.4

## Soft edges for the rival's portrait (some portraits still carry the dark studio background of the concept image):
## the picture fades out to the left, the bottom and a little at the right, so it melts into the seigaiha.
const PORTRAIT_SHADER := """
shader_type canvas_item;
uniform float fade_left = 0.32;
uniform float fade_right = 0.06;
uniform float fade_bottom = 0.38;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a = smoothstep(0.0, fade_left, UV.x) * smoothstep(0.0, fade_right, 1.0 - UV.x) * smoothstep(0.0, fade_bottom, 1.0 - UV.y);
	COLOR = c * COLOR * vec4(1.0, 1.0, 1.0, a);
}
"""

static var _glow: Texture2D
static var _portrait_mat: ShaderMaterial


static func portrait_material() -> ShaderMaterial:
	if _portrait_mat == null:
		var sh := Shader.new()
		sh.code = PORTRAIT_SHADER
		_portrait_mat = ShaderMaterial.new()
		_portrait_mat.shader = sh
	return _portrait_mat


static func glow_texture() -> Texture2D:
	if _glow == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.35))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_glow = t
	return _glow


## Closed outlines of the truck in drawing units (y up, ground at 0).
static func outlines() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	out.append(PackedVector2Array([Vector2(0.0, 0.95), Vector2(0.0, 4.05), Vector2(8.25, 4.05), Vector2(8.25, 0.95)]))   # box
	out.append(PackedVector2Array([Vector2(8.5, 0.95), Vector2(8.5, 3.5), Vector2(9.0, 3.78), Vector2(11.15, 3.78),
			Vector2(11.6, 3.3), Vector2(11.72, 1.25), Vector2(11.6, 0.95)]))                                            # cab
	out.append(PackedVector2Array([Vector2(10.0, 3.55), Vector2(11.2, 3.55), Vector2(11.45, 2.65), Vector2(10.0, 2.65)]))   # windscreen
	out.append(PackedVector2Array([Vector2(8.75, 3.78), Vector2(8.75, 4.3), Vector2(11.0, 4.3), Vector2(11.9, 3.98),
			Vector2(11.15, 3.78)]))                                                                                    # roof deck / visor
	out.append(PackedVector2Array([Vector2(10.9, 0.35), Vector2(12.1, 0.35), Vector2(12.1, 1.0), Vector2(10.9, 1.0)]))     # chrome bumper
	out.append(PackedVector2Array([Vector2(0.45, 1.35), Vector2(0.45, 3.65), Vector2(7.8, 3.65), Vector2(7.8, 1.35)]))     # mural frame
	out.append(PackedVector2Array([Vector2(8.95, 1.1), Vector2(8.95, 3.35), Vector2(9.85, 3.35), Vector2(9.85, 1.1)]))     # door
	return out


## Open lines: side mirror arm, grille slats and the seigaiha waves painted on the box (the mural).
static func strokes() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	out.append(PackedVector2Array([Vector2(11.5, 3.25), Vector2(12.05, 3.45), Vector2(12.05, 2.75)]))
	for y in [1.45, 1.7, 1.95]:
		out.append(PackedVector2Array([Vector2(11.25, y), Vector2(11.68, y)]))
	for cx in [2.2, 4.1, 6.0]:
		for r in [0.55, 1.0, 1.45]:
			var arc := PackedVector2Array()
			for i in 13:
				var a: float = PI * float(i) / 12.0
				arc.append(Vector2(cx + cos(a) * r, 1.4 + sin(a) * r * 0.9))
			out.append(arc)
	return out


static func wheels() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1.55, 0.55), Vector2(2.85, 0.55), Vector2(10.15, 0.55)])


## Marker lamps along the box (top and bottom edges) and the rocket lamps at the rear.
static func lamps() -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 11:
		var x: float = 0.35 + float(i) * 0.75
		out.append(Vector2(x, 4.05))
		out.append(Vector2(x, 0.95))
	for i in 5:
		out.append(Vector2(9.0 + float(i) * 0.48, 4.3))
	return out


## Draws the truck in `rect` (keeps the proportions, sits on the bottom edge). `halo` = wide soft pass (the layer that
## breathes), else the bright tube with its white core and the amber lamps.
static func draw_truck(ci: CanvasItem, rect: Rect2, tube: Color, halo: bool) -> void:
	var k: float = minf(rect.size.x / TRUCK_LEN, rect.size.y / TRUCK_H)
	var origin := Vector2(rect.position.x + (rect.size.x - TRUCK_LEN * k) * 0.5 + 0.5 * k, rect.end.y)
	var to_px := func(p: Vector2) -> Vector2: return origin + Vector2(p.x * k, -p.y * k)
	var w: float = maxf(k * 0.07, 1.5)
	for line in outlines():
		var pts := PackedVector2Array()
		for p in line:
			pts.append(to_px.call(p))
		pts.append(pts[0])
		if halo:
			ci.draw_polyline(pts, Color(tube, 0.16), w * 5.0, true)
			ci.draw_polyline(pts, Color(tube, 0.22), w * 2.6, true)
		else:
			ci.draw_polyline(pts, tube, w, true)
			ci.draw_polyline(pts, Color(KitPalette.NEON_CORE, 0.85), maxf(w * 0.35, 1.0), true)
	for c in wheels():
		var cp: Vector2 = to_px.call(c)
		if halo:
			ci.draw_circle(cp, 0.62 * k, Color(tube, 0.14))
		else:
			ci.draw_arc(cp, 0.55 * k, 0.0, TAU, 28, tube, w, true)
			ci.draw_arc(cp, 0.22 * k, 0.0, TAU, 16, Color(KitPalette.CHROME, 0.8), maxf(w * 0.5, 1.0), true)
	for line in strokes():
		var pts := PackedVector2Array()
		for p in line:
			pts.append(to_px.call(p))
		if halo:
			ci.draw_polyline(pts, Color(tube, 0.12), w * 3.0, true)
		else:
			ci.draw_polyline(pts, Color(tube, 0.75), maxf(w * 0.6, 1.0), true)
	if not halo:
		for l in lamps():
			ci.draw_circle(to_px.call(l), maxf(k * 0.07, 1.2), KitPalette.LED_AMBER)
		for i in 3:                                                       # rocket lamps on the rear bumper
			var y: float = 1.35 + float(i) * 0.45
			ci.draw_line(to_px.call(Vector2(-0.45, y)), to_px.call(Vector2(0.0, y)), KitPalette.LED_RED, maxf(k * 0.12, 2.0))
		var ground_y: float = origin.y + 1.0                              # floor line under the wheels
		ci.draw_line(Vector2(rect.position.x - k, ground_y), Vector2(rect.end.x + k, ground_y), Color(tube, 0.35), 1.0)
