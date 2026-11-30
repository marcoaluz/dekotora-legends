## T-535: writes the Godot Engine licence and third-party copyright notices to tools/installer/godot_notices.txt.
## Usage (project root, Git Bash; EMPTY=a folder holding only an empty project.godot):
##   "$GODOT" --headless --path "$EMPTY" --script "$(pwd -W)/tools/dump_godot_notices.gd" -- "$(pwd -W)/tools/installer/godot_notices.txt"
extends SceneTree


func _init() -> void:
	var out: PackedStringArray = [Engine.get_license_text(), "", "---- Third-party components ----"]
	for component in Engine.get_copyright_info():
		out.append("")
		out.append(String(component["name"]))
		for part in component["parts"]:
			for line in part["copyright"]:
				out.append("  Copyright (c) %s" % line)
			out.append("  License: %s" % part["license"])
	var licenses: Dictionary = Engine.get_license_info()
	for key in licenses:
		out.append("")
		out.append("---- %s ----" % key)
		out.append(String(licenses[key]))
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var path: String = args[0] if args.size() > 0 else "user://godot_notices.txt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("nao consegui gravar %s" % path)
		quit(1)
		return
	file.store_string("\n".join(out) + "\n")
	file.close()
	print("OK ", path)
	quit(0)
