class_name CockpitView
extends Node3D
## T-325: first-person camera inside the player's cab (presentation only, local: nothing goes to the simulation, the
## network or the server). Built once per race around the player's cab (CockpitLayout from the measured glass) and
## the installed interior part (CockpitDeco); child of the truck MODEL, so the body roll / pitch / jolts of RaceFeel
## and ImpactFx move the whole cab. `update()` turns the wheel and the hands, moves the needles and lamps, swings the
## chandelier, shakes the head and renders the side mirrors; `camera_xf()` gives the eye.
## Toggled by the race (F key, the HUD button, Options); see RaceScene3D._cockpit_*.

const FOV_V: float = 64.0                  # vertical field of view at 16:9
const FOV_H_MAX: float = 100.0             # wider screens: the vertical shrinks so the sides do not stretch
const NEAR_M: float = 0.12
const CHAND_LEN_M: float = 0.4             # pendulum length of the chandelier swing

var lay: Dictionary = {}
var look: CockpitLook
var driver: CockpitDriver
var mirrors: CockpitMirrors
var motion := CockpitMotion.new()
var interior: String = ""
var active: bool = false
var truck: TruckNode
var shell: MeshInstance3D
var chandelier: Node3D
var charm: Node3D                          # T-348: amulet hanging from the interior mirror (swings)
var kit: CockpitKit
var placed: Array = []                     # kit modules placed (CockpitProps)
var placed_xf: Array = []                  # T-391: [[module, Transform3D], ...] (tests: nothing overlaps)
var fit: Dictionary = {}                   # T-391: installed interior parts (InteriorParts slot -> part id)
var parts: CockpitParts                    # T-391: their models and the speed / gear readouts
var lamp_pos: Vector3 = Vector3.ZERO
var tris: int = 0
var surfaces: int = 0
var redline: float = 2400.0
var _blink := SignalBlink.new()
var _rest_xf: Transform3D = Transform3D.IDENTITY
var _sway: float = 1.0
var pitch_add_deg: float = 0.0             # phones (touch HUD covers the bottom): look a bit lower, wheel and dials higher
const TOUCH_PITCH_DEG: float = -3.5
var _ch_ang := Vector2.ZERO                # chandelier swing (x = sideways, y = fore/aft), rad
var _ch_vel := Vector2.ZERO
var _am_ang := Vector2.ZERO                # amulet swing
var _am_vel := Vector2.ZERO
var _lights: int = -1
var _lamps := PackedFloat32Array([0, 0, 0, 0, 0, 0])
var _hidden_parts: Array[Node3D] = []


static func fov_for(aspect: float) -> float:
	var v: float = FOV_V
	var h_max: float = deg_to_rad(FOV_H_MAX)
	var v_cap: float = rad_to_deg(2.0 * atan(tan(h_max * 0.5) / maxf(aspect, 0.5)))
	return minf(v, v_cap)


