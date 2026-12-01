extends SceneTree
## T-565: writes one line per data/*.tres with every stored script property. Run it on the project (--path) and on an
## exported package (--main-pack, or --path of the extracted APK assets); tools/check_export_data.sh compares both.
## The output file is the first user argument.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var out := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	var todo: Array[String] = ["res://data/"]
	var files: Array[String] = []
	while not todo.is_empty():
		var d: String = todo.pop_back()
		for sub in ResourceLoader.list_directory(d):
			if sub.ends_with("/"):
				todo.append(d + sub)
			elif sub.ends_with(".tres"):
				files.append(d + sub)
	files.sort()
	for f in files:
		var r: Resource = load(f)
		var line: PackedStringArray = []
		if r != null and r.get_script() != null:
			for p in r.get_property_list():
				if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and int(p["usage"]) & PROPERTY_USAGE_STORAGE:
					var v: Variant = r.get(String(p["name"]))
					var t: String = str(v)
					if v is Resource:
						t = "res:" + (v as Resource).resource_path
					elif v is Array or v is Dictionary:
						t = "n=%d" % v.size()
					elif v is PackedStringArray:
						t = str(Array(v))
					line.append("%s=%s" % [p["name"], t.replace("\n", " ").replace("|", "/")])
		out.store_line(f + "\t" + ("<NOT LOADED>" if r == null else "|".join(line)))
	out.close()
	print("DUMP files=", files.size())
	quit()
