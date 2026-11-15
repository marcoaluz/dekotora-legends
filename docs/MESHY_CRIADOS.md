# Modelos criados na Meshy (registro de cada geração)

Começou na T-407 (lote 1 da parte 4 do prompt 23F). Cada linha é uma tarefa da API da Meshy: prompt, id, modelo, créditos,
para que serve e o que aconteceu. Plano e saldo: `docs/MESHY_ORCAMENTO.md`. Downloads originais (fora do Git, expiram na
Meshy em 3 dias, por isso baixados na hora): `docs/Referencias/Meshy lote1/<nome>_preview|_refine/` com `task.json`.
Cliente da API: `tools/meshy/t407_meshy.py` (a chave vem de `.chaves.env` e nunca é impressa nem gravada).

## Lote 1 (T-407, 2026-11-14): 6 rodas

Saldo antes: **1.221**. Teto do lote: 270 (piso 951). Gasto: **185**. Saldo depois (conferido na API): **1.036**.
Nenhuma tarefa falhou; nenhuma foi repetida.

### Escolha do modelo da prévia (documentada)

A primeira roda foi gerada nos dois modelos com o MESMO prompt, para comparar: `meshy-6-lite` (5 créditos) e `meshy-6`
(20). A lite saiu uma roda de aço comum, com a superfície ondulada (caroços do remesh) e sem os raios pedidos; a meshy-6 saiu
limpa, com raios, porcas e cubo bem definidos. **Decisão: meshy-6 para as rodas** (é a peça mais vista de perto; a lite
não serve). Comparação: `docs/capturas/novos/rodas/meshy_lite_x_m6.png`.

### Prévias (texto → 3D, só malha)

| # | Nome | Modelo | Id da tarefa | Créditos | Prompt | Para que | Resultado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | w1_spokes_lite | meshy-6-lite | `01a1db36-716d-717b-8cfd-49d79c555abe` | 5 | "A single heavy truck wheel rim only, no tire, no rubber. Polished mirror chrome, sixteen thin straight round spokes radiating from a domed center hub cap with ten hex lug nuts, flat polished outer lip. Perfectly round, rotationally symmetric, flat back side. Japanese dekotora show truck custom style. Isolated object, no text, no logo, no emblem." | teste do modelo barato (cromada de raios) | **descartada**: roda de aço genérica, superfície com caroços, ignorou os raios |
| 2 | w1_spokes_m6 | meshy-6 | `01a1db36-8180-722c-a4c5-0bc49dfb33ca` | 20 | (o mesmo da linha 1) | roda cromada de raios | **aprovada**: 8 raios largos vazados, porcas e cubo (não saíram os 16 raios finos, mas é uma roda de raios clara e diferente das outras) |
| 3 | w2_deepdish | meshy-6 | `01a1db3b-fae7-737f-810d-41f2e87c17cf` | 20 | "Deep dish chrome truck wheel rim, no tire. Very wide polished chrome outer lip forming a deep concave dish, small flat center plate with ten lug nuts and a ring of small round rivets around the lip. Japanese dekotora show truck style. Rim only, isolated object, no text, no logo." | roda prato fundo | **aprovada**: aba larga com anel de rebites e 14 raios recuados no fundo |
| 4 | w3_star | meshy-6 | `01a1db3c-0c80-72b3-87f3-0cef6142e60d` | 20 | "Truck wheel rim with a five-pointed star spoke design: five thick polished spokes shaped as a big star, a raised star shaped center cap, polished outer lip. Japanese dekotora show truck style. Rim only, no tire, isolated object, no text, no logo." | roda estrela | **aprovada**: estrela de 5 pontas formada pelos raios |
| 5 | w4_turbine | meshy-6 | `01a1db3c-1c74-741c-8682-2f53024793ee` | 20 | "Turbine style truck wheel, twenty curved angled blades swirling around the center like a jet engine fan, pointed spinner cone in the middle, flat polished outer ring. Japanese dekotora show truck style. Rim only, no tire, isolated object, no text, no logo." | roda turbina | **aprovada**: 20 pás curvas, a melhor do lote |
| 6 | w5_neon | meshy-6 | `01a1db3c-2cdc-704a-b189-54ee1630e031` | 20 | "Futuristic custom truck wheel rim with six thin open angular spokes, a recessed channel groove ring around the outer lip and a groove along each spoke holding thin glass light tubes, Japanese dekotora night style. Rim only, no tire, isolated object, no text, no logo." | roda neon | **aprovada**: 9 raios finos com friso, canal na aba (saíram 9 raios, não 6) |
| 7 | w6_rusty | meshy-6 | `01a1db3c-3fac-7452-a617-dcdb4024be71` | 20 | "Old worn work truck steel wheel rim, plain flat steel disc with six trapezoid shaped cutout windows, ten lug nuts, dents and scratches, rusty heavy duty. Rim only, no tire, isolated object, no text, no logo." | roda enferrujada de trabalho | **aprovada**: disco de aço com 10 janelas ovais e 8 porcas (diferente da `jac_steel_rims`, que tem furos redondos) |

