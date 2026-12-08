class_name TutorialControls
extends RefCounted
## T-630: the control of an action on the device in use, for the chips under Oyassan's race lines (the spoken line
## never names a key, so the same voice serves keyboard, gamepad and touch). Reads the Input Map through ControlsHint
## (same legends as the controls hint of the T-362). Pure.

## Action of a chip -> Input Map action.
const MAP: Dictionary = {"throttle": "throttle", "brake": "brake", "steer": "steer_left", "passing": "passing", "horn": "horn"}
## Touch: the on-screen buttons that get the ring (TouchControls ids).
const TOUCH_IDS: Dictionary = {"throttle": ["throttle"], "brake": ["brake"], "steer": ["left", "right"],
	"passing": ["passing"], "horn": ["horn"]}


## Legends of `act` on device `kind` (InputDevice.Kind): keyboard ["W"] / ["A", "D"]; gamepad ["RT"] / ["LS"];
## touch [] (the button itself gets a ring).
static func legends(act: String, kind: int) -> Array[String]:
	var out: Array[String] = []
	var action: String = String(MAP.get(act, act))
	match kind:
		InputDevice.Kind.TOUCH:
			return out
		InputDevice.Kind.GAMEPAD:
			var p: String = ControlsHint.pad_name(action)
			if p != "":
				out.append(p)
		_:
			var ks: Array[String] = ControlsHint.key_names(action)
			if act == "steer":
				var rs: Array[String] = ControlsHint.key_names("steer_right")
				if not ks.is_empty() and not rs.is_empty():
					out.append(_short(ks[0]))
					out.append(_short(rs[0]))
			elif not ks.is_empty():
				out.append(_short(ks[0]))
	return out


## Keyboard legend as a short text ("SPACE" -> "ESPAÇO" via i18n; the rest as is).
static func _short(k: String) -> String:
	return Tr.t("tutorial.key_space") if k == "SPACE" else k


## Word under the chip (same words as the controls hint).
static func label(act: String) -> String:
	return Tr.t("tutorial.act." + act)


## Touch buttons that get the ring for `act`.
static func touch_ids(act: String) -> Array:
	return TOUCH_IDS.get(act, []) as Array
