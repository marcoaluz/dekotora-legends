extends SceneTree
## T-351: cross-section of the steering wheel model (wheel_t348.glb) around the rim, by clock angle: how far the rim
## surface goes from its centre line (radially and towards the driver). The glove is closed on a round tube of
## "tube_r"; a rim fatter than that at the grips would hide the fingers.
##   godot --headless --path game -s res://tools_dev/probe_t351_wheel.gd

func _init() -> void:
	var surfs: Array = CockpitKit.load_single("res://assets/vehicles/dekotora/interior/wheel_t348.glb")
	var r0: float = 0.235
	for s in surfs:
		var vs: PackedVector3Array = (s[1] as Array)[Mesh.ARRAY_VERTEX]
		var bins: Dictionary = {}
		for v in vs:
			var rxy: float = Vector2(v.x, v.y).length()
			if absf(rxy - r0) > 0.034 or absf(v.z) > 0.04 or String(s[0]) != "wheel":
				continue
			var clock: int = int(round(fposmod(rad_to_deg(atan2(v.x, v.y)), 360.0) / 10.0)) % 36
			var b: Array = bins.get(clock, [9.0, -9.0, 9.0, -9.0, 0.0])
			b[0] = minf(b[0], rxy - r0)
			b[1] = maxf(b[1], rxy - r0)
			b[2] = minf(b[2], v.z)
			b[3] = maxf(b[3], v.z)
			b[4] = maxf(b[4], Vector2(rxy - r0, v.z).length())
			bins[clock] = b
		for c in range(36):
			if bins.has(c):
				var b: Array = bins[c]
				print("WHEEL_T351 %s %3d graus centro (radial %.4f, z %.4f) meia-largura (radial %.4f, z %.4f)" % [s[0], c * 10,
						(b[0] + b[1]) * 0.5, (b[2] + b[3]) * 0.5, (b[1] - b[0]) * 0.5, (b[3] - b[2]) * 0.5])
	quit()
