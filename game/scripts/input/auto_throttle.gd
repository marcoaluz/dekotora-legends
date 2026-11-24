class_name AutoThrottle
extends RefCounted
## T-465: auto-throttle (Opções > Controles). The truck keeps the throttle down by itself; the player only brakes and
## changes lane. Pressing the brake lifts the throttle (like a real cruise control); releasing it puts it back down.
## Free for everyone offline (Campaign, freights, quick race); ONLINE only with VIP (Marco, T-491; docs/LOJA_PROPOSTA.md
## 6.3). The server cannot tell a thumb on the pedal from this, so the lock is the CLIENT's, from the `vip` entitlement
## the server sends (VipState). With the `vip` switch off the online race simply does not offer it.
## Only shapes the local Commands (LocalInput); the simulation and the protocol stay the same. Pure (tested).

const BENEFIT := "auto_throttle_online"          # VipDef.BENEFITS id
const BRAKE_LIFT: float = 0.05                   # brake at or above this = the automatic throttle lets go

## access(): "ok" = works here; "online_vip" = online, VIP switch on, player without VIP; "online_off" = online with the
## VIP switch off (not offered online at all).
const OK := "ok"
const ONLINE_VIP := "online_vip"
const ONLINE_OFF := "online_off"


static func access(online: bool, profile: Dictionary) -> String:
	if not online:
		return OK
	if not VipState.on():
		return ONLINE_OFF
	return OK if VipState.has(profile, BENEFIT) else ONLINE_VIP


## The option is on AND it works in this race.
static func active(setting_on: bool, online: bool, profile: Dictionary) -> bool:
	return setting_on and access(online, profile) == OK


## Throttle sent to the simulation: the player's own pedal when off; full when on, zero while the brake is held.
static func throttle(manual: float, brake: float, on: bool) -> float:
	if not on:
		return manual
	return 0.0 if brake >= BRAKE_LIFT else 1.0


## i18n key of the line under the option in Opções > Controles (what it does online for THIS profile).
static func options_hint_key(profile: Dictionary) -> String:
	if not VipState.on():
		return "options.auto_throttle_hint"
	return "options.auto_throttle_hint_vip" if VipState.has(profile, BENEFIT) else "options.auto_throttle_hint_locked"


## i18n key of the countdown notice of a race with the option on ("" = nothing to say: option off).
static func notice_key(setting_on: bool, online: bool, profile: Dictionary) -> String:
	if not setting_on:
		return ""
	match access(online, profile):
		ONLINE_VIP:
			return "hud.auto_throttle_vip"
		ONLINE_OFF:
			return "hud.auto_throttle_offline_only"
	return "hud.auto_throttle_on"
