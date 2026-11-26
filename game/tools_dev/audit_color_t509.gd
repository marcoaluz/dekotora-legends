extends SceneTree
## T-509: audit of the part colors. For every part with a color grid in the garage (workshop parts "deco" and the
## classic parts with a light grid), mounts it alone on a truck, changes the color / LED / neon and measures how much
## of the part really changes (area of the surfaces whose final material changed).
## Usage (project root):
##   godot --headless --path game -s res://tools_dev/audit_color_t509.gd -- [--only=id1,id2] [--out=ABS.json] [--write-roles]
## --write-roles rewrites the table PartColorRoles.TABLE (what each workshop part really paints). Run it again after
## changing a part model, a fit that builds geometry, or adding parts (tests/test_part_color_t509.gd tells you).
## Prints one line per part: AUDIT id | kind | color% | led% | neon% | distinct/18 | roles

const CORE := preload("res://tools_dev/color_audit_t509.gd")

var _queue: Array = []
var _trucks: Dictionary = {}
var _rows: Array = []
var _out: String = ""
var _gs: Node
var _write_roles: bool = false


func _initialize() -> void:
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7).split(",")
		elif a.begins_with("--out="):
			_out = a.substr(6)
		elif a == "--write-roles":
			_write_roles = true


func _process(_dt: float) -> bool:
	if _gs == null:
		_gs = root.get_node_or_null("GameState")
		var only: PackedStringArray = []
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--only="):
				only = a.substr(7).split(",")
		var retired: Object = load("res://scripts/data/retired_parts.gd")
		var files: Array = Array(DirAccess.get_files_at("res://data/parts/"))
		files.sort()
		for f in files:                      # every part, also the ones outside the shop (boss kits, editor flags)
			var pid: String = String(f).trim_suffix(".remap").trim_suffix(".tres")
			if not String(f).trim_suffix(".remap").ends_with(".tres") or retired.has(pid):
				continue
			var d: Resource = _gs.part(pid)
			if d != null and (only.is_empty() or pid in only):
				_queue.append(d)
		return false
	if _queue.is_empty():
		_finish()
		return true
	_rows.append(_audit(_queue.pop_front()))
	return false


func _truck(combo: Array) -> Node:
	var key: String = "%s|%s" % combo
	if not _trucks.has(key):
		var t: Node = load("res://scripts/truck/truck_node.gd").new()
		t.body_kind = String(combo[0])
		if String(combo[1]) != "":
			t.cab_kind = String(combo[1])
		root.add_child(t)
		_trucks[key] = t
	return _trucks[key]


