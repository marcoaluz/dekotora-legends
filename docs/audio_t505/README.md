# Som do motor RECRIADO para cada cabine (T-505): o que ouvir

**T-506 (2026-11-25):** estes sons agora são **itens para comprar** na garagem (MECÂNICA > SOM), um por caminhão; sem comprar,
todo caminhão toca o padrão (`cab_chata.wav`). Nomes na loja: americana = Trovão V8, japonesa alta = Seda Turbo, plana larga =
Estradeiro, plana de 4 faróis = Cano Cantor, Canter = Marimbondo. A **curta não entra no jogo** (o arquivo `cab_curta.wav` fica
aqui só como registro). As instruções "como ouvir no jogo" abaixo são da T-505 (pela cabine) e não valem mais: veja
`docs/CONFERENCIA_MARCO.md`, T-506.

Você pediu: "pegar o som do motor padrão e recriar para as outras cabines, para cada um ter o seu próprio som". Agora
é isso: cada cabine tem **gravações próprias**, geradas no ElevenLabs e afinadas pelo giro, no mesmo método do som padrão
(T-404). Não é mais um filtro por cima do mesmo som (o ajuste da T-501 virou só reserva).

## O que foi feito

1. **Cara chata (a padrão)**: continua com o som padrão de hoje (T-404), agora **sem** o abafado da T-501 por cima.
2. **As outras 6 cabines**: para cada uma, 3 clipes novos no ElevenLabs (marcha lenta, pé no fundo, pé fora), com um
   pedido que descreve aquele caminhão e o escape dele. Depois, igual à T-404, cada clipe foi afinado por programa para cair
   exatamente no giro do jogo (700, 1.000, 1.400, 1.900 e 2.500 rpm) e virou 10 loops por cabine
   (`game/assets/audio/engines/el_cab_<cabine>_<on|off>_<rpm>.ogg`). Cada cabine também recebeu um "tom" próprio (mais
   grave, mais fino, anasalado, metálico...) gravado dentro dos loops.
3. Por cima continua tudo o que já existia: escapamento de cada peça, turbina, estalos, freio-motor, troca de marcha, túnel.
4. Créditos: **1.980** (23 clipes; 18 usados e 5 descartados porque saíram só com grave). A reserva das vozes dos chefes
   está intacta. Detalhes em `docs/AUDIO_ELEVENLABS.md`, seção 14.

| Cabine | O que o pedido descreveu | Como deve soar |
| --- | --- | --- |
| **Cara chata** (padrão) | o som padrão de hoje (T-404) | o de sempre |
| **Japonesa alta** | caminhão moderno de teto alto, 6 cil. turbo refinado | fina, limpa e rápida, a mais brilhante |
| **Curta japonesa** | caminhão curto, 6 cil. pequeno de escape curto | nervosa, anasalada, batida rápida |
| **Americana** | capô comprido, V8 diesel grande com chaminés | a mais grave, rouca, rugindo |
| **Plana larga** | caminhão de estrada largo, 6 cil. grande e macio | redonda e cheia, sem aspereza |
| **Plana de 4 faróis** | caminhão de obra antigo, cano de aço que "canta" | metálica e rouca no médio |
| **Curta do Canter** | caminhão leve, 4 cil. pequeno, cabine de lata | leve e zunida |

## Como ouvir (arquivos prontos, 26 s cada)

São o som **exato do jogo**, gravado pelo próprio Godot na cena de teste do motor, com o mesmo roteiro da T-501:

| Tempo | O que acontece |
| --- | --- |
| 0 a 2,5 s | marcha lenta |
| 2,5 a 15,5 s | pé no fundo, trocando as marchas |
| 15,5 a 19,5 s | solta o acelerador |
| 19,5 s ao fim | freia até parar e volta à lenta |

Todos com o mesmo caminhão (6 cil. padrão, turbina simples, escape padrão; o Canter com o motor leve dele).
Comece pela **chata** (o padrão) e depois ouça as outras:

