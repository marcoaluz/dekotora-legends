# Imagens dos 3 rivais comuns (T-607)

Pedido do Marco (2026-12-04): as imagens de Trovão Rosa, Dragão de Aço e Lua Cromada estão feias. Vamos fazer imagens
novas no mesmo estilo dos chefes. **Ainda não foram geradas**: em 2026-12-04 a Meshy tinha 161 créditos, e a reserva
intocável é de 150. Gerar quando houver créditos, pela sessão do Claude (MCP da Meshy) ou pelo Marco no site.

Nomes (Marco 2026-12-05, T-614): um jovem, uma mulher e um homem mais velho. Cada rival ganha nome e sobrenome,
e o nome antigo vira o apelido, como nos chefes (ex.: Reika Nakamura, apelido "Gótica"):
Sakura Tachibana "Trovão Rosa" (mulher, ~30), Tetsuji Tatsumi "Dragão de Aço" (mais velho, ~58; tetsu = ferro,
tatsu = dragão) e Hikaru Tsukishima "Lua Cromada" (jovem, ~20; tsuki = lua, hikaru = brilhar). No jogo desde a T-615
(nome em cima, apelido embaixo).

**Sem expressões (Marco 2026-12-05):** os rivais comuns terão só UMA imagem cada, usada como foto pequena (retrato
recortado no busto) e foto grande (abertura da corrida). Custo: 6 créditos por rival = **18 os 3** (até ~36 se
precisar repetir). A seção 2 (expressões) não se aplica a eles.

Limite: não existe limite de imagens por tipo de personagem. O único limite são os créditos.

## Custo

| Item | Modelo | Créditos |
| --- | --- | --- |
| 1 imagem base por rival (texto para imagem, corpo inteiro) | nano-banana-2, proporção 3:4 | 6 |
| 5 expressões por rival (imagem para imagem, a partir da base aprovada) | nano-banana-2, proporção 3:4 | 5 × 6 = 30 |
| **Por rival** | | **36** |
| **Os 3 rivais** (+ até ~18 de repetições) | | **108 a 126** |

Ordem: gerar a base de UM rival, conferir o estilo, e só depois seguir com os outros.

## 1. Imagem base (texto para imagem, nano-banana-2, 3:4)

**Bloco comum (igual nas 3):**

```
Full-body character concept of a Japanese dekotora truck driver for a racing game, standing straight facing the camera,
arms slightly away from the body (relaxed A-pose, hands open and visible, nothing in the hands, no hands in pockets),
feet apart. Semi-realistic game art style, photographic lighting, sharp detail on face and clothes. Plain dark charcoal
grey studio background, soft frontal key light with a subtle rim light. Vertical 3:4. No text, no watermark, no logo.
Same style as a set of boss portraits for a Japanese truck racing game.
```

| Rival | Linha do personagem (acrescente ao bloco comum) |
| --- | --- |
| **Sakura Tachibana**, apelido **Trovão Rosa** (`trovao_rosa`, a mulher, ~30 anos, caminhão baú rosa, kanji 桜, voz durona de 30 anos) | `Japanese woman about 30, tough "big sister" (anego) attitude, confident half smile, sharp eyes, long black hair with bright pink streaks tied in a high ponytail, small cherry-blossom tattoo on the neck. Cropped white tokkō-fuku style jacket with pink cherry blossoms and the kanji 桜 embroidered on the back, pink sarashi wrap, black wide work pants, white sneakers, pink headband.` |
| **Tetsuji Tatsumi**, apelido **Dragão de Aço** (`dragao_aco`, o homem mais velho, ~58 anos, caçamba, kanji 鉄竜, voz oyaji_m60 de 60 anos desde a T-616) | `Japanese man about 58, veteran ex-yankii trucker, weathered tanned face with deep wrinkles and a confident, intimidating grin, grey slicked-back pompadour with a few dark strands, thick grey moustache, broad heavy shoulders, small scar on the eyebrow. Dark steel-grey jinbei work jacket open over a white tank top, embroidered silver dragon on the jacket, baggy black tobi work pants tucked into steel-toe boots, thick gold chain, work gloves hanging from the belt.` |
| **Hikaru Tsukishima**, apelido **Lua Cromada** (`lua_cromada`, o jovem, ~20 anos, caminhão-tanque, kanji 月光, voz rookie_m18 de 18 anos desde a T-616) | `Japanese young man about 20, calm, polite and elegant rookie, cool focused eyes, youthful smooth face, neat medium-length black hair with a silver-dyed fringe parted to one side, thin silver-rimmed glasses, slim build. Clean navy blue driver uniform jacket with a silver crescent moon emblem on the chest, white shirt, dark tie loosened slightly, grey work pants, polished black shoes, white driving gloves.` |

## 2. As 5 expressões (imagem para imagem, nano-banana-2, 3:4, referência = imagem base aprovada)

Para as expressões 2 a 5, use a `_neutral` aprovada como referência, para o rosto ficar igual.

**Bloco comum:**

```
Photorealistic head-and-shoulders portrait of the SAME person as in the reference image. Keep the same face, hair,
glasses, accessories and clothes as the reference. Bust framing from the top of the head to mid-chest, centered,
looking straight at the camera, vertical 3:4. Plain dark charcoal grey studio background, soft frontal key light with a
subtle rim light, realistic skin texture, sharp focus. Part of a matching set of portraits for a Japanese dekotora truck
racing game. No text, no watermark, no hands in the frame.
```

| Arquivo | Linha da expressão |
| --- | --- |
| `<id>_neutral.png` | `Expression: calm, confident and neutral, mouth closed.` |
| `<id>_talk.png` | `Expression: talking mid-sentence, mouth open, eyebrows slightly raised, lively.` |
| `<id>_win.png` | `Expression: proud victorious grin showing the teeth, chin up, eyes narrowed with pride.` |
| `<id>_lose.png` | `Expression: frustrated defeat, gritted teeth, looking down and to the side, eyebrows knitted.` |
| `<id>_angry.png` | `Expression: furious shouting, mouth wide open, eyes wide, leaning slightly toward the camera.` |

`<id>` = `trovao_rosa`, `dragao_aco` ou `lua_cromada`.

Confira cada resultado antes da próxima: o mesmo rosto, o mesmo enquadramento dos chefes, fundo liso escuro e sem
texto. Se o estilo não bater, não insista: pare e ajuste o prompt.

## 3. Depois de aprovar (no jogo)

1. Salvar em `docs/Personagens/<Nome> - Rival/` (`<id>.png` base + as 5 expressões, 896×1200).
2. Fundo transparente: `blender/scripts/build_t393_semfundo.py -- --only <id>`.
3. Retratos: acrescentar `<id>` em `IDS`/`RECTS` de `game/tools_dev/make_portraits_t366.gd` e rodar com
   `-- --only=<id>` (gera `game/assets/ui/portraits/<id>*.png`, 512×640).
4. Ligar: `game/data/characters/<id>.tres` → `portrait = "res://assets/ui/portraits/<id>.png"` e, no rival
   (`rival_coast`, `rival_urban`, `rival_mountain`), `figure = "<id>"`.
5. Registrar prompt, id da tarefa e créditos em `docs/MESHY_CRIADOS.md`.
