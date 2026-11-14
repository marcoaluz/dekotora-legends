# Imagens do Daigo Tanaka (T-394, parte 5)

**Situação:** as imagens NÃO foram geradas nesta tarefa. A sessão que fez a T-394 (subagente especialista) não tem as
ferramentas do MCP da Meshy, então não conferiu o saldo nem gastou crédito. O jogo continua com os retratos atuais do
Daigo (`game/assets/ui/portraits/rival1*.png`, foto do 3D). Abaixo: o que existe, o conjunto que falta, os prompts
prontos (um por imagem) e o passo a passo para quem tiver a Meshy (a sessão principal do Claude ou o Marco na
ferramenta dele).

## 1. O que existe (conferido em 2026-11-14)

| Chefe | Pasta | Base (corpo inteiro) | Expressões (busto) | Sem fundo |
| --- | --- | --- | --- | --- |
| Daigo Tanaka | `Daigo Tanaka - Primeiro Chefe` | `chefe1.png` 1152×1536 | **nenhuma** | `chefe1_semfundo.png` |
| Reika Nakamura | `Reika Nakamura - Gotica` | `boss_punk_goth.png` 1152×1536 | `_neutral`, `_talk`, `_win`, `_lose`, `_angry` 896×1200 | todas `_semfundo.png` |
| Takeshi Mori | `Takeshi Mori - Gordinho` | `boss_veteran.png` | as 5 | todas |
| Ren Kurogane | `Ren Kurogane - Jovem` | `boss_night_drift.png` | as 5 | todas |
| Miyuki Kanzaki | `Miyuki Kanzaki - Queixa` (apelido Gueixa) | `boss_kimono.png` | as 5 | todas |
| Renji Kuroda | `Renji Kuroda - Homem com terno` | `boss_suit.png` | as 5 | todas |
| Daichi Shirogane | `Daichi Shirogane - Yakuza` | `boss_yakuza.png` | as 5 | todas |

- A referência `chefe1.png` existe: corpo inteiro, de frente, braços afastados, fundo cinza-chumbo liso, estilo
  semi-realista de jogo. Rosto: japonês de uns 28 anos, cabelo preto espetado para trás, sobrancelhas grossas, olhar
  duro, marca pequena na bochecha, cigarro na boca; jaqueta bomber preta com dragão e o kanji 龍 bordados em vermelho,
  regata preta, corrente prateada com plaqueta, calça cargo preta com dragões, botas pretas e vermelhas.
- As expressões dos outros chefes (T-367) são **bustos fotográficos 3:4 (896×1200)**, do topo da cabeça até o meio do
  peito, olhando para a câmera, fundo cinza-escuro liso de estúdio, luz suave da frente. Foram feitas por
  **imagem para imagem** (nano-banana-2, 6 créditos cada) a partir da imagem de conceito, mantendo o rosto.
- Faltam **5 imagens**: `chefe1_neutral.png`, `chefe1_talk.png`, `chefe1_win.png`, `chefe1_lose.png`,
  `chefe1_angry.png` (896×1200), e depois as 5 versões `_semfundo.png`.

## 2. Custo previsto (docs/MESHY_ORCAMENTO.md)

| Item | Créditos |
| --- | --- |
| Lote pequeno primeiro: `neutral` (1 imagem para imagem, nano-banana-2) | 6 |
| Se o estilo bater: `talk`, `win`, `lose`, `angry` | 24 |
| Repetições (até 2 imagens refeitas) | até 12 |
| **Total** | **30 a 42** |

Último saldo registrado: **1.121** (T-369; reserva intocável de 150). O total cabe com folga, mas o saldo de hoje
precisa ser conferido antes (`meshy_check_balance`, grátis): se `saldo − 42 < 150`, pare e pergunte ao Marco.
Registre prompt, id da tarefa e créditos de cada imagem em `docs/MESHY_CRIADOS.md` (o arquivo ainda não existe: crie
com uma tabela `data | imagem | id da tarefa | modelo | créditos | prompt`).

