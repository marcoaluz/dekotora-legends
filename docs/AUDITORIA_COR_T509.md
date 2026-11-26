# Auditoria da cor das peças (T-509, 2026-11-26)

Pedido do Marco: "quando mudo a cor das peças não muda nada, fica tudo igual". Esta auditoria montou **cada peça da
oficina** (as 205 com grade de cor, inclusive as dos chefes fora da loja) sozinha num caminhão, trocou a cor, o LED e o
neon por código e mediu, superfície por superfície, se o material final mudou (depois de toda a montagem do jogo:
cor L/R, brilho, cromo e luzinhas; é o mesmo caminho da garagem e da corrida). As 131 peças "Clássicas" não têm grade de
cor na garagem e ficaram fora da tabela.

## Resultado em uma frase

A pintura **era aplicada** (nenhum erro de material, cache ou id), mas a grade de cor **oferecia opções que não mudavam
nada** naquela peça: muitas cores da grade só mudam partes que a peça não tem. Das 3.690 opções (205 peças x 18 cores),
548 davam exatamente o mesmo visual de outra opção da mesma peça, e 6 peças não mudavam com cor nenhuma (mais 10 em que a cor só mudava a luz, que já tem grade própria).

## Por que não mudava (causas medidas)

| Causa | Peças | Exemplo | O que acontecia |
| --- | --- | --- | --- |
| Nada pintável | 6 (+10 que só têm luz) | Frisos frontais, Trilhos cromados, para-choques da Meshy | A peça é toda cromo/textura fixa: nenhuma das 18 cores muda nada. |
| Só painel, sem corpo | 27 | Para-lama cromado com nervuras, placas com moldura cromada | A cor pinta o "corpo" e o "painel"; essas peças só têm painel, e o painel é **preto em 13 das 18 cores**. |
| Peça sem luz | 102 com cores iguais | Viseira cromada com veneziana, deques sem LED | 4 cores pretas (preto/ciano, rosa, verde, vermelho) só diferem na cor da luz; sem luz na peça, ficam iguais (e a "preto/vermelho" custava 8.000 ¥). O mesmo com grafite x2 e cromo x2. |
| Grade de LED/neon sem LED/neon | 11 peças (15 grades) | Foguetes, lábios, faróis auxiliares, frisos | O catálogo dizia que a peça tem LED/neon, mas a peça montada não tem: a grade cobrava 3.000 ¥ e não mudava nada. |
| Área pintável pequena | 13 | Para-choque simples (6%), chaminés (7-14%) | A cor muda de verdade, mas a peça é quase toda cromada: a diferença é pequena na tela. |

Conferido em pixels (capturas com `tools_dev/shot_t231.gd`, comparação com `tools_dev/pixel_diff_t509.gd`): frisos +
para-lama em preto/ciano x preto/vermelho x roxo/rosa = **0,00%** de pixels diferentes; foguete redondo com neon rosa x
verde, de lado = **0,00%** (o neon dele é só a ponta de trás: de trás muda); viseira + deque preto/ciano x rosa/branco =
18,4% (essas mudam bem).

## O que foi corrigido (só a garagem; a montagem do caminhão, a corrida e a rede não mudaram)

1. **A grade só oferece cores que mudam algo nesta peça.** Cores que dariam o mesmo visual viram uma só (fica a cor
   atual, senão a de fábrica, senão a mais barata). Ex.: para-lama só com painel = 5 opções (preto, marinho, branco,
   dourado, cromo); viseira sem luz = 13; deque com LED = 17; viseira com neon = 18.
2. **A amostra mostra a cor que vai aparecer**: o papel que ocupa mais área da peça (o painel, quando não há corpo) e, na
   faixa, a luz de fábrica da cor (ou a 2a cor). Antes a amostra era sempre a cor do corpo, mesmo em peça sem corpo.
   A amostra de cromo ganhou faixa escura (parecia a branca).
3. **Grade de LED/neon só quando a peça tem LED/neon montado** (sai das 11 peças acima).
4. **Peça sem nada pintável mostra "Cor fixa: esta peça não troca de cor"** no lugar da grade (16 peças; as que têm
   LED/neon continuam com a grade de luz).
5. Nenhum perfil muda: a cor que o jogador já comprou continua valendo (inclusive uma cor que agora sai da grade por
   ser igual a outra: ela aparece como a atual). Servidor e protocolo iguais.

