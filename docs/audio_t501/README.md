# Som do motor de cada cabine (T-501): o que ouvir

**T-505 (2026-11-25):** este ajuste virou reserva; o som de cada cabine agora vem de loops próprios recriados no ElevenLabs. Ouça `docs/audio_t505/README.md`.

**T-506 (2026-11-25):** a cabine não escolhe mais o som: todo caminhão toca o padrão e 5 destes perfis viraram sons de motor para comprar (garagem, MECÂNICA > SOM). O OUVIR da ficha da cabine saiu.

Cada uma das 7 cabines tem agora o **seu próprio som de motor**, feito a partir do **som principal** (os loops do
ElevenLabs afinados pelo giro, da T-404). **Nenhum áudio novo**: nada foi pedido ao ElevenLabs, o modelo Fable não foi
usado, e o pacote Android **não cresce** (só 7 arquivos de dados, ~5 KB no total).

A cabine só mexe no som em tempo de execução, com peças que o jogo já tinha:
- **tom** pelo giro (mais grave, ou sobe mais rápido com a rotação);
- **equalizador** do escape (grave, corpo, "latido" do médio, brilho);
- **abafador** (filtro que corta os agudos) e **ressonância** (o cano que "canta");
- **aspereza** (distorção; no celular vira mais médio/agudo no equalizador, que é mais leve);
- **mistura** das camadas (acelerando, soltando, escape aberto, turbina);
- **ronco grave**: o mesmo loop do motor uma oitava abaixo, só os graves (americana e plana larga).

O escapamento e as peças de escape (T-347) continuam somando por cima: cabine × escapamento dá um som diferente.

## As 7 personalidades

O quadro completo, com todos os números, está em `perfis.md` (gerado pelo `tools/gen_t501_cab_sounds.py`).

| Cabine | Como soa |
| --- | --- |
| **Cara chata** (a padrão) | Abafada e encorpada: o motor fica debaixo da cabine, cheio no corpo e sem brilho. |
| **Japonesa alta** | Fina, rápida e limpa: o tom sobe junto com o giro e a turbina aparece mais. |
| **Curta japonesa** | Nervosa e anasalada: nota aguda com um "honk" no médio, solta rápido. |
| **Americana** | Grave e rouca: nota baixa, aspereza no escape e um rugido grave por baixo. |
| **Plana larga** | Redonda e larga: grave cheio de estrada, sem aspereza, com um ronco grave leve. |
| **Plana de 4 faróis** | Clássica de obra: metálica e rouca no médio, cano que "canta", escape aberto mais alto. |
| **Curta do Canter** | Leve e zunida: a mais aguda, cabine de lata que ressoa e um chiado em cima. |

## Como ouvir (arquivos prontos, 26 s cada)

São o som **exato do jogo**, gravado pelo próprio Godot na cena de teste do motor, com o mesmo roteiro:

| Tempo | O que acontece |
| --- | --- |
| 0 a 2,5 s | marcha lenta |
| 2,5 a 15,5 s | pé no fundo, trocando as marchas |
| 15,5 a 19,5 s | solta o acelerador |
| 19,5 s ao fim | freia até parar e volta à lenta |

Todos com o mesmo caminhão (6 cilindros, turbina simples, escape padrão). Ouça **primeiro o "antes"** e depois as cabines:

| Arquivo | O que é |
| --- | --- |
| `antes_6cil.wav` | o som de hoje, sem cabine (comece por este) |
| `cab_chata.wav` | Cara chata |
| `cab_jac.wav` | Japonesa alta |
| `cab_curta.wav` | Curta japonesa |
| `cab_americana.wav` | Americana |
| `cab_flat_wide.wav` | Plana larga |
| `cab_flat_quad.wav` | Plana de 4 faróis |
| `antes_leve.wav` | o Canter de hoje (motor leve), sem cabine |
| `cab_canter.wav` | Curta do Canter |

As medidas (volume, "centro" do som, grave e brilho de cada um contra o "antes") estão em `medidas.txt`.

**O que as medidas dizem** (você ainda não ouviu: confirme de ouvido):
- **Volume acelerando:** todas as cabines ficam a menos de 0,7 dB do som de antes (o volume de cada uma foi acertado).
- **Volume na lenta:** de −3,3 dB (curta japonesa, a mais "magra") a +1,2 dB (plana larga). As finas ficam um pouco mais
  baixas parada, as grossas um pouco mais altas.
- **Grave:** a americana tem +15 pontos de grave na lenta e +9 acelerando; a curta, −26 e −12.
- **Brilho acelerando:** japonesa alta +8 pontos, Canter +8, curta +7, plana de 4 faróis +6; cara chata −4.
- **"Centro" do som acelerando:** de −248 Hz (cara chata, a mais abafada) a +361 Hz (Canter).

## Como ouvir no jogo

- **Garagem:** MODELO > Cabine, toque numa cabine: a ficha tem o botão **OUVIR** (o motor do caminhão em edição com
  aquela cabine). Na aba MECÂNICA, o OUVIR de motor/turbo/escape já usa a cabine do caminhão.
- **Corrida:** o som vem da cabine do caminhão **principal** (o da corrida). Os rivais também soam pela cabine que mostram.
- **Cena de teste do motor** (editor do Godot): abra `game/scenes/tools/engine_audio_test.tscn` e aperte F6. Na linha
  **Cabine**, escolha uma (ou "Nenhuma (antes)") e use ACELERAR / SOLTAR / DIRIGIR.
- **Desligar para comparar:** rode o jogo com `-- --cab-sound=off`, ou ponha `cab_sounds = false` em
  `game/data/audio/engine_audio.tres`: todas as cabines voltam ao som de antes.

## Mudar o som de uma cabine

Abra `tools/gen_t501_cab_sounds.py`, mude os números na tabela `CABS` e rode `python -I tools/gen_t501_cab_sounds.py`.
Depois, para ouvir de novo: `source tools/env.sh && bash tools/render_t501_audio.sh` (abre uma janela por arquivo,
~50 s cada) e `"$BLENDER" -b -P tools/audio_t501_measure.py` para as medidas.
