class_name VipPerks
extends RefCounted
## T-496: the counters the SERVER keeps for the time shortcuts, the VIP voucher, the name changes and the monthly visual.
## They live inside the wallet (profile.wallet.perks) for one reason: the wallet is never taken from the client
## (Wallet.keep_server_copy), so an edited save cannot reset "voucher used today" or "renamed 2 days ago". Pure functions.
##   perks = {
##     day: "YYYY-MM-DD"        calendar day of the counters below (a new day starts at zero)
##     shortcuts: int           time shortcuts used today: gems or the VIP voucher (cap ShopCatalog.gem_shortcuts_per_day)
##     vouchers: int            VIP vouchers used today (cap VipDef.vouchers_per_day)
##     renames: int, rename_at: int, name: String     name changes accepted by the server, the last one and its name
##     monthly: {"YYYY-MM": part_id}                  monthly visual already received (never taken back)
##   }
## Old wallets get the empty dictionary on first use (no SAVE_VERSION change, same as Wallet).

const KEY := "perks"


static func ensure(p: Dictionary) -> Dictionary:
	var w: Dictionary = Wallet.ensure(p)
	if not (w.get(KEY, null) is Dictionary):
		w[KEY] = {}
	var k: Dictionary = w[KEY]
	var defaults: Dictionary = {"day": "", "shortcuts": 0, "vouchers": 0, "renames": 0, "rename_at": 0, "name": "",
		"monthly": {}}
	for f in defaults:
		if not k.has(f):
			var v: Variant = defaults[f]
			k[f] = (v as Dictionary).duplicate() if v is Dictionary else v
	return k


## Read-only look (no write): {} fields default. For screens on the client.
static func peek(p: Dictionary) -> Dictionary:
	var w: Variant = p.get(Wallet.KEY, null)
	var k: Variant = (w as Dictionary).get(KEY, null) if w is Dictionary else null
	return k as Dictionary if k is Dictionary else {}


## Today's counters (resets them when the day changed).
static func today(p: Dictionary, now_s: int) -> Dictionary:
	var k: Dictionary = ensure(p)
	var d: String = TimeProvider.day_of(now_s)
	if String(k["day"]) != d:
		k["day"] = d
		k["shortcuts"] = 0
		k["vouchers"] = 0
	return k


static func _today_n(p: Dictionary, field: String, now_s: int) -> int:
	var k: Dictionary = peek(p)
	if String(k.get("day", "")) != TimeProvider.day_of(now_s):
		return 0
	return int(k.get(field, 0))


## Time shortcuts left today (gems + voucher share the cap; Marco T-456: 2 per day).
static func shortcuts_left(p: Dictionary, now_s: int) -> int:
	return maxi(ShopCatalog.main().gem_shortcuts_per_day - _today_n(p, "shortcuts", now_s), 0)


## VIP vouchers left today (0 without VIP or when the shortcut cap is reached).
static func vouchers_left(p: Dictionary, now_s: int) -> int:
	var left: int = VipState.vouchers_per_day(p) - _today_n(p, "vouchers", now_s)
	return clampi(left, 0, shortcuts_left(p, now_s))


static func note_shortcut(p: Dictionary, now_s: int, voucher: bool) -> void:
	var k: Dictionary = today(p, now_s)
	k["shortcuts"] = int(k["shortcuts"]) + 1
	if voucher:
		k["vouchers"] = int(k["vouchers"]) + 1


# ---------------------------------------------------------------- name changes

## Name changes made so far: the server's count, or the profile's when higher (an offline first change counts; the
## client can only lie DOWN, and the server's own count is kept).
static func renames(p: Dictionary) -> int:
	return maxi(int(peek(p).get("renames", 0)), ProfileInfo.renames(p))


static func rename_at(p: Dictionary) -> int:
	return int(peek(p).get("rename_at", 0))


static func note_rename(p: Dictionary, name: String, now_s: int) -> void:
	var k: Dictionary = ensure(p)
	k["renames"] = renames(p) + 1
	k["rename_at"] = now_s
	k["name"] = name


# ---------------------------------------------------------------- monthly visual

static func monthly_got(p: Dictionary, month: String) -> String:
	return String((peek(p).get("monthly", {}) as Dictionary).get(month, ""))


static func note_monthly(p: Dictionary, month: String, part_id: String) -> void:
	(ensure(p)["monthly"] as Dictionary)[month] = part_id
