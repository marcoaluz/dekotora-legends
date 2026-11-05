class_name RaceGrade
extends RefCounted
## T-308 (B2): grade of a finished race, S / A / B / C shown as a big letter on a lacquered plate (T-309: letters
## only, no Japanese script in the UI).
## Pure (works on the result Dictionary of RaceRules.build_result), so the client, the server and the tests agree.
## It does NOT change money, Fame or anything of the simulation: it is only a goal to beat (numbers in
## docs/BALANCEAMENTO.md, "Nota da corrida").

const S: int = 0
const A: int = 1
const B: int = 2
const C: int = 3
const LETTER: Array[String] = ["S", "A", "B", "C"]
const MIN_SCORE: Array[int] = [90, 72, 52, 0]        # S >= 90, A >= 72, B >= 52, else C

# Points (max 100): win 40, spare time 20 (full at 25% of the deadline left), cargo 20, parts 10, overtakes 10.
const WIN_POINTS: float = 40.0
const TIME_POINTS: float = 20.0
const TIME_FULL_AT: float = 0.25
const NO_DEADLINE_TIME_POINTS: float = 15.0         # quick race (no deadline)
const CARGO_POINTS: float = 20.0
const PART_POINTS: float = 10.0
const BROKEN_COST: float = 5.0
const DENT_COST: float = 2.0
const OVERTAKE_POINTS: float = 2.0
const OVERTAKE_CAP: int = 5


## Score 0..100. A lost race (rival first or time out) scores only for what went well, but the grade is always C.
static func score(res: Dictionary) -> float:
	var won: bool = String(res.get("outcome", "win")) == "win"
	var s: float = WIN_POINTS if won else 0.0
	var deadline: float = float(res.get("deadline", 0.0))
	if deadline > 0.0:
		s += TIME_POINTS * clampf(float(res.get("time_left", 0.0)) / deadline / TIME_FULL_AT, 0.0, 1.0)
	else:
		s += NO_DEADLINE_TIME_POINTS
	s += CARGO_POINTS * clampf(1.0 - float(res.get("cargo_loss", 0.0)) / TruckSim.MAX_CARGO_LOSS, 0.0, 1.0)
	var broken: int = 0
	var dent: int = 0
	for p in res.get("parts", []) as Array:
		match String((p as Dictionary).get("state", "ok")):
			"broken":
				broken += 1
			"dent":
				dent += 1
	s += clampf(PART_POINTS - BROKEN_COST * broken - DENT_COST * dent, 0.0, PART_POINTS)
	s += OVERTAKE_POINTS * mini(int(res.get("overtakes", 0)), OVERTAKE_CAP)
	return s


## Grade index (S=0 .. C=3).
static func of(res: Dictionary) -> int:
	if String(res.get("outcome", "win")) != "win":
		return C
	var s: float = score(res)
	for g in MIN_SCORE.size():
		if s >= float(MIN_SCORE[g]):
			return g
	return C


static func letter(g: int) -> String:
	return LETTER[clampi(g, 0, 3)]
