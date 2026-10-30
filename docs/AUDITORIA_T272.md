# Auditoria T-272 — caminhões, cargas, rodas e acessórios (etapa 1, só leitura)

Data: 2026-10-29. Autor: especialista (Claude). Nada em `game/`, `blender/` ou `catalog.json` foi alterado.
Fonte do pedido: `docs/Referencias/Ajustes nos caminhão.docx` (Marco, criado 29/10 21:47, depois do APK da T-270;
fica fora do Git) + resumo das 17 seções passado pelo coordenador. A T-271 (garagem) estava em andamento durante esta
auditoria: os arquivos `game/scripts/ui/garage_*.gd` e `pt-BR.json` foram só lidos.

Legenda de tamanho: **P** = pequena (meia sessão), **M** = uma sessão do especialista, **G** = duas sessões,
**GG** = três ou mais. "Sessão" = uma tarefa do porte da T-263.

---

## 1. O documento do Marco: imagem → problema

O .docx tem 13 imagens (`word/media/image1..13.png`, na ordem do texto). Todas foram abertas e lidas.

| # | Imagem | O que mostra | Observação do Marco ligada a ela | Causa no projeto |
| --- | --- | --- | --- | --- |
| 1 | image1.png | Garagem, Baú leve + cabine Plana larga, visão 3/4 | "Caminhão padrão não tem que ter esta pintura sol e tal, tem que ser limpo… verificar todas" | Mural de fábrica (`murals/mural_side.png`, material `mural` do baú), fileiras de luzinhas, andon vermelho 銀河丸 no topo, neon ciano embaixo, placa verde: tudo vem no `.glb` (`blender/scripts/truck3d/deco.py`, `body.py`) ou do jogo (placas) |
| 2 | image2.png | Frente da mesma cabine | "Estas luzinhas também tem que remover… fazer faixas de luz para comprar" e "A placa também tem que vir sem… placas com LED e luz" | Fileira âmbar/amarela abaixo do para-brisa (`cab_brow`, `mk_cab_*`), luzinhas rosa em cima do andon (`andon_f_lamp_*`), placa verde 68-07 (`LicensePlates`/`TruckPlateSpots`) |
| 3 | image3.png | Lateral, retângulo vermelho embaixo | "Esta luz de neon tem que remover e quando tiver a opção de colocar… não ficar sobre pneu" (logo depois: remover para-choque cromado em degraus e asa dourada) | Neon de fábrica `underglow_*` (material `lamp_cyan`, tubo de 10 m em x = ±0,98, z = 0,36) passa por fora dos pneus; a peça comprável `underglow_neon_dx` (clássica, 4,8 m em ponto fixo) tem o mesmo problema |
| 4 | image4.png | Extensão do para-choque: "Lábio do para-choque" (Clássica) instalada | "Mais modelos na Extensão do para-choque, que façam sentido e combinem" | Só existe 1 peça (`bumper_extension_lip`, ponto fixo `MOUNT_FRONT_BUMPER` do caminhão base) |
| 5 | image5.png | Grade frontal em prévia: "Colmeia dourada com moldura de LED" na Plana larga | "Grade precisa encaixar em cada caminhão e combinar com a estética de cada um… este não combina"; frisos frontais redesenhar e **grade × frisos exclusivos**; ornamento frontal remover | Grades da T-234 servem em todas as cabines (esticam na caixa da grade), sem regra de estilo por cabine; frisos (`front_trim_set`) são clássicos e não sabem da grade |
| 6 | image6.png | Faróis auxiliares em prévia: 2 faróis redondos grandes pendurados na frente do para-choque | "Faróis auxiliares têm que encaixar com o para-choque frontal e ter outros modelos"; retrovisores excelentes, querer opção LED | `aux_round_lamps_pair` é clássica: ponto fixo do caminhão base, não acompanha o para-choque instalado nem a cabine |
| 7 | image7.png | Deque frontal "Capa de teto com 3 luzes" na Plana larga, quadro vermelho | "Deque frontal para este modelo deveria ser diferente… está ficando muito espaço atrás… a não ser aumentar os itens para caber" | O deque escala só pela LARGURA da cabine (0,85–1,15); nas cabines HAYATE planas o teto é mais fundo e sobra um vão entre o deque e a frente do baú |
| 8 | image8.png | Lateral de trás do baú: para-lama em arco magenta na roda traseira + para-barros com traços verdes | "Para-lamas: refazer, mais modelos e alguns com LED; cada carga tem rodas em lugar diferente, encaixe perfeito"; degraus com LED; frisos laterais, caixa lateral, ornamento lateral, mural raios remover | `fender_extension` é clássica (1 arco no ponto fixo `MOUNT_FENDER`); não sabe quantos eixos nem onde estão |
| 9 | image9.png | "Contorno do baú – direita"; setas vermelhas nas fileiras de luzinhas de cima e de baixo do baú | "Remover de todos os caminhões; só aparecer LED de lado se for em Contorno do baú; LEDs maiores e modelos diferentes" | Fileiras de fábrica `mk_top_*`/`mk_low_*` (`deco.py`), em todos os baús antigos, Canter e baú rosa; contorno da oficina (`boxlight_dash_*`) tem 1 modelo e LED pequeno |
| 10 | image10.png | Traseira: para-choque com lanternas pendurado embaixo do baú, vão escuro entre os dois | "Para-choque traseiro, o padrão e os comprados, tem que estar junto do caminhão e não flutuando"; lanternas traseiras, para-barros e ornamento traseiro remover; placa traseira alterável e sem placa no padrão; LED atrás opcional | Encaixe `rear_bumper` = caixa de 0,12 a 0,935 m de altura; o piso do baú fica ~1,2 m e o chassi não chega até a peça: não há suporte entre a peça e o chassi |
| 11 | image11.png | Graneleira (lona preta) com a pintura sol/montanha nas tampas laterais; aba Mural aberta | "Pintura para…" + texto da caçamba/graneleira: "onde tem a imagem do sol e montanha poder colocar alguma imagem ou só pintar de alguma cor" | Tampas da graneleira usam o mesmo material `mural` (textura de fábrica); as pinturas da oficina (T-232/T-258/T-266) são "só baú fechado" |
| 12 | image12.png | Caçamba aberta; "Contorno do baú – esquerda" diz "Só para baú fechado: a peça fica guardada" | "Caçamba: opção tapada ou aberta, pintar lado e trás, LED dos lados e atrás; o mesmo para a graneleira" | Caçamba (`dump`) não tem encaixe de pintura nem de contorno; não existe tampa/lona |
| 13 | image13.png | Lona verde com prévia de Wallpaper no Mural | "…o mesmo para verde, a lona dos dois não altera nada" | Ver pergunta P16: leitura provável = a COBERTURA de lona da graneleira e da Lona verde fica como está; as tampas/laterais ganham cor/imagem/LED |

Observações do texto sem imagem própria: escapamentos (manter, LED maior), escada (topo maior, passar um pouco
da cabine), contorno do baú-teto (mais evidente, LED maior, modelos), "Ornamento do baú" (remover ou pôr placas no
lugar), rodas "bugadas e distorcidas" girando, categoria de placas. **O documento termina com a palavra "Controno"
solta** (frase incompleta: perguntar se faltou algo, P20).

---

## 2. Inventário de caminhões, cabines, cargas, eixos e rodas

### 2.1 Modelos (carroceria = `BodyDef`, `game/data/bodies/*.tres`)

| id | nome | carga (`cargo_kind`) | eixos traseiros | cabine | preço / Fama | montagem |
| --- | --- | --- | --- | --- | --- | --- |
| `leve` | Baú leve 5,4 m | box (6 t) | 1 (rodado duplo) | trocável (6) | grátis | `.glb` único com chata/jac/curta/americana; kit com HAYATE |
| `base` | Baú médio 8,2 m | box (12 t) | 2 | trocável (6) | grátis | idem |
| `longo` | Baú longo 9,8 m | box (16 t) | 3 | trocável (6) | grátis | idem |
| `graneleira` | Graneleira 8,2 m (aberta com lona preta, tampas com mural) | open (14 t) | 2 | trocável (6) | grátis | idem |
| `canter` | Canter (baú 5 m) | box (4 t) | 1 | fixa `canter` (cabine curta própria) | grátis | `.glb` único; fora do sorteio dos bots |
| `alubox` | Baú de alumínio | box (12 t) | 2 | fábrica `flat_wide`, trocável | 60.000 / 20 | kit (`truck/kit/body_alubox.glb`) |
| `tarp` | Lona verde | open (13 t) | 2 | fábrica `flat_quad` | 90.000 / 60 | kit |
| `pinkbox` | Baú rosa da gueixa (mural próprio + neon) | box (12 t) | 2 | fábrica `flat_wide` | 200.000 / 120 | kit |
| `tanker` | Tanque cromado | tank (14 t) | 2 | fábrica `flat_wide` | 150.000 / 120 | kit |
| `dump` | Caçamba basculante inox | open (15 t) | 2 | fábrica `flat_quad` | 120.000 / 60 | kit |
| `carreta` | Carreta (guardada, sem `.tres`) | — | 5 | fixa | — | `.glb` existe, fora do jogo |

