class_name ShopEntry
extends RefCounted
## T-489: the one door to the shop (Loja, Gemas, Kits dos chefes, Passe, VIP, Vagas). Marco (2026-11-21): in the BETA
## they only appear as "Em breve": with the switch off (ShopFlags) the door opens the "Em breve" DialogoDekotora, with no
## price and no buy key. The screens are not built yet (they wait for Marco): even with a switch on, a kind without a
## screen in SCREENS still shows "Em breve".
##
##   ShopEntry.open("loja", self)      # e.g. from a menu banner (where the LOJA banner goes is Marco's call)

## kind -> the switches that open it (any of them).
const KINDS: Dictionary = {
	"loja": ["loja_gemas", "loja_kits_chefes", "passe", "vip"],
	"gemas": ["loja_gemas"],
	"kits": ["loja_kits_chefes"],
	"passe": ["passe"],
	"vip": ["vip"],
	"vagas": ["vagas_caminhao"],
}
const ICONS: Dictionary = {"loja": "coins", "gemas": "star", "kits": "trophy", "passe": "flag", "vip": "star",
	"vagas": "truck"}
## kind -> scene of its screen (a scene change). None yet (the shop building is T-494).
const SCREENS: Dictionary = {}
## T-496: kinds whose screen opens OVER the current one (overlay class with `static func open(pai, focus)`).
const OVERLAYS: Array[String] = ["vip"]


static func is_open(kind: String) -> bool:
	if not SCREENS.has(kind) and not kind in OVERLAYS:
		return false
	for f in KINDS.get(kind, []):
		if ShopFlags.is_on(String(f)):
			return true
	return false


## Opens the kind's screen, or the "Em breve" dialog (returned; null when a real screen opened). `focus` = the item
## that brought the player (VIP: the benefit row to point at).
static func open(kind: String, pai: Node = null, focus: String = "") -> DialogoDekotora:
	if is_open(kind) and kind == "vip":
		VipScreen.open(pai, focus)
		return null
	if is_open(kind):
		var tree: SceneTree = Engine.get_main_loop() as SceneTree
		SceneFader.go(tree, String(SCREENS[kind]))
		return null
	var spec: Dictionary = soon_spec(kind)
	if pai != null:
		spec["pai"] = pai
	return Dialogos.mostrar(spec)


## The "Em breve" dialog: title, one line, a single OK key. No price, no buy key, no timer.
static func soon_spec(kind: String) -> Dictionary:
	var k: String = kind if KINDS.has(kind) else "loja"
	return {"nome": "ShopSoon_" + k, "titulo": Tr.t("shop.soon_title." + k), "texto": Tr.t("shop.soon_text." + k),
		"icone": String(ICONS.get(k, "star")), "cancelar": "ok", "foco": "ok",
		"botoes": [{"id": "ok", "texto": Tr.t("dlg.ok"), "estilo": "primario"}]}
