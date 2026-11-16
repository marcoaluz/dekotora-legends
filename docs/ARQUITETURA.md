# Arquitetura técnica

Este documento diz **como o código é organizado**. O "o quê" do jogo está no `GDD.md`.

## Princípio central: simulação separada do visual

```
            comandos (input)                 estado
Jogador ──► InputSource ──► [ SIMULAÇÃO ] ──► RaceState ──► [ APRESENTAÇÃO ] ──► tela + som
                              sim/*.gd                       road/, truck/, ui/, audio/
```

- A **simulação** (`game/scripts/sim/`) é código puro: recebe comandos e `dt`, atualiza números.
  Não desenha, não toca som, não lê `Input`.
- A **apresentação** lê o estado e desenha a estrada, os sprites, o HUD e toca o áudio.
- No single-player, a simulação roda no próprio aparelho.
- No multiplayer, a **mesma** simulação roda no servidor; o aparelho só envia comandos e desenha o
  estado que chega (com predição do próprio caminhão, ver `MULTIPLAYER.md`).

## Modelo de mundo (pseudo-3D)

A pista é uma lista de **segmentos** de comprimento fixo (ex.: 2 m). Cada caminhão é descrito por:

| Campo | Tipo | Significado |
| --- | --- | --- |
| `z` | float | Distância percorrida na pista, em metros |
| `x` | float | Posição lateral: −1 = borda esquerda, +1 = borda direita (fora disso = acostamento) |
| `speed` | float | m/s ao longo da pista |
| `lateral_vel` | float | Velocidade lateral (para empurrões) |
| `rpm`, `gear`, `boost` | float/int | Estado do motor e turbo |
| `damage` | dict | Durabilidade atual por peça e por sistema (motor, direção, carga) |

Cada segmento guarda `curve` (quanto a pista vira), `hill` (subida/descida) e objetos de beira de estrada.
A curva **empurra** o caminhão para fora (`x` varia com `curve × speed²`), o jogador compensa virando.

Colisão entre caminhões é testada só entre vizinhos próximos em `z`: se a distância em `z` < comprimento
do caminhão e a distância em `x` < largura, há contato. O lado do contato define a **zona** atingida.

## Pastas e scripts

