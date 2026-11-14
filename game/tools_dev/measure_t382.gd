extends SceneTree
## T-382: medidas de encaixe dos tetos raros por cabine (para docs/AUDITORIA_PECAS.md, secao "Tetos raros (T-382)").
## Monta cada peca pelo jogo (TruckNode.apply_loadout, assento no teto real) nas 7 cabines e imprime uma tabela markdown:
## escala, largura/fundo/altura montada, folga ate o topo da caixa do encaixe, veredito do PartOverlap (peca x caminhao),
## folga/entrada e zonas protegidas. Sem tela:
##   godot --headless --path game -s res://tools_dev/measure_t382.gd

const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const IDS: Array[String] = ["deck_torii", "deck_sensu", "deck_pagoda"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	print("| Peça | Cabine | Escala | Largura × fundo × altura (m) | Topo até o limite da caixa | Veredito | Folga / entra | Zonas |")
	print("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for id in IDS:
		for cb in OV.CABS:
			var cab: String = String(cb[0])
			var body: String = "canter" if String(cb[1]) == "canter" else "base"
			var t: TruckNode = OV.make_truck(body, cab)
			var d: PartDef = gs.part(id)
			var defs: Array[PartDef] = [d]
			var f: PackedVector3Array = OV.mount(t, defs)[id]
			var n: Node3D = t.part_nodes(id)[0]
			var box: AABB = PartFit.aabb_in(n, t.model)
			var s: Dictionary = TruckSockets.socket(t.sockets_data(), "andon")
			var top: float = float(s["box"][1][1]) - box.end.y
			var r: Dictionary = PartOverlap.against(f, OV.truck_solid(t))
			var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f)
			var fit: String = "folga %.3f" % float(r["gap"]) if float(r["depth_max"]) <= 0.0 else "entra %.3f" % float(r["depth_max"])
			print("| `%s` | %s | %.2f | %.2f × %.2f × %.2f | %.2f | %s | %s | %s |" % [id, cab,
					TruckSockets.fit_scale(t.sockets_data(), cat.entry(id)), box.size.x, box.size.z, box.size.y, top,
					r["verdict"], fit, "nenhuma" if zones.is_empty() else str(zones)])
			OV.unmount(t, defs)
			OV.drop_truck(t)
	quit(0)
