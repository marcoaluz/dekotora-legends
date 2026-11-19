extends SceneTree
## T-276: writes docs/AUDIO_VOZES.md and docs/audio_vozes.csv from the voice data (game/data/voices/), so the
## texts to paste into ElevenLabs are always the ones the game shows. Headless:
##   godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd

const VoiceDocsT375 = preload("res://tools_dev/voice_docs_t375.gd")   # T-375: boss/rival voices, matrix, dialects
const TAG := {"G": "[shouting]", "G/F": "[angry]", "F": "[coldly]", "E": "[politely]", "D": "[mockingly]",
	"D/G": "[mockingly]", "D/F": "[sarcastic]", "R": "[sighs]", "R/G": "[frustrated]", "C": "[confident]", "G/C": "[excited]"}
const DIRECTION := {
	"G": "grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes",
	"G/F": "raiva contida que explode no fim, voz baixa e perigosa",
	"F": "frio e lento, ameaça falada quase sem subir o volume",
	"E": "educado na superfície, ironia no sorriso, ritmo calmo",
	"D": "deboche, risada no começo ou no fim, entonação cantada",
	"D/G": "deboche com irritação, quase rindo",
	"D/F": "deboche frio, pausa curta antes da pergunta",
	"R": "respeito ou derrota, suspiro, mais baixo e mais lento",
	"R/G": "frustração rápida, entre os dentes",
	"C": "confiante e firme, sorriso na voz, volume médio",
	"G/C": "empolgado, grito de guerra curto, cheio de energia",
}
const ARCH_NOTE := {
	"yankii": "yankii: arrasta as vogais, garganta, sem polidez",
	"educado": "educado frio: keigo impecável, nunca grita, a ofensa vem no tom",
	"debochado": "debochado: ri muito, provoca, ritmo rápido",
	"veterano": "veterano: firme e pausado, autoridade, nunca histérico",
	"durona": "durão/durona: voz que manda, projeta, confiante",
}
const BAND := {"young": "jovem", "adult": "adulto(a)", "old": "veterano(a)"}
## T-292: v3 tag per tone for the voices whose delivery differs from their archetype's (wins over the archetype rule).
const VOICE_TAGS := {
	"boss_m50": {"G": "[coldly]", "G/F": "[menacingly]", "F": "[menacingly]", "E": "[arrogantly]", "D": "[mockingly]",
		"D/G": "[arrogantly]", "D/F": "[arrogantly]", "R": "[coldly]", "R/G": "[coldly]", "C": "[arrogantly]", "G/C": "[menacingly]"},
	"leader_m35": {"G": "[coldly]", "G/F": "[coldly]", "F": "[coldly]", "E": "[calmly]", "D": "[coldly]", "D/G": "[coldly]",
		"D/F": "[coldly]", "R": "[quietly]", "R/G": "[quietly]", "C": "[calmly]", "G/C": "[firmly]"},
	"rookie_m18": {"F": "[determined]", "E": "[impatiently]", "R": "[frustrated]", "C": "[excited]"},
	"cool_f30": {"G": "[coldly]", "G/F": "[coldly]", "F": "[coldly]", "E": "[calmly]", "D": "[calmly]", "D/G": "[calmly]",
		"D/F": "[coldly]", "R": "[quietly]", "R/G": "[quietly]", "C": "[calmly]", "G/C": "[calmly]"},
	"fierce_f20": {"E": "[impatiently]"},
	# T-295: the voices that came from the ElevenLabs Voice Library (approved personas, eleven_v4)
	"yankii_m35": {"C": "[mockingly]", "E": "[impatiently]", "R": "[annoyed]"},
	"oyaji_m60": {"C": "[calmly]", "E": "[calmly]", "D/F": "[dryly]", "G/C": "[firmly]"},
	"reigi_m30": {"C": "[politely]"},
	"aniki_m40": {"G": "[gruffly]", "G/F": "[angrily]", "E": "[casually]", "D/G": "[gruffly]", "C": "[gruffly]",
		"G/C": "[gruffly]"},
	"anego_f30": {"E": "[casually]"},
	"gentle_f18": {"G": "[timidly]", "G/F": "[nervously]", "F": "[softly]", "E": "[shyly]", "D": "[softly]", "D/G": "[softly]",
		"D/F": "[softly]", "R": "[sadly]", "R/G": "[sadly]", "C": "[shyly]", "G/C": "[nervously]"},
}
## T-295: tag of one line of one voice (wins over VOICE_TAGS; the approved T-294 samples used these).
const LINE_TAGS := {
	"yankii_m35": {"30": "[laughs]"},
	"oyaji_m60": {"30": "[warmly]"},
	"aniki_m40": {"17": "[chuckles]"},
	"anego_f30": {"30": "[laughs]"},
	"boss_m50": {"01": "[menacingly]", "30": "[coldly]"},
}
## T-292: voices whose register differs from their archetype's (same line ids, own text in VoiceDef.overrides).
const VOICE_NOTE := {
	"boss_m50": "vilão sombrio: grave, lento e arrogante (ore/kisama, sem keigo), ameaça sem gritar, risada curta de desprezo",
	"leader_m35": "líder frio: monótono, frases curtas, autoridade, nunca grita",
	"rookie_m18": "novato teimoso: grita com garra e energia, determinado, menos vulgar que o yankii",
	"cool_f30": "serena e fria: calma, séria, fala baixa e por igual, pouca emoção",
	"fierce_f20": "brava e decidida: direta, explode na raiva, fala de garota jovem",
	"gentle_f18": "tímida e gentil: keigo simples, voz baixa, hesita (gaguejo leve), nunca grita de verdade",
	"yankii_m35": "yankii rouco: grave, arrasta as vogais, enrola o R (gorā), deboche",
	"oyaji_m60": "veterano: fala de velho (washi, -ja, -nō, -wai), calmo e firme, chama os outros de wakazō",
	"aniki_m40": "caminhoneiro de Osaka: kansai-ben (-ya, -nen, ōkini, honma), voz grossa, ri alto",
	"anego_f30": "irmã mais velha do comboio: manda (anta, -kai, -sa, choito), ri alto",
}