- **Cabines** (`CabCatalog.IDS`): `chata` (cara chata, dormitório), `jac` (japonesa alta), `curta` (curta japonesa),
  `americana` (bico longo), `flat_wide` (HAYATE plana larga), `flat_quad` (HAYATE plana de 4 faróis). Canter tem a dele.
- **Combinações**: 4 baús antigos × 4 cabines antigas = 16 `.glb` únicos; 4 baús antigos × 2 HAYATE + 5 homenagem ×
  6 cabines = 38 montadas pelo `TruckKit`; + Canter + carreta = **56 arquivos de encaixe** em `truck/sockets/`.
- **Rodas e eixos**: eixo da frente único em todos. Traseiros com **rodado duplo** (2 pneus por lado e eixo; nós
  `wheel_r_<lado>_<eixo>_<0|1>` nos antigos e `_0.72/_1.06` nos de homenagem): leve 1 eixo, médio/graneleira/
  homenagem 2 (nominal 1,5 e 3,0 m da traseira), longo 3 (1,5/3,0/4,5), Canter 1 (1,77). Raio 0,52 m; Canter 0,44;
  frente JAC ≈ 0,55 e americana ≈ 0,53 (medido pela malha). Calotas montam em cada roda **de fora**
  (`TruckWheels.outer_wheels`). Zonas protegidas de cada roda já estão medidas nos encaixes (`protected.wheel_*`,
  cilindro desde a T-265): é a base para os para-lamas por eixo.
- **De fábrica, no `.glb`/kit** (o que precisa sair para o "caminhão limpo"; ver etapa 2):

| Elemento | Onde é feito | Em quais caminhões |
| --- | --- | --- |
| Mural sol/montanha/ondas | material `mural` (`deco.py` placas; textura trocada no jogo por `mural_side.png`, `TruckNode._apply_mural`) | baús antigos, graneleira (tampas), Canter; baú rosa usa o mural próprio (gueixa) |
| Fileiras de luzinhas da lateral do baú | `deco.py` `mk_top_*`, `mk_low_*` (âmbar/amarelo) | baús antigos, Canter, baú rosa |
| "Sobrancelha" de luzinhas abaixo do para-brisa | `deco.cab_brow` `mk_cab_*`; kits de cabine (`build_t240_kits.py`) | **todas** as cabines |
| Andon (painel vermelho com kanji, frente 銀河丸 e trás 街道爆走) + 10 luzinhas rosa | `deco._andon` (`andon_panel`, cromo, `lamp_amber`, `lamp_pink`) | baús antigos, graneleira (variante), Canter, baú rosa |
| Moldura de luzes da porta de trás | `deco.py` `mk_rear_*` | já tirada no jogo pela T-239 (`RearDoorLamps`) |
| Luzinhas na grade lateral das abertas | `t218_bodies.guard_lamps` `mk_guard_*` | caçamba/lona/tanque (deco "brow") |
| Neon ciano embaixo | `body.py`/`graneleira.py`/`canter.py`/`t218_bodies.py` `underglow_*` (`lamp_cyan`) | **todos** |
| Para-barros de borracha | `mudflap_*` (`rubber`) | todos (simples, sem desenho) |
| Para-lamas de fábrica (arcos dos eixos de trás) | `chassis.py` `fender_arch_*` | todos |
| Placas verdes frente/trás | jogo: `TruckNode._place_plates` (`LicensePlates`, `TruckPlateSpots`) | todos os caminhões (jogador, bots, rivais) |

  Luzes **funcionais** (ficam): faróis (`lamp_white` na frente), lanterna âmbar da quina da cabine (seta da frente),
  lanternas do para-choque traseiro de fábrica ou `StockRearLamps` (seta/freio/ré), luz de freio de todas as peças
  (T-239). Atenção: as luzinhas usam os MESMOS materiais (`lamp_amber`, `lamp_yellow`, `lamp_red`) das funcionais e
  estão juntas na mesma malha (uma malha por material): tirar exige cortar triângulos por região, como a
  `RearDoorLamps` da T-239 já faz (zonas `headlight_*`, `blinker_*`, `rear_lamp_*` já medidas nos encaixes).

### 2.2 Como uma peça é posicionada hoje (sockets, fits)

- **Clássicas** (48 entradas, `compatibility: ["dekotora_truck_base"]`): montam num ponto fixo `MOUNT_*` do `.glb`
  medido para o caminhão base (baú médio + cara chata). Em outras cabines/cargas ficam soltas ou afundadas (é a causa
  das imagens 4, 6 e 8). `GameState.part_fits_truck` sempre diz "cabe".
- **Oficina** (139 entradas): encaixe medido por raios em cada um dos 56 caminhões (`truck/sockets/<modelo>.json`,
  gerado por `blender/scripts/build_sockets.py`; **reescreve os 56 JSON de uma vez**). Fits: `uniform`/`seat`
  (deque, viseira, para-choque traseiro), `bumper` + `wrap` (para-choque da frente, `FrameFit`/`BumperWrap`), `stay`
  (retrovisor, `StayFit`), `ladder` (`SideLadder`), `skirt` (`SkirtFit`), `stretch`/`strips` (foguete, contorno;
  `StripFit`), `paint` (murais, traseira, teto, interior; `PaintFit`), `grille`/`stack`/`horn`/`wheel` (`Lot5Fit`).
  Peça com `socket` só monta se o caminhão tem aquele encaixe (ex.: contorno e pinturas só em baú fechado).
- Compra/instalação: `GameState.buy/install/uninstall/sell`; servidor repete pela ação (`apply_action`).
  **Hoje NÃO há bloqueio de compra/instalação de peça incompatível**: `can_buy` não olha encaixe e `install` também
  não (a garagem T-271 desabilita só o botão INSTALAR e mostra "NÃO CABE"; "SÓ COMPRAR" e "COMPRAR E INSTALAR"
  continuam ativos; o servidor aceita `install` de peça que não cabe — ela fica "guardada", sem aparecer nem contar).
- Carregamento: `TruckNode.instantiate_model(body, cab)` → `TruckSockets.add_nodes` → `apply_loadout(defs, styles)` →
  `AccessoryCatalog.attach` (escolhe o fit). Bots/rivais usam o mesmo caminho com o descritor de rede.
- Rede: o descritor manda `parts` (id, dano, `style`), `body`, `cab`, `paint`, `horn`; o servidor monta a simulação
  pelo `TruckConfig.apply` (massa e proteção de cada peça mudam a física). Protocolo atual **23**.

---

## 3. Inventário de acessórios por encaixe

192 peças (`game/data/parts/*.tres`) sobre 187 entradas do `catalog.json` (`roof_light_bracket` não tem peça).
Colunas: **bots** = sorteada por `TruckConfig.bot_part_ids` (`truck_config.gd`); **rivais** = `data/rivals/*.tres`;
**demo/debug** = perfil de demonstração (`GameState.apply_demo_profile`), `race_demo.gd` (`--decorated`),
`garage_debug.gd`, `result_screen.gd`, `chrome_compare.gd`; **testes** = arquivos `game/tests/test_*.gd` que citam o id
(fora isso, `test_accessories`, `test_part_fit`, `test_garage_t271` e o `report_part_fit.gd` percorrem o catálogo
inteiro). Todas as peças têm nome em `pt-BR.json` (`part.<id>`) e miniatura em `assets/ui/thumbs/parts/` (T-271).
`tools_dev/gen_data.gd` (gerador antigo dos `.tres` clássicos) cita todas as clássicas. "Proposta" é só proposta.

