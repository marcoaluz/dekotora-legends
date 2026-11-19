# Auditoria das vozes dos 7 chefes (T-483, 2026-11-19)

As tabelas das seções 1 a 5 (depois da linha `GERADO:INICIO`) saem de
`godot --headless --path game -s res://tools_dev/audit_boss_voices_t483.gd` (com `-- --print` só mostra no terminal).
O texto antes dela é escrito à mão. O teste automático da mesma corrida simulada é `-- --only=boss_voices_t483`.

## Resumo para o Marco

- **Os arquivos estão todos certos.** Os 7 chefes têm a voz certa ligada no personagem e no rival; as 131 falas
  próprias (19 de cada chefe das fases 1 a 10, 18 do Renji e do Daichi) têm arquivo, importam sem erro, entram no APK e
  têm duração gravada. Nenhum arquivo solto, nenhum nome errado, nenhuma voz de chefe em rival comum ou no jogador.
  **Não falta gravar nada no ElevenLabs.**
- **O problema era a regra de quando o chefe fala**, não o áudio. Antes desta tarefa:
  1. Se o chefe tinha falado nos últimos 8 s (por exemplo "foi ultrapassado"), a fala de **vitória ou derrota** dele na
     chegada era jogada fora. Aconteceu nas 12 fases da simulação.
  2. Os chefes "calados" (Takeshi, Miyuki, Renji, Daichi) passavam por um sorteio até na **entrada, vitória e derrota**:
     Daichi ficava mudo em ~4 de cada 10 chegadas e entradas curtas (57%), Renji em ~3 (73%), Takeshi e Miyuki em ~2 (83%).
  3. Com o chefe muito na frente (mais de 700 m) a vitória dele também se perdia.
  4. Com "Falas fortes" desligada, o Daigo não respondia quando o jogador o provocava (as 3 provocações dele são fortes).
  5. A reação do chefe na tela de resultado podia tocar por cima da fala que ele ainda estava dizendo na corrida.
- **Corrigido (sem regravar nada):** entrada, vitória e derrota do chefe tocam sempre (100% nas 12 fases, 40 sorteios
  cada), passam na frente de um rival comum e não são cortadas pela regra de 8 s; para o resto a regra de 8 s continua.

## O que estava errado e o que mudou

| # | Problema (antes) | Onde | Correção |
| --- | --- | --- | --- |
| 1 | Vitória/derrota do chefe cortadas pela regra "1 fala a cada 8 s" (12 de 12 fases) | `scripts/sim/voice_director.gd` (`_blocked_now`) | Fala de chefe em entrada, vitória e derrota ignora os 8 s |
| 2 | Entrada curta, vitória e derrota com sorteio × `chatty` (Takeshi e Miyuki 0,8; Renji 0,7; Daichi 0,6) | `voice_director.gd` (`_best`) | Chance 100% nesses 3 momentos para voz de chefe (o sorteio do resto não muda) |
| 3 | Canal ocupado: a vitória/derrota esperava só 1,5 s (a tela de resultado vem 2,6 s depois da chegada) | `voice_director.gd` (`step`) | O chefe corta a fala de um rival comum ou a fala de corrida dele mesmo; se quem fala é o jogador, espera até 6 s (`VoiceRules.boss_pending_s`). O botão VOZ do jogador não corta a fala de chegada do chefe |
| 4 | Chefe a mais de 700 m na frente: a vitória dele sumia | `voice_director.gd` | Na chegada o chefe fala pelo rádio de qualquer distância (na largada os dois estão lado a lado; a regra de 700 m da T-461 continua para o resto) |
| 5 | Rival comum e chefe pedindo fala juntos: ganhava a fala mais intensa | `voice_director.gd` (`_best`) | Fala de chefe tem prioridade (+5 na pontuação) |
| 6 | "Falas fortes" desligada: Daigo mudo ao ser provocado (taunt_1, taunt_2 e taunt_3 são fortes) | `scripts/sim/voice_bank.gd` (`candidates`) | Sem fala leve para o gatilho, o chefe usa uma fala leve de situação parecida (provocação → grito de aceleração → entrada) |
| 7 | Reação da tela de resultado por cima da fala da corrida | `scripts/road3d/race_scene_3d.gd` (`_open_result`) | Quando a reação começa, a fala da corrida para (corte curto) |
| 8 | `voz.tres` dos 7 chefes com 10 campos repetidos (bloco velho da T-375; o Godot ficava com o último) e `status = "escolhida"` apesar de o áudio estar no jogo | `game/data/voices/chefe_0N/voz.tres` | Bloco velho removido (os valores que o jogo usava não mudam) e `status = "pronta"` |

Antes × depois na corrida simulada (40 sorteios por evento; a tabela completa de depois está na seção 3):

| Fases (chefe) | Entrada curta | Vitória dele | Derrota dele | Vitória/derrota 2 s depois de outra fala | Chefe x rival comum na chegada |
| --- | --- | --- | --- | --- | --- |
| f01, f06 (Daigo), f02, f08 (Reika Nakamura), f04, f09 (Ren) | 100% → 100% | 100% → 100% | 100% → 100% | ❌ cortada → ✅ na hora | ❌ cortada → ✅ na hora |
| f03, f07 (Takeshi), f05, f10 (Miyuki) | ⚠️ 83% → ✅ 100% | ⚠️ 83% → ✅ 100% | ⚠️ 83% → ✅ 100% | ❌ → ✅ | ❌ → ✅ |
| f11 (Renji) | ⚠️ 73% → ✅ 100% | ⚠️ 73% → ✅ 100% | ⚠️ 73% → ✅ 100% | ❌ → ✅ | ❌ → ✅ |
| f12 (Daichi) | ⚠️ 57% → ✅ 100% | ⚠️ 57% → ✅ 100% | ⚠️ 57% → ✅ 100% | ❌ → ✅ | ❌ → ✅ |
| Daigo provocado com "Falas fortes" desligada | | | | | ⚠️ mudo → ✅ responde com fala leve |

Rival comum, corrida rápida e online: nenhuma regra mudou (o teste `test_common_rivals_keep_the_old_rules` confere).
Protocolo de rede: **não sobe** (o diretor roda no servidor e só manda ids; o cliente não muda).

## De onde vem cada gatilho e se dispara de verdade numa fase de chefe

Fase de chefe = duelo 1 contra 1 (`race_scene_3d.gd`: jogador = caminhão 0, chefe = caminhão 1, trânsito da rota).

