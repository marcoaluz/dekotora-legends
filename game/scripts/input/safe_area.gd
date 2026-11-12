class_name SafeArea
extends RefCounted
## T-362: safe area of the screen (notch, rounded corners, gesture bar) in HUD units, in one place. The race HUD and
## the on-screen controls both use it. Rect2(left, top, right, bottom) = how far each edge must stay away.
## Only on phones/tablets: on a PC the "safe area" is the desktop work area, unrelated to the window.


static func insets(hud_size: Vector2) -> Rect2:
	if not OS.has_feature("mobile"):
		return Rect2()
	return from_rects(hud_size, DisplayServer.get_display_safe_area(), DisplayServer.window_get_size())


## Pure (tests): `safe` and `window` in pixels, result in HUD units.
static func from_rects(hud_size: Vector2, safe: Rect2i, window: Vector2i) -> Rect2:
	if safe.size.x <= 0 or safe.size.y <= 0 or window.x <= 0 or window.y <= 0:
		return Rect2()
	var k: float = hud_size.x / float(window.x)
	return Rect2(maxf(safe.position.x, 0) * k, maxf(safe.position.y, 0) * k,
			maxf(window.x - safe.end.x, 0) * k, maxf(window.y - safe.end.y, 0) * k)
