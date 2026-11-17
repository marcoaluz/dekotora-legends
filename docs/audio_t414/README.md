# T-414: identidade sonora Chrome Dynasty (largada, chegada, assinatura)

Sons ORIGINAIS gerados no ElevenLabs. Eu (Claude) NÃO ouço áudio: medi tudo por números e por imagens de espectrograma
(`espectros/`). A escolha abaixo é PROVISÓRIA; quem decide é o seu ouvido. Abra os 9 arquivos com dois cliques (WAV 48 kHz,
24 bits, estéreo) e ouça no fone e no alto-falante do celular.

## ESCOLHAS FINAIS DO MARCO (T-421, 2026-11-15)

- **Largada**: `01_largada_A` (já no jogo).
- **Chegada**: `05_chegada_B_passagem_longa` (3,0 s, pico -2,4 dBFS; foi mantida como gerada porque a versão normalizada em -1 dBFS ficava 2,2 dB mais
  alta que a largada). O ataque do impacto grave + anel cromado mede em 1,26 s (`FinishSlam.HIT_S`; RMS de 10 ms na banda < 150 Hz sobe de -22 dB em 1,24 s
  para -9,7 dB em 1,26 s; pico de amostra em 1,32 s); a câmera lateral fica de frente para o caminhão em 1,267 s: 7 ms de diferença. O som dura 3,0 s e a tela de resultado
  abre em 2,6 s: a cauda restante (-37 dB) sobrevive à troca porque o `AudioBus` é autoload.
- **Assinatura**: `08_assinatura_B_atmosfera_e_entrada` (14,05 s) virou `game/assets/audio/music/chrome_dynasty_signature.ogg` (OGG Vorbis estéreo 192 kbps, 312 KB; Blender `aud`). Desde a T-444 toca na abertura do jogo (1º menu da sessão), depois a música do menu.
- **Trovão do raio do duelo** (`trovao/`): o raio não faz som, só o trovão. O `duel_thunder` antigo abria com ~0,5 s de chiado claro e plano (centro de brilho
  ~6 kHz) e depois um zumbido fixo de 200 Hz: era o "som estranho". Gerados 3 trovões novos (ElevenLabs, ~110 créditos no total); o Marco ouviu e escolheu o `trovao_2_boom_sem_crack` (T-426; só trovão, sem estalo estranho no começo). Está no jogo como `duel_bolt_thunder.wav` (mono 44,1 kHz 16 bits, 3,28 s, mesmo volume médio (RMS) do antigo, rampa de entrada de 4 ms, saída suave de 250 ms), tocado no mesmo quadro do clarão (7,12 s). Alinhamento: o original `thunder_2` abre com 0,25 s de ronco baixo (-11 a -17 dB) e o estrondo forte entra em 0,25 s; foram aparados os primeiros 0,20 s (corte em cruzamento por zero), então o estrondo chega ~50 ms depois do clarão, sem atraso estranho e sem clique (o gatilho do `duel_intro.gd` não mudou). Pico -5,3 dBFS. O candidato 1 ficou de reserva: `trovao/trovao_1_ESCOLHIDO_crack_e_ronco_duel_bolt_thunder.wav` (WAV que estava no jogo) e `trovao/trovao_1_ESCOLHIDO_crack_e_ronco.mp3`. `duel_thunder` (mp3) continua para o ronco dos guardiões e para a chuva. Para trocar por outro candidato, converta o mp3 de `trovao/` em WAV mono 16 bits e substitua `duel_bolt_thunder.wav`.

## Os 9 para ouvir (a escolha provisória é a letra A de cada grupo)

