class_name OnboardingChoice
extends RefCounted
## T-456: what the sign-up chooses (name, character, cab, first truck, colors) and its limits, shared by the screens
## (OnboardingFlow), the game (Account, message to the account server) and the server (AccountActions).
## Decisions of Marco, 2026-11-17 (docs/DECISOES.md T-456): the first truck is the small box (leve) OR the medium box
## (base), both free; the American cab shows with a padlock ("in the shop after the tutorial") and is never chosen here.

const START_BODIES: Array[String] = ["leve", "base"]
const PREMIUM_CABS: Dictionary = {"americana": "cab:americana"}
const DEFAULT_PROTAGONIST: String = "male_protagonist"


## A player who already played before accounts existed: no sign-up, only "accounts exist now" (Ligar ao Google/Depois).
static func is_returning(profile: Dictionary) -> bool:
	return not (profile.get("routes_done", {}) as Dictionary).is_empty() or int(profile.get("fame", 0)) > 0 \
			or String(profile.get("protagonist", "")) != "" \
			or not ((profile.get("campaign", {}) as Dictionary).get("stages", {}) as Dictionary).is_empty()


## Cabs in the order of the sign-up screen: the free ones first (the default one is first), the paid ones last.
static func cab_order() -> Array[String]:
	var out: Array[String] = [CabCatalog.DEFAULT]
	for id in CabCatalog.IDS:
		if id != CabCatalog.DEFAULT and not PREMIUM_CABS.has(id):
			out.append(id)
	for id in CabCatalog.IDS:
		if PREMIUM_CABS.has(id):
			out.append(id)
	return out


static func is_premium_cab(id: String) -> bool:
	return PREMIUM_CABS.has(id)


## Paint colours free at this Fame (the colours give Destaque, so the rare ones keep asking for Fame in the sign-up too).
static func free_paints(fame: int) -> Array[String]:
	var out: Array[String] = []
	for p in StyleCatalog.PAINTS:
		if int(p["fame_required"]) <= fame:
			out.append(String(p["hex"]).to_lower())
	return out


## Ready-made cab + box colour pairs with the free colours: [{cab, body}] (the plain ones first).
static func color_combos(fame: int) -> Array[Dictionary]:
	var paints: Array[String] = free_paints(fame)
	var out: Array[Dictionary] = []
	for c in paints:
		out.append({"cab": c, "body": c})
	for c in paints:
		for b in paints:
			if c != b:
				out.append({"cab": c, "body": b})
	return out


## Message for the account server (c_action "account_onboard"). `apply` = false for a player who already had a
## profile before accounts existed: the server only records the sign-up and does not touch the truck.
static func payload(gs: Node, name: String, apply: bool) -> Dictionary:
	var p: Dictionary = gs.profile
	var cab: String = CabCatalog.normalize(p.get("cab", CabCatalog.DEFAULT))
	var body: String = String(p.get("body", "base"))
	var prot: String = String(p.get("protagonist", ""))
	return {
		"name": NameRules.clean(name),
		"protagonist": prot if CharacterPortrait.PROTAGONISTS.has(prot) else DEFAULT_PROTAGONIST,
		"cab": CabCatalog.DEFAULT if is_premium_cab(cab) or not CabCatalog.is_valid(cab) else cab,
		"body": body if body in START_BODIES else START_BODIES[0],
		"cab_paint": String(p.get("cab_paint", "")), "body_paint": String(p.get("paint", "")),
		"apply": apply,
	}


## Server side: the payload cleaned, or {} when something is off (bad JSON, unknown ids).
static func parse(arg: String) -> Dictionary:
	var d: Variant = JSON.parse_string(arg) if arg.length() <= 2048 else null
	if not (d is Dictionary):
		return {}
	var dd: Dictionary = d
	var out: Dictionary = {
		"name": NameRules.clean(String(dd.get("name", ""))),
		"protagonist": String(dd.get("protagonist", "")), "cab": String(dd.get("cab", "")),
		"body": String(dd.get("body", "")), "cab_paint": String(dd.get("cab_paint", "")),
		"body_paint": String(dd.get("body_paint", "")), "apply": bool(dd.get("apply", false)),
	}
	if not CharacterPortrait.PROTAGONISTS.has(out["protagonist"]) or not CabCatalog.IDS.has(out["cab"]) \
			or not String(out["body"]) in START_BODIES:
		return {}
	return out
