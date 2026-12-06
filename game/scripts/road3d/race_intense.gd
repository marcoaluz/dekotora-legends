class_name RaceIntense
extends Node
## T-606 (switch corrida_intensa; docs/CORRIDA_E_CHEFES.md 5): weighty overtakes in the race scene.
##  - Offline the simulation classifies every overtake (RaceSim.pass_kinds = PassKinds): clean / tight / forced. Your
##    overtake shows its band (RaceHud banner) and counts in the combo by its kind (StyleCombo: tight +2, forced -2 and
##    a little cargo). Online the SERVER sets pass_kinds (T-621, its own corrida_intensa switch) and the kind comes in
##    the "overtake" event.
##  - IntenseHud: pressure arc on the mirror corner, slipstream sign by the speedometer.
##  - While the physics slipstream is on: FOV +2° (only the camera; off with fx_speed) and wind in the sound.
## Off = not attached (null): the race exactly as before.

const FOV_DRAFT: float = 2.0
const WIND_DB: float = 4.0
const BANDS: Array[String] = ["clean", "tight", "forced"]

var sim: RaceSim
var player: int = 0
var hud: RaceHud
var audio: Node
var widget: IntenseHud
var bands: Array[String] = []              # kinds shown so far (tests)
var _fov: float = 0.0
var _fx_speed: bool = true


static func attach(scene: Node, sim_: RaceSim, player_: int, hud_: RaceHud, online: bool) -> RaceIntense:
	if not EconomyFlags.is_on("corrida_intensa"):
		return null
	var r := RaceIntense.new()
	r.name = "RaceIntense"
	r.sim = sim_
	r.player = player_
	r.hud = hud_
	r._fx_speed = bool(Settings.get("fx_speed"))
	if not online:
		sim_.pass_kinds = PassKinds.new()
	r.widget = IntenseHud.new()
	r.widget.hud = hud_
	if hud_ != null:
		r.widget.size = hud_.size
		hud_.add_child(r.widget)
	scene.add_child(r)
	return r


func on_event(e: Dictionary) -> void:
	if String(e.get("type", "")) != "overtake" or int(e["truck"]) != player:
		return
	var kind: String = String(e.get("kind", ""))
	if kind in BANDS:
		bands.append(kind)
		if hud != null:
			hud.show_banner(Tr.t("race.pass." + kind), 1.4)


func update(dt: float) -> void:
	widget.step(sim, player, dt)
	if hud != null and widget.size != hud.size:
		widget.size = hud.size
	var d: float = sim.trucks[player].draft
	_fov = move_toward(_fov, FOV_DRAFT if d >= IntenseHud.DRAFT_ON and _fx_speed else 0.0, FOV_DRAFT * 4.0 * dt)
	if audio != null:
		audio.set("slip_wind_db", WIND_DB * clampf(d, 0.0, 1.0))


## Degrees to ADD to the camera FOV (slipstream).
func fov_offset() -> float:
	return _fov
