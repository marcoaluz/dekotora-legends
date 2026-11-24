class_name VipUi
extends RefCounted
## T-496: small pieces of interface of the VIP (texts of the benefits, status, the badge, the debug keys of the fake
## store). Only the screens call this; the rules are VipState / VipPerks. Texts in i18n (vip.*).

## Benefits listed in vip.tres that are built in another task (shown with an amber lamp: "coming"). Empty since the
## T-465 built the auto-throttle online (AutoThrottle): its lamp is green / lit like the others.
const PENDING: Array[String] = []
const ICONS: Dictionary = {"extra_truck_slot": "truck", "auto_throttle_online": "gauge", "daily_repair_voucher": "wrench",
	"weekly_rename": "user", "photo_mode": "camera", "second_mechanic": "wrench", "extra_presets": "save",
	"monthly_visual": "star", "badge": "star"}


## "R$ 14,99" from vip.tres (reference; the price the player pays comes from Google Play).
static func price_text() -> String:
	var d: VipDef = VipState.def()
	var c: int = d.brl_ref_cents_month if d != null else 0
	return "R$ %d,%02d" % [c / 100, c % 100]


## Line of the subscription state: active until dd/mm, not subscribed, ended.
static func status_text(p: Dictionary) -> String:
	match VipState.status(p):
		"active":
			var u: int = VipState.until(p)
			return Tr.t("vip.status.active_until", [_date(u)]) if u > 0 else Tr.t("vip.status.active")
		"expired":
			return Tr.t("vip.status.expired")
		"revoked":
			return Tr.t("vip.status.revoked")
	return Tr.t("vip.status.none")


static func status_colour(p: Dictionary) -> Color:
	return KitPalette.LED_GREEN if VipState.active(p) else KitPalette.LED_AMBER


static func _date(unix: int) -> String:
	var d: String = TimeProvider.day_of(unix)                     # YYYY-MM-DD
	return "%s/%s" % [d.substr(8, 2), d.substr(5, 2)]


## Title of a benefit.
static func title(benefit: String) -> String:
	return Tr.t("vip.benefit." + benefit)


## Line under a benefit: what it gives, with this profile's live state when it has the VIP.
static func detail(benefit: String, p: Dictionary) -> String:
	var t: int = TimeProvider.now()
	match benefit:
		"daily_repair_voucher":
			var base: String = Tr.t("vip.detail.daily_repair_voucher")
			if VipState.active(p):
				var left: int = VipPerks.vouchers_left(p, t)
				return "%s %s" % [base, Tr.t("vip.voucher_today_ok" if left > 0 else "vip.voucher_today_used")]
			return base
		"weekly_rename":
			return Tr.t("vip.detail.weekly_rename", [VipState.def().rename_cooldown_days, ShopCatalog.main().rename_gems])
		"extra_presets":
			var n: int = ProfileBuilds.MAX_PRESETS + VipState.def().extra_presets
			return Tr.t("vip.detail.extra_presets", [n, n])
		"monthly_visual":
			return monthly_line(p)
	return Tr.t("vip.detail." + benefit)


## "Este mês: Banco esportivo (já recebido)" / "nenhum anunciado".
static func monthly_line(p: Dictionary) -> String:
	var t: int = TimeProvider.now()
	var pid: String = VipState.monthly_item(t)
	if pid == "":
		return Tr.t("vip.monthly.none")
	var got: bool = VipPerks.monthly_got(p, VipState.month_of(t)) != ""
	return Tr.t("vip.monthly.got" if got else "vip.monthly.this", [Tr.t("part." + pid)])


## Note for a full saved-build list ("Com VIP: até 15 de cada" / "Acima do limite: só ver e carregar").
static func presets_note(p: Dictionary) -> String:
	if VipState.active(p):
		return ""
	return Tr.t("vip.presets_more", [ProfileBuilds.MAX_PRESETS + VipState.def().extra_presets])


## The badge (lacquered chip with the gold star). null when it must not show.
static func badge(p: Dictionary) -> Control:
	if not VipState.badge_shown(p):
		return null
	var c: PanelContainer = GarageKitBars.plate("vip", "star", Tr.t("vip.badge_caption"), "VIP", KitPalette.GOLD)
	c.name = "VipBadge"
	c.tooltip_text = Tr.t("vip.badge_tip")
	return c


## Text of a refusal of the client request (VipActions.request) for a flash.
static func request_text(reason: String) -> String:
	match reason:
		"sent":
			return Tr.t("vip.sent")
		"local":
			return Tr.t("vip.done_local")
		"offline":
			return Tr.t("vip.reason.offline")
	return VipActions.text(reason)


## What the screens call: online = ask the server (VipActions.request). Offline in a DEBUG build (the PC test of the
## Marco, with the test VIP of the fake store) the same server code runs on the local profile ("local"); a release
## build offline answers "offline" (nothing is granted without the server).
static func ask(gs: Node, action: String, arg: String) -> Dictionary:
	if ShopClient.online() or not debug_keys_allowed():
		return VipActions.request(gs, action, arg)
	var why: String = VipActions.refusal(gs, action, arg)
	if why != "":
		return {"ok": false, "reason": why}
	gs.set("_mute_actions", true)
	var ok: bool = gs.apply_action(action, arg)
	gs.set("_mute_actions", false)
	return {"ok": ok, "reason": "local" if ok else "bad"}


# ---------------------------------------------------------------- fake store (debug builds only)

## The debug keys (ACTIVATE / END TEST VIP) exist only in debug builds, offline, with the switch on: they run the SAME
## fake store + server check as the tests on the local profile (the server's copy always wins online).
static func debug_keys_allowed() -> bool:
	return OS.is_debug_build() and VipState.on() and not ShopClient.online()


static func debug_subscribe(gs: Node) -> void:
	var stub := StubPurchaseProvider.new()
	var got: Array = []
	var cb: Callable = func(r: Dictionary) -> void: got.append(r)
	stub.purchase_updated.connect(cb)
	stub.purchase(VipState.def().product_id)
	stub.purchase_updated.disconnect(cb)
	if got.is_empty():
		return
	var tok: String = String((got[0] as Dictionary)["token"])
	ShopPurchases.apply(gs, stub.verify(tok))
	gs.set_meta("vip_test_store", stub)
	gs.set_meta("vip_test_token", tok)


static func debug_cancel(gs: Node) -> void:
	var stub: StubPurchaseProvider = gs.get_meta("vip_test_store", null) as StubPurchaseProvider
	var tok: String = String(gs.get_meta("vip_test_token", ""))
	if stub != null and tok != "":
		stub.simulate_expiry(tok)
		ShopPurchases.apply(gs, stub.verify(tok))
	else:                                                         # subscribed in another session: end it the same way
		Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "expired")
		gs.save_profile()
		gs.profile_changed.emit()


## `--vip=on|off` (debug builds, with --demo / test profiles): start the screen with the test VIP on or ended.
static func apply_debug_args(gs: Node) -> void:
	if not OS.is_debug_build() or not VipState.on():
		return
	for a in OS.get_cmdline_user_args():
		if a == "--vip=on" and not VipState.active(gs.profile):
			debug_subscribe(gs)
		elif a == "--vip=off" and VipState.active(gs.profile):
			debug_cancel(gs)