**Para-choque frontal** (`front_bumper`, 20)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `fb_basic` | Para-choque simples | MOUNT_* fixo (clássica) | 8000 | sim | — | game_state, chrome_compare | campaign_flow, client_sync, game_state, garage_preview, net_room, profile_store, rival_refusal | manter |
| `fb_box_amber` | Caixa alta âmbar | front_bumper / bumper | 42000 | sim | rival_urban | — | lights_t239, parts_t233 | manter |
| `fb_box_steps` | Caixa alta com degraus | front_bumper / bumper | 46000 | — | — | — | parts_t233 | manter |
| `fb_chrome_steps` | Para-choque cromado em degraus | MOUNT_* fixo (clássica) | 45000 | — | — | — | — | REMOVER (pedido) |
| `fb_deck_checker` | Deque de chapa xadrez | front_bumper / bumper | 58000 | — | — | — | parts_t233 | manter |
| `fb_deck_neon` | Deque xadrez com neon largo | front_bumper / bumper | 64000 | — | — | — | lights_t239, parts_t233, parts_t264 | manter |
| `fb_fan_amber` | Leque com caixas âmbar | front_bumper / bumper | 29000 | sim | — | — | lights_t239, parts_t233 | manter |
| `fb_fan_chrome` | Leque cromado | front_bumper / bumper | 38000 | — | — | — | parts_t233 | manter |
| `fb_fan_gold` | Leque de caixas douradas | front_bumper / bumper | 36000 | — | — | — | lights_t239, parts_t233 | manter |
| `fb_fan_plate` | Leque baixo com placa | front_bumper / bumper | 26000 | sim | — | — | parts_t233 | manter |
| `fb_fan_red` | Leque de luz vermelha | front_bumper / bumper | 27000 | sim | — | — | parts_t233 | manter |
| `fb_fan_stripe` | Leque de faixas rosa | front_bumper / bumper | 29000 | sim | rival_coast | — | parts_t233 | manter |
| `fb_gold_wing` | Para-choque asa dourada | MOUNT_* fixo (clássica) | 90000 | — | — | game_state, race_demo, garage_debug, result_screen | collision_damage, game_state, garage_preview, garage_t271, profile_store, rival_refusal, truck_feel_t219 | REMOVER (pedido) |
| `fb_smooth_chrome` | Cromado liso | front_bumper / bumper | 36000 | sim | rival_mountain | — | parts_t233 | manter |
| `fb_wrap_chrome` | Cromado envolvente | front_bumper / bumper | 52000 | — | — | — | parts_t264 | manter |
| `fb_wrap_deck4` | Deque xadrez de 4 painéis | front_bumper / bumper | 68000 | sim | — | — | parts_t264 | manter |
| `fb_wrap_deck_wide` | Deque xadrez de painéis largos | front_bumper / bumper | 72000 | — | boss_kanto | — | parts_t264 | manter |
| `fb_wrap_lamps` | Caixa alta de painéis de luz | front_bumper / bumper | 48000 | sim | — | — | parts_t264 | manter |
| `fb_wrap_tower` | Torre da placa com faixas | front_bumper / bumper | 54000 | — | — | — | parts_t264 | manter |
| `kw_bumper` | Para-choque americano | MOUNT_* fixo (clássica) | 38000 | — | — | — | parts_thirdparty | manter |

