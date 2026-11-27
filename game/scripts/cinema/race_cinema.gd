extends RefCounted
## T-515: CINEMA MODE of the race (video recording). Loaded only by CinemaHook (debug builds, `-- --cinema=ABS.json`).
## - prepare(gs): the truck of the shot ("truck": "boss_geisha:2" = that rival level as the player's truck) in a throwaway
##   profile (user://cinema_profile.json: the real profile is never touched) and the Campaign stage ("stage": "f01").
## - command(): the player is driven by the REFERENCE bot of the track calibration (BotDriver normal, fixed seed) plus the
##   scripted events of the shot (horn, Passing/high beam, lane changes, crash, brake), so every run is the same.
## - camera(): the camera of the shot at each moment (CinemaCams); "chase"/"cockpit" leave the game's own camera.
## - tick(): start/end marks in the console (CINEMA_MARK, the recorder cuts the movie there) and quits at the end.
## Presentation only: the simulation is the normal one (same rules), it just receives the bot's commands.

const CinemaCams := preload("res://scripts/cinema/cinema_cams.gd")

var shot: CinemaShot
var race: Node
var cams: RefCounted
var bot: BotDriver
var _fired: Dictionary = {}                # instant events already done (index in shot.events)
var _mark_frame: int = -1
var _t: float = 0.0                        # seconds since the start mark
var _rt: float = 0.0                       # race seconds (0 = green light; negative before)
var _going: bool = false
var _ended: bool = false
var _quit_in: int = -1
var _crash_until: float = -1.0


func setup(owner: Node, path: String) -> bool:
	race = owner
	shot = CinemaShot.load_file(path)
	if shot == null:
		return false
	cams = CinemaCams.new(self)
	print("CINEMA shot=%s cena=%s duracao=%.1f s pre=%.1f s inicio=%s" % [shot.name, shot.scene, shot.duration_s, shot.pre_s, shot.start])
	return true


## Before the race reads the profile and the stage (top of RaceScene3D._ready).
func prepare(gs: Node) -> void:
	CinemaProfile.apply(gs, shot)
	var stage: String = String(shot.get_value("stage", ""))
	if stage != "":
		var cs: CampaignStageDef = CampaignDef.main().stage(stage)
		if cs != null:
			gs.set("pending_stage", cs)
			gs.set("pending_contract", {})
			print("CINEMA etapa=%s rota=%s" % [stage, cs.race_route_id()])
	if bool(shot.get_value("quick", false)):       # corrida rapida: 1 + 3 bots (4 caminhoes na pista)
		gs.set("pending_quick", true)


func _sim() -> RaceSim:
	return race.get("sim") as RaceSim


func _player() -> int:
	return int(race.get("player"))


## Every frame, first thing of RaceScene3D._process (also during the intro and the countdown).
func tick(dt: float) -> void:
	if _ended:
		_quit_in -= 1
		if _quit_in <= 0:
			print("CINEMA_FRAMES process=%d" % Engine.get_process_frames())
			race.get_tree().quit()
			_quit_in = 1 << 30
		return
	var countdown: float = float(race.get("_countdown"))
	var intro: Node = race.get("_intro") as Node
	var intro_on: bool = intro != null and bool(intro.call("running"))
	if intro_on and not bool(shot.get_value("skip_hint", false)):
		var band: Object = intro.get("band")
		if band != null:
			band.set("skip_hint", false)          # sem o "Toque para pular" no video
	if not _going and countdown <= 0.0 and not intro_on:
		_going = true
		_rt = 0.0
		if shot.start == "go":
			_mark(shot.pre_s)
	elif _going:
		_rt += dt
	else:
		_rt = -countdown
	if _mark_frame < 0 and shot.start == "open":
		_mark(0.0)
	if _mark_frame >= 0:
		_t += dt
		if _t >= shot.duration_s:
			_ended = true
			_quit_in = 3
			print("CINEMA_MARK end=%d" % Engine.get_process_frames())