Como funciona: a tabela `game/assets/vehicles/dekotora/truck/part_color_roles.json` guarda quanto da área de cada peça
é corpo, painel, LED e neon (medido montando a peça). `PartColorRoles` (`game/scripts/truck/part_color_roles.gd`) lê a
tabela e a garagem (`GarageDecoStyle`) usa. O teste `tests/test_part_color_t509.gd` monta todas as peças e falha se uma
cor oferecida não mudar nada, se uma grade de luz não mudar nada ou se a tabela ficar velha.

## Decisões do Marco (T-510, 2026-11-26)

1. Peças só com painel: **ficam com 5 cores** (como está).
2. **Frisos frontais, Frisos cromados triplos e Trilhos cromados viraram pintáveis**: o cromo deles passou a ser o papel
   "corpo" no catálogo (sem Blender). A cor de fábrica (cromo/ciano) tem corpo cromo, então de fábrica continuam iguais
   (0,00% de pixels diferentes nas capturas); as outras cores pintam (13 opções). Quem tinha guardado outra cor nessas
   peças (antes ela não fazia nada) volta ao cromo uma vez e recebe o preço de volta (`ChromePaint.migrate`); rival antigo
   com cor única no caminhão também mantém essas peças cromadas (`ChromePaint.strip`). Capturas:
   `docs/capturas_t509/depois/folha_t510_*.png` (linha de cima antes, de baixo depois; cromo, preto/vermelho, rosa/branco,
   dourado/âmbar).
3. As 3 peças da Meshy ficam com **cor fixa**.
4. Lâmpadas âmbar **continuam âmbar**.

## O que sobrou na T-509 (decidido na T-510, acima)

- **Peças só com painel** (27; as 8 sem luz ficam com 5 cores): hoje a grade dá as 5 cores de painel que existem.
  Opção: o painel dessas peças passar a usar a cor principal (13 cores). Custo: o visual de fábrica de várias muda (o
  painel preto vira cromo/dourado nas que vêm de fábrica em "cromo + ..." / "dourado + ...") ou mudamos a cor de fábrica.
- **Peças sem nada pintável**: frisos e trilhos cromados são malha feita no jogo (dá para trocar o cromo por "corpo" no
  catálogo, sem Blender: a cor de fábrica cromo/ciano continua cromo e as outras pintam). As 3 da Meshy (para-choque
  bull-bar, para-choque do samurai, traseiro das escamas) precisam de máscara nova no Blender (separar na textura da
  Meshy o que é pintura).
- **Peças quase todas cromadas** (para-choque simples, cromado liso, leque cromado, chaminés): a cor muda só 6-15% da
  peça. Opção igual à anterior (cromo pintável) ou deixar.
- **Lâmpadas âmbar fixas** em algumas peças da oficina (chaminé J âmbar, buzina de navio, leque âmbar, barra dourada,
  bull-bar): não seguem a grade de LED (são âmbar de marcação). Opção: virar LED da peça.

## Tabela completa (antes -> depois)

"Área que mudava" = maior fatia da peça que mudou entre preto/ciano e 4 cores bem diferentes. "Visuais diferentes" = das
18 cores, quantos visuais distintos a peça mostrava. "Depois" = o que a grade oferece agora (com a cor de fábrica).

