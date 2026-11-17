# Economia ATUAL do jogo (levantamento T-432, 2026-11-16)

Fotografia dos números que o jogo usa **hoje** (commit `a606ed6d`), com o arquivo e a linha onde cada um mora.
Nada aqui foi mudado no jogo. A proposta de economia nova está em `docs/ECONOMIA.md`; o simulador, em `docs/economia/`.
Os números de peças, fretes, cargas, etapas e rivais são lidos direto de `game/data/` por `docs/economia/ler_dados.py`
(resumo gravado em `docs/economia/saida/dados_jogo.json`).

> `docs/BALANCEAMENTO.md` está **desatualizado** em pontos de dinheiro: a Campanha de 12 fases (T-380) paga de 30.000 a
> 150.000 ¥ por fase, e não os 12.000/18.000/24.000/60.000 ¥ da tabela da T-313. Os valores abaixo são os dos arquivos.

## 1. Pagamento de uma corrida

| Item | Regra hoje | Onde |
| --- | --- | --- |
| Fórmula | `pagamento = frete × (1 − perda_carga) + frete × bônus_posição + Fama_ganha × 50 + bônus_combo` | `game/scripts/sim/race_rules.gd:37-39` + `game/scripts/sim/style_combo.gd:188-195` |
| Quem recebe | **Só a vitória** (1º lugar e dentro do prazo). Derrota ou prazo estourado = **0 ¥ e 0 Fama** | `race_rules.gd:53-55, 75-77` |
| Bônus de posição | 1º +50%, 2º +20%, 3º +5%, 4º 0% (só o +50% chega a ser pago, porque só a vitória paga) | `race_rules.gd:8` |
| Perda de carga | `0,4 × (1 − integridade)`, de 0 a 40% do frete | `race_rules.gd:33-34`, `truck_sim.gd:27` (`MAX_CARGO_LOSS`) |
| Integridade da carga | saúde do sistema "carga" − penalidade de contato ÷ 0,4 | `truck_sim.gd:138-154` |
| Penalidade de contato | batida: 0,4% × Δv (m/s) × fragilidade · encostar: 0,4% × fragilidade · teto 40% | `truck_sim.gd:28-29, 149, 154` |
| Bônus de Fama | `Fama_ganha × 50 ¥` (`FAME_TO_YEN`) | `race_rules.gd:11, 39` |
| Bônus de combo | 120 ¥ por ponto do melhor combo, teto 6.000 ¥, só na vitória | `style_combo.gd:32-33, 81-82, 188-195` |
| Onde o saldo sobe | `profile.money += res.pay` (offline); servidor faz o mesmo no fim da sala | `game_state.gd:1487`; `net/server_main.gd:300, 309` |
| Prêmio da etapa | Somado **à parte**, só na 1ª vitória da fase (`reward_money`) | `game_state.gd:1621-1623`; `data/campaign_progress.gd:105-107` |
| Venda de peça | 50% do preço | `game_state.gd:578` |

### Frete de cada tipo de corrida

| Corrida | Frete usado | Onde |
| --- | --- | --- |
| Frete do Mercado | `reward` do contrato (abaixo) | `road3d/race_scene_3d.gd:148` |
| Etapa da Campanha | o melhor contrato do quadro **naquele trecho** que cabe no baú; sem contrato = frete do trecho | `game_state.gd:1576-1586`; `race_scene_3d.gd:146-148` |
| Corrida rápida | fixo **25.000 ¥** (sem prazo, com 3 bots; só paga se vencer) | `race_scene_3d.gd:74, 146` |
| Corrida com amigos (online) | frete do trecho, ou 25.000 ¥ sem trecho | `net/room.gd:186`; `net/client_sync.gd:42` |

### Trechos (rotas)

| Trecho | Frete (¥) | Fama para liberar | Prazo (s) | Rival dos fretes | Onde |
| --- | --- | --- | --- | --- | --- |
| `kanto_1_coast` (Costa) | 30.000 | 0 | 248 | `rival_coast` (fácil) | `game/data/routes/kanto_1_coast.tres` |
| `kanto_2_viaduct` (Viaduto) | 45.000 | 20 | 303 | `rival_urban` (Fama 20, Destaque 40) | `.../kanto_2_viaduct.tres` |
| `kanto_3_mountain` (Montanha) | 67.500 | 60 | 228 | `boss_kanto` (Fama 0, Destaque 0 desde a T-431) | `.../kanto_3_mountain.tres` |

