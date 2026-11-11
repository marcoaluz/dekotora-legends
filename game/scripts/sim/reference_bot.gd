class_name ReferenceBot
extends RefCounted
## T-370: the REFERENCE bot of the track calibration: an average truck (TruckSim defaults, no parts) driven by a neutral bot
## (BotDriver normal) that runs the route alone in the simulation (no graphics, no events, the route's own traffic with a
## fixed seed). The same for every stage, so the time it takes measures the track, not the driver. Pure and deterministic.

const DT: float = RaceSim.FIXED_DT
const SEED: int = 500
const BOT_SEED: int = 70
const BOT_DIFFICULTY: int = 1


## Seconds the reference bot takes to cross `route` (the time it was still running at the limit when it did not arrive).
static func time_for(route: RouteDef, seed_: int = SEED) -> float:
	var track: Track = route.build_track()
	track.events = TrackEvents.new()
	var sim := RaceSim.new(track, route.traffic, seed_)
	var idx: int = sim.add_truck(0.0, Room.GRID_X[0])
	sim.trucks[idx].is_bot = true
	var bot := BotDriver.new(BOT_DIFFICULTY, BOT_SEED, Room.GRID_X[0], false, true)
	var limit: float = route.length_m() / 8.0 + 120.0
	while not sim.is_over() and sim.time < limit:
		sim.set_command(idx, bot.command_for(sim, idx, DT))
		sim.step()
		sim.drain_events()
	var t: float = sim.trucks[idx].finish_time
	return t if t > 0.0 else sim.time
