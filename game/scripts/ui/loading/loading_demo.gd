class_name LoadingDemo
extends RefCounted
## T-473 (debug / screenshots): the loading screen opened by itself, with no real load behind it.
## `godot --path game res://scenes/ui/TelaCarregamento.tscn -- [flags] [--shot=ABS.png --shot-delay=S]`
##   --loading-demo=0.42      progress shown (0..1); `anim` = runs 0 -> 100 % in 6 s and starts again
##   --loading-stage=f05      campaign stage of the background rival (id or number 1..N); `none` = no rival (seigaiha)
##   --loading-kind=race      race | menu | garage | lobby (sentences of that change)
##   --loading-state=N        sentence index (default: the one LoadPlan picks for the progress)
##   --loading-tip=N          seconds of the tip reel (which tip is on screen); --loading-seed=N fixes the order
## Also works with the usual --lang=en, --reduce-ui-fx, --resolution 1200x540.


static func run(screen: LoadingScreen) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var f_txt: String = _arg(args, "--loading-demo=", "0.42")
	var kind_txt: String = _arg(args, "--loading-kind=", "race")
	var kinds: Dictionary = {"race": LoadPlan.Kind.RACE, "menu": LoadPlan.Kind.MENU, "garage": LoadPlan.Kind.GARAGE, "lobby": LoadPlan.Kind.LOBBY}
	var kind: int = int(kinds.get(kind_txt, LoadPlan.Kind.OTHER))
	var info: Dictionary = {"kind": kind, "portrait": "", "rival_name": "", "rival": false, "paint": Color(0, 0, 0, 0)}
	var stage_txt: String = _arg(args, "--loading-stage=", "1")
	var gs: Node = screen.get_tree().root.get_node_or_null("GameState")
	if kind == LoadPlan.Kind.RACE and stage_txt != "none" and gs != null:
		var stage: CampaignStageDef = _stage(gs, stage_txt)
		if stage != null:
			gs.set("pending_stage", stage)
			gs.set("pending_route", stage.route())
			info = LoadPlan.info_for("res://scenes/race/race3d.tscn", gs, false)
			gs.set("pending_stage", null)
	screen.setup(info, int(_arg(args, "--loading-seed=", "7")))
	if String(info["portrait"]) != "":
		screen.set_portrait(load(String(info["portrait"])) as Texture2D)
	screen.reveal(true)
	var tip_t: float = float(_arg(args, "--loading-tip=", "1.6"))
	screen._shown_ms = Time.get_ticks_msec() - int(tip_t * 1000.0)
	if f_txt == "anim":
		var tw: Tween = screen.create_tween().set_loops()
		tw.tween_method(func(v: float) -> void: _show(screen, kind, v, args), 0.0, 1.0, 6.0)
		tw.tween_interval(1.0)
	else:
		_show(screen, kind, float(f_txt), args)
		if "--loading-freeze" in args:                     # screenshots: the tip and the light stay at --loading-tip
			screen.set_process(false)
	print("LOAD_T473 demo kind=%s rival=%s portrait=%s" % [kind_txt, info["rival_name"], info["portrait"]])
	DebugShot.arm(screen, 1.0)


static func _show(screen: LoadingScreen, kind: int, f: float, args: PackedStringArray) -> void:
	var st_txt: String = _arg(args, "--loading-state=", "")
	var phase: int = LoadPlan.Phase.DONE if f >= 1.0 else (LoadPlan.Phase.READ if f < LoadPlan.read_share(kind as LoadPlan.Kind) * 0.99 or kind != LoadPlan.Kind.RACE else LoadPlan.Phase.BUILD)
	var build_f: float = (f - LoadPlan.read_share(kind as LoadPlan.Kind)) / (1.0 - LoadPlan.read_share(kind as LoadPlan.Kind))
	var idx: int = int(st_txt) if st_txt != "" else LoadPlan.state_at(kind as LoadPlan.Kind, phase as LoadPlan.Phase, build_f)
	screen.show_state(idx, f)


static func _stage(gs: Node, txt: String) -> CampaignStageDef:
	var stages: Array = gs.call("campaign").call("all_stages")
	for s in stages:
		if String((s as CampaignStageDef).id) == txt or String((s as CampaignStageDef).id).ends_with("_" + txt):
			return s as CampaignStageDef
	var n: int = int(txt)
	return stages[n - 1] as CampaignStageDef if n >= 1 and n <= stages.size() else null


static func _arg(args: PackedStringArray, prefix: String, fallback: String) -> String:
	for a in args:
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return fallback
