# Molduras dos chefes (T-479)

Status: **ETAPA 1 PRONTA, ESPERANDO APROVAÇÃO DO MARCO.** As molduras, o componente, os dados e os testes existem, mas
**nenhuma tela do jogo usa ainda**. A etapa 2 (aplicar nas telas, lista no fim) só começa depois do OK.

## 1. O que é

Cada chefe ganhou uma moldura própria em volta do retrato, nos dois formatos:

- **Redonda (brasão)**: mapa da campanha, cards, seleção de fase, lado direito das telas de Campanha e de Fretes.
- **Retangular (4:5, igual aos retratos)**: diálogo, abertura do duelo, cutscene.

E em dois níveis:

| Nível | Quando aparece | Como é |
| --- | --- | --- |
| N1 | fases 1 a 5 | simples: um material principal, poucos enfeites, sem animação |
| N2 | fases 6 a 10 | a mesma ideia evoluída: metal escovado + ouro, mais camadas, rebites, selo com o kanji do tema, um brilho que passa de leve a cada 4,5 s e um detalhe pequeno que se mexe |
| única | fase 11 (Renji Kuroda) e fase 12 (Daichi Shirogane) | só um nível, no padrão N2 (a do Daichi é a mais rica) |

São 12 molduras: 5 chefes x 2 níveis + 2 molduras únicas, cada uma redonda e retangular. Mais uma **moldura
genérica do kit** (aço + ouro + 8 rebites) para quando um personagem não tem moldura: nunca dá erro.

## 2. Folha de contato (para aprovar)

Todas em `docs/capturas_t479/`, feitas com o componente de verdade (o mesmo código que o jogo vai usar):

| Arquivo | O que mostra |
| --- | --- |
| `folha_contato.png` | as 12 lado a lado com o retrato real: N1 ao lado da N2, redonda e retangular, fundo escuro (esquerda) e fundo claro (direita); última linha = moldura genérica sem retrato |
| `folha_<chefe>.png` (7) | cada chefe grande: N1 e N2, redonda e retangular |
| `animacao_n2.gif` | 4,5 s (uma volta inteira do brilho, sem pulo) das 7 molduras N2/únicas animadas |
| `animacao_quadro_0..3.png` | 4 instantes da mesma animação (para ver parado) |

Refazer as folhas (precisa de janela, ~15 s):
`godot --path game -s res://tools_dev/boss_frames_sheet_t479.gd -- --out=D:/DEV/dekotora-legends/dekotora-legends/docs/capturas_t479`

## 3. Os temas (o que cada moldura tem e por quê)

| Chefe | N1 | N2 / única | Detalhe que se mexe | Kanji |
| --- | --- | --- | --- | --- |
| 1 Daigo Tanaka (Hakone, 男の道 / 鋼の魂) | ferro forjado com marcas de martelo, corda shimenawa de palha com papéis shide, montanha em cima, fio vermelho por dentro | aço cromado escovado, 16 rebites de latão, corda dourada, montanha cromada com sol vermelho atrás | faíscas de forja subindo | 鋼 |
| 2 Reika Nakamura (viaduto, 鬼火 / 紅蓮の牙) | laca preta com renda gótica, tachas de prata, chamas-fantasma (onibi) | ouro escuro, 16 chamas carmesim, lótus vermelho embaixo, presas em cima e embaixo | brasas subindo | 鬼 |
| 3 Takeshi Mori (Shōnan, あの日のように) | madeira de matsuri com veio, corda de palha com laço, ondas simples embaixo | azul-marinho com ondas seigaiha douradas, bordas de laca vermelha, 4 lanternas chōchin acesas, leque dourado | faíscas de festa piscando; lanternas tremulando | 祭 |
| 4 Ren Kurogane (限界を超えてゆけ / 風を追い越して) | ferro preto com linhas de velocidade, rastros de vento, setas | cromado com tubo neon ciano, raios nos lados, rastros de vento, setas | rastros de vento correndo em volta | 風 |
| 5 Miyuki Kanzaki (紅の恋路 / 花よ、もう一度) | laca preta, fio vermelho ondulado, camélias | ouro rosado, dois fios vermelhos entrelaçados (por cima/por baixo), camélias + flores de sakura | pétalas caindo | 花 |
| 6 Renji Kuroda (帰らぬ季節) | — | art déco preto e ouro, risca de giz dourada, leques de raios nos lados, degraus, relógio parado em 11:52 com vidro trincado, folhas de momiji | folhas de momiji caindo | 季 |
| 7 Daichi Shirogane (黒い旅路) | — | laca preta e prata (shirogane), dragão estilo irezumi (desenho nosso) dando a volta por cima da moldura, máscara oni em cima, brasão próprio 2x, fio vermelho | faíscas prateadas; olhos do oni e do dragão pulsando | 黒 |

