class_name NodePool
extends RefCounted
## T-462: reusable effect nodes (sparks, debris, flashes, smoke, wreck lamps and triangles). Creating a node, a mesh
## or a particle system in the middle of the race costs allocations and, the first time, a shader build: the pool
## makes them all at the start (`prewarm`, hidden under `holder`) and `take()` / `give()` only show and hide them.
## If a burst needs more than the pool has, `take()` makes one more (counted in `extra`) and keeps it afterwards.

var holder: Node                        # parent of the idle nodes
var _make: Callable                     # func() -> Node (a fresh, configured node, not in the tree)
var _idle: Array[Node] = []
var created: int = 0                    # nodes made in total
var extra: int = 0                      # nodes made after prewarm (taken while the pool was empty)
var _warmed: bool = false


func _init(holder_: Node, make: Callable) -> void:
	holder = holder_
	_make = make


## Makes `n` nodes now (call while the loading screen / setup runs).
func prewarm(n: int) -> void:
	for i in n:
		var node: Node = _new_node()
		_park(node)
	_warmed = true


func idle_count() -> int:
	return _idle.size()


## A hidden node ready to be configured and shown. Parent = `holder` (reparent it if it must follow something).
func take() -> Node:
	while not _idle.is_empty():
		var node: Node = _idle.pop_back()
		if is_instance_valid(node):
			return node
	if _warmed:
		extra += 1
	var fresh: Node = _new_node()
	if fresh.get_parent() == null:
		holder.add_child(fresh)
	return fresh


## Back to the pool: hidden, under `holder` again.
func give(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.get_parent() != holder:
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		holder.add_child(node)
	_park(node)


func _new_node() -> Node:
	created += 1
	return _make.call() as Node


func _park(node: Node) -> void:
	if node.get_parent() == null:
		holder.add_child(node)
	if node is Node3D:
		(node as Node3D).visible = false
	if node is CPUParticles3D:
		(node as CPUParticles3D).emitting = false
	_idle.append(node)
