extends TestCase
## T-604 (PROMPT 32 Parte 2, item 8): bosses with personality and the truck on screen (switch chefes_personalidade).
## Fixed conditions: the stock player truck (TruckConfig.basic_descriptor, body "base", workshop off), Normal difficulty.
## Covers: every campaign boss has a profile with texts, behaviours for each level and a reward hook; the boss races with
## the MODEL of his level (Ren = Canter, 7 m, 3,5 t); his decorative parts weigh what the player's weigh (Level 2 is not
## heavier than Level 1); a part that falls off takes its real share; every boss truck gains in one attribute and loses
## in another; Level 2 changes the behaviour (not only the engine); Renji adapts the most; Daichi is the strongest.

const BOSSES: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]


func _player() -> Array:
	var pdesc: Dictionary = TruckConfig.basic_descriptor()
	pdesc["body"] = "base"
	var p := TruckSim.new()
	TruckConfig.apply(p, pdesc)
	return [p, pdesc]


func _boss(id: String, level: int, rain: bool = false) -> TruckSim:
	var pl: Array = _player()
	var lv: RivalLevelDef = RivalCatalog.level(id, level)
	var built: Dictionary = RivalTruck.build(lv)
	var t := TruckSim.new()
	var bot := BotDriver.new(2, 1, 0.0, true)
	RaceAISetup.boss_truck(t, bot, BossProfile.find(StringName(id)), level, built, pl[0], pl[1], 1, false, "f01", rain)
	return t


func test_every_boss_has_a_profile() -> void:
	var pt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/pt-BR.json"))
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	for id in BOSSES:
		var prof: BossProfile = BossProfile.find(StringName(id))
		check(prof != null, "%s tem BossProfile" % id)
		if prof == null:
			continue
		var rv: RivalDef = RivalCatalog.find(id)
		for n in range(1, rv.level_count() + 1):
			check(prof.behavior(n) != null and String(prof.behavior(n).id) != "", "%s N%d tem comportamento" % [id, n])
		for k in [prof.style_key, prof.hint_key, prof.signature_key, prof.weakness_key]:
			check(pt.has(k) and en.has(k), "texto %s em pt-BR e en" % k)
		var kit: String = String(prof.reward_hook.get("kit", ""))
		check(ResourceLoader.exists("res://data/shop/kits/%s.tres" % kit), "%s: gancho de recompensa aponta para um kit que existe (%s)" % [id, kit])


func test_boss_races_with_the_truck_on_screen() -> void:
	var ren: TruckSim = _boss("boss_drift", 1)
	var canter: BodyDef = BodyDef.find("canter")
	check_eq(ren.length, canter.length_m, "Ren corre com o Canter: 7 m na pista")
	check_eq(ren.base_mass, canter.base_mass_kg, "massa vazia do Canter")
	check_eq(ren.agility, canter.agility, "agilidade do Canter")
	check_eq(ren.engine.body_torque, canter.torque_mult, "motor menor do Canter")
	check(ren.mass < 7000.0, "leve de verdade (%.0f kg)" % ren.mass)
	var prof: BossProfile = BossProfile.find(&"boss_drift")
	check_eq(ren.engine.top_speed_mult, prof.top_speed_mult, "velocidade final do perfil")
	check_eq(ren.draft_range, prof.draft_range_m, "area frontal pequena: da pouco vacuo")


func test_parts_weigh_what_the_player_parts_weigh() -> void:
	var pl: Array = _player()
	var p: TruckSim = pl[0]
	var player_parts: float = p.mass - p.base_mass - p.cargo_kg - p.engine_kg
	for id in ["boss_kanto_02", "boss_geisha", "boss_punk"]:
		var n1: TruckSim = _boss(id, 1)
		var n2: TruckSim = _boss(id, 2)
		var sum1: float = 0.0
		for part in n1.loadout:
			sum1 += float(part["weight"])
		check_near(sum1, player_parts, 0.5, "%s N1: pecas pesam o que as do jogador pesam" % id)
		check_near(n2.mass, n1.mass, 1.0, "%s: o N2 nao fica mais pesado que o N1 (era +1,5 t)" % id)
	var t: TruckSim = _boss("boss_kanto_02", 2)
	var m0: float = t.mass
	var heaviest: Dictionary = t.loadout[0]
	for part in t.loadout:
		if float(part["weight"]) > float(heaviest["weight"]):
			heaviest = part
	DamageModel.apply_impact(t, String((heaviest["zones"] as Array)[0]), 99999.0)
	check(t.mass < m0 and t.mass > t.base_mass + t.cargo_kg, "peca que cai leva o peso dela (proporcional), sem ficar mais leve que o vazio")


