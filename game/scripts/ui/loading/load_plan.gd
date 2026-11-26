class_name LoadPlan
extends RefCounted
## T-473: the rules of the loading screen, without nodes (tests): when it shows (only after SHOW_AFTER_S, so quick
## changes do not flash it), how long it stays (MIN_SHOWN_S once shown), how the bar is split between READING the
## scene in a thread and BUILDING it (the race reports its build through SceneFader.progress), which sentence it
## shows at each moment (i18n keys) and what goes in the background (the rival of the stage).

enum Kind { RACE, MENU, GARAGE, LOBBY, OTHER }
enum Phase { READ, BUILD, DONE }

const SHOW_AFTER_S: float = 0.3
const MIN_SHOWN_S: float = 0.6
const READY_HOLD_S: float = 0.15     # "Pronto" stays this long at least (only if the screen was shown)
const RACE_RIVAL_FROM: float = 0.69  # race build fraction where the trucks (the rival) start (race_scene_3d _built)

const READY_KEY := "loading.state.ready"
const ERROR_KEY := "loading.state.error"


static func kind_of(path: String) -> Kind:
	if path.ends_with("race/race3d.tscn"):
		return Kind.RACE
	if path.ends_with("menu/main_menu.tscn"):
		return Kind.MENU
	if path.ends_with("garage/garage.tscn"):
		return Kind.GARAGE
	if path.ends_with("lobby/lobby.tscn"):
		return Kind.LOBBY
	return Kind.OTHER


## Share of the bar for the threaded read; the rest is the build. Measured on the PC (T-473): race read ~0,2 s and
## build ~7 s; menu read ~2,7 s and build + 1st frame ~5-10 s; garage read ~2,4 s and build ~1 s.
static func read_share(kind: Kind) -> float:
	match kind:
		Kind.RACE:
			return 0.25
		Kind.MENU:
			return 0.35
		Kind.GARAGE:
			return 0.65
	return 0.9


## Shown progress from the read (0..1) and the build (0..1).
static func overall(kind: Kind, read_f: float, build_f: float) -> float:
	var s: float = read_share(kind)
	return clampf(s * clampf(read_f, 0.0, 1.0) + (1.0 - s) * clampf(build_f, 0.0, 1.0), 0.0, 1.0)


## The sentences of a kind, in order; the last two are always "ready" and "error".
static func states(kind: Kind, rival: bool) -> PackedStringArray:
	var out := PackedStringArray()
	match kind:
		Kind.RACE:
			out.append_array(["loading.state.track", "loading.state.scenery",
					"loading.state.rival" if rival else "loading.state.trucks"])
		Kind.MENU:
			out.append("loading.state.menu")
		Kind.GARAGE:
			out.append("loading.state.garage")
		Kind.LOBBY:
			out.append("loading.state.lobby")
		_:
			out.append("loading.state.generic")
	out.append(READY_KEY)
	out.append(ERROR_KEY)
	return out


## Index (in `states`) of the sentence for this moment.
static func state_at(kind: Kind, phase: Phase, build_f: float) -> int:
	var n: int = states(kind, false).size()
	if phase == Phase.DONE:
		return n - 2
	if kind != Kind.RACE or phase == Phase.READ:
		return 0
	return 1 if build_f < RACE_RIVAL_FROM else 2


static func should_show(elapsed_s: float) -> bool:
	return elapsed_s >= SHOW_AFTER_S


## Seconds the screen must still stay after being shown for `shown_s` (0 when it can go).
static func hold_left(shown_s: float) -> float:
	return maxf(MIN_SHOWN_S - shown_s, 0.0)


## What the screen shows for a change to `path`: {kind, portrait (path or ""), rival_name, rival (bool), paint,
## voice (T-461: the rival's voice id, warmed in the background)}.
## Only a campaign stage or a freight race offline has a rival; anything missing = "" (seigaiha background).
static func info_for(path: String, gs: Node, online: bool) -> Dictionary:
	var out: Dictionary = {"kind": kind_of(path), "portrait": "", "rival_name": "", "rival": false, "paint": Color(0, 0, 0, 0),
		"voice": ""}
	if out["kind"] != Kind.RACE or gs == null or online:
		return out
	var rv: RivalDef = null
	var pic: String = ""
	var route: RouteDef = gs.get("pending_route") as RouteDef
	var stage: CampaignStageDef = gs.get("pending_stage") as CampaignStageDef
	if stage != null and (route == null or String(stage.race_route_id()) == String(route.id)):
		rv = stage.rival()
		var sd: StageDef = stage.stage_def()
		if sd != null and sd.character_id != "":
			pic = CharacterRegistry.portrait_of(sd.character_id)
	elif route != null and not bool(gs.get("pending_quick")) and String(route.rival_id) != "":
		rv = RivalCatalog.find_or_stub(String(route.rival_id), "rota %s" % route.id)   # T-511
	if rv == null:
		return out
	if pic == "" and rv.figure != "":
		pic = RivalFigure.portrait_path(rv.figure)
	if pic == "" and rv.portrait != "":
		pic = rv.portrait
	out["portrait"] = pic if pic != "" and ResourceLoader.exists(pic) else ""
	out["rival_name"] = RivalDef.shown_name(rv)
	out["rival"] = true
	out["paint"] = rv.paint
	out["voice"] = rv.voice
	return out
