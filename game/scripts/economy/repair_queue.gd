class_name RepairQueue
extends RefCounted
## T-434: the free repair shop (docs/ECONOMIA.md 4.4). One mechanic, one job at a time: each part sent to the shop
## is fixed at once in the save (full durability) but carries `ready_at` = the instant it comes back. Until then it
## is "in the shop": out of the truck (not in the race, no Destaque, no level). "Reparar tudo" queues the jobs one
## after the other. Pure functions on profile.owned (id -> {dur, broken, scratch, paid?, ready_at?, bay?}).
##
## T-496: VIP = a 2nd mechanic (VipState.mechanics: 2 parts at the same time). Each mechanic is a "bay" with its own
## queue; a job keeps `bay` (no key = bay 0, so old saves and the 1-mechanic game write exactly what they wrote
## before). A new job goes to the bay that is free first. When the VIP ends (fit_mechanics) the part the 2nd mechanic
## was fixing ends at its normal time (bay ORPHAN: it no longer holds any queue) and the parts waiting behind it go to
## the end of the 1st mechanic's queue, each with its own duration.

const ORPHAN: int = -1


static func in_shop(own: Dictionary, now: int) -> bool:
	return int(own.get("ready_at", 0)) > now


static func bay_of(own: Dictionary) -> int:
	return int(own.get("bay", 0))


## When the mechanic of `bay` is free again (now if idle). Default bay 0 = the T-434 single queue.
static func queue_end(owned: Dictionary, now: int, bay: int = 0) -> int:
	var t: int = now
	for id in owned:
		var own: Dictionary = owned[id] as Dictionary
		if bay_of(own) == bay:
			t = maxi(t, int(own.get("ready_at", 0)))
	return t


## The bay that is free first among `mechanics` (ties: the lower one).
static func free_bay(owned: Dictionary, now: int, mechanics: int = 1) -> int:
	var best: int = 0
	var best_t: int = queue_end(owned, now, 0)
	for b in range(1, maxi(mechanics, 1)):
		var t: int = queue_end(owned, now, b)
		if t < best_t:
			best = b
			best_t = t
	return best


## Sends part `id` to the shop for `minutes`; returns the instant it is ready.
static func enqueue(owned: Dictionary, id: String, minutes: float, full_dur: float, now: int, mechanics: int = 1) -> int:
	var bay: int = free_bay(owned, now, mechanics)
	var ready: int = queue_end(owned, now, bay) + maxi(roundi(minutes * 60.0), 1)
	var own: Dictionary = owned.get(id, {}) as Dictionary
	own["dur"] = full_dur
	own["broken"] = false
	own["scratch"] = 0.0
	own["ready_at"] = ready
	if bay != 0:
		own["bay"] = bay
	else:
		own.erase("bay")
	owned[id] = own
	return ready


## Jobs still running, in order: [{id, ready_at, left_s, bay}].
static func jobs(owned: Dictionary, now: int) -> Array:
	var out: Array = []
	for id in owned:
		var own: Dictionary = owned[id] as Dictionary
		var r: int = int(own.get("ready_at", 0))
		if r > now:
			out.append({"id": String(id), "ready_at": r, "left_s": r - now, "bay": bay_of(own)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["ready_at"]) < int(b["ready_at"]))
	return out


## Hook (ad / gems / VIP voucher / paying the rest): the part is ready now; the jobs behind it IN ITS BAY move up by
## the time it saved.
static func finish_now(owned: Dictionary, id: String, now: int) -> void:
	var own: Dictionary = owned.get(id, {}) as Dictionary
	var r: int = int(own.get("ready_at", 0))
	if r <= now:
		return
	var saved: int = r - now
	var bay: int = bay_of(own)
	for j in jobs(owned, now):
		if int(j["ready_at"]) > r and int(j["bay"]) == bay and bay != ORPHAN:
			var o: Dictionary = owned[String(j["id"])] as Dictionary
			o["ready_at"] = maxi(now, int(o["ready_at"]) - saved)
	own.erase("ready_at")
	own.erase("bay")


## Fewer mechanics now (the VIP ended): every bay >= `mechanics` closes. Its running part keeps its time (ORPHAN) and the
## parts waiting behind it go, in order and with their own durations, to the end of the free-first open bay.
## Returns true if something moved.
static func fit_mechanics(owned: Dictionary, mechanics: int, now: int) -> bool:
	var keep: int = maxi(mechanics, 1)
	var closed: Dictionary = {}                     # bay -> [job] in order
	for j in jobs(owned, now):
		var b: int = int(j["bay"])
		if b >= keep:
			if not closed.has(b):
				closed[b] = []
			(closed[b] as Array).append(j)
	if closed.is_empty():
		return false
	for b in closed:
		var list: Array = closed[b]
		var prev: int = int((list[0] as Dictionary)["ready_at"])
		(owned[String((list[0] as Dictionary)["id"])] as Dictionary)["bay"] = ORPHAN
		for i in range(1, list.size()):
			var jd: Dictionary = list[i]
			var dur: int = maxi(int(jd["ready_at"]) - prev, 1)
			prev = int(jd["ready_at"])
			var to: int = free_bay(owned, now, keep)
			var own: Dictionary = owned[String(jd["id"])] as Dictionary
			own.erase("ready_at")                   # out of its old queue before measuring the new one
			own["ready_at"] = queue_end(owned, now, to) + dur
			if to != 0:
				own["bay"] = to
			else:
				own.erase("bay")
	return true


## Removes the `ready_at` (and `bay`) of finished jobs (keeps the save tidy). Returns the ids that came back.
static func collect(owned: Dictionary, now: int) -> Array[String]:
	var back: Array[String] = []
	for id in owned:
		var own: Dictionary = owned[id] as Dictionary
		if own.has("ready_at") and int(own["ready_at"]) <= now:
			own.erase("ready_at")
			own.erase("bay")
			back.append(String(id))
	return back
