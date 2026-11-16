class_name RepairQueue
extends RefCounted
## T-434: the free repair shop (docs/ECONOMIA.md 4.4). One mechanic, one job at a time: each part sent to the shop
## is fixed at once in the save (full durability) but carries `ready_at` = the instant it comes back. Until then it
## is "in the shop": out of the truck (not in the race, no Destaque, no level). "Reparar tudo" queues the jobs one
## after the other. Pure functions on profile.owned (id -> {dur, broken, scratch, paid?, ready_at?}).


static func in_shop(own: Dictionary, now: int) -> bool:
	return int(own.get("ready_at", 0)) > now


## When the mechanic is free again (now if idle).
static func queue_end(owned: Dictionary, now: int) -> int:
	var t: int = now
	for id in owned:
		t = maxi(t, int((owned[id] as Dictionary).get("ready_at", 0)))
	return t


## Sends part `id` to the shop for `minutes`; returns the instant it is ready.
static func enqueue(owned: Dictionary, id: String, minutes: float, full_dur: float, now: int) -> int:
	var ready: int = queue_end(owned, now) + maxi(roundi(minutes * 60.0), 1)
	var own: Dictionary = owned.get(id, {}) as Dictionary
	own["dur"] = full_dur
	own["broken"] = false
	own["scratch"] = 0.0
	own["ready_at"] = ready
	owned[id] = own
	return ready


## Jobs still running, in order: [{id, ready_at, left_s}].
static func jobs(owned: Dictionary, now: int) -> Array:
	var out: Array = []
	for id in owned:
		var r: int = int((owned[id] as Dictionary).get("ready_at", 0))
		if r > now:
			out.append({"id": String(id), "ready_at": r, "left_s": r - now})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["ready_at"]) < int(b["ready_at"]))
	return out


## Hook (ad / gems / paying the rest): the part is ready now; the jobs behind it move up by the time it saved.
static func finish_now(owned: Dictionary, id: String, now: int) -> void:
	var own: Dictionary = owned.get(id, {}) as Dictionary
	var r: int = int(own.get("ready_at", 0))
	if r <= now:
		return
	var saved: int = r - now
	var start: int = r
	for j in jobs(owned, now):
		if int(j["ready_at"]) > start:
			var o: Dictionary = owned[String(j["id"])] as Dictionary
			o["ready_at"] = maxi(now, int(o["ready_at"]) - saved)
	own.erase("ready_at")


## Removes the `ready_at` of finished jobs (keeps the save tidy). Returns the ids that came back.
static func collect(owned: Dictionary, now: int) -> Array[String]:
	var back: Array[String] = []
	for id in owned:
		var own: Dictionary = owned[id] as Dictionary
		if own.has("ready_at") and int(own["ready_at"]) <= now:
			own.erase("ready_at")
			back.append(String(id))
	return back
