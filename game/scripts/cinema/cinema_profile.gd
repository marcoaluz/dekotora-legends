class_name CinemaProfile
extends RefCounted
## T-515: the throwaway profile of a cinema run (user://cinema_profile.json; the real profile is never loaded into a
## screen that saves). "truck": "<rival>:<level>" = that rival truck; "truck": "factory" = a new player (factory truck,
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
	elif truck == "factory" or truck == "":
		gs.new_profile()
	gs.profile["money"] = int(shot.get_value("money", 250000))
	gs.profile["fame"] = int(shot.get_value("fame", 300))
	var prot: String = String(shot.get_value("protagonist", ""))
	if prot != "":
		gs.profile["protagonist"] = prot
	var name: String = String(shot.get_value("player_name", "Kaito"))
	if name != "":
		Settings.player_name = name


## The HERO truck of the trailer: the same truck the garage clip (g01_montagem) builds from zero, so the video shows the
## player driving what was just built. Bought with the normal GameState functions (same rules as the garage).
const HERO_PARTS: Array[String] = ["andon_ichiban_dx", "visor_chrome_louver", "fb_deck_neon", "underglow_tube",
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