**Extensão do para-choque** (`front_lip`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `bumper_extension_lip` | Lábio do para-choque | MOUNT_* fixo (clássica) | 14000 | — | — | — | — | MANTER + modelos novos |

**Grade frontal** (`grille`, 5)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `grille_bars_led` | Barras cromadas com LED | grille / grille | 16000 | sim | — | — | parts_t234 | AJUSTAR (por família) |
| `grille_frame_chrome` | Grade com moldura | MOUNT_* fixo (clássica) | 12000 | — | — | game_state, race_demo, chrome_compare, garage_debug | — | AJUSTAR (por família de cabine) |
| `grille_honey_sun` | Colmeia dourada com moldura de LED | grille / grille | 22000 | sim | — | — | parts_t234 | AJUSTAR (por família; img5) |
| `grille_slats_neon` | Lâminas douradas com neon | grille / grille | 19000 | sim | — | — | parts_t234 | AJUSTAR (por família) |
| `kw_grille` | Grade cromada americana | MOUNT_* fixo (clássica) | 20000 | — | — | — | parts_thirdparty | AJUSTAR (só americana?) |

**Frisos frontais** (`front_trim`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `front_trim_set` | Frisos frontais | MOUNT_* fixo (clássica) | 6000 | — | — | — | — | REFAZER (novo desenho + exclusivo c/ grade) |

**Ornamento frontal** (`front_ornament`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `front_crest_ornament` | Ornamento sol e asas | MOUNT_* fixo (clássica) | 20000 | — | — | game_state, race_demo, garage_debug | — | REMOVER (pedido) |

**Faróis auxiliares** (`aux_lights`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `aux_round_lamps_pair` | Par de faróis auxiliares | MOUNT_* fixo (clássica) | 15000 | — | — | game_state, race_demo, chrome_compare, garage_debug | — | REFAZER encaixe + modelos novos |

**Retrovisor** (`mirror_stay`, 6)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `mirror_stay_box` | Moldura grossa | mirror_stay_r / stay | 14000 | — | rival_urban | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |
| `mirror_stay_chain` | Treliça vazada | mirror_stay_r / stay | 16000 | — | — | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |
| `mirror_stay_frame` | Moldura retangular | mirror_stay_r / stay | 11000 | sim | rival_mountain | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |
| `mirror_stay_grand` | Moldura gigante | mirror_stay_r / stay | 26000 | — | boss_kanto | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |
| `mirror_stay_l` | Haste em L | mirror_stay_r / stay | 7000 | sim | — | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |
| `mirror_stay_truss` | Haste treliçada | mirror_stay_r / stay | 12000 | sim | — | — | mirror_ladder_t263, parts_t233 | MANTER + opção LED |

**Interior da cabine** (`interior`, 3)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `interior_chandelier` | Lustre de cristal âmbar | interior / paint | 18000 | — | — | — | parts_t234 | manter |
| `interior_curtain` | Cortina franzida vermelha | interior / paint | 9000 | — | — | — | parts_t234 | manter |
| `interior_tufted` | Estofado capitonê com neon | interior / paint | 24000 | — | — | — | parts_t234 | manter |

**Viseira** (`visor`, 17)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `kw_visor` | Para-sol cromado com lanternas | MOUNT_* fixo (clássica) | 24000 | — | — | — | parts_thirdparty | manter |
| `visor_basic` | Quebra-sol simples | MOUNT_* fixo (clássica) | 5000 | — | — | — | collision_damage, game_state, part_fit, profile_store | manter |
| `visor_chrome_louver` | Viseira cromada de lâminas | visor / uniform | 34000 | — | — | — | — | manter |
| `visor_chrome_v` | Viseira cromada em V | visor / uniform | 22000 | — | — | — | — | manter |
| `visor_dash_long` | Viseira neon tracejada | visor / uniform | 10000 | — | — | — | — | manter |
| `visor_dash_short` | Viseira neon pontilhada | visor / uniform | 9000 | — | — | — | — | manter |
| `visor_gold_lights` | Quebra-sol com luzes | MOUNT_* fixo (clássica) | 30000 | — | — | game_state, race_demo, garage_debug | rival_refusal | manter |
| `visor_lamp_row` | Viseira com 8 lanternas | visor / uniform | 12000 | — | — | — | light_patterns | manter |
| `visor_morse` | Viseira traço-ponto | visor / uniform | 11000 | — | — | — | — | manter |
| `visor_neon_frame` | Moldura neon da cabine | visor / uniform | 28000 | — | — | — | — | manter |
| `visor_single_line` | Viseira de 1 linha | visor / uniform | 8000 | — | — | — | — | manter |
| `visor_split_bars` | Viseira de 2 barras | visor / uniform | 14000 | — | — | — | — | manter |
| `visor_twin_line` | Viseira de 2 linhas | visor / uniform | 11000 | — | — | — | — | manter |
| `visor_v_band` | Viseira em V larga | visor / uniform | 17000 | — | — | — | — | manter |
| `visor_v_chevron` | Viseira de 3 chevrons | visor / uniform | 24000 | — | — | — | — | manter |
| `visor_v_split` | Viseira em V partida | visor / uniform | 18000 | — | — | — | — | manter |
| `visor_v_step` | Viseira em V com degraus | visor / uniform | 18000 | — | — | — | — | manter |

**Deque frontal** (`andon`, 20)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `andon_big_panel` | Andon painel grande | MOUNT_* fixo (clássica) | 42000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `andon_ichiban_dx` | Andon de cabine 一番星 deluxe | MOUNT_* fixo (clássica) | 48000 | — | — | — | parts_deluxe | já retirada (T-215) |
| `andon_kanji` | Andon 一番星 | MOUNT_* fixo (clássica) | 15000 | — | — | — | deck_stack | já retirada (T-215) |
| `deck_art_band` | Deque com faixa e pinturas | andon / uniform | 36000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_cap_trio` | Capa de teto com 3 luzes | andon / uniform | 9000 | — | rival_urban | — | deck_stack | MANTER (vão nas HAYATE) |
| `deck_cyan_frame` | Deque com moldura neon | andon / uniform | 42000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_eyebrow` | Deque com sobrancelhas neon | andon / uniform | 38000 | — | — | — | deck_stack | MANTER (vão nas HAYATE) |
| `deck_kanji_rail` | Deque com letreiro e grade | andon / uniform | 18000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_lace` | Deque com renda | andon / uniform | 34000 | — | — | — | deck_stack, part_fit | MANTER (vão nas HAYATE) |
| `deck_led_box` | Deque LED com letreiro | andon / uniform | 26000 | — | boss_kanto | game_state, race_demo, garage_debug | deck_stack, light_patterns, part_fit, rival_refusal | MANTER (vão nas HAYATE) |
| `deck_led_columns` | Deque LED com colunas | andon / uniform | 32000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_led_cyan` | Deque LED com tela ciano | andon / uniform | 25000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_led_panel` | Deque LED com painel liso | andon / uniform | 24000 | — | — | — | deck_stack | MANTER (vão nas HAYATE) |
| `deck_painted_wings` | Deque com asas pintadas | andon / uniform | 56000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_pillars` | Deque de colunas neon | andon / uniform | 38000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_pods_five` | Bateria de 5 canhões | andon / uniform | 32000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_pods_long` | Par de canhões longos | andon / uniform | 22000 | — | — | — | deck_stack | MANTER (vão nas HAYATE) |
| `deck_pods_round` | Par de canhões de luz redondos | andon / uniform | 16000 | — | — | — | deck_stack | MANTER (vão nas HAYATE) |
| `deck_pods_square` | Par de canhões de luz quadrados | andon / uniform | 16000 | — | — | — | — | MANTER (vão nas HAYATE) |
| `deck_triple_sign` | Deque de 3 letreiros | andon / uniform | 40000 | — | — | — | — | MANTER (vão nas HAYATE) |

**Foguete** (`rocket`, 7)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rocket_flat_neon` | Calha neon | rocket_r / stretch | 19000 | — | — | — | parts_t231 | manter |
| `rocket_frame` | Moldura de teto | rocket_r / stretch | 34000 | — | boss_kanto | — | parts_t231 | manter |
| `rocket_led` | Foguete com LED | rocket_r / stretch | 20000 | sim | — | — | parts_t231 | manter |
| `rocket_neon_dash` | Foguete neon tracejado | rocket_r / stretch | 22000 | sim | rival_coast | — | parts_t231 | manter |
| `rocket_round` | Foguete redondo | rocket_r / stretch | 12000 | sim | — | — | cab_gap_t251, parts_t231 | manter |
| `rocket_square` | Foguete quadrado | rocket_r / stretch | 13000 | — | — | — | parts_t231 | manter |
| `rocket_twin` | Foguete duplo | rocket_r / stretch | 18000 | — | — | — | parts_t231 | manter |

**Contorno do baú – teto** (`box_light_top`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `boxlight_dash_top` | Contorno de luz – teto | box_light_top / strips | 6000 | — | boss_kanto | — | parts_t231 | AJUSTAR (LED maior) + modelos |

**Pintura do teto** (`roof_paint`, 10)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `roofpaint_01` | Teto: 一番星 (estrela nº 1) | roof_paint / paint | 12000 | sim | — | — | — | manter |
| `roofpaint_02` | Teto: 男花道 (caminho de honra) | roof_paint / paint | 13000 | — | — | — | — | manter |
| `roofpaint_03` | Teto: 爆走 (corrida louca) | roof_paint / paint | 14000 | sim | — | — | paint_t232 | manter |
| `roofpaint_04` | Teto: 御意見無用 (dispenso opinião) | roof_paint / paint | 15000 | — | — | — | — | manter |
| `roofpaint_05` | Teto: 唯我独尊 (único no mundo) | roof_paint / paint | 16000 | — | boss_kanto | — | — | manter |
| `roofpaint_06` | Teto: 義理人情 (dever e coração) | roof_paint / paint | 17000 | sim | — | — | — | manter |
| `roofpaint_07` | Teto: 浪漫街道 (estrada romântica) | roof_paint / paint | 18000 | — | rival_coast | — | — | manter |
| `roofpaint_08` | Teto: 天下御免 (licença do mundo) | roof_paint / paint | 19000 | — | — | — | — | manter |
| `roofpaint_09` | Teto: 夜明けまで (até o amanhecer) | roof_paint / paint | 20000 | sim | — | — | — | manter |
| `wallroof_praia_raposa` | Teto (wallpaper): Raposa na praia | roof_paint / paint | 12000 | — | — | — | paint_t266 | manter |

**Buzina** (`horn`, 3)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `horn_ship` | Buzina de navio com aro âmbar | horn_r / horn | 18000 | — | — | — | parts_t234 | manter |
| `horn_triple` | Corneta tripla cromada | horn_r / horn | 12000 | — | — | — | parts_t234 | manter |
| `horn_twin_long` | Par de cornetas douradas | horn_r / horn | 12000 | — | — | — | parts_t234 | manter |

**Luzes de teto** (`roof_lights`, 4)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `marker_crown_dx` | Coroa de lanternas de ônibus | MOUNT_* fixo (clássica) | 32000 | — | — | — | parts_deluxe | já retirada (T-215) |
| `roof_lights_crown` | Coroa de faróis de teto | MOUNT_* fixo (clássica) | 35000 | — | — | — | deck_stack | já retirada (T-215) |
| `roof_lights_row` | Fileira de luzes de teto | MOUNT_* fixo (clássica) | 12000 | — | — | — | — | já retirada (T-215) |
| `roof_marker_small_lamps` | Lanternas pequenas de teto | MOUNT_* fixo (clássica) | 8000 | — | — | — | — | já retirada (T-215) |

**Moldura de teto** (`roof_frame`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `roof_light_frame_halo` | Moldura neon de teto | MOUNT_* fixo (clássica) | 22000 | — | — | — | — | já retirada (T-215) |

**Antenas** (`roof_ornament`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `antenna_decor_mount` | Antenas decorativas | MOUNT_* fixo (clássica) | 5000 | — | — | — | — | já retirada (T-215) |

**Aerofólio** (`roof_wing`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `fumi_wing` | Aerofólio de teto | MOUNT_* fixo (clássica) | 18000 | — | — | — | deck_stack, parts_thirdparty | já retirada (T-215) |

**Ornamento do baú** (`body_ornament`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `roof_torii_ornament` | Torii com lanterna | MOUNT_* fixo (clássica) | 30000 | — | — | game_state, race_demo, garage_debug | — | REMOVER (pedido: Ornamento do baú) |

**Escapamentos altos** (`exhaust_stacks`, 4)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `kw_exhaust_stacks` | Escapamentos altos cromados | MOUNT_* fixo (clássica) | 26000 | — | — | — | parts_thirdparty | MANTER (sem LED) |
| `stack_j_amber` | Chaminé em J com fendas âmbar | exhaust_stacks_r / stack | 30000 | — | — | — | parts_t234 | AJUSTAR (LED maior) |
| `stack_neon_twin` | Chaminé dupla com ponta neon | exhaust_stacks_r / stack | 30000 | — | — | — | parts_t234 | AJUSTAR (LED maior) |
| `stack_side_triple` | Saída lateral tripla acesa | exhaust_stacks_r / stack | 20000 | — | — | — | parts_t234 | AJUSTAR (LED maior) |

**Escada** (`ladder`, 3)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `ladder_chrome` | Escada cromada | ladder_r / ladder | 16000 | — | — | — | ladder_cargo_t267, mirror_ladder_t263, parts_t233 | AJUSTAR (topo maior) |
| `ladder_green` | Escada de luzes verdes | ladder_r / ladder | 14000 | — | — | — | ladder_cargo_t267, mirror_ladder_t263, parts_t233 | AJUSTAR (topo maior) |
| `ladder_neon` | Escada de neon | ladder_r / ladder | 14000 | — | boss_kanto | — | ladder_cargo_t267, mirror_ladder_t263, parts_t233 | AJUSTAR (topo maior) |

**Saias laterais** (`side_skirts`, 11)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `side_bumper_dx` | Estrutura lateral cromada | MOUNT_* fixo (clássica) | 46000 | — | — | — | parts_deluxe | manter |
| `skirt_chrome` | Saia cromada | MOUNT_* fixo (clássica) | 40000 | — | — | — | collision_damage, data, profile_store | manter |
| `skirt_chrome_rails` | Trilhos cromados | side_skirts_r / skirt | 28000 | sim | rival_mountain | — | parts_t233, parts_t265 | manter |
| `skirt_light_bar` | Saia com barra de luz | MOUNT_* fixo (clássica) | 38000 | — | — | game_state, race_demo, garage_debug | light_patterns, rival_refusal | manter |
| `skirt_neon_arch` | Neon com arco da roda | side_skirts_r / skirt | 30000 | — | — | — | parts_t233, parts_t265 | manter |
| `skirt_neon_arrows` | Setas duplas | side_skirts_r / skirt | 34000 | — | boss_kanto | — | parts_t233, parts_t265 | manter |
| `skirt_neon_dash` | Neon tracejado duplo | side_skirts_r / skirt | 24000 | sim | — | — | parts_t233, parts_t265 | manter |
| `skirt_neon_diamond` | Corrente de losangos | side_skirts_r / skirt | 24000 | — | — | — | parts_t233, parts_t265 | manter |
| `skirt_neon_gems` | Pedras de luz | side_skirts_r / skirt | 32000 | — | — | — | parts_t233, parts_t265 | manter |
| `skirt_neon_green` | Traços verdes e ciano | side_skirts_r / skirt | 25000 | sim | — | — | parts_t233, parts_t265 | manter |
| `skirt_neon_twin` | Neon de 2 linhas | side_skirts_r / skirt | 20000 | sim | rival_coast | — | parts_t233, parts_t265 | manter |

**Neon de chão** (`underglow`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `underglow_neon_dx` | Neon de chão (underglow) | MOUNT_* fixo (clássica) | 24000 | — | — | — | parts_deluxe | AJUSTAR (não passar nos pneus) |

**Para-lamas** (`fenders`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `fender_extension` | Extensão de para-lama | MOUNT_* fixo (clássica) | 16000 | — | — | game_state, garage_debug | — | REFAZER (por eixo/roda) |

**Degraus** (`steps`, 3)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `kw_steps` | Degraus cromados | MOUNT_* fixo (clássica) | 14000 | — | — | — | parts_thirdparty | MANTER (+ modelos c/ LED) |
| `step_lit_dx` | Estribo cromado iluminado | MOUNT_* fixo (clássica) | 16000 | — | — | — | parts_deluxe | MANTER (+ modelos c/ LED) |
| `step_metal` | Degrau metálico | MOUNT_* fixo (clássica) | 4000 | — | — | — | — | MANTER (+ modelos c/ LED) |

**Frisos laterais** (`side_trim`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `side_trim_set` | Frisos laterais | MOUNT_* fixo (clássica) | 7000 | — | — | — | — | REMOVER (pedido) |

**Caixa lateral** (`side_box`, 3)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `jac_toolbox` | Caixa de ferramentas | MOUNT_* fixo (clássica) | 8000 | — | — | — | parts_thirdparty | REMOVER? (Caixa lateral, P2) |
| `kw_fuel_tank` | Tanque cromado americano | MOUNT_* fixo (clássica) | 22000 | — | — | — | parts_thirdparty | REMOVER? (Caixa lateral, P2) |
| `side_box_decor` | Caixa lateral decorativa | MOUNT_* fixo (clássica) | 14000 | — | — | — | — | REMOVER (pedido: Caixa lateral) |

**Ornamento lateral** (`side_ornament`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `side_ornament_wave` | Ornamento de ondas | MOUNT_* fixo (clássica) | 15000 | — | — | game_state, garage_debug | — | REMOVER (pedido) |

**Mural** (`mural`, 17)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `mural_bijin_ogi` | Belas de Utamaro | mural_r / paint | 34000 | — | — | — | — | manter |
| `mural_bijin_tsuki` | Damas da noite (lua e vaga-lumes) | mural_r / paint | 36000 | — | — | — | — | manter |
| `mural_hoo` | Fênix e grous | mural_r / paint | 34000 | sim | — | — | paint_t232 | manter |
| `mural_kabuki` | Kabuki de Sharaku | mural_r / paint | 40000 | sim | — | — | — | manter |
| `mural_koi` | Carpas | mural_r / paint | 28000 | sim | — | — | paint_t232 | manter |
| `mural_lightning` | Mural: raios | MOUNT_* fixo (clássica) | 25000 | — | — | game_state, race_demo, garage_debug | rival_refusal | REMOVER (pedido: Mural raios) |
| `mural_men` | Máscaras do Japão | mural_r / paint | 38000 | sim | — | — | — | manter |
| `mural_musha` | Guerreiros (Kunisada e Kuniyoshi) | mural_r / paint | 48000 | — | — | — | — | manter |
| `mural_nami_fuji` | Grande onda e Fuji | mural_r / paint | 26000 | sim | — | — | — | manter |
| `mural_ryu_kumo` | Dragão nas nuvens | mural_r / paint | 58000 | — | boss_kanto | — | paint_t232 | manter |
| `mural_ryu_nami` | Dragão e ondas | mural_r / paint | 54000 | — | — | — | — | manter |
| `mural_tora_take` | Tigres no bambuzal (biombos Edo) | mural_r / paint | 44000 | sim | — | — | — | manter |
| `mural_tora_yuki` | Família de tigres (Kishi Ganku) | mural_r / paint | 46000 | — | — | — | — | manter |
| `mural_waves` | Mural: sol e ondas | MOUNT_* fixo (clássica) | 20000 | — | — | — | game_state | REMOVER? (sol e ondas, P4) |
| `wall_praia_amigas` | Wallpaper: Gatinha e amigas na praia | mural_r / paint | 30000 | — | — | — | paint_t266 | manter |
| `wall_praia_raposa_dourada` | Wallpaper: Raposa dourada na praia | mural_r / paint | 30000 | — | — | — | paint_t266 | manter |
| `wall_praia_raposa_tropical` | Wallpaper: Raposa tropical | mural_r / paint | 30000 | — | — | — | paint_t266 | manter |

**Contorno do baú – direita** (`box_light_r`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `boxlight_dash_r` | Contorno de luz – direita | box_light_r / strips | 6000 | — | boss_kanto | — | parts_t231 | AJUSTAR (LED maior) + modelos |

**Contorno do baú – esquerda** (`box_light_l`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `boxlight_dash_l` | Contorno de luz – esquerda | box_light_l / strips | 6000 | — | boss_kanto | — | parts_t231 | AJUSTAR (LED maior) + modelos |

**Calotas** (`hubcaps`, 9)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `fumi_sport_rims` | Rodas esportivas douradas | MOUNT_* fixo (clássica) | 20000 | — | — | — | parts_thirdparty, wheels_spin | manter |
| `hub_chrome` | Calotas cromadas | MOUNT_* fixo (clássica) | 10000 | — | — | game_state, chrome_compare, garage_debug, result_screen | decals, wheels_spin | manter |
| `hub_chrome_pink` | Calotas cromadas com luz rosa | MOUNT_* fixo (clássica) | 14000 | — | — | — | decals | manter |
| `hub_gold` | Calotas douradas | MOUNT_* fixo (clássica) | 22000 | — | — | race_demo | decals, garage_preview, rival_refusal | manter |
| `hub_led_ring` | Disco cromado com anel de LED | hubcaps / wheel | 26000 | sim | — | — | parts_t234 | manter |
| `hub_neon_spinner` | Calota funda com neon e spinner | hubcaps / wheel | 32000 | sim | — | — | parts_t234 | manter |
| `hub_star_gold` | Estrela cromada no aro dourado | hubcaps / wheel | 24000 | sim | — | — | parts_t234 | manter |
| `hub_steel_cyan` | Calotas de aço com luz ciano | MOUNT_* fixo (clássica) | 12000 | — | — | — | decals | manter |
| `jac_steel_rims` | Rodas de aço cromadas | MOUNT_* fixo (clássica) | 9000 | — | — | — | parts_thirdparty, wheels_spin | manter |

**Para-choque traseiro** (`rear_bumper`, 13)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rb_basic` | Para-choque traseiro simples | MOUNT_* fixo (clássica) | 6000 | sim | — | game_state | client_sync, game_state, net_room, parts_t231 | AJUSTAR (não flutuar) |
| `rb_bullet` | Lanternas bala | rear_bumper / uniform | 44000 | sim | — | — | lights_t239, parts_t231 | AJUSTAR (não flutuar) |
| `rb_chrome` | Para-choque traseiro cromado | MOUNT_* fixo (clássica) | 28000 | — | — | game_state, race_demo, chrome_compare, garage_debug, result_screen | collision_damage, parts_t231, rival_refusal | AJUSTAR (não flutuar) |
| `rb_double_deck` | Dois andares | rear_bumper / uniform | 38000 | — | — | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_grand_panel` | Painel grande cromado | rear_bumper / uniform | 72000 | — | boss_kanto | — | lights_t239, parts_t231 | AJUSTAR (não flutuar) |
| `rb_neon_plate` | Placa neon | rear_bumper / uniform | 34000 | — | — | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_neon_rows` | Fileiras com neon | rear_bumper / uniform | 36000 | sim | rival_coast | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_round_grid` | Grade de redondas | rear_bumper / uniform | 31000 | — | — | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_round_twin` | Duas fileiras redondas | rear_bumper / uniform | 28000 | sim | — | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_square_grid` | Grade de quadradas | rear_bumper / uniform | 29000 | sim | — | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_square_row` | Fileira de lanternas quadradas | rear_bumper / uniform | 16000 | sim | — | — | lights_t239, parts_t231 | AJUSTAR (não flutuar) |
| `rb_target` | Lanternas alvo | rear_bumper / uniform | 36000 | sim | rival_mountain | — | parts_t231 | AJUSTAR (não flutuar) |
| `rb_torpedo` | Bateria torpedo | rear_bumper / uniform | 52000 | — | rival_urban | — | lights_t239, parts_t231 | AJUSTAR (não flutuar) |

**Lanternas traseiras** (`rear_lamps`, 2)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rear_lamp_cluster` | Lanternas traseiras | MOUNT_* fixo (clássica) | 9000 | — | — | game_state, race_demo, garage_debug | — | REMOVER (pedido) |
| `rear_tail_bar_dx` | Barra de 16 lanternas | MOUNT_* fixo (clássica) | 26000 | — | — | — | parts_deluxe | REMOVER? (Lanternas, P3) |

**Placa** (`plate`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rear_plate_custom` | Placa personalizada | MOUNT_* fixo (clássica) | 3000 | — | — | — | — | REFAZER (categoria placas c/ LED) |

**Para-barros** (`mudflaps`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `mudflap_designed` | Para-barro desenhado | MOUNT_* fixo (clássica) | 4500 | — | — | game_state, garage_debug | — | REMOVER (pedido) |

**Ornamento traseiro** (`rear_ornament`, 1)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rear_ornament_metal` | Leque metálico traseiro | MOUNT_* fixo (clássica) | 24000 | — | — | — | — | REMOVER (pedido) |

**Pintura da traseira** (`rear_paint`, 14)

| id | nome | encaixe / fit | ¥ | bots | rivais | demo/debug | testes | proposta |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- |
| `rearpaint_bijin` | Traseira: gueixa (Utamaro) | rear_paint / paint | 19000 | — | rival_coast | — | — | manter |
| `rearpaint_hannya` | Traseira: hannya | rear_paint / paint | 24000 | — | — | — | — | manter |
| `rearpaint_hoo` | Traseira: fênix | rear_paint / paint | 20000 | — | — | — | — | manter |
| `rearpaint_kabuki` | Traseira: kabuki (Sharaku) | rear_paint / paint | 21000 | — | — | — | — | manter |
| `rearpaint_kitsune` | Traseira: raposa | rear_paint / paint | 17000 | sim | — | — | — | manter |
| `rearpaint_koi` | Traseira: carpas | rear_paint / paint | 15000 | sim | — | — | — | manter |
| `rearpaint_noh` | Traseira: máscara de Noh | rear_paint / paint | 16000 | sim | — | — | — | manter |
| `rearpaint_oni` | Traseira: oni | rear_paint / paint | 23000 | sim | — | — | paint_t232 | manter |
| `rearpaint_ryu` | Traseira: dragão | rear_paint / paint | 28000 | — | boss_kanto | — | — | manter |
| `rearpaint_shishi` | Traseira: leão do kabuki | rear_paint / paint | 22000 | — | — | — | — | manter |
| `rearpaint_tengu` | Traseira: tengu | rear_paint / paint | 18000 | sim | — | — | — | manter |
| `rearpaint_tora` | Traseira: tigre (Kishi Ganku) | rear_paint / paint | 26000 | — | — | — | — | manter |
| `wallrear_praia_amigas` | Traseira (wallpaper): Praia, raposa e coelhinhas | rear_paint / paint | 14000 | — | — | — | paint_t266 | manter |
| `wallrear_praia_verao` | Traseira (wallpaper): Praia, mar de verão 夏の海 | rear_paint / paint | 14000 | — | — | — | paint_t266 | manter |

**Notas do inventário**

- Removidas a pedido (11 certas + 4 a confirmar): para-choque cromado em degraus e asa dourada (as duas usam o mesmo
  modelo `fb_ornate_steps`), ornamento frontal, frisos laterais, caixa lateral (o encaixe tem **3** peças: caixa
  decorativa, tanque cromado americano e caixa de ferramentas — P2), ornamento lateral, mural raios, ornamento do baú
  (`roof_torii_ornament`, encaixe `body_ornament`), lanternas traseiras (o encaixe tem **2**: `rear_lamp_cluster` e a
  deluxe `rear_tail_bar_dx` — P3), para-barros, ornamento traseiro. A pedir confirmação: `mural_waves` ("Mural: sol e
  ondas", é o mesmo visual que o Marco quer tirar do padrão — P4).
- **Nenhuma peça a remover é usada por bots nem por rivais.** Quem usa: o perfil de demonstração
  (`apply_demo_profile`: asa dourada, ornamento frontal, torii, ornamento lateral, mural raios, lanternas, para-barro,
  para-lama…), `race_demo.gd --decorated`, `garage_debug.gd` (arquivo da T-271), `result_screen.gd` e 9 arquivos de
  teste (`collision_damage`, `game_state`, `garage_preview`*, `garage_t271`*, `profile_store`, `rival_refusal`,
  `truck_feel_t219`, `parts_thirdparty`, `parts_deluxe`; * = da T-271). A asa dourada é a peça "padrão" de vários testes
  de dano/perfil (troca simples por `fb_box_amber` ou outra da oficina).
- Já fora de linha desde a T-215 (`RetiredParts`): 9 peças de teto e os encaixes `roof_lights`, `roof_frame`,
  `roof_ornament`, `roof_wing` (reembolso do preço cheio, `GameState._retire_old_parts`, idempotente). É o mecanismo a
  reaproveitar.
- Clássicas que FICAM mas não se ajustam às outras cabines/cargas (ponto fixo): `fb_basic`/`rb_basic` (vêm em todo
  perfil novo), `rb_chrome`, `kw_*`, `jac_steel_rims`, `fumi_sport_rims`, `hub_*` (calotas antigas: giram com a roda,
  ok), `visor_basic`, `visor_gold_lights`, `andon_big_panel`, `skirt_chrome`, `skirt_light_bar`, `side_bumper_dx`,
  `step_*`. Ficam fora do pedido, mas entram na regra de compatibilidade (etapa 3).

---

## 4. Como o perfil guarda a personalização hoje e o que muda para "por cabine / por carga" + modelos salvos (T-273)

### 4.1 Hoje (`GameState.profile`, `user://profile.json`, `SAVE_VERSION = 1`)

| Campo | Conteúdo | Escopo hoje |
| --- | --- | --- |
| `owned` | id → {dur, broken, scratch} (dano persistente da peça) | perfil inteiro |
| `installed` | encaixe → id (+ `andon_top` = 2º nível do deque) | **um só para tudo**: trocar a cabine ou a carga mantém as mesmas peças |
| `part_style` | id → {color, sign, led, neon, side, art} | por peça (a cor vale em qualquer caminhão) |
| `paint` | cor única (#rrggbb) tingindo todo material `paint_white*` (cabine E carga) | um só |
| `decals` | lista {id, slot side_l/side_r/rear/cab, x, y, size, color} | um só |
| `light_pattern` | padrão das luzinhas | um só |
| `body`, `cab`, `owned_bodies` | modelo e cabine escolhidos | — |
| `engine`, `turbo`, `exhaust`, `jake_brake`, `sport_tires`, `owned_mech`, `horn`, `systems` | mecânica | um só |

Como muda: compra/instala/vende/cores = ações (`apply_action`, também no servidor). **Trocar carga, cabine, pintura,
adesivos e padrão de luz é escrito direto no perfil pela garagem** (`garage_stage.gd`, `garage_shop.gd`,
`garage_decals.gd`), sem ação de rede; online, o servidor só recebe `paint`/`cab`/`horn` no `set_loadout` da sala
(`server_main._sanitize_loadout`) e o `body` do perfil dele só muda pelo `buy_body`. Já é uma fragilidade hoje (o
servidor pode montar outra carga que a escolhida no aparelho; conferir no teste da etapa 9).

**Armadilha grave**: `load_profile` só aceita `version == SAVE_VERSION`; qualquer outro número cria um perfil NOVO
(perde tudo). Mudar o formato tem de ser por campos novos + `migrate_profile` (como as T-215/T-218), **nunca** subindo
`SAVE_VERSION` sem antes trocar essa regra.

### 4.2 Proposta (para a T-273; nada decidido)

- Separar os encaixes em **da cabine** e **da carga**:
  - cabine: `front_bumper`, `front_lip`, `grille`, `front_trim`, `aux_lights`, `mirror_stay`, `interior`, `visor`,
    `andon` (+ `andon_top`), `horn`, `steps`, escada (na americana/Canter a escada fica na carga: tratar como "da cabine"
    mesmo assim, pois a regra é por cabine), placa da frente;
  - carga: `rocket`, `box_light_*`, `roof_paint`, `mural`, `rear_paint`, `side_skirts`, `fenders`, `rear_bumper`,
    `underglow`, placa de trás, LEDs de trás, opções novas de caçamba/graneleira;
  - a decidir (P17): calotas (rodas da frente vêm com a cabine, as de trás com a carga), escapamentos (ficam no vão
    entre as duas), pintura e adesivos.
- Campos novos (o `installed` atual vira a "montagem ativa", calculada, para não mexer no descritor de rede):
  `builds = {"cab:<id>": {installed, paint?, decals?}, "body:<id>": {installed, paint?, decals?}}` e
  `presets = [{name, scope: "cab"|"body"|"full", target, installed, part_style, paint, decals, light_pattern}]`.
  `owned` e o dano continuam do perfil (comprou uma vez, usa em qualquer caminhão onde caiba).
- Trocar de cabine/carga: guarda a montagem da parte que saiu e carrega a da que entrou (vazia = padrão de fábrica
  limpo). Carregar um modelo salvo: instala só o que o jogador possui E cabe naquele caminhão; o resto aparece numa
  lista ("faltam 2 peças") — P18.
- Migração: na primeira carga, o `installed` atual vira a montagem da cabine e da carga em uso; as outras começam
  limpas (P18). Mesmo `SAVE_VERSION`.
- Rede/servidor: ações novas (`select_body`, `select_cab`, `save_preset`, `load_preset`, `delete_preset`) validadas no
  servidor e o perfil do servidor com os campos novos → **protocolo novo** (cliente antigo receberia do servidor um
  perfil que não entende e o `_adopt_profile` sobrescreve o local). Pintura separada cabine × carga exige separar os
  materiais `paint_white*` da cabine e da carga (hoje o kit junta malhas de mesmo material das duas partes numa só):
  dá para fazer montando TODAS as combinações pelo `TruckKit` (os kits dos baús antigos e das 4 cabines antigas já
  existem), mas é trabalho a mais (P17).
- Arquivos: `game_state.gd` (perfil, migração, ações), `net/server_main.gd` + `autoload/net.gd` (ações),
  `protocol.gd`, garagem (`garage_stage.gd`, `garage_lists.gd`, ficha) — **depois da T-271 fechar** — e testes novos.
  Tamanho **G**.

---

## 5. O que já está feito e o que falta, por etapa (proposta de 2 a 9)

A divisão em etapas abaixo é a desta auditoria (agrupa por arquivo para não haver conflito). Se a numeração do Marco
for outra, o coordenador remapeia. Arquivos "quentes" que só UMA tarefa por vez pode mexer: `catalog.json`,
`pt-BR.json` (commit por blob, como T-264/T-266), `game_state.gd`, `truck_config.gd`, `protocol.gd`,
`truck/sockets/*.json` (o `build_sockets.py` reescreve os 56), `truck_node.gd`, `docs/REPORT_ENCAIXE.md`, e os
`garage_*.gd` da T-271.

| Etapa | Tema | Já feito antes | Falta | Tamanho |
| --- | --- | --- | --- | --- |
| 2 | Caminhão de fábrica limpo | Luzes da porta de trás fora + lanterna de fábrica (T-239, `RearDoorLamps`/`StockRearLamps`); luzinha solta na americana (T-252) | Tirar mural sol/montanha (baú vira a cor da pintura), fileiras do baú, sobrancelha, andons + luzinhas rosa, luzinhas da grade das abertas, neon ciano, placas; manter faróis/setas/lanternas/rodas/retrovisores; decidir homenagens (P5) | **M** |
| 3 | Catálogo: remoções + compatibilidade real | `RetiredParts` + reembolso (T-215); `part_fits_truck` por encaixe (T-231); "NÃO CABE" na garagem (T-271) | Retirar 11–15 peças (+ encaixes vazios), migração/reembolso; bloquear COMPRA e INSTALAÇÃO de peça que não cabe (cliente e servidor); regra de exclusividade (grade × frisos) no `GameState`; lista de cabines/cargas por peça no catálogo; trocar a asa dourada nos testes/demo | **M** |
| 4a | Frente: grades, frisos, extensões | 3 grades da oficina + 2 clássicas (T-234/T-256); 16 para-choques (T-233/T-264) | Grades por família de cabine (lista por cabine + grades novas para as que ficarem sem); frisos frontais redesenhados (encaixe medido) exclusivos com a grade; 3–5 extensões novas que encaixem embaixo do para-choque instalado (e regra com os para-choques grandes `fb_wrap_*`, que já descem quase ao chão) | **G** |
| 4b | Frente: faróis auxiliares e retrovisor LED | Retrovisores colados na coluna, 6 modelos (T-263, "excelentes") | Faróis auxiliares presos ao para-choque instalado (pontos `AUX_L/R` nos para-choques ou medida por raios em cima da peça) + 3–4 modelos; opção LED no retrovisor (liga/desliga na peça comprada, como cor de luz) | **M** |
| 5 | Teto e alto da lateral | 17 deques + 14 viseiras + 2º nível (T-211/T-214/T-215/T-216); contorno do baú 1 modelo por lado (T-231); 3 escapamentos (T-234); escada com caixa de LED 0,10 m + 0,16 m acima do teto (T-263/T-267) | Deque nas HAYATE preenchendo o fundo do teto (P10); contorno com LED maior + 3–4 modelos (teto/direita/esquerda); escapamentos com LED/luz maior; escada com topo mais alto (P11) | **G** |
| 6 | Baixo da lateral e rodas | Saias grandes por raios com arco nas rodas (T-265); zonas das rodas em cilindro | Para-lamas novos por eixo (1, 2 ou 3 eixos de trás; posição medida em cada carga) + modelos com LED; degraus novos com LED (encaixe medido na soleira de cada cabine); neon de chão comprável entre as rodas (não sobre o pneu); **investigar rodas "distorcidas"** (abaixo) | **G** |
| 7 | Traseira e placas | 11 para-choques traseiros com lanternas (T-231); pinturas da traseira (T-232/T-266); placa de trás na caixa do para-choque (`TruckPlateSpots._rear_holder`) | Para-choque traseiro sem flutuar (suportes/mãos-francesas medidos do chassi/piso do baú até a peça, de fábrica e comprados); categoria **Placas** (frente e trás, modelos com moldura de LED/luz); LEDs traseiros opcionais (contorno da porta: volta como opção comprável, a T-239 tirou os de fábrica a pedido) | **M–G** |
| 8a | Caçamba | Caçamba de homenagem (T-218) | Opção tapada/aberta (lona ou tampa por cima, só visual — P16), pintura lado e trás (encaixes `paint` medidos na caçamba), LED dos lados e de trás | **G** |
| 8b | Graneleira e lona verde | Tampas da graneleira com mural de fábrica | Tampas laterais e traseira personalizáveis de forma independente: imagem (murais/wallpapers), cor sólida, LED; lona (cobertura) intocada nos dois (P16) | **G** |
| 9 | Por cabine / por carga + modelos salvos (T-273) | — (T-271 registrou "conjuntos salvos" como pendente de decisão) | Seção 4.2; garagem com "Salvar modelo"/"Carregar"; testes de migração e rede | **G** |

**Rodas "bugadas e distorcidas" girando (para a etapa 6; investigar antes de corrigir).** Código:
`TruckWheels.apply` gira cada nó `wheel_*` no eixo X do pai (`Basis(UP, yaw) * Basis(RIGHT, -ang) * rest`).
Hipóteses, em ordem de suspeita: (1) **pai da roda com escala não uniforme** (cabine JAC escalada 0,95 × 0,88, Canter
0,88): girar dentro de um pai esticado faz a roda "respirar" como elipse; (2) pivô da malha da roda fora do centro do
eixo (bamboleia); (3) peças de roda antigas (`hubcap_decorative`, rodas Fumi/JAC) com espelho `scale.x = -1` no lado
esquerdo e escala pelo raio; (4) efeito estroboscópico dos raios do aro em velocidade (não é bug de malha; se for, um
borrão de giro resolve). Sonda sugerida: medir a ortogonalidade da base global de cada roda em 8 ângulos para as 56
combinações + vídeo de 2 s de cada cabine. Tamanho **P** a investigação.

**Ordem e agrupamento sugeridos (sem conflito de arquivos)**

1. **Etapa 2** sozinha (mexe em `truck_node.gd`, classe nova `truck/stock_clean.gd` no estilo da `RearDoorLamps`,
   `truck_plate_spots.gd`; sem rede, sem catálogo). Pode rodar **junto com a T-271** (não toca garagem).
2. **Etapa 3** logo depois da T-271 (mexe em `game_state.gd`, `retired_parts.gd`, `catalog.json`, testes da T-271).
   Protocolo novo (servidor valida compra/instalação e migra perfis).
3. **Etapas 4a → 4b → 5 → 6 → 7** em série: todas regeneram encaixes (`build_sockets.py` reescreve os 56 JSON) e mexem no
   catálogo. Dentro de cada uma dá para pôr o ajudante nas partes mecânicas (nomes i18n, miniaturas, `.tres`).
   A investigação das rodas (P) pode ir em paralelo a qualquer uma (só uma sonda em `tools_dev/`).
4. **Etapa 8a/8b** depois da 7 (pinturas em cargas abertas reaproveitam `PaintFit` e as placas/LED da 7).
5. **Etapa 9 (T-273)** por último ou logo após a 3: mexe no perfil e na garagem; se vier antes das peças novas, cada
   etapa seguinte já nasce "por cabine/carga".
6. Um protocolo novo e um APK por grupo (3; 4–7; 8; 9), não por tarefa.

---

## 6. Riscos

1. **Jogador que possui peças removidas** (não decidir aqui): opções — (a) reembolso do preço CHEIO e a peça sai do
   perfil (igual T-215, já implementado e testado; aviso único na garagem); (b) quem tem continua usando, só some da
   loja (o rótulo "Clássica — sai da loja aos poucos" já existe; mas peças que flutuam continuariam flutuando);
   (c) troca automática por uma peça nova equivalente do mesmo encaixe. Recomendação: (a).
2. **Destaque cai** para quem usava peças removidas (ex.: asa dourada +fama): o chefe pede destaque 140 e os rivais
   40/90 (`rival_refusal`) — alguém pode perder acesso a um rival até comprar peças novas com o reembolso.
3. **Física**: cada peça tem peso/proteção que entra na simulação (`TruckConfig.apply`). Remover peças instaladas e criar
   peças novas muda massa/proteção do caminhão de quem usa (não há mudança de fórmula). Peças novas devem ficar nas
   faixas de peso das atuais (Marco pediu não mexer em física nem economia; preços de peças novas = proposta nas faixas
   de `REFERENCIA_PECAS.md` §18).
4. **Bots e rivais**: nenhuma peça removida está nos sorteios (`BOT_*`) nem nos rivais. Mas o caminhão limpo (etapa 2)
   deixa bots e rivais bem menos enfeitados (as luzinhas de fábrica eram metade do "visual Dekotora" deles) — P7.
   Dar mais peças a eles muda o descritor → protocolo novo.
5. **Rede**: retirar peças/mudar regras de compra exige servidor e clientes na mesma versão (o servidor roda
   `migrate_profile` e devolve o perfil inteiro com `s_profile`; um servidor antigo devolveria as peças retiradas).
   Subir o protocolo nas etapas 3, 4–7 (peças novas mudam descritor/massa), 8 e 9. Etapa 2 é só visual (cliente antigo
   continua vendo as luzinhas, sem quebrar nada).
6. **Formato do save** (seção 4.1): nunca subir `SAVE_VERSION` sem migração — apagaria o perfil do Marco.
7. **Encaixes e testes**: a etapa 2 feita no jogo (cortar triângulos) não muda os encaixes; mas a escada da quina
   ficou ESTREITA (0,20 m) por causa das fileiras de luzinhas (T-267) — quando elas saírem, a escada pode voltar a
   0,34 m (regerar encaixes). Feita no Blender (regerar `.glb`), muda os 56 encaixes, `stack_fit.json`, miniaturas e o
   relatório de encaixe. Recomendação: no jogo primeiro (como T-239), Blender depois se o Marco quiser o APK menor.
8. **Adesivos**: `DecalPlacer.bau_box` acha a área do baú pela malha `mural` de fábrica: ao limpar, a malha deve
   FICAR (só a textura vira a cor da pintura), senão os adesivos perdem o lugar. `MuralGlow` usa o mesmo material.
9. **T-271 em andamento**: `garage_debug.gd`, `test_garage_preview.gd`, `test_garage_t271.gd` citam `fb_gold_wing`;
   a etapa 3 só começa depois que a T-271 for commitada.
10. **Miniaturas e assets**: peças retiradas deixam `.tres`, `.glb` e miniaturas no projeto (preço para reembolso,
    perfis antigos, rede) — não apagar (regra do projeto). O `make_thumbs_t271.gd` e o `test_garage_t271` devem pular
    `RetiredParts`.
11. **"LED atrás" × T-239**: o Marco pediu antes a porta de trás SEM luzes; agora pede LED atrás como opção. Não é
    contradição se for peça comprável (P12).

---

## 7. Perguntas para o Marco (objetivas; ★ = opção recomendada)

**Remoções (etapa 3)**
- **P1. Peças removidas que o jogador já tem:** ★ (a) devolve o preço cheio e a peça sai (como as de teto na T-215);
  (b) quem tem continua usando, só some da loja; (c) troca por uma peça nova parecida.
- **P2. "Caixa lateral" tem 3 peças** (caixa decorativa, tanque cromado americano, caixa de ferramentas): ★ (a) remover
  as 3 e o encaixe; (b) remover só a caixa decorativa.
- **P3. "Lanternas traseiras" tem 2** (lanternas traseiras e barra de 16 lanternas): ★ (a) remover as 2 (os
  para-choques traseiros já trazem lanternas); (b) só a primeira.
- **P4. "Mural: sol e ondas"** (peça antiga, mesmo visual do padrão que vai sair): ★ (a) remover junto com "Mural:
  raios"; (b) manter.

**Caminhão limpo (etapa 2)**
- **P5. Caminhões de homenagem** (baú rosa com a gueixa e andons; os outros com luzinhas): ★ (a) todos vêm limpos e o
  mural da gueixa vira um mural de fábrica que vem instalado e de graça com o baú rosa (dá para tirar); (b) os de
  homenagem ficam como estão; (c) limpos e a gueixa só como mural pago.
- **P6. O que conta como luz funcional (fica)**: ★ faróis, setas da frente (lanterna âmbar da quina), lanternas de
  trás do para-choque (freio/ré/seta). Sai: sobrancelha abaixo do para-brisa, fileiras do baú, andons com kanji e luzinhas
  rosa, luzinhas da grade das abertas, neon ciano. Confirma? (O andon vermelho 銀河丸 do topo conta como "placa
  decorativa" e sai.)
- **P7. Bots e rivais sem as luzinhas** ficam bem mais simples: ★ (a) dar a eles mais peças da loja (contorno,
  viseira, deque) — exige protocolo novo; (b) deixar simples.
- **P8. Placas de licença**: ★ (a) nenhum caminhão Dekotora (jogador, bots, rivais) vem com placa; carros do trânsito
  continuam com placa; (b) só o caminhão do jogador sem placa.

**Peças (etapas 4–7)**
- **P9. Exclusividade grade × frisos**: ★ (a) instalar um tira o outro automaticamente (continua comprado); (b) bloquear
  com aviso "tire a grade primeiro".
- **P10. Deque nas cabines planas HAYATE (imagem 7)**: ★ (a) o deque estica para trás até a frente da carga só
  nessas cabines; (b) deques próprios para HAYATE; (c) aumentar o deque inteiro nessas cabines.
- **P11. Escada**: hoje o trilho passa 0,10 m do teto e a caixa de LED tem 0,16 m. ★ trilho 0,30 m acima do teto e
  caixa de LED 0,24 m (respeitando o deque). Outro número?
- **P12. LED de trás**: ★ (a) contorno de LED da porta de trás como peça comprável nova (mesmos modelos do contorno do
  baú); (b) só LED no para-choque traseiro.
- **P13. Retrovisor com LED**: ★ (a) opção na própria peça comprada (liga/desliga + cor da luz, preço pequeno);
  (b) versões novas "com LED". **Degraus e para-lamas "alguns com LED"**: ★ peças novas separadas.
- **P14. Faróis auxiliares com para-choques grandes** (`fb_wrap_*`, que já têm luzes): ★ (a) só aparecem nos
  para-choques com lugar (nos outros a loja mostra "não cabe"); (b) em todos, por cima.
- **P15. Grades por família de cabine**: ★ (a) cada grade só aparece nas cabines com que combina + grades novas para
  as cabines que ficarem sem opção (HAYATE, americana, Canter); (b) uma versão de cada grade desenhada por cabine (mais
  trabalho).

**Cargas abertas (etapa 8)**
- **P16 (leitura do "lona dos dois")**: ★ a cobertura de lona da graneleira (preta) e da Lona verde fica como está; as
  tampas laterais e a traseira das duas ganham imagem/cor/LED independentes. Confirma? E a caçamba "tapada" = ★ lona
  preta enrolada por cima (só visual, não muda carga nem contratos) ou tampa de chapa?

**Por cabine / por carga + modelos salvos (etapa 9 / T-273)**
- **P17. O que vai com quem**: ★ frente/teto/retrovisor/degraus/escada = cabine; lateral/traseira/pinturas da carga/saias/
  para-lamas/LEDs = carga; rodas da frente com a cabine e de trás com a carga; mecânica (motor, turbo, escape, buzina)
  continua do perfil inteiro. Pintura: ★ (a) uma cor para a cabine e outra para a carga (mais trabalho, G); (b) uma
  cor só que fica salva com a cabine.
- **P18. Modelos salvos**: ★ salvar separado "modelo de cabine" e "modelo de carga" (até 10 de cada, com nome);
  ao carregar, instala só o que você tem e cabe, e lista o que falta; online também guardado no servidor (protocolo
  novo). Na primeira vez, a montagem atual fica com a cabine e a carga em uso e as outras começam limpas. Confirma?
- **P19. Peça comprada que não cabe no caminhão atual** (com a compatibilidade nova): ★ continua sua (pode usar em
  outro caminhão), sai da montagem atual sem reembolso; só reembolsa se não couber em nenhum caminhão.

**Documento**
- **P20.** O .docx termina com "Controno" sozinho. Faltou alguma observação (contorno do baú?) ou já está tudo?