```
game/
  project.godot
  scenes/
    main.tscn               ponto de entrada, carrega o menu
    menu/                   menu principal, opções
    garage/                 garagem
    race/race.tscn          corrida (estrada + HUD)
    lobby/                  salas multiplayer
    creator/                editor de rivais (T-314), fora dos presets de lançamento
    results/                tela de resultado
    ui/kit/                 cenas de cada peça do kit de UI (T-328), uma por arquivo .tscn (ver scripts/ui/kit/)
  scripts/
    autoload/
      game_state.gd         perfil, dinheiro, Fama, garagem (singleton)
      settings.gd           opções do jogador (som, controle, idioma)
      net.gd                conexão com o servidor (singleton)
      audio_bus.gd          música e efeitos globais
    sim/                    *** SEM render, SEM Input ***
      race_sim.gd           avança a corrida um tick: todos os caminhões + tráfego
      truck_sim.gd          física de um caminhão (motor, marcha, peso, curva)
      engine_model.gd       curva de torque, RPM, turbo
      collision.gd          contato entre caminhões e tráfego, impulso, zona
      damage_model.gd       distribui dano por zona → peças → mecânica → carga
      traffic_sim.gd        carros comuns
      bot_driver.gd         IA dos bots (gera comandos como um jogador)
      track.gd              segmentos da rota, carregados de data/routes
      commands.gd           struct dos comandos (steer, throttle, brake, passing)
      race_state.gd         estado serializável da corrida (para rede)
    data/
      boss_rewards.gd       BossRewards (T-397): prêmios de chefe = pinturas com reward_of + RivalDef.win_rewards, liberados
                            após RivalDef.reward_wins vitórias em fases de chefe diferentes; GameState.grant_boss_item entrega
    road/
      road_renderer.gd      desenha a pista pseudo-3D e posiciona sprites por profundidade
      parallax_bg.gd        céu, montanhas, cidade
      sprite_projector.gd   converte (x, z) em posição/escala na tela
    road3d/
      race_dopamine.gd      cola da T-308 etapa 2 / T-321: combo de estilo no HUD, pausa dramática e vibração; criada por race_scene_3d._setup_dopamine
      cockpit/              T-325: câmera de dentro da cabine (só visual local): cockpit_glue (tecla F/botão, cortes),
                            cockpit_view (monta e atualiza), cockpit_layout (medidas do vidro -> posições, puro),
                            cockpit_motion (volante, ponteiros, cabeça, mão no câmbio, puro), cockpit_shell/driver/deco
                            (malhas por código), cockpit_look (materiais), cockpit_dials (mostrador), cockpit_mirrors
                            T-348: cockpit_trim (regiões e acabamentos), cockpit_shaders (shaders), cockpit_kit (carrega
                            o kit do Blender), cockpit_props (encaixa as peças pelas medidas), cockpit_atlas (células do atlas)
                            cockpit_driver_code.gd (T-351): mão e volante feitos por código, usados só se faltarem os .glb
                            T-391: cockpit_fit (CockpitFit: medidas do encaixe de cada peça de interior), cockpit_parts (CockpitParts:
                            monta as peças), cockpit_display (CockpitDisplay: mostradores do jogo, shader de 7 segmentos)
    truck/
      truck_view.gd         monta o caminhão em camadas (base + peças + estado de dano)
      fx_view.gd            fumaça, faíscas, peças voando
      cargo_sign.gd        CargoSign: placas do teto da carga, frente/trás/as duas (T-339)
      part_lights.gd       PartLights: modo das luzes por peça (estilo `pattern`) e cor da luz de peça clássica (neon de chão, T-340)
      part_overlap.gd      PartOverlap: interpenetração pura (peça dentro da lataria, distância, solta no ar) (T-373)
      mesh_audit.gd        MeshAudit: normais invertidas, z-fighting (faces no mesmo plano) e materiais (T-373)
      part_nudge.gd        PartNudge: ajuste fino de posição por tabela medida (`part_nudge.json`, aplicada no TruckNode.apply_loadout) (T-381)
      pod_spread.gd        PodSpread: canhões do deque afastados até a largura dos deques de caixa (T-386)
      light_patterns.gd    LightPatterns: padrões das luzes; `SIGNATURES` = animações próprias de peça (wave, sequence, tiers; fase na UV.x) (T-382)
      tarp_skin.gd         TarpSkin: pintura na lona (Mural, traseira e teto nas cargas lonadas; teto na caçamba tapada) (T-398)
      tarp_measure.gd      TarpMeasure: medida da lona por raios, com cache por modelo (T-398)
    input/
      local_input.gd        touch, teclado e controle → Commands
      touch_controls.tscn   botões na tela
    audio/
      engine_audio.gd       mistura de loops por RPM + turbo + freio-motor
      sfx_player.gd         efeitos pontuais
      exhaust_sound.gd      ExhaustSound: perfil do escape (busca, soma base + alto, EQ/abafador; puro) (T-347)
      exhaust_fx.gd         ExhaustFx: barramento `EngineExh` do escape do jogador e dos rivais (T-347)
      finish_slam.gd        FinishSlam: TAM TAM TAM da chegada no relógio do corte (RaceCinema.finish_abeam_s), uma vez por corrida (T-409)
      engine_events.gd      EngineEvents: vruum, estalos ao soltar, troca de marcha (corte, estalo, pssh, blip), lenta, chegada; puro (T-347)
    ui/                     HUD, menus, garagem
      kit/                  peças do kit de UI (T-328, docs/DIRECAO_UI.md): KitPalette, KitStyle, KitTheme, MetalPlate,
                            EngravedTag, StatusLed, LedBar, MetalSwitch, Keycap, PaperSlip, GoldFrame, TitleBand,
                            RibbonBanner, Hanko, GoldText, CountUpLabel, KamonIcon, NeonButton, BrandMark, ResultSeal,
                            SafetyKey (T-335), LedSlider, LevelSelector (T-336)
      result_header.gd      ResultHeader: topo do resultado no kit (faixa de título, selo e nota) (T-328)
      garage_kit.gd         GarageKit: tema da garagem (fontes do kit), placa de aço, vidro LCD, sulco, título gravado,
                            linha de LCD, lâmpadas (T-333)
      garage_kit_style.gd   GarageKitStyle: KitStyle + lâmpada no canto, anel dourado, amostra de laca/lente, clipe (T-333)
      garage_keys.gd        GarageKeys: teclas de painel (escolhida afundada + lâmpada), neon da ação principal,
                            amostras de cor, texto que encolhe/quebra sem alargar o painel (T-333)
      garage_kit_bars.gd    GarageKitBars: título CD + faixa, placas de madeira (dinheiro/Fama/Destaque), faixas de
                            vidro da barra de baixo, entrada animada, etiqueta de papel com preço e carimbo (T-333)
      freight_market.gd     FreightMarket: mercado de fretes no kit (quadro de etiquetas + folha + neon ACEITAR) (T-334)
      freight_kit.gd        FreightKit: etiqueta de carga de papel, vidro do trecho bloqueado, seta, visor do rodapé (T-334)
      freight_sheet.gd      FreightSheet: folha de frete com clipe do contrato escolhido + ACEITAR em neon (T-334)
      freight_debug.gd      FreightDebug: --market-demo=done / --market-scroll=end (perfil de demonstração) (T-334)
      menu/driving_diary.gd DrivingDiary: Diário de direção no kit (placa de aço + página pautada do caderno, tecla com
                            tampa NOVA CARREIRA; `rows()` dos textos igual) (T-335)
      menu/diary_kit.gd     DiaryKit: página do caderno de bordo (lombada de laca, margem vermelha, pautas), entradas
                            com carimbo VENCIDO/ABERTO ou cadeado, entrada animada (T-335)
      menu/career_confirm.gd CareerConfirm: confirmação de NOVA CARREIRA no kit (placa de aço, CANCELAR com foco) (T-335)
      menu/diary_debug.gd   DiaryDebug: --diary-demo=records|all|career (perfil de demonstração) (T-335)
      menu/menu_map_tip.gd  MenuMapTip: dica ao lado do mouse sobre o mapa do terraço ("Abrir o mapa da Campanha") (T-392)
      kit/safety_key.gd     SafetyKey: tecla vermelha com tampa de segurança que abre ao apertar (T-335)
      options_panel.gd      OptionsPanel: Opções (menu e pausa) no kit: placa das abas em teclas + placa do conteúdo
                            rolável por toque, VOLTAR; escurece a corrida na pausa (T-336)
      options_pages.gd      OptionsPages: o conteúdo de cada aba (mesmas opções e chaves do Settings) em grupos (T-336)
      options_kit.gd        OptionsKit: linhas das opções (grupo gravado + vidro, interruptor, LED com - / +, blocos de
                            nível, teclas, campo, dica); `save_path` só para testes (T-336)
      kit/led_slider.gd     LedSlider: HSlider desenhado como barra de LED com botão cromado (T-336)
      kit/level_selector.gd LevelSelector: blocos de LED acesos até o nível escolhido (qualidade, dificuldade) (T-336)
      garage_cargo_sign.gd GarageCargoSign: ficha das placas do teto da carga (FRENTE/TRÁS/AS DUAS) (T-339)
      garage_interior.gd    GarageInterior: vista POR DENTRO da cabine na garagem (CÂMERA > POR DENTRO) (T-391)
      result_demo.gd        ResultDemo: resultados de demonstração para print e depuração; não toca no perfil (T-328)
      result_kit_cards.gd   ResultKitCards: grupos do resultado montados com o kit (T-328)
      components/dialogue_box.gd   caixa de diálogo da Campanha com retrato e 3 expressões (DialogueBox, T-313)
      components/portrait_back.gd  PortraitBack: fundo atrás do retrato sem fundo (luz LACQUER ou NIGHT); `PortraitBack.make(pic, look)` (T-393)
      components/stage_card.gd     StageCard: cartão de fase; `StageCard.face_crop(t)` recorta o rosto do retrato (T-393)
      menu_bg/menu_stop_t323.gd    MenuStopT323: casinha de Fretes e loja do menu a partir dos .glb da T-323, materiais trocados pelo nome
      menu_bg/menu_stop_terrace.gd MenuStopTerrace: mapa de papel de Kantō, piso, luminária e fumaça do terraço da loja (T-323)
      menu_bg/menu_stop_t329.gd    MenuStopT329: prédio grande (IBuilding49) e garagem nova (Warehouse, portas que sobem) do menu (T-329)
    props/                editor de oficina e escritório da garagem e do menu (T-392)
      prop_catalog.gd       PropCatalog: os 16 props de oficina da T-390 (.glb + .json)
      prop_layout.gd        PropLayout: onde cada prop fica, com qualidade mínima (tier); dados puros
      prop_frame.gd         PropFrame: peças de oficina feitas por código, em 1 malha e 1 material
      prop_decor.gd         PropDecor: decoração da oficina e do escritório montada pelo PropLayout
      prop_clearance.gd     PropClearance: checagens de folga e geometria da decoração (puro)
      wall_clock.gd         WallClock: ponteiros do relógio da parede, com a hora real do aparelho
      route_map_face.gd     RouteMapFace: moldura do mapa de rotas com o nosso Japão por dentro
    people/
      freight_clerk.gd      FreightClerk: atendente da casinha de Fretes com idle, aceno e reverência (T-323)
      clerk_look.gd         ClerkLook: pescoço e cabeça que seguem a câmera do menu (T-323)
    data/
      exhaust_sound_def.gd  ExhaustSoundDef: um perfil de escapamento (T-347)
      exhaust_sound_set.gd  ExhaustSoundSet: índice dos perfis (lista, sem varrer pasta; `ExhaustSound.def_for()` lê) (T-347)
      retired_parts.gd      RetiredParts: peças que saíram do jogo (loja, garagem, bots e rivais não usam); T-389: 11 com substituta (`T389`)
      legacy_parts.gd       LegacyParts: migração pura do perfil das clássicas da T-389 (troca pela substituta, reembolso, registro)
      part_unlocks.gd       PartUnlocks: peças fora da loja (`shop_hidden`) e as flags que as liberam; só o editor de rivais liga (T-382)
      interior_parts.gd     InteriorParts: peças de interior da cabine (5 encaixes, sem `accessory_id`), modelos e tipo de encaixe (T-391)
      rival_exclusive.gd    RivalExclusive: peça exclusiva de um rival e avisos do editor (não bloqueiam o nível) (T-382)
      voice_own_line.gd     VoiceOwnLine: uma fala que pertence a UMA voz (falas novas dos chefes, em data/voices/<voz>/falas.tres) (T-394)
      voice_lines_def.gd    VoiceLinesDef: as falas próprias de uma voz (`falas.tres`); hoje só as 7 vozes de chefe (T-394)
    net/
      server_main.gd        entrada do servidor headless
      room.gd               uma sala: jogadores, regras, corrida, conta o combo de estilo (StyleCombo) e aplica o bônus no resultado
      snapshot.gd           empacota/desempacota RaceState
      client_sync.gd        predição e interpolação no cliente
      profile_store.gd      perfis no servidor (um JSON por jogador)
    creator/                editor de rivais (T-314, scripts/creator/): fora dos presets de lançamento
  data/
    parts/*.tres            PartDef: slot, zona, peso, durabilidade, Fama, preço, sprites
    engines/*.tres          EngineDef / TurboDef / ExhaustDef
    routes/*.tres           RouteDef: segmentos, cenário, frete
    rivals/<id>/            rival.tres + nivel_1..3.tres (RivalDef + RivalLevelDef, T-314; RivalCatalog)
    campaign/*.tres         CampaignDef → CampaignChapterDef → CampaignStageDef (etapas, rival, diálogos), BossTuning
                            (chefe); gerados por tools/gen_t313_campaign.py (T-313)
    audio/exhsnd_*.tres     perfis de som do escapamento (T-347), um por escape; audio/exhaust_sounds.tres = a lista deles
    i18n/                   textos de interface
    ui/theme.tres           tema do kit de UI (T-328), gerado por tools_dev/gen_kit_theme_t328.gd
  tests/                  testes automáticos; test_paint_t337.gd: pinturas do Chefe 1 (T-337)
  assets/
    sprites/ backgrounds/ ui/ fonts/ audio/
    ui/kamon/               brasões SVG do kit (T-328), gerados por tools/gen_kamon_t328.py
    scenery/menu_t329/      prédio e garagem do menu (T-329): building.glb, garage.glb, layout.json
    textures/menu_t329/     texturas do prédio e da garagem (T-329): building.png, garage.png, windows.png
    vehicles/dekotora/paint_t337/ texturas das pinturas exclusivas do Chefe 1 (T-337)
    vehicles/dekotora/accessories/cargo_sign_t339/ modelos das placas do teto da carga (T-339), csign_*.glb
```