## Builds everything (call once, after the player's truck is in the tree). `interior` = installed interior part id;
## `fit_` = T-391 interior parts (InteriorParts.fit_of: seat, wheel, cluster, console, hanging radio).
func setup(truck_: TruckNode, interior_: String, q: int, env: Environment, redline_: float, fit_: Dictionary = {}) -> void:
	truck = truck_
	interior = interior_ if interior_ in CockpitDeco.PARTS else ""
	fit = InteriorParts.fit_of(fit_)
	redline = redline_
	name = "Cockpit"
	lay = CockpitLayout.compute(truck.cab_measure(), truck.shown_cab())
	look = CockpitLook.new(String(lay["family"]), interior, q)
	var skin: Dictionary = CockpitDeco.skin(interior)
	kit = CockpitKit.load_kit()
	var mb := CockpitMesh.new()
	CockpitShell.build(mb, lay, skin, q, kit != null, fit.has(InteriorParts.CLUSTER))
	var props: Dictionary = CockpitProps.build(mb, kit, lay, interior, q, CockpitFit.kit_skip(fit))
	placed = props["placed"]
	placed_xf = props["xf"]
	lamp_pos = props["lamp"]
	CockpitDeco.build(mb, lay, interior, q)
	var glass: Dictionary = CockpitLayout.mirror_glass(truck.sockets_data())
	for side in ["l", "r"]:
		if not glass.has(side):
			glass[side] = CockpitLayout.fallback_mirror(lay, side)
		_mirror_quad(mb, side, glass[side])
	var res: Array = mb.commit()
	shell = MeshInstance3D.new()
	shell.name = "Shell"
	shell.mesh = res[0]
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var keys: Array = res[1]
	for s in keys.size():
		shell.set_surface_override_material(s, look.mat(String(keys[s])))
	add_child(shell)
	tris = mb.tris
	surfaces = keys.size()
	driver = CockpitDriver.new()
	driver.name = "Driver"
	add_child(driver)
	driver.build(lay, look, {"interior": interior, "wheel": String(fit.get(InteriorParts.WHEEL, "")),
			"shift": String(fit.get(InteriorParts.SHIFT, ""))}, q)
	tris += driver.tris
	surfaces += 6 + 2 * 3
	parts = CockpitParts.new()
	add_child(parts)
	parts.build(lay, look, fit, q)
	tris += parts.tris
	surfaces += parts.surfaces
	if parts.chandelier != null:                      # T-416: o lustre de borlas balanca e e a luz da cabine
		chandelier = parts.chandelier
		lamp_pos = parts.lamp
		look.set_lamp(CockpitLook.LAMP_CHANDELIER, CockpitLook.LAMP_AMBER)
	elif interior == "interior_chandelier":
		chandelier = CockpitDeco.chandelier(lay, look, q)
		add_child(chandelier)
		tris += int(chandelier.get_meta("tris", 0))
		surfaces += 4
	if props["charm"] != null:
		charm = _charm(props["charm"])
		add_child(charm)
	look.set_cab(lay)
	var cm: ShaderMaterial = look.mat("cluster") as ShaderMaterial
	var sl: Dictionary = CockpitDials.shader_layout()
	for k in sl:
		cm.set_shader_parameter(k, sl[k])
	if DisplayServer.get_name() != "headless":
		cm.set_shader_parameter("face", CockpitDials.make(self, String(lay["family"]), redline))
		cm.set_shader_parameter("has_face", 1.0)
	mirrors = CockpitMirrors.new()
	mirrors.name = "Mirrors"
	add_child(mirrors)
	mirrors.setup(glass, look, env, q)
	_rest_xf = truck.rest_model_xf()
	visible = false
	truck.model.add_child(self)