## 3. Prompts (imagem para imagem, referência = `chefe1.png`)

Modelo sugerido: **nano-banana-2** (o mesmo das expressões da T-367), proporção **3:4**. Use `chefe1.png` como
referência da primeira (`neutral`); para as outras quatro, use a `chefe1_neutral.png` aprovada como referência (o
rosto fica igual entre as expressões). Cole o bloco comum + a linha da expressão.

**Bloco comum (igual nas 5):**

```
Photorealistic head-and-shoulders portrait of the SAME Japanese man as in the reference image (Daigo Tanaka, about
28 years old): short spiky black hair swept back, thick eyebrows, hard dark eyes, small mark on the cheek, cigarette
between the lips, black bomber jacket with red dragon embroidery and the red kanji 龍, black tank top, silver dog-tag
necklace. Keep the same face, hair and clothes as the reference. Bust framing from the top of the head to mid-chest,
centered, looking straight at the camera, vertical 3:4. Plain dark charcoal grey studio background, soft frontal key
light with a subtle rim light, realistic skin texture, sharp focus. Part of a matching set of boss portraits for a
Japanese dekotora truck racing game. No text, no watermark, no hands in the frame.
```

| Arquivo | Linha da expressão (acrescente ao bloco comum) | Em português |
| --- | --- | --- |
| `chefe1_neutral.png` | `Expression: calm, confident and neutral, mouth closed, the cigarette resting in the corner of the mouth.` | neutro, confiante, boca fechada |
| `chefe1_talk.png` | `Expression: talking loudly mid-sentence, mouth open, eyebrows raised, energetic Osaka attitude, the cigarette in the corner of the mouth.` | falando alto, boca aberta, energia de Osaka |
| `chefe1_win.png` | `Expression: cocky victorious grin showing the teeth, chin up, eyes narrowed with pride, about to laugh.` | sorriso de vitória convencido, queixo para cima |
| `chefe1_lose.png` | `Expression: frustrated defeat, gritted teeth, looking down and to the side, eyebrows knitted, a drop of sweat on the forehead.` | derrota frustrada, dentes cerrados, olhando para baixo |
| `chefe1_angry.png` | `Expression: furious shouting, mouth wide open, eyes wide, a vein on the temple, leaning slightly toward the camera.` | furioso gritando, boca bem aberta |

Conferir em cada resultado (antes de gerar a próxima): mesmo rosto da referência, enquadramento igual ao das
expressões dos outros chefes (cabeça inteira com folga em cima, ombros e meio do peito), fundo liso escuro, sem texto.
Se o estilo não bater (desenho em vez de foto, outro rosto, fundo colorido), **não force**: pare depois do lote pequeno.

## 4. Depois de aprovar as 5 imagens (mecânico)

1. Salvar em `docs/Personagens/Daigo Tanaka - Primeiro Chefe/` com os nomes da tabela (redimensionar para 896×1200
   se vier de outro tamanho).
2. Fundo transparente: `"$BLENDER" -b --factory-startup -P blender/scripts/build_t393_semfundo.py -- --only chefe1`
   (grava os `_semfundo.png` ao lado; o original não muda).
3. Retratos do jogo: em `game/tools_dev/make_portraits_t366.gd` acrescentar `"chefe1"` em `IDS` (e em `RECTS`, por
   exemplo `"chefe1": [296, 0, 560]`, só para o recorte de reserva) e rodar
   `godot --headless --path game -s res://tools_dev/make_portraits_t366.gd -- --only=chefe1`
   (gera `game/assets/ui/portraits/chefe1.png` e `chefe1_talk/win/lose/angry.png`, 512×640).
4. Ligar: `game/data/characters/daigo_tanaka.tres` → `portrait = "res://assets/ui/portraits/chefe1.png"`; e, quando o
   Marco liberar `game/data/rivals/boss_kanto/rival.tres` (alteração dele em andamento), `figure = "chefe1"`
   (também em `boss_kanto_02`).
5. Testes: `-- --only=character_portrait`, `portrait_alpha_t393`, `rival_figure`, `story_t369`.