| Arquivo | Dur. | O que é (como foi feito) | Números |
| --- | --- | --- | --- |
| `01_largada_A_enxurrada_com_batida` (**provisória**) | 3,00 s | motores diesel pesados crescendo por 1 s + batida metálica (clang) no pico em 1,01 s + rugido de arrancada que vai sumindo. Base `start_9` + `clang_1` + `thump_1` | pico -1,0 dBFS; 0,5 s mais alto -9,0 dB; centro de brilho 601 Hz; 47% do grave, 50% de médios; sem clipping; fim em silêncio |
| `02_largada_B_crescendo_suave` | 3,00 s | subida mais lenta e mais grave; clang discreto. Base `start_4` + `clang_2` + `clang_1` | pico -1,0; -8,9 dB; 469 Hz; 72% grave (soa menos no celular) |
| `03_largada_C_curta_e_seca` | 2,56 s | curta, densa, pouca dinâmica. Base `start_10` + `clang_3` + `clang_1` | pico -1,0; -9,2 dB; 562 Hz |
| `04_chegada_A_passagem_e_impacto` (**provisória**) | 2,63 s | caminhão passando (swoosh + motor, o tom cai) com brilho cromado e impacto grave curto com anel metálico em 1,27 s. Base `finish_5` + `thump_1` + `clang_1` | pico -1,0; -8,5 dB; 727 Hz (o mais "presente" no celular); 53% médios |
| `05_chegada_B_passagem_longa` | 3,00 s | passagem com varredura cromada visível, cauda maior. Base `finish_6` + `thump_2` + `clang_1` | pico -2,4; -8,5 dB; 445 Hz |
| `06_chegada_C_passagem_curta` | 2,63 s | passagem curta, mais grave. Base `finish_1` + `thump_1` + `clang_1` | pico -2,7; -8,5 dB; 339 Hz; 76% grave |
| `07_assinatura_A_tensao_e_climax` (**provisória**) | 14,05 s | 0-5 s intro tensa com notas dedilhadas (shamisen/koto) em andamento fixo; aos 5 s entra a banda toda (taiko, guitarras, baixo, cordas); clímax e 2,5 s de eco metálico no fim | pico -1,0; brilho 599 Hz; estéreo aberto (correlação 0,69); fim limpo |
| `08_assinatura_B_atmosfera_e_entrada` | 14,05 s | 3 s de atmosfera baixa e depois a banda inteira; final longo (9 s de queda) | pico -1,0; 636 Hz; correlação 0,50 |
| `09_assinatura_C_impacto_imediato` | 12,02 s | começa já no impacto (formato "logo"), riff constante, fecha com queda de 2 s | pico -1,0; 642 Hz; correlação 0,48 |

Por que a provisória (honesto: foi por critérios objetivos, sem ouvir):
- largada A: única com subida clara (1 s de crescimento até o pico), clang visível no espectro, mais energia em médios (alto-falante
  de celular não reproduz o grave puro), cauda limpa, sem clipping depois do tratamento.
- chegada A: base com centro de brilho mais alto (727 Hz), a passagem cresce e cai com o impacto + anel cromado exatamente em 1,27 s
  (quando a câmera lateral fica de frente para o caminhão), e fim limpo.
- assinatura A: a única com arco de verdade (intro esparsa, entrada da banda, clímax, eco), dedilhado com andamento regular e sem
  ruído de fundo (piso -70 dB).
Riscos que só o ouvido resolve: se o "diesel" soa mesmo a caminhão ou a sintetizador, se a batida está na hora, se o riff da
assinatura é marcante ou genérico, se o shamisen soa a shamisen. Se nenhum agradar, peça para eu gerar de novo (cada geração custa
poucas dezenas de créditos).

## No jogo

| Arquivo | Onde | Formato |
| --- | --- | --- |
| `game/assets/audio/sfx/ui/race_start.wav` | `RaceStartSound` (`scripts/audio/race_start_sound.gd`) | WAV 48 kHz 24 bits estéreo (igual à fonte) |
| `game/assets/audio/sfx/ui/race_finish.wav` | `FinishSlam` (`scripts/audio/finish_slam.gd`, mesmo nome da T-409) | WAV 48 kHz 24 bits estéreo |
| `game/assets/audio/music/chrome_dynasty_signature.ogg` | `ChromeSignature` (`scripts/audio/chrome_signature.gd`), abertura do jogo (`ChromeSignature.play_opening`, chamado por `scripts/ui/main_menu.gd`) | OGG Vorbis 192 kbps, 307 KB; a fonte WAV 24 bits é `08_assinatura_B_atmosfera_e_entrada.wav` |

As pastas `sfx/ui` e `music` são as que o projeto já usa (o `AudioBus` procura o nome nas duas). O Godot converte o WAV 24 bits para 16 bits
na importação; a fonte fica aqui.

- **Largada**: toca 1,01 s antes da contagem chegar a zero (o VAI = `_countdown` 0 = `countdown_go`), de modo que a batida metálica
  cai no VAI e o rugido acompanha a arrancada. Uma vez por corrida, também no duelo (depois da abertura, junto da contagem). Não toca sem
  contagem (`--start=`, demos). Os bipes da contagem não foram mexidos. Não há duck: a música da fase só começa no VAI.
- **Raio da abertura do duelo**: não usa o race_start. A abertura (o raio aos 7,12 s) fica 4,8 s antes do VAI. Como o Marco não gostou do
  raio sintetizado da T-409, o raio VOLTA ao `duel_thunder` original (ElevenLabs). `duel_bolt_t409.wav` ficou no projeto como reserva
  (`DuelIntro.BOLT_T409 = true` liga de novo). Ronco dos guardiões e trovão da chuva intocados.
- **Chegada**: toca no mesmo quadro em que o caminhão cruza a linha (o evento `finish` abre o corte lateral). O impacto do arquivo (1,27 s)
  cai quando a câmera fica de lado, que é `RaceCinema.finish_abeam_s()`. Uma vez por corrida, vitória ou derrota (derrota = chegar atrás;
  tempo esgotado não cruza a linha e não toca). O som dura 2,63 s e a tela de resultado abre em 2,6 s: ele sobrevive (o `AudioBus` é
  autoload) e acaba sozinho. Sem duck: o motor para na chegada (T-353) e a música do resultado só entra depois.
