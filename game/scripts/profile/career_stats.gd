class_name CareerStats
extends RefCounted
## T-485: the "Carreira" numbers of the Profile, inside the save (pure: only the profile Dictionary; the game, the tests
## and the server call it, so online races count on the server's copy too).
##   profile["stats"] = {schema, since, partial: [keys that started at zero in an old save], <counters below>}
## Counted from now on (hooks in GameState): races, wins, losses, best grade, freights (delivered, with cargo lost,
## without damage), money earned / spent (parts, trucks, repair, paint) / lost (cargo, damage), parts bought (total and
## by rarity), parts broken, km, play time, top speed, crashes. Read live from the save (always exact): bosses beaten,
## campaign stages, trucks owned.
## Old save (no "stats"): migrate() fills what the history allows (campaign tries and wins, freight log, parts owned)
## and marks every key it could not count exactly in `partial`; the screen shows "contado desde a versão X" for them.
## Versioned on its own (`schema`), NOT by GameState.SAVE_VERSION: an older server would throw away a save with a
## higher SAVE_VERSION (load_profile accepts only 1..SAVE_VERSION), so the save version stays 2 (docs/PERFIL.md).

const KEY := "stats"
const SCHEMA: int = 1
## Version shown in "contado desde a versão X" (export_presets.cfg version/name).
const GAME_VERSION := "0.1.0"
const COUNTERS: Array[String] = ["races", "wins", "losses", "freights", "freights_cargo_lost", "cargo_clean",
		"earned", "spent_parts", "spent_trucks", "spent_repair", "spent_paint", "lost_cargo", "lost_damage",
		"parts_bought", "parts_broken", "crashes"]
const FLOATS: Array[String] = ["km_m", "play_s", "top_speed"]
const RARITIES: Array[String] = ["comum", "incomum", "rara", "lendaria"]
## Spending kinds accepted by note_spend().
const SPEND_KEYS: Dictionary = {"parts": "spent_parts", "trucks": "spent_trucks", "repair": "spent_repair",
		"paint": "spent_paint"}


static func _blank() -> Dictionary:
	var d: Dictionary = {"schema": SCHEMA, "since": GAME_VERSION, "since_date": _today(), "partial": [],
		"best_grade": -1, "parts_rarity": {}}
	for k in COUNTERS:
		d[k] = 0
	for k in FLOATS:
		d[k] = 0.0
	return d


static func _today() -> String:
	return Time.get_date_string_from_system()


## A brand-new profile: everything counts from the start (nothing partial).
static func fresh(profile: Dictionary) -> void:
	profile[KEY] = _blank()


## Old save -> stats (once; idempotent by `schema`). Returns true when it changed the profile.
static func migrate(profile: Dictionary) -> bool:
	var cur: Variant = profile.get(KEY, null)
	if cur is Dictionary and int((cur as Dictionary).get("schema", 0)) >= SCHEMA:
		return _complete(cur as Dictionary)
	var d: Dictionary = _blank()
	if cur is Dictionary:                                   # an earlier schema: keep what it already counted
		for k in (cur as Dictionary):
			d[k] = (cur as Dictionary)[k]
		d["schema"] = SCHEMA
		profile[KEY] = d
		_complete(d)
		return true
	var partial: Array = []
	for k in COUNTERS + FLOATS + ["best_grade", "parts_rarity"]:
		partial.append(k)
	_backfill(profile, d)
	d["partial"] = partial
	profile[KEY] = d
	return true


## Keys missing in a stats dictionary of this schema (a field added later) start at zero, marked partial.
static func _complete(d: Dictionary) -> bool:
	var changed: bool = false
	var blank: Dictionary = _blank()
	for k in blank:
		if not d.has(k):
			d[k] = blank[k]
			if k in COUNTERS or k in FLOATS:
				(d["partial"] as Array).append(k)
			changed = true
	return changed


## What an old save can tell (lower bounds; they stay marked partial): campaign tries / wins, the freight log (last 10)
## and the parts in the garage that were paid for.
static func _backfill(profile: Dictionary, d: Dictionary) -> void:
	var camp: Variant = profile.get("campaign", null)
	var tries: int = 0
	var won_stages: int = 0
	if camp is Dictionary and (camp as Dictionary).get("stages", null) is Dictionary:
		for st in ((camp as Dictionary)["stages"] as Dictionary).values():
			if st is Dictionary:
				tries += int((st as Dictionary).get("tries", 0))
				if bool((st as Dictionary).get("won", false)):
					won_stages += 1
	var routes_won: int = 0
	var routes_any: int = 0
	if profile.get("routes_done", null) is Dictionary:
		for rec in (profile["routes_done"] as Dictionary).values():
			if rec is Dictionary:
				routes_any += 1
				if bool((rec as Dictionary).get("won", false)):
					routes_won += 1
	var hist: Array = []
	if profile.get("contracts", null) is Dictionary and (profile["contracts"] as Dictionary).get("done", null) is Array:
		hist = (profile["contracts"] as Dictionary)["done"]
	d["wins"] = maxi(won_stages, routes_won)
	d["races"] = maxi(maxi(tries, routes_any), maxi(int(d["wins"]), hist.size()))
	d["losses"] = maxi(int(d["races"]) - int(d["wins"]), 0) if tries > 0 else 0
	d["freights"] = hist.size()
	var earned: int = 0
	for c in hist:
		if c is Dictionary:
			earned += maxi(int((c as Dictionary).get("paid", 0)), 0)
	d["earned"] = earned
	var by: Dictionary = {}
	var bought: int = 0
	var spent: int = 0
	if profile.get("owned", null) is Dictionary:
		for id in (profile["owned"] as Dictionary):
			var own: Variant = profile["owned"][id]
			if own is Dictionary and int((own as Dictionary).get("paid", 0)) > 0:
				bought += 1
				spent += int((own as Dictionary)["paid"])
				var pd: PartDef = _part(String(id))
				var r: String = String(pd.rarity) if pd != null and String(pd.rarity) != "" else "comum"
				by[r] = int(by.get(r, 0)) + 1
	d["parts_bought"] = bought
	d["parts_rarity"] = by
	d["spent_parts"] = spent


