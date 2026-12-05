extends RefCounted
## T-394: the part of docs/AUDIO_VOZES.md about the 7 BOSS voices (the real ElevenLabs voices Marco chose, one per boss)
## and their own lines: what to paste in ElevenLabs, the file name, the acting direction, the table "quem é diferente de
## quem" (age x low/high x pace x energy, with the numbers measured on the samples) and section 4 of
## docs/REVISAO_JAPONES.md (every new Japanese line, pending a native speaker). Called by tools_dev/voice_docs_t375.gd.

const PITCH := {"grave": "grave", "medio": "médio", "agudo": "agudo"}
const RHYTHM := {"lento": "lento", "medio": "médio", "rapido": "rápido"}
const ENERGY := {"baixa": "baixa", "media": "média", "alta": "alta"}
const DIALECT := {"padrao": "padrão (Tóquio)", "kansai": "Kansai (Osaka)", "kyoto": "Kyoto (kyō-kotoba leve)"}
const SIT := {"intro": "entrada", "taunt": "provocação", "boost": "acelerada", "pass": "ultrapassou", "passed": "foi ultrapassado",
	"hit": "dano/batida", "win": "vitória dele", "lose": "derrota dele", "rematch": "REVANCHE (abertura)", "final": "ÚLTIMO CHEFE (abertura)"}


static func _char(v: VoiceDef) -> CharacterDef:
	return CharacterRegistry.find(v.suggested_for) if v.suggested_for != "" else null


static func _folder(v: VoiceDef) -> String:
	return v.sample_path.get_base_dir().get_file()


static func _n(x: float, d: int = 2) -> String:
	return (("%." + str(d) + "f") % x).replace(".", ",")


static func boss_section(md: PackedStringArray, csv: PackedStringArray) -> void:
	var ids: Array[String] = VoiceBank.ids_of("chefe").filter(func(x: String) -> bool: return VoiceBank.has_own(x))
	if ids.is_empty():
		return
	md.append("## As 7 vozes dos chefes e as falas novas (T-394)\n")
	md.append("Cada chefe tem **uma voz exclusiva**: a voz que o Marco criou no ElevenLabs (o mp3 de amostra está na pasta do personagem). As falas abaixo são **novas e só dele** (japonês, com romaji e legenda), escritas pela personalidade da pasta, pelo enredo da Campanha e pelos temas das músicas. Todo japonês está **pendente de revisão de nativo** (`docs/REVISAO_JAPONES.md`, seção 4). Planilha: `docs/audio_falas_chefes_t394.csv` (id, voz, texto, gatilho, arquivo).\n")
	md.append("### Como gravar e colocar no jogo (o Marco)\n")
	md.append("1. No ElevenLabs, escolha a voz do chefe pelo **nome exato** (coluna da tabela abaixo) e o modelo **Eleven v3**. Cole o **Texto para colar** de cada fala (a marcação entre colchetes é a interpretação; em modelo sem marcação cole só o japonês). Gere 2–3 vezes e fique com a melhor (0,6 a 2,5 s).")
	md.append("2. Baixe o mp3 e salve com o **nome do arquivo** da tabela na pasta `voz/` do personagem: `docs/Personagens/<Nome - Apelido>/voz/<id>.mp3` (ex.: `docs/Personagens/Takeshi Mori - Gordinho/voz/intro_1.mp3`). Pode ter texto depois de um espaço: `intro_1 entrada.mp3`.")
	md.append("3. Na raiz do projeto: `python -I tools/importar_vozes_personagem.py` (só mostra) e depois `python -I tools/importar_vozes_personagem.py --aplicar` (converte, grava as durações e marca a voz como pronta). Detalhes: `docs/VOZES_POR_PERSONAGEM.md`.")
	md.append("4. Sem o arquivo nada quebra: a legenda aparece e não toca som (o editor mostra \"sem áudio ainda\" em cinza).\n")
	md.append("Quando cada fala toca: **entrada** = abertura do duelo no 1º encontro; **revanche** = abertura do 2º encontro (fases 6 a 10, caminhão nível 2); **último chefe** = abertura das fases 11 e 12 (Renji Kuroda e Daichi Shirogane, nível único); as outras tocam durante a corrida pelos gatilhos da coluna *Gatilho* (mesmos gatilhos do banco de 30 falas, ver \"Banco de falas\" acima). Na corrida o chefe fala **só as falas dele** (o perfil de 24 falas do banco fica de reserva).\n")
	_diff_table(md, ids)
	for vid in ids:
		_block(vid, md, csv)


