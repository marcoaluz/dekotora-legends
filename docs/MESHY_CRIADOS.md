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

## T-413 (2026-11-14): peças-herói do Daichi Shirogane (dragão e baú do dragão)

Teto autorizado pelo Marco: 140 créditos (reserva intocável de 150; saldo antes: 1.036). Prévias sem textura, `meshy-6`, 20 créditos cada.

| # | Nome | Id da tarefa | Créditos | Resultado |
| --- | --- | --- | --- | --- |
| 1 | cabeça de dragão (emblema da grade) | `01a1dbb4-82ba-737d-a37f-3946aa078c5f` | 20 | muito detalhada, feroz, simétrica; candidata forte (24 MB bruto, precisa simplificar) |
| 2 | dragão enrolado em S (para-choque) | `01a1dbb4-906e-7078-a0df-1d6ea6c8cd7a` | 20 | ficou sentado com a pérola, simpático e pouco épico; descartar (10 MB bruto) |
| 3 | baú do dragão (ornamento de teto, santuário laqueado) | `01a1dbb4-9acd-7229-965f-97c244b3e9f6` | 20 | santuário-pagode com dragão enrolado, lanternas e relevos; candidata forte (27 MB bruto) |
| 4 | coroa-trono de dois dragões (teto) | `01a1dbb4-a9e7-771a-8a46-c5fccccf756e` | 20 | dois dragões bons no topo, base parece um capacete/tanque; aproveitável só o topo (22 MB bruto) |

Subtotal das prévias: 80 créditos. Falta o refino com textura (10 cada, até 3) depois que o Marco escolher.

Arquivos (prévia PNG e GLB bruto sem textura): `docs/capturas/novos/chefes_t413/`. Os links da Meshy expiram em 3 dias (2026-11-17); já baixados.
Saldo esperado depois das prévias: 1.036 − 80 = 956.

### T-413: refinos (textura PBR 2K com mapa de emissão, `enable_pbr`)

| Peça | Prévia | Id do refino | Créditos | Resultado |
| --- | --- | --- | --- | --- |
| cabeça de dragão (grade) | 1 | `01a1dbbb-27fb-74b0-9421-6b6e737fb8a8` | 10 | aprovado para encaixe; textura ouro/preto/vermelho/marfim; GLB 46 MB, 1,36 mi faces: PRECISA simplificar (Blender decimate) |
| santuário com dragão (baú) | 3 | `01a1dbbb-32db-72bb-a4c4-9a1faa6fcafc` | 10 | aprovado para encaixe; GLB 52 MB, 1,49 mi faces: PRECISA simplificar |

Arquivos: `docs/capturas/novos/chefes_t413/refinado_p1_dragao_grade.glb` e `refinado_p3_bau_dragao.glb` (+ pastas `_textures` com cor, metal, rugosidade, normal e emissão). Folha: `docs/capturas/novos/chefes_t413/folha_chefes.png` (os refinados aparecem pretos em Workbench porque o material é todo metálico; a cor real está em `base_color.png`).

## T-415 (2026-11-14): lote 1 de peças novas, `meshy-t2.5` smart-topology (5 créditos cada, sem textura)

Teto que me imponho: 560 de 806 acima da reserva de 150. Alvo de faces: 5 a 8 mil (cada GLB tem 95 a 150 KB, contra 10 a 27 MB do `meshy-6` padrão).

| # | Peça | Id da tarefa | Créditos | Resultado |
| --- | --- | --- | --- | --- |
| a1 | para-choque bull-bar cromado | `01a1dbba-9120-7497-bb7d-c878917a2fcc` | 5 | FALHOU: virou um SUV inteiro |
| a2 | para-choque samurai | `01a1dbba-9e1d-7502-ad4e-87ed433347f8` | 5 | FALHOU: virou um carro com asas |
| a3 | para-choque em ondas | `01a1dbba-ae3f-7626-9c1e-033afec347f1` | 5 | FALHOU: virou a frente de uma cabine |
| b1 | para-choque traseiro de escamas | `01a1dbba-b99e-7365-9146-4c743789edaa` | 5 | FALHOU: virou uma picape |
| c1 | grade com emblema | `01a1dbba-c5fb-738a-b72d-86d416ead6e4` | 5 | FALHOU: virou um chassi de carreta |
| d1 | lustre com borlas (teto da cabine) | `01a1dbba-d1a9-7784-bc4a-79fcd3d5bd3f` | 5 | bom (parece uma lanterna chinesa com borlas) |
| d2 | banco de veludo | `01a1dbba-dcec-70f8-b02c-c37222113ce4` | 5 | bom (banco capitonê com cabeceira) |
| d3 | câmbio com cabeça de dragão | `01a1dbba-e695-776e-9ee6-76255f6a4ab1` | 5 | razoável (o dragão ficou baixo em detalhe) |

