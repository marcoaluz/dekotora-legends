extends RefCounted
## T-606 (PROMPT 32 Parte 2 item 13; docs/CORRIDA_E_CHEFES.md 7 "Cenas de trailer"): finds the MOMENTS of a real race for
## the showcase shots, from what the simulation already reported (never a fabricated crash or overtake). Fed by
## RaceCinema.on_events every tick of the race (cinema mode, debug builds only; scripts/cinema is not exported).
## Kinds ("find" of the shot):
##   rente     an overtake between the player and the rival with < 0.9 m of side clearance while side by side (PassKinds
##             "tight", the smallest clearance during the pass, not the one at the end)
##   encostao  a side contact between the two followed by an overtake between them within 15 s (the revanche)
##   batida    the boss (truck 1) hits traffic, an obstacle or the player hard (>= 3 m/s)
##   duelo     any overtake between the two, or both within 12 m of each other for 3 s (the shot picks a rainy stage)
##   tunel     the player enters a tunnel with the rival less than 40 m away
##   vacuo     T-608: the player in the rival's slipstream (vacuo_any: behind anyone, traffic too) (TruckSim.draft >= 0.25, the HUD icon, rival 0..35 m ahead) for 1.5 s
## Times are race seconds (sim.time). Every pass and contact between the two is also printed (SHOWCASE_PASS with the side
## clearance, SHOWCASE_CONTACT) so the showcase can pick the tightest pass when none is under 0.9 m.

const M_PER_X: float = StyleCombo.X_TO_M  # x units -> metres (one lane 0.5 = 3.6 m), like the combo and PassKinds
const TIGHT_M: float = 0.9
const REVENGE_S: float = 15.0
const DUEL_M: float = 12.0
const DUEL_S: float = 3.0
const DRAFT_MIN: float = IntenseHud.DRAFT_ON   # T-608 vacuo: the same 0.25 that lights the HUD icon
const DRAFT_GAP_M: float = 35.0
const DRAFT_S: float = 1.5

var kind: String = ""
var found: Array[float] = []
var _contact_t: float = -999.0
var _contact_victim: int = -1
var _tunnel_in: Dictionary = {}
var _kinds := PassKinds.new()              # smallest side clearance of each pass (the same rule as corrida_intensa)
var _close_t: float = 0.0
var _draft_t: float = 0.0                  # T-608: seconds in the rival's slipstream
var _draft_max: float = 0.0                # T-608: the strongest slipstream so far (SHOWCASE_DRAFT lines)
var lines: PackedStringArray = []          # every SHOWCASE_PASS / SHOWCASE_CONTACT line (RaceCinema writes them to "out")


func _init(kind_: String) -> void:
	kind = kind_


func feed(sim: RaceSim, evs: Array[Dictionary], route: RouteDef) -> void:
	if sim.trucks.size() < 2:
		return
	var p: TruckSim = sim.trucks[0]
	var r: TruckSim = sim.trucks[1]
	_kinds.observe(sim, evs)
	for e in evs:
		var ty: String = String(e.get("type", ""))
		if ty == "overtake" and _pair(int(e["truck"]), int(e["over"])):
			var k: Dictionary = e.duplicate()            # a copy: the race's own event is never touched
			_kinds.classify(sim, k)
			var clear_m: float = float(k["clear_m"]) if float(k["clear_m"]) >= 0.0 else (absf(p.x - r.x) - TruckSim.WIDTH_X) * M_PER_X
			_say("SHOWCASE_PASS t=%.1f por=%d folga=%.2f m" % [sim.time, int(e["truck"]), clear_m])
			if kind == "rente" and String(k["kind"]) == "tight":
				_add(sim.time)
			elif kind == "duelo":
				_add(sim.time)
			elif kind == "encostao" and _contact_victim >= 0 and sim.time - _contact_t <= REVENGE_S:
				_add(_contact_t)
				_contact_victim = -1
		elif ty == "truck" and _pair(int(e["a"]), int(e["b"])):
			var side: bool = String(e.get("zone_a", "")) in ["left", "right"] or String(e.get("zone_b", "")) in ["left", "right"]
			_say("SHOWCASE_CONTACT t=%.1f zonas=%s/%s forca=%.1f" % [sim.time, e.get("zone_a", ""), e.get("zone_b", ""), float(e.get("force", 0.0))])
			if side and float(e.get("force", 0.0)) >= 1.0:
				_contact_t = sim.time
				_contact_victim = 0 if r.mass >= p.mass else 1      # the lighter one is shoved
			if kind == "batida" and float(e.get("force", 0.0)) >= 3.0:
				_add(sim.time)
		elif ty == "traffic" and kind == "batida" and int(e.get("truck", -1)) == 1 and float(e.get("force", 0.0)) >= 3.0:
			_add(sim.time)
	if kind == "duelo":
		_close_t = _close_t + RaceSim.FIXED_DT if absf(p.z - r.z) < DUEL_M and p.finish_time < 0.0 else 0.0
		if absf(_close_t - DUEL_S) < RaceSim.FIXED_DT * 0.5:
			_add(sim.time - DUEL_S)
	if kind == "vacuo" or kind == "vacuo_any":
		if p.draft > _draft_max + 0.05:
			_draft_max = p.draft
			_say("SHOWCASE_DRAFT t=%.1f vacuo=%.2f v=%.1f m/s rival=%+.0f m" % [sim.time, p.draft, p.speed, r.z - p.z])
		var gap: float = r.z - p.z
		var behind_rival: bool = gap > 0.0 and gap < DRAFT_GAP_M
		var in_draft: bool = p.draft >= DRAFT_MIN and p.finish_time < 0.0 and (behind_rival or kind == "vacuo_any")
		_draft_t = _draft_t + RaceSim.FIXED_DT if in_draft else 0.0
		if absf(_draft_t - DRAFT_S) < RaceSim.FIXED_DT * 0.5:
			_add(sim.time - DRAFT_S)
	if kind == "tunel" and route != null:
		for i in route.tunnels.size():
			var tn: Vector2 = route.tunnels[i]
			var inside: bool = p.z >= tn.x and p.z <= tn.x + tn.y
			if inside and not _tunnel_in.has(i) and absf(r.z - p.z) < 40.0:
				_add(sim.time)
			if inside:
				_tunnel_in[i] = true


func _say(line: String) -> void:
	print(line)
	lines.append(line)


static func _pair(a: int, b: int) -> bool:
	return (a == 0 and b == 1) or (a == 1 and b == 0)


func _add(t: float) -> void:
	if found.is_empty() or t - found[found.size() - 1] > 5.0:
		found.append(t)
