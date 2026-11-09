extends SceneTree
## T-348: prints the cockpit layout of every cab (sizes the interior kit has to fit).
## godot --headless --path game -s res://tools_dev/probe_t348_layout.gd

const CABS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad",
		"canter"]


func _init() -> void:
	for model in CABS:
		var f := FileAccess.open("res://assets/vehicles/dekotora/truck/sockets/dekotora_truck_%s.json" % model, FileAccess.READ)
		var d: Dictionary = JSON.parse_string(f.get_as_text())
		var m: Dictionary = (d.get("measure", {}) as Dictionary).get("cab", {})
		var cab: String = "canter" if model == "canter" else model.substr(5)
		var lay: Dictionary = CockpitLayout.compute(m, cab)
		var eye: Vector3 = lay["eye"]
		var wb: Vector3 = lay["ws_bot"]
		var wt: Vector3 = lay["ws_top"]
		print("LAY %s fam=%s half_w=%.3f ws_half=%.3f eye=(%.3f,%.3f,%.3f) ws_bot=(%.3f,%.3f) ws_top=(%.3f,%.3f) dash_d=%.3f floor=%.3f ceil=%.3f back=%.3f side_y=%s side_z=%s wheel=%s"
				% [cab, lay["family"], lay["half_w"], lay["ws_half"], eye.x, eye.y, eye.z, wb.y, wb.z, wt.y, wt.z,
				lay["dash_depth"], lay["floor_y"], lay["ceil_y"], lay["back_z"], lay["side_y"], lay["side_z"], lay["wheel_c"]])
		print("    raw roof_y=%s roof_back_z=%s door=%s" % [m.get("roof_y"), m.get("roof_back_z"), m.get("door")])
	quit()
