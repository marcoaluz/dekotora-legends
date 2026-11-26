class_name MenuBgTruckStop
extends MenuBackdrop
## T-300: the living scene behind the main menu (default "a"): a truck-stop yard at night in fine rain. The player's
## REAL truck (parts, paint, decals) idles in its bay: the body shivers a little, hazard lights blink, the exhaust
## puffs, the engine murmurs; puddles reflect the neon, steam rises, moths circle the lamps, cars run on the
## expressway and a train passes now and then. Each menu banner has a place here (`spot_frame`): Campaign = the map on
## the terrace table, Freight = the freight counter, Garage = the workshop (T-329 garage; doors roll up), Multiplayer = the yard
## with two parked rivals, Shop = the shop building (T-494, MenuStopShop: its glass doors slide open), plus the truck
## itself for Quick race / Settings / Diary. Pieces: MenuStopBuild (static
## props), MenuStopGround (wet ground), MenuStopLife (moving things). Quality: Settings.quality (phone = Media).

const HEADLIGHT_S: float = 6.0          # headlights stay on after the horn
const DOOR_OPEN_S: float = 1.1
const IDLE_RPM: float = 0.05
const YARD_RIVALS: Array[String] = ["boss_kanto_02", "rival_coast"]

var q: int = 1
var tod: TimeOfDay
var ground := MenuStopGround.new()
var life: MenuStopLife
var door: Node3D
var door_open: float = 0.0              # 0 closed .. 1 open (tests read it)
var yard: Array[TruckNode] = []
var engine: EngineAudio
var _door_goal: float = 0.0
var _inside: OmniLight3D
var _head_t: float = 0.0
var _head_light: int = -1
var _signs: Dictionary = {}
var _heads: Array[Vector3] = []
## T-323: detailed freight booth (with the clerk) and shop front behind the map table; empty with --no-t323.
var booth: Dictionary = {}
var shop: Dictionary = {}
var clerk: FreightClerk
## T-368: the mechanic (Oyassan) at the map table of the Campaign; empty with --no-mechanic or without the model.
var mechanic: MechanicActor
const MECHANIC_CYCLE: Array = [["map", 9.0], ["eat", 8.0], ["map", 9.0], ["idle", 3.0]]
const MECHANIC_STAND_DX: float = 0.66      # how far west of the table centre he stands (m)
var _tube_light: OmniLight3D
var _flicker_t: float = 6.0
## T-329: the big building in the background and the new garage (empty with --no-t329 / --no-t323).
var bldg: Dictionary = {}
var garage: Dictionary = {}
## T-392: props of the Campaign "office" (wall clock with the real time, our Japan map on the glass, mug...); null without.
var office: PropDecor
## T-494: the SHOP building (MenuStopShop: sliding doors, LOJA sign, turning gem); empty with --no-t494.
var loja: Dictionary = {}


