class_name ProfileCoins
extends RefCounted
## T-485: what a name change costs after the first one (switch `perfil_troca_nome_custo`, OFF). Marco (T-491): the
## currency is GEMS and the price is ShopCatalog.rename_gems (100); the 1st change stays free.
## T-496: wired to the SERVER's wallet. With the server flow (NameChange.server_flow: shop switch `vip` or
## `loja_gemas` on) the balance is the wallet the server sent (Wallet: the client's copy is only for showing) and the
## payment happens ON THE SERVER (VipActions "name_change" -> Wallet.spend_gems); spend() here never takes gems.
## Without the server flow it stays the T-485 stub: no balance, a priced change is refused, nothing is charged.

## Tests: force a price (-1 = the catalog's rename_gems).
static var test_price: int = -1


static func rename_price() -> int:
	return test_price if test_price >= 0 else maxi(ShopCatalog.main().rename_gems, 0)


static func balance(profile: Dictionary = {}) -> int:
	if profile.is_empty() or not NameChange.server_flow():
		return 0
	return Wallet.gems(profile)


static func can_pay(amount: int, profile: Dictionary = {}) -> bool:
	if amount <= 0:
		return true
	if profile.is_empty() or not NameChange.server_flow():
		return false
	return Wallet.spend_refusal(profile, amount) == ""


## The client never spends gems (P64): the server does it in VipActions. Free = ok.
static func spend(amount: int) -> Dictionary:
	if amount <= 0:
		return {"ok": true}
	return {"ok": false, "reason": "server" if NameChange.server_flow() else "unavailable"}
