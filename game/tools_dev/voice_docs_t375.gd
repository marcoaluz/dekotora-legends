extends RefCounted
## T-375: the parts of docs/AUDIO_VOZES.md about the boss and rival voices (PROVISIONAL blocks, one per voice), the
## matrix "quem é diferente de quem", the cast warnings, docs/audio_vozes_t375.csv and docs/REVISAO_JAPONES.md.
## Called by tools_dev/gen_voice_docs_t276.gd (do not edit the docs by hand).

const VoiceDocsT394 = preload("res://tools_dev/voice_docs_t394.gd")   # T-394: the 7 boss voices and their own lines
const VoiceDocsT606 = preload("res://tools_dev/voice_docs_t606.gd")   # T-606: the voices of the dispute

const BAND := {"young": "jovem", "adult": "adulto(a)", "old": "veterano(a)"}
const PITCH := {"grave": "grave", "medio": "médio", "agudo": "agudo"}
const RHYTHM := {"lento": "lento", "medio": "médio", "rapido": "rápido"}
const DIALECT := {"padrao": "padrão (Tóquio)", "kansai": "Kansai (Osaka)", "kyoto": "Kyoto (kyō-kotoba)", "hiroshima": "Hiroshima",
	"tohoku": "Tōhoku", "hakata": "Hakata (Fukuoka)", "nagoya": "Nagoya"}
const USO := {"jogador": "jogador", "chefe": "chefe", "rival": "rival comum"}
const BOSS_LINE := {
	"boss_intro": ["entrada (abertura do duelo)", "2,0–3,5 s", "apresenta-se e provoca; o tom da voz no máximo, sem gritar o tempo todo"],
	"boss_defeat": ["derrota (resultado: o jogador venceu)", "1,5–3,0 s", "raiva que vira respeito; mais baixo no fim"],
	"boss_win": ["vitória (resultado: o jogador perdeu)", "1,0–2,5 s", "deboche ou desprezo curto, no jeito da voz"],
}
const ISSUE := {
	"boss_no_voice": "chefe %s ainda SEM voz",
	"boss_provisional": "chefe %s usa a voz de jogador `%s` (provisório até o Marco dizer qual voz é dele)",
	"boss_shared": "voz de chefe repetida: %s usam `%s`",
	"voice_missing": "%s aponta para a voz `%s`, que não existe",
	"mismatch": "%s: o personagem e o rival estão com vozes diferentes (a corrida usa a do rival, `%s`)",
	"rival_provisional": "rival %s usa a voz de jogador `%s` (permitido; provisório)",
}


static func _g(v: VoiceDef) -> String:
	return "homem" if v.gender == "m" else "mulher"


static func sections(md: PackedStringArray, csv: PackedStringArray) -> void:
	md.append("")
	VoiceDocsT394.boss_section(md, csv)                       # T-394: the bosses are no longer drafts
	VoiceDocsT606.audio_section(md)                           # T-606: the 13 dispute triggers and the 64 new boss lines
	md.append("## ⏳ Vozes de rival comum — PROVISÓRIO (aguardando o Marco)\n")
	md.append("Tudo nesta parte é **rascunho**: o Marco vai ajustar os áudios e dizer qual voz é de quem; só então as falas próprias de cada voz serão escritas (com o registro e o dialeto dela). Até lá:")
	md.append("- \"Pensada para\" é só o personagem que inspirou a descrição, **não** é atribuição. Quem decide é o seletor de voz da ficha (Modo Criador).")
	md.append("- O perfil usa o **texto base** do banco de 30 falas (prompt 18; o arquétipo educado usa o keigo que já existia). Textos e arquivos de cada fala: `docs/audio_vozes_t375.csv`.")
	md.append("- Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg` (também vale `<voz>/<fala>.ogg`). Sem arquivo = legenda sem som, nunca erro.\n")
	for u in ["chefe", "rival"]:
		var ids: Array[String] = VoiceBank.ids_of(u).filter(func(x: String) -> bool: return not VoiceBank.has_own(x))
		if ids.is_empty():
			continue
		md.append("### %s\n" % ("Chefes ainda sem voz escolhida" if u == "chefe" else "Banco dos rivais comuns (podem repartir)"))
		for vid in ids:
			_block(vid, md, csv)
	_matrix(md)
	_warnings(md)