Folha: `docs/capturas/novos/pecas_t415/folha_previas.png` (script `blender/scripts/contact_glb_t415.py`).

**Lição:** pedir "para-choque" ou "grade" por texto faz a Meshy desenhar o VEÍCULO inteiro (25 créditos perdidos nos 5 primeiros). Peças de carroceria precisam do caminho por imagem (imagem do objeto isolado em fundo branco, depois image-to-3d) ou serem modeladas no Blender. Itens soltos (interior, ornamentos) funcionam bem por texto.

Total desta sessão (prévias do dragão/baú 80 + refinos 20 + lote T-415 40) = 140. Saldo conferido depois: ver `meshy_check_balance`.

### T-415, lote 2: peças de carroceria pelo caminho da IMAGEM (imagem isolada primeiro, depois image-to-3d)

Imagens `nano-banana-2-lite` (3 créditos cada, fundo removido). Depois `meshy_image_to_3d`: `meshy-t2.5` smart-topology, 12.000 faces, textura `meshy-n1` (cor da própria imagem) = 5 + 10 = 15 créditos cada.

| Peça | Imagem (tarefa) | 3D (tarefa) | Créditos | Resultado |
| --- | --- | --- | --- | --- |
| para-choque samurai (kabuto, laca preta e ouro, chifres) | `01a1dbd0-1c8b-77a5-a471-c40a4995ea86` | `01a1dbd0-e5d5-7029-a57d-404d5d82f9fc` | 3 + 15 | imagem excelente |
| para-choque bull-bar cromado com LED âmbar | `01a1dbd0-1ba3-7137-b883-9e6bae101568` | `01a1dbd0-ec48-7140-a391-8c2faef62a32` | 3 + 15 | imagem excelente (tubos vazados) |
| para-choque traseiro de escamas de dragão, lanternas vermelhas | `01a1dbd0-1d94-763e-ab4c-a6b321bd6038` | `01a1dbd0-f1bd-72ab-9821-441a520918cf` | 3 + 15 | imagem excelente (pequeno pseudo-texto no suporte do paralama) |
| grade cromada com moldura dourada, com TEXTO ("AETHELRED TRUCKS") | `01a1dbd0-1e81-7712-a6b4-721a02252738` | não gerado | 3 | descartada: tem texto/marca |
| grade, medalhão SEM texto, luz de neon azul | `01a1dbd0-e4a0-7089-8778-83f3bfccc906` | `01a1dbd1-d064-76a1-a07b-d3bd4987aa9e` | 3 + 15 | ótima, sem texto |

Resultado do lote 2 (todos com 11 a 12 mil faces e 2,4 a 4,4 MB de GLB com textura): samurai excelente; grade ótima; bull-bar e traseiro com boa geometria, partes cromadas saíram em cinza claro (a cor vem só da imagem: `meshy-n1` não faz PBR) e pedem material de cromo no encaixe. Arquivos: `docs/capturas/novos/pecas_t415/lote2/`, folha `docs/capturas/novos/pecas_t415/folha_lote2.png`.
Custo do lote 2: 5 imagens × 3 + 4 modelos × 15 = 75 créditos. Total do programa T-413/T-415 até aqui: 140 + 75 = 215 (teto 560).
**Receita que funciona para peças de carroceria:** (1) imagem do objeto isolado com `nano-banana-2-lite` (3 créditos, "ONLY a single ... nothing else, no vehicle, isolated on plain white background", `remove_background`), (2) conferir se há texto/marca na imagem e refazer se houver, (3) `image_to_3d` com `meshy-t2.5` smart-topology 12.000 faces e `meshy-n1`.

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

## T-421 — foguete, peça de topo e viseira do Renji e do Daichi, para-choques do Renji (2026-11-15)

