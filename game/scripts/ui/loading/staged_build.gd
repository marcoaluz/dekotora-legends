class_name StagedBuild
extends RefCounted
## T-462: a heavy scene build split in named steps (the race, the menu, the garage). The SAME steps run either all at
## once (`run_all`: tests, headless, online race, no loading screen = the old behaviour) or a few per frame
## (`run_frame`: the loading screen keeps animating between them and shows the real progress).
## Pure logic (no nodes): each step is a Callable; `fraction` is the progress reported at the END of the step
## (0..1, never goes back). `on_step` is called after each step with (name, fraction) (LoadClock mark + progress).

var names: PackedStringArray = []
var _fns: Array[Callable] = []
var _fracs: PackedFloat32Array = []
var next: int = 0                       # index of the next step to run
var budget_ms: float = 40.0             # run_frame: keeps running steps while the frame is under this
var on_step: Callable = Callable()      # func(name: String, fraction: float) -> void
var step_ms: PackedFloat32Array = []    # measured time of each step (ms), filled as they run


## Debug flags that keep the build in steps (measuring). Any OTHER flag after `--` (captures, demos, --start=, --paused...)
## = the old synchronous build, so every capture/debug path stays exactly as it was.
const STAGED_OK_FLAGS: Array[String] = ["--goto=", "--route=", "--quality=", "--life=", "--no-rain", "--autoplay",
	"--fps-log", "--no-warmup", "--opt=", "--climate=", "--time=", "--lang=", "--staged-build", "--loading-shot=",
	"--voice-log", "--no-build-threads", "--sync-build", "--flow=", "--menu-wait=", "--intro-wait=", "--no-prefetch", "--hold="]


## T-462: build in steps under the loading screen? Only with a SceneFader running (a real scene change with the
## loading screen), offline (online the network messages must not arrive into a half-built race), with a window
## and no debug flag outside STAGED_OK_FLAGS. `--sync-build` forces the old way; `--staged-build` asks for steps.
static func wanted(tree: SceneTree, online: bool, args: PackedStringArray) -> bool:
	if "--sync-build" in args or online or DisplayServer.get_name() == "headless":
		return false
	if tree == null or not tree.root.has_node("SceneFader"):
		return false
	return "--staged-build" in args or flags_ok(args)


static func flags_ok(args: PackedStringArray) -> bool:
	for a in args:
		var ok: bool = false
		for f in STAGED_OK_FLAGS:
			if a == f or (f.ends_with("=") and a.begins_with(f)):
				ok = true
				break
		if not ok:
			return false
	return true


## Adds a step. `fraction` <= 0 = keep the previous one (a step with no progress of its own).
func add(step_name: String, fraction: float, fn: Callable) -> StagedBuild:
	names.append(step_name)
	_fns.append(fn)
	var prev: float = _fracs[_fracs.size() - 1] if not _fracs.is_empty() else 0.0
	_fracs.append(maxf(prev, clampf(fraction, 0.0, 1.0)))
	step_ms.append(0.0)
	return self


func size() -> int:
	return _fns.size()


func done() -> bool:
	return next >= _fns.size()


## Progress after the steps already run (0 before the first).
func fraction() -> float:
	return _fracs[next - 1] if next > 0 else 0.0


## Runs ONE step. Returns false when there was nothing left.
func run_step() -> bool:
	if done():
		return false
	var i: int = next
	var t0: int = Time.get_ticks_usec()
	_fns[i].call()
	step_ms[i] = float(Time.get_ticks_usec() - t0) / 1000.0
	next = i + 1
	if on_step.is_valid():
		on_step.call(names[i], _fracs[i])
	return true


## Runs steps until the frame budget is used (always at least one). Returns true when everything ran.
func run_frame() -> bool:
	var t0: int = Time.get_ticks_usec()
	run_step()
	while not done() and float(Time.get_ticks_usec() - t0) / 1000.0 < budget_ms:
		run_step()
	return done()


## Runs everything now (the old synchronous build).
func run_all() -> void:
	while run_step():
		pass