Scripts do Blender (fora de `game/`):

```
blender/
  scripts/
    build_t329_menu.py      monta o prédio e a garagem do menu (T-329)
    build_t339_parts.py     monta as placas do teto da carga (T-339)
    lib/
      t329_tex.py
      t329_building.py
      t329_garage.py
      t337_compose.py         laterais compostas das pinturas do chefe 1, Daigo Tanaka (T-337)
      t339_cargo_sign.py      encaixe `cargo_sign`, chamado pelo build_sockets (T-339)
```

Ferramentas de linha de comando (fora de `game/`):

```
tools/
  capture_t337.sh           prints das pinturas do Chefe 1 e folhas da garagem (T-337)
```

Sondas e folhas do Godot (dentro de `game/`):

```
game/tools_dev/
  probe_t351_hands.gd       sonda da mão do motorista (T-351)
  probe_t351_wheel.gd       sonda do volante (T-351)
  sheet_t351.gd             folha antes × depois das mãos (T-351)
  audit_parts_t373.gd       auditoria das peças, sem tela; grava docs/capturas/pecas/medidas_t373.json (T-373)
  audit_parts_t373_static.gd  parte estática da auditoria das peças (T-373)
  voice_docs_t394.gd        parte dos chefes do docs/AUDIO_VOZES.md (vozes, falas novas, quem é diferente de quem); chamado pelo voice_docs_t375.gd (T-394)
```