Receita do lote 2 (imagem isolada nano-banana-2-lite 3 cr, remove_background, depois image-to-3d meshy-t2.5 smart-topology 12.000 faces + texture meshy-n1, 15 cr). **Custo desta rodada: 144** (8 imagens = 24, 8 modelos = 120; teto escrito 200). Arquivos em `docs/capturas/novos/pecas_t421/` (imagens, `glb/`, `folha_imagens.png`, `folha_3d.png`), expiram na Meshy em 3 dias (2026-11-18).

| Peça | Imagem (id) | Modelo 3D (id) | Faces |
| --- | --- | --- | --- |
| a1 foguete dragão (Daichi) | 01a1dfcd-5e42-7379-bb19-e910fb51f80f | 01a1dfce-f5e9-7171-b43c-73177affb4ec | 12.296 |
| a2 foguete art déco (Renji) | 01a1dfcd-5d5b-723e-b1a3-df4fd74b5fe6 | 01a1dfce-f97d-726b-9720-af78fdc91fdb | 11.963 |
| b1 para-choque dianteiro (Renji) | 01a1dfcd-62a2-7799-b5a8-26404f9f6992 | 01a1dfce-fca7-7089-b3df-35ed264d2756 | 11.639 |
| b2 para-choque traseiro (Renji) | 01a1dfcd-638e-72ab-bf81-8ade73eb2932 | 01a1dfcf-005c-736d-8ddf-222cb7095a7f | 11.055 |
| c1 portal torii dos dragões (Daichi, topo) | 01a1dfcd-600f-750b-ba51-50c4cb9dad3a | 01a1dfcf-034d-735d-8bc3-06db525215dc | 11.494 |
| c2 leque dos arranha-céus (Renji, topo) | 01a1dfcd-5f27-7434-937b-7cfb28a9d50c | 01a1dfcf-073c-76e3-b9b0-77308ae50c09 | 10.036 |
| d1 viseira dragão (Daichi) | 01a1dfcd-61c8-77d1-a0ad-750e72200a2f | 01a1dfcf-0b61-7798-80ef-1eaf1fe4d92e | 12.495 |
| d2 viseira art déco (Renji) | 01a1dfcd-60ed-76dd-985d-e98525ac193d | 01a1dfcf-0f04-7468-9d3e-e88ba4be0036 | 12.789 |

**Saldo conferido depois: 352** (mensal 122 + permanente 230; reserva 150 intocável). Esperado era 647: a diferença de 295 é de **outra sessão** que gera, na mesma conta, objetos de cenário da estrada (cones, barreiras, contêiner, cabine de telefone etc., text-to-3d). Acima da reserva restam 202.

**Refação das viseiras (2026-11-15, correção do Marco: a viseira do jogo é uma placa comprida, não óculos):** 2 imagens (6 cr) + 2 modelos (30 cr) = **36**. Os foguetes literais a1/a2 e as viseiras de óculos d1/d2 (30 + 30 créditos) ficaram sem uso (viseiras: modelos d1/d2; foguetes: a1/a2).

| Peça | Imagem (id) | Modelo 3D (id) |
| --- | --- | --- |
| d1b viseira placa dragão (Daichi) | 01a1dfd5-3c5c-755c-9225-9b24366ba4f0 | 01a1dfd5-c9f2-7764-a707-01f8ef49e66c |
| d2b viseira placa art déco (Renji) | 01a1dfd5-3d55-770e-b289-b3b5459d2098 | 01a1dfd5-cd27-74ba-a0b8-a0bd0249ac10 |

Total da T-421 até aqui: 144 + 36 = 180 (teto escrito 200 + 60 = 260). **Saldo conferido: 161 (tudo permanente; mensal 0); reserva de 150 intocável: restam 11 acima dela.** A outra sessão (objetos de cenário) gastou cerca de 450 créditos nesta conta no mesmo período.

**Nomes no jogo (mapa dos 10 GLB de `docs/capturas/novos/pecas_t421/glb/`, feito em 2026-11-15):** a1 = `rocket_ryu_missile_daichi`; a2 = `rocket_deco_ship_renji`; b1 = `fb_deco_sky_renji`; b2 = `rb_deco_sky_renji`; c1 = `deck_torii_daichi`; c2 = `deck_fan_renji`; d1 = `visor_ryu_megane_daichi`; d2 = `visor_deco_specs_renji`; d1b = `visor_ryu_uroko_daichi`; d2b = `visor_deco_sky_renji`. Os GLB a1 e a2 viram o foguete alternativo; a barra esticável (`rocket_ryu_daichi`, `rocket_deco_renji`) é feita no Blender, não vem da Meshy.

