class_name ShopRules
extends RefCounted
## T-489: the fairness rules of the shop (docs/LOJA_PROPOSTA.md 1.3 and 8.2). Pure functions over the data; the server
## runs the same ones (P64).
##   - Gems buy looks and time, never performance: a part that is only sold for gems / in a kit / in the Pass must stay
##     inside what the yen shop already sells in the same slot (weight inside the range, durability and Destaque not
##     above the best). A part that fails gets no gem price (ShopCatalog.gem_price) and can never be bought with gems.
##   - IENE_OU_GEMA is the same part the yen shop sells: neutral by definition.

const PARTS_DIR := "res://data/parts/"

static var _caps: Dictionary = {}          # slot -> {fame, wmin, wmax, dmax, n}
static var _caps_for: ShopCatalog = null


## Slot caps of the yen shop: best Destaque, weight range and best durability among the parts bought with yen today.
static func slot_caps(cat: ShopCatalog = null) -> Dictionary:
	if cat == null:
		cat = ShopCatalog.main()
	if _caps_for == cat and not _caps.is_empty():
		return _caps
	_caps = {}
	_caps_for = cat
	for d in all_parts():
		if d.factory_of != "" or not cat.yen_allowed(d):
			continue
		var s: String = String(d.slot)
		if not _caps.has(s):
			_caps[s] = {"fame": 0, "wmin": INF, "wmax": 0.0, "dmax": 0.0, "n": 0}
		var c: Dictionary = _caps[s]
		c["fame"] = maxi(int(c["fame"]), d.fame)
		c["wmin"] = minf(float(c["wmin"]), d.weight_kg)
		c["wmax"] = maxf(float(c["wmax"]), d.weight_kg)
		c["dmax"] = maxf(float(c["dmax"]), d.durability)
		c["n"] = int(c["n"]) + 1
	return _caps


## Does the part give nothing the yen shop does not already give in its slot? (weight, durability, Destaque)
static func neutral(d: PartDef, cat: ShopCatalog = null) -> bool:
	return why_not_neutral(d, cat) == ""


## "" = neutral; otherwise what goes over the yen shop (for the test messages).
static func why_not_neutral(d: PartDef, cat: ShopCatalog = null) -> String:
	if d == null:
		return "sem peca"
	if cat == null:
		cat = ShopCatalog.main()
	if cat.yen_allowed(d):
		return ""
	var c: Variant = slot_caps(cat).get(String(d.slot), null)
	if c == null:                                   # nothing sold with yen in this slot: only a zero-stat look is fair
		if d.weight_kg > 0.0 or d.durability > 0.0 or d.fame > 0:
			return "encaixe %s sem peca de iene e a peca tem peso %.0f, durabilidade %.0f, Destaque %d" % [
				d.slot, d.weight_kg, d.durability, d.fame]
		return ""
	var cd: Dictionary = c
	if d.weight_kg < float(cd["wmin"]) - 0.001 or d.weight_kg > float(cd["wmax"]) + 0.001:
		return "peso %.1f fora da faixa da loja (%.1f a %.1f)" % [d.weight_kg, float(cd["wmin"]), float(cd["wmax"])]
	if d.durability > float(cd["dmax"]) + 0.001:
		return "durabilidade %.0f acima da loja (%.0f)" % [d.durability, float(cd["dmax"])]
	if d.fame > int(cd["fame"]):
		return "Destaque %d acima do teto da loja (%d)" % [d.fame, int(cd["fame"])]
	return ""


## Why the server refuses selling this part for gems ("" = can). Same locks as the yen shop except money: retired,
## owned, boss prizes, factory parts, Fame (gems never skip a progress gate) and parts that do not fit.
static func gem_part_refusal(gs: Object, d: PartDef, cat: ShopCatalog = null) -> String:
	if cat == null:
		cat = ShopCatalog.main()
	if d == null:
		return Tr.t("reason.unavailable")
	if RetiredParts.has(String(d.id)):
		return Tr.t("reason.retired")
	if gs.owns(String(d.id)):
		return Tr.t("reason.owned")
	if cat.gem_price(d) <= 0:
		return Tr.t("shop.reason.not_for_gems")
	if int(gs.profile.get("fame", 0)) < d.fame_required:
		return Tr.t("reason.needs_fame", [d.fame_required])
	var unfit: String = String(gs.fit_reason(d))      # same exceptions as GameState.can_buy (T-283 gates, T-398 tarp)
	if unfit != "" and not String(gs._fit_key(d)) in ["reason.use_gates", "reason.needs_dump_tarp"]:
		return unfit
	return ""


## Why a REAL-MONEY purchase is refused for this player ("" = the age rules allow it). Marco's rules (T-491,
## docs/TERMOS_LEGAIS.md section 3): under 13 blocked; 13-17 off until the guardian turns purchases on, then at most
## `minor_monthly_limit_brl_cents` per month and never a hidden_for_minors pack. age < 0 = unknown: treated as a minor.
## Codes: "under_age" | "needs_guardian" | "hidden_for_minors" | "monthly_limit". Not wired to any screen yet, and it
## never turns anything on: `compra_real` stays locked off (ShopFlags) whatever this answers.
static func real_money_refusal(cat: ShopCatalog, age: int, guardian_on: bool, spent_month_brl_cents: int,
		price_brl_cents: int, pack: GemPackDef = null) -> String:
	if age >= 0 and age < cat.min_age:
		return "under_age"
	if age >= 0 and age >= cat.adult_age:
		return ""
	if not guardian_on:
		return "needs_guardian"
	if pack != null and pack.hidden_for_minors:
		return "hidden_for_minors"
	if spent_month_brl_cents + maxi(price_brl_cents, 0) > cat.minor_monthly_limit_brl_cents:
		return "monthly_limit"
	return ""


## Can this kit be sold at all? "" = yes; "no_price" | "empty" (parts not made yet: bosses 1-5, T-491) |
## "missing:<id>" | "retired:<id>" | "above_shop:<id>" (a part over the yen shop's cap: docs/LOJA_PROPOSTA.md 1.3.1).
static func kit_block(k: KitDef, cat: ShopCatalog = null) -> String:
	if cat == null:
		cat = ShopCatalog.main()
	if k == null or k.gems_price <= 0:
		return "no_price"
	if k.parts.is_empty():
		return "empty"
	for pid in k.parts:
		var id: String = String(pid)
		if RetiredParts.has(id):
			return "retired:" + id
		var path: String = PARTS_DIR + id + ".tres"
		var d: PartDef = load(path) as PartDef if ResourceLoader.exists(path) else null
		if d == null:
			return "missing:" + id
		if not neutral(d, cat):
			return "above_shop:" + id
	return ""


## Is the kit open for this profile? (beaten its boss once, or the whole Campaign for UNLOCK_CAMPAIGN)
static func kit_unlocked(profile: Dictionary, k: KitDef) -> bool:
	if k == null:
		return false
	var camp: CampaignDef = CampaignDef.main()
	if k.unlock == KitDef.UNLOCK_CAMPAIGN:
		var n: Vector2i = CampaignProgress.counts(profile, camp)
		return n.y > 0 and n.x >= n.y and not GameEdition.is_demo()   # T-519: the demo counts only f01-f04
	return BossRewards.wins(profile, k.boss, camp) >= 1


static func all_parts() -> Array[PartDef]:
	var out: Array[PartDef] = []
	for f in DirAccess.get_files_at(PARTS_DIR):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			var d: PartDef = load(PARTS_DIR + name) as PartDef
			if d != null:
				out.append(d)
	return out