## Recursos de dados (Resources)

```gdscript
class_name PartDef extends Resource
@export var id: StringName
@export var slot: StringName          # front_bumper, visor, roof_lights, side_skirts, andon, rear_bumper, mural, hubcaps
@export var zone: StringName          # front, rear, left, right, roof, wheels, none
@export var weight_kg: float
@export var durability: float         # pontos de vida
@export var fame: int
@export var price: int
@export var sprite_dir: String        # res://assets/sprites/parts/<id>/
```

`EngineDef`, `TurboDef`, `ExhaustDef`, `RouteDef` e `RivalDef` seguem o mesmo padrão. Os valores
iniciais estão em `BALANCEAMENTO.md`.

## Tick e tempo

- Simulação em **passo fixo**: 30 ticks por segundo (`dt = 1/30`), igual no aparelho e no servidor.
- Apresentação a 60 FPS, interpolando entre os dois últimos ticks.

## Salvamento

- Fases 0–5: `user://profile.json` local (via `GameState`).
- Fase 6 em diante: perfil no servidor; o arquivo local vira cache. Ver `MULTIPLAYER.md`.

## Exportação

| Preset | Plataforma | Observação |
| --- | --- | --- |
| `Android` | AAB/APK arm64 | Renderer Compatibility, paisagem fixa |
| `Windows` | x86_64 | Janela redimensionável, escala inteira |
| `Server` | Linux x86_64 | `--headless`, sem assets visuais nem áudio (filtro de recursos) |

