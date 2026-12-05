extends RefCounted
## T-609: debug helpers of the rival editor (split from rival_editor.gd, no behavior change).
## Only for development and screenshots: reads --editor-select=ID and --editor-view=VIEW from the command line,
## and prints the biggest controls with --editor-sizes. Players never use these flags.


## Reads --editor-select / --editor-view. Returns a Dictionary with "select" (String) and/or "view" (String),
## present only when the flag was given (the editor applies each key it finds).
static func parse_args(args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	for a in args:
		if a.begins_with("--editor-select="):
			out["select"] = a.substr(16)
		elif a.begins_with("--editor-view="):
			out["view"] = a.substr(14)
	return out


## True when the command line asks for the size report (--editor-sizes).
static func wants_sizes() -> bool:
	return "--editor-sizes" in OS.get_cmdline_user_args()


## Prints the 40 controls under `root` with the widest minimum size ("SIZE <width> <path>").
static func print_sizes(root: Control) -> void:
	var all: Array = []
	for c in root.find_children("*", "Control", true, false):
		all.append([(c as Control).get_combined_minimum_size().x, String(root.get_path_to(c))])
	all.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for i in mini(40, all.size()):
		print("SIZE %.0f %s" % [float(all[i][0]), String(all[i][1])])
