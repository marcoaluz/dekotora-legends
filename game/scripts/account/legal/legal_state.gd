class_name LegalState
extends RefCounted
## T-541: what THIS DEVICE keeps about age, terms and the guardian (plain JSON in user://account/legal.json, apart from
## the game profile and from settings.cfg; the tests use files of their own). Only what docs/TERMOS_LEGAIS.md 2.1
## allows: the band, the birth month/year (to know when the band changes), where it came from, when, and the version of
## the terms accepted. Never the day of birth, never a document, never the guardian's name or e-mail.
##   - under 13: only the band and when it was typed (for the 24-hour correction); no month/year, no profile change.
##   - guardian authorization: when, which terms version, the choices (online, purchases, limit), method "pin_device"
##     and the PIN as a salted hash (AgeRules.pin_hash).
##   - play time per local day (last 8 days), only for minors (Painel do responsável).
## The account server does not keep the band yet (account mode is off): the rule runs on the client for now.

const PATH := "user://account/legal.json"

var path: String = PATH
var band: String = ""                     # AgeRules band of the last check ("" = never answered)
var birth_month: int = 0                  # 0 = unknown (under 13 or a Play signal)
var birth_year: int = 0
var source: String = ""                   # AgeRules.SOURCE_DECLARED | SOURCE_PLAY
var declared_at: int = 0                  # unix time of the answer
var corrected: bool = false               # the one free correction was used
var rules_seen: String = ""               # band whose rules screen the player confirmed (shows again when it changes)
var terms_version: String = ""            # terms accepted by the player himself (adult) ("" = not yet)
var terms_at: int = 0
var lights_seen: bool = false             # light warning of the first opening
var deferred_at: int = 0                  # a minor chose "play without authorization now"
var consent: Dictionary = {}              # guardian authorization (see the header)
var play: Dictionary = {}                 # "YYYY-MM-DD" -> seconds (minors only)


func _init(path_: String = PATH) -> void:
	path = path_


func load_state() -> void:
	if not FileAccess.file_exists(path):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary):
		return
	var dd: Dictionary = d
	band = String(dd.get("band", ""))
	if not band in AgeRules.BANDS:
		band = ""
	birth_month = int(dd.get("birth_month", 0))
	birth_year = int(dd.get("birth_year", 0))
	source = String(dd.get("source", ""))
	declared_at = int(dd.get("declared_at", 0))
	corrected = bool(dd.get("corrected", false))
	rules_seen = String(dd.get("rules_seen", ""))
	terms_version = String(dd.get("terms_version", ""))
	terms_at = int(dd.get("terms_at", 0))
	lights_seen = bool(dd.get("lights_seen", false))
	deferred_at = int(dd.get("deferred_at", 0))
	consent = dd.get("consent", {}) if dd.get("consent", {}) is Dictionary else {}
	play = dd.get("play", {}) if dd.get("play", {}) is Dictionary else {}


func to_dict() -> Dictionary:
	var d: Dictionary = {"band": band, "source": source, "declared_at": declared_at, "corrected": corrected,
		"rules_seen": rules_seen, "terms_version": terms_version, "terms_at": terms_at, "lights_seen": lights_seen}
	if birth_year > 0:
		d["birth_month"] = birth_month
		d["birth_year"] = birth_year
	if deferred_at > 0:
		d["deferred_at"] = deferred_at
	if not consent.is_empty():
		d["consent"] = consent
	if not play.is_empty():
		d["play"] = play
	return d


func save_state() -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var tmp: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(to_dict(), "  "))
	f.close()
	DirAccess.rename_absolute(tmp, path)


func exists() -> bool:
	return FileAccess.file_exists(path)


func has_age() -> bool:
	return band != ""


## Band now: a declared month/year is checked again on every opening (birthdays move the band); a Play signal or an
## under-13 answer keeps the stored band.
func band_now(ny: int, nm: int) -> String:
	if source == AgeRules.SOURCE_DECLARED and birth_year > 0:
		var b: String = AgeRules.band_for(birth_year, birth_month, ny, nm)
		if b != "":
			return b
	return band


# ---------------------------------------------------------------- changes (the caller saves)

## The month/year typed on the age screen. Under 13 keeps only the band (and when). A correction counts once.
func declare(month: int, year: int, ny: int, nm: int, now: int) -> String:
	var b: String = AgeRules.band_for(year, month, ny, nm)
	if b == "":
		return ""
	if has_age():
		corrected = true
	else:
		declared_at = now
	band = b
	source = AgeRules.SOURCE_DECLARED
	if b == AgeRules.UNDER13:
		birth_month = 0
		birth_year = 0
	else:
		birth_month = month
		birth_year = year
	rules_seen = ""
	if not AgeRules.is_minor(b):
		deferred_at = 0
	return b


## Play Age Signals (next step: Android plugin). The band only; the screen is skipped when this gives a band.
func from_play_signal(lower: int, upper: int, now: int) -> String:
	var b: String = AgeRules.band_from_range(lower, upper)
	if b == "":
		return ""
	band = b
	source = AgeRules.SOURCE_PLAY
	birth_month = 0
	birth_year = 0
	declared_at = now
	rules_seen = ""
	return b


func can_correct(now: int) -> bool:
	return AgeRules.can_correct(source, declared_at, corrected, now)


func accept_terms(version: String, now: int) -> void:
	terms_version = version
	terms_at = now


## The guardian's authorization (Tela 2b). `pin` must be valid (the screen checks); the salt is new each time.
func authorize(pin: String, online: bool, purchases: bool, limit_cents: int, version: String, now: int) -> void:
	var salt: String = "%d-%d" % [now, randi()]
	consent = {"at": now, "version": version, "method": "pin_device", "online": online, "purchases": purchases,
		"limit_cents": limit_cents if purchases else 0, "salt": salt, "pin_hash": AgeRules.pin_hash(pin, salt)}
	deferred_at = 0


func set_choice(key: String, value: bool, limit_cents: int) -> void:
	consent[key] = value
	if key == "purchases":
		consent["limit_cents"] = limit_cents if value else 0
	consent["changed_at"] = int(Time.get_unix_time_from_system())


func change_pin(pin: String) -> void:
	var salt: String = "%d-%d" % [int(Time.get_unix_time_from_system()), randi()]
	consent["salt"] = salt
	consent["pin_hash"] = AgeRules.pin_hash(pin, salt)


## "Tirar a autorização": the record stays (when it was given and taken back), the rights go away.
func revoke(now: int) -> void:
	consent["revoked"] = true
	consent["revoked_at"] = now
	consent["online"] = false
	consent["purchases"] = false
	consent.erase("pin_hash")
	consent.erase("salt")


func add_play(seconds: int, local_unix: int) -> void:
	var key: String = AgeRules.day_key(local_unix)
	play[key] = int(play.get(key, 0)) + maxi(seconds, 0)
	play = AgeRules.trim_play(play, local_unix)


## Forget everything (Marco's test build: "Refazer a tela de idade").
func clear() -> void:
	band = ""
	birth_month = 0
	birth_year = 0
	source = ""
	declared_at = 0
	corrected = false
	rules_seen = ""
	terms_version = ""
	terms_at = 0
	lights_seen = false
	deferred_at = 0
	consent = {}
	play = {}
