class_name RaceCoachPlace
extends RefCounted
## T-630: where Oyassan's box goes during the race, in HUD units (480x270 on a 16:9 PC, 600x270 on a 20:9 phone).
## Pure (tested). The box stands in the left column, right of the radar, and never covers: the player's truck and the
## lanes right in front of it (HudLayout truck column / lanes), the cluster, clocks, combo, position, camera icon,
## mirror, the event warnings, the curve warning, the voice subtitle band and any touch button. It tries the widest box
## first and goes from the top down (up there it covers scenery, low down it would cover the road and the rivals);
## nothing fits = Rect2() (the line waits).

const WIDTHS: Array[float] = [190.0, 176.0, 164.0, 150.0, 140.0, 130.0, 120.0]
const SUB_HALF_W: float = 110.0              # voice subtitle: typical half width (it is centred)
const SUB_H: float = 40.0
const STEP: float = 2.0


## Every rect the box must stay clear of.
static func obstacles(lay: HudLayout, with_subtitle: bool = true) -> Array[Rect2]:
	var w: float = lay.size.x
	var h: float = lay.size.y
	var out: Array[Rect2] = [lay.clocks_rect(), lay.combo_rect(), lay.mirror_rect(), lay.radar,
		Rect2(lay.pos_at, HudLayout.POS * lay.s), Rect2(lay.cam_at, HudLayout.CAM * lay.s)]
	out.append_array(lay.cluster_rects())
	out.append_array(lay.warning_rects())
	out.append(Rect2(w * 0.5 - HudLayout.TRUCK_HALF_W, 0.0, HudLayout.TRUCK_HALF_W * 2.0, h * HudLayout.TRUCK_BOTTOM))
	out.append(Rect2(w * 0.5 - HudLayout.LANES_HALF_W, h * HudLayout.LANES_TOP, HudLayout.LANES_HALF_W * 2.0, h * (1.0 - HudLayout.LANES_TOP)))
	out.append(Rect2(w * 0.5 - 60.0, lay.curve_y, 120.0, 15.0))                          # RaceHud curve warning
	if with_subtitle:
		var fy: float = VoiceSubtitle.Y_FRAC_TOUCH if lay.touch else VoiceSubtitle.Y_FRAC
		out.append(Rect2(w * 0.5 - SUB_HALF_W, h * fy - 6.0, SUB_HALF_W * 2.0, SUB_H))
	return out


## Is `r` a good place? Inside the safe area, clear of every obstacle and touch button.
static func fits(lay: HudLayout, r: Rect2, obs: Array[Rect2]) -> bool:
	if r.position.x < lay.inset_l + HudLayout.M or r.position.y < lay.inset_t + HudLayout.M:
		return false
	if r.end.x > lay.size.x - lay.inset_r - HudLayout.M or r.end.y > lay.size.y - lay.inset_b - HudLayout.M:
		return false
	for o in obs:
		if o.has_area() and r.grow(2.0).intersects(o):
			return false
	for id in lay.buttons:
		if TouchLayout.blocks(lay.buttons[id], r.grow(2.0)):
			return false
	return true


## The box for a given width and `height_of(width)` (Callable float -> float). Without the subtitle band as a last try.
static func place(lay: HudLayout, height_of: Callable) -> Rect2:
	for sub in [true, false]:
		var obs: Array[Rect2] = obstacles(lay, sub)
		var left: float = maxf(lay.radar.end.x + 4.0, lay.inset_l + HudLayout.M)
		var right: float = lay.size.x * 0.5 + HudLayout.TRUCK_HALF_W + 4.0        # right of the truck (narrow screens)
		for bw in WIDTHS:
			var bh: float = float(height_of.call(bw))
			for x0 in [left, right]:
				var y: float = lay.inset_t + HudLayout.M
				while y + bh <= lay.size.y - lay.inset_b - HudLayout.M:
					var r := Rect2(x0, y, bw, bh)
					if fits(lay, r, obs):
						return r
					y += STEP
	return Rect2()
