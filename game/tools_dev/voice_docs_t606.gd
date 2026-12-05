extends RefCounted
## T-606 (PROMPT 32 Parte 2, etapa 2): the part of docs/AUDIO_VOZES.md and docs/REVISAO_JAPONES.md about the voices of
## the dispute ("corrida intensa"): the 13 new triggers (who says them, when, which switch), which bank lines answer
## them, and the 64 new boss lines (situations chase / contact / sign / horn / adapt). Called by voice_docs_t375.gd.

## Boss-line situations born in T-606 (VoiceOwnLine.SITUATIONS).
const NEW_SITUATIONS: Array[String] = ["chase", "contact", "sign", "horn", "adapt"]
const SIT_PT := {"chase": "persegue (T-606)", "contact": "voltou a encostar (T-606)", "sign": "assinatura (T-606)",
	"horn": "buzina/farol (T-606)", "adapt": "aprendeu o seu lado (T-606)"}
## When each trigger fires (pt-BR, for Marco). Source: DisputeBrain/_voice_marks, DisputeMoves, DisputeState, DisputeVoice.
const WHEN := {
	"chase_start": "você abriu mais de 40 m na frente dele e ele vai atrás (no máximo a cada 20 s)",
	"recovered_contact": "ele tinha te perdido (mais de 60 m por 3 s) e voltou a colar (menos de 15 m)",
	"door_closed": "ele fechou a faixa por onde você vinha (estado Defender)",
	"vanish_mirror": "ele entrou no seu vácuo, colado atrás de você na mesma faixa",
	"shove_given": "encostou de lado em você sendo pelo menos 15% mais pesado (contato da física, ≥ 1,5 m/s)",
	"risk_taken": "te passou numa curva arriscando (5% ou mais acima da velocidade segura)",
	"punish_error": "atacou logo depois de um erro seu (batida, escape, freada tarde)",
	"adapt_noticed": "percebeu um padrão seu (buzina demais, troca brusca, ataque demais)",
	"adapt_left": "percebeu que você sempre passa pela esquerda (avisa ANTES de reagir)",
	"adapt_right": "percebeu que você sempre passa pela direita (avisa ANTES de reagir)",
	"phase_two": "Daichi muda de postura aos 60% do trecho (uma vez por corrida, espera o canal livre)",
	"horn_annoyed": "você buzinou/farolou perto e ele se irrita (temperamento esquentado ou provocador)",
	"horn_ignored": "você buzinou/farolou perto e ele finge que não ouviu (frio ou preciso)",
}
const DIALECT := {"padrao": "padrão (Tóquio)", "kansai": "Kansai (Osaka)", "kyoto": "Kyoto (kyō-kotoba leve)"}
const SIGN_OF := {"chefe_01": "door_closed", "chefe_02": "vanish_mirror", "chefe_03": "shove_given",
	"chefe_04": "risk_taken", "chefe_05": "punish_error", "chefe_06": "adapt_noticed", "chefe_07": "phase_two"}


static func is_new(ol: VoiceOwnLine) -> bool:
	return ol.situation in NEW_SITUATIONS


static func _n(x: float, d: int = 2) -> String:
	return (("%." + str(d) + "f") % x).replace(".", ",")


static func _char(v: VoiceDef) -> CharacterDef:
	return CharacterRegistry.find(v.suggested_for) if v.suggested_for != "" else null


