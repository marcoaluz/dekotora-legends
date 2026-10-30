extends SceneTree
## T-272 etapa 3: confere a migracao de um perfil de verdade SEM tocar nele (como check_migrate_t273.gd): copia para
## user://t272e3_migrate_check.json, carrega com o jogo novo e compara com o original. Esperado: so as pecas que sairam do
## jogo (RetiredParts) saem de owned/installed/part_style/builds, o dinheiro (ou "money_real" com o modo de teste ligado)
## sobe exatamente o preco cheio delas e todo o resto fica igual. Sem tela.
## Uso: godot --headless --path game -s res://tools_dev/check_migrate_t272e3.gd -- --profile=CAMINHO_ABS.json
## Imprime MIGRATE_T272E3 OK ou FALHA.

const KEEP: Array[String] = ["fame", "owned_bodies", "owned_mech", "routes_done", "decals", "paint", "light_pattern",
	"engine", "turbo", "exhaust", "horn", "body", "cab", "player_code", "rev", "contracts", "systems", "jake_brake",
	"sport_tires", "presets"]


func _initialize() -> void:
	var src: String = "user://profile.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--profile="):
			src = a.substr(10)
	var raw: String = FileAccess.get_file_as_string(src)
	var orig: Variant = JSON.parse_string(raw)
	if not (orig is Dictionary):
		print("MIGRATE_T272E3 FALHA: nao li ", src)
		quit(1)
		return
	var o: Dictionary = orig
	var tmp: String = "user://t272e3_migrate_check.json"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(raw)
	f.close()
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = tmp
	gs.load_profile()
	var p: Dictionary = gs.profile
	var bad: Array[String] = []
	if String(p.get("player_code", "")) != String(o.get("player_code", "")):
		bad.append("virou perfil novo")
	for k in KEEP:
		if o.has(k) and JSON.stringify(p.get(k)) != JSON.stringify(o[k]):
			bad.append(k)
	var refund: int = 0
	var gone: Array[String] = []
	var owned_want: Dictionary = (o.get("owned", {}) as Dictionary).duplicate(true)
	for id in owned_want.keys():
		if RetiredParts.has(String(id)):
			refund += gs.part(String(id)).price
			gone.append(String(id))
			owned_want.erase(id)
	if JSON.stringify(p.get("owned")) != JSON.stringify(owned_want):
		bad.append("owned")
	var inst_want: Dictionary = (o.get("installed", {}) as Dictionary).duplicate()
	for s in inst_want.keys():
		if RetiredParts.has(String(inst_want[s])) or String(s) in RetiredParts.SLOTS:
			inst_want.erase(s)
	PartRules.drop_conflicts(inst_want)
	if JSON.stringify(p.get("installed")) != JSON.stringify(inst_want):
		bad.append("installed")
	var key: String = "money_real" if o.has("money_real") else "money"
	if int(p.get(key, 0)) != int(o.get(key, 0)) + refund:
		bad.append("%s (%d -> %d, reembolso %d)" % [key, int(o.get(key, 0)), int(p.get(key, 0)), refund])
	if key == "money_real" and int(p.get("money", 0)) != int(o.get("money", 0)):
		bad.append("money (modo de teste)")
	print("MIGRATE_T272E3 sairam=", ", ".join(gone), " reembolso=", refund, " em ", key, ": ", int(o.get(key, 0)), " -> ",
		int(p.get(key, 0)), " | instalado=", JSON.stringify(p.get("installed")), " | aviso=", int(p.get("retired_notice", 0)))
	print("MIGRATE_T272E3 ", "OK (so as pecas que sairam do jogo; reembolso do preco cheio)" if bad.is_empty() else "FALHA: " + ", ".join(bad))
	gs.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	quit(0 if bad.is_empty() else 1)
