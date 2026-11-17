class_name AccountProfileStore
extends ProfileStore
## T-454: server profiles in account mode. Same GameState-per-player as ProfileStore (same purchase/repair/result
## rules), but the key is the Supabase user id (UUID) and the truth is the save in the database (player_saves):
## adopt_db_save() loads it; the local file in user://account_cache/ is only the server's own working copy.
## The client's profile is never adopted here (P64).


func _init(dir_: String = "user://account_cache/") -> void:
	super(dir_)


## Keeps only a lowercase UUID ("" for anything else, so a bad id never becomes a file name).
func clean_code(code: String) -> String:
	var c: String = code.strip_edges().to_lower()
	return c if JwtVerifier.is_uuid(c) else ""


## Loads the profile of `user` from the database save. Empty save (new account) = the server's own copy if it has
## one (a previous put_save failed), else a fresh profile. Returns the GameState, or null for a bad id or a save
## this server cannot read (newer version or broken): then the login is refused instead of overwriting the save.
func adopt_db_save(user: String, saved: Dictionary, friend_code: String) -> Node:
	var code: String = clean_code(user)
	if code == "" or not save_readable(saved):
		return null
	var gs: Node = get_profile(code)
	if not saved.is_empty():
		gs.profile = saved.duplicate(true)
		gs.migrate_profile()
	if friend_code != "":
		gs.profile["player_code"] = friend_code         # the account's friend code replaces the device code
	gs.save_profile_cache_only()
	return gs


func save_readable(saved: Dictionary) -> bool:
	if saved.is_empty():
		return true
	var v: int = int(saved.get("version", 0))
	return _looks_valid(saved) and v >= 1 and v <= GAME_STATE_SCRIPT.SAVE_VERSION
