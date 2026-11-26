extends TestCase
## T-380: a busca global NAO acha os nomes antigos dos chefes (Ray/Ryū/Ryu, Reika sem sobrenome, Gen, Yuma, Kikuno, Tōdō/Todo,
## Shishido, os kanji antigos) nos arquivos de texto do projeto, fora da lista EXPLICITA de excecoes abaixo.
## Os dados (kanji dos personagens e rivais) tambem nao podem usar os kanji antigos 龍 e 源 sozinhos.

const ROOT := "res://../"
const EXT: Array[String] = ["gd", "tres", "tscn", "json", "csv", "md", "cfg", "gdshader", "py", "sh", "txt"]
const SKIP_DIRS: Array[String] = [".git", ".godot", "builds", "Personagens", "node_modules", "worktrees", "__pycache__", "renders", ".import"]
## Excecoes (caminho relativo a raiz; pasta termina em "/"). Cada uma com o motivo.
const EXCEPTIONS: Dictionary = {
	"docs/backup_campanha_2026-11/": "backup da campanha antiga (T-380)",
	".claude/coordenacao/": "LOG, QUADRO e pedidos: historico",
	"docs/DECISOES.md": "historico de decisoes", "docs/STATUS.md": "historico das tarefas", "docs/ROADMAP.md": "historico das tarefas",
	"docs/CONFERENCIA_MARCO.md": "historico das conferencias",
	"audio_src/": "biblioteca de vozes externa (nomes de vozes de terceiros)",
	"blender/scripts/lib/t232_": "'ryu' = dragao (tipo de arte da T-232), nao e o chefe",
	"game/scripts/data/id_aliases.gd": "tabela de aliases (ids antigos -> novos)",
	"tools/campaign_story_t380.py": "tabela de aliases da fonte e a regra do nome da Reika",
	"tools/gen_t370_data.py": "lista dos arquivos antigos que o gerador apaga",
	"tools/gen_t313_campaign.py": "lista das etapas antigas que o gerador apaga",
	"docs/REVISAO_JAPONES.md": "explica a troca de nomes (kanji e caminhoes)",
	"tools/revisao_japones_extra.md": "fonte da secao acima",
	"game/tests/test_old_names_t380.gd": "este teste",
	"game/tests/test_campaign_t380.gd": "teste dos aliases (save antigo)",
	"game/tests/test_paint_t337.gd": "save antigo de teste (alias)",
	"game/tests/test_t375_voices_rivals.gd": "dado antigo de teste (alias)",
}
const PATTERNS: Array[String] = [
	"Ryū|\\bRyu\\b|(?<!-)\\bRay\\b|[\"'&/]ryu[\"'./]|boss_ryu",
	"\\bReika\\b(?! Nakamura)",
	"\\bGen\\b|[\"'&/]gen[\"'./]",
	"\\bYuma\\b|[\"'&/]yuma[\"'./]",
	"[Kk]ikuno",
	"Tōdō|Tōdo|Todō|\\bTodo\\b(?=\\s*[A-Z.,;:!?)\"|]|\\s*$)|[\"'&/]todo[\"'./]",
	"[Ss]hishido",
	"(?<!中村)麗華|菊乃|藤堂|宍戸|月真",
]


var scanned: int = 0


func _excepted(rel: String) -> bool:
	for k in EXCEPTIONS:
		if rel.begins_with(String(k)):
			return true
	return false


func _walk(dir: String, rel: String, rx: RegEx, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		var r: String = rel + f
		if not f.get_extension() in EXT or _excepted(r):
			continue
		var txt: String = FileAccess.get_file_as_string(dir + f)
		scanned += 1
		if txt == "" or not rx.search(txt):
			continue
		var n: int = 0
		for line in txt.split("\n"):
			n += 1
			var m: RegExMatch = rx.search(line)
			if m != null:
				out.append("%s:%d: %s" % [r, n, m.get_string()])
	for d in DirAccess.get_directories_at(dir):
		if d in SKIP_DIRS or _excepted(rel + d + "/"):
			continue
		_walk(dir + d + "/", rel + d + "/", rx, out)


func test_global_search_finds_no_old_boss_name() -> void:
	var rx := RegEx.create_from_string("|".join(PATTERNS.map(func(p: String) -> String: return "(?:%s)" % p)))
	check(rx.is_valid(), "regex valida")
	var hits: Array[String] = []
	_walk(ProjectSettings.globalize_path(ROOT), "", rx, hits)
	check(scanned > 1000, "a busca leu os arquivos do projeto (%d)" % scanned)
	check_eq(hits.size(), 0, "nome antigo encontrado em: %s" % str(hits.slice(0, 12)))


func test_data_uses_the_new_names_and_kanji() -> void:
	var old_kanji: Array[String] = ["龍", "源", "麗華", "月真", "菊乃", "藤堂", "宍戸"]
	for c in CharacterRegistry.all():
		check(not c.kanji in old_kanji, "%s: kanji novo (%s)" % [c.id, c.kanji])
	for rv in RivalCatalog.all():
		check(not rv.kanji in old_kanji, "%s: kanji do rival" % rv.id)
	var names: Array[String] = []
	for id in ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]:
		names.append(RivalDef.shown_name(RivalCatalog.find(id)))
	check_eq(names, ["Daigo Tanaka", "Reika Nakamura", "Takeshi Mori", "Ren Kurogane", "Miyuki Kanzaki", "Renji Kuroda", "Daichi Shirogane"],
		"nomes na tela (i18n)")
	for old in ["ryu", "reika", "gen", "yuma", "kikuno", "todo", "shishido"]:
		check(not FileAccess.file_exists(ProjectSettings.globalize_path("res://data/characters/%s.tres" % old)), "arquivo antigo %s saiu" % old)
