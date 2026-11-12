extends TestCase
## T-362 fase 4: o tom dos textos da interface (docs/GLOSSARIO_TEXTOS.md). Sem frase de IA, sem exclamacao em aviso
## de sistema, sem simbolo que as fontes nao tem, termos fixos (ONLINE, embalo, prazo, viagem, pedir passagem).
## As falas dos personagens e as telas de ferramenta ficam de fora (tem voz propria / nao sao do jogador final).

const LANGS: Array[String] = ["pt-BR", "en"]
## Falas de personagem: exclamacao e giria sao do personagem.
const SPEECH: Array[String] = ["camp.", "rival.", "intro.player_line", "voice.", "mechanic."]
## Telas de ferramenta (Modo Criador, camera livre, testes).
const TOOLS: Array[String] = ["creator.", "freecam.", "voice_test.", "options.creator", "options.perf", "options.dev_unlock",
	"options.explorer"]
const BANNED: Dictionary = {
	"pt-BR": ["prepare-se", "incrível", "vamos lá", "tente novamente", "tente de novo", "parabéns", "bem-vindo", "uau"],
	"en": ["get ready", "awesome", "amazing", "let's go", "try again", "congratulations", "welcome to", "wow"],
}
## The only system text that may shout.
const MAY_SHOUT: Array[String] = ["hud.go"]


func _load(lang: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	return d if d is Dictionary else {}


func _starts(key: String, list: Array[String]) -> bool:
	for p in list:
		if key.begins_with(p):
			return true
	return false


func _words(v: String) -> String:
	var s: String = " " + v.to_lower() + " "
	for c in ["(", ")", ",", ".", ":", ";", "!", "?", "·"]:
		s = s.replace(c, " ")
	return s


func test_no_ai_phrases() -> void:
	for lang in LANGS:
		var d: Dictionary = _load(lang)
		check(d.size() > 1000, "%s carregado" % lang)
		for k in d:
			var v: String = String(d[k]).to_lower()
			check(not v.contains("!!"), "%s %s: exclamacao dupla" % [lang, k])
			if _starts(k, SPEECH):
				continue                               # a character may say "bora" / "let's go"
			for b in BANNED[lang]:
				check(not v.contains(b), "%s %s: frase proibida '%s'" % [lang, k, b])


func test_exclamation_only_in_speech() -> void:
	for lang in LANGS:
		var d: Dictionary = _load(lang)
		for k in d:
			if _starts(k, SPEECH) or _starts(k, TOOLS) or k in MAY_SHOUT:
				continue
			check(not String(d[k]).contains("!"), "%s %s: aviso de sistema com exclamacao (%s)" % [lang, k, d[k]])


func test_no_glyphs_the_fonts_lack() -> void:
	var rx := RegEx.new()
	rx.compile("[\\x{2190}-\\x{21ff}\\x{2600}-\\x{27bf}\\x{1F300}-\\x{1FAFF}]")
	for lang in LANGS:
		var d: Dictionary = _load(lang)
		for k in d:
			if _starts(k, TOOLS):
				continue
			check(rx.search(String(d[k])) == null, "%s %s: seta/emoji que a fonte nao desenha (%s)" % [lang, k, d[k]])


func test_fixed_terms() -> void:
	var pt: Dictionary = _load("pt-BR")
	check_eq(String(pt["menu.multiplayer"]), "ONLINE", "ONLINE no lugar de MULTIPLAYER")
	check_eq(String(pt["lobby.title"]), "ONLINE", "titulo da tela online")
	check_eq(String(pt["menu.settings"]), String(pt["menu.options"]), "OPCOES: a mesma palavra no menu e na pausa")
	check_eq(String(pt["hud.clock.run"]), "VIAGEM", "relogio: VIAGEM")
	check_eq(String(pt["hud.clock.left"]), "PRAZO", "relogio: PRAZO")
	for k in pt:
		if _starts(k, SPEECH) or _starts(k, TOOLS):
			continue
		var v: String = _words(String(pt[k]))
		check(not v.contains(" multiplayer "), "%s: 'multiplayer' (use ONLINE)" % k)
		check(not v.contains(" combo "), "%s: 'combo' (use embalo)" % k)
		check(not v.contains(" passing "), "%s: 'Passing' (use pedir passagem)" % k)
		check(not v.contains("docs/") and not v.contains("assets/") and not v.contains(" marco "), "%s: cita pasta ou pessoa" % k)


func test_short_texts_stay_short() -> void:
	var pt: Dictionary = _load("pt-BR")
	var en: Dictionary = _load("en")
	for k in ["race.paused", "race.resume", "race.rematch", "race.giveup", "race.review_controls", "menu.settings", "hud.go",
			"hud.timeout", "hud.curve_warn", "hud.curve_escape", "hud.clock.run", "hud.clock.left"]:
		check(String(pt[k]).length() <= 18, "pt %s cabe no botao/aviso (%d letras)" % [k, String(pt[k]).length()])
		check(String(en[k]).length() <= 18, "en %s cabe no botao/aviso (%d letras)" % [k, String(en[k]).length()])
	for k in ["hint.throttle", "hint.brake", "hint.steer", "hint.horn", "hint.camera"]:
		check(String(pt[k]).length() <= 8 and String(en[k]).length() <= 8, "%s: rotulo curto da dica" % k)
