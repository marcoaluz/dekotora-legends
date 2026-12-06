class_name CinemaProfile
extends RefCounted
## T-515: the throwaway profile of a cinema run (user://cinema_profile.json; the real profile is never loaded into a
## screen that saves). "truck": "<rival>:<level>" = that rival truck; "truck": "marco" = the Marco's real saved truck (T-623); "truck": "factory" = a new player (factory truck,
## used by the garage build clip); "money"/"fame" override. The Marco's test mode (Settings.dev_unlock) is switched off
## IN MEMORY only (nothing calls save_settings), so menus show a normal player.

const SAVE_PATH: String = "user://cinema_profile.json"


static func apply(gs: Node, shot: CinemaShot) -> void:
	Settings.dev_unlock = false
	var truck: String = String(shot.get_value("truck", ""))
	if truck == "keep":                           # o perfil de teste de outra flag (--campaign-demo=...) fica
		return
	gs.save_path = SAVE_PATH
	if truck.contains(":"):
		var p: PackedStringArray = truck.split(":")
		var lv: RivalLevelDef = RivalCatalog.level(p[0], int(p[1]))
		if lv != null and not lv.is_empty():
			gs.profile = lv.to_profile()
			print("CINEMA caminhao=%s (nivel %s do rival)" % [p[0], p[1]])
		else:
			push_warning("CINEMA: caminhao %s nao existe" % truck)
			gs.new_profile()
	elif truck == "hero":
		_hero(gs)
	elif truck == "marco":
		_marco(gs)
	elif truck == "factory" or truck == "":
		gs.new_profile()
	gs.profile["money"] = int(shot.get_value("money", 250000))
	gs.profile["fame"] = int(shot.get_value("fame", 300))
	var prot: String = String(shot.get_value("protagonist", ""))
	if prot != "":
		gs.profile["protagonist"] = prot
	var name: String = String(shot.get_value("player_name", "" if truck == "marco" else "Kaito"))
	if name != "":
		Settings.player_name = name


## T-623: "marco" = the truck saved in the real profile (user://profile.json: body, cab, paints, parts, decals), read once
## and copied into the throwaway profile; the real file is never written (save_path points to the cinema profile first)
## and the player name stays the one in the settings unless the shot gives "player_name".
static func _marco(gs: Node) -> void:
	var parsed: Variant = null
	if FileAccess.file_exists(GameState.SAVE_PATH):
		parsed = JSON.parse_string(FileAccess.get_file_as_string(GameState.SAVE_PATH))
	if not (parsed is Dictionary):
		push_warning("CINEMA: perfil real nao encontrado, usando o caminhao heroi")
		_hero(gs)
		return
	gs.profile = (parsed as Dictionary).duplicate(true)     # no migrate_profile(): it would drop a body that only the
	# Marco's test mode (Settings.dev_unlock, off in the cinema) owns back to "base"; the real save is already migrated
	print("CINEMA caminhao=marco (o do perfil real) cabine=%s bau=%s pecas=%d" % [
			gs.profile.get("cab", "?"), gs.profile.get("body", "?"), gs.installed_part_defs().size()])


## The HERO truck of the trailer: the same truck the garage clip (g01_montagem) builds from zero, so the video shows the
## player driving what was just built. Bought with the normal GameState functions (same rules as the garage).
const HERO_PARTS: Array[String] = ["deck_cyan_frame", "visor_chrome_louver", "fb_deck_neon", "underglow_tube",
		"stack_neon_twin", "mural_hoo"]


static func _hero(gs: Node) -> void:
	gs.new_profile()
	gs.profile["money"] = 9_000_000
	gs.profile["fame"] = 400
	gs.buy_body("longo")
	gs.select_body("longo")
	gs.select_cab("flat_wide")
	gs.set_paint("body", "#1d3f8a")
	gs.set_paint("cab", "#e9eef5")
	for id in HERO_PARTS:
		var d: PartDef = gs.part(id)
		if d == null or not gs.buy(d) or not gs.install(id):
			print("CINEMA heroi: peca %s nao entrou (%s)" % [id, gs.can_install(id)])
	print("CINEMA caminhao=heroi (o do clipe da garagem) pecas=%d" % gs.installed_part_defs().size())
