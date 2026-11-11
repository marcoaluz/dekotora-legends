extends SceneTree
## T-354: quanto custa montar a corrida nos trechos mais longos. Para cada trecho monta a corrida 2 vezes: com o trecho
## ANTIGO (so as secoes de antes da T-354, montado em memoria) e com o trecho de hoje; imprime tempo de montagem
## (_ready), memoria estatica e numero de nos (depois de uma montagem de aquecimento, com os recursos ja em cache). Sem tela: o custo de GPU nao entra (so CPU/memoria).
## Uso: godot --headless --path game -s res://tools_dev/measure_route_load_t354.gd [-- --only=kanto_2_viaduct]

## Secoes que cada trecho tinha antes da T-354.
const OLD_SECTIONS: Dictionary = {"kanto_1_coast": 10, "kanto_2_viaduct": 8, "kanto_3_mountain": 9}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var only: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7)
	for rid in OLD_SECTIONS:
		if only != "" and rid != only:
			continue
		var cur: RouteDef = load("res://data/routes/%s.tres" % rid) as RouteDef
		var old: RouteDef = cur.duplicate(true) as RouteDef
		old.sections = old.sections.slice(0, int(OLD_SECTIONS[rid]))
		var keep: Array[Dictionary] = []
		for e in old.events:
			if float(e["z"]) < old.length_m() - 400.0:
				keep.append(e)
		old.events = keep
		for pair in [["aquecimento", cur], ["antes", old], ["depois", cur]]:   # 1a montagem carrega os recursos (fria)
			await _measure(rid, String(pair[0]), pair[1] as RouteDef)
	quit(0)


func _measure(rid: String, tag: String, r: RouteDef) -> void:
	var gs = root.get_node("GameState")
	gs.new_profile()
	gs.pending_contract = {}
	gs.pending_stage = null
	gs.rival_test = {}
	gs.pending_route = r
	var mem0: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	var n0: float = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var t0: int = Time.get_ticks_msec()
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	var ms: int = Time.get_ticks_msec() - t0
	var mem: float = (Performance.get_monitor(Performance.MEMORY_STATIC) - mem0) / 1048576.0
	var nodes: float = Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - n0
	print("LOAD_T354 %s %s comprimento=%.0f m montagem=%d ms memoria=+%.0f MB nos=%d" % [rid, tag, r.length_m(), ms, mem, int(nodes)])
	if is_instance_valid(scene):
		scene.queue_free()
	await process_frame
	await process_frame
