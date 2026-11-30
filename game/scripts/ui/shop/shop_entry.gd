class_name ShopEntry
extends RefCounted
## T-489: the one door to the shop (Loja, Gemas, Kits dos chefes, Passe, VIP, Vagas). Marco (2026-11-21): in the BETA
## they only appear as "Em breve": with the switch off (ShopFlags) the door opens the "Em breve" DialogoDekotora, with no
## price and no buy key. A kind without a screen still shows "Em breve" even with its switch on ("vagas": the slots
## screen is in the garage, MODELO > VAGAS).
##
##   ShopEntry.open("loja", self)      # the LOJA banner / the shop building of the menu yard (T-494)

## kind -> the switches that open it (any of them). T-494: the shop building also opens for the truck slots (EXTRAS).
const KINDS: Dictionary = {
	"loja": ["loja_gemas", "loja_kits_chefes", "passe", "vip", "vagas_caminhao"],
	"gemas": ["loja_gemas"],
	"kits": ["loja_kits_chefes"],
	"passe": ["passe"],
	"vip": ["vip"],
	"vagas": ["vagas_caminhao"],
}
const ICONS: Dictionary = {"loja": "coins", "gemas": "star", "kits": "trophy", "passe": "flag", "vip": "star",
	"vagas": "truck"}
## kind -> scene of its screen (a scene change). None: every shop screen opens over the current one (OVERLAYS).
const SCREENS: Dictionary = {}
## T-496: kinds whose screen opens OVER the current one (overlay class with `static func open(pai, focus)`).
## T-494: the shop building's screen (ShopScreen) for the shop, gems, kits and Pass; VIP keeps its own screen.
const OVERLAYS: Array[String] = ["vip", "loja", "gemas", "kits", "passe"]
## T-494: kind -> the tab of ShopScreen it opens on ("" = the first tab that is on).
const SHOP_TABS: Dictionary = {"loja": "", "gemas": "gems", "kits": "kits", "passe": "pass"}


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
	var step: String = legal_step(kind)
	if step != "":                               # T-541: a minor without authorization sees it first (then the shop)
		LegalFlow.open_over(pai if pai != null else (Engine.get_main_loop() as SceneTree).current_scene, step,
				step == "guardian").finished.connect(func(ok: bool) -> void:
					if ok:
						_open_now(kind, pai, focus))
		return null
	return _open_now(kind, pai, focus)


## T-541: the legal screen to show before an OPEN shop ("" = none): "age" (not answered) or "guardian" (13-17 without
## the authorization). The "Em breve" door of the beta sells nothing: no screen before it.
static func legal_step(kind: String) -> String:
	if not is_open(kind) or not LegalGate.enforced():
		return ""
	if not LegalGate.state().has_age():
		return "age"
	return "guardian" if bool(LegalGate.rules()["needs_guardian"]) else ""


static func _open_now(kind: String, pai: Node, focus: String) -> DialogoDekotora:
	if is_open(kind) and kind == "vip":
		VipScreen.open(pai, focus)
		return null
	if is_open(kind) and SHOP_TABS.has(kind):
		ShopScreen.open(pai, String(SHOP_TABS[kind]) if focus == "" else focus)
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