Tudo desenhado por código, por nós: nenhum símbolo de grupo criminoso real, nenhuma cópia de tatuagem ou arte que
existe. O **brasão do Daichi** é nosso: anel + roda de caminhão de 6 raios + uma onda cruzando a metade de baixo
(liga com o caminhão "Shirogane-maru"); evitei de propósito losango, diamante e qualquer forma parecida com brasões
conhecidos.

### Ajustes em relação ao pedido (com o motivo)

1. **Reika Nakamura, N1: chamas-fantasma ROSA, não azul-violeta.** O roxo/violeta é a cor do Ren (cabelo e jaqueta). Com as duas
   molduras azul-violeta, os chefes 2 e 4 ficariam parecidos; o rosa-magenta é a cor do cabelo dela e a do neon do kit.
2. **Daigo: fio vermelho por dentro** nas duas versões (a cor dele desde a T-313 é preto + vermelho + dourado).
3. **N1 também tem detalhe pequeno parado** (montanha, onibi, laço, setas, camélias): sem isso a N1 ficava um anel liso
   e não dava para reconhecer o chefe nem ver a ligação com a N2.

## 4. Cores

Só a paleta do kit (`docs/DIRECAO_UI.md`), sem cinza neutro e sem degradê roxo. **Uma cor nova**: ouro rosado
`#e8a48a` (só na N2 da Miyuki), registrada em `docs/DECISOES.md`. O teste confere todas as cores de todos os SVGs.

## 5. Kanji (PRECISA MARCO)

Os 7 kanji (鋼 鬼 祭 風 花 季 黒) são **proposta, pendente de nativo** (`docs/REVISAO_JAPONES.md`, seção T-479).
Atenção: a regra T-309 diz "nenhum kanji na interface". O selo é uma exceção que o Marco precisa aprovar (igual ao
selo 爆走 do logo). Por isso o kanji é uma **camada separada**: com `BossFrames.show_kanji = false` o selo continua
(vazio, com o anel gravado) e nenhum kanji aparece. O desenho do kanji vem da fonte NotoSansJP que já está no jogo.

## 6. Como funciona (para programar a etapa 2)

- Dados: `CharacterDef.frame_n1` / `frame_n2` (prefixo, ex.: `res://assets/ui/boss_frames/daigo_tanaka_n1`). Renji e
  Daichi só têm `frame_n2`. Fonte: os 7 `.tres` em `game/data/characters/` e `tools/gen_t370_data.py`.
- Função única: `BossFrames.para(personagem, fase)` → fases 1–5 = N1, 6–10 = N2, 11 e 12 = única. Também
  `BossFrames.for_level(personagem, nível)`. Sem moldura ou arquivo faltando → genérica (`Frame.generic`), sem erro.
- Componente: `game/scenes/ui/kit/BossPortrait.tscn` (script `scripts/ui/kit/boss_portrait.gd`). Em código:
  `BossPortrait.make("miyuki_kanzaki", 10, BossFrames.Shape.ROUND, 160.0)`. Camadas: janela (luz de estúdio + retrato
  recortado, um shader só) < moldura < brilho (N2) < kanji < detalhes (N2). Retrato ausente = só a luz de fundo.
- Animação = funções puras do tempo (`BossPortraitFx`): brilho, pulso e partículas; `apply_time(t)` mostra qualquer
  instante. **"Reduzir efeitos da interface"** desliga brilho, pulso e partículas. **Celular**: metade das partículas,
  nada de blur. Menor que 200 px na tela: usa a versão pequena (192 px) e sem partículas.
