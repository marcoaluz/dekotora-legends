class_name ProfileCoins
extends RefCounted
## T-485: HOOK ONLY (stub), like GemProvider. What a name change costs after the first one (switch
## `perfil_troca_nome_custo`, OFF). Marco (T-491): the currency is GEMS and the price is ShopCatalog.rename_gems (100);
## the 1st change stays free. The gems live on the server (Wallet + ShopActions), so this stub still has no balance and
## spend() always answers "unavailable": with the switch on the change is refused, nothing is charged. Wiring it to
## the server wallet (and the VIP weekly change) is the VIP task, not this hook.

## Tests: force a price (-1 = the catalog's rename_gems).
static var test_price: int = -1


static func rename_price() -> int:
	return test_price if test_price >= 0 else maxi(ShopCatalog.main().rename_gems, 0)


static func balance() -> int:
	return 0


static func can_pay(amount: int) -> bool:
	return amount <= 0


static func spend(amount: int) -> Dictionary:
	if amount <= 0:
		return {"ok": true}
	return {"ok": false, "reason": "unavailable"}
