extends SceneTree
## T-273: confere a migracao de um perfil de verdade SEM tocar nele: copia para user://t273_migrate_check.json, carrega
## com o jogo novo (migrate_profile) e compara campo a campo com o original. Sem tela.
## Uso: godot --headless --path game -s res://tools_dev/check_migrate_t273.gd -- --profile=CAMINHO_ABS.json
## (sem --profile usa user://profile.json, so LENDO: a copia e que e migrada). Imprime MIGRATE_T273 OK ou FALHA.

## T-272 etapa 3: "money" e "owned" mudam com o reembolso das pecas que sairam do jogo: quem confere e o
## check_migrate_t272e3.gd (aqui "owned" e comparado sem as RetiredParts).
const KEEP: Array[String] = ["fame", "owned", "installed", "part_style", "owned_bodies", "owned_mech",
	"routes_done", "decals", "paint", "light_pattern", "engine", "turbo", "exhaust", "horn", "body", "cab", "player_code",
	"rev", "contracts", "systems", "jake_brake", "sport_tires"]


func _initialize() -> void:
	var src: String = "user://profile.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--profile="):
			src = a.substr(10)
	var raw: String = FileAccess.get_file_as_string(src)
	var orig: Variant = JSON.parse_string(raw)
	if not (orig is Dictionary):
		print("MIGRATE_T273 FALHA: nao li ", src)
		quit(1)
		return
	var tmp: String = "user://t273_migrate_check.json"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(raw)
	f.close()
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = tmp
	gs.load_profile()
	var bad: Array[String] = []
	if String(gs.profile.get("player_code", "")) != String((orig as Dictionary).get("player_code", "")):
		bad.append("virou perfil novo")
	for k in KEEP:
		var want: Variant = (orig as Dictionary).get(k)
		if k == "owned" and want is Dictionary:
			want = (want as Dictionary).duplicate(true)
			for id in (want as Dictionary).keys():
				if RetiredParts.has(String(id)):
					(want as Dictionary).erase(id)
		if (orig as Dictionary).has(k) and JSON.stringify(gs.profile.get(k)) != JSON.stringify(want):
			bad.append(k)
	print("MIGRATE_T273 cab_paint=", gs.profile.get("cab_paint"), " builds=", JSON.stringify(gs.profile.get("builds")),
		" presets=", JSON.stringify(gs.profile.get("presets")), " body=", gs.profile.get("body"), " cab=", gs.profile.get("cab"),
		" instalado=", JSON.stringify(gs.profile.get("installed")))
	print("MIGRATE_T273 ", "OK (nada perdido)" if bad.is_empty() else "FALHA: " + ", ".join(bad))
	gs.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	quit(0 if bad.is_empty() else 1)
