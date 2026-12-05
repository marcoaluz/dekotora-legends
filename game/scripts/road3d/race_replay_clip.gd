class_name RaceReplayClip
extends RefCounted
## T-611: the clip of the best moment, cut out of RaceReplayRecorder's ring: up to 8 s of what was DRAWN (trucks and
## traffic cars), 30 frames per second, in time order. Reading only; RaceReplay plays it.
## Frame layout (floats): time, then per truck T_STRIDE (position xyz, rotation quaternion xyzw, speed, lean, signal,
## brake 0/1, track z), then per traffic car C_STRIDE (position xyz, quaternion xyzw, distance travelled).

const T_STRIDE: int = 12
const C_STRIDE: int = 8
const JUMP_M: float = 30.0                 # a car that moved more than this between frames was respawned: no blending

var data := PackedFloat32Array()
var stride: int = 1
var n_trucks: int = 0
var n_cars: int = 0
var frames: int = 0
var focus_t: float = 0.0                   # seconds from the first frame to the moment
var other: int = -1                        # the other truck of the moment (-1 = none)
var kind: String = ""
var score: float = 0.0


static func stride_for(trucks: int, cars: int) -> int:
	return 1 + trucks * T_STRIDE + cars * C_STRIDE


func duration() -> float:
	return time_at(frames - 1) if frames > 1 else 0.0


## Seconds from the first frame.
func time_at(i: int) -> float:
	if frames <= 0:
		return 0.0
	return data[clampi(i, 0, frames - 1) * stride] - data[0]


## Index of the last frame at or before `t` (0..frames-2, so i+1 always exists when frames > 1).
func index_at(t: float) -> int:
	var lo: int = 0
	var hi: int = maxi(frames - 2, 0)
	while lo < hi:
		var mid: int = (lo + hi + 1) >> 1
		if time_at(mid) <= t:
			lo = mid
		else:
			hi = mid - 1
	return lo


## Blend factor between frame i and i+1 for time t.
func blend_at(i: int, t: float) -> float:
	if frames < 2:
		return 0.0
	var a: float = time_at(i)
	var b: float = time_at(i + 1)
	return clampf((t - a) / maxf(b - a, 1e-4), 0.0, 1.0)


func truck_offset(k: int) -> int:
	return 1 + k * T_STRIDE


func car_offset(c: int) -> int:
	return 1 + n_trucks * T_STRIDE + c * C_STRIDE


## Transform stored at `off` (relative to the frame start), blended between frames i and i+1.
func pose(off: int, i: int, u: float) -> Transform3D:
	var p0: int = i * stride + off
	var a := Transform3D(Basis(Quaternion(data[p0 + 3], data[p0 + 4], data[p0 + 5], data[p0 + 6])),
			Vector3(data[p0], data[p0 + 1], data[p0 + 2]))
	if u <= 0.0 or i + 1 >= frames:
		return a
	var p1: int = p0 + stride
	var o1 := Vector3(data[p1], data[p1 + 1], data[p1 + 2])
	if a.origin.distance_to(o1) > JUMP_M:
		return a if u < 0.5 else Transform3D(Basis(Quaternion(data[p1 + 3], data[p1 + 4], data[p1 + 5], data[p1 + 6])), o1)
	var q0 := Quaternion(data[p0 + 3], data[p0 + 4], data[p0 + 5], data[p0 + 6])
	var q1 := Quaternion(data[p1 + 3], data[p1 + 4], data[p1 + 5], data[p1 + 6])
	return Transform3D(Basis(q0.slerp(q1, u)), a.origin.lerp(o1, u))


## One float stored at `off + field`, blended (or the nearest frame when `nearest`).
func value(off: int, field: int, i: int, u: float, nearest: bool = false) -> float:
	var v0: float = data[i * stride + off + field]
	if i + 1 >= frames:
		return v0
	var v1: float = data[(i + 1) * stride + off + field]
	if nearest:
		return v0 if u < 0.5 else v1
	return lerpf(v0, v1, u)


## Bytes of the clip (memory report).
func bytes() -> int:
	return data.size() * 4