## T-420 (2026-11-15): lotes 2, 3 e 4 da parte 4 do 23F (placas, detalhes de caminhão, objetos de fase)

OK do Marco: "ok, tudo entra". Regra: gastar só até saldo − 150 (conferido na API antes de CADA pedido, `tools/meshy/t420_meshy.py`).
Modelo: prévia `meshy-t2.5` smart topology (5 créditos, malha já no orçamento: 1.400 a 5.500 triângulos) → folha de contato → refino
`meshy-6` com textura PBR 2K (10 créditos) só do que foi aprovado. Downloads (fora do Git): `docs/Referencias/Meshy t420/lote<N>/`.
Conversão sem bake: `blender/scripts/build_t420_props.py` (tabela `lib/t420_props_table.py`) → `game/assets/props/meshy_t420/{signs,truck,stage}/`.

| Lote | Nome Meshy | Id no jogo | Prévia | Refino | Créditos | Resultado |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | s1_round | `sign_round_t420` | `01a1dfb8-945e-726f-bcb2-44532257f0c8` | `01a1dfb9-fb77-74e3-a3bb-755563daa636` | 15 | placa grande (1,47 m) para 2,9 m de altura; face repintada |
| 2 | s2_diamond | `sign_diamond_t420` | `01a1dfb8-a30e-7074-9a2c-16566ca3b50e` | `01a1dfba-0cf2-72e8-afa8-8a5a67a7531d` | 15 | aprovado |
| 2 | s3_stop | `sign_stop_t420` | `01a1dfb8-b03d-72b7-aab5-ed38a77caa93` | `01a1dfba-1d21-72e4-a353-0dbfbb4adbca` | 15 | Meshy fez triângulo de ponta para cima com "STOP": placa virada no Blender e face repintada lisa |
| 2 | s4_blue_guide | `sign_blue_guide_t420` | `01a1dfb8-bfcf-767c-a17a-f4f7ecc7bdcc` | `01a1dfba-2e60-732e-8874-3f6237b8a09a` | 15 | aprovado |
| 2 | s5_green_cantilever | `sign_green_arm_t420` | `01a1dfb8-cf18-77d3-b7a3-d748214bdebb` | `01a1dfba-3e36-7204-8372-5c3670e8c1b9` | 15 | aprovado |
| 2 | s6_message_board | `sign_message_t420` | `01a1dfb8-dbc6-711b-aad4-3d4d35a9ba82` | `01a1dfba-4dc4-7429-9fa3-191130209c7e` | 15 | aprovado |
| 3 | d1_antenna | `truck_antenna_t420` | `01a1dfba-947c-7792-a165-3faa1e1b9a22` | `01a1dfc6-726a-75e6-b5c9-ded4290b11ac` | 15 | aprovado |
| 3 | d2_exhaust | `truck_exhaust_t420` | `01a1dfba-a22a-705e-8686-0383548b928c` | `01a1dfc6-801c-72a2-8bb5-51ba67d8250c` | 15 | aprovado |
| 3 | d3_fog_lamp | `truck_fog_lamp_t420` | `01a1dfba-b581-7736-89d2-9a076d4f1606` | `01a1dfc6-8d6f-778b-8b0d-cdc08d695edc` | 15 | toda cromada (lente perdeu a cor) |
| 3 | d4_fuel_tank | `truck_fuel_tank_t420` | `01a1dfba-c5d0-760b-a485-45419268aa2f` | `01a1dfc6-9abb-70eb-87c4-e555ee715498` | 15 | aprovado |
| 3 | d5_chain | `truck_chain_t420` | `01a1dfba-d47e-75bd-a7e2-eb90a0335e39` | `01a1dfc6-a98a-7451-b231-a987b9179063` | 15 | toda cromada |
| 3 | d6_roof_lamp | `truck_roof_lamp_t420` | `01a1dfba-e49c-7665-8a42-0f68ab1b49d0` | `01a1dfc6-b7a4-75cf-b89b-798d50d1180e` | 15 | aprovado |
| 3 | d7_emblem | `truck_emblem_t420` | `01a1dfba-f3a2-7726-82c1-bfac27d1eb62` | `01a1dfc6-c51a-77e9-bbcf-dcce84235fa4` | 15 | aprovado |
| 3 | d8_mud_flap | — | `01a1dfbb-00a1-7075-b2ed-afacfd34664d` | — | 5 | FALHOU: virou um carrinho; refeita (v2) |
| 3 | d8_mud_flap_v2 | `truck_mud_flap_t420` | `01a1dfc7-4169-75ce-9138-8be38b260425` | `01a1dfd1-7f06-7547-b64f-19c9723fa78c` | 15 | virou para-barro LARGO (1,76 m), não o de 0,6 m pedido |
| 4 | p01_cone | `cone_t420` | `01a1dfc7-6a6b-71d5-be63-458a50734dff` | `01a1dfd0-17d5-7286-aee9-c75e4e30dbe6` | 15 | aprovado |
| 4 | p02_drum | `drum_t420` | `01a1dfc7-77c7-7282-9be0-a136f6f524f6` | `01a1dfd0-261d-76f6-815b-d47e59bb6177` | 15 | aprovado |
| 4 | p03_barricade | `barricade_t420` | `01a1dfc7-8678-7270-9280-4f9c52391531` | `01a1dfd0-3f86-7642-92a2-99b1085c398b` | 15 | aprovado |
| 4 | p04_toll_booth | `toll_booth_t420` | `01a1dfc7-95aa-7274-b39e-7ab96a8a0654` | `01a1dfd0-8609-76b9-86a4-efdfb8f24faa` | 15 | aprovado |
| 4 | p05_vending | `vending_t420` | `01a1dfc7-a3f6-779e-9e22-ae56bdf2065f` | `01a1dfd0-9738-713c-a833-6ea8b43c9a3d` | 15 | lateral com pseudo-letras (parecem kanji) na textura |
| 4 | p06_phone_booth | `phone_booth_t420` | `01a1dfc7-b46d-755e-9529-0af40da4bdc2` | `01a1dfd0-a547-7333-bcde-0d2beb9e02f3` | 15 | aprovado |
| 4 | p07_street_lamp | `street_lamp_t420` | `01a1dfc7-c224-76d2-8f21-0b2cdc20ef73` | `01a1dfd0-b577-72ab-b654-845386ab9925` | 15 | poste sem braço curvo (cabeça no topo) |
| 4 | p08_utility_pole | — | `01a1dfc7-cf69-70d7-a2c7-65a3445291f1` | — | 5 | FALHOU: saiu só o topo do poste |
| 4 | p09_billboard | `billboard_t420` | `01a1dfc7-e071-7242-9c59-ef053d70706b` | `01a1dfd0-c5c7-7422-a9fa-5a650a3d69a6` | 15 | face com sombras; a imagem do outdoor deve vir do Godot por cima |
| 4 | p10_container | `container_t420` | `01a1dfc7-ee44-7545-82a4-04214d094d2e` | `01a1dfd0-d41f-7555-81a8-d3a6cdf3c5da` | 15 | proporção da Meshy errada: escala por eixo 6,06 × 2,59 × 2,44 |
| 4 | p11_tire_stack | `tire_stack_t420` | `01a1dfc7-fd24-71c3-871f-5da653c7af67` | `01a1dfd0-e0bb-7489-8b9e-e62823a158b9` | 15 | aprovado |
| 4 | p12_sand_dune | `sand_dune_t420` | `01a1dfc8-0a57-77a1-9fc5-0efe07de7ecd` | `01a1dfd1-25a5-75c4-bf87-50856ca6a1b5` | 15 | aprovado |
| 4 | p13_jersey | `jersey_t420` | `01a1dfc8-1b5a-7797-bf3a-90027ae7fa79` | `01a1dfd1-3420-767a-846c-10909a3492c0` | 15 | proporção errada: escala por eixo 2,0 × 0,81 × 0,62 |
| 4 | p14_stone_lantern | `stone_lantern_t420` | `01a1dfc8-28a7-730d-a459-7ede9addab61` | `01a1dfd1-44d8-7490-97cf-a33a64621d2e` | 15 | aprovado |
| 4 | p15_shrine | `shrine_t420` | `01a1dfc8-38af-708b-a209-c77e04b22c70` | `01a1dfd1-5b74-75e4-a259-a91dbc087ca0` | 15 | aprovado |
| 4 | p16_crates | `crates_t420` | `01a1dfc8-4ceb-7698-9e41-a419a4c45b3d` | `01a1dfd1-7198-7086-a7c7-418491c1820d` | 15 | aprovado |
| 4 | p08_utility_pole_v2 | — | `01a1dfd1-8b3a-711b-8bf4-407cec613cc9` | — | 5 | prévia paga; refino NÃO feito (saldo perto da reserva): fora do jogo |