| Gatilho | O que acontece na corrida | Dispara na fase do chefe? |
| --- | --- | --- |
| `duel_start` | Abertura cheia (1º encontro): a `VoiceRace` diz a fala quando as faixas dos pilotos entram. Abertura curta (tentar de novo logo depois, ou revanche imediata): o diretor diz na largada | Sim, sempre (agora 100%) |
| `overtake` / `retake` | Evento `overtake` da simulação (o chefe passa o jogador; `retake` = passa de volta em até 30 s) | Sim |
| `overtaken` | Evento `overtake` ao contrário (o jogador passa o chefe) | Sim |
| `given_way` | O jogador sai da faixa na frente do chefe | Sim |
| `crash_suffered` / `crash_side` / `crash_given` / `heavy_damage` | Evento `truck` (batida entre os dois caminhões; peça quebrada = `heavy_damage`) | Sim |
| `traffic_hit` / `blocked_traffic` | Batida num carro do trânsito / carro lento na frente | Sim (todas as rotas têm trânsito) |
| `cut_suffered` | Alguém entra na faixa do chefe a menos de 15 m | Sim |
| `behind_close` / `pressing` / `target_slow` / `lead_pressured` / `lead_comfortable` | Conferência do estado a cada 0,5 s (colado atrás, lado a lado, jogador lento, liderando apertado ou com folga) | Sim |
| `front_braking` | Freada forte do jogador logo na frente | Sim |
| `boost` / `rival_combo` | O chefe liga o Passing (`BotDriver` do chefe usa) / o combo de estilo do jogador sobe de nível | Sim |
| `rival_close_pass` / `rival_scrape` | Passada raspando / raspão do jogador perto do chefe (combo de estilo, só offline) | Sim |
| `provoked` | Resposta ao botão VOZ do jogador | Sim |
| `win` / `lose` | Evento `finish` com posição 1 | Sim (agora 100%). **Não** dispara se o prazo acabar antes de alguém chegar |
| `rematch_*` / `final_*` | Só abertura: revanche = fases 6 a 10 (nível 2), último chefe = fases 11 e 12 | Sim |

## Os 4 momentos

| Momento | Quem toca | Fonte da fala |
| --- | --- | --- |
| Intro do duelo / cena | `DialogueBox` (diálogo antes da fase, Campanha) + a fala da abertura na corrida | ids gravados em `data/campaign/fNN.tres` (T-461) + `VoiceBank.opening_line` |
| Durante a corrida | `VoiceDirector` → `VoiceRace` | gatilhos da tabela acima |
| Tela de vitória do jogador | fala `lose` do chefe na chegada + `ReactionBox` (`reaction_win`) + diálogo `outro_win` na Campanha | `fNN.tres` |
| Tela de derrota do jogador | fala `win` do chefe na chegada + `ReactionBox` (`reaction_lose`) + diálogo `outro_lose` | `fNN.tres` |

As colunas Antes / Abertura / Corrida / Vitória / Derrota das tabelas 2.x mostram em que fase cada fala toca.

## Gerar no ElevenLabs

**Nada.** As 131 falas próprias dos 7 chefes já têm arquivo (seção 5 abaixo). As vozes que faltam são de JOGADOR/bots
(6 vozes, 141 falas), já listadas em `docs/VOZES_FALTANDO.md` (T-461), fora do assunto desta tarefa.

## Observações (não mudei; decisão do Marco se quiser)

- **Altura/velocidade de cada chefe (`fx_pitch`/`fx_speed`) só vale na prévia do editor de rivais.** Na corrida e nos
  diálogos o arquivo toca como foi gerado. O Marco ouviu e aprovou assim; se quiser o ajuste também no jogo, é outra tarefa.
- `boss_kanto_02` ("Daigo Tanaka 2") é um segundo rival de chefe com a voz `chefe_01`. Não está em nenhuma fase.
- `docs/AUDIO_VOZES.md` (gerado) ainda diz "0 com áudio no jogo" para os chefes: texto antigo do gerador da T-394.
- Rival comum com `chatty` < 1 também pode pular a fala de vitória/derrota (regra antiga, mantida de propósito).

<!-- GERADO:INICIO (tools_dev/audit_boss_voices_t483.gd) -->

## 1. Registro: voz de cada chefe

| Chefe | Fases | `voice_id` do personagem | Voz do rival (`RivalDef.voice`) | Voz existe em `data/voices/` | `used_by` da voz | Falas próprias | Com arquivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Daigo Tanaka | f01, f06 | `chefe_01` | `chefe_01` ✅ | ✅ `chefe_01/voz.tres` (uso chefe) | daigo_tanaka | 19 | 19 ✅ |
| Reika Nakamura | f02, f08 | `chefe_02` | `chefe_02` ✅ | ✅ `chefe_02/voz.tres` (uso chefe) | reika_nakamura | 19 | 19 ✅ |
| Takeshi Mori | f03, f07 | `chefe_03` | `chefe_03` ✅ | ✅ `chefe_03/voz.tres` (uso chefe) | takeshi_mori | 19 | 19 ✅ |
| Ren Kurogane | f04, f09 | `chefe_04` | `chefe_04` ✅ | ✅ `chefe_04/voz.tres` (uso chefe) | ren_kurogane | 19 | 19 ✅ |
| Miyuki Kanzaki | f05, f10 | `chefe_05` | `chefe_05` ✅ | ✅ `chefe_05/voz.tres` (uso chefe) | miyuki_kanzaki | 19 | 19 ✅ |
| Renji Kuroda | f11 | `chefe_06` | `chefe_06` ✅ | ✅ `chefe_06/voz.tres` (uso chefe) | renji_kuroda | 18 | 18 ✅ |
| Daichi Shirogane | f12 | `chefe_07` | `chefe_07` ✅ | ✅ `chefe_07/voz.tres` (uso chefe) | daichi_shirogane | 18 | 18 ✅ |