- Arquivos (gerados, não editar à mão) em `game/assets/ui/boss_frames/`:
  `<id>_n1|n2_round.svg` / `_rect.svg` (grandes, 512x512 e 464x580), `_round_s.png` / `_rect_s.png` (pequenos, 192 px),
  N2: `_round_glow.svg` / `_rect_glow.svg` (parte que pulsa), `<id>_n2_fx.svg` (sprite do detalhe), `<id>_kanji.svg`;
  `generic_*`; `boss_frames.json` (medidas). 81 arquivos: ~4,4 MB os fontes, ~4,8 MB importados (é o que entra no APK; dá para cortar na etapa 2 tirando os retangulares pequenos se não forem usados).
- Importação: o Godot rasteriza o SVG no tamanho dele (`svg/scale=1.0`), sem perda (`compress/mode=0`, igual aos
  brasões do kit) e com mipmaps. O projeto não usa ETC2 para a interface, então não há versão ETC2.
- Gerar de novo: `godot --headless --path game -s res://tools_dev/gen_boss_frames_t479.gd` (depois `--import`; na 1ª vez
  também `-- --patch-imports` e `--import` de novo para ligar os mipmaps).
- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=boss_frames_t479` (6 testes).
- **FPS no celular: a medir** (na etapa 2, com as molduras nas telas de verdade).

## 7. Onde ENTRARÁ na etapa 2 (retratos de chefe hoje)

Linhas de hoje (2026-11-18; alguns destes arquivos estão sendo mexidos por outras tarefas, as linhas podem andar).

| Tela | Forma | Onde está hoje | Observação |
| --- | --- | --- | --- |
| Mapa da campanha (brasão do chefe na rota) | redonda pequena | `game/scripts/ui/components/road_map.gd:291` `_boss_mark` (rosto num anel desenhado, linha 300), textura em `:83` | trocar o anel por `BossPortrait` (ou a textura `_round_s.png`); o mapa novo da T-469 (PROMPT_25) **ainda não existe**: o ponto de uso é este `_boss_mark` até ele chegar |
| Campanha, lado DIREITO (card do chefe/rival) | redonda | `game/scripts/ui/menu/campaign_briefing.gd:211` (`RivalPortrait.make(rival, ..., true)` na coluna `_info`) | hoje a foto grande do chefe fica à ESQUERDA (`:96`, `BossPlate`); o Marco quer o card à direita: decidir na etapa 2 se a da esquerda sai |
| Fretes, lado DIREITO (card do chefe) | redonda | `game/scripts/ui/freight_market.gd:171` `_boss_board` / `:180` (`RivalPortrait.make` compacto, hoje no rodapé) | mover para a direita é mudança de layout (etapa 2) |
| Seleção de fase (cards) | redonda pequena | `game/scripts/ui/components/stage_card.gd:42` (`face_crop`) e `:104` (`portrait_of`) | |
| Abertura do duelo | retangular grande | `game/scripts/ui/duel_band.gd:228` `_crest` (quadro do retrato da faixa) | |
| Diálogos da campanha | retangular | `game/scripts/ui/components/dialogue_box.gd:19` (`PORTRAIT` 230x288) e `:188-195` (textura) | o DialogoDekotora da T-466 (PROMPT_25) **ainda não existe**; quando existir, a moldura entra nele |
| Reação do rival na corrida | retangular pequena | `game/scripts/ui/components/reaction_box.gd:62` (`PortraitBack.make`) e `:120` | |
| Tela de carregamento (próximo rival) | retangular | `game/scripts/ui/loading/load_plan.gd:106` (escolhe o retrato) e `loading_screen.gd:147` `set_portrait` | |
| Vitória/derrota | a decidir | hoje não mostra o chefe | proposta: brasão redondo pequeno ao lado do selo |
| Cutscene | retangular | não existe tela de cutscene hoje | |

## 8. O que faltou / pendências

- PRECISA MARCO: aprovar as 12 molduras (folha de contato) e os kanji (exceção à T-309 + revisão de nativo).
- Mapa da campanha novo (T-469) e DialogoDekotora (T-466) ainda não rodaram: os pontos de uso ficaram listados acima.
- FPS no celular: a medir na etapa 2.
- O Daigo usa `chefe1.png` como retrato; as molduras funcionam com qualquer retrato 512x640.