| Peca | Nome | Encaixe | O que a cor pinta (area) | Area que mudava | Visuais diferentes | Mudava? | Causa | Depois (grade) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `fb_bullbar_led` | Para-choque bull-bar de LED | front_bumper | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa | sem grade (aviso "cor fixa") |
| `fb_samurai_daichi` | Para-choque do samurai de ouro | front_bumper | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa | sem grade (aviso "cor fixa") |
| `front_trim_set` | Frisos frontais | front_trim | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa; grade de LED/neon sem LED/neon montado | T-510: pintável, 13 cores (fábrica continua cromo) |
| `trim_chrome_triple` | Frisos cromados triplos | front_trim | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa; grade de LED/neon sem LED/neon montado | T-510: pintável, 13 cores (fábrica continua cromo) |
| `rb_uroko_daichi` | Para-choque traseiro das escamas de dragão | rear_bumper | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa | sem grade (aviso "cor fixa") |
| `skirt_chrome_rails` | Trilhos cromados | side_skirts | nenhum | 0% | 1/18 | nao | nada pintavel: cromo/textura fixa | T-510: pintável, 13 cores (fábrica continua cromo) |
| `stack_neon_twin` | Chaminé dupla com ponta neon | exhaust_stacks | corpo 7%, neon | 16% | 18/18 | pouco | area pintavel pequena (7%; resto 84% fixo) | 18 cores + grade neon |
| `stack_ryu_daichi` | Chaminé do dragão subindo | exhaust_stacks | corpo 14%, neon | 15% | 18/18 | pouco | area pintavel pequena (14%; resto 85% fixo) | 18 cores + grade neon |
| `fender_chrome_ribs` | Para-lama cromado com nervuras | fenders | painel 57% | 57% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais) | 5 cores |
| `fb_basic` | Para-choque simples | front_bumper | painel 6% | 6% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (6%; resto 94% fixo) | 5 cores |
| `fb_deco_sky_renji` | Para-choque das aletas de arranha-céu | front_bumper | neon | 4% | 10/18 | pouco | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `fb_fan_chrome` | Leque cromado | front_bumper | painel 11% | 11% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (11%; resto 89% fixo) | 5 cores |
| `fb_smooth_chrome` | Cromado liso | front_bumper | painel 6% | 6% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (6%; resto 94% fixo) | 5 cores |
| `fb_wrap_chrome` | Cromado envolvente | front_bumper | painel 15%, neon | 15% | 13/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (15%; resto 85% fixo) | 13 cores + grade neon |
| `bumper_extension_lip` | Lábio do para-choque | front_lip | painel 55% | 55% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); grade de LED/neon sem LED/neon montado | 5 cores |
| `lip_gold_bar` | Barra dourada com âmbar | front_lip | painel 30% | 30% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais); grade de LED/neon sem LED/neon montado | 5 cores |
| `hub_led_ring` | Disco cromado com anel de LED | hubcaps | corpo 8%, painel 5%, LED | 15% | 17/18 | pouco | 1 cor(es) igual(is) a outra; area pintavel pequena (12%; resto 85% fixo) | 17 cores + grade LED |
| `mirror_stay_box` | Moldura grossa | mirror_stay | corpo 18%, painel 2% | 20% | 13/18 | pouco | sem luz: 5 cores que so mudam a luz ficavam iguais; area pintavel pequena (20%; resto 80% fixo) | 13 cores |
| `rear_plate_custom` | Placa com moldura cromada – traseira | plate | painel 65% | 65% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais) | 5 cores |
| `plate_chrome_front` | Placa com moldura cromada – dianteira | plate_front | painel 65% | 65% | 5/18 | pouco | so painel: 13 das 18 cores tem painel preto (iguais) | 5 cores |
| `rb_deco_sky_renji` | Para-choque traseiro das colunas de luz ciano | rear_bumper | neon | 1% | 10/18 | pouco | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `rocket_ryu_missile_daichi` | Foguete do dragão | rocket | neon | 9% | 10/18 | pouco | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `kw_steps_led` | Degraus cromados com LED | steps | LED | 3% | 9/18 | pouco | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade LED |
| `step_metal_led` | Degrau metálico com LED | steps | LED | 2% | 9/18 | pouco | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade LED |
| `deck_cap_trio` | Capa de teto com 3 luzes | andon | corpo 46%, painel 46%, LED | 94% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `deck_kanji_rail` | Deque com letreiro e grade | andon | corpo 53%, painel 35% | 88% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `deck_led_box` | Deque LED com letreiro | andon | corpo 50%, painel 41%, LED | 95% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `deck_led_panel` | Deque LED com painel liso | andon | corpo 48%, painel 45%, LED | 96% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `deck_painted_wings` | Deque com asas pintadas | andon | corpo 48%, painel 37%, LED | 88% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `deck_triple_sign` | Deque de 3 letreiros | andon | corpo 50%, painel 43%, LED | 96% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `aux_cannon` | Canhões cromados | aux_lights | painel 4%, LED, neon | 32% | 16/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (4%; resto 68% fixo) | 16 cores + grade LED/neon |
| `aux_led_bar` | Barras de LED | aux_lights | painel 69%, LED | 81% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais); grade de neon sem neon montado | 13 cores + grade LED |
| `aux_round_lamps_pair` | Par de faróis auxiliares | aux_lights | corpo 68%, painel 5%, LED | 87% | 17/18 | em parte | 1 cor(es) igual(is) a outra; grade de neon sem neon montado | 17 cores + grade LED |
| `aux_twin_round` | Faróis duplos redondos | aux_lights | corpo 72%, painel 5%, LED | 88% | 17/18 | em parte | 1 cor(es) igual(is) a outra; grade de neon sem neon montado | 17 cores + grade LED |
| `boxlight_block_l` | Contorno de blocos de LED – esquerda | box_light_l | corpo 49%, LED | 63% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_bulb_l` | Contorno de lâmpadas grandes – esquerda | box_light_l | corpo 70%, LED | 78% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_dash_l` | Contorno de luz – esquerda | box_light_l | painel 70%, LED | 100% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `boxlight_neon_l` | Contorno de neon contínuo – esquerda | box_light_l | painel 37%, neon | 58% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade neon |
| `boxlight_block_r` | Contorno de blocos de LED – direita | box_light_r | corpo 49%, LED | 63% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_bulb_r` | Contorno de lâmpadas grandes – direita | box_light_r | corpo 70%, LED | 78% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_dash_r` | Contorno de luz – direita | box_light_r | painel 70%, LED | 100% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `boxlight_neon_r` | Contorno de neon contínuo – direita | box_light_r | painel 37%, neon | 58% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade neon |
| `boxlight_block_rear` | Contorno de blocos de LED – porta de trás | box_light_rear | corpo 49%, LED | 63% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_bulb_rear` | Contorno de lâmpadas grandes – porta de trás | box_light_rear | corpo 69%, LED | 77% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_dash_rear` | Contorno de luz – porta de trás | box_light_rear | painel 70%, LED | 100% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `boxlight_neon_rear` | Contorno de neon contínuo – porta de trás | box_light_rear | painel 37%, neon | 58% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade neon |
| `boxlight_block_top` | Contorno de blocos de LED – teto | box_light_top | corpo 49%, LED | 63% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_bulb_top` | Contorno de lâmpadas grandes – teto | box_light_top | corpo 69%, LED | 78% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `boxlight_dash_top` | Contorno de luz – teto | box_light_top | painel 70%, LED | 100% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `boxlight_neon_top` | Contorno de neon contínuo – teto | box_light_top | painel 37%, neon | 58% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade neon |
| `csign_classic` | Andon clássico | cargo_sign | corpo 38%, LED | 40% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `csign_marquee` | Letreiro de lâmpadas | cargo_sign | corpo 41%, painel 12%, LED | 64% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `stack_j_amber` | Chaminé em J com fendas âmbar | exhaust_stacks | corpo 25% | 25% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fender_checker_led` | Para-lama xadrez com LED | fenders | corpo 4%, painel 54%, LED | 59% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `fender_extension` | Para-lama em arco com friso | fenders | corpo 40%, painel 55% | 95% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fender_led_dots` | Para-lama com pontos de LED | fenders | corpo 39%, painel 59%, LED | 99% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `fb_box_steps` | Caixa alta com degraus | front_bumper | corpo 35%, painel 16% | 51% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_deck_checker` | Deque de chapa xadrez | front_bumper | corpo 27%, painel 8% | 35% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_fan_amber` | Leque com caixas âmbar | front_bumper | corpo 33%, painel 11% | 44% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_fan_gold` | Leque de caixas douradas | front_bumper | corpo 33%, painel 10% | 43% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_fan_plate` | Leque baixo com placa | front_bumper | corpo 35%, painel 11% | 46% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_fan_red` | Leque de luz vermelha | front_bumper | corpo 37%, painel 11% | 48% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `fb_fan_stripe` | Leque de faixas rosa | front_bumper | corpo 35%, painel 9%, LED | 44% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `lip_checker_step` | Degrau de chapa xadrez | front_lip | corpo 28%, painel 51%, LED | 80% | 17/18 | em parte | 1 cor(es) igual(is) a outra; grade de neon sem neon montado | 17 cores + grade LED |
| `lip_led_wing` | Aba de LED | front_lip | corpo 37%, painel 55%, LED | 95% | 17/18 | em parte | 1 cor(es) igual(is) a outra; grade de neon sem neon montado | 17 cores + grade LED |
| `trim_led_band` | Friso largo com LED | front_trim | corpo 37%, LED | 43% | 17/18 | em parte | 1 cor(es) igual(is) a outra; grade de neon sem neon montado | 17 cores + grade LED |
| `gate_paint_l` | Tampa esquerda pintada | gate_l | corpo 100% | 100% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `gate_paint_r` | Tampa direita pintada | gate_r | corpo 100% | 100% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `gate_paint_rear` | Tampa traseira pintada | gate_rear | corpo 100% | 100% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `grille_deco_renji` | Grade do arranha-céu | grille | painel 63%, neon | 66% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade neon |
| `grille_honey_sun` | Colmeia dourada com moldura de LED | grille | painel 51%, LED, neon | 57% | 16/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 16 cores + grade LED/neon |
| `grille_neon_renji` | Grade dourada de neon azul | grille | painel 19%, neon | 51% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais); area pintavel pequena (19%; resto 49% fixo) | 13 cores + grade neon |
| `grille_panel_neon` | Grade larga de colmeia e neon | grille | painel 50%, LED, neon | 56% | 16/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 16 cores + grade LED/neon |
| `grille_ryu_daichi` | Grade da cara de dragão | grille | painel 56%, LED, neon | 60% | 16/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 16 cores + grade LED/neon |
| `grille_ryujin_daichi` | Grade da cabeça do dragão de ouro | grille | painel 57%, LED, neon | 61% | 16/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 16 cores + grade LED/neon |
| `horn_ship` | Buzina de navio com aro âmbar | horn | corpo 21%, painel 34% | 55% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `horn_triple` | Corneta tripla cromada | horn | corpo 16%, painel 39% | 55% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `horn_twin_long` | Par de cornetas douradas | horn | corpo 17%, painel 42% | 58% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `hub_neon_spinner` | Calota funda com neon e spinner | hubcaps | neon | 22% | 10/18 | em parte | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `hub_star_gold` | Estrela cromada no aro dourado | hubcaps | corpo 1%, painel 45% | 46% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `ladder_chrome` | Escada cromada | ladder | corpo 6%, painel 33%, LED | 40% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `ladder_green` | Escada de luzes verdes | ladder | corpo 80%, painel 3%, LED | 91% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `mirror_stay_chain` | Treliça vazada | mirror_stay | corpo 28%, painel 2% | 30% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `mirror_stay_frame` | Moldura retangular | mirror_stay | corpo 27%, painel 2% | 29% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `mirror_stay_l` | Haste em L | mirror_stay | corpo 35%, painel 3% | 38% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `mirror_stay_truss` | Haste treliçada | mirror_stay | corpo 25%, painel 2% | 27% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `plate_bulbs_rear` | Placa com moldura de lâmpadas – traseira | plate | painel 33%, LED | 42% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `plate_led_rear` | Placa com moldura de LED – traseira | plate | corpo 34%, painel 43%, LED | 87% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `plate_bulbs_front` | Placa com moldura de lâmpadas – dianteira | plate_front | painel 33%, LED | 42% | 13/18 | em parte | so painel: 13 das 18 cores tem painel preto (iguais) | 13 cores + grade LED |
| `plate_led_front` | Placa com moldura de LED – dianteira | plate_front | corpo 34%, painel 43%, LED | 87% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `rb_double_deck` | Dois andares | rear_bumper | corpo 48%, painel 4% | 53% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `rb_grand_panel` | Painel grande cromado | rear_bumper | corpo 44%, painel 9% | 53% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `rb_round_grid` | Grade de redondas | rear_bumper | corpo 45%, painel 9% | 54% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `rb_square_row` | Fileira de lanternas quadradas | rear_bumper | corpo 40%, painel 4% | 44% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `rb_target` | Lanternas alvo | rear_bumper | corpo 43%, painel 14% | 57% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `rocket_deco_ship_renji` | Foguete art déco | rocket | neon | 34% | 10/18 | em parte | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `roofbox_bulb_bar` | Caixa de lâmpadas | roof_box | corpo 43%, painel 38%, LED | 87% | 17/18 | em parte | 1 cor(es) igual(is) a outra | 17 cores + grade LED |
| `roofbox_chrome` | Baú de teto cromado | roof_box | corpo 48%, painel 39% | 87% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `roofcyl_chrome` | Cilindro de teto cromado | roof_box | corpo 32%, painel 58% | 90% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `underglow_deco_renji` | Neon de chão risca de giz | underglow | neon | 92% | 10/18 | em parte | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `underglow_led` | Trilho de LED cromado | underglow | LED | 87% | 9/18 | em parte | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade LED |
| `underglow_ryu_daichi` | Neon de chão de escamas | underglow | neon | 90% | 10/18 | em parte | so a luz muda (a grade de LED/neon ja faz isso) | sem grade (aviso "cor fixa") + grade neon |
| `visor_chrome_louver` | Viseira cromada de lâminas | visor | corpo 27% | 27% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `visor_chrome_v` | Viseira cromada em V | visor | corpo 91% | 91% | 13/18 | em parte | sem luz: 5 cores que so mudam a luz ficavam iguais | 13 cores |
| `deck_art_band` | Deque com faixa e pinturas | andon | corpo 54%, painel 32%, neon | 90% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_crown_renji` | Coroa do arranha-céu | andon | corpo 42%, painel 18%, neon | 65% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_cyan_frame` | Deque com moldura neon | andon | corpo 49%, painel 37%, LED, neon | 96% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_eyebrow` | Deque com sobrancelhas neon | andon | corpo 47%, painel 42%, LED, neon | 98% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_fan_renji` | Deque do leque de arranha-céus | andon | corpo 42%, painel 2%, neon | 52% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_lace` | Deque com renda | andon | corpo 47%, painel 42%, LED, neon | 93% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_led_columns` | Deque LED com colunas | andon | corpo 49%, painel 41%, LED, neon | 97% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_led_cyan` | Deque LED com tela ciano | andon | corpo 49%, painel 38%, LED, neon | 97% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_oyabun_daichi` | Deque do Oyabun | andon | corpo 46%, painel 5%, neon | 52% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_pagoda` | Pagode de três andares | andon | corpo 32%, painel 52%, neon | 91% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_pillars` | Deque de colunas neon | andon | corpo 51%, painel 39%, LED, neon | 95% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_pods_five` | Bateria de 5 canhões | andon | corpo 60%, painel 10%, LED, neon | 77% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `deck_pods_long` | Par de canhões longos | andon | corpo 46%, painel 7%, neon | 76% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_pods_round` | Par de canhões de luz redondos | andon | corpo 49%, painel 8%, neon | 71% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_pods_square` | Par de canhões de luz quadrados | andon | corpo 53%, painel 7%, neon | 74% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_sensu` | Leque gigante de ondas | andon | corpo 23%, painel 30%, neon | 68% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_torii` | Torii dourado com lanternas | andon | corpo 21%, painel 65%, neon | 94% | 18/18 | sim | ok | 18 cores + grade neon |
| `deck_torii_daichi` | Deque do portal torii do dragão | andon | corpo 34%, painel 2%, neon | 39% | 18/18 | sim | ok | 18 cores + grade neon |
| `aux_square_pair` | Faróis quadrados de neblina | aux_lights | corpo 63%, painel 5%, LED, neon | 83% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `csign_arch` | Andon em arco | cargo_sign | corpo 40%, painel 7%, neon | 62% | 18/18 | sim | ok | 18 cores + grade neon |
| `csign_neon` | Placa neon | cargo_sign | corpo 41%, neon | 63% | 18/18 | sim | ok | 18 cores + grade neon |
| `csign_triple` | Placa tripla com artes | cargo_sign | corpo 38%, LED, neon | 48% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `stack_deco_renji` | Chaminé arranha-céu | exhaust_stacks | corpo 54%, neon | 55% | 18/18 | sim | ok | 18 cores + grade neon |
| `stack_side_triple` | Saída lateral tripla acesa | exhaust_stacks | corpo 25%, neon | 40% | 18/18 | sim | ok | 18 cores + grade neon |
| `fender_neon_line` | Para-lama com linha de neon | fenders | corpo 40%, painel 55%, neon | 96% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_box_amber` | Caixa alta âmbar | front_bumper | corpo 30%, painel 20%, neon | 52% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_deck_neon` | Deque xadrez com neon largo | front_bumper | corpo 27%, painel 3%, neon | 37% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_deco_renji` | Para-choque de letreiro art déco | front_bumper | corpo 36%, painel 2%, neon | 40% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_ryu_daichi` | Para-choque das garras de dragão | front_bumper | corpo 34%, painel 3%, neon | 39% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_wrap_deck4` | Deque xadrez de 4 painéis | front_bumper | corpo 36%, painel 10%, neon | 51% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_wrap_deck_wide` | Deque xadrez de painéis largos | front_bumper | corpo 29%, painel 19%, neon | 60% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_wrap_lamps` | Caixa alta de painéis de luz | front_bumper | corpo 38%, painel 16%, neon | 59% | 18/18 | sim | ok | 18 cores + grade neon |
| `fb_wrap_tower` | Torre da placa com faixas | front_bumper | corpo 44%, painel 5%, LED, neon | 65% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `lip_neon_splitter` | Defletor com neon | front_lip | corpo 36%, painel 54%, neon | 100% | 18/18 | sim | grade de LED sem LED montado | 18 cores + grade neon |
| `grille_bars_led` | Barras cromadas com LED | grille | corpo 17%, painel 61%, LED, neon | 83% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `grille_panel_louver` | Grade larga de lâminas cromadas | grille | corpo 17%, painel 52%, LED, neon | 73% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `grille_rad_chrome` | Radiador cromado com LED | grille | corpo 4%, painel 54%, LED, neon | 59% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `grille_slats_neon` | Lâminas douradas com neon | grille | corpo 12%, painel 66%, LED, neon | 83% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `hub_deco_renji` | Calota de leque art déco | hubcaps | corpo 64%, neon | 70% | 18/18 | sim | ok | 18 cores + grade neon |
| `hub_ryu_daichi` | Calota do dragão enrolado | hubcaps | corpo 57%, neon | 64% | 18/18 | sim | ok | 18 cores + grade neon |
| `ladder_neon` | Escada de neon | ladder | corpo 78%, painel 3%, LED, neon | 91% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `mirror_stay_grand` | Moldura gigante | mirror_stay | corpo 22%, painel 1%, neon | 27% | 18/18 | sim | ok | 18 cores + grade neon |
| `plate_wing_rear` | Placa com aba iluminada – traseira | plate | corpo 13%, painel 35%, LED, neon | 57% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `plate_wing_front` | Placa com aba iluminada – dianteira | plate_front | corpo 13%, painel 35%, LED, neon | 57% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `rb_bullet` | Lanternas bala | rear_bumper | corpo 44%, painel 10%, neon | 56% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_deco_renji` | Para-choque das torres de luz | rear_bumper | corpo 45%, painel 4%, neon | 49% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_neon_plate` | Placa neon | rear_bumper | corpo 40%, painel 7%, neon | 55% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_neon_rows` | Fileiras com neon | rear_bumper | corpo 39%, painel 8%, neon | 52% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_round_twin` | Duas fileiras redondas | rear_bumper | corpo 46%, painel 9%, neon | 57% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_ryu_daichi` | Para-choque do dragão de ouro | rear_bumper | corpo 48%, painel 4%, neon | 54% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_square_grid` | Grade de quadradas | rear_bumper | corpo 41%, painel 8%, neon | 49% | 18/18 | sim | ok | 18 cores + grade neon |
| `rb_torpedo` | Bateria torpedo | rear_bumper | corpo 44%, painel 5%, neon | 52% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_deco_renji` | Barra de foguete art déco | rocket | corpo 48%, neon | 59% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_flat_neon` | Calha neon | rocket | corpo 51%, painel 41%, neon | 100% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_frame` | Moldura de teto | rocket | corpo 64%, neon | 72% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_led` | Foguete com LED | rocket | corpo 56%, painel 40%, LED, neon | 100% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `rocket_neon_dash` | Foguete neon tracejado | rocket | corpo 49%, painel 40%, neon | 99% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_round` | Foguete redondo | rocket | corpo 52%, painel 41%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_ryu_daichi` | Barra de foguete do dragão | rocket | corpo 42%, painel 32%, neon | 84% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_square` | Foguete quadrado | rocket | corpo 57%, painel 37%, neon | 95% | 18/18 | sim | ok | 18 cores + grade neon |
| `rocket_twin` | Foguete duplo | rocket | corpo 60%, painel 36%, neon | 96% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofbox_kanji_sign` | Baú com letreiro aceso | roof_box | corpo 44%, painel 42%, LED, neon | 91% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `roofbox_led` | Baú de teto com LED | roof_box | corpo 43%, painel 46%, LED, neon | 96% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `roofbox_rack_lamps` | Bagageiro cromado com faróis | roof_box | corpo 27%, painel 52%, LED, neon | 85% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `roofbox_ryu_daichi` | Baú de teto do dragão | roof_box | corpo 71%, painel 6%, neon | 80% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofbox_shrine_daichi` | Baú do santuário do dragão | roof_box | corpo 54%, painel 4%, neon | 65% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofcyl_horns` | Cornetas de teto | roof_box | corpo 12%, painel 64%, neon | 84% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofcyl_pods_quad` | Quatro canhões de luz | roof_box | corpo 31%, painel 48%, LED, neon | 87% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `roofcyl_stand_row` | Fileira de cilindros em pé | roof_box | corpo 52%, painel 10%, neon | 72% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofcyl_triple_chrome` | Trio de cilindros cromados | roof_box | corpo 4%, painel 49%, neon | 54% | 18/18 | sim | ok | 18 cores + grade neon |
| `roofcyl_twin_led` | Cilindros duplos com LED | roof_box | corpo 33%, painel 52%, LED, neon | 92% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `skirt_deco_renji` | Saia de leques e risca de giz | side_skirts | corpo 87%, neon | 89% | 18/18 | sim | ok | 18 cores + grade neon |
| `skirt_neon_arch` | Neon com arco da roda | side_skirts | corpo 87%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `skirt_neon_arrows` | Setas duplas | side_skirts | corpo 88%, LED, neon | 93% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `skirt_neon_dash` | Neon tracejado duplo | side_skirts | corpo 88%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `skirt_neon_diamond` | Corrente de losangos | side_skirts | corpo 89%, painel 1%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `skirt_neon_gems` | Pedras de luz | side_skirts | corpo 89%, LED, neon | 93% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `skirt_neon_green` | Traços verdes e ciano | side_skirts | corpo 86%, LED, neon | 93% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `skirt_neon_twin` | Neon de 2 linhas | side_skirts | corpo 86%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `skirt_ryu_daichi` | Saia de escamas de dragão | side_skirts | corpo 85%, neon | 88% | 18/18 | sim | ok | 18 cores + grade neon |
| `underglow_dash` | Neon de chão tracejado | underglow | corpo 7%, neon | 100% | 18/18 | sim | area pintavel pequena (7%; resto 88% fixo) | 18 cores + grade neon |
| `underglow_tube` | Neon de chão contínuo | underglow | corpo 8%, neon | 100% | 18/18 | sim | area pintavel pequena (8%; resto 86% fixo) | 18 cores + grade neon |
| `underglow_twin` | Neon de chão de 2 linhas | underglow | corpo 9%, neon | 100% | 18/18 | sim | area pintavel pequena (9%; resto 83% fixo) | 18 cores + grade neon |
| `visor_dash_long` | Viseira neon tracejada | visor | corpo 91%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_dash_short` | Viseira neon pontilhada | visor | corpo 94%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_deco_renji` | Viseira de letreiro art déco | visor | corpo 91%, neon | 93% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_deco_sky_renji` | Viseira da linha de arranha-céus | visor | corpo 45%, neon | 47% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_deco_specs_renji` | Viseira óculos art déco | visor | corpo 45%, neon | 51% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_lamp_row` | Viseira com 8 lanternas | visor | corpo 87%, neon | 92% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_morse` | Viseira traço-ponto | visor | corpo 91%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_neon_frame` | Moldura neon da cabine | visor | corpo 91%, LED, neon | 98% | 18/18 | sim | ok | 18 cores + grade LED/neon |
| `visor_ryu_daichi` | Viseira de escamas de dragão | visor | corpo 85%, neon | 92% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_ryu_megane_daichi` | Viseira óculos do dragão | visor | corpo 56%, neon | 63% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_ryu_uroko_daichi` | Viseira das escamas de ouro | visor | corpo 48%, neon | 49% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_single_line` | Viseira de 1 linha | visor | corpo 90%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_split_bars` | Viseira de 2 barras | visor | corpo 89%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_twin_line` | Viseira de 2 linhas | visor | corpo 90%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_v_band` | Viseira em V larga | visor | corpo 87%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_v_chevron` | Viseira de 3 chevrons | visor | corpo 82%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_v_split` | Viseira em V partida | visor | corpo 91%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |
| `visor_v_step` | Viseira em V com degraus | visor | corpo 90%, neon | 98% | 18/18 | sim | ok | 18 cores + grade neon |

## Comandos

- Auditoria (sem tela, ~1,5 min): `godot --headless --path game -s res://tools_dev/audit_color_t509.gd -- [--only=id1,id2] [--out=ABS.json]`
- Refazer a tabela depois de mudar/criar peças: `... audit_color_t509.gd -- --write-roles` (depois rodar o teste)
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=part_color_t509`
- Pixels diferentes entre capturas: `godot --headless --path game -s res://tools_dev/pixel_diff_t509.gd -- A.png B.png ...`
- Capturas: `docs/capturas_t509/antes` e `docs/capturas_t509/depois` (caminhão com as cores; ficha da garagem).
