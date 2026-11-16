class_name FuelTank
extends RefCounted
## T-434: fuel (docs/ECONOMIA.md 4.3). The save keeps ONE number, the instant the tank is full again:
## profile.eco.fuel = {full_at: unix s}. 0 or a past time = full. Each race that spends fuel pushes full_at one
## recharge period further; the amount is how many periods are still missing. Pure functions (now = effective time
## from ClockGuard), so the fuel never grows past a full tank whatever the clock does.


static func _period(p: EconomyParams) -> int:
	return maxi(roundi(p.fuel_recharge_min * 60.0), 1)


## Races left in the tank now (0..tank).
static func amount(state: Dictionary, now: int, p: EconomyParams) -> int:
	var rem: int = maxi(int(state.get("full_at", 0)) - now, 0)
	var missing: int = ceili(float(rem) / float(_period(p)))
	return clampi(p.fuel_tank - missing, 0, p.fuel_tank)


## Spends one unit (false = empty, nothing changes).
static func spend(state: Dictionary, now: int, p: EconomyParams) -> bool:
	if amount(state, now, p) < 1:
		return false
	state["full_at"] = maxi(int(state.get("full_at", 0)), now) + _period(p)
	return true


## Seconds until the next unit comes back (0 = tank full).
static func seconds_to_next(state: Dictionary, now: int, p: EconomyParams) -> int:
	var rem: int = maxi(int(state.get("full_at", 0)) - now, 0)
	if rem <= 0:
		return 0
	var per: int = _period(p)
	return rem - (ceili(float(rem) / float(per)) - 1) * per


static func seconds_to_full(state: Dictionary, now: int) -> int:
	return maxi(int(state.get("full_at", 0)) - now, 0)


## Adds `units` (hooks: ad / gems; never past full).
static func add(state: Dictionary, units: int, now: int, p: EconomyParams) -> void:
	state["full_at"] = maxi(now, int(state.get("full_at", 0)) - units * _period(p))


static func fill(state: Dictionary, now: int) -> void:
	state["full_at"] = mini(int(state.get("full_at", 0)), now)
