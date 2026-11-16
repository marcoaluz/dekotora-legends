class_name GemProvider
extends RefCounted
## T-434: HOOK ONLY (stub). Premium currency later; today there are no gems: balance 0, nothing can be bought and
## spend() always answers "unavailable". Same 3 uses as AdProvider. The UI shows the buttons as "em breve" only with
## the `ganchos_gemas` flag on. Online, the server will validate it like a purchase (P64).

const USES: Array[String] = ["recover_pay", "rush_repair", "refuel"]


static func balance() -> int:
	return 0


## Gems a use would cost (placeholder for the UI: 0 = not priced yet).
static func cost(_use: String, _ctx: Dictionary = {}) -> int:
	return 0


static func available(_use: String) -> bool:
	return false


static func spend(use: String, _ctx: Dictionary = {}) -> Dictionary:
	return {"ok": false, "reason": "unavailable", "use": use}