| Arquivo (nesta pasta) | Cabine | Para comparar com o ajuste da T-501 (mesmo roteiro) |
| --- | --- | --- |
| `cab_chata.wav` | Cara chata (padrão) | `docs/audio_t501/antes_6cil.wav` (é o mesmo som) |
| `cab_jac.wav` | Japonesa alta | `docs/audio_t501/cab_jac.wav` |
| `cab_curta.wav` | Curta japonesa | `docs/audio_t501/cab_curta.wav` |
| `cab_americana.wav` | Americana | `docs/audio_t501/cab_americana.wav` |
| `cab_flat_wide.wav` | Plana larga | `docs/audio_t501/cab_flat_wide.wav` |
| `cab_flat_quad.wav` | Plana de 4 faróis | `docs/audio_t501/cab_flat_quad.wav` |
| `cab_canter.wav` | Curta do Canter | `docs/audio_t501/cab_canter.wav` (e `antes_leve.wav`, o Canter de hoje) |

Medidas das amostras: `medidas.txt`. Medidas dos loops: `comparacao.txt` (quanto cada cabine fica longe das outras) e
`loops_log.txt` (afinação e emenda de cada loop); imagens de conferência de cada loop em `loops/`.

## O que as medidas dizem (você ainda não ouviu: confirme de ouvido)

- **Todas diferentes:** o par mais parecido (curta x plana de 4 faróis) fica a 3,8 na escala em que 1 = "claramente
  diferente"; a maioria dos pares passa de 6. A do Canter também ficou diferente do Canter de hoje (3,2).
- **Brilho acelerando** (o "centro" do som): japonesa alta 1.180 Hz (a mais brilhante), Canter 1.010, chata 940, curta 530,
  plana de 4 faróis 500, plana larga 430, americana 310 (a mais grave).
- **Altura da nota** a 1.400 rpm: japonesa alta uma oitava acima do padrão; americana 7 semitons abaixo.
- **Volume:** cada loop fica a menos de 0,2 dB do motor que ele substitui (trocar de cabine não muda o volume da corrida).
- **Emenda:** sem degrau em nenhum dos 60 loops.
- **Pode ficar pior:** os clipes do ElevenLabs saem com muito grave; a americana, a plana larga e a de 4 faróis ficaram bem
  mais escuras que o padrão (de propósito nas duas primeiras; na de 4 faróis o "metálico" pode ter ficado fraco). A curta
  saiu menos aguda do que o nome sugere (as 2 tentativas dela vieram escuras): o que a separa é a batida rápida, não o brilho.
  No celular (alto-falante pequeno, quase sem grave) as escuras devem soar mais baixas que as outras. Diga quais quer refazer.
- Ao soltar o acelerador, nas 6 com turbina, o "pssh" da turbina domina o trecho: ali elas soam parecidas.

## Como ouvir no jogo

- **Garagem:** MODELO > Cabine, toque numa cabine: a ficha tem o botão **OUVIR** (o motor do caminhão em edição com aquela
  cabine). Na aba MECÂNICA, o OUVIR de motor/turbo/escape usa a cabine do caminhão.
- **Corrida:** o som vem da cabine do caminhão **principal**. Os rivais (no PC) também tocam o som da cabine que mostram.
- **Cena de teste do motor** (editor do Godot): abra `game/scenes/tools/engine_audio_test.tscn` e aperte F6. Na linha
  **Cabine**, escolha uma e use ACELERAR / SOLTAR / DIRIGIR.

## Quando o som recriado NÃO toca (reserva = ajuste da T-501)

- Motor comprado **6 cil. preparado** ou **V8**: toca o som daquele motor (com o ajuste da T-501 da cabine por cima).
- Opções > Áudio > Som do motor diferente de "Novo (ElevenLabs afinado)".
- Rivais no **celular** (lá os rivais ainda usam os loops leves, para não pesar).
- Faltando algum dos 10 arquivos da cabine.
- `-- --cab-sound=off` ou `cab_sounds = false` em `game/data/audio/engine_audio.tres`: nenhuma cabine (som de antes).

## Refazer

- Clipes: `python -P tools/gen_engine_t505.py --list` (mostra o que existe; gerar de novo gasta créditos).
- Loops (sem gastar créditos; precisa do Blender): `"$PY_BLENDER" -P tools/el_cab_t505.py` e depois
  `"$PY_BLENDER" -P tools/audio_t505_compare.py`, com `PY_BLENDER=/d/Blender/5.2/python/bin/python.exe` e `source tools/env.sh`.
- Amostras: `source tools/env.sh && bash tools/render_t505_audio.sh` (abre uma janela por arquivo, ~50 s cada) e
  `"$BLENDER" -b -P tools/audio_t505_samples.py`.
