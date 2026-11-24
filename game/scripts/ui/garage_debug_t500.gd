class_name GarageDebugT500
extends RefCounted
## Captures of T-500 (only with --demo, test profile, and the switch on: `--shop=vagas_caminhao` or `--shop=all`):
## `--t500=<case>` builds a fleet with the game's own functions (GameState.fleet_do / buy_body / install_mech).
## The principal (slot 1) gets the pink box and a V8; slot 2 gets a medium box (base) with factory mechanics.
## Cases:
##   slots     MODELO > VAGAS with slot 2 IN EDITING (card EDITANDO) and selected: EDIT THIS TRUCK + SET AS MAIN
##   editing   slot 2 in editing, tab PEÇAS (chip EDITANDO VAGA 2 at the top; the truck on the platform is slot 2)
##   mech      slot 2 in editing, MECÂNICA > Motor: its own engine (factory 6 cyl.), the principal keeps the V8
##   in_use    slot 2 in editing, MODELO > Carroceria on the pink box: IN USE ON SLOT 1, BUY ONE MORE (the cab stays)
##   pick      a free slot 3 choosing its box: the pink box IN USE ON SLOT 1, free boxes go in
## Script of the prints: tools/capture_t500.sh.


static func run(step: String, gs: Node) -> Dictionary:
	if not TruckFleet.on():
		push_warning("T-500: --t500 precisa de --shop=vagas_caminhao (ou --shop=all)")
		return {}
	var items: Dictionary = Wallet.ensure(gs.profile)["items"]
	items["slot:truck:t901"] = "t901"                # gem slots already bought (test profile only)
	items["slot:truck:t902"] = "t902"
	gs.profile["money"] = int(gs.profile["money"]) + 3000000
	gs.profile["fame"] = maxi(int(gs.profile.get("fame", 0)), 900)
	FleetOps.ensure(gs)
	if String(gs.profile.get("body", "base")) != "pinkbox":
		gs.buy_body("pinkbox")                      # the principal: pink box (paid, one unit)
	if not gs.owns_mech("eng_v8"):
		gs.buy_mech("eng_v8")
	gs.install_mech("eng_v8")
	gs.fleet_do("fleet_add", "1:base")              # slot 2: medium box, factory mechanics
	var out: Dictionary = {"tab": "model", "cat": "slots", "sel": GarageFleet.sel_slot(1)}
	if step != "pick":
		gs.fleet_do("fleet_edit", "1")
	match step:
		"editing":
			out = {"tab": "parts"}
		"mech":
			out = {"tab": "mech", "cat": "engine", "sel": "eng_i6_std"}
		"in_use":
			out = {"tab": "model", "cat": "body", "sel": "pinkbox"}
		"pick":
			GarageFleet.picking = 2
			out["sel"] = GarageFleetPick.sel_body("pinkbox")
		_:
			pass
	return out