static func _block(vid: String, md: PackedStringArray, csv: PackedStringArray) -> void:
	var v: VoiceDef = VoiceBank.voice(vid)
	var sug: CharacterDef = CharacterRegistry.find(v.suggested_for) if v.suggested_for != "" else null
	var who: String = VoiceCast.users_text(vid)
	md.append("#### ⏳ `%s` — PROVISÓRIO · voz de %s · %s, %d anos\n" % [vid, USO[v.uso], _g(v), v.age])
	md.append("- **Estado:** %s. %sQuem usa hoje: %s." % ["aguardando o Marco" if v.waiting() else "pronta",
		("Pensada para: %s (sugestão, não é atribuição). " % sug.display_name) if sug != null else "", who if who != "" else "ninguém"])
	md.append("- **Voice Design (colar no ElevenLabs, idioma japonês):** `%s`" % v.design_prompt)
	md.append("- **Descrição em português:** %s" % v.design_pt)
	md.append("- **Faixa:** idade %d (%s) · tom %s · ritmo %s · dialeto %s · arquétipo %s" % [v.age, BAND.get(v.age_band, v.age_band),
		PITCH.get(v.pitch, v.pitch), RHYTHM.get(v.rhythm, v.rhythm), DIALECT.get(v.dialect, v.dialect), v.archetype])
	md.append("- **Pós-processamento no jogo:** pitch %s · velocidade %s (no máximo ±10%%)" % [_n(v.pitch_scale()), _n(v.speed())])
	md.append("- **Direção de interpretação:** %s. Duração-alvo das falas do banco: 0,6 a 2,5 s." % v.direction_pt)
	if v.dialect != "padrao":
		md.append("- **Dialeto:** as falas próprias desta voz precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).")
	if not v.exclusive_lines.is_empty():
		md.append("")
		md.append("| Fala exclusiva | Arquivo | Texto (japonês · romaji · português) | Duração-alvo | Direção |")
		md.append("| --- | --- | --- | --- | --- |")
		for k in VoiceBank.BOSS_LINES:
			if not v.exclusive_lines.has(k):
				continue
			var tx: Dictionary = VoiceBank.text(vid, k)
			var said: String = "%s · %s · %s" % [tx["ja"], tx["romaji"], tx["pt"]] if VoiceBank.has_text(vid, k) else "*a escrever (aguardando o Marco)*"
			md.append("| %s | `%s` | %s | %s | %s |" % [BOSS_LINE[k][0], VoiceBank.file_name(vid, k), said, BOSS_LINE[k][1], BOSS_LINE[k][2]])
			csv.append(_row(v, k, tx, "1"))
	md.append("")
	md.append("- **Perfil (%d falas do banco, texto base provisório):** %s\n" % [v.lines.size(), ", ".join(v.lines)])
	for lid in v.lines:
		csv.append(_row(v, lid, VoiceBank.text(vid, lid), "1"))


static func _row(v: VoiceDef, lid: String, tx: Dictionary, prov: String) -> String:
	return ",".join(PackedStringArray([v.id, v.uso, v.status, v.gender, str(v.age), v.pitch, v.rhythm, v.dialect, lid, _q(String(tx.get("ja", ""))),
		_q(String(tx.get("romaji", ""))), _q(String(tx.get("pt", ""))), "%.1f" % float(tx.get("duration", 0.0)), VoiceBank.file_name(v.id, lid), prov]))