### Contratos do Mercado de fretes

| Item | Regra | Onde |
| --- | --- | --- |
| Valor | `frete do trecho × pay_mult da carga × (0,8 + 0,6 × peso relativo)`, de 50 em 50 ¥ | `data/contracts.gd:64-68` |
| Faixa | de 0,64× a 1,96× o frete do trecho (cerâmica pesada no baú = o máximo) | idem |
| Quantos | 2 por trecho liberado; o 1º sempre cabe no modelo | `contracts.gd:14, 82-95` |
| Novo quadro | ao concluir um frete, ao trocar de carroceria ou no botão ATUALIZAR (**de graça, sem limite**) | `game_state.gd:1656-1683` |
| Perecível | prazo × 0,8 | `contracts.gd:16, 105` |

| Carga | Peso (t) | `pay_mult` | Fragilidade | Tipo | Precisa de | Arquivo |
| --- | --- | --- | --- | --- | --- | --- |
| Cerâmica | 3–7 | 1,40 | 2,2 | frágil | baú | `data/cargo/ceramica.tres` |
| Eletrônicos | 3–8 | 1,35 | 1,8 | frágil | baú | `eletronicos.tres` |
| Combustível | 8–14 | 1,20 | 0,8 | pesada | tanque | `combustivel.tres` |
| Alimentos | 4–10 | 1,15 | 1,2 | perecível | baú | `alimentos.tres` |
| Aço | 10–16 | 1,10 | 0,5 | pesada | qualquer | `aco.tres` |
| Peças industriais | 6–14 | 1,00 | 1,0 | normal | qualquer | `pecas_industriais.tres` |
| Madeira | 8–16 | 0,90 | 0,6 | pesada | qualquer | `madeira.tres` |
| Grãos | 8–14 | 0,85 | 0,7 | normal | graneleira | `graos.tres` |
| Brita | 10–16 | 0,80 | 0,3 | pesada | graneleira | `brita.tres` |

## 2. Fama e Destaque

| Item | Regra hoje | Onde |
| --- | --- | --- |
| Fama da corrida | `Destaque das peças inteiras × fator_posição + ultrapassagens × 2`, **só na vitória** | `race_rules.gd:21-22, 55` |
| Fator de posição | 1,0 / 0,8 / 0,6 / 0,5 (na prática só o 1,0, porque só a vitória dá Fama) | `race_rules.gd:9` |
| Destaque | Σ Fama das peças instaladas e inteiras (mural riscado perde proporcional) + escape + pintura + adesivos | `game_state.gd:1264-1278` |
| Pintura | branco 0 · grafite 3 · vermelho/azul 6 (Fama 10) · rosa/jade 9 (Fama 30) · dourado 14 (Fama 60); **grátis** | `data/style_catalog.gd:7-14` |
| Adesivos | +6 cada, até 4; **grátis** | `style_catalog.gd:16-17` |
| Prêmio de Fama da etapa | 15 a 60 (1ª vitória) | `data/campaign/f01..f12.tres` |
| O que a Fama libera | trechos (20 e 60), etapas (0 a 180), modelos pagos (20 a 120), 35 peças (10 a 30), cores de pintura | `.tres` de cada coisa |

Consequência: com um caminhão decorado (Destaque ~180 na medição), **uma vitória dá ~180 de Fama**, mais que a
exigência da última etapa (180). A Fama deixa de ser uma trava muito cedo.

## 3. Campanha (12 fases, todas contra chefes)

Prêmio só na 1ª vitória de cada fase, somado ao pagamento da corrida. Arquivos em `game/data/campaign/fNN.tres`.

