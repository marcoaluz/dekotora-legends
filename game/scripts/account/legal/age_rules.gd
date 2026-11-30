class_name AgeRules
extends RefCounted
## T-541: the age rules approved by Marco (T-491, docs/TERMOS_LEGAIS.md sections 2 and 3). Pure functions (no nodes,
## no files): the band from the birth month/year, what each band may do, the PIN hash and the 24-hour correction.
## The ages (13 and 18) and the minor's monthly limit come from data/shop/catalog.tres (ShopCatalog.min_age,
## adult_age, minor_monthly_limit_brl_cents); the test checks that the constants below match it.
##
## Bands: "under13" | "13_15" | "16_17" | "18_plus" | "" (unknown: nothing declared yet).
## Only the month and the year are known, never the day: the birthday counts from the MONTH AFTER the birth month
## (the youngest the person can be; protects a minor, at most one month late for an adult).

const UNDER13 := "under13"
const TEEN_LOW := "13_15"
const TEEN_HIGH := "16_17"
const ADULT := "18_plus"
const BANDS: Array[String] = [UNDER13, TEEN_LOW, TEEN_HIGH, ADULT]
const MIN_AGE: int = 13
const SPLIT_AGE: int = 16
const ADULT_AGE: int = 18
const MAX_YEARS: int = 100                 # oldest year offered on the age screen = this year - 100
const CORRECTION_S: int = 24 * 3600        # the first correction of the declared date is free in the first 24 h
const PIN_LEN: int = 4
const SOURCE_DECLARED := "declared"        # month/year typed on the age screen
const SOURCE_PLAY := "play_signal"         # Play Age Signals (Android plugin: next step, not in this build)


## Whole years for someone born in (by, bm) at (ny, nm). Birthday month itself does not count yet (see the header).
static func age_years(by: int, bm: int, ny: int, nm: int) -> int:
	var a: int = ny - by
	if nm <= bm:
		a -= 1
	return maxi(a, 0)


static func band_of_age(age: int) -> String:
	if age < 0:
		return ""
	if age < MIN_AGE:
		return UNDER13
	if age < SPLIT_AGE:
		return TEEN_LOW
	if age < ADULT_AGE:
		return TEEN_HIGH
	return ADULT


static func band_for(by: int, bm: int, ny: int, nm: int) -> String:
	if not valid_birth(by, bm, ny, nm):
		return ""
	return band_of_age(age_years(by, bm, ny, nm))


## A month/year the screen accepts: month 1..12, year within the last MAX_YEARS and not in the future.
static func valid_birth(by: int, bm: int, ny: int, nm: int) -> bool:
	if bm < 1 or bm > 12 or by < ny - MAX_YEARS or by > ny:
		return false
	return not (by == ny and bm > nm)


## Band from a Play Age Signals range (ageLower / ageUpper; -1 = open end). "" = the signal does not say enough.
static func band_from_range(lower: int, upper: int) -> String:
	if upper >= 0 and upper < MIN_AGE:
		return UNDER13
	if lower >= ADULT_AGE:
		return ADULT
	if lower >= MIN_AGE:                       # a range that may still be a minor counts as a minor
		return TEEN_LOW if lower < SPLIT_AGE else TEEN_HIGH
	return ""


static func is_minor(band: String) -> bool:
	return band == TEEN_LOW or band == TEEN_HIGH


## Age used by the shop rules (ShopRules.real_money_refusal, ShopCatalog.visible_packs): adult 18, minor 13, else -1.
static func shop_age(band: String) -> int:
	if band == ADULT:
		return ADULT_AGE
	if is_minor(band):
		return MIN_AGE
	if band == UNDER13:
		return 0
	return -1


## A guardian authorization that is in force (given and not taken back).
static func authorized(consent: Dictionary) -> bool:
	return int(consent.get("at", 0)) > 0 and not bool(consent.get("revoked", false))


## What a band may do. `consent` = the guardian authorization (LegalState.consent). Keys:
##   play      the game opens at all (false only under 13)
##   online    online with friends (lobby, auto-connect) and the cloud account (guest sign-up, Google)
##   purchases real-money purchases (they stay locked off in the code until the lawyer; this is the age rule on top)
##   limit_cents  monthly cap for a minor (0 = no cap from the age rules)
##   big_pack  the R$ 250 pack may show
##   needs_guardian  a minor without an authorization in force
static func rules(band: String, consent: Dictionary, limit_cents: int = 10000) -> Dictionary:
	var r: Dictionary = {"play": true, "online": false, "purchases": false, "limit_cents": 0, "big_pack": false,
		"needs_guardian": false, "authorized": false}
	match band:
		UNDER13:
			r["play"] = false
		ADULT:
			r["online"] = true
			r["purchases"] = true
			r["big_pack"] = true
		TEEN_LOW, TEEN_HIGH:
			var ok: bool = authorized(consent)
			r["authorized"] = ok
			r["needs_guardian"] = not ok
			r["online"] = ok and bool(consent.get("online", false))
			r["purchases"] = ok and bool(consent.get("purchases", false))
			r["limit_cents"] = limit_cents
	return r


# ---------------------------------------------------------------- PIN

static func valid_pin(pin: String) -> bool:
	return pin.length() == PIN_LEN and pin.is_valid_int() and not pin.contains("-") and not pin.contains("+")


## Only this hash goes to the file (never the PIN). `salt` = random text made once per authorization.
static func pin_hash(pin: String, salt: String) -> String:
	return ("cd-guardian:%s:%s" % [salt, pin]).sha256_text()


static func pin_ok(pin: String, consent: Dictionary) -> bool:
	var h: String = String(consent.get("pin_hash", ""))
	return h != "" and valid_pin(pin) and pin_hash(pin, String(consent.get("salt", ""))) == h


# ---------------------------------------------------------------- correction and play time

## The declared date may be corrected once, in the first 24 h after it was typed.
static func can_correct(source: String, declared_at: int, corrected: bool, now: int) -> bool:
	return source == SOURCE_DECLARED and declared_at > 0 and not corrected and now - declared_at <= CORRECTION_S


## Seconds played today and in the last 7 days (today included). `play` = {"YYYY-MM-DD": seconds}; `today_unix` is
## the LOCAL time as a unix number (LegalGate.local_unix), so the day changes at local midnight.
static func play_totals(play: Dictionary, today_unix: int) -> Vector2i:
	var today: int = 0
	var week: int = 0
	for i in 7:
		var key: String = day_key(today_unix - i * 86400)
		var s: int = int(play.get(key, 0))
		week += s
		if i == 0:
			today = s
	return Vector2i(today, week)


static func day_key(unix: int) -> String:
	return Time.get_date_string_from_unix_time(unix)


## Drops the days older than a week before `today_unix` (nothing older is useful for the panel). Newer days stay.
static func trim_play(play: Dictionary, today_unix: int) -> Dictionary:
	var cut: String = day_key(today_unix - 7 * 86400)          # "YYYY-MM-DD" sorts like the dates
	var keep: Dictionary = {}
	for k in play:
		if String(k) >= cut:
			keep[String(k)] = int(play[k])
	return keep


## "0h40" for the panel.
static func hours_text(seconds: int) -> String:
	var m: int = maxi(seconds, 0) / 60
	return "%dh%02d" % [m / 60, m % 60]