func _attrs(t: TruckSim) -> Dictionary:
	return {"aceleracao": t.engine.max_torque * t.engine.body_torque / t.inertia_mass(), "curva": t.grip() * (1.0 + t.escape_add),
		"freio": t.brake_mult / t.mass, "agilidade": t.agility * t.lane_mass_factor(), "final": t.engine.top_speed_mult,
		"resistencia": 1.0 / t.damage_mult, "empurrao": t.mass, "vacuo_que_nega": 1.0 / t.draft_range}


func test_every_boss_truck_gains_and_loses() -> void:
	var base: Dictionary = _attrs(_player()[0])
	for id in BOSSES:
		var rv: RivalDef = RivalCatalog.find(id)
		for n in range(1, rv.level_count() + 1):
			var a: Dictionary = _attrs(_boss(id, n, id == "boss_punk"))
			var gains: Array[String] = []
			var losses: Array[String] = []
			for k in a:
				var r: float = float(a[k]) / float(base[k])
				if r > 1.005:
					gains.append(k)
				elif r < 0.995:
					losses.append(k)
			check(not gains.is_empty() and not losses.is_empty(), "%s N%d ganha em algo e perde em algo (ganha %s, perde %s)" % [id, n, gains, losses])


func test_level_two_changes_behaviour_not_only_engine() -> void:
	for id in ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha"]:
		var prof: BossProfile = BossProfile.find(StringName(id))
		var b1: RivalBehavior = prof.behavior(1)
		var b2: RivalBehavior = prof.behavior(2)
		var changed: bool = b1.both_sides != b2.both_sides or b1.defend_inside != b2.defend_inside \
				or absf(b1.error_pressure - b2.error_pressure) > 0.05 or absf(b1.punish_error_s - b2.punish_error_s) > 0.5 \
				or absf(b1.block_range_m - b2.block_range_m) > 2.0
		check(changed, "%s: o N2 muda o jeito de correr (lado duplo, linha de dentro, erra menos, pune mais ou bloqueia mais largo)" % id)
		check(b2.adapt_scale >= b1.adapt_scale, "%s: o N2 aprende pelo menos tanto quanto o N1" % id)


func test_difficulty_curve_in_data() -> void:
	var renji: RivalBehavior = BossProfile.find(&"boss_suit").behavior(1)
	for id in BOSSES:
		if id != "boss_suit":
			check(renji.adapt_scale >= BossProfile.find(StringName(id)).behavior(1).adapt_scale, "Renji adapta mais que %s" % id)
	var daichi: BossProfile = BossProfile.find(&"boss_oyabun")
	for id in BOSSES:
		var prof: BossProfile = BossProfile.find(StringName(id))
		var rv: RivalDef = RivalCatalog.find(id)
		check(daichi.power_add_for(1) >= prof.power_add_for(rv.level_count()), "Daichi tem o motor mais forte (vs %s)" % id)
		if rv.level_count() == 2:
			check(prof.power_add_for(2) > prof.power_add_for(1), "%s: N2 um pouco mais forte que o N1" % id)


func test_rain_only_hurts_reika_when_it_rains() -> void:
	var dry: TruckSim = _boss("boss_punk", 2, false)
	var wet: TruckSim = _boss("boss_punk", 2, true)
	check(wet.grip() < dry.grip(), "na chuva a Reika Nakamura perde aderencia (fraqueza em dados, fixa na corrida)")
	check_eq(_boss("boss_kanto_02", 1, true).grip(), _boss("boss_kanto_02", 1, false).grip(), "o Daigo nao muda com a chuva")
