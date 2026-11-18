class_name LoadJob
extends RefCounted
## T-473: reads several resources in the background (ResourceLoader.load_threaded_request WITHOUT sub-threads: with
## them any load() of the main thread waits for the whole read, T-445 trap 1) and reports ONE real progress 0..1:
## each item has a weight and its own progress from load_threaded_get_status. A path that does not exist, is refused
## or fails to load counts as finished and goes to `failed`: the job never waits forever.
## The loaded resources are held here until `release()` (the ResourceLoader cache is weak: nothing holding a resource
## = it is freed and read again by the next load()).

var paths: PackedStringArray = []
var failed: PackedStringArray = []
var _weight: Dictionary = {}     # path -> weight
var _frac: Dictionary = {}       # path -> 0..1
var _res: Dictionary = {}        # path -> Resource
var _pending: Dictionary = {}    # path -> true while a thread still reads it
var _shown: float = 0.0          # fraction already reported (never goes back)


## Starts reading `list` (weights optional, 1.0 each). Already cached = done now; missing = failed now.
## A path someone already asked for in the background (SceneFader.prefetch) is not asked again: the job waits for it.
func start(list: PackedStringArray, weights: PackedFloat32Array = PackedFloat32Array()) -> void:
	for i in list.size():
		var p: String = list[i]
		if p == "" or _frac.has(p):
			continue
		paths.append(p)
		_weight[p] = maxf(weights[i], 0.0) if i < weights.size() else 1.0
		_frac[p] = 0.0
		if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_pending[p] = true                                     # already being read (prefetch)
		elif ResourceLoader.has_cached(p):
			_res[p] = ResourceLoader.load(p)                       # in memory: instant
			_frac[p] = 1.0
		elif not ResourceLoader.exists(p):
			_fail(p)
		elif ResourceLoader.load_threaded_request(p, "", false) == OK:
			_pending[p] = true
		else:
			_fail(p)


## Asks the threads how far they are; picks up what finished. Returns `fraction()`.
func poll() -> float:
	for p in _pending.keys():
		var prog: Array = []
		var st: int = ResourceLoader.load_threaded_get_status(String(p), prog)
		match st:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				if not prog.is_empty():
					_frac[p] = maxf(float(_frac[p]), clampf(float(prog[0]), 0.0, 0.99))
			ResourceLoader.THREAD_LOAD_LOADED:
				var r: Resource = ResourceLoader.load_threaded_get(String(p))
				_pending.erase(p)
				if r == null:
					_fail(String(p))
				else:
					_res[p] = r
					_frac[p] = 1.0
			_:                                                     # FAILED or the request vanished
				if st == ResourceLoader.THREAD_LOAD_FAILED:
					ResourceLoader.load_threaded_get(String(p))         # collects the failed request (frees its token)
				_pending.erase(p)
				_fail(String(p))
	return fraction()


## Weighted progress of all items, 0..1, never smaller than a value already returned.
func fraction() -> float:
	var total: float = 0.0
	var got: float = 0.0
	for p in paths:
		total += float(_weight[p])
		got += float(_weight[p]) * float(_frac[p])
	var f: float = got / total if total > 0.0 else 1.0
	_shown = maxf(_shown, f)
	return _shown


func done() -> bool:
	return _pending.is_empty()


func ok(path: String) -> bool:
	return _res.has(path)


func resource(path: String) -> Resource:
	return _res.get(path, null) as Resource


## Lets the resources go (call after the new scene holds what it needs).
func release() -> void:
	_res.clear()


func _fail(p: String) -> void:
	_frac[p] = 1.0
	if not failed.has(p):
		failed.append(p)
		push_warning("LOAD_T473 falhou ao carregar: %s" % p)
