class_name PerfApply
extends RefCounted
## T-600 (PROMPT 31, Parte 2, item 2): THE single point that turns the workshop levels into numbers of a TruckSim, on top
## of the weight and the cargo that TruckConfig.apply already set. Called by TruckConfig.apply (descriptor key "perf"),
## i.e. the same on the client, the server, the prediction and the bots (P64). Deterministic: only data, no clock.
##   tires      -> grip_mult (curve limit, lane change authority, curve warning; the bot reads grip() too)
##   engine     -> EngineDef of the level (torque, redline) + its weight in the real mass (engine_kg)
##   turbo      -> TurboDef of the level (gain, lag, minimum rpm)
##   brakes     -> brake_mult and the engine brake (jake) from N2 on
##   suspension -> escape_add, slide_mult, lane_exp_mult ("forgives the error"; never a speed upgrade)
##   chassis    -> damage_mult (DamageModel.apply_impact)
## With levels the exhaust is look and sound only (P3, docs/PROGRESSAO.md): its old +2..3% torque is in the turbo level.
## `levels` = null (descriptor without "perf") = nothing changes: the old engine/turbo/exhaust/jake of the descriptor.


static func apply(t: TruckSim, levels: Variant) -> void:
	if not (levels is Dictionary):
		return
	var lv: Dictionary = PerfCatalog.full(levels)
	var en: PerfLevelDef = PerfCatalog.level_def("engine", int(lv["engine"]))
	var tu: PerfLevelDef = PerfCatalog.level_def("turbo", int(lv["turbo"]))
	var br: PerfLevelDef = PerfCatalog.level_def("brakes", int(lv["brakes"]))
	var ti: PerfLevelDef = PerfCatalog.level_def("tires", int(lv["tires"]))
	var su: PerfLevelDef = PerfCatalog.level_def("suspension", int(lv["suspension"]))
	var ch: PerfLevelDef = PerfCatalog.level_def("chassis", int(lv["chassis"]))
	var eng: EngineDef = _engine(en.engine_id if en != null else "")
	var tur: TurboDef = _turbo(tu.turbo_id if tu != null else "")
	t.engine.configure(eng, tur, null, br.jake if br != null else false)
	t.engine.exhaust_bonus = 0.0
	var kg: float = eng.weight_kg if eng != null else t.engine_kg
	t.mass += kg - t.engine_kg
	t.engine_kg = kg
	t.grip_mult = ti.grip_mult if ti != null else 1.0
	t.brake_mult = br.brake_mult if br != null else 1.0
	t.escape_add = su.escape_add if su != null else 0.0
	t.slide_mult = su.slide_mult if su != null else 1.0
	t.lane_exp_mult = su.lane_exp_mult if su != null else 1.0
	t.damage_mult = ch.damage_mult if ch != null else 1.0


static func _engine(id: String) -> EngineDef:
	var path: String = "res://data/engines/%s.tres" % id
	return load(path) as EngineDef if id != "" and ResourceLoader.exists(path) else null


static func _turbo(id: String) -> TurboDef:
	var path: String = "res://data/engines/%s.tres" % id
	return load(path) as TurboDef if id != "" and ResourceLoader.exists(path) else null