## 2.1 Daigo Tanaka (`chefe_01`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | 浪速の龍が相手したるわ！<br>O dragão de Naniwa vai te encarar! | `chefe_01/chefe_01_intro_1.ogg` | ✅ | ✅ | ✅ | 2.15 s | duel_start | — | 1º encontro | abertura | — | — |
| `intro_2` | intro | これが男の道や、ついてこいや！<br>Este é o caminho do homem, vem atrás! | `chefe_01/chefe_01_intro_2.ogg` | ✅ | ✅ | ✅ | 2.38 s | duel_start | f01 | 1º encontro | abertura | — | — |
| `taunt_1` | taunt | なんや、そのへっぴり腰は！<br>Que é isso, dirigindo com medo?! | `chefe_01/chefe_01_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.00 s | behind_close pressing provoked | f01 | — | ✅ | — | — |
| `taunt_2` | taunt | 鋼の魂、見せたろか！<br>Quer ver uma alma de aço? | `chefe_01/chefe_01_taunt_2.ogg` | ✅ | ✅ | ✅ | 3.58 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | f01, f06 | — | ✅ | — | f01, f06 |
| `taunt_3` | taunt | ほんま、ぬるい走りやなぁ！<br>Sério, que corrida mole! | `chefe_01/chefe_01_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.06 s | lead_pressured crash_given rival_close_pass provoked | f06 | — | ✅ | — | — |
| `boost_1` | boost | いくでぇ、龍の咆哮や！<br>Lá vou eu! O rugido do dragão! | `chefe_01/chefe_01_boost_1.ogg` | ✅ | ✅ | ✅ | 2.17 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | お先ぃ！ほな、さいならー！<br>Vou na frente! Tchauzinho! | `chefe_01/chefe_01_pass_1.ogg` | ✅ | ✅ | ✅ | 3.21 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | よう見とけ、龍の背中や！<br>Olha bem as costas do dragão! | `chefe_01/chefe_01_pass_2.ogg` | ✅ | ✅ | ✅ | 2.46 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | なんでやねん！待たんかい！<br>Como assim?! Volta aqui! | `chefe_01/chefe_01_passed_1.ogg` | ✅ | ✅ | ✅ | 1.97 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | ちょ、ウソやろ！？<br>Ei, tá brincando?! | `chefe_01/chefe_01_passed_2.ogg` | ✅ | ✅ | ✅ | 1.24 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | いったぁ！どこ見とんねん！<br>Ai! Olha por onde anda! | `chefe_01/chefe_01_hit_1.ogg` | ✅ | ✅ | ✅ | 2.12 s | crash_suffered crash_side cut_suffered | — | — | ✅ | f01 | — |
| `hit_2` | hit | オレの龍に傷つけたな！<br>Arranhou o meu dragão! | `chefe_01/chefe_01_hit_2.ogg` | ✅ | ✅ | ✅ | 1.98 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | f06 | — |
| `win_1` | win | がはは！これが浪速の走りや！<br>Hahaha! Isso é correr à moda de Naniwa! | `chefe_01/chefe_01_win_1.ogg` | ✅ | ✅ | ✅ | 4.26 s | win | — | — | ✅ | — | f06 |
| `win_2` | win | 十年早いわ、出直してこい！<br>Dez anos cedo demais, volta depois! | `chefe_01/chefe_01_win_2.ogg` | ✅ | ✅ | ✅ | 2.42 s | win | — | — | ✅ | — | f01 |
| `lose_1` | lose | くっそぉ…やるやんけ。<br>Droga... você manda bem. | `chefe_01/chefe_01_lose_1.ogg` | ✅ | ✅ | ✅ | 2.88 s | lose | — | — | ✅ | f01, f06 | — |
| `lose_2` | lose | 覚えとけよ、次は負けへんで！<br>Guarda essa, da próxima eu não perco! | `chefe_01/chefe_01_lose_2.ogg` | ✅ | ✅ | ✅ | 2.60 s | lose | — | — | ✅ | f01, f06 | — |
| `rematch_1` | rematch | 待っとったで！リベンジの時間や！<br>Tava te esperando! Hora da revanche! | `chefe_01/chefe_01_rematch_1.ogg` | ✅ | ✅ | ✅ | 2.40 s | (abertura: rematch) | — | revanche | — | — | — |
| `rematch_2` | rematch | 新しい爪や、今度は逃がさへん！<br>Garras novas: desta vez não escapa! | `chefe_01/chefe_01_rematch_2.ogg` | ✅ | ✅ | ✅ | 2.52 s | (abertura: rematch) | f06 | revanche | — | — | — |
| `rematch_3` | rematch | 夕焼けのうちに決着つけたる！<br>Vamos acertar as contas antes do sol se pôr! | `chefe_01/chefe_01_rematch_3.ogg` | ✅ | ✅ | ✅ | 1.98 s | (abertura: rematch) | — | revanche | — | — | — |

