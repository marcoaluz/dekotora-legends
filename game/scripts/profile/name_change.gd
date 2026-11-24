class_name NameChange
extends RefCounted
## T-485: price of changing the driver name in the Profile. Economy frozen (docs/ECONOMIA.md): no real price.
##  - The first change is always free.
##  - The next ones cost something ONLY with the switch `perfil_troca_nome_custo` ON (data/economy/flags.tres, OFF) and
##    a price above zero (ProfileCoins.rename_price = ShopCatalog.rename_gems, 100 gems, Marco T-491). Switch off =
##    always free.
## The account server keeps its own rule (1 free, then 1 every 30 days, T-456) when the account is on.
##
## T-496: with the shop's `vip` or `loja_gemas` switch on, the name change follows the SERVER ("server flow"):
##  - the server counts the changes and the last one (VipPerks, inside the wallet: an edited save cannot reset them);
##  - wait between changes: 30 days (catalog), VIP 7 days (vip.tres: 1 per week; VipState.rename_cooldown_days);
##  - the price (same switch as above) is paid with the SERVER's gems (Wallet.spend_gems, VipActions "name_change");
##  - online: every change goes to the server; offline: only the first one (free, local, like before).
## Both switches off = exactly the T-485 rules above.

const FLAG := "perfil_troca_nome_custo"
const DAY_S: int = 86400
## Local profile (perfil): the change asked to the server and not confirmed yet {name, n}.
const WAIT_KEY := "name_wait"


static func server_flow() -> bool:
	return ShopFlags.is_on("vip") or ShopFlags.is_on("loja_gemas")


static func _count(profile: Dictionary) -> int:
	return VipPerks.renames(profile) if server_flow() else ProfileInfo.renames(profile)


## Cost of the NEXT change for this profile (0 = free).
static func cost(profile: Dictionary) -> int:
	if _count(profile) == 0 or not EconomyFlags.is_on(FLAG):
		return 0
	return maxi(ProfileCoins.rename_price(), 0)


## Server flow: seconds until the next change is allowed (0 = now). The first change never waits.
static func wait_s(profile: Dictionary, now_s: int = -1) -> int:
	if not server_flow() or VipPerks.renames(profile) == 0:
		return 0
	var at: int = VipPerks.rename_at(profile)
	if at <= 0:
		return 0
	var t: int = now_s if now_s >= 0 else TimeProvider.now()
	return maxi(at + VipState.rename_cooldown_days(profile) * DAY_S - t, 0)


## {ok, cost, reason, wait_s}: reason "" | "wait" (server flow: too soon) | "no_coins" (has a price and the gems are not
## there; without the server flow the stub never has any).
static func check(profile: Dictionary, now_s: int = -1) -> Dictionary:
	var c: int = cost(profile)
	var w: int = wait_s(profile, now_s)
	if w > 0:
		return {"ok": false, "cost": c, "reason": "wait", "wait_s": w}
	if c > 0 and not ProfileCoins.can_pay(c, profile):
		return {"ok": false, "cost": c, "reason": "no_coins", "wait_s": 0}
	return {"ok": true, "cost": c, "reason": "", "wait_s": 0}


## Applies a LOCAL change that passed check() and NameRules: pays (when it costs) and counts it. Returns check()'s answer.
static func pay(profile: Dictionary) -> Dictionary:
	var r: Dictionary = check(profile)
	if not bool(r["ok"]):
		return r
	if int(r["cost"]) > 0 and not bool(ProfileCoins.spend(int(r["cost"]))["ok"]):
		return {"ok": false, "cost": r["cost"], "reason": "no_coins", "wait_s": 0}
	ProfileInfo.note_rename(profile)
	return r


## Does this change have to go to the server? Server flow and online (any change) or offline after the first (refused).
static func needs_server(profile: Dictionary, online: bool) -> bool:
	return server_flow() and (online or VipPerks.renames(profile) > 0)


# ---------------------------------------------------------------- server side (VipActions "name_change")

## The server's check of a requested name ("" = accept). Reason keys: NameRules codes, "wait", "no_coins", "debt".
static func server_refusal(profile: Dictionary, name: String, now_s: int) -> String:
	if not server_flow():
		return "soon"
	var why: String = NameRules.check(name)
	if why != "":
		return why
	if NameRules.clean(name) == String(VipPerks.peek(profile).get("name", "")) and VipPerks.renames(profile) > 0:
		return "same"
	var r: Dictionary = check(profile, now_s)
	if String(r["reason"]) == "wait":
		return "wait"
	var c: int = int(r["cost"])
	if c > 0:
		var w: String = Wallet.spend_refusal(profile, c)
		if w != "":
			return "debt" if w == "debt" else "no_coins"
	return ""


## Server: charges (server gems) and counts the change. Call only after server_refusal == "". Returns the gems spent.
static func server_apply(profile: Dictionary, name: String, now_s: int) -> int:
	var c: int = cost(profile)
	if c > 0 and not bool(Wallet.spend_gems(profile, c, "rename", "")["ok"]):
		return -1
	VipPerks.note_rename(profile, NameRules.clean(name), now_s)
	ProfileInfo.data(profile)["renames"] = VipPerks.renames(profile)
	return c


# ---------------------------------------------------------------- client: waiting for the server's answer

static func mark_waiting(profile: Dictionary, name: String) -> void:
	ProfileInfo.data(profile)[WAIT_KEY] = {"name": NameRules.clean(name), "n": VipPerks.renames(profile)}


static func waiting(profile: Dictionary) -> String:
	var w: Variant = ProfileInfo.data(profile).get(WAIT_KEY, null)
	return String((w as Dictionary).get("name", "")) if w is Dictionary else ""


## The server's profile arrived (Net._adopt_profile): `old_local` = the profile before, `fresh` = the server's. When the
## change asked here was accepted (the server's count went up with that name) the name goes to Settings; a change still
## waiting is carried over. Returns the name applied ("" = none).
static func on_server_profile(old_local: Dictionary, fresh: Dictionary, settings: Object) -> String:
	var w: Variant = (old_local.get(ProfileInfo.KEY, {}) as Dictionary).get(WAIT_KEY, null)
	if not (w is Dictionary):
		return ""
	var wd: Dictionary = w
	var k: Dictionary = VipPerks.peek(fresh)
	if int(k.get("renames", 0)) <= int(wd.get("n", 0)):
		ProfileInfo.data(fresh)[WAIT_KEY] = wd.duplicate()      # not answered yet
		return ""
	ProfileInfo.data(fresh).erase(WAIT_KEY)
	var accepted: String = String(k.get("name", ""))
	if accepted != String(wd.get("name", "")) or settings == null:
		return ""
	settings.set("player_name", accepted)
	if settings.has_method("save_settings"):
		settings.call("save_settings")
	return accepted