Folhas das prévias (sem textura, 5 ângulos, as duas faces): `docs/capturas/novos/rodas/meshy_previas_a.png` e `_b.png`.

### Refinos (textura PBR 2K: cor, metal, rugosidade, normal; `enable_pbr`)

| # | Nome | Prévia | Id da tarefa | Créditos | Prompt da textura | Resultado |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | w1_spokes | 2 | `01a1db40-a625-741c-9e5f-0b773e8a7d6c` | 10 | "Polished mirror chrome truck wheel, everything chrome: spokes, lip, lug nuts and center cap. Clean, shiny, no text, no logo." | **aprovado** → `wheel_chrome_spokes` |
| 9 | w2_deepdish | 3 | `01a1db40-b85b-75fa-94a7-49e4e118fc59` | 10 | "Polished mirror chrome outer lip with shiny chrome rivets, glossy black painted spokes, chrome lug nuts and chrome center cap. No text, no logo." | **aprovado** → `wheel_deep_dish` |
| 10 | w3_star | 4 | `01a1db40-c936-72a3-acc3-b27310d2aec7` | 10 | "Shiny gold star spokes and gold center cap, polished mirror chrome outer lip, chrome lug nuts. No text, no logo." | **aprovado** → `wheel_star` |
| 11 | w4_turbine | 5 | `01a1db40-da28-729a-b3a8-fce3c3973ab7` | 10 | "Polished mirror chrome turbine blades and chrome outer ring, glossy black between the blades, chrome spinner cap. No text, no logo." | **aprovado** → `wheel_turbine` |
| 12 | w5_neon | 6 | `01a1db40-e8c0-72ae-8c86-7e80f326caf6` | 10 | "Matte black anodized metal wheel with thin bright glowing cyan neon light lines along each spoke and a cyan neon ring around the outer lip, black lug nuts. No text, no logo." | **aprovado** → `wheel_neon` (o anel ciano da aba vira a máscara de luz; a emissão da Meshy foi descartada) |
| 13 | w6_rusty | 7 | `01a1db40-fa92-7780-ac16-57a346104f4a` | 10 | "Old worn steel work truck wheel, faded red paint chipped off, heavy brown rust, dirt and grime, rusty steel lug nuts. No text, no logo." | **aprovado** → `wheel_rusty_work` |

Imagens da Meshy dos 6 refinos lado a lado: `docs/capturas/novos/rodas/meshy_refinos.png`. Nenhum tem marca, logotipo,
texto ou personagem.

### Totais do lote 1

| Item | Créditos |
| --- | --- |
| 1 prévia meshy-6-lite (comparação, descartada) | 5 |
| 6 prévias meshy-6 (todas aprovadas) | 120 |
| 6 refinos com textura PBR | 60 |
| **Total** | **185** (teto 270) |

