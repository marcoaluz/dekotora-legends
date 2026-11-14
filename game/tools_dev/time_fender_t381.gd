extends SceneTree
## T-381: quanto custa montar um para-lama (com a parede medida na hora, FenderFit.walls) e o ajuste fino (PartNudge).
## Uso: godot --headless --path game -s res://tools_dev/time_fender_t381.gd -- [--body=alubox] [--cab=chata] [--n=5]

var _t: TruckNode
var _f: int = 0
var _a: Dictionary = {"body": "alubox", "cab": "chata", "n": "5"}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_a[a.substr(2, a.find("=") - 2)] = a.get_slice("=", 1)
	_t = TruckNode.new()
	_t.body_kind = String(_a["body"])
	_t.cab_kind = String(_a["cab"])
	root.add_child(_t)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 2:
		return false
	var gs: Node = root.get_node("GameState")
	var t1: int = Time.get_ticks_usec()
	PartSnap.truck_mesh(_t.model)
	print("TIME malha do caminhao para os raios (PartSnap.truck_mesh, 1 vez por caminhao): %.1f ms" % ((Time.get_ticks_usec() - t1) / 1000.0))
	var data: Dictionary = _t.sockets_data()
	var rings: Array = FenderFit.stock_rings(data)
	var t2: int = Time.get_ticks_usec()
	var nax: int = 0
	for side in ["r", "l"]:
		for a in TruckSockets.socket(data, "fenders_" + side).get("axles", []):
			FenderFit.walls(_t.model, a, 1.0 if side == "r" else -1.0, rings, FenderFit.outer_radii(a, 0.05))
			nax += 1
	print("TIME FenderFit.walls (%d eixos x lado): %.1f ms" % [nax, (Time.get_ticks_usec() - t2) / 1000.0])
	for id in ["fender_chrome_ribs", "stack_j_amber", "boxlight_bulb_r"]:
		var defs: Array[PartDef] = [gs.part(id)]
		var best: int = 1 << 30
		var first: int = 0
		for i in int(_a["n"]):
			var t0: int = Time.get_ticks_usec()
			_t.apply_loadout(defs, {})
			var dt: int = Time.get_ticks_usec() - t0
			if i == 0:
				first = dt
			best = mini(best, dt)
		print("TIME %s em %s/%s: 1a %.1f ms, melhor %.1f ms" % [id, _a["cab"], _a["body"], first / 1000.0, best / 1000.0])
	quit()
	return true
