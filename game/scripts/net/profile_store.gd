class_name ProfileStore
extends RefCounted
## Perfis dos jogadores no servidor: um arquivo JSON por codigo de jogador em user://profiles/,
## escrita atomica (arquivo temporario + renomear). Cada perfil e "um GameState" sem estar na arvore,
## entao compras, reparos e resultados usam exatamente as mesmas regras do jogo local.
## (O Godot nao traz SQLite; para poucos amigos JSON basta. Ver docs/DECISOES.md.)

const GAME_STATE_SCRIPT := preload("res://scripts/autoload/game_state.gd")

var dir: String = "user://profiles/"
var _cache: Dictionary = {}               # codigo -> instancia de GameState


func _init(dir_: String = "user://profiles/") -> void:
	dir = dir_
	DirAccess.make_dir_recursive_absolute(dir)


func clean_code(code: String) -> String:
	var out: String = ""
	for ch in code.to_upper():
		if Protocol.ROOM_CODE_ALPHABET.contains(ch) or ch in "01OI":
			out += ch
	return out.substr(0, 12)


func path_for(code: String) -> String:
	return "%s%s.json" % [dir, code]


func has_profile(code: String) -> bool:
	return _cache.has(code) or FileAccess.file_exists(path_for(code))


## Devolve o GameState (perfil) do codigo; cria um perfil novo se nao existir.
func get_profile(code: String) -> Node:
	code = clean_code(code)
	if _cache.has(code):
		return _cache[code]
	var gs: Node = GAME_STATE_SCRIPT.new()
	gs.save_path = path_for(code)
	if FileAccess.file_exists(gs.save_path):
		gs.load_profile()
	else:
		gs.new_profile()
		gs.profile["player_code"] = code
		gs.save_profile()
	_cache[code] = gs
	return gs


## Sincronizacao ao conectar: se o perfil do cliente tem `rev` maior (jogou offline depois da ultima
## sincronizacao), o servidor adota o dele; senao o servidor manda o seu. Devolve o perfil vencedor.
## T-489: a carteira (gemas, historico, recibos, direitos) e SEMPRE a do servidor, mesmo adotando o resto do cliente.
## (Pecas e dinheiro ainda seguem a regra antiga: CONTA_LOJA.md E2, antes de vender qualquer coisa.)
func sync_from_client(code: String, client_profile: Dictionary) -> Node:
	var gs: Node = get_profile(code)
	if _looks_valid(client_profile) and int(client_profile.get("rev", 0)) > int(gs.profile.get("rev", 0)):
		client_profile["player_code"] = code
		Wallet.keep_server_copy(client_profile, gs.profile)   # T-489: gemas e historico nunca vem do cliente
		TruckFleet.keep_server_copy(client_profile, gs.profile)   # T-493: vagas de cortesia so as do servidor
		PerfProfile.keep_server_copy(client_profile, gs.profile)  # T-600: niveis da Oficina so os do servidor (offline = reembolso)
		gs.profile = client_profile
		gs.migrate_profile()                     # cliente antigo pode mandar uma cabine retirada (T-129)
		gs.save_profile()
	return gs


func _looks_valid(p: Dictionary) -> bool:
	for k in ["money", "fame", "owned", "installed", "engine", "turbo", "exhaust", "systems"]:
		if not p.has(k):
			return false
	return int(p["money"]) >= 0 and int(p["money"]) < 100000000


## T-542: erases the profile of one player code (account deletion asked by e-mail, modo sem conta). NOT reachable from
## the network: only `-- --delete-profile=CODIGO` on the command line (main.gd), with the server service stopped (a
## running server keeps the profiles of who played in memory and would write the file again). Returns "deleted",
## "not_found", "invalid" (code too short after cleaning) or "error" (the file could not be removed). The copies made
## before a profile migration (GameState T-389: <backups_root>/<tag>/<CODIGO>_<data>.json) go too.
func delete_profile(code: String, backups_root: String = "user://backups/") -> String:
	code = clean_code(code)
	if code.length() < 6:
		return "invalid"
	release(code)
	var path: String = path_for(code)
	var found: bool = FileAccess.file_exists(path)
	if found and DirAccess.remove_absolute(path) != OK:
		return "error"
	if FileAccess.file_exists(path + ".tmp"):                # an interrupted atomic write
		DirAccess.remove_absolute(path + ".tmp")
	var tags: PackedStringArray = DirAccess.get_directories_at(backups_root) if DirAccess.dir_exists_absolute(backups_root) \
			else PackedStringArray()
	for tag in tags:
		for f in DirAccess.get_files_at(backups_root + tag):
			if f.begins_with(code + "_") and f.ends_with(".json"):
				DirAccess.remove_absolute("%s%s/%s" % [backups_root, tag, f])
				found = true
	return "deleted" if found else "not_found"


func release(code: String) -> void:
	if _cache.has(code):
		(_cache[code] as Node).free()
		_cache.erase(code)


func release_all() -> void:
	for c in _cache.keys():
		release(c)
