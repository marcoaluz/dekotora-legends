class_name TutorialStepDef
extends Resource
## T-630: one line of Oyassan in the guided tutorial (data/tutorial/<part>.tres). The text is the i18n key
## `mechanic.tut_<line>` (pt-BR and en) and the voice, when Marco makes it, is
## `assets/audio/voices/mechanic/mechanic_tut_<line>.ogg` (MechanicLines.voice_path): without the file the line is only shown.
## The spoken text never names a key: the device controls are the `keys` chips the box draws (TutorialControls).

## Line id (also the voice file name). Text = Tr "mechanic.tut_<line>".
@export var line: String = ""
## Race only: line used when the auto-throttle is on (T-465); "" = the same line.
@export var auto_line: String = ""
## Race only: actions shown as chips with the control of the device in use (throttle, brake, steer, passing, horn).
@export var keys: PackedStringArray = []
## What is pointed at. Race: "touch:<button id>" (ring on the on-screen button) or "hud:damage". Menus: "tab:<id>",
## "sub:<id>" (garage), "result:finance|damage|continue", "menu:<banner id>". "" = nothing.
@export var target: String = ""
## Menus: what the screen does before the line (garage "tab:<id>" / "sub:<id>"), so the player sees what is explained.
@export var action: String = ""
## Race only: event that brings the line ("" = after `delay_s`; "draft" = the player in the slipstream; "hit" = the
## player hit something). With an event, `delay_s` is the fallback: the line comes anyway after that long.
@export var wait_event: String = ""
## Race only: seconds of racing after the previous line (or the start) before this one.
@export var delay_s: float = 2.0
## Feature the line needs ("" = always). "mech_tab" = the MECÂNICA tab exists (the Oficina com níveis is off).
@export var needs: String = ""


func line_for(auto_throttle: bool) -> String:
	return auto_line if auto_throttle and auto_line != "" else line
