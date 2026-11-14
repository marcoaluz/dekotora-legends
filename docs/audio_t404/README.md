# Som novo dos motores, ElevenLabs afinado pelo giro (T-404 / T-414) — o que ouvir

**Nada mudou no som padrão do jogo.** O som novo é uma opção a mais para você comparar:
Opções > Áudio > Som do motor > **"Novo (ElevenLabs afinado)"**.

## O que foi feito

1. 19 clipes de 10 s gerados no ElevenLabs (1.900 créditos; lista em `docs/AUDIO_ELEVENLABS.md`, seção 12).
2. O ElevenLabs não segura um giro fixo. Por isso cada clipe foi **afinado por programa** (`tools/el_engine_t404.py`):
   a linha grave do clipe é esticada até cair exatamente na frequência das explosões de cada giro do jogo
   (700, 1.000, 1.400, 1.900 e 2.500 rpm), pé no acelerador e pé fora.
3. Resultado: 40 loops `game/assets/audio/engines/el_<motor>_<on|off>_<rpm>.ogg` (4 motores × 5 giros × 2).
   Eles entram **só no lugar dos loops do motor**. Todo o resto continua por cima: escapamento de cada peça,
   turbina, estalos, freio-motor, troca de marcha, túnel.

## Como ouvir (arquivos prontos, 26 s cada)

Todos são o som **exato do jogo**, gravado pelo próprio Godot na cena de teste do motor, com o mesmo roteiro:

| Tempo | O que acontece |
| --- | --- |
| 0 a 2,5 s | marcha lenta |
| 2,5 a 15,5 s | pé no fundo, trocando as marchas |
| 15,5 a 19,5 s | solta o acelerador (freio-motor; no V8 com o "jake" ligado) |
| 19,5 s ao fim | freia até parar e volta à lenta |

Ouça um "antes" e logo depois o "novo" do mesmo caminhão:

| Caminhão | Antes (padrão de hoje: loops sintetizados) | Novo (ElevenLabs afinado) |
| --- | --- | --- |
| 6 cil. padrão (comece por este) | `antes_6cil_padrao.wav` | `novo_6cil_padrao.wav` |
| 6 cil., escape reto | `antes_6cil_reto.wav` | `novo_6cil_reto.wav` |
| 6 cil., chaminés | `antes_6cil_chamines.wav` | `novo_6cil_chamines.wav` |
| 6 cil., escape cromado cortado (estalos) | `antes_6cil_cromado.wav` | `novo_6cil_cromado.wav` |
| 6 cil., ouvido de dentro da cabine | `antes_6cil_cabine.wav` | `novo_6cil_cabine.wav` |
| 6 cil. preparado, escape reto | `antes_6cil_prep_reto.wav` | `novo_6cil_prep_reto.wav` |
| V8, chaminés, freio-motor jake | `antes_v8_chamines_jake.wav` | `novo_v8_chamines_jake.wav` |
| Leve (Canter, 4 cil.) | `antes_leve_canter.wav` | `novo_leve_canter.wav` |

## Como ouvir no jogo

- **Na corrida:** Opções > Áudio > Som do motor > "Novo (ElevenLabs afinado)". Vale na próxima corrida.
  Para voltar, escolha "Padrão".
- **Na cena de teste do motor** (editor do Godot): abra `game/scenes/tools/engine_audio_test.tscn` e aperte F6.
  Na linha "Som", clique em "Novo (ElevenLabs afinado)" e use ACELERAR / SOLTAR / DIRIGIR. Dá para trocar de motor,
  turbina e escapamento ali mesmo e comparar com "Loops (padrão)".

## O que as medidas dizem (você ainda não ouviu: confirme de ouvido)

Números completos em `comparacao.txt` (refazer: `python -P tools/audio_t414_compare.py`) e `loops_log.txt`.

**O que está bem (medido):**
- **Emenda dos loops:** sem degrau. O maior salto na emenda fica entre 0,4 e 0,9 do maior salto normal do próprio som
  (limite do teste: 1,5), medido com o decodificador do jogo.
- **Volume:** cada loop novo fica a menos de 0,3 dB do loop de hoje do mesmo motor e giro. Nas demos, o volume total
  fica igual (diferença de 0 a 1,3 dB). Escapamentos, turbina e estalos continuam equilibrados.
- **Peso:** os 40 loops somam 1,09 MB (limite do teste: 1,3 MB). O APK cresce cerca de 1,1 MB.

**O que pode ficar pior (medido):**
- **Menos "tec-tec" das explosões.** A medida abaixo diz quanto o som repete no ritmo das explosões
  (1 = preso ao giro, 0 = sem relação):

  | Motor | Grave: novo / hoje / gravação real | Batida dos médios: novo / hoje / gravação real |
  | --- | --- | --- |
  | 6 cil. acelerando | 0,53 / 0,95 / 0,90 | 0,09 / 0,79 / 0,20 |
  | 6 cil. preparado acelerando | 0,50 / 0,93 / 0,89 | 0,05 / 0,84 / 0,22 |
  | V8 acelerando | **0,18** / 0,74 / (não existe) | 0,07 / 0,50 / (não existe) |
  | Leve acelerando | 0,59 / 0,90 / 0,83 | **0,55** / 0,77 / 0,25 |
  | Pé fora, os 4 motores (novo / hoje) | 0,41 a 0,68 / 0,74 a 0,94 | 0,05 a 0,14 / 0,54 a 0,89 |

  Na prática: a nota grave sobe com o giro, mas misturada com ruído, e as batidas do diesel quase não aparecem
  (menos até que nas gravações reais). O **V8 acelerando** é o mais fraco: soa mais como um rugido sem nota.
  O **leve acelerando** é o melhor dos novos.
- **Mais grave na lenta:** cerca de +4 a +6 dB entre 31 e 125 Hz. Na T-298 você preferiu sons com menos desse zumbido.
- **Mais brilho acelerando:** o "centro" do som sobe de 780 para 1.150 Hz no 6 cil. padrão (nos outros caminhões, de
  +60 a +370 Hz). Pode soar mais vivo ou mais áspero.
- **Pé fora repetido:** o 6 cil. padrão, o preparado e o leve usam a mesma base ao soltar o acelerador. Os clipes
  próprios do preparado (um zumbido de nota só) e do leve (só grave) saíram ruins do ElevenLabs e foram descartados.
- No V8 com freio-motor jake, o "trrr" do jake cobre o resto ao soltar: esse trecho é igual nas duas versões.

## O que decidir

1. **Manter como está:** padrão "loops", som novo só como opção.
2. **Som novo como padrão** nos motores de que você gostar (diga quais).
3. **Apagar o som novo** (−1,1 MB no APK). Os clipes ficam guardados em `audio_backup/t404_fontes/`, para refazer sem
   gastar créditos.
4. **Versão misturada:** o som novo por cima do ritmo dos loops de hoje (timbre novo + batida de hoje). Sem créditos;
   uma tarefa.
5. **Gerar de novo só o V8 acelerando** (cerca de 300 créditos), se o resto agradar.

Custo da T-404: 1.900 créditos de 30.000 (restam 28.100; a reserva de 15.000 para as vozes dos chefes está intacta).

## Refazer

- Loops: `python -P tools/el_engine_t404.py` (usa os mp3 de `audio_backup/t404_fontes/`, não gasta créditos; precisa do
  Blender para converter).
- Demos: `source tools/env.sh && bash tools/render_t404_audio.sh antes` (e `novo`). Abre uma janela do Godot por demo.
- Medidas: `python -P tools/audio_t414_compare.py`.
