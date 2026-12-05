class_name EconomyFlags
extends Resource
## T-434: switches of the new economy (docs/ECONOMIA.md). All OFF by default (res://data/economy/flags.tres): with a
## switch off the game runs exactly the old rules. Marco turns them on one at a time to test:
##   - Options > Advanced > "Economia nova (teste)" (saved in user://economy_flags.json, only on this device), or
##   - command line after `--`: `--eco=all`, `--eco=off`, `--eco=combustivel,estrelas` (this run only).
## Order of precedence: command line > user file > flags.tres. The test runner ignores the user file and the
## command line (EconomyFlags.testing) so the suite never depends on what Marco switched on.

const PATH := "res://data/economy/flags.tres"
const USER_PATH := "user://economy_flags.json"
const NAMES: Array[String] = ["combustivel", "reparo_tempo", "curva_preco", "estrelas", "ganchos_anuncio", "ganchos_gemas",
		"perfil_troca_nome_custo", "progressao_desempenho", "progressao_travas_campanha", "progressao_sala_igual",
		"ritmo_disputa", "rivais_adaptativos", "chefes_personalidade", "dificuldade_ajustavel", "corrida_cinematica",
		"corrida_intensa"]

@export var combustivel: bool = false        # fuel tank: freight/stage races spend 1, refill over real time
@export var reparo_tempo: bool = false       # repair: free with a wait (queue) or paid now (cheaper factor)
@export var curva_preco: bool = false        # new prices (by rarity) and new earnings (freight x0.3, loss pays 25%...)
@export var estrelas: bool = false           # truck level (stars): +6% freight per level, progress bar
@export var ganchos_anuncio: bool = false    # shows the (stub) "watch an ad" buttons as "coming soon"
@export var ganchos_gemas: bool = false      # shows the (stub) "use gems" buttons as "coming soon"
@export var perfil_troca_nome_custo: bool = false   # T-485: name changes after the 1st cost coins (ProfileCoins stub, price 0)
## T-600 (PROMPT 31, docs/PROGRESSAO.md): the workshop with levels. Off = the old MECANICA tab and the old engine/turbo items.
@export var progressao_desempenho: bool = false      # OFICINA tab (6 categories, levels 1..5), levels in the race and online
@export var progressao_travas_campanha: bool = false  # level 3/4/5 asks to win stage 3/6/10 first (padlock with the reason)
@export var progressao_sala_igual: bool = false      # online room rule "Desempenho: livre / igual para todos" (everyone N3)
## T-604 (PROMPT 32, docs/CORRIDA_E_CHEFES.md): the intense race. Off = the race of before, bit for bit (RaceAISetup).
@export var ritmo_disputa: bool = false              # rivals fight to the end: chase, draft, attack, defend, recover, block
@export var rivais_adaptativos: bool = false         # rivals learn the player's recent driving (PlayerModel; needs ritmo_disputa)
@export var chefes_personalidade: bool = false       # boss races with the truck on screen + his own profile (BossProfile)
@export var corrida_cinematica: bool = false        # T-606: cinematic moments of the race (RaceCinematic, picture/sound only) + "Reduzir efeitos"
@export var corrida_intensa: bool = false           # T-606: overtake types (clean/tight/forced), pressure arc, slipstream icon
@export var dificuldade_ajustavel: bool = false      # Opcoes "Dificuldade dos rivais" (Facil/Normal/Dificil/Chefao) for every rival

## Tests: true = only flags.tres (or the instance given to use_for_tests); no user file, no command line.
static var testing: bool = false
static var _active: EconomyFlags = null
## Test runner only (`-- --eco-base=a,b`, T-600): these switches on as if flags.tres said so, to run the whole suite with
## a feature on without editing the shared flags.tres. null = flags.tres.
static var base_override: EconomyFlags = null


## The flags in force (cached; reset_cache() after changing a source).
static func current() -> EconomyFlags:
	if _active == null:
		_active = _build()
	return _active


static func is_on(flag: String) -> bool:
	return bool(current().get(flag)) if flag in NAMES else false


## Tests: force a set of flags (null = back to the normal sources).
static func use_for_tests(f: EconomyFlags) -> void:
	_active = f


static func reset_cache() -> void:
	_active = null


## A copy with every flag on (tests and `--eco=all`).
static func all_on() -> EconomyFlags:
	var f := EconomyFlags.new()
	for n in NAMES:
		f.set(n, true)
	return f


## Options > Advanced: turn one flag on/off on this device (user file) and apply now.
static func set_user(flag: String, on: bool) -> void:
	if not flag in NAMES:
		return
	var d: Dictionary = _read_user()
	d[flag] = on
	var f := FileAccess.open(USER_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d, "\t"))
		f.close()
	reset_cache()


## Value the user file sets for a flag (or the flags.tres one when the file does not say).
static func user_value(flag: String) -> bool:
	var d: Dictionary = _read_user()
	if d.has(flag):
		return bool(d[flag])
	return bool(_base().get(flag))


## Flags given on the command line override the menu: the toggle in Options shows that.
static func cmdline_override() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--eco="):
			return a.substr(6)
	return ""


static func _base() -> EconomyFlags:
	if base_override != null:
		return base_override.duplicate() as EconomyFlags
	var f: EconomyFlags = load(PATH) as EconomyFlags if ResourceLoader.exists(PATH) else null
	return f.duplicate() as EconomyFlags if f != null else EconomyFlags.new()


static func _read_user() -> Dictionary:
	if not FileAccess.file_exists(USER_PATH):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(USER_PATH))
	return v as Dictionary if v is Dictionary else {}


static func _build() -> EconomyFlags:
	var f: EconomyFlags = _base()
	if not reads_player_sources():
		return f
	var d: Dictionary = _read_user()
	for n in NAMES:
		if d.has(n):
			f.set(n, bool(d[n]))
	var arg: String = cmdline_override()
	if arg == "all":
		return all_on()
	if arg == "off":
		return EconomyFlags.new()
	if arg != "":
		f = EconomyFlags.new()
		for n in arg.split(",", false):
			if n.strip_edges() in NAMES:
				f.set(n.strip_edges(), true)
	return f


## May the user file and `--eco=` change the switches? Not in the test runner, not in an edition with frozen economy
## (T-519, demo) and not in a public build (T-538): then only flags.tres counts.
static func reads_player_sources() -> bool:
	return not testing and not GameEdition.current().freeze_economy and DevAccess.allowed()


## "combustivel, estrelas" (the flags that are on), for logs and the Options hint.
func summary() -> String:
	var on: PackedStringArray = []
	for n in NAMES:
		if bool(get(n)):
			on.append(n)
	return ", ".join(on) if not on.is_empty() else "-"