## 2.2 Reika Nakamura (`chefe_02`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | ようこそ、あたしの舞台へ！<br>Sobe no meu palco! | `chefe_02/chefe_02_intro_1.ogg` | ✅ | ✅ | ✅ | 1.88 s | duel_start | f02 | 1º encontro | abertura | — | — |
| `intro_2` | intro | 鬼火みたいに燃やしてあげる！<br>Vou te queimar como um fogo-fátuo! | `chefe_02/chefe_02_intro_2.ogg` | ✅ | ✅ | ✅ | 2.35 s | duel_start | — | 1º encontro | abertura | — | — |
| `taunt_1` | taunt | ねえ、それで本気？ウケる！<br>Ei, isso é sério? Que piada! | `chefe_02/chefe_02_taunt_1.ogg` | ✅ | ✅ | ✅ | 3.27 s | behind_close pressing provoked | f02, f08 | — | ✅ | — | f02, f08 |
| `taunt_2` | taunt | 黒薔薇のトゲ、痛いよ？<br>Os espinhos da rosa negra doem, sabia? | `chefe_02/chefe_02_taunt_2.ogg` | ✅ | ✅ | ✅ | 2.34 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | — | — | ✅ | — | f08 |
| `taunt_3` | taunt | 紅蓮の牙、見せてあげる！<br>Vou te mostrar as presas carmesim! | `chefe_02/chefe_02_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.08 s | lead_pressured crash_given rival_close_pass provoked | f02, f08 | — | ✅ | — | — |
| `boost_1` | boost | 燃えろ、鬼火！<br>Queima, fogo-fátuo! | `chefe_02/chefe_02_boost_1.ogg` | ✅ | ✅ | ✅ | 1.27 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | バイバーイ！ネオンでも見てな！<br>Tchauzinho! Fica olhando o meu neon! | `chefe_02/chefe_02_pass_1.ogg` | ✅ | ✅ | ✅ | 2.73 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | 主役はあたし。わかった？<br>A estrela sou eu. Entendeu? | `chefe_02/chefe_02_pass_2.ogg` | ✅ | ✅ | ✅ | 1.99 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | はぁ！？ちょっと、ふざけないで！<br>Hã?! Ei, não brinca comigo! | `chefe_02/chefe_02_passed_1.ogg` | ✅ | ✅ | ✅ | 2.17 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | あたしの前を走るなっての！<br>Não corre na minha frente! | `chefe_02/chefe_02_passed_2.ogg` | ✅ | ✅ | ✅ | 2.17 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | ちょっと！メイク崩れるじゃん！<br>Ei! Vai borrar minha maquiagem! | `chefe_02/chefe_02_hit_1.ogg` | ✅ | ✅ | ✅ | 2.50 s | crash_suffered crash_side cut_suffered | — | — | ✅ | — | — |
| `hit_2` | hit | あたしの薔薇に触んないで！<br>Não toca na minha rosa! | `chefe_02/chefe_02_hit_2.ogg` | ✅ | ✅ | ✅ | 1.79 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | f02, f08 | — |
| `win_1` | win | アンコールはなし。じゃあね！<br>Sem bis. Tchau! | `chefe_02/chefe_02_win_1.ogg` | ✅ | ✅ | ✅ | 2.04 s | win | — | — | ✅ | — | — |
| `win_2` | win | あはは！最高のショーだったでしょ？<br>Haha! Que show, hein? | `chefe_02/chefe_02_win_2.ogg` | ✅ | ✅ | ✅ | 3.52 s | win | — | — | ✅ | — | — |
| `lose_1` | lose | うそ…あたしの舞台で…？<br>Não... no meu palco...? | `chefe_02/chefe_02_lose_1.ogg` | ✅ | ✅ | ✅ | 2.04 s | lose | — | — | ✅ | f02, f08 | — |
| `lose_2` | lose | …次はもっと派手に燃えてやる。<br>Da próxima eu queimo com mais estilo. | `chefe_02/chefe_02_lose_2.ogg` | ✅ | ✅ | ✅ | 2.04 s | lose | — | — | ✅ | f02, f08 | — |
| `rematch_1` | rematch | 雷が合図よ。第二幕！<br>O trovão é o sinal. Segundo ato! | `chefe_02/chefe_02_rematch_1.ogg` | ✅ | ✅ | ✅ | 2.52 s | (abertura: rematch) | f08 | revanche | — | — | — |
| `rematch_2` | rematch | 雨の夜はね、ネオンが映えるの。<br>Em noite de chuva, o neon brilha mais. | `chefe_02/chefe_02_rematch_2.ogg` | ✅ | ✅ | ✅ | 2.71 s | (abertura: rematch) | — | revanche | — | — | — |
| `rematch_3` | rematch | 今度は手加減なし。覚悟して！<br>Agora sem dó. Se prepara! | `chefe_02/chefe_02_rematch_3.ogg` | ✅ | ✅ | ✅ | 2.46 s | (abertura: rematch) | — | revanche | — | — | — |

## 2.3 Takeshi Mori (`chefe_03`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | 海風が呼んどる。行くぞ！<br>O vento do mar tá chamando. Vamos! | `chefe_03/chefe_03_intro_1.ogg` | ✅ | ✅ | ✅ | 1.72 s | duel_start | f03 | 1º encontro | abertura | — | — |
| `intro_2` | intro | 鉄の龍は、まだ錆びとらんぞ！<br>O dragão de aço ainda não enferrujou! | `chefe_03/chefe_03_intro_2.ogg` | ✅ | ✅ | ✅ | 2.13 s | duel_start | f03 | 1º encontro | abertura | — | — |
| `taunt_1` | taunt | 焦るな、道は逃げんわい。<br>Calma, a estrada não foge. | `chefe_03/chefe_03_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.50 s | behind_close pressing provoked | — | — | ✅ | — | — |
| `taunt_2` | taunt | この腹は経験の重さじゃ！<br>Esta barriga é o peso da experiência! | `chefe_03/chefe_03_taunt_2.ogg` | ✅ | ✅ | ✅ | 3.02 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | f03 | — | ✅ | — | f03 |
| `taunt_3` | taunt | あの日のように、まだ走れるわい！<br>Ainda corro como naquele dia! | `chefe_03/chefe_03_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.04 s | lead_pressured crash_given rival_close_pass provoked | f07 | — | ✅ | — | f07 |
| `boost_1` | boost | 老いぼれの底力、見せたるわい！<br>Vou mostrar a força escondida deste velho! | `chefe_03/chefe_03_boost_1.ogg` | ✅ | ✅ | ✅ | 2.37 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | ほっほ、年寄りに抜かれたのう。<br>Ho-ho, um velho te passou, hein. | `chefe_03/chefe_03_pass_1.ogg` | ✅ | ✅ | ✅ | 2.96 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | お先に。潮風でも浴びとれ。<br>Vou na frente. Aproveita a brisa do mar. | `chefe_03/chefe_03_pass_2.ogg` | ✅ | ✅ | ✅ | 1.94 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | なんと！？こりゃ一本取られた！<br>O quê?! Essa foi boa! | `chefe_03/chefe_03_passed_1.ogg` | ✅ | ✅ | ✅ | 2.17 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | 待たんかい、まだ終わっとらん！<br>Espera aí, ainda não acabou! | `chefe_03/chefe_03_passed_2.ogg` | ✅ | ✅ | ✅ | 1.96 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | おっとっと！腰にくるわい！<br>Opa! Essa doeu na coluna! | `chefe_03/chefe_03_hit_1.ogg` | ✅ | ✅ | ✅ | 2.12 s | crash_suffered crash_side cut_suffered | — | — | ✅ | f03, f07 | — |
| `hit_2` | hit | こら！鉄龍丸に何をする！<br>Ei! Não mexe no Tetsuryū-maru! | `chefe_03/chefe_03_hit_2.ogg` | ✅ | ✅ | ✅ | 2.06 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | — | — |
| `win_1` | win | ほっほ！海はわしの味方じゃ！<br>Ho-ho! O mar tá do meu lado! | `chefe_03/chefe_03_win_1.ogg` | ✅ | ✅ | ✅ | 3.06 s | win | — | — | ✅ | — | — |
| `win_2` | win | 修行が足らんのう。また来い。<br>Falta treino. Volta outra hora. | `chefe_03/chefe_03_win_2.ogg` | ✅ | ✅ | ✅ | 2.06 s | win | — | — | ✅ | — | f03, f07 |
| `lose_1` | lose | まいった…いい走りじゃったわい。<br>Me rendo... que bela corrida. | `chefe_03/chefe_03_lose_1.ogg` | ✅ | ✅ | ✅ | 2.98 s | lose | — | — | ✅ | f03, f07 | — |
| `lose_2` | lose | 月影の駅で、また会おうや。<br>A gente se vê na estação ao luar. | `chefe_03/chefe_03_lose_2.ogg` | ✅ | ✅ | ✅ | 2.00 s | lose | — | — | ✅ | f03, f07 | — |
| `rematch_1` | rematch | 新しい心臓じゃ。言い訳無用！<br>Coração novo. Sem desculpas! | `chefe_03/chefe_03_rematch_1.ogg` | ✅ | ✅ | ✅ | 2.36 s | (abertura: rematch) | f07 | revanche | — | — | — |
| `rematch_2` | rematch | 晴れじゃ。雨のせいにはできんぞ。<br>Tem sol. Não dá pra culpar a chuva. | `chefe_03/chefe_03_rematch_2.ogg` | ✅ | ✅ | ✅ | 2.56 s | (abertura: rematch) | — | revanche | — | — | — |
| `rematch_3` | rematch | 経験の分、重いぞ！<br>Tô mais pesado: é a experiência! | `chefe_03/chefe_03_rematch_3.ogg` | ✅ | ✅ | ✅ | 2.54 s | (abertura: rematch) | f07 | revanche | — | — | — |

## 2.4 Ren Kurogane (`chefe_04`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | 月が出たな。下りの時間だぜ！<br>A lua saiu. Hora da descida! | `chefe_04/chefe_04_intro_1.ogg` | ✅ | ✅ | ✅ | 2.80 s | duel_start | f04 | 1º encontro | abertura | — | — |
| `intro_2` | intro | 限界なんて、超えるためにあんだよ！<br>Limite existe pra ser superado! | `chefe_04/chefe_04_intro_2.ogg` | ✅ | ✅ | ✅ | 2.54 s | duel_start | — | 1º encontro | abertura | — | — |
| `taunt_1` | taunt | 遅っ！寝てんの？<br>Que lerdeza! Tá dormindo? | `chefe_04/chefe_04_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.73 s | behind_close pressing provoked | f09 | — | ✅ | — | f04, f09 |
| `taunt_2` | taunt | 横向きでも余裕で勝てるっしょ！<br>Até de lado eu ganho fácil! | `chefe_04/chefe_04_taunt_2.ogg` | ✅ | ✅ | ✅ | 2.52 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | f04, f09 | — | ✅ | — | f04 |
| `taunt_3` | taunt | 風を追い越すぜ、ついてこれる？<br>Vou passar o vento. Consegue acompanhar? | `chefe_04/chefe_04_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.29 s | lead_pressured crash_given rival_close_pass provoked | f04 | — | ✅ | — | f09 |
| `boost_1` | boost | 限界突破ァ！<br>Superando o limite! | `chefe_04/chefe_04_boost_1.ogg` | ✅ | ✅ | ✅ | 1.49 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | はい、お疲れー！<br>Pronto, valeu, falou! | `chefe_04/chefe_04_pass_1.ogg` | ✅ | ✅ | ✅ | 2.25 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | 見えた？今のが月光ドリフトだ！<br>Viu? Esse é o drift da lua! | `chefe_04/chefe_04_pass_2.ogg` | ✅ | ✅ | ✅ | 2.57 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | マジかよ！？今のアリ？<br>Sério?! Isso vale? | `chefe_04/chefe_04_passed_1.ogg` | ✅ | ✅ | ✅ | 1.85 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | くっそ、次のコーナーで抜き返す！<br>Droga, eu passo de volta na próxima curva! | `chefe_04/chefe_04_passed_2.ogg` | ✅ | ✅ | ✅ | 2.42 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | うわっ！ボディ凹んだって！<br>Uau! Amassou a lataria! | `chefe_04/chefe_04_hit_1.ogg` | ✅ | ✅ | ✅ | 1.95 s | crash_suffered crash_side cut_suffered | — | — | ✅ | f09 | — |
| `hit_2` | hit | 痛ってぇ！今のわざとだろ！<br>Ai! Isso foi de propósito! | `chefe_04/chefe_04_hit_2.ogg` | ✅ | ✅ | ✅ | 2.56 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | f04 | — |
| `win_1` | win | 余裕っしょ！月はオレの味方だ！<br>Fácil! A lua tá do meu lado! | `chefe_04/chefe_04_win_1.ogg` | ✅ | ✅ | ✅ | 3.53 s | win | — | — | ✅ | — | — |
| `win_2` | win | タイヤ替えてから出直しな！<br>Troca os pneus e volta depois! | `chefe_04/chefe_04_win_2.ogg` | ✅ | ✅ | ✅ | 1.84 s | win | — | — | ✅ | — | — |
| `lose_1` | lose | うわ、マジか…やるじゃん。<br>Nossa, sério... você manda bem. | `chefe_04/chefe_04_lose_1.ogg` | ✅ | ✅ | ✅ | 2.81 s | lose | — | — | ✅ | f04, f09 | — |
| `lose_2` | lose | 次は限界の先で待ってるぜ。<br>Da próxima te espero além do limite. | `chefe_04/chefe_04_lose_2.ogg` | ✅ | ✅ | ✅ | 2.48 s | lose | — | — | ✅ | f04, f09 | — |
| `rematch_1` | rematch | 一か月、今夜のために走ってきた！<br>Treinei um mês inteiro só pra hoje! | `chefe_04/chefe_04_rematch_1.ogg` | ✅ | ✅ | ✅ | 2.50 s | (abertura: rematch) | f09 | revanche | — | — | — |
| `rematch_2` | rematch | 今夜はコーナー一つも外さねえ！<br>Hoje não erro nenhuma curva! | `chefe_04/chefe_04_rematch_2.ogg` | ✅ | ✅ | ✅ | 2.49 s | (abertura: rematch) | — | revanche | — | — | — |
| `rematch_3` | rematch | 今度は飛ぶぜ。見逃すなよ！<br>Agora eu voo. Não pisca! | `chefe_04/chefe_04_rematch_3.ogg` | ✅ | ✅ | ✅ | 2.15 s | (abertura: rematch) | — | revanche | — | — | — |

## 2.5 Miyuki Kanzaki (`chefe_05`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | ほな、一曲踊りまひょか。<br>Então, vamos dançar uma música? | `chefe_05/chefe_05_intro_1.ogg` | ✅ | ✅ | ✅ | 2.40 s | duel_start | f05 | 1º encontro | abertura | — | — |
| `intro_2` | intro | 夕陽が沈むまで、お相手しますえ。<br>Danço com você até o sol se pôr. | `chefe_05/chefe_05_intro_2.ogg` | ✅ | ✅ | ✅ | 2.55 s | duel_start | f05 | 1º encontro | abertura | — | — |
| `taunt_1` | taunt | あら、足元がお留守どすえ。<br>Ara, olha onde pisa. | `chefe_05/chefe_05_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.71 s | behind_close pressing provoked | f05, f10 | — | ✅ | — | f10 |
| `taunt_2` | taunt | 紅の恋路、ついて来れます？<br>Consegue seguir o caminho do amor carmesim? | `chefe_05/chefe_05_taunt_2.ogg` | ✅ | ✅ | ✅ | 2.26 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | — | — | ✅ | — | — |
| `taunt_3` | taunt | 扇の風で、飛ばしてしまいますえ。<br>Vou te soprar longe com o vento do meu leque. | `chefe_05/chefe_05_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.57 s | lead_pressured crash_given rival_close_pass provoked | — | — | ✅ | — | f05 |
| `boost_1` | boost | 舞いますえ。<br>Agora eu danço. | `chefe_05/chefe_05_boost_1.ogg` | ✅ | ✅ | ✅ | 0.90 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | お先に失礼しますえ。<br>Com licença, vou na frente. | `chefe_05/chefe_05_pass_1.ogg` | ✅ | ✅ | ✅ | 2.15 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | 花は、散り際が一番きれいどす。<br>A flor é mais bonita quando cai. | `chefe_05/chefe_05_pass_2.ogg` | ✅ | ✅ | ✅ | 2.73 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | まあ…やらはりますなぁ。<br>Ora... que ousadia. | `chefe_05/chefe_05_passed_1.ogg` | ✅ | ✅ | ✅ | 2.09 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | 堪忍え、すぐ返してもらいます。<br>Perdão, mas eu pego de volta já. | `chefe_05/chefe_05_passed_2.ogg` | ✅ | ✅ | ✅ | 2.38 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | 痛っ…乱暴なお人やこと。<br>Ai... que pessoa grosseira. | `chefe_05/chefe_05_hit_1.ogg` | ✅ | ✅ | ✅ | 2.59 s | crash_suffered crash_side cut_suffered | — | — | ✅ | f05, f10 | — |
| `hit_2` | hit | 着物が汚れてしまいますやろ！<br>Vai sujar o meu quimono! | `chefe_05/chefe_05_hit_2.ogg` | ✅ | ✅ | ✅ | 2.31 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | — | — |
| `win_1` | win | おおきに。ええ踊りどした。<br>Obrigada. Foi uma bela dança. | `chefe_05/chefe_05_win_1.ogg` | ✅ | ✅ | ✅ | 1.95 s | win | — | — | ✅ | — | — |
| `win_2` | win | 道の声、まだ聞こえまへんか？<br>Ainda não ouve a voz da estrada? | `chefe_05/chefe_05_win_2.ogg` | ✅ | ✅ | ✅ | 2.40 s | win | — | — | ✅ | — | f05, f10 |
| `lose_1` | lose | …見事どす。うちの負けどすな。<br>Admirável. Eu perdi. | `chefe_05/chefe_05_lose_1.ogg` | ✅ | ✅ | ✅ | 2.34 s | lose | — | — | ✅ | f05, f10 | — |
| `lose_2` | lose | 花よ、もう一度…咲きますえ。<br>Flor, mais uma vez... vou florescer. | `chefe_05/chefe_05_lose_2.ogg` | ✅ | ✅ | ✅ | 2.63 s | lose | — | — | ✅ | f05, f10 | — |
| `rematch_1` | rematch | 雨の舞も、乙なもんどすえ。<br>Dançar na chuva também tem seu charme. | `chefe_05/chefe_05_rematch_1.ogg` | ✅ | ✅ | ✅ | 2.52 s | (abertura: rematch) | — | revanche | — | — | — |
| `rematch_2` | rematch | 濡れた道、お気をつけやす。<br>Estrada molhada... tome cuidado. | `chefe_05/chefe_05_rematch_2.ogg` | ✅ | ✅ | ✅ | 1.93 s | (abertura: rematch) | f10 | revanche | — | — | — |
| `rematch_3` | rematch | 扇は二度、開きますえ。<br>O leque se abre duas vezes. | `chefe_05/chefe_05_rematch_3.ogg` | ✅ | ✅ | ✅ | 2.35 s | (abertura: rematch) | f10 | revanche | — | — | — |

## 2.6 Renji Kuroda (`chefe_06`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | 契約です。負けたら退場。<br>É contrato: perdeu, tá fora. | `chefe_06/chefe_06_intro_1.ogg` | ✅ | ✅ | ✅ | 2.32 s | duel_start | — | — | abertura | — | — |
| `intro_2` | intro | 時は金なり。手短に済ませましょう。<br>Tempo é dinheiro. Vamos ser breves. | `chefe_06/chefe_06_intro_2.ogg` | ✅ | ✅ | ✅ | 2.63 s | duel_start | — | — | abertura | — | — |
| `taunt_1` | taunt | その走り、赤字ですね。<br>Essa corrida só dá prejuízo. | `chefe_06/chefe_06_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.04 s | behind_close pressing provoked | — | — | ✅ | — | — |
| `taunt_2` | taunt | 無駄な動きが多すぎます。<br>Movimento desperdiçado demais. | `chefe_06/chefe_06_taunt_2.ogg` | ✅ | ✅ | ✅ | 1.87 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | — | — | ✅ | — | — |
| `taunt_3` | taunt | このコースは、私の資産です。<br>Esta pista é patrimônio meu. | `chefe_06/chefe_06_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.27 s | lead_pressured crash_given rival_close_pass provoked | f11 | — | ✅ | — | f11 |
| `boost_1` | boost | 投資の時間です。<br>Hora de investir. | `chefe_06/chefe_06_boost_1.ogg` | ✅ | ✅ | ✅ | 1.16 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | 計算どおりです。<br>Exatamente como calculei. | `chefe_06/chefe_06_pass_1.ogg` | ✅ | ✅ | ✅ | 1.24 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | 追い越し車線は有料ですよ。<br>A faixa de ultrapassagem é paga. | `chefe_06/chefe_06_pass_2.ogg` | ✅ | ✅ | ✅ | 2.21 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | …想定外ですね。<br>...Isso não estava previsto. | `chefe_06/chefe_06_passed_1.ogg` | ✅ | ✅ | ✅ | 1.47 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | 一時的な損失だ。取り返す。<br>Prejuízo temporário. Eu recupero já. | `chefe_06/chefe_06_passed_2.ogg` | ✅ | ✅ | ✅ | 2.46 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | 修理費は、そちらに請求します。<br>A conta do conserto vai pra você. | `chefe_06/chefe_06_hit_1.ogg` | ✅ | ✅ | ✅ | 2.23 s | crash_suffered crash_side cut_suffered | — | — | ✅ | — | — |
| `hit_2` | hit | スーツに埃が…不愉快ですね。<br>Poeira no meu terno... desagradável. | `chefe_06/chefe_06_hit_2.ogg` | ✅ | ✅ | ✅ | 2.84 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | f11 | — |
| `win_1` | win | 予定どおりの結果です。<br>Resultado dentro do previsto. | `chefe_06/chefe_06_win_1.ogg` | ✅ | ✅ | ✅ | 1.67 s | win | — | — | ✅ | — | f11 |
| `win_2` | win | あなたの評価は、重要度なし。<br>Sua avaliação: sem importância. | `chefe_06/chefe_06_win_2.ogg` | ✅ | ✅ | ✅ | 2.62 s | win | — | — | ✅ | — | — |
| `lose_1` | lose | …これは予算外だ。<br>...Isso não estava no orçamento. | `chefe_06/chefe_06_lose_1.ogg` | ✅ | ✅ | ✅ | 1.47 s | lose | — | — | ✅ | f11 | — |
| `lose_2` | lose | 過ぎた季節は戻らない、か。<br>A estação que passou não volta, hein. | `chefe_06/chefe_06_lose_2.ogg` | ✅ | ✅ | ✅ | 2.08 s | lose | — | — | ✅ | f11 | — |
| `final_1` | final | あなたは、実に高くつく。<br>Você sai muito caro. | `chefe_06/chefe_06_final_1.ogg` | ✅ | ✅ | ✅ | 2.62 s | (abertura: final) | f11 | último chefe | — | — | — |
| `final_2` | final | ここから先は、役員専用です。<br>Daqui pra frente, só a diretoria. | `chefe_06/chefe_06_final_2.ogg` | ✅ | ✅ | ✅ | 2.47 s | (abertura: final) | f11 | último chefe | — | — | — |

## 2.7 Daichi Shirogane (`chefe_07`)

Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.

| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1` | intro | ここが、ワシの頂じゃ。<br>Aqui é o meu topo. | `chefe_07/chefe_07_intro_1.ogg` | ✅ | ✅ | ✅ | 2.69 s | duel_start | — | — | abertura | — | — |
| `intro_2` | intro | 仁義を通すなら、走りで語れ。<br>Se tem honra, fala correndo. | `chefe_07/chefe_07_intro_2.ogg` | ✅ | ✅ | ✅ | 2.50 s | duel_start | — | — | abertura | — | — |
| `taunt_1` | taunt | 軽いのう。覚悟の重さが足らん。<br>Leve demais. Falta peso na coragem. | `chefe_07/chefe_07_taunt_1.ogg` | ✅ | ✅ | ✅ | 2.46 s | behind_close pressing provoked | — | — | ✅ | — | — |
| `taunt_2` | taunt | このシロガネ丸、止められるか？<br>Consegue parar o Shirogane-maru? | `chefe_07/chefe_07_taunt_2.ogg` | ✅ | ✅ | ✅ | 2.54 s | lead_comfortable target_slow front_braking rival_crash rival_scrape | f12 | — | ✅ | — | f12 |
| `taunt_3` | taunt | 黒い旅路に、終わりはないんじゃ。<br>A viagem negra não tem fim. | `chefe_07/chefe_07_taunt_3.ogg` | ✅ | ✅ | ✅ | 2.67 s | lead_pressured crash_given rival_close_pass provoked | f12 | — | ✅ | — | — |
| `boost_1` | boost | 退け。王の道じゃ！<br>Sai. É a estrada do rei! | `chefe_07/chefe_07_boost_1.ogg` | ✅ | ✅ | ✅ | 1.78 s | boost rival_combo | — | — | ✅ | — | — |
| `pass_1` | pass | 道を譲るのも、礼儀じゃ。<br>Dar passagem também é educação. | `chefe_07/chefe_07_pass_1.ogg` | ✅ | ✅ | ✅ | 2.11 s | overtake retake | — | — | ✅ | — | — |
| `pass_2` | pass | ワシの背中が、お前の限界じゃ。<br>As minhas costas são o seu limite. | `chefe_07/chefe_07_pass_2.ogg` | ✅ | ✅ | ✅ | 2.92 s | overtake retake given_way | — | — | ✅ | — | — |
| `passed_1` | passed | ほう…やるのう。<br>Hmm... nada mal. | `chefe_07/chefe_07_passed_1.ogg` | ✅ | ✅ | ✅ | 1.60 s | overtaken | — | — | ✅ | — | — |
| `passed_2` | passed | 調子に乗るなよ、若いの。<br>Não se empolga, jovem. | `chefe_07/chefe_07_passed_2.ogg` | ✅ | ✅ | ✅ | 2.02 s | overtaken | — | — | ✅ | — | — |
| `hit_1` | hit | ワシに当てたな…ケジメじゃ。<br>Bateu em mim... vai pagar por isso. | `chefe_07/chefe_07_hit_1.ogg` | ✅ | ✅ | ✅ | 2.23 s | crash_suffered crash_side cut_suffered | — | — | ✅ | f12 | — |
| `hit_2` | hit | 傷は勲章じゃ。効かんのう。<br>Cicatriz é medalha. Nem senti. | `chefe_07/chefe_07_hit_2.ogg` | ✅ | ✅ | ✅ | 2.42 s | traffic_hit heavy_damage blocked_traffic crash_side | — | — | ✅ | — | — |
| `win_1` | win | これが王の走りじゃ。帰れ。<br>Isso é correr como rei. Vai embora. | `chefe_07/chefe_07_win_1.ogg` | ✅ | ✅ | ✅ | 2.33 s | win | — | — | ✅ | — | — |
| `win_2` | win | キツネに言え。まだ早いとな。<br>Diz pra raposa: ainda é cedo. | `chefe_07/chefe_07_win_2.ogg` | ✅ | ✅ | ✅ | 2.50 s | win | — | — | ✅ | — | f12 |
| `lose_1` | lose | 道は、誰にでも教えるんじゃのう。<br>A estrada ensina qualquer um, hein. | `chefe_07/chefe_07_lose_1.ogg` | ✅ | ✅ | ✅ | 2.81 s | lose | — | — | ✅ | f12 | — |
| `lose_2` | lose | 借りは返したと、伝えい。<br>Diz a ele que a dívida tá paga. | `chefe_07/chefe_07_lose_2.ogg` | ✅ | ✅ | ✅ | 2.26 s | lose | — | — | ✅ | f12 | — |
| `final_1` | final | 最後の王じゃ。覚悟はええか。<br>Sou o último rei. Está pronto? | `chefe_07/chefe_07_final_1.ogg` | ✅ | ✅ | ✅ | 2.48 s | (abertura: final) | f12 | último chefe | — | — | — |
| `final_2` | final | 王朝は、ワシそのものじゃ。<br>A Dinastia sou eu. | `chefe_07/chefe_07_final_2.ogg` | ✅ | ✅ | ✅ | 2.19 s | (abertura: final) | f12 | último chefe | — | — | — |