static func _matrix(md: PackedStringArray) -> void:
	md.append("## Matriz: quem é diferente de quem (todas as vozes)\n")
	md.append("Tom = grave/médio/agudo **para o gênero**. \"Parecidas\" = mesmo gênero, mesmo arquétipo e mesma faixa de tom (a tela Banco de vozes destaca em amarelo; voz de chefe usada por mais de um aparece em vermelho). ⏳ = provisória.\n")
	md.append("| Voz | Papel | Gênero | Idade | Faixa | Tom | Ritmo | Dialeto | Arquétipo | Parecidas | Quem usa |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	for r in VoiceCast.matrix():
		var sim: Array = r["similar"]
		md.append("| %s`%s` | %s | %s | %d | %s | %s | %s | %s | %s | %s | %s |" % ["⏳ " if String(r["status"]) == "aguardando" else "", r["id"],
			USO.get(r["uso"], r["uso"]), "M" if String(r["gender"]) == "m" else "F", int(r["age"]), BAND.get(r["band"], r["band"]),
			PITCH.get(r["pitch"], r["pitch"]), RHYTHM.get(r["rhythm"], r["rhythm"]), DIALECT.get(r["dialect"], r["dialect"]), r["archetype"],
			", ".join(sim.map(func(s: Variant) -> String: return "`%s`" % s)) if not sim.is_empty() else "—",
			String(r["users"]) if String(r["users"]) != "" else "—"])
	md.append("")


static func _warnings(md: PackedStringArray) -> void:
	md.append("## Quem usa cada voz hoje: avisos do elenco (provisório)\n")
	var iss: Array = VoiceCast.issues()
	if iss.is_empty():
		md.append("Nenhum aviso.\n")
		return
	for i in iss:
		md.append("- " + String(ISSUE.get(String(i["code"]), "%s %s")) % [String(i.get("name", i["who"])), String(i["voice"])])
	md.append("")


static func review_doc() -> String:
	var L: PackedStringArray = []
	L.append("# Revisão do japonês por nativo (T-375)\n")
	L.append("> Gerado por `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd`. Não edite à mão: as falas vêm de")
	L.append("> `tools/gen_voice_data_t276.py` (vozes de jogador) e `tools/gen_voices_t375.py` (vozes de chefe/rival, provisórias).\n")
	L.append("Tudo o que é **dialeto** (fala regional) está aqui para o revisor nativo conferir. Coluna *OK* = o revisor marca. A fala de papel (\"fala de velho\", gíria yankii, \"-ssu\" de calouro) não é dialeto regional, mas está na seção 3 para conferir também.\n")
	L.append("## 1. Falas em dialeto que já estão no jogo\n")
	var any: bool = false
	for vid in VoiceBank.all_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		if v.dialect == "padrao" or v.waiting() or VoiceBank.has_own(vid):   # T-394: own lines are in section 4
			continue
		any = true
		L.append("### `%s` — %s (voz de %s)\n" % [vid, DIALECT.get(v.dialect, v.dialect), USO[v.uso]])
		L.append("| Fala | Japonês | Romaji | Português | OK |")
		L.append("| --- | --- | --- | --- | --- |")
		for lid in v.lines:
			var tx: Dictionary = VoiceBank.text(vid, lid)
			L.append("| %s | %s | %s | %s | [ ] |" % [lid, tx["ja"], tx["romaji"], tx["pt"]])
		L.append("")
	if not any:
		L.append("Nenhuma.\n")
	L.append("## 2. Vozes provisórias com dialeto planejado (falas ainda a escrever)\n")
	L.append("Quando o Marco disser qual voz é de quem, as falas próprias destas vozes serão escritas no dialeto e entram na tabela 1.\n")
	L.append("| Voz | Papel | Dialeto planejado | Pensada para | Observação |")
	L.append("| --- | --- | --- | --- | --- |")
	for vid in VoiceBank.all_ids():
		var v2: VoiceDef = VoiceBank.voice(vid)
		if v2.dialect == "padrao" or not v2.waiting():
			continue
		var c: CharacterDef = CharacterRegistry.find(v2.suggested_for) if v2.suggested_for != "" else null
		L.append("| `%s` | %s | %s | %s | %s |" % [vid, USO[v2.uso], DIALECT.get(v2.dialect, v2.dialect), c.display_name if c != null else "—", v2.direction_pt])
	L.append("")
	L.append("## 3. Fala de papel (não regional) para conferir\n")
	L.append("| Voz | Jeito de falar |")
	L.append("| --- | --- |")
	for row in [["oyaji_m60", "fala de velho (washi, -ja, -nō, -wai)"], ["yankii_m35", "gíria yankii de Kantō (gorā, vogais arrastadas)"],
			["rookie_m18", "calouro (-ssu, senpai)"], ["anego_f30", "irmã mais velha (anta, -kai, choito)"], ["boss_m50", "vilão arrogante (ore, kisama)"]]:
		L.append("| `%s` | %s |" % row)
	L.append("")
	L.append(VoiceDocsT394.review_section())                 # T-394: the new lines of the 7 bosses (pending native review)
	L.append(VoiceDocsT606.review_section())                 # T-606: the dispute lines (section 5)
	var extra: String = ProjectSettings.globalize_path("res://../tools/revisao_japones_extra.md")   # T-380: T-362 rules + kanji of the bosses
	if FileAccess.file_exists(extra):
		L.append("\n" + FileAccess.get_file_as_string(extra))
	return "\n".join(L) + "\n"


static func _n(x: float) -> String:
	return ("%.2f" % x).replace(".", ",")


static func _q(s: String) -> String:
	return "\"" + s.replace("\"", "\"\"") + "\""
