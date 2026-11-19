class_name BossPortraitFx
extends RefCounted
## T-479: the animation of an N2 boss frame as PURE functions of the time t (seconds): where the shine is, how bright
## the glow layer is and where each moving detail (spark, petal, leaf, streak) is. BossPortrait only applies these
## values, so captures and tests can ask for any instant. Positions are in frame canvas units (BossFrames.canvas).

const SHINE_PERIOD: float = 4.5                  # a shine every 4.5 s ("vida parada" of docs/DIRECAO_UI.md: 3-5 s)
const SHINE_TIME: float = 1.3                    # it takes 1.3 s to cross the frame
const GLOW_PERIOD: float = 1.8
const FX_SIZE: float = 64.0                      # canvas units of the fx sprite at scale 1
const PERIOD: Dictionary = {"rise": 2.4, "fall": 3.4, "orbit": 2.6, "twinkle": 1.7}


## Position of the shine band along the frame diagonal (0 = top-left corner .. 1 = bottom-right); -1 = no shine now.
static func shine(t: float) -> float:
	var u: float = fposmod(t, SHINE_PERIOD)
	if u > SHINE_TIME:
		return -1.0
	return lerpf(-0.2, 1.2, u / SHINE_TIME)


## Alpha of the glow layer (breathes slowly; the lanterns of Takeshi flicker a little).
static func glow_alpha(t: float, kind: String = "") -> float:
	var a: float = 0.74 + 0.26 * sin(t * TAU / GLOW_PERIOD)
	if kind == "twinkle":
		a -= 0.08 * absf(sin(t * 7.3) * sin(t * 3.1))
	return clampf(a, 0.0, 1.0)


## How many moving details: the boss's number on PC, half on the phone (lighter, docs/MOLDURAS_CHEFES.md).
static func count_for(base: int, mobile: bool) -> int:
	return int(ceil(base * 0.5)) if mobile else base


static func _h(i: int, salt: float) -> float:
	return fposmod(sin(float(i) * 12.9898 + salt * 78.233) * 43758.5453, 1.0)


## State of detail i of n at time t: {pos, rot (radians), scale, alpha}.
static func particle(kind: String, i: int, n: int, t: float, shape: int) -> Dictionary:
	var per: float = float(PERIOD.get(kind, 2.5))
	var u: float = fposmod(t / per + float(i) / maxf(1.0, n) + _h(i, 1.0) * 0.3, 1.0)
	var fade: float = sin(u * PI)
	var tb: float = fposmod(float(i) * 0.618 + 0.07, 1.0)
	match kind:
		"rise":
			var s: Array = BossFrames.band_point(shape, tb, BossFrames.BAND * 0.5 + (_h(i, 2.0) - 0.5) * 24.0)
			var p: Vector2 = s[0] + Vector2(sin(u * TAU + i) * 4.0, -u * 36.0)
			return {"pos": p, "rot": u * 2.0, "scale": lerpf(0.42, 0.24, u), "alpha": fade}
		"fall":
			var tt: float = fposmod((tb - 0.5) * 0.7, 1.0)          # the upper part of the frame
			var s2: Array = BossFrames.band_point(shape, tt, 50.0)
			var p2: Vector2 = s2[0] + Vector2(sin(u * TAU * 1.3 + i) * 10.0, u * 64.0)
			return {"pos": p2, "rot": u * TAU * 0.8 + i, "scale": 0.36, "alpha": fade}
		"orbit":
			var s3: Array = BossFrames.band_point(shape, tb + u * 0.2, 54.0)
			var nrm: Vector2 = s3[1]
			return {"pos": s3[0], "rot": nrm.angle() + PI * 0.5, "scale": 0.5, "alpha": fade * 0.9}
		"twinkle":
			var s4: Array = BossFrames.band_point(shape, tb, 56.0)
			return {"pos": s4[0], "rot": 0.0, "scale": 0.12 + 0.3 * fade, "alpha": fade}
	return {"pos": Vector2.ZERO, "rot": 0.0, "scale": 0.0, "alpha": 0.0}