## 3. Corrida simulada (12 fases, chefe + jogador, eventos forçados)

`tools_dev/boss_voice_sim_t483.gd`: a mesma `VoiceDirector` da corrida, com o chefe (bot) e o jogador; cada evento forçado em 40 sementes. A porcentagem é quantas vezes a fala do chefe saiu COM arquivo e da situação certa. Entrada, vitória e derrota têm de dar 100%; nos outros gatilhos a porcentagem é a chance configurada (`voice_rules.tres` × `chatty` da voz), de propósito. Abertura cheia = fala do 1º encontro (`VoiceBank.opening_line`, tocada pela `VoiceRace`).

| Fase | Chefe | Contexto | Abertura cheia | Entrada (curta) | Provocação | Ultrapassar | Ser ultrapassado | Batida | Batida no trânsito | Vitória dele | Derrota dele | Vitória 2 s depois de outra fala | Derrota 2 s depois de outra fala | Regra de 8 s no resto |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| f01 | Daigo Tanaka | 1º encontro | ✅ 100% (intro_1, intro_2) | ✅ 100% (intro_1, intro_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 80% (pass_1, pass_2) | ✅ 93% (passed_1, passed_2) | ✅ 98% (hit_1) | ✅ 55% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f02 | Reika Nakamura | 1º encontro | ✅ 100% (intro_1, intro_2) | ✅ 100% (intro_1, intro_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 88% (pass_1, pass_2) | ✅ 98% (passed_1, passed_2) | ✅ 100% (hit_1) | ✅ 57% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f03 | Takeshi Mori | 1º encontro | ✅ 100% (intro_1, intro_2) | ✅ 100% (intro_1, intro_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 55% (pass_1, pass_2) | ✅ 63% (passed_1, passed_2) | ✅ 70% (hit_1) | ✅ 35% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f04 | Ren Kurogane | 1º encontro | ✅ 100% (intro_1, intro_2) | ✅ 100% (intro_1, intro_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 95% (pass_1, pass_2) | ✅ 100% (passed_1, passed_2) | ✅ 100% (hit_1) | ✅ 68% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f05 | Miyuki Kanzaki | 1º encontro | ✅ 100% (intro_1, intro_2) | ✅ 100% (intro_1, intro_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 55% (pass_1, pass_2) | ✅ 63% (passed_1, passed_2) | ✅ 70% (hit_1) | ✅ 35% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f06 | Daigo Tanaka | revanche | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (taunt_1, taunt_3) | ✅ 80% (pass_1, pass_2) | ✅ 93% (passed_1, passed_2) | ✅ 98% (hit_1) | ✅ 55% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f07 | Takeshi Mori | revanche | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (taunt_1, taunt_3) | ✅ 55% (pass_1, pass_2) | ✅ 63% (passed_1, passed_2) | ✅ 70% (hit_1) | ✅ 35% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f08 | Reika Nakamura | revanche | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (taunt_1, taunt_3) | ✅ 88% (pass_1, pass_2) | ✅ 98% (passed_1, passed_2) | ✅ 100% (hit_1) | ✅ 57% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f09 | Ren Kurogane | revanche | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (taunt_1, taunt_3) | ✅ 95% (pass_1, pass_2) | ✅ 100% (passed_1, passed_2) | ✅ 100% (hit_1) | ✅ 68% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f10 | Miyuki Kanzaki | revanche | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (rematch_1, rematch_2, rematch_3) | ✅ 100% (taunt_1, taunt_3) | ✅ 55% (pass_1, pass_2) | ✅ 63% (passed_1, passed_2) | ✅ 70% (hit_1) | ✅ 35% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f11 | Renji Kuroda | último chefe | ✅ 100% (final_1, final_2) | ✅ 100% (final_1, final_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 48% (pass_1, pass_2) | ✅ 55% (passed_1, passed_2) | ✅ 57% (hit_1) | ✅ 30% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |
| f12 | Daichi Shirogane | último chefe | ✅ 100% (final_1, final_2) | ✅ 100% (final_1, final_2) | ✅ 100% (taunt_1, taunt_3) | ✅ 35% (pass_1, pass_2) | ✅ 45% (passed_1, passed_2) | ✅ 50% (hit_1) | ✅ 28% (hit_2) | ✅ 100% (win_1, win_2) | ✅ 100% (lose_1, lose_2) | ✅ win_2 (0.0 s) | ✅ lose_2 (0.0 s) | ✅ calado |

Prioridade sobre rival comum (corrida com o chefe e um rival comum `anego_f30` falando quando a corrida acaba):

| Fase | Vitória do chefe | Derrota do chefe |
| --- | --- | --- |
| f01 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f02 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f03 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f04 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f05 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f06 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f07 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f08 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f09 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f10 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f11 | ✅ win_2 na hora | ✅ lose_2 na hora |
| f12 | ✅ win_2 na hora | ✅ lose_2 na hora |

## 4. Conferências do item 3

- **Falas com arquivo mas sem gatilho** (nem gatilho de corrida, nem abertura de alguma fase, nem diálogo): nenhuma ✅
- **Arquivos soltos nas pastas dos chefes** (sem fala ligada): nenhum ✅ (as 7 pastas `game/assets/audio/voices/chefe_0N/` e as 7 `docs/Personagens/<chefe>/voz/` só têm arquivos de falas ligadas)
- **Nomes que não batem** (typo, maiúscula/minúscula, acento, mp3 de origem faltando): nenhum ✅
- **Voz de chefe em rival comum ou no jogador** (rivais, personagens, lista do jogador/cadastro/garagem, sorteio dos bots, servidor): nenhuma ✅
- Mesma voz em mais de um RivalDef de chefe: `chefe_01` em boss_kanto, boss_kanto_02
- **Campos repetidos nos `voz.tres` dos chefes** (o Godot fica com o último): nenhum ✅

## 5. Falas ligadas sem arquivo (Gerar no ElevenLabs)

Nenhuma: as 131 falas próprias dos 7 chefes têm arquivo no jogo.


<!-- GERADO:FIM -->