| Fase | Trecho | Chefe (rival) | Fama p/ correr | Rival pede (Fama / Destaque) | Prêmio ¥ | Prêmio Fama |
| --- | --- | --- | --- | --- | --- | --- |
| f01 | Montanha | `boss_kanto` (Daigo) | 0 | 0 / 0 | 30.000 | 15 |
| f02 | Viaduto | `boss_punk` (Reika Nakamura) | 15 | 15 / 25 | 36.000 | 15 |
| f03 | Costa | `boss_veteran` (Takeshi) | 35 | 35 / 50 | 44.000 | 20 |
| f04 | Montanha | `boss_drift` (Ren) | 60 | 60 / 80 | 56.000 | 25 |
| f05 | Costa | `boss_geisha` (Miyuki) | 90 | 90 / 110 | 72.000 | 30 |
| f06 | Montanha | `boss_kanto` | 100 | 0 / 0 | 76.000 | 30 |
| f07 | Costa | `boss_veteran` | 105 | 35 / 50 | 80.000 | 32 |
| f08 | Viaduto | `boss_punk` | 110 | 15 / 25 | 84.000 | 34 |
| f09 | Montanha | `boss_drift` | 115 | 60 / 80 | 88.000 | 36 |
| f10 | Costa | `boss_geisha` | 120 | 90 / 110 | 90.000 | 38 |
| f11 | Viaduto | `boss_suit` (Renji) | 130 + f01–f10 | 130 / 140 | 92.000 | 40 |
| f12 | Montanha | `boss_oyabun` (Daichi) | 180 + f01–f10 | 180 / 180 | 150.000 | 60 |
| **Total** | | | | | **898.000** | **375** |

- Pinturas de chefe (lendárias, fora da loja) vêm **de graça** na 2ª vitória contra o chefe (Renji e Daichi: 1ª), regra em
  `data/boss_rewards.gd:80-84, 131-148`; peças exclusivas não têm preço (só "valor" de revenda).
- Os prêmios de Fama das fases somados (375) já passam de todas as exigências: **a Campanha não trava por Fama**,
  só pela dificuldade do chefe e pelo Destaque mínimo de alguns rivais.

## 4. Peças da loja

Contagem pela regra de `GameState.all_parts()` + `can_buy()` (`game_state.gd:387-396, 436-454`): fora as retiradas
(`data/retired_parts.gd`, 36 ids), as escondidas (`shop_hidden`), os prêmios de chefe (`reward_of`) e as de fábrica
(`factory_of`). **362 arquivos de peça, 259 à venda, soma 5.799.000 ¥.** Preço, Destaque e Fama mínima moram em cada
`game/data/parts/<id>.tres` (`price`, `fame`, `fame_required`, `rarity`). Lista completa, peça a peça, em
`docs/economia/saida/precos_atual_x_proposta.csv` (e na aba "Precos atual x proposta" da planilha).

### Por raridade

| Raridade | Peças | Mais barata ¥ | Mais cara ¥ | Média ¥ | Soma ¥ |
| --- | --- | --- | --- | --- | --- |
| comum | 44 | 3.000 | 20.000 | 10.614 | 467.000 |
| incomum | 149 | 9.000 | 32.000 | 20.510 | 3.056.000 |
| rara | 37 (+1 escrita "raro", `fender_checker_led`) | 28.000 | 48.000 | 37.108 | 1.373.000 (+26.000) |
| lendária | 11 | 52.000 | 72.000 | 60.000 | 660.000 |
| clássica (sem raridade) | 17 | 3.000 | 28.000 | 12.765 | 217.000 |

- **Fama mínima**: 224 das 259 peças pedem **Fama 0** (inclusive todas as raras e lendárias); 33 pedem 20, uma 10, uma 30.
  Com os 50.000 ¥ do começo já dá para comprar uma rara (a partir de 28.000 ¥).
- A raridade é só etiqueta (`part_def.gd:18-19`): não trava a compra.
- Achado de dados: `fender_checker_led.tres` tem `rarity = &"raro"` (as outras usam "rara").

### Por encaixe (33 encaixes à venda)

