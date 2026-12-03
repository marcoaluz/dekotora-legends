extends SceneTree
## T-583: reference-bot time of every stage / freight route on the coast stretch with its CURRENT extra length
## (to check that a change in the coast hills keeps the calibration inside +-2 s without recalibrating).

func _init() -> void:
	var all: Array = []
	all.append_array(StageCatalog.all())
	all.append_array(FreightRouteCatalog.all())
	for s in all:
		if s.route() == null or String(s.route().id) != "kanto_1_coast":
			continue
		var r: RouteDef = RouteStretch.extended(s.route(), s.extra_length_m)
		var t: float = ReferenceBot.time_for(r)
		print("T583T %-4s ref=%.2f calib=%.2f agora=%.2f erro_ref=%+.2f" % [s.id, s.ref_time(), s.calibrated_time_s, t, t - s.ref_time()])
	quit()
