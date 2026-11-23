class_name Tr
extends RefCounted
## Textos de interface vindos de game/data/i18n/<idioma>.json (pt-BR padrao, en = ingles, T-309). `Tr.t("chave")`.
## Regra T-309: nenhum texto de interface tem escrita japonesa (kanji/kana); japones so nas placas do mundo do jogo.
## Chave ausente devolve a propria chave (facil de achar o que falta traduzir).

static var _dict: Dictionary = {}
static var _lang: String = ""


static func t(key: String, args: Array = []) -> String:
	var lang: String = language()
	if lang != _lang:
		_load(lang)
	var text: String = String(_dict.get(key, key))
	if args.is_empty():
		return text
	return text % args


static func _load(lang: String) -> void:
	_lang = lang
	_dict = {}
	var path: String = "res://data/i18n/%s.json" % lang
	if not FileAccess.file_exists(path):
		path = "res://data/i18n/pt-BR.json"
	if not path.ends_with("pt-BR.json"):            # T-309: chave sem traducao cai no texto em portugues
		var base: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/pt-BR.json"))
		if base is Dictionary:
			_dict = base
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		_dict.merge(parsed, true)


## T-309: idioma atual da interface (Settings.language; "pt-BR" sem o autoload, ex.: servidor/testes puros).
static func language() -> String:
	var settings: Node = Engine.get_main_loop().root.get_node_or_null("Settings") if Engine.get_main_loop() else null
	return String(settings.language) if settings != null else "pt-BR"


## Numero com separador de milhar: 1500 -> "1.500" (pt-BR) / "1,500" (en). T-499.
static func num(v: int) -> String:
	var en: bool = language() == "en"
	var s: String = str(absi(v))
	var out: String = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "," if en else "."
		out += s[i]
	return ("-" if v < 0 else "") + out


## Texto formatado de dinheiro: 12345 -> "12.345 ¥" (pt-BR) / "¥12,345" (en, T-309).
static func yen(v: int) -> String:
	var en: bool = language() == "en"
	var s: String = str(absi(v))
	var out: String = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "," if en else "."
		out += s[i]
	if en:
		return ("-" if v < 0 else "") + "¥" + out
	return ("-" if v < 0 else "") + out + " ¥"