| Encaixe | Peças | Mín ¥ | Máx ¥ | Média ¥ |
| --- | --- | --- | --- | --- |
| front_bumper (para-choque da frente) | 19 | 8.000 | 72.000 | 41.789 |
| rear_bumper (para-choque traseiro) | 13 | 6.000 | 72.000 | 34.615 |
| mural | 29 | 26.000 | 58.000 | 34.345 |
| andon | 17 | 9.000 | 56.000 | 29.647 |
| cargo_sign (placa do teto da carga) | 5 | 16.000 | 38.000 | 27.600 |
| exhaust_stacks (chaminés) | 4 | 20.000 | 30.000 | 27.500 |
| side_skirts (saias) | 8 | 20.000 | 34.000 | 27.125 |
| underglow (neon de chão) | 4 | 20.000 | 28.000 | 24.000 |
| int_seat (banco) | 1 | 22.000 | 22.000 | 22.000 |
| roof_box (2ª parte do teto) | 4 | 18.000 | 26.000 | 22.000 |
| front_lip | 5 | 14.000 | 26.000 | 20.800 |
| fenders (paralamas) | 5 | 16.000 | 26.000 | 20.600 |
| grille (grade) | 7 | 16.000 | 22.000 | 20.286 |
| int_hang (enfeite pendurado) | 1 | 20.000 | 20.000 | 20.000 |
| rocket (foguete) | 7 | 12.000 | 34.000 | 19.714 |
| hubcaps (calotas/rodas) | 10 | 9.000 | 32.000 | 19.300 |
| aux_lights (faróis auxiliares) | 5 | 15.000 | 22.000 | 18.000 |
| interior | 3 | 9.000 | 24.000 | 17.000 |
| visor (viseira) | 14 | 8.000 | 34.000 | 16.857 |
| rear_paint (pintura traseira) | 40 | 14.000 | 28.000 | 16.025 |
| roof_paint (pintura do teto) | 13 | 12.000 | 20.000 | 14.769 |
| ladder (escada) | 3 | 14.000 | 16.000 | 14.667 |
| mirror_stay (retrovisor) | 6 | 7.000 | 26.000 | 14.333 |
| int_shift (câmbio) | 1 | 14.000 | 14.000 | 14.000 |
| horn (buzina) | 3 | 12.000 | 18.000 | 14.000 |
| steps (degraus) | 5 | 4.000 | 18.000 | 11.800 |
| box_light_l / box_light_r / box_light_top | 4 cada | 6.000 | 11.000 | 9.000 |
| front_trim (frisos) | 3 | 6.000 | 12.000 | 8.667 |
| plate / plate_front (placas) | 4 cada | 3.000 | 12.000 | 8.250 |
| box_light_rear | 4 | 5.000 | 9.000 | 7.250 |

### Outros gastos

| Item | Preço hoje | Onde |
| --- | --- | --- |
| Cor de peça da oficina | 2.000 / 6.000 / 8.000 ¥ (comum / metálica / neon) | `game/data/deco_colors/*.tres` |
| Cor da luz (LED/neon) | 3.000 ¥ | `game/data/deco_lights/*.tres` |
| LED do retrovisor | 4.000 ¥ (1ª vez) | `assets/vehicles/dekotora/catalog.json` (`led_option.price`) |
| Pintura da carroceria, adesivos, buzina, voz, letreiro, modo das luzes | grátis | `game_state.gd:617-638, 696-705, 848-859, 1154-1177` |
| Peça nova no lugar da quebrada | preço cheio | `game_state.gd:1382-1391` |

## 5. Motor, turbo, escape e extras

| Item | Preço ¥ | Efeito | Arquivo |
| --- | --- | --- | --- |
| 6 cil. padrão / sem turbo / escape padrão | de fábrica | — | `game/data/engines/*.tres` |
| 6 cil. preparado `eng_i6_tuned` | 60.000 | 1.750 N·m | `eng_i6_tuned.tres` |
| V8 `eng_v8` | 150.000 | 2.200 N·m | `eng_v8.tres` |
| Turbo simples | 40.000 | +18% acima de 1.500 rpm | `turbo_single.tres` |
| Turbo duplo | 85.000 | +30% acima de 1.300 rpm | `turbo_twin.tres` |
| Escape direto | 18.000 | +3% torque, +10 Destaque | `exh_straight.tres` |
| Chaminés | 28.000 | +2% torque, +16 Destaque | `exh_stack.tres` |
| Cromado cortado | 22.000 | +2,5% torque, +12 Destaque | `exh_chrome_cut.tres` |
| Freio-motor | 25.000 | +35% de freio-motor | `game/data/upgrades/jake_brake.tres` |
| Pneus esportivos | 30.000 | +12% aderência | `upgrades/tires_sport.tres` |
| **Soma** | **458.000** | | |

