extends SceneTree
## T-454: prints an access token signed with the THROWAWAY test key (tests/fixtures/jwt_test_es256_private.pem),
## only for the fake Supabase of `ACCOUNT=1 bash tools/net_test.sh`. The real Supabase never accepts it.
## Usage: godot --headless --path game -s res://tools_dev/mint_test_token_t454.gd -- --sub=<uuid> --iss-base=<url>
## Output: one line "TOKEN <jwt>".

const JWT := preload("res://tests/test_account_jwt_t454.gd")


func _initialize() -> void:
	var sub: String = ""
	var base: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sub="):
			sub = a.substr(6)
		elif a.begins_with("--iss-base="):
			base = a.substr(11).trim_suffix("/")
		elif a.begins_with("--seed-out="):
			_write_seed(a.substr(11))
			quit(0)
			return
	if not JwtVerifier.is_uuid(sub) or base == "":
		print("uso: -- --sub=<uuid> --iss-base=<url do supabase falso>")
		quit(1)
		return
	var now: float = Time.get_unix_time_from_system()
	var c: Dictionary = {"sub": sub, "aud": "authenticated", "role": "authenticated", "iss": base + "/auth/v1",
			"iat": now - 5.0, "exp": now + 3600.0, "is_anonymous": true}
	print("TOKEN ", JWT.token(c))
	quit(0)


## --seed-out=<abs path>: a valid save with lots of money/fame for the fake database (like a `tester` account), so
## the net test can buy the same parts as in the old mode. Only the fake Supabase reads it.
func _write_seed(path: String) -> void:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = "user://t454_seed_profile.json"
	gs.new_profile()
	gs.profile["money"] = 99_000_000
	gs.profile["fame"] = 99_999
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(gs.profile))
		f.close()
	print("SEED ", path if f != null else "FALHOU")
	gs.free()