- **Assinatura**: abertura do jogo (T-444), no barramento Music, uma vez por sessão; `-- --no-signature` pula; na corrida, `-- --play-signature`.
- O TAM TAM TAM da T-409 (`finish_slam_t409.wav`) e o raio (`duel_bolt_t409.wav`) continuam no projeto, sem uso.
- Os dois canais (largada e chegada) passam por `AudioBus.play_sfx`: barramento SFX = volume de Efeitos das Opções e mudo.

## Como foi feito

1. `python tools/gen_t414.py --gen <ids>` (lê `tools/t414_prompts.json`, chave de `.chaves.env`, nunca impressa). Originais em `originais/`
   (`<id>.mp3` 192 kbps + `<id>.json` com prompt e duração; o campo `cost_credits` dos .json é impreciso porque o contador do
   ElevenLabs atualiza com minutos de atraso: o gasto real está abaixo).
2. Decodificar com o Blender: `blender -b --factory-startup -P tools/decode_npy_t414.py -- docs/audio_t414/_dec docs/audio_t414/originais/*.mp3`.
3. Medidas: `python -P tools/audio_t414_metrics.py DIR_NPY`, espectrogramas `tools/audio_t414_sheet.py` (imagens em `espectros/`),
   envelope de texto `tools/audio_t414_env.py`.
4. Montagem e tratamento: `python -P tools/audio_t414_build.py` (receitas no topo do script; `build.json` guarda o que cada versão usou).
   Reamostra 44,1 para 48 kHz, filtro passa-alta de 22 Hz, camadas com ganhos fixos, fade de entrada de 8 ms e de saída de 120 ms
   (600 ms na música), loudness das duas SFX igualado no trecho mais alto de 0,5 s (-8,5 dB) com um limitador de pico transparente
   (menos de 2,4 dB de redução, só nas batidas), pico no máximo -1 dBFS, sem compressor. Assinatura: só normalizada em -1 dBFS e com fade.
5. OGG: `blender -b --factory-startup -P tools/decode_npy_t414.py -- --ogg SAIDA.ogg ENTRADA.wav 192000`.

Os sons de largada e chegada são MONTAGENS de sons do ElevenLabs (base de motor/passagem + camadas de batida), porque nenhum
gerado inteiro de uma vez tinha o instante da batida no ponto certo. Tudo é ElevenLabs; nada sintetizado por código.

## Créditos ElevenLabs

Contador antes: 1.900 de 30.000. Depois: 3.402 (gasto da tarefa: cerca de 1.500, muito abaixo do teto de 8.000). Custo medido: efeito de 2,6 a 3 s
(duration_seconds explícito) cerca de 30 créditos; música de 12 a 14 s (`/v1/music`) cerca de 160 a 450 créditos (a API de música ESTÁ
disponível no plano Starter). Gerados: 10 largadas, 6 chegadas, 6 assinaturas, 3 clangs, 3 thumps = 28 gerações (todas funcionaram;
`thump_3` e `clang_1` saíram muito baixos/em fase oposta e `thump_3` não foi usado).

## O que o Marco confere no celular (não consigo testar Android aqui)

- Largada: a batida cai no VAI? Fica agressivo sem chiado no alto-falante? A voz do rival e a contagem ainda se entendem?
- Chegada: aparece no instante da linha e o impacto na hora em que a câmera lateral passa? Em vitória e em derrota? Continua tocando
  quando abre o resultado, sem corte?
- Volume: Opções, efeitos no zero = sem som; pela metade = mais baixo. Tela bloqueada/voltando do segundo plano no meio da contagem.
- Duelo da campanha: o raio da abertura soa como antes da T-409 (trovão original).
- Assinatura: corrida com `-- --play-signature` (no celular só pelo PC) ou ouvir o WAV.

## Testes

`godot --headless --path game -s res://tests/run_tests.gd -- --only=t414` (19 testes, todos passam): `tests/test_sfx_t414.gd` (gatilhos, arquivos:
duração/formato/pico/clipping/fades/loudness, OGG, barramento SFX e mudo) e `tests/test_race_sfx_scene_t414.gd` (cena real: largada no VAI,
chegada na linha em vitória e derrota, corridas seguidas, resultado ainda tocando, tempo esgotado sem som). Substituem
`test_sfx_t409.gd` e `test_finish_slam_scene_t409.gd` (apagados com o comportamento da T-409). `--only=duel` também passa.

`--only=t444` (7 testes, `tests/test_sound_choices_t444.gd`): escolha -> arquivo -> gatilho.