func _build_scene() -> void:
	q = int(get_node("/root/Settings").quality)
	tod = UltraLook.tune_tod(TimeOfDay.by_id(&"night"), q, true)
	WorldEnv.create(self, false, tod)
	ground.build(self, 260.0, UltraLook.active(q), q >= 1)
	MenuStopBuild.markings(self)
	var t323: bool = MenuStopT323.enabled()
	_signs = MenuStopBuild.store(self, t323)
	var mats: Dictionary = MenuStopT323.materials(q) if t323 else {}
	if t323:
		booth = MenuStopT323.booth(self, q, mats)
		shop = MenuStopT323.store_front(self, q, mats)
		office = PropDecor.make(shop["node"], "office", q)
		clerk = booth["clerk"]
		_tube_light = (booth["lights"] as Array)[0]
		_spawn_mechanic()
	else:
		MenuStopBuild.freight_office(self)
	if MenuStopT329.enabled():
		var m9: Dictionary = MenuStopT329.materials(q, mats)
		bldg = MenuStopT329.building(self, q, m9)
		garage = MenuStopT329.garage(self, q, m9)
		_inside = garage["inside"]
		for p in garage["lamps"]:
			ground.add_light(p, MenuStopBuild.WARM, 0.9, 1.4)
	else:
		var ws: Dictionary = MenuStopBuild.workshop(self)
		door = ws["door"]
		_inside = ws["inside"]
		ground.add_light(Vector3(MenuStopBuild.WORKSHOP_X - 0.25, 6.4, MenuStopBuild.DOOR_Z), MenuStopBuild.NEON_CYAN, 0.9, 2.5)
	if MenuStopShop.enabled():
		loja = MenuStopShop.build(self, q)
	var tower: Label3D = MenuStopBuild.tower(self)
	var posts: Array[Vector3] = [Vector3(6.2, 0, -2.0), Vector3(-6.2, 0, 5.0), Vector3(6.2, 0, -24.0), Vector3(-7.0, 0, -22.0)]
	var heads: Array[Vector3] = MenuStopBuild.lamps(self, posts, 2 if q <= 1 else 3)
	_heads = heads
	var mast: Vector3 = MenuStopBuild.yard_mast(self, q >= 2)
	var ex: Dictionary = MenuStopBuild.expressway(self, MenuStopLife.cars_count(q))
	var train: Node3D = MenuStopBuild.railway(self) if q >= 1 else null
	var beacons: Array[MeshInstance3D] = MenuStopBuild.skyline(self)
	# lights reflected in the puddles (fake below Ultra)
	ground.add_light(Vector3(MenuStopBuild.STORE_X + 0.45, 5.2, -1.0), MenuStopBuild.NEON_PINK, 1.3, 2.2)
	ground.add_light(Vector3(MenuStopBuild.STORE_X + 0.45, 5.2, -9.0), MenuStopBuild.NEON_CYAN, 1.0, 1.4)
	ground.add_light(Vector3(-14.5, 9.6, 12.5), MenuStopBuild.NEON_GOLD, 1.2, 1.6)
	ground.add_light(Vector3(-8.5, 3.0, MenuStopBuild.OFFICE_Z), MenuStopBuild.NEON_GOLD, 0.8, 1.5)
	ground.add_light(mast, Color(0.85, 0.9, 1.0), 0.9, 1.2)
	for h in heads:
		ground.add_light(h, MenuStopBuild.SODIUM, 1.1, 1.0)
	_head_light = ground.add_light(Vector3(0, 1.0, -12.5), Color(1.0, 0.96, 0.88), 0.0, 3.0)
	life = MenuStopLife.new()
	add_child(life)
	life.set_cars(ex["cars"])
	life.set_train(train)
	life.set_beacons(beacons)
	life.add_flicker(_signs["drivein"], [Vector2(4.0, 4.06), Vector2(4.12, 4.2), Vector2(4.3, 4.34)], 7.3)
	life.add_flicker(_signs["open_sign"], [Vector2(1.0, 1.5)], 2.0)
	life.add_flicker(tower, [Vector2(9.1, 9.16)], 11.0)
	_spawn_yard()


func _ready() -> void:
	super._ready()
	life.setup(q, cam, tod)
	life.add_insects(_heads, tod)
	if clerk != null:
		clerk.watch = cam
	if mechanic != null:
		mechanic.watch = cam
		mechanic.start_cycle(MECHANIC_CYCLE)
	_after_truck()
	for a in OS.get_cmdline_user_args():
		if a == "--menu-train":                  # screenshots: the train passes now
			life.send_train()


func hero_frame() -> Dictionary:
	return {"target": Vector3(-0.6, 1.9, -6.0), "dist": 19.5, "az": 38.0, "el": 6.5, "shift": 0.13}


## Where the camera goes for each banner (absolute places use len_k = 0).
func spot_frame(id: String) -> Dictionary:
	match id:
		"campaign":
			return {"target": Vector3(MenuStopBuild.STORE_X + 2.3, 1.1, -6.5), "dist": 4.5, "az": 68.0, "el": 30.0, "shift": 0.13, "len_k": 0.0}
		"freight":
			if not booth.is_empty():                 # T-323: closer, the clerk in the window reads
				return {"target": MenuStopT323.booth_point(Vector3(-0.3, 1.75, 0.4)), "dist": 8.6, "az": 15.0, "el": 5.0, "shift": 0.17, "len_k": 0.0}
			return {"target": Vector3(-6.4, 2.0, MenuStopBuild.OFFICE_Z), "dist": 12.5, "az": 18.0, "el": 8.0, "shift": 0.18, "len_k": 0.0}
		"garage":
			if not garage.is_empty():                # T-329: the whole front of the new garage, both doors
				return {"target": MenuStopT329.garage_point(Vector3(-2.4, 2.9, -8.0)), "dist": 21.0, "az": -103.0, "el": 5.0, "shift": 0.16, "len_k": 0.0}
			return {"target": Vector3(MenuStopBuild.WORKSHOP_X + 2.0, 3.4, MenuStopBuild.DOOR_Z), "dist": 17.0, "az": -100.0, "el": 6.0, "shift": 0.17, "len_k": 0.0}
		"multiplayer":
			return {"target": Vector3(10.5, 2.2, 10.0), "dist": 18.5, "az": -12.0, "el": 8.0, "shift": 0.16, "len_k": 0.0}
		"quick":
			return {"target": Vector3(0.0, 1.5, -10.5), "dist": 9.5, "az": 18.0, "el": 3.0, "shift": 0.2}
		"settings":
			return {"target": Vector3(0.4, 2.2, -10.0), "dist": 10.0, "az": 58.0, "el": 6.0, "shift": 0.17}
		"diary":
			return {"target": Vector3(0.9, 2.4, -10.4), "dist": 6.8, "az": 52.0, "el": 11.0, "shift": 0.12}
		"quit":
			return {"target": Vector3(0.0, 2.0, -2.0), "dist": 34.0, "az": 48.0, "el": 20.0, "shift": 0.1, "len_k": 0.0}
		"shop":                                          # T-494: the shop front, sign and sliding doors
			return MenuStopShop.spot_frame() if not loja.is_empty() else {}
	return {}


