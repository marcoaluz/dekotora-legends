extends SceneTree
## T-354: onde o caminhao (acelerador no fundo, sem tocar) sai da faixa em cada rota: z, curva, velocidade e desvio.
func _initialize() -> void:
	for r in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		var track: Track = (load("res://data/routes/%s.tres" % r) as RouteDef).build_track()
		var sim := RaceSim.new(track)
		var i: int = sim.add_truck(0.0, 0.0)
		var t: TruckSim = sim.trucks[i]
		TruckConfig.apply(t, {})
		var last_print: float = -1000.0
		var n: int = 0
		var vmax: float = 0.0
		while t.z < track.length_m and n < 30 * 400:
			sim.set_command(i, Commands.make(0.0, 1.0, 0.0))
			sim.step()
			n += 1
			vmax = maxf(vmax, t.speed)
			var dev: float = absf(t.x - Lanes.X[t.lane]) * Track.ROAD_HALF_WIDTH_M
			if dev > 0.6 and t.z - last_print > 60.0 and t.z > 300.0:
				last_print = t.z
				print("%s z=%.0f curva=%.2f v=%.0f km/h desvio=%.2f m" % [r, t.z, track.curve_at(t.z), t.speed * 3.6, dev])
		print("%s fim t=%.1f s vmax=%.0f km/h" % [r, n * RaceSim.FIXED_DT, vmax * 3.6])
	quit(0)
