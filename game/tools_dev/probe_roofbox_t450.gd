extends SceneTree
## T-450: para cada caminhao x deque frontal x peca da Segunda parte do teto, diz se POR CIMA e POR BAIXO cabem
## (RoofBox.top_ok / under_ok) e a altura que falta. Uso:
##   godot --headless --path game -s res://tools_dev/probe_roofbox_t450.gd [-- --bodies=base,longo --cabs=chata,jac]


func _init() -> void:
	var args: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	var bodies: PackedStringArray = String(args.get("bodies", "base")).split(",")
	var cabs: PackedStringArray = String(args.get("cabs", ",".join(TruckNode.CABS))).split(",")
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	var decks: Array[PartDef] = []
	var boxes: Array[PartDef] = []
	for f in DirAccess.get_files_at("res://data/parts"):
		if not f.ends_with(".tres"):
			continue
		var d: PartDef = load("res://data/parts/" + f) as PartDef
		if d == null:
			continue
		if String(d.slot) == "andon":
			decks.append(d)
		elif String(d.slot) == RoofBox.SLOT:
			boxes.append(d)
	var n_top: int = 0
	var n_under: int = 0
	var n_tot: int = 0
	for body in bodies:
		for cab in cabs:
			var data: Dictionary = DeckStack.truck_data(body, cab)
			var sk: Dictionary = TruckSockets.socket(data, "andon")
			print("== %s/%s  anchor_y=%.3f stack_max_y=%s" % [body, cab, float(sk.get("anchor", [0, 0, 0])[1]),
				str(sk.get("stack_max_y", "-"))])
			for bd in boxes:
				var be: Dictionary = cat.entry(bd.accessory_id)
				var line: String = "  %-22s" % bd.id
				var tops: Array[String] = []
				var unders: Array[String] = []
				var neither: Array[String] = []
				for dd in decks:
					var de: Dictionary = cat.entry(dd.accessory_id)
					var t: bool = RoofBox.top_ok(data, dd.accessory_id, bd.accessory_id)
					var u: bool = RoofBox.under_ok(data, dd.accessory_id, bd.accessory_id)
					n_tot += 1
					if t:
						n_top += 1
						tops.append(String(dd.id))
					if u:
						n_under += 1
						unders.append(String(dd.id))
					if not t and not u:
						neither.append(String(dd.id))
					if args.has("verbose"):
						var why: String = ""
						if not t:
							if not DeckStack.accepts_top(dd.accessory_id):
								why = "deque sem base"
							elif sk.has("stack_max_y"):
								var sc: float = TruckSockets.fit_scale(data, de)
								var top: float = float(sk["anchor"][1]) + (float(SocketSeat.stack_info(de).get("top_y", 0.0)) \
									+ SocketSeat.bounds(be).end.y) * sc
								why = "topo %.2f > %.2f" % [top, float(sk["stack_max_y"])]
						print("    %-24s top=%s under=%s %s" % [dd.id, t, u, why])
				print(line + " top:%d under:%d nenhum:%d  | top=%s" % [tops.size(), unders.size(), neither.size(), ",".join(tops)])
	print("TOTAL pares=%d top_ok=%d under_ok=%d" % [n_tot, n_top, n_under])
	quit()
