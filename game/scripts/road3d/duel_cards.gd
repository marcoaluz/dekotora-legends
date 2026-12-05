class_name DuelCards
extends RefCounted
## Data of the bands of the face-to-face opening (T-156), all real: driver and truck names, crest, paint,
## destaque (decoration score of the parts actually on the truck) and a short taunt (pt-BR, i18n).
## T-485: the player's band shows the Profile photo (AvatarDraw: gallery avatar or the own photo on this device);
## another human online shows ONLY his gallery avatar (descriptor "avatar"); bots keep the drawn driver + crest.

const PLAYER_CREST: String = "G"          # Ginga-maru, the player's truck
const PLAYER_LINES: int = 4                # intro.player_line.1..4
const HUMAN_CRESTS: Array[String] = ["G", "A", "H", "R"]   # Ginga, Arashi, Hoshi and the dragon (galaxy, storm, star, dragon)


## Card of the player (offline): name from the options, truck name, paint, destaque of the garage.
static func player(gs: Node, line_seed: int) -> Dictionary:
	var name: String = String(Settings.player_name).strip_edges()
	if name == "":
		name = Tr.t("lobby.default_name")
	return {"driver": name, "truck": String(gs.profile.get("truck_name", Tr.t("intro.player_truck"))), "crest": PLAYER_CREST,
		"color": Color(String(gs.profile.get("paint", "#e9eef5"))), "destaque": int(gs.destaque()),
		"line": Tr.t("intro.player_line.%d" % (posmod(line_seed, PLAYER_LINES) + 1)),
		"avatar": AvatarDraw.local(gs)}                          # T-485: Profile photo


## Card of the route rival: its RivalDef (name, truck, crest, paint, taunt) and the destaque of its parts in the sim.
static func rival(rv: RivalDef, truck: TruckSim) -> Dictionary:
	var card: Dictionary = {"driver": RivalDef.shown_name(rv), "truck": Tr.t(rv.truck_key) if rv.truck_key != "" else "", "crest": rv.crest,
		"color": rv.paint, "destaque": roundi(RaceRules.intact_fame(truck)),
		"line": Tr.t(rv.taunt_key) if rv.taunt_key != "" else "",
		"portrait": RivalFigure.portrait_path(rv.figure),     # T-301: photo of the 3D figure ("" = drawn driver)
		"boss": rv.boss, "title": Tr.t(rv.title_key) if rv.title_key != "" else ""}   # T-313: CHEFE tag on the band
	style_of(rv, card)
	return card


## T-606 (docs/CORRIDA_E_CHEFES.md 8.2): with the switch chefes_personalidade, the boss's card also carries the nickname of
## his style, the 3 bars of his truck (acceleration, curve, weight) and the hint (DuelStyleCard). Off = nothing added.
static func style_of(rv: RivalDef, card: Dictionary) -> void:
	if rv == null or not rv.boss or not EconomyFlags.is_on("chefes_personalidade"):
		return
	var prof: BossProfile = BossProfile.find(rv.id)
	if prof == null or prof.style_key == "":
		return
	card["style"] = Tr.t(prof.style_key)
	card["hint"] = Tr.t(prof.hint_key) if prof.hint_key != "" else ""
	card["bars"] = prof.bars


## Card of a grid entry online (humans and bots): name, paint and the destaque of the truck in the sim.
static func online(entry: Dictionary, truck: TruckSim, seed_: int) -> Dictionary:
	var i: int = int(entry["idx"])
	var bot: bool = bool(entry["bot"])
	var card: Dictionary = {"driver": String(entry.get("name", "")), "truck": Tr.t("intro.bot_truck" if bot else "intro.player_truck"),
		"crest": HUMAN_CRESTS[i % HUMAN_CRESTS.size()], "color": Color(String(entry.get("paint", "#e9eef5"))),
		"destaque": roundi(RaceRules.intact_fame(truck)),
		"line": Tr.t("intro.player_line.%d" % (posmod(seed_ + i * 7, PLAYER_LINES) + 1))}
	if not bot:                                                   # T-485: gallery avatar only (never a photo)
		card["avatar"] = AvatarDraw.of_loadout(entry.get("loadout", {}) as Dictionary)
	return card


## Caption city of the route (first place of the route) for "ÁREA DE DESCANSO · Yokohama".
static func place_of(route: RouteDef) -> String:
	if route == null or route.places.is_empty():
		return "Kanto"
	return String(route.places[0])
