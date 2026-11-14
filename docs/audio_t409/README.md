# T-409: som do raio da largada e TAM TAM TAM da chegada (antes e depois)

Abra os arquivos desta pasta com dois cliques (qualquer player toca WAV). Ouça de fone e também no alto-falante do celular.

| Arquivo | O que é |
| --- | --- |
| `antes_raio_largada.wav` | o raio da abertura do duelo como está hoje (`duel_thunder.mp3`, ElevenLabs, 3 s) |
| `depois_raio_largada.wav` | o raio novo (`duel_bolt_t409.wav`, 2,1 s): mesmo trovão, com estalo elétrico na hora do clarão, mais corpo no grave e cauda mais curta |
| `depois_chegada_tam_tam_tam.wav` | o som novo da chegada sozinho (`finish_slam_t409.wav`, 1,3 s): três batidas graves, a última mais forte e com eco curto |
| `antes_chegada_sequencia.wav` | a chegada como está hoje, sem o motor: linha aos 0,5 s, nenhum efeito na passagem, jingle e carimbo da tela de resultado aos 3,1 s |
| `depois_chegada_sequencia.wav` | igual, com o TAM TAM TAM aos 1,77 s (quando o caminhão cruza a tela) |

## Onde toca no jogo

- **Raio**: só na abertura completa do duelo da campanha (1 contra 1, primeira vez contra o rival), aos 7,12 s da
  abertura, junto com o clarão. Com "Reduzir clarões" ligado, toca 4 dB mais baixo. O ronco distante que aparece quando os
  guardiões sobem e o trovão da chuva continuam com o som antigo.
- **TAM TAM TAM**: toca quando o seu caminhão cruza a linha de chegada. Depois do corte para a câmera lateral, a 1ª batida
  cai quando a câmera fica bem de lado (1,27 s depois da linha) e a 3ª quando o corte acaba (1,9 s). Toca uma vez só e
  acaba antes de a tela de resultado abrir. Também toca quando você chega em 2º; não toca quando o tempo acaba. Usa o
  volume de **Efeitos** das Opções (no zero, fica mudo).

## Como foi feito

`python -P tools/synth_t409_sfx.py` (numpy, semente fixa: rodar de novo gera os mesmos arquivos). Base: o trovão atual e o
taiko do jogo (`vs_taiko_hit`, o mesmo do título DUELO e do carimbo do resultado). Antes de rodar, os mp3 originais são
decodificados para `audio_src/t409/`; o comando está no início do script. Os originais (`duel_thunder.mp3`, `duel_thunder.wav`,
`vs_taiko_hit.mp3`) continuam no projeto, sem nenhuma mudança. Para voltar ao raio antigo, apague `duel_bolt_t409.wav` e o
`.import` ao lado: o jogo volta sozinho para o `duel_thunder`. Sem `finish_slam_t409.wav`, a chegada volta a ficar sem efeito,
como antes.
