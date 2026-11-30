class_name LegalGate
extends RefCounted
## T-541: the one place the game asks "may this player do X?" about age, terms and the guardian. Static service (no
## autoload): the LegalState of this device is read once from user://account/legal.json.
##
## When the rules are ENFORCED: every window run of the game (PC, phone, demo too). Not enforced: headless runs (the
## dedicated server, the bot clients of tools/net_test.sh, the tests) and, ONLY in a debug build, the capture / debug
## entries of the command line (SKIP_PREFIXES: --shot=, --screen=, --cinema...). A release build never skips.
## Not enforced = nothing is asked and nothing is blocked (the automations keep working as before).
##
## The flow at the opening (LegalFlow over the main menu, before the welcome): light warning (once) -> month/year of
## birth (once; also for an old profile) -> the rules of the band (again when the band changes) -> under 13: blocked;
## 13-17: guardian authorization or "play without authorization now".
## Debug captures: -- --legal=lights|age|rules|block|guardian|pin|panel [--legal-age=YYYY-MM] (a demo state file, never
## the real one); --legal=lobby on the lobby scene shows the closed online with the demo state left by the last capture.

const SKIP_PREFIXES: Array[String] = ["--shot=", "--screen=", "--demo-body=", "--campaign-demo=", "--menu-tour",
		"--menu-focus=", "--no-welcome", "--onboarding", "--profile-demo", "--cinema", "--no-legal"]
const DEMO_PATH := "user://account/demo/legal.json"

static var _state: LegalState = null
static var _enforce: int = -1             # tests: -1 = real rule, 0 = off, 1 = on
static var _debug: int = -1               # tests: -1 = OS.is_debug_build(), 0 = release, 1 = debug
## Tests / captures: fake clock (unix seconds, local). Empty = the system clock.
static var clock: Callable = Callable()
## Play Age Signals (next step, Android plugin): Callable() -> {"lower": int, "upper": int} or {} = no signal.
static var play_signal: Callable = Callable()


static func state() -> LegalState:
	if _state == null:
		_state = LegalState.new(DEMO_PATH if forced_step(OS.get_cmdline_user_args()) != "" else LegalState.PATH)
		_state.load_state()
	return _state


## Tests: a state file of their own and the rules on (`enforce`) as if this were a public window build.
static func use_for_tests(path: String, enforce: bool = true, debug_build: bool = false) -> LegalState:
	_state = LegalState.new(path)
	_state.load_state()
	_enforce = 1 if enforce else 0
	_debug = 1 if debug_build else 0
	return _state


static func reset_tests() -> void:
	_state = null
	_enforce = -1
	_debug = -1
	clock = Callable()
	play_signal = Callable()


static func debug_build() -> bool:
	return _debug == 1 if _debug >= 0 else OS.is_debug_build()


## True when this run follows the age rules (see the header).
static func enforced(args: PackedStringArray = OS.get_cmdline_user_args()) -> bool:
	if _enforce >= 0:
		return _enforce == 1
	if DisplayServer.get_name() == "headless" or "--server" in args or "--bot-client" in args:
		return false
	if forced_step(args) != "":                  # captures of these screens (debug, demo state) follow the rules
		return true
	return not skip_args(args)


## A debug build started by a capture / debug entry (never in a release build).
static func skip_args(args: PackedStringArray) -> bool:
	if not debug_build():
		return false
	for a in args:
		for p in SKIP_PREFIXES:
			if a.begins_with(p):
				return true
	return false


## "" = no debug request; else the screen asked by -- --legal=<step> (debug build only).
static func forced_step(args: PackedStringArray) -> String:
	if not debug_build():
		return ""
	for a in args:
		if a == "--legal":
			return "lights"
		if a.begins_with("--legal="):
			return a.substr(8)
	return ""


# ---------------------------------------------------------------- clock

static func now() -> int:
	return int(clock.call()) if clock.is_valid() else int(Time.get_unix_time_from_system())


## Local time as a unix number (the day changes at local midnight).
static func local_unix() -> int:
	if clock.is_valid():
		return int(clock.call())
	return now() + int(Time.get_time_zone_from_system().get("bias", 0)) * 60


static func year_month() -> Vector2i:
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(local_unix())
	return Vector2i(int(d["year"]), int(d["month"]))


# ---------------------------------------------------------------- queries

static func band() -> String:
	var ym: Vector2i = year_month()
	return state().band_now(ym.x, ym.y)


static func limit_cents() -> int:
	var cat: ShopCatalog = ShopCatalog.main()
	return cat.minor_monthly_limit_brl_cents if cat != null and cat.minor_monthly_limit_brl_cents > 0 else 10000