func _spot_changed(id: String) -> void:
	_door_goal = 1.0 if id == "garage" else 0.0
	if not loja.is_empty():
		loja["goal"] = 1.0 if id == "shop" else 0.0
	if mechanic != null:                             # T-368: he looks up from the map, waves, and goes back to it
		if id == "campaign":
			mechanic.interrupt("wave", 2.8)
		else:
			mechanic.look_at_watch(false)
	if clerk != null:                                # T-323: he looks at the camera and waves when it comes to him
		if id == "freight":
			clerk.greet()
		else:
			clerk.dismiss()
	if id == "quick":
		_light_up(3.0)


## T-368: Oyassan stands on the shop side of the map table (west), facing the Campaign camera (east), leaning over the map.
func _spawn_mechanic() -> void:
	if not MechanicActor.available() or OS.get_cmdline_user_args().has("--no-mechanic") or shop.is_empty():
		return
	var t: Array = MenuStopT323.layout().get("table", [2.6, 0.79, -4.5]) as Array
	mechanic = MechanicActor.new()
	mechanic.position = (shop["node"] as Node3D).position + Vector3(float(t[0]) - MECHANIC_STAND_DX, MenuStopTerrace.DECK_SIZE.y, float(t[2]))
	mechanic.rotation_degrees.y = 90.0                # the model faces +Z; the camera is east (+X)
	add_child(mechanic)


func spawn_truck() -> void:
	super.spawn_truck()
	truck.set_headlights(false)                  # parked: marker lights on, headlights only after the horn
	if life != null and life.cam != null:       # after setup (the first truck is dressed in _ready)
		_after_truck()


## Exhaust and idle engine of the (new) player truck.
func _after_truck() -> void:
	var stack: Vector3 = _stack_top()
	life.add_exhaust(truck, stack if stack != Vector3.INF else Vector3(1.05, 0.42, -8.4), stack != Vector3.INF)
	if engine != null:
		engine.queue_free()
	var gs: Node = get_node("/root/GameState")
	var desc: Dictionary = {"engine": String(gs.profile.get("engine", "eng_i6_std")), "turbo": String(gs.profile.get("turbo", "turbo_none")),
			"exhaust": String(gs.profile.get("exhaust", "exh_std")), "parts": [{"id": gs.installed_id(ExhaustSound.OUTLET_SLOT)}],   # T-347
			"body": String(gs.profile.get("body", "")), "engine_sound": EngineSoundShop.playing(gs.profile, gs.dev_unlock())}   # T-506
	var spec: Dictionary = EngineSounds.from_descriptor(desc, EngineSounds.player_legacy())
	spec["gain_db"] = float(spec.get("gain_db", 0.0)) - 15.0
	engine = EngineAudio.new()
	engine.name = "IdleEngine"
	if q <= 1 and EngineSoundMode.current() in ["synth", "mix"]:   # T-418: "el" (default) is loops too: it stays
		engine.mode_override = "loops"         # phone: no CPU synth in the menu
	add_child(engine)
	engine.setup_spec(spec, false)


## Top of the installed exhaust stacks in truck coordinates (INF = none: the stock pipe under the chassis).
func _stack_top() -> Vector3:
	var gs: Node = get_node("/root/GameState")
	for d in gs.installed_part_defs():
		if String(d.slot) != "exhaust_stacks":
			continue
		var best := Vector3.INF
		for n in truck._acc_nodes.get(String(d.id), []):
			for mi in (n as Node).find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi
				var bb: AABB = m.global_transform * m.get_aabb()
				var top: Vector3 = truck.to_local(bb.get_center() + Vector3(0, bb.size.y * 0.5, 0))
				if best == Vector3.INF or top.y > best.y:
					best = top
		return best
	return Vector3.INF