Total gasto pela T-420: **450 créditos** (lote 2: 90; lote 3: 125; lote 4: 235). Saldo conferido no começo: 821; no fim: 161.
**Atenção**: outra sessão gastou ~210 créditos na mesma conta enquanto a T-420 rodava (saldo caiu 30 antes do 1º pedido e 144
entre dois pedidos meus). Saldo final 161: só 11 acima da reserva de 150. A T-420 parou de pedir na Meshy.

Folhas: `docs/capturas/novos/meshy_t420/lote{2,3,4}_previas.png` (prévias) e `lote{2,3,4}_final.png` (no jogo: frente, 3/4, lado,
trás e só a forma com backface culling) + `_legenda.txt`. Teste: `-- --only=meshy_props_t420` (4/4).

## T-423 (2026-11-15): peças externas da T-390 na loja (sem créditos novos)

Nenhum crédito Meshy gasto. As 4 peças são das gerações da T-390 (plano pago), reaproveitadas como peças da loja (incomuns).

| Origem (T-390) | Peça no jogo (T-423) | Pasta |
| --- | --- | --- |
| `Dekotora_Chrome_Wheel` | `wheel_spike_chrome` (Aro cromado de ponteira) | `game/assets/vehicles/dekotora/accessories/meshy_t423/` |
| `Dekotora_Exhaust_Stacks` | `stack_shield_chrome` (Chaminé com proteção furada) | idem |
| `Dekotora_Front_Grille` | `grille_crest_chrome` (Grade do brasão cromado) | idem |
| `Dekotora_Bumper` | `fb_fog_chrome` (Para-choque de neblina cromado) | idem |

