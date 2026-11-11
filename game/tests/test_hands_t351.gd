extends TestCase
## T-351: the driver's hands in the first-person cab (7 cabs): the glove grips the rim (no finger through it, no hand
## floating), the model is a real right hand (mirrored for the left), the jacket sleeve leaves the glove's own cuff,
## the elbow reaches without stretching while the wheel turns and the sleeves never cover the hands from the eye.

const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const HAND := "res://assets/vehicles/dekotora/interior/hand_t348.glb"
const WHEEL := "res://assets/vehicles/dekotora/interior/wheel_t348.glb"


func _driver(cab: String) -> Array:
	var model: String = "canter" if cab == "canter" else "base_" + cab
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://assets/vehicles/dekotora/truck/sockets/dekotora_truck_%s.json" % model))
	var lay: Dictionary = CockpitLayout.compute((d.get("measure", {}) as Dictionary).get("cab", {}), cab)
	var look := CockpitLook.new(String(lay["family"]), "", 1)
	var drv := CockpitDriver.new()
	drv.build(lay, look, {"interior": ""}, 1)
	return [drv, lay]


## Distance of each hand vertex to the rim surface (torus of the wheel), minimum and how many touch it (< 6 mm).
static func _rim_contact(drv: CockpitDriver, i: int, wheel_r: float, tube: float) -> Vector2:
	var inv: Transform3D = drv.wheel.transform.affine_inverse()
	var mi: MeshInstance3D = drv.hands[i]
	var vs: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var dmin: float = 9.0
	var touch: int = 0
	for v in vs:
		var p: Vector3 = inv * (mi.transform * v)
		var d: float = Vector2(Vector2(p.x, p.y).length() - wheel_r, p.z).length() - tube
		dmin = minf(dmin, d)
		if d < 0.006:
			touch += 1
	return Vector2(dmin, touch)


func test_gloves_grip_the_rim_in_every_cab() -> void:
	var tube: float = float(CockpitKit.info_of(WHEEL).get("tube_r", 0.021))
	for cab in CABS:
		var r: Array = _driver(cab)
		var drv: CockpitDriver = r[0]
		check(drv.model_hand, "%s: mao do modelo" % cab)
		for ang in [0.0, 0.6, -0.9]:
			drv.update_pose(ang, 0.0)
			for i in 2:
				var c: Vector2 = _rim_contact(drv, i, float((r[1] as Dictionary)["wheel_r"]), tube)
				check(c.x > -0.002, "%s mao %d volante %.1f: nenhum dedo atravessa o aro (%.4f m)" % [cab, i, ang, c.x])
				check(c.y >= 80.0, "%s mao %d volante %.1f: luva encostada no aro, sem flutuar (%d pontos)" % [cab, i, ang, c.y])
		drv.free()


func test_hand_model_is_a_right_hand_placed_on_the_real_rim() -> void:
	var hi: Dictionary = CockpitKit.info_of(HAND)
	check(String(hi.get("hand", "")) == "right", "hand_t348 e uma mao DIREITA (o jogo espelha para a esquerda): %s" % hi.get("hand"))
	check(absf(float(hi.get("tube_r", 0.0)) - float(CockpitKit.info_of(WHEEL).get("tube_r", 0.021))) < 0.0005,
			"mao fechada na grossura do aro do volante")
	var fd: Array = hi.get("fore_dir", [0, 0, 0])
	check(float(fd[0]) > 0.25, "pegada diagonal: o antebraco sai inclinado ao aro, para o lado do mindinho (%s)" % [fd])


func test_sleeve_leaves_the_glove_cuff_and_the_arm_does_not_stretch() -> void:
	for cab in CABS:
		var r: Array = _driver(cab)
		var drv: CockpitDriver = r[0]
		var lay: Dictionary = r[1]
		for st in [[0.0, 0.0], [0.7, 0.0], [-0.7, 0.0], [0.0, 1.0]]:
			drv.update_pose(st[0], st[1])
			for i in 2:
				var mir := Vector3(-1.0 if i == 0 else 1.0, 1.0, 1.0)
				var g: Transform3D = drv.hands[i].transform
				var fa: Transform3D = drv.forearms[i].transform
				var end: Vector3 = fa * Vector3(0, 0, 1)
				var elbow: Vector3 = fa.origin
				var wr: Vector3 = g * (drv.WRIST * mir)
				var cuff: Vector3 = wr + (g.basis * (drv.FORE_DIR * mir)).normalized() * CockpitDriver.SLEEVE_IN_M
				var tag: String = "%s mao %d volante %.1f cambio %.0f" % [cab, i, st[0], st[1]]
				check(end.distance_to(cuff) < 0.002, "%s: manga termina no punho da luva" % tag)
				var bend: float = rad_to_deg((elbow - end).normalized().angle_to((g.basis * (drv.FORE_DIR * mir)).normalized()))
				if st[0] == 0.0 and st[1] == 0.0:
					check(bend < 3.0, "%s: em repouso a manga segue o antebraco da luva (%.1f graus)" % [tag, bend])
				else:
					check(bend < 55.0, "%s: punho dobra pouco (%.1f graus)" % [tag, bend])
				check(absf(elbow.distance_to(wr) - CockpitDriver.FORE_LEN_M) < 0.03,
						"%s: antebraco sem esticar (%.3f m)" % [tag, elbow.distance_to(wr)])
				var sh: Vector3 = lay["shoulder_l" if i == 0 else "shoulder_r"]
				check(elbow.y < sh.y, "%s: cotovelo abaixo do ombro" % tag)
		drv.free()


## From the eye, the line to each glove's knuckles must not cross the sleeve (forearm tube) before the wrist.
func test_sleeves_do_not_cover_the_hands_from_the_eye() -> void:
	for cab in CABS:
		var r: Array = _driver(cab)
		var drv: CockpitDriver = r[0]
		var eye: Vector3 = (r[1] as Dictionary)["eye"]
		drv.update_pose(0.0, 0.0)
		for i in 2:
			var knuck: Vector3 = drv.hands[i].transform * Vector3(0.0, 0.03, 0.025)
			var fa: Transform3D = drv.forearms[i].transform
			var a: Vector3 = fa.origin
			var b: Vector3 = fa * Vector3(0, 0, 0.8)           # the sleeve up to 80 % (the end sits on the cuff)
			var best: float = 9.0
			for k in 41:
				var p: Vector3 = eye.lerp(knuck, k / 40.0)
				var t: float = clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
				best = minf(best, p.distance_to(a.lerp(b, t)))
			check(best > 0.05, "%s mao %d: a manga nao tapa a mao vista do olho (%.3f m)" % [cab, i, best])
		drv.free()
