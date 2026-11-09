# Som próprio de cada escapamento + motor mais real (T-347) — o que ouvir

Todos os arquivos são o som **exato do jogo**, gravado pelo próprio Godot na cena de teste do motor, com o mesmo
roteiro de 26 s e o **mesmo caminhão** (6 cil. padrão com turbina simples). Só muda o escapamento, então a diferença que
você ouve é do escapamento.

| Tempo | O que acontece | O que prestar atenção |
| --- | --- | --- |
| 0 a 2,5 s | marcha lenta | a lenta agora "respira" (balança de leve, como o governador de um diesel de verdade) |
| 2,5 a 15,5 s | pé no fundo, trocando as marchas | o "vruum" na pisada; o ronco ABRE conforme acelera; em cada troca: corte, estalo (nos escapes que estalam), "pssh" da turbina e a retomada |
| 15,5 a 19,5 s | solta o acelerador | estalos / "bwap" de cada escapamento, freio-motor |
| 19,5 s ao fim | freia até parar e volta à lenta | chegada: a lenta dá uma caidinha e assenta |

Use fone de ouvido ou caixa de som (no alto-falante do celular os graves somem).

## 1. Os 4 escapamentos da oficina (aba MECÂNICA), antes × depois

| Escapamento | Antes (até hoje) | Depois (T-347) | O que mudou |
| --- | --- | --- | --- |
| Escape padrão | `antes_padrao.wav` | `depois_padrao.wav` | quase igual de propósito (é o som que você aprovou); ganhou o "vruum", a troca de marcha e a lenta viva |
| Escape direto esportivo (rouco) | `antes_reto.wav` | `depois_reto.wav` | rouco de verdade (aspereza no escape), estalo seco ao tirar o pé e às vezes na troca, turbina mais presente |
| Chaminés verticais (grave potente) | `antes_chamines.wav` | `depois_chamines.wav` | bem mais grave e "fechado" na lenta, abre quando pisa, "bwap" grave ao soltar |
| Escape cromado cortado (estalos) | `antes_cromado.wav` | `depois_cromado.wav` | os mesmos estalos que você gostou, mais brilho e estalo na troca de marcha |

## 2. Os escapamentos altos (DECORAÇÃO > lado, encaixe "escapamentos altos") — antes eram só visuais

Antes da T-347 essas peças **não mudavam o som**: com qualquer uma delas o caminhão soava igual a `antes_padrao.wav`.
Agora cada uma tem som próprio, que **soma** ao escapamento da oficina (todas abaixo estão com o escape padrão):

| Peça | Arquivo | Som |
| --- | --- | --- |
| Escapamentos altos cromados | `depois_alto_cromados.wav` | mais grave e encorpado, ronco que "ecoa" no cano alto, "bwap" leve ao soltar |
| Chaminé em J com fendas âmbar | `depois_alto_j_ambar.wav` | a curva do J abafa os agudos e "buzina" nos médios; borbulha ao tirar o pé |
| Chaminé dupla com ponta neon | `depois_alto_neon_duplo.wav` | dois canos: mais corpo e mais volume, ronco aberto mais forte |
| Saída lateral tripla acesa | `depois_alto_lateral_tripla.wav` | rasgado e brilhante, estalos secos ao soltar e na troca |

Como são somados, cada combinação soa diferente (4 escapes × 5 opções de escapamento alto = 20 sons).

## 3. Outros

| Arquivo | O que é |
| --- | --- |
| `antes_padrao_cabine.wav` × `depois_padrao_cabine.wav` | ouvido de dentro da cabine (câmera de dentro): o escape vai abafado, os estalos ficam mais baixos |
| `depois_padrao_tunel.wav` | o mesmo caminhão dentro de um túnel (eco do concreto; no jogo liga sozinho ao entrar no túnel e desliga ao sair) |
| `depois_reto_sem_turbo.wav` | escape reto sem turbina: dá para ouvir só o escape (sem o assobio e o "pssh") |
| `depois_v8_chamines_alto.wav` | V8 com turbina dupla, chaminés, freio-motor e os escapamentos altos cromados |

## O que a medição mostrou (`analise.txt`)

- **Antes**, os 4 escapamentos da oficina eram quase o mesmo som: diferença média entre eles de **0,36 dB** (bandas de
  frequência + brilho). **Depois: 1,41 dB** (4 vezes mais). Exemplos: o reto tem 3,7 dB menos grave (60–125 Hz) que as
  chaminés e é bem mais brilhante (875 Hz × 564 Hz de "brilho" acelerando, mais de meia oitava).