static func _part(id: String) -> PartDef:
	var p: String = "res://data/parts/%s.tres" % id
	return load(p) as PartDef if ResourceLoader.exists(p) else null


static func data(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		migrate(profile)
	return profile[KEY]


static func get_int(profile: Dictionary, key: String) -> int:
	return int(data(profile).get(key, 0))


static func is_partial(profile: Dictionary, key: String) -> bool:
	return key in (data(profile).get("partial", []) as Array)


# ---------------------------------------------------------------- hooks (GameState / server)

## One race finished (offline or the server's copy online). `info` (all optional):
##   freight: bool (a contract was being delivered), km_m: float, top_speed: float (m/s), crashes: int,
##   broke: int (parts that broke in this race), damage_yen: int (what the new damage costs to fix).
static func note_race(profile: Dictionary, res: Dictionary, info: Dictionary = {}) -> void:
	if bool(res.get("debug_start", false)):
		return
	var d: Dictionary = data(profile)
	var won: bool = String(res.get("outcome", "win")) == "win"
	d["races"] = int(d["races"]) + 1
	if won:
		d["wins"] = int(d["wins"]) + 1
		var g: int = int(res.get("grade", RaceGrade.of(res)))
		if g >= 0 and (int(d["best_grade"]) < 0 or g < int(d["best_grade"])):   # S = 0 is the best
			d["best_grade"] = g
	else:
		d["losses"] = int(d["losses"]) + 1
	var pay: int = maxi(int(res.get("pay", 0)), 0)
	d["earned"] = int(d["earned"]) + pay
	if bool(info.get("freight", false)) and won:
		d["freights"] = int(d["freights"]) + 1
		var lost: int = maxi(int(res.get("cargo_loss_yen", 0)), 0)
		if lost > 0 or float(res.get("cargo_loss", 0.0)) > 0.0005:
			d["freights_cargo_lost"] = int(d["freights_cargo_lost"]) + 1
			d["lost_cargo"] = int(d["lost_cargo"]) + lost
		else:
			d["cargo_clean"] = int(d["cargo_clean"]) + 1
	d["lost_damage"] = int(d["lost_damage"]) + maxi(int(info.get("damage_yen", 0)), 0)
	d["parts_broken"] = int(d["parts_broken"]) + maxi(int(info.get("broke", 0)), 0)
	d["crashes"] = int(d["crashes"]) + maxi(int(info.get("crashes", 0)), 0)
	d["km_m"] = float(d["km_m"]) + maxf(float(info.get("km_m", 0.0)), 0.0)
	d["top_speed"] = maxf(float(d["top_speed"]), float(info.get("top_speed", 0.0)))


## Campaign prize money (first win of a stage): earned too.
static func note_earned(profile: Dictionary, amount: int) -> void:
	if amount > 0:
		var d: Dictionary = data(profile)
		d["earned"] = int(d["earned"]) + amount


## Money spent: kind = parts | trucks | repair | paint.
static func note_spend(profile: Dictionary, kind: String, amount: int) -> void:
	if amount <= 0 or not SPEND_KEYS.has(kind):
		return
	var d: Dictionary = data(profile)
	var k: String = String(SPEND_KEYS[kind])
	d[k] = int(d[k]) + amount


static func note_part_bought(profile: Dictionary, rarity: String) -> void:
	var d: Dictionary = data(profile)
	d["parts_bought"] = int(d["parts_bought"]) + 1
	var r: String = rarity if rarity != "" else "comum"
	var by: Dictionary = d["parts_rarity"]
	by[r] = int(by.get(r, 0)) + 1


static func add_play_time(profile: Dictionary, seconds: float) -> void:
	if seconds > 0.0:
		var d: Dictionary = data(profile)
		d["play_s"] = float(d["play_s"]) + seconds


# ---------------------------------------------------------------- read (the screen)

static func win_rate(profile: Dictionary) -> float:
	var r: int = get_int(profile, "races")
	return float(get_int(profile, "wins")) / float(r) if r > 0 else 0.0


## Ids of the bosses (CharacterDef) beaten at least once in the Campaign, read from the stages won.
static func bosses_beaten(profile: Dictionary, campaign: CampaignDef) -> Array[String]:
	var out: Array[String] = []
	if campaign == null:
		return out
	for s in campaign.all_stages():
		if not s.boss or not CampaignProgress.won(profile, String(s.id)):
			continue
		var sd: StageDef = s.stage_def()
		var cid: String = sd.character_id if sd != null else ""
		if cid != "" and not cid in out:
			out.append(cid)
	return out


## Stages won / total.
static func stages(profile: Dictionary, campaign: CampaignDef) -> Vector2i:
	return CampaignProgress.counts(profile, campaign) if campaign != null else Vector2i.ZERO
