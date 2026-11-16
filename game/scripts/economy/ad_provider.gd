class_name AdProvider
extends RefCounted
## T-434: HOOK ONLY (stub). Where a rewarded ad would plug in later. Nothing here calls any SDK or network, and it
## never grants anything: request() always answers "unavailable". The UI shows the buttons as "em breve" only with the
## `ganchos_anuncio` flag on. Docs: docs/ECONOMIA.md section 7 (never to sell parts).
##
## The 3 uses (same names in GemProvider):
##   recover_pay  - get back the payment lost on a race (spoiled cargo, defeat): end of the race
##   rush_repair  - finish a repair of the shop now
##   refuel       - fill the tank now

const USES: Array[String] = ["recover_pay", "rush_repair", "refuel"]


static func available(_use: String) -> bool:
	return false


## ctx: whatever the use needs (amount, part id...). Returns {ok, reason}. Stub: never ok.
static func request(use: String, _ctx: Dictionary = {}) -> Dictionary:
	return {"ok": false, "reason": "unavailable", "use": use}
