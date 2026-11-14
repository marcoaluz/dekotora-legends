extends SceneTree
## T-391: numbers of the interior parts in each cab (CockpitFit) next to the layout. Prints PROBE_T391_FIT lines.
## godot --headless --path game -s res://tools_dev/probe_t391_fit.gd -- [--cabs=chata,jac]

const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const FIT: Dictionary = {"int_seat": "int_seat_t390", "int_wheel": "int_steer_t390",
		"int_cluster": "int_cluster_digital_t390", "int_console": "int_console_t390", "int_hang": "int_cb_radio_t390"}


func _initialize() -> void:
	var cabs: Array = CABS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cabs="):
			cabs = Array(a.substr(7).split(","))
	for cab in cabs:
		var t := TruckNode.new()
		t.body_kind = "canter" if cab == "canter" else "base"
		t.cab_kind = String(cab)
		root.add_child(t)
		var lay: Dictionary = CockpitLayout.compute(t.cab_measure(), t.shown_cab())
		var wb: Vector3 = lay["ws_bot"]
		print("PROBE_T391_FIT %s eye=%s floor=%.3f ceil=%.3f iw=%.3f ws_bot=%s dash_depth=%.3f back=%.3f lever=%s wheel=%s" % [cab,
				lay["eye"], lay["floor_y"], lay["ceil_y"], lay["half_w"], wb, lay["dash_depth"], lay["back_z"], lay["lever"], lay["wheel_c"]])
		var xfs: Dictionary = CockpitFit.place_all(lay, FIT)
		for slot in xfs:
			for xf in xfs[slot]:
				var box: AABB = CockpitFit.box_of(InteriorParts.info(String(FIT[slot])))
				var w: AABB = (xf as Transform3D) * box
				print("PROBE_T391_FIT %s   %s s=%.2f at=%s box=[%s .. %s]" % [cab, slot, (xf as Transform3D).basis.get_scale().x,
						(xf as Transform3D).origin, w.position, w.end])
		t.free()
	quit()
