class_name ResultDemo
extends RefCounted
## Fake results for screenshots/debug (`--demo=result|result_first|result_lose|result_timeout|result_zero|result_wreck|
## result_long|result_crash|result_clean`). Never touches the profile. Moved out of ResultScreen in the T-328 (ResultScreen.demo_result calls it).


static func make(kind: String) -> Dictionary:
	var parts: Array = [{"id": "fb_wrap_chrome", "state": "dent", "dur": 30.0, "max": 60.0},
			{"id": "rb_chrome", "state": "broken", "dur": 0.0, "max": 50.0},
			{"id": "hub_chrome", "state": "ok", "dur": 40.0, "max": 40.0}]
	var hl: Array = [{"kind": "record_time", "old": 191.12, "new": 184.37}, {"kind": "destaque", "old": 36, "new": 42}]
	var res: Dictionary = {"position": 1, "time": 184.37, "outcome": "win", "deadline": 240.0, "time_left": 55.63,
		"cargo": 0.85, "cargo_loss": 0.06, "cargo_loss_yen": 0, "cargo_trait": "fragile", "cargo_hits": 2,
		"cargo_touches": 3, "cargo_from_damage": 0.0, "destaque": 42, "freight": 48000, "position_bonus": 0,
		"fame": 118, "pay": 0, "overtakes": 5, "parts": parts, "systems": {"engine": 92.0, "steering": 71.0, "cargo": 85.0},
		"highlights": hl}
	match kind:
		"result_lose":
			res.merge({"position": 2, "outcome": "lose_rival", "time_left": 40.0, "fame": 0, "pay": 0, "position_bonus": 0,
				"cargo_trait": "normal", "highlights": []}, true)
		"result_timeout":
			res.merge({"position": 4, "outcome": "timeout", "time": 240.0, "time_left": 0.0, "fame": 0, "pay": 0,
				"position_bonus": 0, "cargo_loss": 0.0, "cargo_hits": 0, "cargo_touches": 0, "parts": [], "highlights": []}, true)
		"result_first":                          # T-308: first win on the stretch, cargo intact (grade S)
			res.merge({"highlights": [{"kind": "first_win", "new": 184.37}], "cargo_loss": 0.0, "cargo_loss_yen": 0,
				"cargo_hits": 0, "cargo_touches": 0, "parts": [], "overtakes": 6, "cargo_trait": "normal"}, true)
		"result_zero":                           # T-310: everything zero (no parts, no overtakes, no Fame)
			res.merge({"position": 1, "fame": 0, "overtakes": 0, "destaque": 0, "freight": 0, "position_bonus": 0, "pay": 0,
				"cargo_loss": 0.0, "cargo_loss_yen": 0, "cargo_hits": 0, "cargo_touches": 0, "parts": [], "highlights": [],
				"time_left": 0.0, "systems": {"engine": 100.0, "steering": 100.0, "cargo": 100.0}}, true)
		"result_wreck", "result_crash":         # T-310: many damaged parts, low systems, grade B (T-436: + the crash line)
			var many: Array = []
			for id in ["fb_wrap_chrome", "rb_chrome", "hub_chrome", "deck_painted_wings", "visor_v_chevron", "rocket_led"]:
				many.append({"id": id, "state": "broken" if many.size() % 2 == 0 else "dent", "dur": 10.0 * many.size(), "max": 60.0})
			res.merge({"parts": many, "cargo_loss": 0.22, "cargo_loss_yen": 26400, "cargo_hits": 7, "cargo_touches": 4,
				"systems": {"engine": 43.0, "steering": 58.0, "cargo": 45.0}, "highlights": [], "time_left": 12.0,
				"fame": 64, "overtakes": 2}, true)
		"result_long":                           # T-312: the longest part names + 2 highlights (nothing cut)
			var long: Array = []
			for id in ["boxlight_bulb_rear", "plate_bulbs_front", "boxlight_neon_rear", "rb_chrome"]:
				long.append({"id": id, "state": "broken" if long.size() % 2 == 0 else "dent", "dur": 20.0, "max": 60.0})
			res.merge({"parts": long, "highlights": [{"kind": "record_time", "old": 191.12, "new": 184.37},
				{"kind": "destaque", "old": 136, "new": 142}]}, true)
	_money(res)
	if kind == "result_crash":                   # T-436: the "as batidas custaram" line (new economy, repair shop)
		res["eco_crash"] = {"cargo_yen": int(res.get("cargo_loss_yen", 0)), "parts": 6, "minutes": 425.0}
	elif kind == "result_clean":                 # T-436: clean driving, nothing cost
		res.merge({"cargo_loss": 0.0, "cargo_hits": 0, "cargo_touches": 0, "parts": [],
			"eco_crash": {"cargo_yen": 0, "parts": 0, "minutes": 0.0}}, true)
		_money(res)
	return res


## T-328: the demo money follows the real rule (RaceRules), so the Financeiro lines add up like in a real race.
## T-432: the money fields above start at 0 on purpose: pay, position_bonus and cargo_loss_yen are ALWAYS calculated here
## (the old hand-written "pay": 66520 with "position_bonus": 9600 was the wrong total of Marco's screenshot).
static func _money(res: Dictionary) -> Dictionary:
	if String(res.get("outcome", "win")) != "win" or int(res.get("freight", 0)) <= 0:
		return res
	var freight: int = int(res["freight"])
	var loss: float = float(res.get("cargo_loss", 0.0))
	res["cargo_loss_yen"] = roundi(float(freight) * loss)
	res["position_bonus"] = RaceRules.position_bonus(freight, int(res["position"]))
	res["pay"] = RaceRules.payment(freight, 1.0 - loss / TruckSim.MAX_CARGO_LOSS, int(res["position"]), int(res["fame"]))
	return res