## 6. Modelos (carrocerias)

| Modelo | Preço ¥ | Fama | Capacidade | Tipo | Arquivo |
| --- | --- | --- | --- | --- | --- |
| Baú médio, leve, longo, Canter, graneleira | grátis | 0 | 12 / 6 / 16 / 4 / 14 t | baú / baú / baú / baú / aberta | `game/data/bodies/*.tres` |
| Baú de alumínio `alubox` | 60.000 | 20 | 12 t | baú | `alubox.tres` |
| Lonado `tarp` | 90.000 | 60 | 13 t | aberta | `tarp.tres` |
| Caçamba `dump` | 120.000 | 60 | 15 t | aberta | `dump.tres` |
| Tanque `tanker` | 150.000 | 120 | 14 t | tanque | `tanker.tres` |
| Baú rosa `pinkbox` | 200.000 | 120 | 12 t | baú | `pinkbox.tres` |
| **Soma** | **620.000** | | | | |

A capacidade já funciona como um "multiplicador por nível do caminhão" indireto: carga mais pesada = contrato mais caro.

## 7. Reparo

| Item | Regra hoje | Onde |
| --- | --- | --- |
| Peça amassada | `preço × (1 − durab_atual / durab_máx) × 0,5` | `game_state.gd:18, 1303-1313` |
| Peça quebrada | `preço × 0,5` (metade do preço) | idem (`missing = 1`) |
| Mural riscado | `preço × 0,3 × risco` (cada batida lateral risca +10%) | `game_state.gd:19, 1309, 1500` |
| Motor | `30.000 × (1 − saúde/100)` | `game_state.gd:20, 1316-1318` |
| Direção | `20.000 × (1 − saúde/100)` | idem |
| Tempo de reparo | **nenhum** (na hora) | — |
| Reparo grátis | **não existe**; sem dinheiro, corre com a peça quebrada (ela não conta no Destaque) | `game_state.gd:1330-1340` |
| Consertar tudo | do mais barato ao mais caro, até onde o dinheiro dá | `game_state.gd:1356-1378` |
| Dano | `4 × |Δv| × massa_do_outro / 1000` pontos | `sim/damage_model.gd:11, 22` |

**Medição T-432** (60 duelos no Godot, bot difícil e normal no lugar do jogador, caminhão do perfil de demonstração,
`game/tools_dev/measure_economy_t432.gd`): as peças **das laterais** (saias, paralamas, luzes laterais do baú) quebraram
em **quase toda corrida** (o rival encosta de lado no duelo e a batida entre caminhões passa de 90 pontos de dano);
frente, teto, traseira e rodas quase não sofrem. A direção perde em média 22 de saúde por corrida; a carga, 16% do frete.
No simulador, o jogador casual de hoje gasta **~55.000 ¥ de reparo por corrida** para ~84.000 ¥ de ganho.

## 8. Dinheiro inicial, modo de teste e o que o save grava

| Item | Valor | Onde |
| --- | --- | --- |
| Dinheiro inicial | 50.000 ¥ | `game_state.gd:17, 60` |
| Peças iniciais | `fb_basic` (8.000 ¥) e `rb_basic` (6.000 ¥), instaladas | `game_state.gd:21, 79-83` |
| Fama inicial | 0 | `game_state.gd:61` |
| Modo de teste | dinheiro 99.999.999 e Fama 99.999 só na tela; o saldo real fica em `money_real` | `game_state.gd:343-375` |
| Perfil de demonstração | 900.000 ¥ e Fama 500 | `game_state.gd:591-603`; `ui/garage_debug.gd:30` |
| Limite aceito pelo servidor | `0 ≤ money < 100.000.000` | `net/profile_store.gd:64-68` |

