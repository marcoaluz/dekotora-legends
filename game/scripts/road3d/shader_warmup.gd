class_name ShaderWarmup
extends Node
## T-362 fase 6: pre-warms the shaders of the race. The renderer (and the video driver) builds a shader the first time
## something that uses it is DRAWN; along a race that happens whenever a new kind of thing shows up: scenery coming
## into view, the first turn signal, the first puff of smoke. Measured with the shader cache off: a 120-150 ms freeze
## each time, a dozen of them in the first 12 s of a night race (40-50 ms with the cache of a second run).
## This node draws every kind of mesh of the scene once at the start, a few per frame, while the intro / countdown
## is on the screen, so the freezes happen there and not in the race.
## How: for each kind (same mesh + same materials + same instancing) it puts a COPY of the instance, shrunk to almost
## nothing and far below the road, in front of the camera for one frame. The originals are never touched, so hidden
## things (signal halos, smoke meshes) are covered too. Second pass with a dim lamp that reaches everything: the
## first OmniLight of a race (toll roof, tunnel) is one more variant of every shader.
## Presentation only: it never touches the simulation. `--no-warmup` turns it off (to compare).

const PER_FRAME: int = 12                 # kinds per frame while frames are slow (shaders being built) ...
const PER_FRAME_MAX: int = 96             # ... growing to this while they are fast (everything already in the cache)
const SLOW_MS: float = 28.0
const MARGIN: float = 16000.0
const DEPTH: float = 400.0                # m below the camera (real size: a shrunk copy was not compiled)
const HOLD_MAX_S: float = 6.0             # the offline countdown waits for the warm-up at most this long
## T-462 load mode: the warm-up runs behind the opaque loading screen (before the duel opening is shown), so whole
## batches can be drawn per frame; the screen only needs a few frames per second to keep moving.
const LOAD_BATCH: int = 48                # first batch in load mode
const LOAD_BATCH_MIN: int = 12
const LOAD_BATCH_MAX: int = 512
const LOAD_SLOW_MS: float = 250.0         # a frame slower than this halves the batch; under LOAD_FAST_MS it doubles
const LOAD_FAST_MS: float = 100.0
const LOAD_MAX_S: float = 10.0            # the loading screen waits at most this long; the rest goes on in the opening

var total: int = 0                        # kinds found
var frames: int = 0
var held_s: float = 0.0
var _kinds: Array[GeometryInstance3D] = []
var _next: int = 0
var _copies: Array[Node3D] = []
var _pass: int = 0
var passes: int = 2                       # T-462: 1 = only the plain pass (menu/garage: no omni light there to warm)
var _lamp: OmniLight3D
var _t0: int = 0
var _batch: int = PER_FRAME
var load_mode: bool = false:              # T-462: set by the race while its loading screen still covers everything
	set(v):
		if v and not load_mode:
			_batch = LOAD_BATCH
		load_mode = v


static func enabled() -> bool:
	return DisplayServer.get_name() != "headless" and not "--no-warmup" in OS.get_cmdline_user_args()


## Starts the warm-up of everything under `root` (the race scene). Null when disabled.
static func start(root: Node3D) -> ShaderWarmup:
	if not enabled():
		return null
	var w := ShaderWarmup.new()
	w.name = "ShaderWarmup"
	root.add_child(w)
	w._kinds = pick_kinds(root)
	w.total = w._kinds.size()
	w._t0 = Time.get_ticks_msec()
	return w