func _initialize() -> void:
	var root: String = ProjectSettings.globalize_path("res://").path_join("..")
	var md: PackedStringArray = []
	var csv: PackedStringArray = ["id_fala,voz,genero,idade,arquetipo,onda,texto_elevenlabs,japones,romaji,legenda_pt,tom,duracao_alvo_s,arquivo"]
	md.append("# AUDIO_VOZES — vozes dos rivais e do jogador (T-276)\n")
	md.append("> Vozes sem áudio ficam fora da lista do jogador e dos bots desde a T-461. Lista: `docs/VOZES_FALTANDO.md`.\n")
	md.append("> Gerado por `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd` a partir de `game/data/voices/`")
	md.append("> (textos em `tools/gen_voice_data_t276.py`). Não edite à mão: mude o gerador e rode os dois de novo. Planilha: `docs/audio_vozes.csv`.\n")
	md.append("## Como gerar no ElevenLabs\n")
	md.append("- **Todas as vozes falam JAPONÊS.** Crie cada voz em *Voice Design* colando o prompt em inglês da seção da voz (idioma japonês), gere 3 prévias e fique com a que mais bate com o timbre descrito. Os timbres foram escolhidos para serem bem diferentes entre si.")
	md.append("- Modelo: o mais expressivo da conta (ex.: **Eleven v3**, que aceita as marcações entre colchetes como `[shouting]`, `[laughs]`). Em modelo sem marcação, cole só o japonês (coluna *Japonês*) e baixe *Stability* / suba *Style*.")
	md.append("- Gere cada fala 2–3 vezes e fique com a melhor. **Duração alvo 0,6 a 2,5 s** (coluna *Dur.*): corte o silêncio do começo e do fim.")
	md.append("- Depois de gerar ou trocar um arquivo, rode `python tools/gen_voices.py --durations` (T-280): mede a duração REAL de cada .ogg e grava nos dados (`VoiceDef.audio_durations`). O diretor de falas segura o canal pelo maior entre o alvo e o real, para uma fala nunca tocar em cima da outra. Na coluna *Dur.*, \"real\" é o arquivo que está no jogo.")
	md.append("- Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg` (ex.: `yankii_m35/yankii_m35_01.ogg`). `.mp3` e `.wav` com o mesmo nome também funcionam. Mono, 44,1 ou 48 kHz, pico em −1 dBFS, volume parecido entre as falas.")
	md.append("- O jogo funciona sem os arquivos: a legenda aparece e nada toca. Arquivo novo vale depois de abrir o editor uma vez (ou `godot --headless --path game --import`).")
	md.append("- Sem ofensa a raça, etnia, religião ou grupo; nada de palavrão extremo. Na Google Play, declarar linguagem agressiva.\n")
	md.append("## Papéis das vozes (T-375)\n")
	md.append("- **Vozes de JOGADOR** (`uso = jogador`): as %d vozes abaixo (T-276 a T-295), com as falas e os áudios de hoje, intactos. São as vozes que o jogador escolhe para o próprio personagem (Kaito/Aiko) na garagem. Ficam em `game/data/voices/voices/<id>.tres` (fonte: `tools/gen_voice_data_t276.py`)." % VoiceBank.voice_ids().size())
	md.append("- **Vozes de CHEFE** (`uso = chefe`, %d, uma exclusiva por chefe, T-394): a voz REAL que o Marco criou no ElevenLabs para cada chefe (amostra na pasta do personagem), cada uma com as suas **falas novas em japonês** (seção \"As 7 vozes dos chefes\" no fim deste arquivo; fonte: `tools/gen_vozes_chefes_t394.py` e `tools/falas_chefes_t394.py`). Na corrida o chefe fala só as falas dele. Ficam em `game/data/voices/<id>/voz.tres` + `falas.tres`." % VoiceBank.ids_of("chefe").size())
	md.append("- **Vozes de RIVAL comum** (`uso = rival`, %d, podem ser repartidas): **PROVISÓRIAS, aguardando o Marco** (seções ⏳; fonte: `tools/gen_voices_t375.py`). Os 3 rivais comuns ainda usam vozes de jogador (permitido)." % VoiceBank.ids_of("rival").size())
	md.append("- Pós-processamento por voz (`fx_pitch` = AudioEffectPitchShift, `fx_speed` = velocidade): no máximo ±10%% para não soar artificial. Matriz \"quem é diferente de quem\" no fim do arquivo. Dialetos: `docs/REVISAO_JAPONES.md`.\n")
	md.append("## Vozes\n")
	md.append("| Voz (id) | Gênero | Idade | Arquétipo | Leva | Quem usa |")
	md.append("| --- | --- | --- | --- | --- | --- |")
	var ids: Array[String] = VoiceBank.voice_ids()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var va: VoiceDef = VoiceBank.voice(a)
		var vb: VoiceDef = VoiceBank.voice(b)
		return [va.wave, a] < [vb.wave, b])
	for vid in ids:
		var v: VoiceDef = VoiceBank.voice(vid)
		var who: String = VoiceCast.users_text(vid)
		md.append("| `%s` | %s | %d (%s) | %s | %s | %s |" % [vid, "masculina" if v.gender == "m" else "feminina", v.age, BAND[v.age_band],
			v.archetype, "**1 (gerar primeiro)**" if v.wave == 1 else str(v.wave),
			"jogador (garagem), bots por sorteio" + (" · hoje também (provisório): " + who if who != "" else "")])
	md.append("\nLeva 1 = 3 vozes × 24 falas = 72 arquivos. As outras vozes ficam prontas nos dados (legenda) e entram quando forem geradas. Leva 3 (T-292) = 6 vozes originais de tom dramático (vilão, líder, novato, serena, brava, tímida), cada uma com o próprio jeito de falar as mesmas falas; por enquanto só 3 amostras por voz.\n")
	for vid in ids:
		_voice_section(vid, md, csv)
	_bank(md)
	var csv2: PackedStringArray = ["voz,uso,status,genero,idade,tom,ritmo,dialeto,id_fala,japones,romaji,legenda_pt,duracao_alvo_s,arquivo,provisorio"]
	VoiceDocsT375.sections(md, csv2)
	_write(root.path_join("docs/AUDIO_VOZES.md"), "\n".join(md) + "\n")
	_write(root.path_join("docs/audio_vozes.csv"), "\n".join(csv) + "\n")
	_write(root.path_join("docs/audio_vozes_t375.csv"), "\n".join(csv2) + "\n")
	_write(root.path_join("docs/REVISAO_JAPONES.md"), VoiceDocsT375.review_doc())
	print("T276_DOCS vozes=%d linhas_csv=%d t375_vozes=%d t375_csv=%d" % [ids.size(), csv.size() - 1,
		VoiceBank.all_ids().size() - ids.size(), csv2.size() - 1])
	quit(0)