func _mark(pre: float) -> void:
	_mark_frame = Engine.get_process_frames()
	print("CINEMA_MARK start=%d pre=%.3f" % [_mark_frame, pre])


func race_time() -> float:
	return _rt


## The player's command this frame (the race calls it instead of reading the input).
func command(dt: float) -> Commands:
	var sim: RaceSim = _sim()
	var me: int = _player()
	if bot == null:
		bot = BotDriver.new(ReferenceBot.BOT_DIFFICULTY, shot.seed, sim.trucks[me].x, false, true)
	var cmd: Commands = bot.command_for(sim, me, dt)
	for i in shot.events.size():
		var e: Dictionary = shot.events[i]
		var at: float = float(e.get("at", 0.0))
		if _rt < at:
			continue
		var dur: float = float(e.get("dur", 0.0))
		var live: bool = _rt <= at + dur
		var kind: String = String(e.get("do", ""))
		if not _fired.has(i):
			_fired[i] = true
			_once(kind, e, sim, me)
		if not live:
			continue
		match kind:
			"horn":
				cmd.horn = true
			"passing", "high_beam":
				cmd.passing = true
			"brake":
				cmd.throttle = 0.0
				cmd.brake = float(e.get("force", 1.0))
			"full":
				cmd.steer = 0.0
				cmd.throttle = 1.0
				cmd.brake = 0.0
			"lift":
				cmd.throttle = float(e.get("throttle", 0.4))
	if _rt <= _crash_until:                    # crash window: straight ahead, foot down (the bot would dodge the car)
		cmd.steer = 0.0
		cmd.throttle = 1.0
		cmd.brake = 0.0
	return cmd


func _once(kind: String, e: Dictionary, sim: RaceSim, me: int) -> void:
	var t: TruckSim = sim.trucks[me]
	match kind:
		"lane":
			var to: String = String(e.get("to", "left"))
			var lane: int = t.lane
			if to == "left":
				lane = t.lane - 1
			elif to == "right":
				lane = t.lane + 1
			else:
				lane = Lanes.FIRST + int(to) - 1
			lane = clampi(lane, Lanes.FIRST, Lanes.LAST)
			bot.preferred_lane = lane
			bot.target_lane = lane
			print("CINEMA t=%.2f faixa -> %d" % [_rt, lane])
		"crash":
			_spawn_crash(sim, t, float(e.get("ahead_m", 55.0)), float(e.get("car_speed", 6.0)))
			_crash_until = _rt + float(e.get("dur", 4.0))
		"rival_ahead":                         # puts the rival in front (draft / overtake shots)
			if sim.trucks.size() > 1:
				var r: TruckSim = sim.trucks[1 if me == 0 else 0]
				r.z = t.z + float(e.get("gap_m", 22.0))
				r.lane = clampi(t.lane + int(e.get("lane_off", 0)), Lanes.FIRST, Lanes.LAST)
				r.x = Lanes.X[r.lane]
				r.speed = t.speed * float(e.get("speed_k", 0.92))


## A slow traffic car in the player's lane, `ahead_m` in front of the cab (like --demo=crash, T-141).
func _spawn_crash(sim: RaceSim, t: TruckSim, ahead_m: float, v: float) -> void:
	if sim.traffic == null or sim.traffic.cars.is_empty():
		return
	var lane_t: int = clampi(t.lane - 1, 0, 2)
	var best: TrafficSim.Car = null
	for c in sim.traffic.cars:                 # the car farthest behind the truck (out of sight) is moved
		if c.wrecked:
			continue
		if best == null or c.z < best.z:
			best = c
	if best == null:
		return
	best.z = t.z + t.length + ahead_m
	best.lane = lane_t
	best.x = TrafficSim.LANES[lane_t]
	best.cruise = v
	best.speed = v
	best.timer = 999.0
	print("CINEMA t=%.2f batida armada: carro %.0f m a frente na faixa %d" % [_rt, ahead_m, lane_t])


## Camera of this frame. true = the cinema placed the camera (the race skips its own).
func camera(dt: float, cam: Camera3D) -> bool:
	return bool(cams.call("apply", dt, cam))
