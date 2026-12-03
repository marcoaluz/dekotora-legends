class_name CreditsView
extends RefCounted
## T-542: "Créditos e licenças" inside the game (Opções > Conta > Idade e termos), a DialogoDekotora with two keys:
## Créditos (T-595: the company logo and name first; then who made what: engine, fonts, icons, textures, sounds, models, AI tools) and Licenças (the third-party
## licence texts the OFL / MIT / ISC ask to ship with the game; one key per block, the text opens under it).
## Data: res://data/legal/credits.json, written by tools/build_legal_pages.py from the same lists as the site page
## creditos.html and the THIRD_PARTY_NOTICES.txt of the Windows installer (*.json goes into every export; no source).

const PATH := "res://data/legal/credits.json"
const BOX := Vector2(580, 250)
const STUDIO_LOGO_H: float = 84.0        # T-595: company logo on top of the Créditos page


static func data() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
	return d if d is Dictionary else {}


static func open(parent: Node) -> DialogoDekotora:
	var d: Dictionary = data()
	var body := VBoxContainer.new()
	body.name = "CreditsBody"
	body.add_theme_constant_override("separation", 6)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	body.add_child(tabs)
	var scroll := TouchScroll.new()
	scroll.name = "CreditsScroll"
	scroll.custom_minimum_size = BOX
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "CreditsList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var keys: Array[Button] = []
	for id in ["credits", "notices"]:
		var k: Button = GarageKeys.key(Tr.t("credits.tab." + id), "list" if id == "notices" else "info", id == "credits",
				34.0, 14, false)
		k.name = "CreditsTab_" + id
		keys.append(k)
		tabs.add_child(k)
		k.pressed.connect(func() -> void:
			for other in keys:
				GarageKeys.style(other, other == k)
			show_page(list, d, id)
			scroll.scroll_vertical = 0)
	show_page(list, d, "credits")
	return Dialogos.mostrar({"nome": "CreditsDialog", "pai": parent, "titulo": Tr.t("credits.title"), "icone": "info",
		"largura": BOX.x + 60.0, "corpo": body, "cancelar": "ok", "foco": "ok",
		"botoes": [{"id": "ok", "texto": Tr.t("dlg.ok"), "estilo": "primario"}]})


## Fills the list with one page: "credits" (the lines) or "notices" (a key per licence, its text under it on tap).
static func show_page(list: VBoxContainer, d: Dictionary, page: String) -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	if page == "credits":
		_studio(list)
		for line in d.get("intro", []) as Array:
			list.add_child(_text(String(line), 14))
		return
	list.add_child(_text(Tr.t("credits.notices_hint"), 13, KitPalette.TEXT_DIM))
	for n in d.get("notices", []) as Array:
		var block: Dictionary = n as Dictionary
		var k: Button = GarageKeys.key(String(block.get("name", "")), "info", false, 32.0, 13, false)
		k.name = "Notice_" + String(block.get("name", "")).validate_node_name()
		k.alignment = HORIZONTAL_ALIGNMENT_LEFT
		list.add_child(k)
		var holder := VBoxContainer.new()
		list.add_child(holder)
		k.pressed.connect(func() -> void:                    # the long texts are only laid out when asked
			if holder.get_child_count() > 0:
				for c in holder.get_children():
					c.queue_free()
			else:
				holder.add_child(_text(String(block.get("text", "")), 11, KitPalette.TEXT_DIM, true)))


## T-595: who made the game, first on the Créditos page: the company logo and its name.
static func _studio(list: VBoxContainer) -> void:
	var logo: TextureRect = BrandLogo.make(STUDIO_LOGO_H)
	logo.name = "StudioLogo"
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(logo)
	var l: Label = _text(Tr.t("credits.studio"), 15, KitPalette.GOLD)
	l.name = "StudioLine"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(l)


static func _text(t: String, px: int, col: Color = KitPalette.TEXT, mono: bool = false) -> Label:
	var l: Label = KitPalette.label(t, KitPalette.mono() if mono else KitPalette.text(), px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = BOX.x - 24.0
	return l