static func _diff_table(md: PackedStringArray, ids: Array[String]) -> void:
	md.append("### Quem é diferente de quem (as 7 vozes de chefe)\n")
	md.append("Medido nas amostras do ElevenLabs por `tools/analisar_amostras_vozes_t394.py` (Blender + numpy): **altura** = mediana da frequência da voz (Hz); **melodia** = quanto a voz sobe e desce (semitons entre os 10% mais graves e os 10% mais agudos); **ritmo** = picos de energia por segundo de fala (≈ sílabas/s). Tom grave/médio/agudo é relativo ao gênero. **Pós** = pós-processamento do jogo (altura × velocidade, no máximo ±10%). Idade = aparente (pelo nome da voz e pelo timbre).\n")
	md.append("| Voz | Chefe | Nome no ElevenLabs | Gênero | Idade | Tom | Ritmo | Energia | Altura (Hz) | Melodia (st) | Sílabas/s | Pós (altura × vel.) | Parecida no original | Parecida no jogo |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	for vid in ids:
		var v: VoiceDef = VoiceBank.voice(vid)
		var c: CharacterDef = _char(v)
		var raw: Array[String] = VoiceCast.similar_raw(vid)
		var game: Array[String] = VoiceCast.similar(vid)
		md.append("| `%s` | %s | `%s` | %s | ~%d | %s | %s | %s | %s | %s | %s | %s × %s | %s | %s |" % [vid, c.display_name if c != null else "—",
			v.elevenlabs_name, "M" if v.gender == "m" else "F", v.age, PITCH.get(v.pitch, v.pitch), RHYTHM.get(v.rhythm, v.rhythm),
			ENERGY.get(v.energy, v.energy), _n(float(v.measured.get("f0_hz", 0.0)), 0), _n(float(v.measured.get("f0_range_st", 0.0)), 1),
			_n(float(v.measured.get("syll_s", 0.0)), 2), _n(v.pitch_scale()), _n(v.speed()),
			", ".join(raw.map(func(x: String) -> String: return "`%s`" % x)) if not raw.is_empty() else "—",
			", ".join(game.map(func(x: String) -> String: return "`%s`" % x)) if not game.is_empty() else "—"])
	md.append("")
	md.append("Leitura: **Daigo e Ren** são as duas vozes mais parecidas no original (homens jovens, agudos, rápidos e cheios de melodia) e **Takeshi e Daichi** quase têm a mesma altura. O jogo separa os pares com o pós-processamento (Daigo 4% mais grave, Ren 4% mais agudo; Takeshi 3% mais agudo, Daichi 5% mais grave e 7% mais lento) e com a interpretação (Daigo grita em kansai-ben, Ren ri e canta; Takeshi é bonachão, Daichi quase sussurra). **Renji e Daichi** têm altura parecida, mas o Renji é quase monótono (melodia 6,9 st) e o Daichi desce fundo no fim das frases (13,7 st). Se o Marco preferir a voz sem ajuste, é só pôr `fx_pitch`/`fx_speed` = 1,0 na tabela de `tools/gen_vozes_chefes_t394.py` e rodar de novo.\n")


static func _block(vid: String, md: PackedStringArray, csv: PackedStringArray) -> void:
	var v: VoiceDef = VoiceBank.voice(vid)
	var c: CharacterDef = _char(v)
	var own: VoiceLinesDef = VoiceBank.own(vid)
	var with_audio: int = 0
	for l in own.lines:
		if VoiceBank.audio_path(vid, (l as VoiceOwnLine).id) != "":
			with_audio += 1
	md.append("### `%s` — %s (%s) · voz `%s`\n" % [vid, c.display_name if c != null else "?", c.nickname if c != null else "", v.elevenlabs_name])
	md.append("- **Estado:** %s · %d falas novas · %d com áudio no jogo. Quem usa: %s." % ["pronta (áudio importado)" if v.status == "pronta" else "escolhida pelo Marco, falas escritas, áudio a gravar",
		own.lines.size(), with_audio, VoiceCast.users_text(vid) if VoiceCast.users_text(vid) != "" else "ninguém"])
	md.append("- **Voz no ElevenLabs:** `%s` · amostra: `%s`." % [v.elevenlabs_name, v.sample_path])
	md.append("- **Descrição curta:** %s" % v.timbre_pt)
	md.append("- **Faixa:** idade aparente ~%d · tom %s · ritmo %s · energia %s · fala %s." % [v.age, PITCH.get(v.pitch, v.pitch), RHYTHM.get(v.rhythm, v.rhythm),
		ENERGY.get(v.energy, v.energy), DIALECT.get(v.dialect, v.dialect)])
	md.append("- **Direção geral:** %s." % v.direction_pt)
	md.append("- **Onde soltar os mp3:** `docs/Personagens/%s/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).\n" % _folder(v))
	md.append("| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	for l in own.lines:
		var ol: VoiceOwnLine = l as VoiceOwnLine
		var trig: String = " ".join(ol.triggers) if not ol.triggers.is_empty() else "abertura do duelo"
		var dur: String = "%s s" % _n(ol.duration, 1)
		if v.audio_durations.has(ol.id):
			dur += " (real %s)" % _n(float(v.audio_durations[ol.id]))
		var sit: String = String(SIT.get(ol.situation, preload("res://tools_dev/voice_docs_t606.gd").SIT_PT.get(ol.situation, ol.situation)))
		md.append("| `%s.mp3` | %s | %s | %s | %s | %s | %s | %d | %s | %s | %s |" % [ol.id, sit, ol.eleven_text,
			ol.ja, ol.romaji, ol.pt, trig, ol.intensity, "sim" if ol.strong else "não", dur, ol.direction_pt])
		csv.append(",".join(PackedStringArray([vid, v.uso, v.status, v.gender, str(v.age), v.pitch, v.rhythm, v.dialect, ol.id, _q(ol.ja),
			_q(ol.romaji), _q(ol.pt), "%.1f" % ol.duration, VoiceBank.file_name(vid, ol.id), "0"])))
	md.append("")


## Section 4 of docs/REVISAO_JAPONES.md: every new line of the bosses, pending a native speaker.
static func review_section() -> String:
	var L: PackedStringArray = []
	L.append("## 4. Falas novas dos 7 chefes (T-394) — PENDENTE DE REVISÃO DE NATIVO\n")
	L.append("Escritas pelo Claude (não nativo). Conferir: naturalidade, registro (yankii, fala de velho, keigo de negócios, yakuza), o kansai-ben do Daigo e o kyō-kotoba leve da Miyuki. Ao corrigir, mude `tools/falas_chefes_t394.py` e rode `python -I tools/gen_vozes_chefes_t394.py` e o gerador destes documentos.\n")
	for vid in VoiceBank.ids_of("chefe"):
		var own: VoiceLinesDef = VoiceBank.own(vid)
		if own == null:
			continue
		var v: VoiceDef = VoiceBank.voice(vid)
		var c: CharacterDef = _char(v)
		L.append("### `%s` — %s · %s\n" % [vid, c.display_name if c != null else "?", DIALECT.get(v.dialect, v.dialect)])
		L.append("| Fala | Japonês | Romaji | Português | OK |")
		L.append("| --- | --- | --- | --- | --- |")
		for l in own.lines:
			var ol: VoiceOwnLine = l as VoiceOwnLine
			if ol.situation in preload("res://tools_dev/voice_docs_t606.gd").NEW_SITUATIONS:
				continue                                  # T-606: the dispute lines are in section 5
			L.append("| %s | %s | %s | %s | [ ] |" % [ol.id, ol.ja, ol.romaji, ol.pt])
		L.append("")
	return "\n".join(L)


static func _q(s: String) -> String:
	return "\"" + s.replace("\"", "\"\"") + "\""
