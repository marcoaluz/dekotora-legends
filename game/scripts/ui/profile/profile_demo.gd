class_name ProfileDemo
extends RefCounted
## T-485 (capturas/depuração, nunca o perfil real): `--profile-demo` troca o GameState para user://demo_profile.json
## com uma carreira de exemplo (corridas, fretes, dinheiro, 4 chefes vencidos, estatísticas de um save antigo marcadas
## com "*") e um nome de exemplo SÓ na memória (o settings.cfg do Marco não é gravado).
## Extras: `--profile-avatar=ID` (avatar da galeria), `--profile-photo=CAMINHO` (importa a imagem como foto própria
## num arquivo de demonstração e liga a foto), `--profile-name=NOME`.

const DEMO_PHOTO := "user://demo_avatar_photo.png"


static func wanted() -> bool:
	return "--profile-demo" in OS.get_cmdline_user_args()


static func apply(gs: Node, settings: Node) -> void:
	gs.save_path = "user://demo_profile.json"
	gs.new_profile()
	var p: Dictionary = gs.profile
	p["fame"] = 240
	var stages: Array[CampaignStageDef] = CampaignDef.main().all_stages()
	for i in mini(4, stages.size()):
		CampaignProgress.record(p, stages[i], {"outcome": "win", "position": 1, "time": 140.0 + i * 9.0})
	var st: Dictionary = CareerStats.data(p)
	st.merge({"races": 37, "wins": 24, "losses": 13, "best_grade": 0, "freights": 18, "freights_cargo_lost": 5,
		"cargo_clean": 13, "earned": 1284500, "spent_parts": 642000, "spent_trucks": 300000, "spent_repair": 118400,
		"spent_paint": 36000, "lost_cargo": 41200, "lost_damage": 96800, "parts_bought": 23, "parts_broken": 4,
		"crashes": 61, "km_m": 148600.0, "play_s": 31740.0, "top_speed": 33.6,
		"parts_rarity": {"comum": 11, "incomum": 7, "rara": 4, "lendaria": 1}}, true)
	st["partial"] = ["play_s", "top_speed", "km_m", "crashes", "parts_broken"]
	st["since_date"] = "2026-11-19"
	var name_: String = "Tigre de Osaka"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--profile-avatar="):
			ProfileInfo.set_avatar(p, a.substr(17))
		elif a.begins_with("--profile-name="):
			name_ = a.substr(15)
		elif a.begins_with("--profile-photo="):
			AvatarPhoto.path = DEMO_PHOTO
			if bool(AvatarPhoto.import_file(a.substr(16))["ok"]):
				ProfileInfo.set_use_photo(p, true)
	if not "--profile-photo=" in " ".join(OS.get_cmdline_user_args()):
		AvatarPhoto.path = DEMO_PHOTO                # the demo never shows Marco's own photo
		AvatarPhoto.remove()
	if settings != null:
		settings.set("player_name", name_)
	VipUi.apply_debug_args(gs)                       # T-496: --vip=on (com --shop=vip): VIP de teste da loja falsa
	if "--t496-renamed" in OS.get_cmdline_user_args():   # T-496: trocou o nome ha 3 dias (aba Nome mostra a espera)
		VipPerks.note_rename(p, name_, TimeProvider.now() - 3 * NameChange.DAY_S)
	gs.save_profile()
