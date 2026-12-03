class_name UiScaleFit
extends Node
## T-586: keeps the big phone UI from spilling out of the screen. Some screens were made with almost no spare height
## at 540 units (Perfil, Campanha): at 1.3 their VOLTAR / CORRER would fall below the edge. After every screen change
## this measures what the open screens need (minimum size of the top containers) and lowers the factor just enough,
## per screen: the menu stays at 1.3, the Campanha gets what fits. Never below 1.0; never above UiScale.menu_factor().
## Lives under the root (created by UiScale.watch). Does nothing when the wanted factor is 1.0 (PC, race).
## Debug: `-- --ui-scale-log` prints each change (UISCALE_T586 ...).

const CHECK_S: float = 0.4          # periodic re-check (content may grow without a new node)
const SETTLE_FRAMES: int = 3        # re-measure on the next frames after a change (layout catches up)
const STEP_MIN: float = 0.01

var _dirty: bool = true
var _settle: int = 0
var _cap: float = 0.0               # highest factor allowed until the next screen change (avoids up/down flips)
var _timer: float = 0.0
var _last_target: float = -1.0      # the option / scene changed the wanted factor: measure again from it
var _log: bool = false


func _ready() -> void:
	name = "UiScaleFit"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_log = "--ui-scale-log" in OS.get_cmdline_user_args()
	get_tree().node_added.connect(_on_tree_changed)
	get_tree().node_removed.connect(_on_tree_changed)


func _on_tree_changed(n: Node) -> void:
	if n is Control or n is CanvasLayer:
		_dirty = true


func _process(dt: float) -> void:
	_timer += dt
	if not _dirty and _settle <= 0 and _timer < CHECK_S:
		return
	var structural: bool = _dirty
	_dirty = false
	_timer = 0.0
	_settle = maxi(_settle - 1, 0)
	var tree: SceneTree = get_tree()
	var path: String = tree.current_scene.scene_file_path if tree.current_scene != null else ""
	var target: float = UiScale.factor_for_scene(path)
	var root: Window = tree.root
	if target <= 1.0:
		_cap = 1.0
		_last_target = target
		_put(root, 1.0, "alvo 1.0")
		return
	if not is_equal_approx(target, _last_target):
		structural = true
		_last_target = target
	if structural:
		_cap = target
		_settle = SETTLE_FRAMES                     # a new screen finishes its layout over the next frames
	var cur: float = root.content_scale_factor
	var view: Vector2 = root.get_visible_rect().size
	var need: Vector2 = needed_size(root)
	var f: float = fit_factor(minf(_cap, target), view * cur, need)
	if f < cur - STEP_MIN:
		_cap = f                                    # stays at most here until the screen changes
	if absf(f - cur) >= STEP_MIN:
		_put(root, f, "precisa %dx%d" % [roundi(need.x), roundi(need.y)])
		_settle = SETTLE_FRAMES


## Pure: biggest factor <= `wanted` (>= 1.0) with which `need` (units) fits in a screen of `base` units at factor 1.
static func fit_factor(wanted: float, base: Vector2, need: Vector2) -> float:
	var f: float = wanted
	if need.x > 0.0:
		f = minf(f, base.x / need.x)
	if need.y > 0.0:
		f = minf(f, base.y / need.y)
	return clampf(f, 1.0, maxf(wanted, 1.0))


## Units the open screens need: the largest minimum size among the top containers (a Container whose parent is not
## a Container), plus the margins of their anchors. Skips sub-windows, hidden branches and the 3D world (only the
## scene root may be a Node3D: its CanvasLayers hold the screen).
static func needed_size(root: Node, depth: int = 0) -> Vector2:
	var out := Vector2.ZERO
	for c in root.get_children():
		if c is Window or c is SubViewport or (c is Node3D and depth >= 1):
			continue
		if c is Container:
			var ct := c as Container
			if not ct.is_visible_in_tree() or ct.top_level:
				continue
			var m: Vector2 = ct.get_combined_minimum_size()
			if is_equal_approx(ct.anchor_left, 0.0) and is_equal_approx(ct.anchor_right, 1.0):
				m.x += maxf(ct.offset_left, 0.0) + maxf(-ct.offset_right, 0.0)
			if is_equal_approx(ct.anchor_top, 0.0) and is_equal_approx(ct.anchor_bottom, 1.0):
				m.y += maxf(ct.offset_top, 0.0) + maxf(-ct.offset_bottom, 0.0)
			out = out.max(m)
		elif c is CanvasLayer:
			if (c as CanvasLayer).visible:
				out = out.max(needed_size(c, depth + 1))
		elif c is CanvasItem:
			if (c as CanvasItem).visible:
				out = out.max(needed_size(c, depth + 1))
		else:
			out = out.max(needed_size(c, depth + 1))
	return out


func _put(root: Window, f: float, why: String) -> void:
	if is_equal_approx(root.content_scale_factor, f):
		return
	if _log:
		print("UISCALE_T586 %.2f -> %.2f (%s)" % [root.content_scale_factor, f, why])
	root.content_scale_factor = f