## AUDIO_VOZES: the triggers, the bank lines that answer them and the 64 new boss lines.
static func audio_section(md: PackedStringArray) -> void:
	md.append("## Vozes da disputa (T-606): 13 gatilhos novos e 64 falas novas dos chefes\n")
	md.append("Só tocam com o interruptor **`ritmo_disputa`** ligado (Opções > Avançado > \"Economia nova (teste)\"): é o cérebro de disputa do rival que decide. Desligado, nenhuma destas falas toca e as vozes são as de antes. A voz nunca muda a corrida (teste `test_corrida_vozes_t606`). Regras de sempre: 8 s entre falas do mesmo rival, uma fala por vez, chance por gatilho (`voice_rules.tres`).\n")
	md.append("Fontes: falas dos chefes em `tools/falas_chefes_t606.py` (somadas em `tools/falas_chefes_t394.py`); gatilhos do banco em `tools/gen_voice_data_t276.py`. Áudio gerado no ElevenLabs (eleven_v3, voz de cada chefe), 1.713 créditos (`docs/audio_falas_chefes_t422/ledger.json`).\n")
	md.append("### Os 13 gatilhos\n")
	md.append("| Gatilho | Quando toca | Chance | Quem tem fala própria |")
	md.append("| --- | --- | --- | --- |")
	var rules: VoiceRules = VoiceRules.current()
	for trig in VoiceRules.DISPUTE_TRIGGERS:
		var who: PackedStringArray = []
		for vid in VoiceBank.ids_of("chefe"):
			var own: VoiceLinesDef = VoiceBank.own(vid)
			if own == null:
				continue
			for l in own.lines:
				var ol: VoiceOwnLine = l as VoiceOwnLine
				if is_new(ol) and trig in ol.triggers:
					var c: CharacterDef = _char(VoiceBank.voice(vid))
					who.append(c.display_name if c != null else vid)
					break
		var chance: String = "%d%%" % roundi(rules.chance(trig) * 100.0)
		md.append("| `%s` | %s | %s | %s |" % [trig, String(WHEN.get(trig, "")), chance, ", ".join(who) if not who.is_empty() else "— (só banco)"])
	md.append("")
	md.append("**Assinatura de cada chefe** (falas `sign_*`): Daigo `door_closed` (fecha a porta), Reika Nakamura `vanish_mirror` (some do retrovisor), Takeshi `shove_given` (empurra), Ren `risk_taken` (passa no risco), Miyuki `punish_error` (pune o seu erro), Renji `adapt_noticed` (\"já entendi você\"), Daichi `phase_two` (segunda fase aos 60%). Gatilho sem fala própria do chefe usa uma fala parecida que ele já tem (`GENERIC` em `tools/falas_chefes_t606.py`, sem áudio novo).\n")
	md.append("### Vozes do banco (rivais comuns e jogador): falas que já existem respondem aos gatilhos novos\n")
	md.append("| Fala do banco | Português | Forte | Gatilhos novos |")
	md.append("| --- | --- | --- | --- |")
	for lid in VoiceBank.line_ids():
		var bl: VoiceLineDef = VoiceBank.line(lid)
		var nt: PackedStringArray = []
		for t in bl.triggers:
			if t in VoiceRules.DISPUTE_TRIGGERS:
				nt.append("`%s`" % t)
		if not nt.is_empty():
			md.append("| %s | %s | %s | %s |" % [lid, bl.pt, "sim" if bl.strong else "não", ", ".join(nt)])
	md.append("")
	md.append("### As 64 falas novas dos chefes (texto exato, arquivo e duração)\n")
	md.append("Arquivo no jogo: `game/assets/audio/voices/<voz>/<voz>_<id>.ogg`. Japonês **pendente de revisão de nativo** (`docs/REVISAO_JAPONES.md`, seção 5). Direção de interpretação e o resto das falas de cada chefe: seção \"As 7 vozes dos chefes\" acima.\n")
	md.append("| Voz | Chefe | Id | Situação | Gatilho | Texto para colar (Eleven v3) | Romaji | Legenda (pt-BR) | Dur. alvo | Dur. real |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	var total: int = 0
	for vid in VoiceBank.ids_of("chefe"):
		var own2: VoiceLinesDef = VoiceBank.own(vid)
		if own2 == null:
			continue
		var v: VoiceDef = VoiceBank.voice(vid)
		var c2: CharacterDef = _char(v)
		for l in own2.lines:
			var ol2: VoiceOwnLine = l as VoiceOwnLine
			if not is_new(ol2):
				continue
			total += 1
			var real: String = ("%s s" % _n(float(v.audio_durations[ol2.id]))) if v.audio_durations.has(ol2.id) else "sem áudio"
			md.append("| `%s` | %s | `%s` | %s | %s | %s | %s | %s | %s s | %s |" % [vid, c2.display_name if c2 != null else "?",
				ol2.id, String(SIT_PT.get(ol2.situation, ol2.situation)), " ".join(ol2.triggers), ol2.eleven_text, ol2.romaji,
				ol2.pt, _n(ol2.duration, 1), real])
	md.append("\nTotal: %d falas novas.\n" % total)


## REVISAO_JAPONES section 5: the T-606 lines (removed from section 4 so each line is checked once).
static func review_section() -> String:
	var L: PackedStringArray = []
	L.append("## 5. Falas da disputa dos 7 chefes (T-606) — PENDENTE DE REVISÃO DE NATIVO\n")
	L.append("64 falas novas (situações: persegue, voltou a encostar, assinatura, buzina/farol, aprendeu o seu lado), já com áudio no jogo. Escritas pelo Claude (não nativo). Conferir a naturalidade, o kansai-ben do Daigo e o kyō-kotoba leve da Miyuki. Ao corrigir, mude `tools/falas_chefes_t606.py`, rode `python -I tools/gen_vozes_chefes_t394.py` e o gerador destes documentos; fala com texto mudado precisa de áudio novo (`docs/AUDIO_VOZES.md`, \"Vozes da disputa\").\n")
	for vid in VoiceBank.ids_of("chefe"):
		var own: VoiceLinesDef = VoiceBank.own(vid)
		if own == null:
			continue
		var v: VoiceDef = VoiceBank.voice(vid)
		var c: CharacterDef = _char(v)
		L.append("### `%s` — %s · %s\n" % [vid, c.display_name if c != null else "?", DIALECT.get(v.dialect, v.dialect)])
		L.append("| Fala | Japonês | Romaji | Português | Gatilho | OK |")
		L.append("| --- | --- | --- | --- | --- | --- |")
		for l in own.lines:
			var ol: VoiceOwnLine = l as VoiceOwnLine
			if is_new(ol):
				L.append("| %s | %s | %s | %s | %s | [ ] |" % [ol.id, ol.ja, ol.romaji, ol.pt, " ".join(ol.triggers)])
		L.append("")
	return "\n".join(L)