## Amulet on its own pivot (it swings like the chandelier, shorter pendulum).
func _charm(at: Transform3D) -> Node3D:
	var mb := CockpitMesh.new()
	kit.place(mb, "charm", Transform3D.IDENTITY)
	var res: Array = mb.commit()
	var pivot := Node3D.new()
	pivot.name = "Amulet"
	pivot.transform = at
	var mi := MeshInstance3D.new()
	mi.mesh = res[0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var keys: Array = res[1]
	for s in keys.size():
		mi.set_surface_override_material(s, look.mat(String(keys[s])))
	pivot.add_child(mi)
	tris += mb.tris
	surfaces += keys.size()
	return pivot


func _mirror_quad(mb: CockpitMesh, side: String, g: Array) -> void:
	var c: Vector3 = g[0]
	var sz: Vector2 = g[1]
	var hx: float = sz.x * 0.5
	var hy: float = sz.y * 0.5
	var uv := PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	# glass faces back (+Z) towards the driver; seen from behind, +x is on the right
	mb.quad("mirror_" + side, c + Vector3(-hx, -hy, 0), c + Vector3(hx, -hy, 0), c + Vector3(hx, hy, 0),
			c + Vector3(-hx, hy, 0), uv)
	var fr := PackedVector3Array([c + Vector3(-hx, -hy, 0.002), c + Vector3(hx, -hy, 0.002), c + Vector3(hx, hy, 0.002),
			c + Vector3(-hx, hy, 0.002)])
	mb.tube("rubber", fr, PackedFloat32Array([0.011]), 5, true, false, 1.0, Vector3(0, 0, 1))


## Shows / hides the cab. Inside, the truck's own glass is hidden (from outside it is dark tinted on purpose, to hide
## the empty cab: from inside it would be a dark wall) and so is the windshield art of the interior part.
func set_active(on: bool) -> void:
	active = on
	visible = on
	for n in _hidden_parts:
		if is_instance_valid(n):
			n.visible = true
	_hidden_parts.clear()
	for e in _glass_over:
		var mi: MeshInstance3D = e[0]
		if is_instance_valid(mi):
			mi.set_surface_override_material(int(e[1]), e[2])
	_glass_over.clear()
	for mi in _culled:
		if is_instance_valid(mi):
			mi.mesh = _culled[mi][0]
	if on and truck != null:
		if interior != "":
			for n in truck.part_nodes(interior):
				if n.visible:
					n.visible = false
					_hidden_parts.append(n)
		_hide_glass(truck.model)
		_cull_interior(truck.model)
	if on:
		motion.reset()
		if "--cockpit-debug" in OS.get_cmdline_user_args():
			_debug_in_view(truck.model)


var _glass_over: Array = []               # [mesh instance, surface, previous override]
var _culled: Dictionary = {}              # MeshInstance3D -> [original mesh, mesh without the triangles inside the cab]
var _no_draw: ShaderMaterial


static func is_glass(m: Material) -> bool:
	if m == null:
		return false
	var nm: String = m.resource_name.to_lower()
	return nm == "glass" or nm == "glass_wind" or nm.begins_with("glass_wind") or nm == "glass_side"


func _hide_glass(n: Node) -> void:
	if n == self:
		return
	var mi: MeshInstance3D = n as MeshInstance3D
	for a in OS.get_cmdline_user_args():             # --cockpit-hide=nome,nome (depuracao: achar o que tapa a vista)
		if a.begins_with("--cockpit-hide=") and mi != null and String(mi.name) in a.substr(15).split(","):
			mi.visible = false
			_hidden_parts.append(mi)
			return
	if mi != null and mi.mesh != null and mi.visible:
		var all: bool = true
		var hits: Array[int] = []
		for s in mi.mesh.get_surface_count():
			if is_glass(mi.get_active_material(s)):
				hits.append(s)
			else:
				all = false
		if all and not hits.is_empty():
			mi.visible = false
			_hidden_parts.append(mi)
		else:
			for s in hits:
				if _no_draw == null:
					_no_draw = ShaderMaterial.new()
					var sh := Shader.new()
					sh.code = "shader_type spatial; render_mode unshaded; void fragment() { discard; }"
					_no_draw.shader = sh
				_glass_over.append([mi, s, mi.get_surface_override_material(s)])
				mi.set_surface_override_material(s, _no_draw)
	for c in n.get_children():
		_hide_glass(c)


## One frame. `d` = state read from the race (see RaceScene3D._cockpit_state): speed, rpm, boost, engine, progress,
## signal, brake, lights, passing, lat_acc, long_acc, curv, lean, steer, gear, hit, look, sway, mirror.
func update(dt: float, d: Dictionary) -> void:
	if not active:
		return
	_sway = float(d.get("sway", 1.0))
	var speed: float = d.get("speed", 0.0)
	var rpm: float = d.get("rpm", 700.0)
	var rpm01: float = clampf(rpm / maxf(redline, 1.0), 0.0, 1.0)
	var wt: float = CockpitMotion.wheel_target(d.get("curv", 0.0), d.get("lean", 0.0), d.get("steer", 0.0))
	motion.step(dt, wt, d.get("lat_acc", 0.0), d.get("long_acc", 0.0), speed, rpm01, d.get("hit", 0.0), _sway,
			int(d.get("look", 0)), int(d.get("gear", 1)), bool(d.get("brake", false)))
	driver.update_pose(motion.wheel, motion.shift_weight())
	# instruments
	var kmh: float = speed * 3.6
	var nd: PackedFloat32Array = CockpitMotion.needles(kmh, rpm, redline, d.get("boost", 0.0),
			CockpitMotion.fuel(d.get("progress", 0.0)), CockpitMotion.temp(d.get("engine", 100.0), rpm01), motion.air)
	var tmax: float = CockpitMotion.tacho_max(redline)
	parts.feed(kmh, int(d.get("gear", 1)), rpm, rpm / tmax, redline / tmax, bool(d.get("lights", false)))   # T-391
	var cm: ShaderMaterial = look.mat("cluster") as ShaderMaterial
	cm.set_shader_parameter("ang_a", Vector4(nd[0], nd[1], nd[2], nd[3]))
	cm.set_shader_parameter("ang_b", Vector2(nd[4], nd[5]))
	var sig: int = int(d.get("signal", 0))
	_blink.update(-1 if sig == -1 else (1 if sig == 1 else (2 if sig == 2 else 0)), SignalBlink.now())
	var lamps := PackedFloat32Array([
		1.0 if _blink.lit and (sig == -1 or sig == 2) else 0.0,
		1.0 if _blink.lit and (sig == 1 or sig == 2) else 0.0,
		1.0 if bool(d.get("lights", false)) else 0.0,
		1.0 if bool(d.get("brake", false)) else 0.0,
		1.0 if float(d.get("engine", 100.0)) < 45.0 else 0.0,
		1.0 if bool(d.get("passing", false)) else 0.0])
	if lamps != _lamps:
		_lamps = lamps
		cm.set_shader_parameter("lamps_a", Vector4(lamps[0], lamps[1], lamps[2], lamps[3]))
		cm.set_shader_parameter("lamps_b", Vector2(lamps[4], lamps[5]))
	var li: int = 1 if bool(d.get("lights", false)) else 0
	if li != _lights:
		_lights = li
		look.set_fill(0.09 if li == 1 else 0.0, li == 1, lamp_pos)
	if is_inside_tree():
		look.set_cab_xf(global_transform)
	_swing_chandelier(dt, d.get("lat_acc", 0.0), d.get("long_acc", 0.0))
	if mirrors != null:
		if mirrors.enabled != bool(d.get("mirror", false)):
			mirrors.set_enabled(bool(d.get("mirror", false)))
		mirrors.update(dt, truck.model.global_transform, true)


func _swing_chandelier(dt: float, lat: float, lon: float) -> void:
	if dt <= 0.0:
		return
	if chandelier != null:
		var r: Array = pendulum(_ch_ang, _ch_vel, dt, lat, lon, CHAND_LEN_M)
		_ch_ang = r[0]
		_ch_vel = r[1]
		chandelier.basis = Basis(Vector3(0, 0, 1), -_ch_ang.x) * Basis(Vector3(1, 0, 0), _ch_ang.y)
	if charm != null:
		var r2: Array = pendulum(_am_ang, _am_vel, dt, lat, lon, 0.11)
		_am_ang = r2[0]
		_am_vel = r2[1]
		var b0: Basis = Basis.IDENTITY
		charm.basis = b0 * Basis(Vector3(0, 0, 1), -_am_ang.x) * Basis(Vector3(1, 0, 0), _am_ang.y)


## One step of a damped pendulum pushed by the truck's accelerations. Returns [angle, velocity].
static func pendulum(ang: Vector2, vel: Vector2, dt: float, lat: float, lon: float, length: float) -> Array:
	var w2: float = 9.8 / length
	var force := Vector2(-lat, lon) / length * 0.8
	var acc: Vector2 = -ang * w2 - vel * 1.6 + force
	vel += acc * dt
	ang += vel * dt
	return [ang.limit_length(0.5), vel]


## T-391: the driver's body (hands, sleeves) is hidden in the garage "ver por dentro" (nobody at the wheel).
func set_driver_body(on: bool) -> void:
	if driver == null:
		return
	for arr in [driver.hands, driver.forearms, driver.uppers]:
		for mi in arr:
			(mi as MeshInstance3D).visible = on


func amulet_angle() -> Vector2:
	return _am_ang


func chandelier_angle() -> Vector2:
	return _ch_ang


## Eye in model space this frame (head inertia + vibration + the side glance).
func eye_local() -> Transform3D:
	var eye: Vector3 = lay["eye"]
	var off: Vector3 = motion.head_pos
	var side: float = motion.head_yaw / CockpitMotion.LOOK_YAW_RAD
	var lean := Vector3(-side * 0.07, 0.0, -absf(side) * 0.04)
	var b := Basis(Vector3.UP, motion.head_yaw) * Basis(Vector3.RIGHT, deg_to_rad(float(lay["pitch_deg"]) + pitch_add_deg) * (1.0 - absf(side) * 0.5)) \
			* Basis(Vector3(0, 0, 1), motion.head_roll)
	return Transform3D(b, eye + off + lean)


## Global camera transform. `speed`/`rpm01` feed the vibration. With the sway "off" the eye ignores the body roll and
## pitch (truck frame without RaceFeel's motion); "soft" takes half of it.
func camera_xf(speed: float, rpm01: float) -> Transform3D:
	var body: Transform3D = truck.model.global_transform
	if _sway < 0.999:
		var flat: Transform3D = truck.global_transform * _rest_xf
		body = flat.interpolate_with(body, clampf(_sway * 1.25, 0.0, 1.0))
	var xf: Transform3D = body * eye_local()
	xf.origin += xf.basis * motion.vibration(speed, rpm01, _sway)
	return xf.orthonormalized()


## --cockpit-debug: lists the truck meshes in front of the eye (what could block the view from the cab).
func _debug_in_view(n: Node) -> void:
	if n == self:
		return
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null and mi.is_visible_in_tree():
		var box: AABB = truck.model.global_transform.affine_inverse() * mi.global_transform * mi.mesh.get_aabb()
		var eye: Vector3 = lay["eye"]
		var hit: bool = false
		for k in 12:
			var p: Vector3 = eye + Vector3(0, -0.1, -0.25 - k * 0.25)
			if box.grow(0.02).has_point(p):
				hit = true
		if hit:
			var mats: Array[String] = []
			for s in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(s)
				mats.append(m.resource_name if m != null else "?")
			print("COCKPIT_T325 na frente: %s %s %s" % [mi.get_path(), mats, box])
	for c in n.get_children():
		_debug_in_view(c)


## Box of the cab interior in model space (the driver's room).
func interior_box() -> AABB:
	var iw: float = lay["half_w"]
	var wb: Vector3 = lay["ws_bot"]
	var p0 := Vector3(-iw, float(lay["floor_y"]), wb.z - 0.05)
	var p1 := Vector3(iw, float(lay["ceil_y"]) + 0.04, float(lay["back_z"]))
	return AABB(p0, p1 - p0)


## Some cab models carry planes INSIDE the cab (a dark backdrop that fakes an interior from outside, double-sided
## panels): seen from the seat they are a wall in front of the eye. While inside, each truck mesh that reaches the
## interior box gets a copy without the triangles whose centre is inside it (made once, kept for the next time).
func _cull_interior(n: Node) -> void:
	if n == self:
		return
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh is ArrayMesh and mi.is_visible_in_tree():
		if _culled.has(mi):
			mi.mesh = _culled[mi][1]
		else:
			var rel: Transform3D = truck.model.global_transform.affine_inverse() * mi.global_transform
			var box: AABB = interior_box()
			if box.intersects(rel * mi.mesh.get_aabb()):
				var cut: ArrayMesh = cull_mesh(mi.mesh as ArrayMesh, rel, box)
				if cut != null:
					_culled[mi] = [mi.mesh, cut]
					mi.mesh = cut
	for c in n.get_children():
		_cull_interior(c)


## Copy of `mesh` without the triangles whose centre (through `xf`) is inside `box`; null when nothing is removed.
static func cull_mesh(mesh: ArrayMesh, xf: Transform3D, box: AABB) -> ArrayMesh:
	var out := ArrayMesh.new()
	var removed: int = 0
	for s in mesh.get_surface_count():
		var arr: Array = mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx.resize(verts.size())
			for i in verts.size():
				idx[i] = i
		var keep := PackedInt32Array()
		for t in range(0, idx.size() - 2, 3):
			var c: Vector3 = xf * ((verts[idx[t]] + verts[idx[t + 1]] + verts[idx[t + 2]]) / 3.0)
			if box.has_point(c):
				removed += 1
			else:
				keep.append(idx[t])
				keep.append(idx[t + 1])
				keep.append(idx[t + 2])
		if keep.is_empty():
			keep = PackedInt32Array([0, 0, 0])               # degenerate triangle keeps the surface (materials)
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arr, [], {}, 0)
		out.surface_set_material(s, mesh.surface_get_material(s))
		out.surface_set_name(s, mesh.surface_get_name(s))
	return out if removed > 0 else null