O mesmo projeto decide o modo pelo argumento de linha de comando: `--server` inicia `server_main.gd`.

## Peças de roda com LOD (T-407)

`game/scripts/truck/truck_wheels.gd` (`TruckWheels.attach_part`): se a peça do catálogo tem `model_lod` e `lod_m`, o modelo
cheio fica até `lod_m` metros (12 m nas rodas T-407) e o LOD1 (filho `part_lod1`, com a meta `part_lod`) dali até
`PART_RANGE_M`. Na qualidade Baixa só o LOD1 aparece. As medidas de encaixe ignoram o LOD1 (por isso a meta).

## Degraus da oficina (T-429)

- `blender/scripts/build_t429_steps.py`: gera os 5 degraus (modelos `step_t429_*`).
- `blender/scripts/lib/t429_steps.py`: mede o encaixe `steps_r/l`; `build_sockets.py --steps-only` grava só os degraus nos JSON.
- `game/scripts/truck/step_fit.gd` (StepFit, fit `step`): posiciona o degrau embaixo da porta.
- `game/tools_dev/probe_steps_t429.gd`: sonda do encaixe; `tools/capture_t429.py`: capturas antes/depois.

## Economia nova (T-434)

- `game/scripts/economy/`: regras da economia (funções sem nó de tela), que o servidor pode reaproveitar. Arquivos: `economy.gd`, `economy_flags.gd`, `economy_params.gd`, `fuel_tank.gd`, `repair_queue.gd`, `time_provider.gd`, `clock_guard.gd`, `eco_game.gd` (ponte com o jogo), `ad_provider.gd` e `gem_provider.gd` (stubs dos ganchos).
- `game/scripts/ui/eco/`: telas da economia nova (`eco_ui.gd`, `eco_repair_sheet.gd`, `eco_countdown.gd`).
- `game/data/economy/`: `flags.tres` (os 6 interruptores, todos desligados), `params.tres` (números da economia nova, aprovada), `params_atual.tres` (números de antes da T-434, guardados para comparar e voltar atrás).
