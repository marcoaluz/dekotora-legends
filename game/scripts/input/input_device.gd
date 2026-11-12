class_name InputDevice
extends RefCounted
## T-362: which device the player used LAST (keyboard/mouse, gamepad or touch). The on-screen controls and the
## controls hint follow it: on a PC there is never a button on the screen; on a phone with a gamepad or a keyboard
## plugged in the overlay leaves as soon as a key/button is pressed and comes back with the next finger.
## Fed by the Settings autoload (`_input`), so it is known in every screen. Pure rules in `classify` (tested).

enum Kind { KEYBOARD, GAMEPAD, TOUCH }
enum Overlay { AUTO, ALWAYS, NEVER }

const IDS: Array[String] = ["keyboard", "gamepad", "touch"]
const STICK_MIN: float = 0.5               # a resting stick (drift) is not "using the gamepad"

static var last: int = Kind.KEYBOARD
static var changes: int = 0                # bumped on every change (cheap to poll)
static var _started: bool = false


## First value: touch on a phone/tablet, keyboard on a PC.
static func start(mobile: bool) -> void:
	if _started:
		return
	_started = true
	last = Kind.TOUCH if mobile else Kind.KEYBOARD


## Kind of device behind `event`, or -1 when the event says nothing (mouse motion, a resting stick, the touch
## emulated from the mouse on a PC, the mouse emulated from a finger, the Back / volume keys of a phone).
static func classify(event: InputEvent) -> int:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return -1 if event.device == InputEvent.DEVICE_ID_EMULATION else Kind.TOUCH
	if event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		if not k.pressed or k.echo:
			return -1
		if k.keycode in [KEY_BACK, KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_VOLUMEMUTE, KEY_MENU, KEY_HOMEPAGE]:
			return -1
		return Kind.KEYBOARD
	if event is InputEventMouseButton:
		return -1 if event.device == InputEvent.DEVICE_ID_EMULATION else Kind.KEYBOARD
	if event is InputEventJoypadButton:
		return Kind.GAMEPAD if (event as InputEventJoypadButton).pressed else -1
	if event is InputEventJoypadMotion:
		return Kind.GAMEPAD if absf((event as InputEventJoypadMotion).axis_value) >= STICK_MIN else -1
	return -1


## Records the device of `event`. True when it changed.
static func note(event: InputEvent) -> bool:
	var k: int = classify(event)
	if k < 0 or k == last:
		return false
	last = k
	changes += 1
	return true


## Should the touch overlay be on the screen? `mode` = Settings.touch_overlay (Overlay), `kind` = last device.
static func overlay_wanted(mode: int, kind: int) -> bool:
	match mode:
		Overlay.ALWAYS:
			return true
		Overlay.NEVER:
			return false
	return kind == Kind.TOUCH


## For tests / screenshots.
static func force(kind: int) -> void:
	_started = true
	if kind != last:
		last = kind
		changes += 1
