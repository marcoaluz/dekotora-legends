class_name ProfileCoins
extends RefCounted
## T-485: HOOK ONLY (stub), like GemProvider. The coin a name change would cost after the first one (switch
## `perfil_troca_nome_custo`). Economy frozen: no price (0) and no balance; spend() always answers "unavailable".
## PRECISA MARCO: price and currency (yen? gems?) before turning the switch on.

const RENAME_PRICE: int = 0                 # placeholder: 0 = not priced yet (the change stays free)
## Tests: force a price (-1 = use RENAME_PRICE).
static var test_price: int = -1


static func rename_price() -> int:
	return test_price if test_price >= 0 else RENAME_PRICE


static func balance() -> int:
	return 0


static func can_pay(amount: int) -> bool:
	return amount <= 0


static func spend(amount: int) -> Dictionary:
	if amount <= 0:
		return {"ok": true}
	return {"ok": false, "reason": "unavailable"}