## T-425 (2026-11-15): correcao de 4 modelos da T-420 (sem creditos)

Corrigidos por `build_t420_props.py` (opcoes `tex_fix`, `arm`, `shrink`, `sx`); folhas em `docs/capturas/novos/meshy_t425/`; teste `-- --only=meshy_props_t420` 4/4.

- `vending_t420`: pseudo-letras da lateral repintadas lisas.
- `street_lamp_t420`: braco curvo com luminaria adicionado (alcance 2,1 m para -Z); pivo no eixo do poste (`pivot` = `pole_axis`).
- `sign_round_t420`: placa encolhida para 0,76 m, poste esticado, altura 2,9 m mantida.
- `truck_mud_flap_t420`: afinado em X para 1,10 m.

## T-427 (2026-11-15): objetos da T-420 nas fases (sem créditos)

- 6 placas e 15 objetos de fase nas 3 rotas (`game/scripts/road3d/meshy_props/`).
- 8 `truck_*` sem uso; excluídos da exportação.
- Nenhum crédito gasto.

## T-617 (2026-12-05): imagens dos 3 rivais comuns (18 créditos, saldo 161 → 143, abaixo da reserva com aval do Marco)

- Texto para imagem, nano-banana-2, 3:4, prompts de docs/IMAGENS_RIVAIS.md (bloco comum + linha de cada um), 6 créditos cada:
  - `trovao_rosa` (Sakura Tachibana): tarefa 01a2485c-05c5-7402-a768-4fd4b54201ab
  - `dragao_aco` (Tetsuji Tatsumi): tarefa 01a2485c-7a51-7655-b417-f8c4adfdb8c0
  - `lua_cromada` (Hikaru Tsukishima): tarefa 01a2485c-7c3c-7724-8ef2-de6469255e9d
- Originais em docs/Personagens/<Nome> - Rival/ (896×1200). Sem expressões (decisão do Marco).
- Retrato 512×640 SEM FUNDO, como os chefes (build_t393_semfundo.py com `keep_main`: só o pedaço ligado ao corpo,
  tira as manchas soltas do fundo de estúdio). Recorte de busto em RECTS de make_portraits_t366.gd. Prints em docs/capturas_t617/.
