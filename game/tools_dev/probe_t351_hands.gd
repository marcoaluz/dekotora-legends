extends SceneTree
## T-351: close-up prints of the driver's hands on the steering wheel of every cab (first-person cab), without a race:
## builds the cab interior (CockpitShell/Props/Deco) and the CockpitDriver from the measured layout and renders a few
## fixed cameras (the eye, each hand from the driver, from the side, from above, and from the dash looking back).
##   godot --path game -s res://tools_dev/probe_t351_hands.gd -- --out=C:/pasta [--cabs=chata,jac] [--angle=0.3]
##         [--shift=0.0] [--interior=interior_tufted] [--no-shell]           (needs a window, not --headless)
## Also prints numbers per cab: hand / wrist / forearm points and the distance from the hand vertices to the rim
## (inside the rim tube = fingers through the wheel; far from it = floating hand).

const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const W: int = 640
const H: int = 480

var out_dir: String = ""
var cabs: Array[String] = CABS
var angle: float = 0.0
var shift: float = 0.0
var interior: String = ""
var shell_on: bool = true


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--cabs="):
			cabs.assign(a.substr(7).split(","))
		elif a.begins_with("--angle="):
			angle = float(a.substr(8))
		elif a.begins_with("--shift="):
			shift = float(a.substr(8))
		elif a.begins_with("--interior="):
			interior = a.substr(11)
		elif a == "--no-shell":
			shell_on = false
	_run.call_deferred()


func _layout(cab: String) -> Dictionary:
	var model: String = "canter" if cab == "canter" else "base_" + cab
	var f := FileAccess.open("res://assets/vehicles/dekotora/truck/sockets/dekotora_truck_%s.json" % model, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var m: Dictionary = (d.get("measure", {}) as Dictionary).get("cab", {})
	return CockpitLayout.compute(m, cab)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(W, H))
	get_root().size = Vector2i(W, H)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.68, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.62, 0.66)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	get_root().add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 25.0, 0.0)
	sun.light_energy = 1.1
	get_root().add_child(sun)
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
	for cab in cabs:
		var lay: Dictionary = _layout(cab)
		var root := Node3D.new()
		get_root().add_child(root)
		var look := CockpitLook.new(String(lay["family"]), interior, 2)
		if shell_on:
			var mb := CockpitMesh.new()
			var kit: CockpitKit = CockpitKit.load_kit()
			CockpitShell.build(mb, lay, CockpitDeco.skin(interior), 2, kit != null)
			CockpitProps.build(mb, kit, lay, interior, 2)
			CockpitDeco.build(mb, lay, interior, 2)
			var res: Array = mb.commit()
			var shell := MeshInstance3D.new()
			shell.mesh = res[0]
			var keys: Array = res[1]
			for s in keys.size():
				shell.set_surface_override_material(s, look.mat(String(keys[s])))
			root.add_child(shell)
		var drv := CockpitDriver.new()
		root.add_child(drv)
		drv.build(lay, look, {"interior": interior}, 2)
		drv.update_pose(angle, shift)
		look.set_cab(lay)
		look.set_cab_xf(root.global_transform)
		_report(cab, lay, drv)
		var eye: Vector3 = lay["eye"]
		var wc: Vector3 = lay["wheel_c"]
		var hr: Vector3 = drv.hands[1].transform.origin
		var hl: Vector3 = drv.hands[0].transform.origin
		var cam := Camera3D.new()
		cam.near = 0.02
		root.add_child(cam)
		cam.current = true
		var shots: Array = [
			["eye", Transform3D(Basis(Vector3.RIGHT, deg_to_rad(float(lay["pitch_deg"]) - 12.0)), eye), 64.0],
			["olho_dir", _look(eye, hr), 24.0],
			["olho_esq", _look(eye, hl), 24.0],
			["mao_dir", _look(eye + Vector3(0.10, -0.12, -0.05), hr), 30.0],
			["mao_esq", _look(eye + Vector3(-0.10, -0.12, -0.05), hl), 30.0],
			["lado_dir", _look(hr + Vector3(0.45, 0.05, 0.0), hr), 30.0],
			["cima", _look(wc + Vector3(0.0, 0.55, 0.05), wc, Vector3(0, 0, -1)), 50.0],
			["frente", _look(wc + Vector3(0.0, 0.10, -0.55), wc), 50.0],
		]
		# orbit around the right hand in its grip frame (x along the rim, y out from the centre, z towards the driver)
		var g: Transform3D = drv.hands[1].transform
		for o in [["g_fora", Vector3(0, 1, 0.15)], ["g_dentro", Vector3(0, -1, 0.3)], ["g_motorista", Vector3(0, 0.15, 1)],
				["g_painel", Vector3(0, 0.2, -1)], ["g_ao_longo", Vector3(1, 0.2, 0.3)]]:
			var dirv: Vector3 = (g.basis * (o[1] as Vector3)).normalized()
			var upv: Vector3 = (g.basis * Vector3(0, 0, 1)).normalized()
			if absf(dirv.dot(upv)) > 0.9:
				upv = (g.basis * Vector3(0, 1, 0)).normalized()
			shots.append([o[0], _look(g.origin + dirv * 0.32, g.origin, upv), 32.0])
		for sh in shots:
			cam.transform = sh[1]
			cam.fov = sh[2]
			for i in 4:
				await process_frame
			if out_dir != "":
				var img: Image = get_root().get_texture().get_image()
				img.save_png(out_dir.path_join("%s_%s.png" % [cab, sh[0]]))
		root.queue_free()
		await process_frame
	print("T351_DONE")
	quit()


static func _look(from: Vector3, to: Vector3, up: Vector3 = Vector3.UP) -> Transform3D:
	return Transform3D(Basis.IDENTITY, from).looking_at(to, up)


## Numbers: where the hand vertices are relative to the rim tube (torus of radius wheel_r, tube RIM_R).
func _report(cab: String, lay: Dictionary, drv: CockpitDriver) -> void:
	var wxf: Transform3D = drv.wheel.transform
	var inv: Transform3D = wxf.affine_inverse()
	var r: float = lay["wheel_r"]
	for i in 2:
		var mi: MeshInstance3D = drv.hands[i]
		var arr: Array = mi.mesh.surface_get_arrays(0)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var inside: int = 0
		var dmin: float = 9.0
		var near: int = 0
		for v in vs:
			var p: Vector3 = inv * (mi.transform * v)        # wheel space: rim in the XY plane
			var q := Vector2(Vector2(p.x, p.y).length() - r, p.z)
			var d: float = q.length() - 0.021
			dmin = minf(dmin, d)
			if d < -0.003:
				inside += 1
			if d < 0.006:
				near += 1
		var wr: Vector3 = drv.wrist_point(i)
		var fa: MeshInstance3D = drv.forearms[i]
		print("T351 %s mao%d roll=%.0f verts=%d dentro_do_aro=%d (%.0f%%) encostados=%d dist_min=%.4f pulso=%s cotovelo=%s hand_o=%s" % [
				cab, i, drv.roll_deg[i], vs.size(), inside, 100.0 * inside / maxf(vs.size(), 1), near, dmin, wr, fa.transform.origin,
				mi.transform.origin])
