class_name GarageDebugT493
extends RefCounted
## Captures of T-493 (only with --demo, test profile, and the switch on: `--shop=vagas_caminhao` or `--shop=all`):
## `--t493=<case>` builds a fleet with the game's own functions (GameState.fleet_do) and opens MODELO > VAGAS.
## Cases: slots (overview: principal, free slot, gem slot 1.500, VIP slot), view (tap the pink box: it shows on the
## platform with EDIT / SET AS MAIN, T-500), free (free slot: CHOOSE TRUCK), blocked (gem slot: UNLOCK), pick (choosing the
## box of the free slot), locked (the VIP ended: which truck stays locked). Script of the prints: tools/capture_t493.sh.


static func run(step: String, gs: Node) -> Dictionary:
	if not TruckFleet.on():
		push_warning("T-493: --t493 precisa de --shop=vagas_caminhao (ou --shop=all)")
		return {}
	var items: Dictionary = Wallet.ensure(gs.profile)["items"]
	items["slot:truck:t901"] = "t901"                # 1 gem slot already bought (test profile only)
	Wallet.credit_gems(gs.profile, 2000, false, "demo_t493")
	gs.profile["money"] = int(gs.profile["money"]) + 3000000  # the homage trucks below are bought with yen (test profile)
	FleetOps.ensure(gs)
	var out: Dictionary = {"tab": "model", "cat": "slots", "sel": GarageFleet.sel_slot(0)}
	match step:
		"view":
			gs.fleet_do("fleet_add", "1:pinkbox")
			out["sel"] = GarageFleet.sel_slot(1)
		"free":
			out["sel"] = GarageFleet.sel_slot(1)
		"blocked":
			out["sel"] = GarageFleet.sel_slot(2)
		"pick":
			GarageFleet.picking = 1
			out["sel"] = GarageFleetPick.sel_body("alubox")
		"locked":
			items["slot:truck:t902"] = "t902"
			Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", TimeProvider.now() + 3600)
			gs.fleet_do("fleet_add", "1:pinkbox")
			gs.fleet_do("fleet_add", "2:graneleira")
			gs.fleet_do("fleet_add", "3:alubox")
			Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "expired")
			gs.fleet_refresh()
			out["sel"] = GarageFleet.sel_slot(3)
		_:
			pass                                    # slots: the overview with the principal selected
	return out
