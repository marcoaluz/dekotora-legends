extends SceneTree
## T-272 etapa 6: sonda da traseira sem tela. Para cada caminhao (ou --only=stem1,stem2), monta cada placa de tras/frente
## e o contorno da porta (PartFit.check_part) e imprime os problemas; com --verbose mostra onde a placa ficou.
## Uso: godot --headless --path game -s res://tools_dev/probe_rear_t272.gd -- [--only=base_chata,canter] [--parts=a,b] [--verbose]
## Saida: linhas "REAR_T272 <stem> <peca> ok|<problemas>" e no fim "PROBE_REAR_T272 ok=N falhou=M".

const PARTS: Array[String] = ["plate_chrome_front", "plate_led_front", "plate_bulbs_front", "plate_wing_front",
	"rear_plate_custom", "plate_led_rear", "plate_bulbs_rear", "plate_wing_rear",
	"boxlight_dash_rear", "boxlight_bulb_rear", "boxlight_block_rear", "boxlight_neon_rear"]
const BODIES: Array[String] = ["leve", "base", "longo", "graneleira", "canter", "alubox", "tarp", "pinkbox", "tanker", "dump"]


func _initialize() -> void:
	var only: PackedStringArray = []
	var parts: Array[String] = PARTS
	var verbose: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--parts="):
			parts.assign(a.get_slice("=", 1).split(",", false))
		elif a == "--verbose":
			verbose = true
	var c := AccessoryCatalog.get_instance()
	var ok: int = 0
	var bad: int = 0
	for body in BODIES:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			var stem: String = "canter" if body == "canter" else "%s_%s" % [body, cab]
			if not only.is_empty() and not stem in only:
				continue
			var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
			var m: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", String(data["body"]), String(data["cab"]))
			for id in parts:
				var e: Dictionary = c.entry(id)
				if not (data.get("sockets", {}) as Dictionary).has(String(e.get("socket", ""))):
					continue                         # (contorno da porta: so bau fechado)
				var probs: Array[String] = PartFit.check_part(m, data, c, id)
				if probs.is_empty():
					ok += 1
				else:
					bad += 1
				var where: String = ""
				if verbose and PlateFit.handles(e):
					var n: Node3D = c.attach(m, id)
					PlateFit.place(m, m, TruckPlateSpots.spots(m, m, String(data["cab"])))
					var b: AABB = PartFit.aabb_in(n, m)
					where = " caixa=%s suporte=%s" % [str(b), str(n.get_node_or_null(PlateFit.BRACKET) != null)]
					n.get_parent().remove_child(n)
					n.free()
				print("REAR_T272 %s %s %s%s" % [stem, id, "ok" if probs.is_empty() else str(probs), where])
			m.free()
	print("PROBE_REAR_T272 ok=%d falhou=%d" % [ok, bad])
	quit(0 if bad == 0 else 1)