static func rules() -> Dictionary:
	return AgeRules.rules(band(), state().consent, limit_cents())


## The first screen the opening still needs ("" = nothing): lights | age | rules | block | guardian.
static func needed_step() -> String:
	var st: LegalState = state()
	if not st.lights_seen:
		return "lights"
	if not st.has_age():
		_try_play_signal()
	if not st.has_age():
		return "age"
	var b: String = band()
	if b == AgeRules.UNDER13:
		return "block"
	if st.rules_seen != b:
		return "rules"
	if AgeRules.is_minor(b) and not AgeRules.authorized(st.consent) and st.deferred_at <= 0:
		return "guardian"
	return ""


## The legal screens must show now, over the main menu (`forced_step` captures always; else enforced + needed).
static func wanted(args: PackedStringArray) -> bool:
	if forced_step(args) != "":
		return true
	return enforced(args) and needed_step() != ""


## Online with friends (lobby, auto-connect) and new cloud accounts (guest sign-up, Google).
static func online_ok() -> bool:
	if not enforced():
		return true
	return state().has_age() and bool(rules()["online"])


## Why the online is closed: "" (open) | "age" (not answered) | "guardian" (minor without authorization) |
## "guardian_off" (the guardian turned it off) | "blocked" (under 13).
static func online_reason() -> String:
	if online_ok():
		return ""
	if not state().has_age():
		return "age"
	var r: Dictionary = rules()
	if not bool(r["play"]):
		return "blocked"
	return "guardian" if bool(r["needs_guardian"]) else "guardian_off"


## Age for the shop rules (ShopCatalog.visible_packs). Not enforced (captures, tests): unknown (-1), as before.
static func shop_age() -> int:
	if not enforced():
		return -1
	return AgeRules.shop_age(band())


## The age rule for a real-money purchase ("" = allowed by age; real money itself stays locked by ShopFlags).
## Codes of ShopRules.real_money_refusal + "age" (not answered). Not enforced = "" (debug captures, tests).
static func real_money_refusal(price_cents: int, pack: GemPackDef, profile: Dictionary) -> String:
	if not enforced():
		return ""
	var st: LegalState = state()
	if not st.has_age():
		return "age"
	var b: String = band()
	var cat: ShopCatalog = ShopCatalog.main()
	return ShopRules.real_money_refusal(cat, AgeRules.shop_age(b), bool(rules()["purchases"]),
			spent_month_cents(profile), price_cents, pack)


## Real money spent this month (reference prices of the catalog: the price paid comes from Google Play).
static func spent_month_cents(profile: Dictionary) -> int:
	var w: Variant = profile.get(Wallet.KEY, {})
	if not (w is Dictionary):
		return 0
	var rec: Variant = (w as Dictionary).get("receipts", {})
	if not (rec is Dictionary):
		return 0
	var ym: Vector2i = year_month()
	var cat: ShopCatalog = ShopCatalog.main()
	var total: int = 0
	for t in (rec as Dictionary).values():
		var r: Dictionary = t as Dictionary
		if not String(r.get("state", "")) in ["purchased", "renewed"]:
			continue
		var d: Dictionary = Time.get_datetime_dict_from_unix_time(int(r.get("at", 0)))
		if Vector2i(int(d["year"]), int(d["month"])) != ym:
			continue
		total += price_cents(cat, String(r.get("product", "")))
	return total


static func price_cents(cat: ShopCatalog, product_id: String) -> int:
	var p: Dictionary = cat.product(product_id)
	if p.is_empty():
		return 0
	match String(p["kind"]):
		"pack":
			return (p["def"] as GemPackDef).brl_ref_cents
		"pass":
			return (p["def"] as PassDef).premium_brl_ref_cents
		"vip":
			return (p["def"] as VipDef).brl_ref_cents_month
	return 0


# ---------------------------------------------------------------- changes (saved at once)

static func declare(month: int, year: int) -> String:
	var ym: Vector2i = year_month()
	var b: String = state().declare(month, year, ym.x, ym.y, now())
	state().save_state()
	return b


static func save() -> void:
	state().save_state()


## Marco's test build: forget the age, the authorization and the light warning on this device.
static func redo() -> void:
	state().clear()
	state().save_state()


static func _try_play_signal() -> void:
	if not play_signal.is_valid():
		return
	var r: Variant = play_signal.call()
	if r is Dictionary and not (r as Dictionary).is_empty():
		if state().from_play_signal(int(r.get("lower", -1)), int(r.get("upper", -1)), now()) != "":
			state().save_state()