func _audit(d: Resource) -> Dictionary:
	var cat: Object = load("res://scripts/truck/accessory_catalog.gd").get_instance()
	var entry: Dictionary = cat.entry(d.accessory_id)
	var row: Dictionary = {"id": String(d.id), "acc": d.accessory_id, "slot": String(d.slot), "kind": "none"}
	var deco: bool = String(entry.get("style", "")) == "deco"
	var recolor: String = String(load("res://scripts/truck/part_lights.gd").recolor_role(entry))
	if entry.is_empty():
		row["kind"] = "no_entry"
		return row
	row["kind"] = "deco" if deco else ("recolor" if recolor != "" else "none")
	row["meshy"] = entry.has("meshy") or String(entry.get("model", "")).contains("/meshy")
	row["used"] = entry.get("materials_used", [])
	if row["kind"] == "none":
		return row
	var t: Node = null
	var base: Array = []
	for combo in CORE.MOUNTS:
		t = _truck(combo)
		base = CORE.mount(t, d, {})
		if not base.is_empty():
			row["mount"] = "%s/%s" % combo
			break
	if base.is_empty():
		row["kind"] += "_nomount"
		return row
	row["roles"] = CORE.role_share(base)
	if deco:
		var worst: float = 1.0
		var looks: Dictionary = {}
		var ref: Array = CORE.mount(t, d, {"color": CORE.PROBE_COLORS[0]})
		var best: float = 0.0
		for c in CORE.PROBE_COLORS.slice(1):
			var df: Dictionary = CORE.diff(ref, CORE.mount(t, d, {"color": c}))
			best = maxf(best, float(df["frac"]))
			worst = minf(worst, float(df["frac"]))
		row["color_frac"] = best
		row["color_min"] = worst
		var sig_of: Dictionary = {}
		for cd in load("res://scripts/data/deco_color_def.gd").all():
			var s: Array = CORE.mount(t, d, {"color": String(cd.id)})
			var sig: String = ""
			for x in s:
				sig += String(x["sig"]) + ";"
			looks[sig] = int(looks.get(sig, 0)) + 1
			sig_of[String(cd.id)] = sig
		row["distinct"] = looks.size()
		# T-509: what the garage grid offers now (PartColorRoles) and whether two offered colors still look the same
		var pcr: Object = load("res://scripts/truck/part_color_roles.gd")
		row["grid"] = bool(pcr.paintable(entry))
		var seen: Dictionary = {}
		var dupes: Array = []
		var off: Array = pcr.offered(entry, String(entry.get("default_color", "")), {}) if row["grid"] else []
		for cd in off:
			var sg: String = String(sig_of[String(cd.id)])
			if seen.has(sg):
				dupes.append("%s=%s" % [seen[sg], String(cd.id)])
			seen[sg] = String(cd.id)
		row["offered"] = off.size()
		row["offered_dupes"] = dupes
	var used: Array = entry.get("materials_used", [])
	for role in ["led", "neon"]:
		var has: bool = ("deco_" + role in used) if deco else (recolor == role)
		if deco:
			row[role + "_grid"] = bool(load("res://scripts/truck/part_color_roles.gd").has_role(entry, "deco_" + role))
		if not has:
			continue
		var ref2: Array = CORE.mount(t, d, {role: CORE.PROBE_LIGHTS[0]})
		var best2: float = 0.0
		for l in CORE.PROBE_LIGHTS.slice(1):
			best2 = maxf(best2, float(CORE.diff(ref2, CORE.mount(t, d, {role: l}))["frac"]))
		row[role + "_frac"] = best2
	print("AUDIT %s | %s | cor %s | led %s | neon %s | %s/18 | grade %s | %s" % [row["id"], row["kind"], _pct(row, "color_frac"),
			_pct(row, "led_frac"), _pct(row, "neon_frac"), str(row.get("distinct", "-")), str(row.get("offered", "-")),
			_roles(row.get("roles", {}))])
	return row


func _pct(row: Dictionary, k: String) -> String:
	return "%.0f%%" % (100.0 * float(row[k])) if row.has(k) else "-"


func _roles(r: Dictionary) -> String:
	var p: Array = []
	for k in r:
		if float(r[k]) >= 0.01:
			p.append("%s %.0f%%" % [k, 100.0 * float(r[k])])
	return ", ".join(p)


func _finish() -> void:
	if _out != "":
		var f := FileAccess.open(_out, FileAccess.WRITE)
		f.store_string(JSON.stringify(_rows, "  "))
		f.close()
		print("AUDIT_OUT ", _out)
	if _write_roles:
		_save_roles()
	for t in _trucks.values():
		(t as Node).queue_free()
	print("AUDIT_DONE %d" % _rows.size())


## Table {accessory id: {role: area share}} of the workshop parts (only the 4 color roles, > 0). With --only the other
## parts of the current table are kept.
func _save_roles() -> void:
	var path: String = load("res://scripts/truck/part_color_roles.gd").TABLE
	var parts: Dictionary = {}
	if FileAccess.file_exists(path):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary:
			parts = (old as Dictionary).get("parts", {}) as Dictionary
	for row in _rows:
		if String(row["kind"]) != "deco":
			continue
		var r: Dictionary = {}
		for k in ["deco_body", "deco_trim", "deco_led", "deco_neon"]:
			var v: float = float((row.get("roles", {}) as Dictionary).get(k, 0.0))
			if v > 0.0:
				r[k] = snappedf(maxf(v, 0.0001), 0.0001)
		parts[String(row["acc"])] = r
	var keys: Array = parts.keys()
	keys.sort()
	var sorted: Dictionary = {}
	for k in keys:
		sorted[k] = parts[k]
	var f := FileAccess.open(ProjectSettings.globalize_path(path), FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "tool": "tools_dev/audit_color_t509.gd --write-roles",
			"parts": sorted}, "  ", false) + "
")
	f.close()
	print("AUDIT_ROLES %d -> %s" % [sorted.size(), path])