## One instance per kind of mesh under `root`, visible or not (works without a window: tests).
static func pick_kinds(root: Node) -> Array[GeometryInstance3D]:
	var seen: Dictionary = {}
	var out: Array[GeometryInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var key: String = kind_of(n)
		if key == "" or seen.has(key):
			continue
		seen[key] = true
		out.append(n as GeometryInstance3D)
	return out


## "" = nothing to warm. Same mesh + same materials + same kind of instancing = same kind.
static func kind_of(n: Node) -> String:
	if n is ShaderWarmup or (n.get_parent() is ShaderWarmup):
		return ""
	var gi: GeometryInstance3D = n as GeometryInstance3D
	if gi == null:
		return ""
	var mesh: Mesh = null
	var tag: String = ""
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		mesh = mi.mesh
		tag = "m"
		if mesh != null:
			for s in mesh.get_surface_count():
				var so: Material = mi.get_surface_override_material(s)
				if so != null:
					tag += "o%d" % so.get_instance_id()
	elif n is MultiMeshInstance3D:
		var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
		if mm != null:
			mesh = mm.mesh
			tag = "i%d%d" % [int(mm.use_colors), int(mm.use_custom_data)]
	elif n is CPUParticles3D:
		mesh = (n as CPUParticles3D).mesh
		tag = "i11"
	elif n is SpriteBase3D:                            # Label3D / Sprite3D (km posts, graffiti, signs): their own shaders
		var sp: SpriteBase3D = n as SpriteBase3D
		var extra: int = 0
		if n is Label3D:
			extra = int((n as Label3D).outline_size > 0)
		return "sp|%s|%d|%d|%d|%d|%d|%d|%d|%d" % [n.get_class(), sp.billboard, int(sp.shaded), int(sp.double_sided),
				int(sp.no_depth_test), int(sp.fixed_size), sp.alpha_cut, sp.texture_filter, extra]
	if mesh == null:
		return ""
	var mo: Material = gi.material_override
	return "%s|%d|%d" % [tag, mesh.get_instance_id(), mo.get_instance_id() if mo != null else 0]


## A throw-away copy that draws with the same shader as `g`: same mesh and materials, same instancing flags.
static func copy_of(g: GeometryInstance3D) -> GeometryInstance3D:
	var out: GeometryInstance3D
	if g is SpriteBase3D:
		out = g.duplicate() as GeometryInstance3D
		out.visible = true
		out.visibility_range_begin = 0.0
		out.visibility_range_end = 0.0
		out.extra_cull_margin = MARGIN
		return out
	if g is MeshInstance3D:
		var src: MeshInstance3D = g as MeshInstance3D
		var mi := MeshInstance3D.new()
		mi.mesh = src.mesh
		for s in src.mesh.get_surface_count():
			mi.set_surface_override_material(s, src.get_surface_override_material(s))
		out = mi
	else:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		if g is MultiMeshInstance3D:
			var smm: MultiMesh = (g as MultiMeshInstance3D).multimesh
			mm.use_colors = smm.use_colors
			mm.use_custom_data = smm.use_custom_data
			mm.mesh = smm.mesh
		else:
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = (g as CPUParticles3D).mesh
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		if mm.use_colors:
			mm.set_instance_color(0, Color.WHITE)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		out = mmi
	out.material_override = g.material_override
	out.layers = g.layers
	out.cast_shadow = g.cast_shadow
	out.extra_cull_margin = MARGIN
	return out


## T-462: size of the next batch from the last frame time (ms). Race: small while frames are slow (shaders being
## built under the opening). Load mode: big batches, halved only when a frame stalls the loading screen.
static func next_batch(batch: int, frame_ms: float, in_load: bool) -> int:
	if in_load:
		if frame_ms > LOAD_SLOW_MS:
			return maxi(batch / 2, LOAD_BATCH_MIN)
		if frame_ms < LOAD_FAST_MS:
			return mini(batch * 2, LOAD_BATCH_MAX)
		return batch
	return PER_FRAME if frame_ms > SLOW_MS else mini(batch * 2, PER_FRAME_MAX)


## T-462: 0..1 of both passes (the loading screen bar while the warm-up runs behind it).
func progress() -> float:
	if total <= 0:
		return 1.0
	return clampf((float(_pass) * float(total) + float(_next)) / (float(passes) * float(total)), 0.0, 1.0)


## T-462: a scene that just built (the menu on the first opening, the garage) warms its shaders BEHIND the loading
## screen: the first frames (the slowest: every shader of the 3D scene) are drawn while the screen still covers
## everything, so the scene opens without the long frozen frame. Only with the fader running (StagedBuild.wanted).
## `from` / `to` = the bar of the screen during the warm-up. Await it; returns at once when there is nothing to do.
static func warm_behind_screen(root: Node3D, from: float = 0.75, to: float = 0.99, passes_: int = 1) -> void:
	var tree: SceneTree = root.get_tree()
	var w: ShaderWarmup = start(root)
	if w == null:
		return
	w.passes = passes_
	w.load_mode = true
	w.process_mode = Node.PROCESS_MODE_ALWAYS
	SceneFader.report(tree, from)
	while is_instance_valid(w) and w.running() and w.held_s < LOAD_MAX_S:
		await tree.process_frame
		if not is_instance_valid(w):
			break
		SceneFader.report(tree, lerpf(from, to, w.progress()))
	if is_instance_valid(w):
		w.load_mode = false                      # (cap reached: the rest goes on with small batches)
	LoadClock.mark("aquecimento_na_tela")


## Still working? (the offline countdown holds while this is true, up to HOLD_MAX_S)
func running() -> bool:
	return _pass < passes


func holding() -> bool:
	return running() and held_s < HOLD_MAX_S


func _process(delta: float) -> void:
	frames += 1
	held_s += delta
	_batch = next_batch(_batch, delta * 1000.0, load_mode)
	for c in _copies:
		c.queue_free()
	_copies.clear()
	if _pass >= passes:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	if _next >= _kinds.size():
		_pass += 1
		_next = 0
		if _pass == 1 and passes > 1:                # second pass: the same kinds lit by an omni light
			_lamp = OmniLight3D.new()
			_lamp.light_energy = 0.002
			_lamp.omni_range = 4000.0
			_lamp.shadow_enabled = false
			add_child(_lamp)
		else:
			print("AQUECIMENTO_T362 tipos=%d quadros=%d tempo=%.1f s%s" % [total, frames, (Time.get_ticks_msec() - _t0) / 1000.0,
					" (na tela de carregamento)" if load_mode else ""])
			queue_free()
		return
	if _lamp != null:
		_lamp.global_position = cam.global_position
	var at: Vector3 = cam.global_position + Vector3(0.0, -DEPTH, 0.0)
	var n: int = 0
	while n < _batch and _next < _kinds.size():
		var g: GeometryInstance3D = _kinds[_next]
		_next += 1
		if not is_instance_valid(g):
			continue
		var c: GeometryInstance3D = copy_of(g)
		add_child(c)
		c.global_transform = Transform3D(Basis.IDENTITY, at)
		_copies.append(c)
		n += 1