## Two parked rivals in the yard (Multiplayer spot), with their own parts and paint. Fewer on the phone.
func _spawn_yard() -> void:
	var n: int = 0 if q <= 0 else (1 if q == 1 else 2)
	var gs: Node = get_node("/root/GameState")
	for i in n:
		var r: RivalDef = RivalCatalog.find_or_stub(String(YARD_RIVALS[i]), "patio do menu (YARD_RIVALS)")   # T-511: never null
		var t := TruckNode.new()
		t.body_kind = r.body if r.body != "" else "base"
		t.cab_kind = BodyDef.default_cab(t.body_kind, CabCatalog.DEFAULT)
		t.chrome_mode = "night"
		t.position = Vector3(11.4 + i * 5.9, 0.0, 18.0)
		add_child(t)
		var defs: Array[PartDef] = []
		for pid in PartRules.fitting_ids(Array(r.part_ids), t.body_kind, t.cab_kind):
			var d: PartDef = gs.part(pid)
			if d != null:
				defs.append(d)
		t.apply_loadout(defs)
		t.set_paint_color(r.paint)
		t.set_lights_on(true)
		t.set_headlights(false)
		t.set_light_pattern(LightPatterns.IDS[(i + 2) % LightPatterns.IDS.size()])
		yard.append(t)


## T-392: the route map on the shop glass is clickable (opens the Campaign).
func map_hit(screen_pos: Vector2) -> bool:
	return office != null and office.map_hit(cam, screen_pos)


## T-494: the front of the shop building is clickable (opens the shop door).
func shop_hit(screen_pos: Vector2) -> bool:
	return MenuStopShop.hit(loja, cam, screen_pos)


## T-323: a screen opened over the scene ("market" = the freight market: the clerk bows).
func on_screen(id: String) -> void:
	if id == "market" and clerk != null:
		clerk.bow()


## Horn: the player's horn plays, the headlights light up (and their glint in the puddles) for a few seconds.
func honk() -> void:
	super.honk()
	_light_up(HEADLIGHT_S)


func _light_up(s: float) -> void:
	_head_t = maxf(_head_t, s)
	if truck != null:
		truck.set_headlights(true)


func headlights_on() -> bool:
	return _head_t > 0.0


func _animate(delta: float) -> void:
	if truck != null:
		# idle: the body shivers with the engine (two frequencies), the hazard lights blink
		var shiver: float = sin(_t * 2.0 * PI * 11.0) * 0.6 + sin(_t * 2.0 * PI * 17.3) * 0.4
		var length: float = 11.5 + truck.front_delta()
		truck.set_body_motion(shiver * 0.0012, sin(_t * 2.0 * PI * 0.7) * 0.0006, shiver * 0.0035, length)
		truck.set_signal(2)
	for t in yard:
		t.set_signal(0)
	if engine != null:
		engine.update(delta, IDLE_RPM, 0.0, 0.0)
	if _head_t > 0.0:
		_head_t -= delta
		if _head_t <= 0.0 and truck != null:
			truck.set_headlights(false)
	ground.set_light(_head_light, 1.6 if _head_t > 0.0 else 0.0)
	_animate_t323(delta)
	if not loja.is_empty():
		MenuStopShop.animate(loja, delta, _t)
	door_open = move_toward(door_open, _door_goal, delta / DOOR_OPEN_S)
	var k: float = door_open * door_open * (3.0 - 2.0 * door_open)
	if not garage.is_empty():
		MenuStopT329.roll(garage, k)
	else:
		door.position.y = k * (MenuStopBuild.DOOR_H - 0.3)
		door.scale.y = 1.0 - k * 0.9
	_inside.light_energy = (0.15 + 1.6 * k) * float(_inside.get_meta("gain", 1.0))


## T-323: the old fluorescent tube of the booth flickers now and then; the pendant lamp over the map table swings.
func _animate_t323(delta: float) -> void:
	if not booth.is_empty():
		_flicker_t -= delta
		var k: float = 1.0
		if _flicker_t < 0.45:
			k = 0.25 if fmod(_t * 23.0, 1.0) < 0.45 else 1.0
			if _flicker_t < 0.0:
				_flicker_t = 7.0 + fmod(_t * 3.7, 5.0)
		(booth["tube"] as StandardMaterial3D).albedo_color = Color(MenuStopT323.GLOW, MenuStopT323.GLOW, MenuStopT323.GLOW) * k
		if _tube_light != null:
			_tube_light.light_energy = MenuStopT323.INSIDE_E * (0.35 + 0.65 * k)
	if not shop.is_empty():
		var p: Node3D = shop["pendant"]
		p.rotation_degrees = Vector3(sin(_t * 0.63 + 1.0) * 1.2, 0.0, sin(_t * 0.9) * 1.8)


## T-323 (tests/prints): the tube light state, 0..1.
func tube_level() -> float:
	return (booth["tube"] as StandardMaterial3D).albedo_color.r / MenuStopT323.GLOW if not booth.is_empty() else 0.0
