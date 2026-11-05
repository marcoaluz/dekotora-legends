# Som do motor pelos seus favoritos (T-298) — o que ouvir

Todos os arquivos são o som **exato do jogo** (gravado pelo próprio Godot na cena de teste do motor), com o mesmo
roteiro de 26 s:

| Tempo | O que acontece |
| --- | --- |
| 0 a 2,5 s | **marcha lenta** |
| 2,5 a 15,5 s | **aceleração** com o pé no fundo, **trocando as marchas** (o giro cai e volta a subir) |
| 15,5 a 19,5 s | solta o acelerador: **freio-motor** (no V8 com o freio-motor "jake" ligado, o ronco "trrr") |
| 19,5 s ao fim | freia até parar (chiado do freio a ar) e volta à lenta |

## Ouça primeiro (o caminhão padrão, 6 cil. com turbina e escapamento padrão)

1. `antes_6cil_padrao.wav`: o que o jogo tocava até hoje (gravação real do Iveco, modo "Gravação real").
2. `depois_6cil_padrao.wav`: **o novo padrão** (loops sintetizados com o 6 cil. refeito pelos seus favoritos).
3. `eleven_6cil_padrao.wav`: o som antigo do ElevenLabs, que você também escolheu, para comparar.

Se quiser ouvir só o motor, sem estrada, vento nem turbina: `previa_6cil_loops_antes.wav` × `previa_6cil_loops_depois.wav`.

## Os outros caminhões (antes × depois × ElevenLabs)

| Caminhão | Antes (padrão até hoje) | Depois (novo padrão) | ElevenLabs |
| --- | --- | --- | --- |
| 6 cil. preparado, escape reto | `antes_6cil_prep_reto.wav` | `depois_6cil_prep_reto.wav` | `eleven_6cil_prep_reto.wav` |
| 6 cil., escape cromado cortado (estalos) | `antes_6cil_estalos.wav` | `depois_6cil_estalos.wav` | `eleven_6cil_estalos.wav` |
| 6 cil., ouvido de dentro da cabine | `antes_6cil_cabine.wav` | `depois_6cil_cabine.wav` | `eleven_6cil_cabine.wav` |
| V8, chaminés, freio-motor | `antes_v8_chamines_jake.wav` | `depois_v8_chamines_jake.wav` | `eleven_v8_chamines_jake.wav` |
| Leve (Canter, 4 cil.) | `antes_leve_canter.wav` | `depois_leve_canter.wav` | (não existe) |

`antes_loops_6cil_padrao.wav` = os loops sintetizados de antes, sem o ajuste de hoje (equivale a
`docs/audio_t197/depois_6cil_padrao.wav`, que você não escolheu).

O V8 não mudou (você gostou dele como estava): o "antes" e o "depois" são iguais de propósito.

## O que a análise mostrou

O que os 8 favoritos têm em comum:

1. **Pouco "zumbido" grave entre 60 e 125 Hz** quando acelera. É a diferença mais forte: −10,7 dB nos favoritos
   contra −5,9 dB nos outros. O peso vem do ronco de 125 a 500 Hz (e, no ElevenLabs, de um grave bem fundo, abaixo de 60 Hz).
2. **Mais "voz" nos médios** (500 Hz a 4 kHz): brilho médio acelerando 783 Hz contra 674 Hz, e mais da metade da
   energia acima de 300 Hz (a parte que o alto-falante do celular toca).
3. **Mais vida**: o som muda mais de um instante para o outro e balança mais devagar (4 a 15 vezes por segundo).
   Isso vem sobretudo dos três do ElevenLabs.
4. A lenta **não fica muito abaixo** da aceleração (6,5 dB de diferença contra 8,2 dB).

O que separava os que você não escolheu:

- **gravação real (as 3)**: grave forte demais numa faixa só e um "buraco" entre 125 e 500 Hz (−13 a −17 dB): soa
  como motor pequeno e oco;
- **sintetizador novo (os 3)**: lenta muito baixa (12 dB abaixo da aceleração) e escuro;
- **6 cil. padrão sintetizado puro (3 vezes)**: o zumbido de 60 a 125 Hz mandava no som e era escuro (359 Hz).
  Com estalos ou de dentro da cabine, você gostou;
- **preparado com escape reto, no jogo**: a camada de ronco aberto alta demais (−1 dB) deixava o som fino e áspero
  (sem ela, na prévia, você gostou);
- **Canter, no jogo**: 3 dB mais baixo que os outros na lenta, sumia embaixo do barulho da estrada (na prévia, você gostou);
- **turbina simples**: o assobio em 1,45 kHz ficava 7 dB acima do motor nos dois rejeitados que a tinham.

O que mudou no jogo: o padrão voltou aos **loops sintetizados**; o 6 cil. padrão foi refeito com menos zumbido e mais
médios (o preparado, o V8 e o Canter ficaram como você gostou); o escapamento padrão ganhou um pouco de ronco aberto
quando acelera (só no seu caminhão); o escape reto ficou menos áspero (−4 dB); a turbina simples ficou 3 dB mais baixa;
o Canter ficou 2 dB mais alto. Todos os modos continuam em Opções > Áudio > Som do motor, e agora também o
**Antigo (ElevenLabs)**.

Limite honesto: são 8 favoritos contra 12, gravados em roteiros diferentes; as comparações que mais valem são as do
mesmo roteiro. A "distância aos favoritos" em `analise.txt` (menor = mais parecido; os favoritos dão 0,73 e os outros
1,00) caiu em 5 dos 6 caminhões (o V8 não mudou). No 6 cil. padrão do jogo, os loops antigos dão 0,67 e os novos
0,81, porque a estrada, o vento e a turbina sujam os agudos dessa medida; na prévia só do motor, os novos ficam mais
perto (1,08 → 0,94). Quem decide é o seu ouvido.

Detalhes e números em `analise.txt` (gerado por `python -P tools/audio_t298_analyze.py`).

## Para gravar de novo

`source tools/env.sh && bash tools/render_t298_audio.sh depois` (abre uma janela por arquivo; `antes` = modo
"Gravação real", `eleven` = som antigo). Análise: `python -P tools/audio_t298_analyze.py docs/audio_t298/*.wav`.
