extends SceneTree
## T-381: confere o `room` medido no Blender (encaixes fenders_r/l) contra a malha REAL do jogo (o que sobra depois do
## StockClean e do para-lama de fabrica escondido). Mesmos raios do t272b_measure.fenders: do centro do eixo para fora,
## a cada `dang` graus, em 4 x ao longo do rodado + x_out + 2 cm. Imprime os angulos em que o jogo tem MENOS espaco.
## Uso: godot --headless --path game -s res://tools_dev/probe_fender_room_t381.gd -- --body=alubox --cab=chata
##   [--all] (todas as cargas x chata + Canter) [--part=fender_extension]

const FD_XS: int = 4
const FD_REACH: float = 0.30

var _jobs: Array = []
var _t: TruckNode
var _f: int = 0
var _part: String = "fender_extension"


func _initialize() -> void:
	var body: String = "alubox"
	var cab: String = "chata"
	var all: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--body="):
			body = a.get_slice("=", 1)
		elif a.begins_with("--cab="):
			cab = a.get_slice("=", 1)
		elif a.begins_with("--part="):
			_part = a.get_slice("=", 1)
		elif a == "--all":
			all = true
	if all:
		for b in ["base", "leve", "longo", "graneleira", "alubox", "pinkbox", "tanker", "tarp", "dump"]:
			_jobs.append([b, cab])
		_jobs.append(["canter", "canter"])
	else:
		_jobs.append([body, cab])


func _process(_d: float) -> bool:
	if _t == null:
		if _jobs.is_empty():
			quit()
			return true
		var j: Array = _jobs.pop_front()
		_t = TruckNode.new()
		_t.body_kind = String(j[0])
		_t.cab_kind = String(j[1])
		root.add_child(_t)
		_f = 0
		return false
	_f += 1
	if _f == 1:
		var defs: Array[PartDef] = [root.get_node("GameState").part(_part)]
		_t.apply_loadout(defs, {})
		return false
	if _f < 3:
		return false
	_check()
	root.remove_child(_t)
	_t.free()
	_t = null
	return false


func _check() -> void:
	var model: Node3D = _t.model
	var data: Dictionary = _t.sockets_data()
	var tm := TriangleMesh.new()
	tm.create_from_faces(PartOverlap.faces_of([model], model, func(n: Node) -> bool: return String(n.name).begins_with("acc_")))
	var worst: float = 0.0
	var lines: Array = []
	for side in ["r", "l"]:
		var sx: float = 1.0 if side == "r" else -1.0
		for a in TruckSockets.socket(data, "fenders_" + side).get("axles", []):
			var r: float = float(a["r"])
			var x_in: float = float(a["x_in"])
			var x_out: float = float(a["x_out"])
			var xs: Array = []
			for k in FD_XS:
				xs.append(x_in + (x_out - x_in) * (k + 0.5) / FD_XS)
			xs.append(x_out + 0.02)
			var room: Array = a.get("room", [])
			var dang: float = float(a.get("dang", 5.0))
			for i in room.size():
				var t: float = deg_to_rad(i * dang)
				var d := Vector3(0.0, sin(t), cos(t))
				var best: float = INF
				for x in xs:
					var o: Vector3 = Vector3(sx * float(x), float(a["yc"]), float(a["zc"])) + d * (r + 0.005)
					var h: Dictionary = tm.intersect_ray(o, d)
					if h.is_empty():
						continue
					var dist: float = r + 0.005 + o.distance_to(h["position"])
					if dist <= float(a["r_in"]) + FD_REACH:
						best = minf(best, dist)
				var js: float = INF if room[i] == null else float(room[i])
				if best < js - 0.01:
					worst = maxf(worst, (js if js < INF else float(a["r_in"]) + FD_REACH) - best)
					lines.append("   %s zc=%.2f ang=%d: blender %s jogo %.3f" % [side, float(a["zc"]), int(i * dang),
						"livre" if js == INF else "%.3f" % js, best])
	print("ROOM %s/%s: %d angulos com menos espaco no jogo (pior %.3f m)" % [_t.body_kind, _t.cab_kind, lines.size(), worst])
	for l in lines.slice(0, 12):
		print(l)