- Os escapamentos altos, que antes não mudavam nada (0 dB), agora diferem 0,81 dB entre si e do padrão, além dos estalos.
- **O som abre com o acelerador**: a relação brilho acelerando / brilho na lenta subiu de 1,2–1,3 para 1,45–1,7 em todos.
- **Volume igual ao de antes** (±0,6 dB): o tom muda a cor, não o volume. O padrão ficou no mesmo nível (−27,0 × −27,1 dBFS
  acelerando), com um pouco mais de agudo por causa do "pssh" baixinho nas trocas.
- Contagem no jogo (cena de teste com `--synth-log`): no roteiro, o reto dá 7 estalos (soltar + trocas + reduções), o
  cromado 7 e a J âmbar 2; o padrão nenhum.

## Honestidade: o que ficou claramente melhor e o que é ajuste fino

**Claramente melhor**
- Cada escapamento agora soa diferente de verdade, inclusive os escapamentos altos (antes eram só visuais).
- Os estalos ao tirar o pé são de famílias diferentes (estalo, estalo seco, "bwap" grave) e o primeiro sai logo depois de
  soltar (antes podiam nem aparecer).
- Troca de marcha mais viva: corte, estalo (nos que estalam), assobio da turbina caindo e voltando, "pssh" e o "vruum" da
  retomada. Na redução, o blip.
- Eco do túnel na corrida (liga sozinho).

**Ajuste fino (sutil, ouça com fone)**
- A lenta "respirando" (±0,6% de tom) e a caidinha ao parar.
- Cabine: o escape vai pelo abafado de antes e os estalos ficam mais baixos; a diferença para o "antes" é pequena.
- O padrão ficou quase igual de propósito (é o som que você aprovou).

**Limite**: o "corpo" do motor (as explosões) continua sendo o mesmo motor; o escapamento muda o timbre, o ronco, os
estalos e como o som abre. Para ficar ainda mais real precisaríamos de gravações de verdade de cada tipo de escape
(ver "Decisões" no relatório da tarefa).

## 4. Para ouvir no jogo (cena de teste)

1. Abra o Godot, projeto `game/`, e abra a cena `res://scenes/tools/engine_audio_test.tscn` (no painel FileSystem,
   pasta `scenes/tools`). Aperte **F6** (rodar a cena atual).
2. À esquerda escolha **Escapamento** (Padrão / Reto / Chaminés / Cromado) e, logo abaixo, a linha nova
   **"Escapamento alto (peça, soma ao escape)"** (Nenhum ou uma das 4 peças).
3. Aperte **DIRIGIR**: toca o mesmo roteiro das gravações (lenta, acelera trocando marcha, solta, freia, lenta).
   **ACELERAR 0→100%** e **SOLTAR** servem para ouvir só a subida e só o "soltar o pé" (estalos).
4. Ligue **"Dentro da cabine"** para ouvir de dentro, e **"Dentro de um túnel (eco)"** para o eco.
5. Na corrida é automático: o som segue o escape da oficina **e** o escapamento alto montado no caminhão. Os outros
   jogadores (online) também ouvem o seu, e os rivais offline soam com o escapamento alto que eles mostram.
6. Na garagem: aba MECÂNICA, o botão **OUVIR** dos escapamentos já toca com o escapamento alto que está montado; e a
   ficha de cada escapamento alto (DECORAÇÃO > lado > escapamentos altos) ganhou um botão **OUVIR** (o seu caminhão com
   aquela peça, mesmo antes de comprar).

Todos os modos de Opções > Áudio > Som do motor continuam. O som próprio do escapamento vale em "Loops (padrão)",
"Gravação real", "Sintetizador" e "Mistura". **"Antigo (ElevenLabs)" ficou exatamente como era.**

## 5. Gravar de novo / medir

- Gravar: `source tools/env.sh && bash tools/render_t347_audio.sh depois` (abre uma janela por arquivo, ~1 min cada).
  `antes` só faz sentido com o código de antes da T-347.
- Medir: `python -P tools/audio_t347_compare.py docs/audio_t347` → `analise.txt`.
- Custo de CPU dos efeitos: `powershell -ExecutionPolicy Bypass -File tools/bench_t347_fx.ps1` (e com `-Light`, `-Tunnel`).