func _voice_section(vid: String, md: PackedStringArray, csv: PackedStringArray) -> void:
	var v: VoiceDef = VoiceBank.voice(vid)
	md.append("## `%s` — %s, %s, %d anos%s\n" % [vid, v.archetype, "homem" if v.gender == "m" else "mulher", v.age, " (LEVA 1)" if v.wave == 1 else (" (LEVA 3, T-292: só amostras)" if v.wave == 3 else "")])
	md.append("- **Timbre:** %s" % v.timbre_pt)
	if v.design_prompt.begins_with("Voice Library"):   # T-295: another person, from the ElevenLabs Voice Library
		md.append("- **Origem:** %s Gerar com `python tools/gen_voices.py --voice %s` (modelo eleven_v4)." % [v.design_prompt, v.id])
	else:
		md.append("- **Voice Design (colar no ElevenLabs):** `%s`" % v.design_prompt)
	md.append("- **Direção geral:** %s. Provocação padrão do botão: fala %s.\n" % [VOICE_NOTE.get(vid, ARCH_NOTE[v.archetype]), v.default_taunt])
	md.append("| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for lid in v.lines:
		var l: VoiceLineDef = VoiceBank.line(lid)
		var tx: Dictionary = VoiceBank.text(vid, lid)
		var paste: String = "%s %s" % [_tag(v, l), String(tx["ja"])]
		var dir: String = String(DIRECTION.get(l.tone, ""))
		if VOICE_NOTE.has(vid):   # T-292: the voice's own manner wins over the shared tone direction
			dir = "no jeito da voz (%s): %s" % [String(VOICE_NOTE[vid]).get_slice(":", 0), _tag(v, l)]
		var file: String = "%s_%s.ogg" % [vid, lid]
		var dur_txt: String = "%.1f s" % float(tx["duration"])
		if v.audio_durations.has(lid):
			dur_txt += " (real %.2f)" % float(v.audio_durations[lid])
		md.append("| `%s` | %s | %s | %s | %s | %s | %s | %s |" % [file, paste, String(tx["ja"]), String(tx["romaji"]), String(tx["pt"]),
			l.tone, dur_txt, dir])
		csv.append(",".join(PackedStringArray([lid, vid, v.gender, str(v.age), v.archetype, str(v.wave), _q(paste), _q(String(tx["ja"])),
			_q(String(tx["romaji"])), _q(String(tx["pt"])), l.tone, "%.1f" % float(tx["duration"]), VoiceBank.file_name(vid, lid)])))
	md.append("")


## ElevenLabs v3 tag for this voice and line (the archetype changes how a tone is said).
func _tag(v: VoiceDef, l: VoiceLineDef) -> String:
	var t: String = String(TAG.get(l.tone, ""))
	match v.archetype:
		"educado":
			if l.tone.begins_with("G"):
				t = "[coldly]"
			elif l.tone.begins_with("D"):
				t = "[sarcastic]"
		"veterano":
			if l.tone == "G" or l.tone == "G/F":
				t = "[firmly]"
		"debochado":
			if l.tone.begins_with("D") or l.tone == "C":
				t = "[laughs] " + t
	var own: Dictionary = VOICE_TAGS.get(v.id, {})
	if own.has(l.tone):
		t = String(own[l.tone])
	var line_own: Dictionary = LINE_TAGS.get(v.id, {})
	if line_own.has(l.id):
		t = String(line_own[l.id])
	if l.id == "16" and not t.contains("[laughs]"):
		t = "[laughs] " + t
	return t


func _bank(md: PackedStringArray) -> void:
	md.append("## Banco de falas (30)\n")
	md.append("Tons: G grito, F frio, E educado irônico, D deboche, R respeito/derrota, C confiante. *Forte* = some com a opção \"Falas fortes\" desligada.")
	md.append("Texto feminino = registro de mulher durona (atashi, imperativo -na, finais wa/yo); a voz educada fala tudo em keigo.\n")
	md.append("| # | Japonês (masc.) | Japonês (fem.) | Português | Tom | Forte | Gatilhos | Quando toca |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for lid in VoiceBank.line_ids():
		var l: VoiceLineDef = VoiceBank.line(lid)
		md.append("| %s | %s (%s) | %s | %s | %s | %s | %s | %s |" % [lid, l.ja, l.romaji, ("%s (%s)" % [l.ja_f, l.romaji_f]) if l.ja_f != "" else "=",
			l.pt, l.tone, "sim" if l.strong else "não", ", ".join(l.triggers), l.when_pt])
	md.append("\nGatilhos (quando o rival fala): `behind_close` logo atrás na mesma faixa · `blocked_traffic` preso atrás de carro · `cut_suffered` levou fechada · `front_braking` o da frente freou forte · `crash_suffered` bateram na traseira dele · `crash_side` batida de lado · `crash_given` ele bateu de frente em alguém · `traffic_hit` bateu no trânsito · `heavy_damage` quebrou peça · `rival_crash` outro bateu perto · `overtake` ultrapassou · `overtaken` foi ultrapassado · `lead_pressured` lidera com alguém colado · `lead_comfortable` lidera folgado · `pressing` lado a lado · `target_slow` o outro perdeu velocidade · `given_way` o jogador abriu passagem · `boost` Passing · `duel_start` início do duelo · `win`/`lose` fim · `provoked` revide ao botão de voz do jogador.")


func _users() -> Dictionary:
	var out: Dictionary = {"yankii_m35": "jogador (padrão)"}
	for r in RivalCatalog.all():                        # T-314: one folder per rival
		if r != null and r.voice != "":
			out[r.voice] = (String(out[r.voice]) + ", " if out.has(r.voice) else "") + "rival %s" % r.display_name
	return out


static func _q(s: String) -> String:
	return "\"" + s.replace("\"", "\"\"") + "\""


static func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
