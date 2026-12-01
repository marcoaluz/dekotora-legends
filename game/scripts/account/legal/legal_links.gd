class_name LegalLinks
extends RefCounted
## T-541: the legal pages the game opens in the browser (Termos de Uso, Política de Privacidade, Compras, Autorização
## do responsável). The address lives in data/legal/legal_links.json (easy to change without code): base_url + page
## name + "-en" when the game is in English + ".html". `terms_version` there is the version the game records as accepted.

const PATH := "res://data/legal/legal_links.json"
const DEFAULT_BASE := "https://chrome-dynasty.vercel.app/legal/"
const PAGES: Array[String] = ["terms", "privacy", "purchases", "guardian"]

static var _data: Dictionary = {}
## Tests: the last URL "opened" instead of the browser (null = really open it).
static var test_opened: Array = []
static var testing: bool = false


static func data() -> Dictionary:
	if _data.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_data = d if d is Dictionary else {}
	return _data


static func terms_version() -> String:
	return String(data().get("terms_version", "1.0"))


## T-542: the contact e-mail of the legal pages (account deletion without the game).
static func contact_email() -> String:
	return String(data().get("contact_email", "gamedevm.ltda@gmail.com"))


## Full address of a page ("terms" | "privacy" | "purchases" | "guardian" | "delete") in the language `lang` ("pt-BR" | "en").
static func url(page: String, lang: String) -> String:
	var d: Dictionary = data()
	var base: String = String(d.get("base_url", DEFAULT_BASE))
	if not base.ends_with("/"):
		base += "/"
	var pages: Dictionary = d.get("pages", {}) if d.get("pages", {}) is Dictionary else {}
	var name: String = String(pages.get(page, page))
	var suffix: String = String(d.get("en_suffix", "-en")) if lang.begins_with("en") else ""
	return base + name + suffix + String(d.get("extension", ".html"))


## Opens the page in the browser, in the language of the game.
static func open(page: String) -> void:
	var lang: String = "pt-BR"
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var st: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	if st != null:
		lang = String(st.get("language"))
	var u: String = url(page, lang)
	if testing:
		test_opened.append(u)
		return
	OS.shell_open(u)


## A row of keys that open the pages (Termos, Privacidade, ...), for the legal screens and Opções > Conta.
static func keys(pages: Array[String], h: float = 34.0, px: int = 13) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "LegalLinks"
	row.add_theme_constant_override("separation", 6)
	for p in pages:
		var b: Button = GarageKeys.key(Tr.t("legal.link." + p), "info", false, h, px, false)
		b.name = "Link_" + p
		b.pressed.connect(open.bind(p))
		row.add_child(b)
	return row