### T-416 (2026-11-14): nomes finais no jogo das peças da T-413 e da T-415 (sem créditos novos)

Encaixadas na T-416 (simplificadas por decimate). Os refinos da T-413 e os modelos de interior da T-415 viraram estas peças:

| Id no jogo | Veio de | Pasta no jogo |
| --- | --- | --- |
| `grille_ryujin_daichi` | `refinado_p1_dragao_grade` (T-413, cabeça de dragão de ouro) | `assets/vehicles/dekotora/accessories/boss_t416/` |
| `roofbox_shrine_daichi` | `refinado_p3_bau_dragao` (T-413, santuário com dragão) | `assets/vehicles/dekotora/accessories/boss_t416/` |
| `int_chandelier_t416` | `d1` (T-415, lustre com borlas) | `assets/vehicles/dekotora/interior/meshy_t416/` |
| `int_seat_velvet_t416` | `d2` (T-415, banco de veludo) | `assets/vehicles/dekotora/interior/meshy_t416/` |
| `int_shift_dragon_t416` | `d3` (T-415, câmbio com cabeça de dragão) | `assets/vehicles/dekotora/interior/meshy_t416/` |

Nenhum crédito novo nesta tarefa.

### T-419 (2026-11-14): lote 2 no jogo (sem créditos novos)

| Id da Meshy (lote 2) | Peça | Estado | Id no jogo |
| --- | --- | --- | --- |
| `a1_para_choque_bullbar` | para-choque bull-bar com LED âmbar | no jogo (T-419) | `fb_bullbar_led` (loja, todas as cabines) |
| `a2_para_choque_samurai` | para-choque samurai | no jogo (T-419) | `fb_samurai_daichi` (exclusiva do Daichi) |
| `b1_traseiro_escamas` | traseiro de escamas de dragão | no jogo (T-419) | `rb_uroko_daichi` (exclusiva do Daichi) |
| `c2_grade_neon` | grade com medalhão de neon azul | no jogo (T-419) | `grille_neon_renji` (exclusiva do Renji) |

Malhas e UV da Meshy mantidos; materiais por cor do triângulo (sem bake). Para-choques da frente em faixas TOP/MID/BOT.

## T-420 (2026-11-15): retratos do Daigo Tanaka (chefe 1), `nano-banana-2` (6 créditos cada, 30 no total; saldo depois: 791)

Cinco expressões do rosto do chefe 1 (mesmo rosto do `chefe1.png`), aprovadas pelo Marco. Cópias em `docs/Personagens/Daigo Tanaka - Primeiro Chefe/` (pasta fora do Git); originais em `docs/capturas/novos/daigo_t420/`; retratos do jogo em `game/assets/ui/portraits/chefe1*.png` (T-420, `make_portraits_t366.gd`).

| Expressão | Id da tarefa | Créditos | Resultado |
| --- | --- | --- | --- |
| neutral | `01a1dfb6-27f5-72e3-8b4b-8c57e7432c19` | 6 (prévia) | aprovada pelo Marco |
| talk | `01a1dfb6-cfe7-71fe-9033-a3dec9182794` | 6 | aprovada pelo Marco |
| win | `01a1dfb6-d22e-7351-9209-aeb576abd15b` | 6 | aprovada pelo Marco |
| lose | `01a1dfb6-d427-73c7-b988-9b380bbd9fb1` | 6 | aprovada pelo Marco |
| angry | `01a1dfb6-d5bb-74a9-93ac-8b7bb4f6b3c3` | 6 | aprovada pelo Marco |

Pendente: o retrato ainda não é usado no duelo (`figure` continua `rival1`, porque `RivalFigure` não conhece `chefe1` e não tem as expressões `taunt` e `confident`) e a voz do rival `boss_kanto` passa a `chefe_01` só depois que o Marco commitar o `rival.tres`.
