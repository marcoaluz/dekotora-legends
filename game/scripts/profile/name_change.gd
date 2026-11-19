class_name NameChange
extends RefCounted
## T-485: price of changing the driver name in the Profile. Economy frozen (docs/ECONOMIA.md): no real price.
##  - The first change is always free.
##  - The next ones cost something ONLY with the switch `perfil_troca_nome_custo` ON (data/economy/flags.tres, OFF) and
##    a price above zero in the coin stub (ProfileCoins.RENAME_PRICE = 0 today). Switch off = always free.
##  - With a price, the payment goes through the coin stub, which today never has coins: the change is refused with
##    "em breve" (nothing is charged). PRECISA MARCO: decide the price and the currency.
## The account server keeps its own rule (1 free, then 1 every 30 days, T-456) when the account is on.

const FLAG := "perfil_troca_nome_custo"


## Cost of the NEXT change for this profile (0 = free).
static func cost(profile: Dictionary) -> int:
	if ProfileInfo.renames(profile) == 0 or not EconomyFlags.is_on(FLAG):
		return 0
	return maxi(ProfileCoins.rename_price(), 0)


## {ok, cost, reason}: reason "" | "no_coins" (has a price and the coins are not there: stub = always).
static func check(profile: Dictionary) -> Dictionary:
	var c: int = cost(profile)
	if c > 0 and not ProfileCoins.can_pay(c):
		return {"ok": false, "cost": c, "reason": "no_coins"}
	return {"ok": true, "cost": c, "reason": ""}


## Applies a change that passed check() and NameRules: pays (when it costs) and counts it. Returns check()'s answer.
static func pay(profile: Dictionary) -> Dictionary:
	var r: Dictionary = check(profile)
	if not bool(r["ok"]):
		return r
	if int(r["cost"]) > 0 and not bool(ProfileCoins.spend(int(r["cost"]))["ok"]):
		return {"ok": false, "cost": r["cost"], "reason": "no_coins"}
	ProfileInfo.note_rename(profile)
	return r