Save `user://profile.json` (`game_state.gd:16, 309-322`, escrita atômica, `rev` sobe a cada gravação). Chaves que
importam para a economia:

| Chave | O que guarda |
| --- | --- |
| `money`, `fame` (e `money_real` no modo de teste) | saldo e Fama |
| `owned` | `id → {dur, broken, scratch}` de cada peça comprada |
| `installed` | encaixe → id da peça montada |
| `owned_mech`, `engine`, `turbo`, `exhaust`, `jake_brake`, `sport_tires` | mecânica comprada e montada |
| `owned_bodies`, `body`, `cab`, `builds`, `presets` | modelos comprados e montagens guardadas |
| `systems` | saúde do motor e da direção (0–100) |
| `part_style` | cor, luz, letreiro, modo das luzes pagos de cada peça |
| `contracts` | `{seed, list, done}` (quadro atual e os 10 últimos fretes) |
| `campaign` | `{stages: {id: {won, best_time, tries}}, rewarded, given, migrated, ids}` |
| `routes_done`, `rival_encounters`, `best_destaque` | recordes, encontros com rivais, maior Destaque |
| `retired_notice`, `legacy_notice` | reembolso de peças que saíram do jogo (aviso de uma vez) |
| `player_code`, `rev`, `version` | identidade e sincronização |

**Não existe no save hoje:** combustível, relógio de recarga, fila de reparo com hora, contador de fretes repetidos,
gemas ou qualquer moeda além do iene.

## 9. Servidor e saldo (princípio do P64)

| Situação | O que acontece hoje | Onde |
| --- | --- | --- |
| Corrida online | o servidor simula, calcula `pay` e soma no perfil dele | `net/room.gd:355-369`, `net/server_main.gd:289-311` |
| Compra/reparo online | o cliente pede a ação; o servidor roda o mesmo `GameState.apply_action` e pode recusar | `game_state.gd:1395-1478` |
| Jogou offline e conectou | se o `rev` do cliente é maior, **o servidor adota o perfil do cliente inteiro** (só confere se as chaves existem e se `0 ≤ money < 100 milhões`) | `net/profile_store.gd:52-68` |

Ou seja: online o servidor não confia no saldo do cliente, mas o caminho "offline → sincroniza" confia. Isso precisa
de um gancho na economia nova (ver `docs/ECONOMIA.md`, riscos).

## 10. O bug do pagamento (66.520 ¥ × 54.720 ¥)

| Valor do print | De onde vinha |
| --- | --- |
| Frete 48.000 | escrito à mão no resultado de demonstração (`--demo=result`, `game/scripts/ui/result_demo.gd`) |
| Bônus de posição 9.600 | escrito à mão: é **20%** (o bônus do 2º lugar), mas a demonstração era de 1º lugar (o certo: 50% = 24.000) |
| Perda de carga 2.880 | `48.000 × 6%`, certo |
| Fama 118 → 5.900 ¥ | a tela antiga (T-310) **não mostrava** a linha do bônus de Fama |
| Total 66.520 | escrito à mão (`"pay": 66520`), não saía de conta nenhuma |

- **A conta 48.000 + 9.600 − 2.880 = 54.720 também não era a certa**: faltava o bônus de Fama e o bônus de posição era
  o do 2º lugar. Pela regra do jogo, a vitória da demonstração vale **48.000 − 2.880 + 24.000 + 5.900 = 75.020 ¥**.
- Era **só a tela de demonstração**, não uma corrida de verdade: o saldo nunca recebeu 66.520. A T-328 já tinha passado a
  recalcular o dinheiro da demonstração e a mostrar a linha da Fama (`result_text.gd:20-40`).
- **T-432**: os três campos de dinheiro escritos à mão saíram (começam em 0 e são sempre calculados) e o teste novo
  `game/tests/test_pay_t432.gd` confere que (1) a demonstração dá 75.020 e as linhas somam o total; (2) numa vitória de
  verdade o saldo sobe exatamente o valor mostrado (com e sem combo, e o combo não soma duas vezes); (3) o prêmio da etapa
  entra à parte e só na 1ª vitória.
