class_name DevAccess
extends RefCounted
## T-538 (Marco 2026-11-30: "e apenas para mim, na versao final nao"): the owner's test tools (infinite money and
## everything unlocked, economy switches, boss/rival editor) exist ONLY in a debug build of the full game: the Godot
## editor and the test APK. Public builds (release export: Play Store, Windows installer, server) and the demo never
## offer them, whatever settings.cfg, the user files or the command line say.
## Careful: a DEBUG APK handed to other people carries these tools; only release exports go to the public.

static var _forced: int = -1                 # tests: -1 = real rule, 0 = public build, 1 = owner build


static func allowed() -> bool:
	if _forced >= 0:
		return _forced == 1
	return OS.is_debug_build() and not GameEdition.is_demo()


## Tests only: pretend to be a public build (false) or the owner build (true).
static func use_for_tests(value: bool) -> void:
	_forced = 1 if value else 0


static func reset_tests() -> void:
	_forced = -1
