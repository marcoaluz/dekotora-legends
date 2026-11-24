class_name GarageDebugT496
extends RefCounted
## Captures of T-496 (only with --demo, test profile, and the switch on: `--shop=vip`): `--t496=<case>` turns the TEST
## VIP on through the fake store (VipUi.debug_subscribe: no charge, same server check as the tests) and opens the screen.
## Cases:
##   vip       VIP screen over the garage, subscribed (benefits lit, badge switch, RECEBER VISUAL neon, test keys)
##   vip_none  VIP screen, not subscribed, pointing at the photo benefit (what the FOTO key opens without VIP)
##   repair    REPARO tab with 3 parts in the free shop: 2 at the same time (2nd mechanic) + the voucher key
##             (needs --eco=reparo_tempo)
##   presets   MODELO > SALVOS with 12 cab builds saved (limit 15 with VIP)
##   photo     photo mode aiming (garage interface hidden)
##   card      photo mode after the shot: the share card
## Script of the prints: tools/capture_t496.sh.


static func run(step: String, gs: Node, screen: Node) -> Dictionary:
	if not VipState.on():
		push_warning("T-496: --t496 precisa de --shop=vip (ou --shop=all)")
		return {}
	if step != "vip_none":
		VipUi.debug_subscribe(gs)
	var tree: SceneTree = screen.get_tree()
	match step:
		"vip":
			tree.create_timer(1.5).timeout.connect(func() -> void: ShopEntry.open("vip", screen))
		"vip_none":
			tree.create_timer(1.5).timeout.connect(func() -> void: ShopEntry.open("vip", screen, "photo_mode"))
		"repair":
			for id in ["fb_wrap_chrome", "rb_chrome", "skirt_neon_twin"]:
				if gs.owns(id):
					(gs.profile["owned"][id] as Dictionary)["dur"] = gs.part(id).durability * 0.4
					gs.repair_part_free(id)
			return {"tab": "repair"}
		"presets":
			for i in 12:
				gs.save_preset("cab", "Cabine %d" % (i + 1))
			return {"tab": "model", "cat": "saved"}
		"photo":
			tree.create_timer(1.5).timeout.connect(func() -> void: PhotoMode.open_from_garage(screen))
		"card":
			tree.create_timer(1.2).timeout.connect(func() -> void:
				var m: PhotoMode = PhotoMode.open_from_garage(screen)
				if m != null:
					tree.create_timer(1.6).timeout.connect(m.take))
	return {}
