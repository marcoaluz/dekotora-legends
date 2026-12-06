---
name: godot-dekotora
description: Use SEMPRE que for escrever, alterar, rodar, testar, exportar ou depurar qualquer coisa do projeto Godot do Chrome Dynasty: Truck Dekotora (pasta game/) — GDScript, cenas .tscn, recursos .tres, testes, build Android/Windows/servidor headless, rede ENet. Traz os comandos testados no Godot 4.7.1, armadilhas do GDScript 4 e as regras de arquitetura do projeto.
---

# Godot 4.7 no Chrome Dynasty: Truck Dekotora (pasta dekotora-legends)

Leia também `docs/ARQUITETURA.md` (estrutura) e `CLAUDE.md` (regras). Esta skill é o "como".

## Comandos (testados no Godot 4.7.1, rodar na raiz do projeto)

| Para | Comando |
| --- | --- |
| Importar recursos e registrar `class_name` novos | `godot --headless --path game --import` |
| Abrir e fechar (pega erros de cena/autoload) | `godot --headless --path game --quit-after 30` |
| Rodar os testes | `godot --headless --path game -s res://tests/run_tests.gd` (código de saída 0 = passou) |
| Checar a sintaxe de um script | `godot --headless --path game --check-only -s res://scripts/x.gd` |
| Rodar como servidor | `godot --headless --path game -- --server` |
| Exportar | `godot --headless --path game --export-release "Windows" ../builds/dekotora.exe` |
| Exportar Android | `--export-debug "Android" ../builds/dekotora.apk` (precisa do SDK/JDK configurados no editor) |

- **Depois de criar um `class_name` novo, rode `--import`**; sem isso, outros scripts não enxergam a classe no modo sem tela.
- Leia a saída procurando `SCRIPT ERROR`, `Parse Error`, `ERROR:`. Os avisos de importação são normais.
- Argumentos depois de `--` chegam em `OS.get_cmdline_user_args()` (confirmado: `["--server"]`).
- No modo sem tela, `DisplayServer.get_name() == "headless"`.

## Testes

- Executor pronto: `game/tests/run_tests.gd`; base `TestCase` em `game/tests/test_case.gd`.
- Um arquivo por sistema: `game/tests/test_<sistema>.gd`, `extends TestCase`, funções `test_*()`.
- Asserções: `check(cond, msg)`, `check_eq(a, b, msg)`, `check_near(a, b, tol, msg)`.
- Teste a **simulação** (`scripts/sim/`) sempre: ela é código puro e roda sem tela.

## Regras de arquitetura (não negociáveis)

1. `scripts/sim/` **não** usa `Input`, `Node2D/Sprite2D`, `AudioStreamPlayer`, `get_tree()` nem `_process`.
   São classes `RefCounted` com `step(dt: float)`. Passo fixo de 1/30 s.
2. A apresentação lê o estado da simulação e interpola para 60 FPS.
3. Dados de jogo em `Resource` (`.tres`) em `game/data/`; nada de números de equilíbrio soltos no código.
4. Tipagem estática em tudo. Sinais para comunicar sistemas.

## GDScript 4: armadilhas comuns (não use sintaxe do Godot 3)

| Godot 3 (errado) | Godot 4 (certo) |
| --- | --- |
| `yield(obj, "sinal")` | `await obj.sinal` |
| `export var x = 1` | `@export var x: int = 1` |
| `onready var n = $No` | `@onready var n: Node = $No` |
| `connect("sinal", self, "_metodo")` | `sinal.connect(_metodo)` |
| `instance()` | `instantiate()` |
| `Tween.new()` + `add_child` | `create_tween()` |
| `rand_range(a, b)` | `randf_range(a, b)` |
| `PoolStringArray` | `PackedStringArray` |
| `KinematicBody2D` / `move_and_slide(vel)` | `CharacterBody2D` / `velocity = ...; move_and_slide()` |
| `remote func` / `rpc_id` antigo | `@rpc("any_peer", "unreliable")` + `metodo.rpc_id(id, ...)` |

- Arrays tipados: `var xs: Array[float] = []`. Dicionários tipados existem no 4.4+: `Dictionary[String, int]`.
- Divisão inteira: `5 / 2 == 2`; use `5.0 / 2.0`.
- `@tool` só quando o Marco pedir algo que rode no editor.

## Editando `.tscn` e `.tres` à mão

- Prefira criar cenas **por código** em scripts quando forem simples; para cenas novas, gere o arquivo mínimo:
  ```
  [gd_scene format=3]

  [node name="Raiz" type="Node2D"]
  ```
- Ao referenciar arquivos, use `[ext_resource type="Script" path="res://..." id="1_x"]` e não invente `uid`;
  o Godot cria os `uid` na próxima importação. Depois de editar à mão, rode `--import` e `--quit-after`.
- Nunca edite `game/.godot/` (cache).

## Pixel art e tela

- Base 480×270, `stretch/mode = viewport`, `scale_mode = integer`, filtro padrão Nearest (já no `project.godot`).
- Sprites sempre em posições inteiras (`position.round()`) para não tremer.
- Renderizador Compatibility: sem compute shaders. Para o brilho das luzes, use as camadas `*_glow` com
  `CanvasItemMaterial` em modo aditivo; teste antes de depender de efeitos de `WorldEnvironment`.
- Estrada pseudo-3D: desenhe com poucos nós (um `_draw()` ou uma malha); medir FPS no celular desde cedo.

## Retratos sem fundo (T-393)

- Retrato de personagem é PNG com transparência (sem o fundo cinza da Meshy). Atrás dele, use **sempre**
  `PortraitBack.make(pic, PortraitBack.Look.LACQUER)` ou `PortraitBack.Look.NIGHT` (`game/scripts/ui/components/portrait_back.gd`).
  O `pic` vira o quadro (usa o `custom_minimum_size` dele); o componente põe a luz de estúdio atrás e a imagem por cima, cortada no quadro. Sem ele, o busto flutua na caixa.
- Usos atuais: `stage_card` (LACQUER), `reaction_box` (LACQUER), `protagonist_picker` (NIGHT), `mechanic_talk_box` (NIGHT), `creator/rival_list_view` (luz LACQUER).
- Miniatura só do rosto: `StageCard.face_crop(t)` (`game/scripts/ui/components/stage_card.gd`) recorta o quadrado do rosto (x 22%..78%, y 6%..50% da altura).
- Teste: `-- --only=t393` (`tests/test_portrait_alpha_t393.gd`). Capturas: `bash tools/capture_t393.sh`.

## Rede (Fase 6)

- `ENetMultiplayerPeer.create_server(porta, max_clientes)` / `create_client(ip, porta)` (confirmados no 4.7.1);
  depois `multiplayer.multiplayer_peer = peer`.
- Comandos do cliente: RPC `unreliable` a 30/s. Snapshots do servidor: `unreliable_ordered` a 20/s.
  Eventos importantes (peça quebrou, fim da corrida): `reliable`.
- **Não há SQLite embutido** no Godot (confirmado). Perfis: um JSON por jogador em `user://profiles/`,
  gravando num arquivo temporário e renomeando (escrita atômica).
- Teste local: um processo `-- --server` + dois clientes no mesmo PC.

## Verificar SEMPRE antes de entregar

1. `--import` (se criou `class_name`) → testes → `--quit-after 30` sem `ERROR`.
2. Explique ao Marco onde clicar no editor e o que ele deve ver.
3. Se mexeu em algo visual, peça uma captura de tela ou gere uma build para o celular.

## Capturas de tela (depuração)

- Corrida: `--burst=S` grava 2 quadros seguidos (junto com `--shots=PASTA` e `--cam=...`); garagem: `--shot-pair` grava o par junto com `--shot=ARQ.png`, que também gera `ARQ_2.png`.

## Curvas e faixa (T-132)

- A regra da curva fica em `game/scripts/sim/curve_grip.gd`, usada pelo `TruckSim`. Vale igual para jogador, bots, servidor e predição do cliente.
- O giro do corpo vem de `TruckSim.body_yaw()` e `TrafficSim.body_yaw(c)`, aplicado em `TrackPath.vehicle_transform(z, x, length, body_yaw, roll)` com pivô no eixo traseiro.
- Medidor de faixa: `godot --headless --path game -s res://tools_dev/measure_lane_following.gd` (imprime desvio máximo e % de corpo torto por rota).
- Capturas de cima: `-- --route=kanto_3_mountain --time=day --cam=top --nohud --autoplay --start=300 --start-speed=21 --snap-every=2 --shots=PASTA`.
  - `--cam=high` para 75 m; `--cam=side` para alta de lado; `--demo=lanes` para troca de faixa.

## Capturas de telas (T-138)

- Todas as telas de uma vez: `bash tools/ui_shots.sh 960x540 PASTA [tela...]` (na raiz do projeto). Sem lista de telas, tira todas. Cada tela abre uma janela, por isso não funciona com `--headless`.
- Para 2400x1080 use `1200x540`: a janela não cabe no monitor, mas o layout é o mesmo (só muda a nitidez).
- Gancho `--shot=` de qualquer tela: chame `DebugShot.arm(self)` no `_ready()` da tela (ex.: `scripts/ui/main_menu.gd`). Sem `--shot=` não faz nada.
- Em Control criado já dentro da árvore, use `set_anchors_and_offsets_preset(PRESET_FULL_RECT)`, não `set_anchors_preset`.
- Toda chave nova de texto precisa entrar em `game/data/i18n/pt-BR.json` **e** em `game/data/i18n/en.json` (inglês, T-309).
  `tests/test_i18n_keys.gd` acusa chave usada no código sem texto; `tests/test_i18n_t309.gd` acusa chave só num dos dois,
  `%d/%s` diferente entre eles e qualquer kanji/kana na interface (pt, en, legendas, telas montadas nos dois idiomas,
  literais em `scripts/ui/`; exceções do MUNDO em `WORLD_EXCEPTIONS`: `ui/menu_bg/` e o selo 爆走 do logo).
- Idioma (T-309): `Settings.language` ("pt-BR" | "en", `Settings.set_language`), Opções > Controles > Idioma; capturas
  `-- --lang=en`. `Tr.t` cai no português se faltar a chave em inglês; `Tr.yen` = "12.345 ¥" / "¥12,345". Legenda das falas
  `Settings.voice_subs` 0/1 pt/2 en (`VoiceBank.text()["en"]`, de `data/voices/subtitles_en.json`); nome do rival na tela =
  `RivalDef.shown_name(rv)` (i18n `rival.<id>.name`). Os testes rodam sempre em pt-BR (`run_tests.gd`).
- Japonês SÓ no mundo do jogo (placas, letreiros, caminhões, pátio 3D do menu). Interface: ícone ou texto pt/en no lugar.
  Prints das telas nos dois idiomas: `bash tools/capture_t309.sh [PASTA] [telas]`.

## Eventos de pista (T-139)

- Flags da corrida (`scripts/road3d/race_demo.gd`):
  - `--event=TIPO:FAIXAS@Z+COMPRIMENTO` força um evento no lugar dos da rota (pode repetir). Ex.: `--event=accident:2-3@900`, `--event=works:3@700+170`, `--event=narrow:1@800`.
  - `--no-events` deixa a pista livre.
  - `--event-seed=N` fixa a semente do sorteio (repete os mesmos eventos).
  - `--hide-events-3d` esconde só o visual (`track_events_3d.gd`), para medir o custo de desenho.
  - `--traffic-model=car_jeep` (depuração/capturas): todo carro comum do trânsito vira esse modelo (`traffic_3d.gd`).
- Acidente (T-143): usa `car_police` (viatura, `EventProps.POLICE_MODEL`) e `car_wreck` (carro batido, `EventProps.WRECK_MODEL`). Nenhum dos dois anda no trânsito comum.
- Medidores (headless):
  - `godot --headless --path game -s res://tools_dev/measure_event_times.gd -- --seeds=5 --route=ROTA` (`--seeds` e `--route`).
  - `godot --headless --path game -s res://tools_dev/trace_event.gd -- --route=R --event=... --tseed=N --bot=K` (`--route`, `--event`, `--tseed`, `--bot`, `--seed`, `--from`, `--to`).
- `tools_dev/make_event_atlas.gd` precisa de janela: rode sem `--headless`.
- Todos leem o mesmo intervalo, `TrackEvents.interval(ev, zz)` em `scripts/sim/track_events.gd`. Assim a simulação, os medidores e o visual (`event_props.gd`) ficam iguais.

## Batidas, freada e buzina (T-141/T-144)

- Força das batidas na sim (`sim/collision.gd`, `sim/thrown_car.gd`): empurrão de faixa entre caminhões e carro do trânsito arremessado; o estado do carro (`out_t`, `yaw`, `y`...) vai no snapshot (giro s16 + altura u8). Teste: `tests/test_impacts.gd`.
- Efeitos só na apresentação (`road3d/impact_fx.gd`, `road3d/brake_fx.gd`), todos atrás de `Settings.fx_impact` e cortados por `Settings.quality`. Shader novo de efeito: aqueça no 1º quadro (`warmup`, desenhado embaixo do asfalto) para não soluçar na 1ª batida.
- Efeito que sai do nariz do caminhão: a câmera atrás do baú não vê. Prenda as faíscas ao caminhão (`local_coords`) e jogue pedaços para cima/lados com o embalo do caminhão.
- Em `--quality=1` a escala 3D é 0,6: risco/partícula com menos de ~0,08 m some. Teste o visual com a sonda `tools_dev/fx_probe.gd` (precisa de janela) e na corrida com `--demo=crash|brake`.
- Batida no trânsito custa velocidade (T-152): `Collision.penalty_fraction` + tranco `TruckSim.jolt_t` (acelerador sem efeito; testar o estado com `jolted()`). Estado novo que a predição do cliente usa vai no snapshot EM TICKS (não em centésimos), senão cliente e servidor discordam por 1 tick. Teste: `tests/test_traffic_penalty.gd`; erro de predição online: linha `PRED:` do `tools/net_test.sh`.
- **Armadilha (T-185)**: `CPUParticles3D` com material em billboard (`BILLBOARD_PARTICLES`/`ENABLED`) precisa de
  `billboard_keep_scale = true`. Sem isso a escala de cada partícula é ignorada e as que ainda não nasceram (escala 0,
  cor padrão preta) aparecem em tamanho cheio no emissor: disco preto parado na pista depois de uma freada curta.
- `--fps-log` mostra `max N no periodo` (pico de chamadas de desenho, ex.: na batida) e `PICO:` para quadros acima de 50 ms; `--no-impact-fx` compara sem os efeitos.

## Kit de beira de estrada (T-146)

- `--no-kit` desliga o kit (`road3d/roadside_kit.gd`) e volta às caixas antigas (vigas dos pórticos, placas, barreiras). Use para comparar antes/depois.
- Capturas: `GODOT=... bash tools/capture_t146.sh PASTA [--no-kit]` (3 rotas, dia e noite; grava `PASTA/<rota>_<cena>_<hora>/t01.png`).
- Custo: `tools/measure_roadside_spot.sh` mede o MESMO quadro com e sem kit (FPS médio, modo médio, eventos com semente fixa).
- `MeshBatch` (`road3d/mesh_batch.gd`) junta peças diferentes num único nó por bloco e material: uma chamada de desenho por material e bloco visível. Diferente do MultiMesh, aceita modelos diferentes.
- `GlbMesh` (`road3d/glb_mesh.gd`) mantém as tangentes do .glb (mapa de normais funciona).
- As artes dos outdoors saem de `godot --path game -s res://tools_dev/make_billboard_art.gd`. Precisa de janela: rode sem `--headless`.

## Trechos de 2 faixas (T-153)

- Dados (`scripts/data/route_def.gd`):
  - `RouteDef.lane_sections`: `{start, end, lanes: 2, taper, look}` em metros ao longo da pista. A faixa que acaba é sempre a da DIREITA. `look` (`tunnel` | `bridge` | `old_viaduct`) só muda o visual.
  - `RouteDef.bridges`: lista de `Vector2` (início m, comprimento m), só visual (pilares, guarda-corpo).
- Simulação (`scripts/sim/lane_sections.gd`):
  - Os trechos entram na lista de eventos como `TrackEvents.Kind.SECTION`.
  - O setter de `Track.events` sempre junta os trechos, então `--no-events` e a regra de sala `events: false` não tiram os trechos da pista.
  - `Track.lanes_at(z)` devolve 2 onde a faixa da direita está fechada, senão 3.
- Visual: lê `LaneSections.profile(evs, z)`, que devolve um `Vector3` em metros: x = mureta esquerda, y = mureta direita, z = linha de borda da direita (sem trecho: 13, 13, 5,15).
- Flags:
  - `--no-sections` na corrida (depois de `--`): pista sem os trechos, para medir custo.
  - Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=lane_sections` (o filtro é um trecho do nome do arquivo de teste).
- Capturas: `bash tools/capture_t153.sh PASTA [filtro]` (na raiz do projeto, Git Bash). O filtro é um trecho do nome (ex.: `coast`, `tunel`, `night`; `all` = tudo). Grava `PASTA/<rota>_<cena>_<hora>/t01.png`. O script já converte caminho relativo em absoluto, porque o jogo roda com `--path game`. `GODOT=...` troca o executável do Godot.
- Setup online: leva `lane_sections` (protocolo 5, `scripts/net/protocol.gd`). O cliente usa a pista do servidor.

## Ferrovia (T-154)

- Flags da corrida (depois de `--`):
  - `--no-rail` tira a ferrovia (`road3d/rail_kit.gd` lê a flag). Use para comparar antes/depois.
  - `--train=freight|lrt` força o tipo de trem (carga ou bonde amarelo) em `road3d/railway_3d.gd` / `rail_traffic.gd`.
  - `--train-dir=same|opposite` força o sentido do trem (mesmo sentido do caminhão ou contrário).
- Capturas: `GODOT=... bash tools/capture_t154.sh PASTA [cenas]` (na raiz do projeto, Git Bash). Sem lista de cenas, tira todas.
  Cenas: `litoral_trem litoral_boca cidade_trem cidade_cruzamento montanha_cruzamento montanha_boca montanha_trem`.
  Para comparar: `CAPTURE_EXTRA="--no-rail" bash tools/capture_t154.sh PASTA`. As capturas de referência estão em `docs/capturas_t154/`.
- Custo: `GODOT=... bash tools/measure_railway.sh` mede o modo médio nas 3 rotas, com e sem `--no-rail`.
- Onde ficam as linhas: `game/scripts/road3d/railway_layout.gd` (um trecho `match` por rota). Se mudar trechos de 2 faixas da T-153
  ou túneis, ajuste ali. O teste `tests/test_railway.gd` avisa se a linha invadir a pista, um túnel ou um trecho de 2 faixas.
  Na cidade a linha é elevada a 40 m e o teste ignora os trechos estreitos de lá.
- A ferrovia é só visual (sem sim nem rede): cada jogador vê os próprios trens.

## Acabamento (T-155)

- Mural aceso à noite (`game/scripts/truck/mural_glow.gd`, classe `MuralGlow`):
  - A força vem da hora do dia, `TimeOfDay.mural_glow` (em `game/data/time/*.tres`): dia `0.0` (nada muda), entardecer `0.4`.
    `night.tres` não traz a chave, então a noite usa o padrão `0.8` de `scripts/data/time_of_day.gd`.
  - Dentro de túnel o mural usa no mínimo `MuralGlow.TUNNEL` (0,75), mesmo de dia (`race_scene_3d.gd`).
  - A corrida chama `TruckNode.set_mural_glow(energia)` ao criar cada caminhão e de novo só quando a força muda (entrada/saída de túnel, em `_update_truck_lights` de `race_scene_3d.gd`).
  - A emissão fica **sempre ligada** no material (`MuralGlow.setup`); só a força muda (`set_level`). Não ligue/desligue a emissão no meio da corrida: isso recompila o shader e dá soluço.
  - Teste: `game/tests/test_mural_glow.gd`.
- Armadilha: `Tunnel3D._arch_of(t)` (`scripts/road3d/tunnel_3d.gd`) precisa ir do pé esquerdo ao topo e descer até o pé direito, sem repetir o topo e com x só crescendo. Se o perfil começar no topo, a boca fica fechada e uma chapa atravessa o túnel. Coberto por `tests/test_tunnel_portals.gd`.
- Capturas (precisam de janela, então não use `--headless`): `bash tools/capture_t155.sh PASTA [mural|ficha|batido|tunel]` (na raiz do projeto, Git Bash). Sem grupo, tira todos. Use caminho absoluto para PASTA. `GODOT=...` troca o executável.
- Folha lado a lado (funciona sem tela), sempre com caminho absoluto em `--out` e nos PNGs:
  `godot --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out=ABS.png A.png B.png ...`
  Opções `--cols=2` e `--w=640`. Ordem: esquerda para a direita, de cima para baixo (antes, depois, antes, depois...).

## Som do motor por escapamento e buzinas (T-173)

- Quem escolhe os arquivos: `scripts/audio/engine_sounds.gd` (`EngineSounds.spec(engine, turbo, exhaust)` /
  `from_descriptor(desc)` devolve um Dictionary; `EngineAudio.setup_spec(spec, jake)` toca). O mapa escapamento → perfil é
  dado: `ExhaustDef.sound_profile` em `data/engines/exh_*.tres` ("" = loops do motor, 4 camadas). Perfil = 3 loops
  `<perfil>_idle/_mid/_high` + `<perfil>_turbo_whine` + `<perfil>_blowoff` em `assets/audio/engines/`. Arquivo faltando =
  volta ao som antigo.
- Nome de som que contém `_idle`, `_mid`, `_high`, `_whine`, `_loop`... vira loop no `AudioBus` (`LOOP_HINTS`): "pssh" e
  buzinas não podem ter esses pedaços no nome.
- Buzinas: `scripts/audio/horn_catalog.gd` (ids, musical ou sustentada, janela de loop medida). Perfil `horn` ("" =
  automática = a da peça); `GameState.installed_horn()/set_horn()`; ação online `set_horn`; descritor `horn` (protocolo 7).
- Garagem: `ui/garage_horns.gd` (seção BUZINA e botão OUVIR); prévia = `audio/sound_preview.gd` (nó filho do `AudioBus`).
- Rivais offline: `EngineSounds.rival_loadout(seed)` / `HornCatalog.rival_horn(seed)` (só som). `EngineAudio.synth_boost`
  inventa o boost de quem não tem turbo na sim.
- Medir som sem ouvir: Blender lê MP3 (`aud.Sound(path).data()` dá numpy) → duração, volume, envelope (ver LOG da T-173).
- Testes `tests/test_engine_sounds.gd`; ferramenta `-- --cycle-profiles` em `scenes/tools/engine_audio_test.tscn`;
  `tools/net_test.sh` imprime `SOM_REDE:` (`HORN=`/`EXH=`).
- Em script de áudio, pegue o `AudioBus` por `(Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")`
  quando o nó pode estar fora da árvore (testes): `get_node("/root/...")` falha fora dela.

## Abertura do duelo (T-156, refeita na T-204)

- Flags da corrida (depois de `--`):
  - `--intro=full|short|none` força a versão: `full` = cena cheia (5 s + 3 s de contagem = 8 s), `short` = só a contagem (3 s), `none` = nenhuma.
  - `--no-intro` tira a abertura. `--start=` e `--demo=` também desligam a abertura, de propósito.
  - `--reduce-flash` liga "Reduzir clarões" sem gravar (`Settings.fx_reduce_flash`).
- Linha do tempo e curvas PURAS em `road3d/duel_plan.gd` (`PHASES`, `flash_alpha`, `soft_alpha`, `bolt_state`, `title_state`,
  `bands_in`, `guard_in`, `black_alpha`); movimentos dos caminhões e câmera em `duel_shots.gd` (`truck_pose`, `studio_view`),
  tudo função do relógio da abertura (online todos veem o mesmo instante). Estúdio `duel_stage.gd`, névoa `duel_fog.gd`,
  controle/sons/prints `duel_intro.gd`, desenho `ui/duel_band.gd` + `ui/duel_bolt.gd`.
- Mudou a duração? `DuelPlan.total_seconds` alimenta o servidor (`room.gd`, `countdown_total`): suba `Protocol.VERSION` e gere o APK.
- Arte: `godot --path game -s res://tools_dev/make_duel_art.gd [-- --only=raijin,fujin,title,aura,fog]` (precisa de janela).
  Kit 2D em `tools_dev/duel_art_kit.gd`: formas = união de círculos (`Geometry2D.merge_polygons`, polígono sempre simples),
  `part()` = contorno + base + meia-lua de sombra (a peça menos ela mesma deslocada) + meia-lua de luz. Depois de gerar:
  `--import` e conferir no `.import` `compress/mode=2` + `mipmaps/generate=true` (o título fica `mode=0`).
- **Armadilha (fundo de cor)**: no Compatibility o `Environment` com `BG_COLOR` e `sky` atribuído desenha o CÉU no fundo
  (a cor é ignorada). No estúdio o céu é quase preto e é ele o fundo (`BG_SKY`), igual nos dois renderizadores.
- **Armadilha (FogVolume)**: câmera DENTRO da caixa de névoa volumétrica = tela inteira roxa. Mantenha o topo da caixa abaixo
  da lente e o fim antes da câmera da arrancada.
- A câmera recebe o `Environment` do estúdio, `far` 160 m e `attributes = null` (a profundidade de campo do Ultra borrava os
  guardiões); o sol da rota (`race_scene._sun`) apaga. Tudo volta em `_leave_studio` (fim ou pular). Teste: `test_duel_scene_flow.gd`.
- Prints de cada etapa (janela, `--fixed-fps 60`): `GODOT=... bash tools/capture_t204.sh PASTA [pc_ultra pc_media cel reduzido dia]`
  (grava `abertura_00.50s_1.png` ... `abertura_07.50s_1.png`, instantes em `DuelPlan.SHOT_TIMES`/`COUNT_SHOT_TIMES`) e folhas
  `bash tools/sheet_t204.sh PASTA`. Vídeo com som: Movie Maker `--write-movie ABS.avi --fixed-fps 30 --quit-after 275`.
- Custo: `GODOT=... bash tools/measure_t156.sh` (linhas `[abertura <fase>] FPS medio`). Duelo sem tela: `tools_dev/measure_duel.gd`.
- Regras de jogo: a campanha é **1 contra 1**. A corrida rápida é 4 caminhões com a versão curta. A revanche é curta.
- Online: 2 jogadores = versão cheia; **3–4 jogadores = "comboio"**: versão curta e trânsito um nível mais leve.
- **Protocolo 9** (`VERSION` em `scripts/net/protocol.gd`): o setup leva `intro` e `countdown_total` (8 s na cheia). Cada cliente
  toca a abertura pelo **relógio comum** do servidor (`DuelPlan.online_elapsed`); som que já passou (>0,3 s) não toca.
- Testes que montam a corrida de verdade (`race3d.tscn`) usam `const IN_TREE := true` no topo do arquivo.
- Texto que cresce na tela: fonte de tamanho **fixo** escalada com `draw_set_transform` (cada tamanho novo cria cache de
  textura). Nome do piloto: o maior de `DuelBand.NAME_SIZES` que couber. O título 対決 é textura (escala sem custo).

## Listas com rolagem no celular (T-165)

- Use **`TouchScroll.new()`** (`scripts/ui/components/touch_scroll.gd`), nunca `ScrollContainer.new()`, em listas de botões/cartões.
  No 4.7 o `ScrollContainer` rola pelo toque via clique de mouse emulado; filhos com `mouse_filter = STOP` (botões, painéis) seguram o evento
  e a lista não rola. O `TouchScroll` põe os descendentes em PASS (também os criados depois) e usa zona morta de 10 unidades.
- Teste de toque sem tela: `tests/test_touch_scroll.gd` (manda o mouse emulado com `device = InputEvent.DEVICE_ID_EMULATION` e depois o
  `InputEventScreenTouch/ScreenDrag`, via `root.push_input(ev, true)`; chame `get_minimum_size()` + `NOTIFICATION_SORT_CHILDREN` para montar o layout
  no mesmo quadro). Clique de mouse "real" (device 0) não chega aos botões no modo sem tela; teste mouse na janela.
- **T-177: o arraste é do próprio `TouchScroll`** (`_gui_input` fica com o botão esquerdo, o movimento e a roda; o arraste nativo do
  `ScrollContainer` nunca começa). Motivo: o nativo ficava preso em "arrastando" quando o botão clicado redesenhava a lista (a garagem faz isso
  em todo clique: o botão sai da árvore e o "soltar" morre junto) e a lista passava a seguir a seta do mouse sem botão. Regras:
  só rola com o botão/dedo apertado (`button_mask`), embalo ao soltar, roda rola 1/8 da altura e não vaza para a câmera 3D.
- Cartão que vira toque (`GaragePreviewUi.make_tappable`): só conta se `TouchScroll.of(card).scrolling()` for falso. Não use
  `Input.is_mouse_button_pressed` sozinho para separar clique de teclado: nos testes (`push_input`) o `Input` não sabe do clique.
- Testes: `tests/test_touch_scroll_mouse.gd` (PC, roda, arraste, lista que se redesenha no clique) e `tests/test_garage_deco_nav.gd`
  (garagem de verdade; `_settle()` força o layout dos containers no mesmo quadro).
- Garagem > DECORAÇÃO tem seções (`GarageDecoNav`, `ui/garage_deco_nav.gd`): barra fixa PEÇAS / PINTURA / LUZES / ADESIVOS fora da rolagem;
  encaixes em 2 colunas por lugar (frente, teto, laterais, traseira). Encaixe novo precisa entrar em `GarageDecoNav.AREAS` (o teste acusa).
  Captura de uma seção: `--deco=parts|paint|lights|decals`.
## Seta / pisca (T-170)

- "Seta" no jogo = o pisca da troca de faixa (`TruckSim.signal_dir`, 1º toque liga, 2º troca). Não existe outro pisca.
- Ritmo único: `SignalBlink` (`scripts/truck/signal_blink.gd`, 0,33 s aceso/apagado, começa aceso). Quem mostra ou toca
  a seta (TruckNode, RaceHud, TurnSignalAudio) tem a sua instância e chama `update(signal_dir, SignalBlink.now())`
  todo quadro; assim lâmpada, HUD e som andam juntos. Não use `Time.get_ticks_msec() / N % 2` para piscar a seta.
- Som sincronizado com algo visual: toque um arquivo curto em cada borda (acende/apaga) em vez de um loop gerado,
  cujo ritmo não bate. O clique da alavanca vem da borda de `TruckSim.tap_prev` (igual offline e online); contadores
  como `lane_changes` podem contar duas vezes no cliente online (a reconciliação reaplica comandos).
- Teste: `tests/test_turn_signal.gd` (`TurnSignalAudio.step(...)` com o relógio da simulação; fora da árvore só conta).
- Nos testes, o `_ready` do AudioBus ainda não rodou: o barramento "SFX" pode não existir (o `bus` volta "Master").

## Garagem: chão do palco e prévia (T-171)

- A origem do `TruckNode` é o chão da pista (pneu em y = 0 em todos os .glb). Em cenário com piso elevado (plataforma da
  garagem, 0,10 m), suba o caminhão pelo topo da malha: `TruckGround.top_of(cenario, "turntable")` e
  `TruckGround.wheel_bottom(modelo)` (`scripts/truck/truck_ground.gd`). O `GarageStage` já faz (`floor_y`). Conferir:
  `tools_dev/measure_wheel_ground.gd`.
- Prévia de peça/cor: estado em `GaragePreview` (nunca no perfil), o palco monta com `preview.loadout(gs)` /
  `preview.paint(gs)`. Mudança de encaixe/aba chama `preview.clear()`; `preview.settle(gs)` em todo redesenho encerra a
  prévia que virou realidade. Cartão tocável: `GaragePreviewUi.make_tappable` (só clique de mouse conta, o toque do
  Android chega como mouse emulado; soltar a até 12 unidades = toque, senão era rolagem; foco por teclado = prévia).
- Para não perder o foco do teclado, atualize a prévia sem redesenhar as listas (`_show_preview` na `garage_screen.gd`).
- Depuração: `-- --demo --noparts --preview=ID`, `--preview-paint=#hex`, `--fame=N`. Teste: `tests/test_garage_preview.gd`.
## Peças deluxe e brilho que acompanha dia/noite (T-172)

- `AccessoryGlow` (`scripts/truck/accessory_glow.gd`), um por caminhão (`TruckNode.glow`): materiais `glow_*` viram shader aditivo (mancha calculada pela UV, cor da 1ª lâmpada `lamp_*` da peça) e `acrylic_*` só mudam a força da emissão. A força vem de `TruckNode.set_lights_on` (1 noite/túnel, 0,4 prévia de dia, 0,12 apagado). Chame `glow.apply(n)` DEPOIS da variante e ANTES do `LightPatterns` (que tira o nome dos materiais `lamp_*`).
- Peças só desse lote: `tier = "deluxe"` no catálogo; visualizador `scenes/tools/accessory_viewer.tscn -- --cat=deluxe [--day] [--shot=ARQ.png]` ([N] liga/desliga as luzes).
- `tools_dev/gen_data.gd -- --only=id1,id2` grava só essas peças. **Sem `--only` regrava as rotas e apaga `lane_sections`/`bridges` (T-153).**
- Capturas `GODOT=... bash tools/capture_t172.sh PASTA_ABS [garagem|corrida]`; custo `bash tools/measure_t172.sh`.

## Cenário T-169/T-164 (montanhas, mar, árvores, viaduto, semáforos)

- Flags da corrida (depois de `--`), para comparar antes/depois:
  - `--no-backdrop`: volta aos cones de montanha e ao mar antigo (`road3d/backdrop_kit.gd`).
  - `--no-pontes-kit`: volta ao visual antigo das pontes (pilares de caixa, guard-rail de lâmina, sem postes); também desliga o viaduto e os postes (`road3d/pontes_kit.gd`).
  - `--no-poles`: tira só os postes de energia e os fios (`road3d/pontes_kit.gd`, `road3d/power_lines_3d.gd`).
  - `--no-overpass`: tira só o viaduto que cruza por cima (`road3d/overpass_3d.gd`).
  - `--no-lane-signals`: tira os semáforos de faixa dos túneis (`road3d/tunnel_signals_3d.gd`).
- T-179: as montanhas ficam a 1–6 km; a câmera da corrida vê até `BackdropKit.CAMERA_FAR` (8 km; `--view-far=900` volta ao antigo) e o shader delas usa neblina própria (`fog_disabled`). Conferir o que o jogador vê de verdade (câmera de jogo, hora da rota, modo médio): `bash tools/capture_t179.sh PASTA` + `bash tools/sheet_t179.sh ANTES DEPOIS`. Capturas com `--cam` fixa e `--time` forçado (capture_t169) escondem problemas da corrida normal.
- Onde configurar viadutos: `OverpassLayout.for_route(route_id)` em `game/scripts/road3d/overpass_layout.gd`. Devolve `[{z, angle}]` por rota (90 = perpendicular à pista). Hoje: `kanto_2_viaduct` (z 2050, 76°) e `kanto_3_mountain` (z 2580, 70°). O vão mínimo é a constante `CLEAR` (7,6 m).
- Achar trecho reto para um viaduto novo: `godot --headless --path game -s res://tools_dev/find_overpass_spots.gd` (lista os z retos de cada rota).
- Conferir um viaduto: `godot --headless --path game -s res://tools_dev/probe_overpass.gd -- --route=kanto_2_viaduct` (distância até a pista e vão livre a cada 10 m).
- Capturas (precisam de janela, sem `--headless`): `GODOT=... bash tools/capture_t169.sh PASTA [FILTRO] [extras]`. FILTRO é um trecho do nome (ex.: `montanha`, `arvore`, `night`); `all` = tudo. Antes: `bash tools/capture_t169.sh PASTA_ANTES all --no-backdrop --no-pontes-kit`.
- Custo: `GODOT=... bash tools/measure_t169.sh [QUADROS] [day|night]` (padrão 1500 quadros, noite). Comparar: `MEASURE_EXTRA="--no-backdrop --no-pontes-kit --no-lane-signals" bash tools/measure_t169.sh`.
- T-583: o mar do Litoral é um plano fixo em y = -1,2 (CityBuilder._add_ground) e não acompanha a pista; ao mexer em `hill` de qualquer rota rode `godot --headless --path game -s res://tools_dev/probe_water_t583.gd` (pista x água em toda fase/frete), `-s res://tools_dev/probe_coast_time_t583.gd` (bot x calibrado) e o teste `-- --only=road_above_water`.

## Câmera livre / explorador (T-181)

- Código em `game/scripts/debug/` (`Freecam`, `FreecamMath`, `FreecamPicker`, `FreecamOverlay`, `FreecamTouch`). A corrida cria com
  `Freecam.attach(...)` (null online ou sem permissão) e congela com `if ... _freecam.active: return` no `_process`.
- Liga: `-- --freecam`, F1, ou botão CÂMERA LIVRE da pausa. Permissão: `FreecamMath.allowed(online, debug, Settings.explorer_mode, flag)`.
- Mira = raio contra triângulos (`TriangleMesh.intersect_ray`), sem física. Malha nova copiada de um .glb: ponha
  `out.resource_name = path` para a mira mostrar o arquivo (`GlbMesh.source_of`).
- **Armadilha (headless)**: sem tela o `MultiMesh` não guarda a posição de cada cópia (`get_instance_transform` volta identidade,
  `get_aabb` vazio). Teste com a posição do próprio nó ou numa janela.
- **Armadilha (headless, T-427)**: no `--headless` (renderizador dummy), `MultiMesh.get_instance_transform` devolve identidade, `MultiMesh.buffer` vem vazio e `VisualInstance3D.get_aabb()` pode ser lento ou vazio. Para medir o que existe na cena use execução com janela (ex.: `--meshy-check` da T-427), ou `Mesh.get_aabb()` com cache e o meta `pieces` do `MeshBatch`.
- Script `-s` que cita classe que usa autoload (Settings, AudioBus) com tipo estático não compila (autoloads ainda não existem):
  use variáveis sem tipo nesses scripts de sonda, ou carregue a cena em tempo de execução.
- Testes: `-- --only=freecam` (`tests/test_freecam.gd`, IN_TREE).

## Carro acidentado (T-183)

- Regra na sim: `sim/wreck.gd` (`Wreck.footprint(c)` = retângulo do corpo GIRADO, pivô no eixo traseiro = `TrackPath.REAR_AXLE`;
  use isso, e não `c.x`/`c.lane`, para saber se um acidentado ocupa uma faixa). `TrafficSim.Car.wrecked`/`crash_t`.
  O que o carro do trânsito enxerga: `sim/traffic_look.gd`. Bots: `BotDriver._obstacle_ahead` marca `"wreck": true`.
- Rect2 é float32: nas contas de carro NORMAL continue usando os floats (`c.z`, `c.length`), senão os números mudam.
- Visual só lê o estado: `road3d/wreck_fx.gd` (pisca no ritmo `SignalBlink`, fumaça por `crash_t`, triângulo quando o
  carro fica parado 0,3 s — a sim anda a 30/s, um quadro parado não basta).
- `--demo=crash --cam=wreck` (câmera no acidentado) e linhas `ACIDENTADO` no console; `tools/capture_t183.sh`;
  `tools_dev/trace_wreck.gd` (sem tela, roda também no código antigo: lê campos novos com `get()`).
- Testes `-- --only=wreck`. Snapshot: 1 byte por carro (protocolo 8).

## Biblioteca de cenário: bosques, LOD, pessoas (T-186)

- Árvores: `road3d/roadside_trees.gd` (`RoadsideTrees.place`, puro, mistura por bioma em `MIX`) + `Roadside3D` desenha. Modelo
  com `<nome>_lod1.glb` ganha 2 MultiMesh por bloco (perto até `TREE_LOD_M` = 140 m, leve até 450). Flags: `--old-trees`,
  `--old-lamps`, `--no-people`, `--no-tree-lod`. Gleditsia nova: `BackdropKit.tree_mesh_of(nome, tod)` (atlas `<nome>_leaves.png`).
- **Armadilha (visibility_range)**: a distância é medida até o CENTRO do AABB do nó. Um MultiMesh com cópias espalhadas
  pela rota inteira (ex.: pessoas do pedágio em 150 m + do viaduto em 2.580 m) tem centro no meio da pista e some sempre.
  Um grupo (nó) por lugar.
- **Armadilha (MultiMesh no Compatibility)**: `use_custom_data = true` SEM `use_colors` faz os dados da cópia chegarem
  ao shader como `COLOR` (a cor por vértice some). Ligue `use_colors` e ponha `Color.WHITE` em cada cópia (`PeopleKit.group`).
- Prints da câmera livre sem teclado: `-- --freecam --freecam-tour=PASTA --tour=nome@km,lateral,altura,giro,inclinacao;...`
  (`debug/freecam_tour.gd`; giro positivo = para a esquerda); imprime `TOUR rota pose km draw tri fps`. Script pronto:
  `tools/capture_t186.sh`. Testes `-- --only=scenery_t186`.

## Cenário trecho-piloto (T-188)

- Opção da corrida (depois de `--`): `--t188=off|segment|all` (código em `game/scripts/road3d/scenic_zone.gd`).
  - `all`: **padrão desde a T-192** (etapa 2 aprovada): cenário novo na rota inteira.
  - `segment`: só o antigo trecho-piloto (`ScenicZone.pilot(rota)`), para comparar com os prints da T-188.
  - `off`: volta ao visual antigo em todas as rotas (use para os "antes" das capturas e medições).
- T-192 (rota inteira): prints `bash tools/capture_t192.sh PASTA [day night] [-- extras]` (8 poses por rota: início,
  emendas, túneis, ponte, viaduto antigo, fim, pintura do asfalto), folhas `bash tools/sheet_t192.sh`, custo em 3 pontos
  por rota (média Compatibility x Ultra) `bash tools/measure_t192.sh [QUADROS=3000] [day|night]`
  (`MEASURE_EXTRA="--t188=segment"` = antes; `MEASURE_Q=media` só a média). Testes `-- --only=scenery_t192`.
- **Armadilha (medida)**: na qualidade média o PC passa de 200 FPS; com poucos quadros (`--quit-after 1200`) a corrida
  acaba antes da 1a média de 5 s e não sai nenhuma linha `FPS medio`. Use 3000 quadros.
- **Armadilha (pintura do asfalto)**: as curvas guardam `curve` em float32; `0.9 >= SHARP_CURVE (0.9)` dá falso. Curva
  de 0,9 não ganha "速度落とせ/80" (só as de 1,0 ou mais).
- Árvores por código (T-192): `BackdropKit.FOLIAGE` + `is_card_tree(nome)` decidem quem usa o material de cartões; o
  MultiMesh dessas árvores liga `use_colors` (tom por árvore, `Roadside3D.tree_tint`). Trocar o .glb exige
  `godot --headless --path game --import` antes de rodar o jogo.
- Capturas (precisam de janela, sem `--headless`): `GODOT=... bash tools/capture_t188.sh PASTA [day night] [-- extras]`. Para o "antes": `bash tools/capture_t188.sh PASTA_ANTES day night -- --t188=off`.
- Folhas antes | depois: `bash tools/sheet_t188.sh [PASTA]` (usa `PASTA/antes` e `PASTA/depois`; padrão `docs/capturas_t188`).
- Custo: `GODOT=... bash tools/measure_t188.sh [QUADROS] [day|night]`. Para o "antes": `MEASURE_EXTRA="--t188=off" bash tools/measure_t188.sh [QUADROS] [day|night]`.
- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=scenery_t188` (`tests/test_scenery_t188.gd`).
- Log: ao montar a rota, `scenic_stretch.gd` imprime no console uma linha `SCENIC_T188 <rota> zona=... terreno=... tri cordilheira=... floresta=... predios=...`.
- **Armadilha 1 (MultiMeshInstance3D vazio)**: um `MultiMeshInstance3D` sem `multimesh` (ou com `multimesh.mesh` nulo) quebrava `_print_surface_budget` (`race_scene_3d.gd`). Hoje isso já está protegido; se a contagem de superfícies falhar de novo, confira esse nó primeiro.
- **Armadilha 2 (cores do terreno)**: as cores do shader do terreno (`scenic_shaders.gd`, `TERRAIN`) precisam ser bem escuras, porque as cores são sRGB. A noite também precisa do `night_lift` (uniform do shader, luz de lua), porque o céu noturno é escuro demais para iluminar o terreno.



## PC Forward+ / Ultra e vida do cenário (T-189)

- PC = Forward+ (padrão do 4.7: o editor APAGA `renderer/rendering_method` do `project.godot`; sem a linha = Forward+),
  celular = `rendering_method.mobile="gl_compatibility"`. Tudo que é só Forward+ (SDFGI, SSR, névoa volumétrica, Decal,
  FSR2) passa por `UltraLook.available()` / `UltraLook.active(q)` (`road3d/ultra_look.gd`). Qualidade 3 = Ultra.
- Simular o celular no PC: `godot --path game --rendering-method gl_compatibility ... -- --quality=1 --life=off`.
- Vida do cenário: `road3d/race_life.gd` (atrás de `Settings.fx_life`, desligado no celular por padrão). Nunca entra na
  sim nem na rede. Novo efeito de partícula: pool perto do jogador (`LifeEmitters`), não um emissor por fonte.
- Vento: `LifeWind.apply(roadside)` troca a malha de cada MultiMesh de árvore por uma CÓPIA com shader (o .glb em cache
  fica intacto). Não chame funções de `convert` etc.: `convert` é função global do GDScript (erro de parse).
- `--rain`/`--no-rain`, `--life=on|off`, `--motion-blur` (não gravam). As opções salvas no PC do Marco podem ter chuva
  ligada: nas capturas passe `--no-rain`.
- Captura que às vezes não grava nenhum quadro: rode de novo (o `tools/capture_t189.sh` já tenta 2 vezes).

## Modelos novos de docs/Modelos (T-193)

- Trens: `RailTraffic.make_train(tipo, rng)` sorteia locomotiva (`LOCOS`) e 6–9 vagões (`WAGON_POOL`); comprimento por
  modelo em `RailTraffic.LENS`. Modelo novo de trem precisa entrar em `Trains3D.MODELS` (o teste `railway` acusa).
- Prédios texturizados: `road3d/city_models.gd` (`CityModels`, chamado por `CityBlocks._building`): 1 malha por trecho de
  250 m até `LOD_M` (420 m), depois caixas. `--no-city-models` desliga (também o skyline). Linha `SCENIC_T188 ... modelos_t193=N (tri)`.
- Neon: `NeonSigns` tem 2º atlas (`neon_t193_atlas.png`, filho "NeonT193"); 1 em 3 letreiros, sem número aleatório extra.
- Carro único: `road3d/unique_car.gd` (`UniqueCar.spot_z`, `--no-unique-car`, linha `UNIQUE_T193 rota z=... lateral=...`);
  sonda `godot --headless --path game -s res://tools_dev/probe_unique_t193.gd`.
- Prints: `bash tools/capture_t193.sh PASTA [day night] [-- extras]`; folha dos modelos `tools_dev/model_sheet_t193.gd` (janela).
- Testes `-- --only=scenery_t193`.
- **Armadilha (RoadMesh.sound_wall_at)**: o viaduto da cidade tem muro de som em blocos alternados de 300 m; o que fica
  ao lado, no chão, só aparece da pista onde não há muro.

## Som do motor e do bonde (T-197)

- Motor = **diesel sintetizado** (`tools/synth_truck_audio.py`, numpy do sistema): loops `syn_<voz>_<on|off|jake|open>_<rpm>.wav`
  com chunk `smpl` (o Godot importa já em loop; `AudioBus` também liga o loop de `.wav` sem `smpl` pelo nome). Regras de
  mistura em `audio/diesel_mix.gd` (puras); `EngineAudio` usa o ramo diesel quando o spec tem `"voice"`.
  Camadas diesel são "preguiçosas" (só tocam com peso > 0): teste com `active_layers()` (volume), não `playing`
  (no executor de testes os nós não tocam: "Playback can only happen when a node is inside the scene tree").
- Som antigo (ElevenLabs): `EngineSounds.spec(..., legacy = true)` ou `-- --engine-sound=old`; arquivos sintetizados ausentes = antigo.
- Troca de marcha vista pelo áudio: RPM caindo > 1500 rpm/s com o pé no fundo (sem tocar na sim). Doppler dos rivais/bonde
  é feito à mão (`DieselMix.doppler`, ±6%), não pelo `doppler_tracking` do Godot (cortes de câmera dariam pulos).
- **Gravar o som exato do jogo**: Movie Maker com janela (headless trava): `godot --path game --write-movie X.png
  --fixed-fps 30 CENA -- ...` grava `X.wav` (32 bits estéreo 48 kHz) + um PNG por quadro. Script pronto:
  `tools/render_t197_audio.sh`; análise/espectrograma: `tools/audio_t197_report.py` (Python do sistema).
- O executor de testes não roda o `_ready` dos autoloads: para barramentos novos chame `AudioBus._setup_buses()` no teste.

## Som do motor procedural e análise (T-220)

- Diesel procedural = `audio/diesel_synth.gd` (`DieselSynth`, puro: `render(frames, rpm, load, health)`, conta `fired`/
  `misfires` para teste) + `audio/engine_synth_voice.gd` (`EngineSynthVoice`, AudioStreamGenerator; ressonâncias como
  efeitos do barramento `EngineSynth`, em C++: em GDScript seriam ~1 ms por quadro). Voz = `EngineVoiceDef`
  (`data/audio/voice_<voz>.tres`; sem arquivo = loops). Modo = `EngineSoundMode` (`loops|synth|mix`).
- **Armadilha**: o perfil do PC pode ser o Canter (voz `i4`): para testar o 6 cil. na corrida use
  `--decorated --body=base` (perfil de demonstração). `--synth-log` imprime `ENGINE_SOUND voz=.. modo=..` e `SYNTH_CPU`.
- Gerador só enche dentro da árvore e com janela; nos testes use `DieselSynth` direto. Custo: `tools_dev/bench_engine_synth.gd`.
- Ver o espectro de um WAV sem ouvir: `tools/audio_t220_analyze.py` (loops: fundamental × rpm/20), `tools/audio_t220_compare.py`
  (rampa gravada: fundamental ao longo do tempo e "periodicidade" 200 Hz–4 kHz; 1 = toda explosão igual). Gráficos com
  `tools/audio_plot.py` (fonte 5×7 e PNG só com numpy). Excitação sem os efeitos: `tools_dev/render_engine_synth.gd -- --out=ABS.wav --set=campo:valor`.
- Gravação real → loop: `tools/cut_loops.py` (lê mp3/flac pelo Blender). Saída `rec_<voz>_<on|off>_<rpm>.wav`; o jogo só usa
  quando os 10 existem (`EngineAudio.recordings_complete`).

## Som do motor gravado (T-260)

- T-298: modo padrão = `loops` (o Marco preferiu os sintetizados); `rec` = gravação real (Iveco Daily, CC0), opção.
  `EngineSoundMode.MODES = [rec, loops, synth, mix, old]` (`old` = ElevenLabs no caminhão do jogador: `EngineSounds.player_legacy()`)
  (`scripts/audio/engine_sound_mode.gd`). `EngineAudio.loop_source()` devolve `"rec"` ou `"syn"` (o que está tocando
  de fato; cai para `"syn"` se faltar arquivo `rec_*`).
- Sintetizador (`DieselSynth`/`EngineSynthVoice`) só liga com `synth` ou `mix`. Em `rec` e `loops` ele fica desligado.
- Loops `rec_i4/i6/i6t_*` em `game/assets/audio/engines/`: `python -P tools/rec_engine_t260.py` (fontes:
  `bash tools/fetch_t260_sources.sh`, baixa as gravações CC0 em `audio_src/engine`).
- Prévias sem Godot: `python -P tools/demo_engine_t260.py` → `docs/audio_t260/demo_*_rec.wav` e `demo_*_syn.wav`.
- **Armadilha**: use `python -P` (não `-I`). Com `-I` o Python ignora o numpy instalado pelo usuário e o script quebra.
- **Armadilha**: o YIN (detector de frequência) pula de oitava na marcha lenta dessas gravações. Para o RPM use
  `t260_engine_lib.rpm_track` (`tools/t260_engine_lib.py`), não o YIN direto.
- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=t260` (arquivo `game/tests/test_t260_engine_rec.gd`).

## Chegada "infinita", trem do Marco e serrilhado (T-195)

- **Continuação só visual depois da chegada**: `TrackPath.new(track, ArrivalLayout.runout(rota))` estende a linha
  central ~1 km (`ArrivalLayout.RUNOUT`: reta, curva, reta). `path.track` continua sendo a pista da SIM: quem distribui
  coisas pela rota usa `track.length_m` (nada muda antes da chegada). Quem desenha a continuação usa `path.end_m()`,
  `path.seg_total()` e `path.curve_seg(i)`: RoadMesh, TerrainField/TerrainPatch, ViaductPiers3D, câmera livre e
  `ArrivalCity` (pórtico ゴール/CHEGADA, quarteirões via `CityBlocks.force_city/sides`, postes via
  `Roadside3D.extra_objects`, prédio-portal, skyline, faixas largas de chão). `--no-arrival` = fim antigo.
  Linha no console: `ARRIVAL_T195 rota fim=... continuacao=... predios=... skyline=...`. Teste `-- --only=scenery_t195`.
- **Armadilha (chão plano grande)**: um disco plano na altura do fim da rota cortava os morros da montanha no meio da
  rota (as rotas sobem e descem). Chão extra tem que seguir a estrada (faixas por `path.world_point`).
- **Armadilha (Roadside3D.extra_objects)**: só objetos que NÃO sorteiam (postes). Árvores consomem o `rng` e mudariam
  arbustos/pedras da rota inteira (`_extras` roda depois).
- Trem do Marco = `train_loco_b` (docs/Modelos/train): `build_t193_rail.py -- --only train_loco_b` (dissolve planar +
  redução só nos truques abaixo de `LOCO_LOW_Z`; pintura em faixas pela altura na célula 32 do `rail_atlas.png`, escrita
  pelo próprio script). Lidera o 1º trem de cada rota e o do cruzamento; 75% dos demais (`RailTraffic.LEAD_MARCO`).
- Antisserrilhado: `UltraLook.MSAA_BY_QUALITY` (baixa 0, média 2x, alta 4x; Ultra = FSR2). Folhas/cartões/treliça com
  alpha-to-coverage (StandardMaterial: `alpha_antialiasing_mode`; shader: `ALPHA_ANTIALIASING_EDGE` +
  `ALPHA_TEXTURE_COORDINATE`). Depuração/medida: `--msaa=0|2|4`. Sem Ultra o asfalto molhado não usa textura de
  rugosidade (`RoadMesh.soft_spec`): era o "chuvisco" de pontos brilhantes à noite (aliasing especular).
- Prints: `bash tools/capture_t195.sh PASTA chegada|unico|serra|trem [day night]` (`Q=3` = Ultra); custo
  `bash tools/measure_t195.sh` (`MEASURE_EXTRA="--msaa=0 --no-arrival"` = antes). Um processo por vez (memória).

- **T-446: o pórtico é `FinishGantry`** (`game/scripts/road3d/finish_gantry.gd`, aparência em `finish_gantry_look.gd`): 2 malhas (estrutura com shader de cromo falso/laca/pano e luzes sem sombreamento com sequência), 5 `Label3D`; luz do chão só à noite com qualidade ≥ 1. Cores de vértice em shader próprio precisam de `srgb_to_linear` (`GantryMesh._v`), senão a laca preta fica lilás. Capturas: `tools/capture_t446.sh` (`ROUTES='kanto_3_mountain'` limita a rota). Teste `-- --only=finish_gantry_t446`.

## Câmeras da corrida e retrovisor (T-198)

- Só apresentação: `road3d/race_cam_rig.gd` (modos, limite pela geometria, blend, órbita), `race_cam_director.gd`
  (tomadas do cinema), `race_cam_view.gd` (cola: teclas, letterbox, opções), `rear_mirror.gd` (SubViewport),
  `ui/race_cam_button.gd`. O `race_scene_3d` só chama `_camv`. A PADRÃO usa os números de sempre (não é limitada).
- Pose montada em coordenadas da pista `Vector3(z, lateral_m, altura)` → `RaceCamRig.clamp_point` (mureta e trechos de
  2 faixas via `LaneSections.profile`, túnel com descida suave perto da boca, fora do baú do jogador) → `to_world`.
- Flags (não gravam nas opções): `--race-cam=near|standard|far|cinema|orbit`, `--mirror=on|off`, `--cine-shot=NOME`
  (side_low, front_low, tele_rear, crane, rival, overtake), `--letterbox=off`.
- Retrovisor: SubViewport compartilha o World3D; câmera com `environment` cópia leve (sem SSAO/SSIL/SSR/SDFGI/névoa
  volumétrica), sem sombra de poste (`positional_shadow_atlas_size = 0`), `far` 260 m, atualização `UPDATE_ONCE` a
  25 fps (30 no Ultra). Efeito preso na câmera principal (chuva, folhas, borrão) vai para a camada 20 com
  `RearMirror.hide_from_mirror(_cam)`: senão aparece como retângulo flutuando no espelho.
- Botão de HUD clicável: `_gui_input` com `InputEventMouseButton` (o toque chega como clique emulado; não trate os dois).
- Testes que mexem na câmera da corrida de verdade: ponha `_camv._save = false` (senão grava no settings.cfg do jogador).
- Prints `bash tools/capture_t198.sh PASTA [day night]` (`CAMS=`, `ROUTE=`, `Q=`), folha `bash tools/sheet_t198.sh`,
  custo `bash tools/measure_t198.sh [3000] [night]` (`CASES="standard:off standard:on ..."`). Um processo por vez.

## Polimento do cenário (T-199)

- Detalhes dos prédios/casas: `road3d/city_details.gd` (`CityDetails`, RNG próprio: lotes e prédios da `CityBlocks`
  não mudam). Caixas em MultiMesh por trecho de 200 m: camada PERTO (ar-condicionado, varandas, escadas de incêndio,
  marquises, letreiros verticais; some a 360 m) e LONGE (beiral, rodapé, antenas; 1,1 km). Material `CityLook.props`.
- Beira da pista: `road3d/road_details.gd` (`RoadDetails.add`, chamado no fim do `RoadFurniture.build`): juntas da
  mureta, refletores do guard-rail do litoral, marcos de km (dígitos do `SignAtlas` via `RoadFurniture.faces_layer()`),
  telefones de emergência, pichações discretas (Label3D até 140 m).
- Gleditsias: `road3d/tree_crown.gd` (`TreeCrown.thicken`) duplica os cartões de folha girados e encolhidos dentro do
  mesmo surface (sem chamada nova). Retrato do duelo: `ui/duel_bust.gd` desenha rosto/óculos/hachimaki/gola por cima.
- **Armadilha (textura sem mipmap)**: textura 3D importada com `mipmaps/generate=false` (o `detect_3d` só converte no
  editor, não no `--import` sem tela) vira grão/chuvisco à distância. Toda textura de chão/parede/folha precisa
  `mipmaps/generate=true` no `.import` (T-199 corrigiu asfalto, grama, areia, concreto, folhas).
- Glow: na noite o limiar é 1,1 (`night.tres`); nível 5 do glow 0,55 na média, Ultra 4=0,45/6=0,25 (antes halos enormes).
- Prints sem painel: `--tour-clean` na câmera livre; `bash tools/capture_t199.sh PASTA [day night]` (`Q=3` Ultra,
  `ROUTES=`, `POSES=`), folhas `bash tools/sheet_t199.sh` (`GRID=rota/hora` = grade rápida). Testes `-- --only=scenery_t199`.

## HUD da corrida (T-202)

- Código em `game/scripts/ui/hud/`; `RaceHud` (`ui/race_hud.gd`) só monta, posiciona (`HudLayout`) e copia o estado
  (`_feed`). Contas puras testáveis sem tela: `GaugeNeedle` (ângulo/agulha), `HudStatus` (5 segmentos, pisca-alerta),
  `RadarModel` (radar), `HudLayout` (onde cada peça vai; recebe `TouchControls.button_layout(size, escala)`).
- Peça nova no HUD: desenhe em unidades locais com fonte de tamanho FIXO e escale o nó inteiro (`scale`), como o
  `SpeedGauge`; coloque o retângulo em `HudLayout` e um caso no `test_hud_t202.gd` (sem sobrepor nada, longe dos botões).
- Texto claro sobre a pista some em cima da faixa branca: dê sombra/fundo escuro (ex.: rótulos dos segmentos).
  `draw_string` com largura limitada CORTA o texto ("FRENT"): centralize à mão com `HudStyle.text_width`.
- Capturas (janela): `GODOT=... bash tools/capture_t202.sh PASTA [casos]`; flags `--window=2400x1080` (janela maior que o
  monitor), `--no-touch`/`--touch`, `--hud-scale=1.25`, `--safe-area=L,T,R,B`, `--hud-demo`. Recorte ampliado sem tela:
  `-s res://tools_dev/crop_image.gd -- --in=ABS --out=ABS --rect=x,y,w,h --zoom=2`. Testes `-- --only=hud_`.
- Dano das peças fica salvo no perfil entre corridas: segmento amarelo numa corrida normal pode ser dano real.

## Pedágio com física (T-207)

- Sim: `sim/toll_plaza.gd` (geometria pura: ilha `nose_z..tail_z` em |x| < 1,8 m, funil `outer_face_m(z)`, zebra `gore(z)`, tabelas
  `block_z/clear_z` por faixa) e `sim/toll_contact.gd` (chamado no fim de `EventContact.truck/car/wall_x`). Fica em `TrackEvents.toll`,
  FORA de `list` (índices dos eventos, `to_array` e HUD de avisos não mudam); `lane_blocked_between`, `next_block`, `is_empty` enxergam.
  `Track.set_toll(z)` (z < 0 tira); `RouteDef.build_track` põe em 150 m. Contato com `"event": -1` → evento `event_obstacle/scrape`
  com `"event": "toll"`. Pista de teste própria: `Track.new()` + `add_section` + `set_toll(150)` (`make_test_track` NÃO tem pedágio).
- Teste que mede curvas nas rotas inteiras precisa ignorar a praça (troca de faixa forçada perto da largada): ver `_measured` em
  `tests/test_lane_following.gd`.
- Visual: `road3d/toll_plaza_3d.gd` monta com `TollGeo` (quads com normal própria, UV do atlas ou métrica; `fp` = quadro rígido no centro
  da cabine, `rp` = na pista) em 5 materiais (atlas, concrete, paint, band, glow). Atlas `TollAtlas` gerado por
  `tools_dev/make_toll_atlas.gd` (janela; depois `--import` e conferir `compress/mode=2`, `mipmaps/generate=true` no `.import`).
- **Armadilha (Compatibility)**: `emission_texture` do StandardMaterial é ignorada: a emissão sai lisa e branqueia o que for colorido.
  Emissão só em material de cor única; o resto vai para um shader `unshaded` com a textura (`GLOW_SHADER`).
- Câmera: `RaceCamRig.toll_h_max(z)` limita a altura (5,6 m) perto da cobertura e do pórtico em TODOS os modos (inclusive a PADRÃO).
- Flags: `--no-toll` (sem a praça, sim e visual), `--old-toll` (só o visual antigo). Prints `tools/capture_t207.sh`, custo
  `tools/measure_t207.sh`, bots `tools_dev/trace_toll.gd --sweep`. Testes `-- --only=toll`.

## Peças da oficina: encaixes, cor L/R, dano sem buraco (T-211)

- `TruckSockets` (`truck/truck_sockets.gd`) lê `assets/vehicles/dekotora/truck/sockets/<modelo>.json` e cria os nós
  `SOCKET_<encaixe>` (TruckNode._ready). Peça do catálogo com `"socket"` monta ali com escala `TruckSockets.fit_scale`.
- Regras/teste: `PartFit` (`truck/part_fit.gd`), `tests/test_part_fit.gd` (todas as cabines × baús × peças),
  relatório `tools_dev/report_part_fit.gd` → `docs/REPORT_ENCAIXE.md`. Fora da árvore use `PartFit.aabb_in` (soma as
  transformações dos pais) em vez de `global_transform`.
- Cor/letreiro: `DecoStyle.apply(no, entrada, cor, celula)` ANTES de `AccessoryGlow`/`ChromeMatcap`/`LightPatterns`;
  `TruckNode.apply_loadout(defs, gs.part_styles())`. Cores em `data/deco_colors/*.tres` (`DecoColorDef`); `.tres` não
  aceita `Color("#hex")`: use `Color(r, g, b, a)`.
- Perfil `part_style` {id: {color, sign}}; ações `set_part_color` ("id:cor") e `set_part_sign` ("id:n"); descritor com
  `style` por peça (protocolo 12). Garagem: `ui/garage_deco_style.gd`. Vista `top` na garagem (`--view=top`).

## Assento real, luzes e deque de 2 níveis (T-214/T-215)

- Encaixe `fit: "seat"` (deque/viseira): `AccessoryCatalog.attach` chama `SocketSeat.seat` (grades do `<modelo>.surf.json`).
  Nós `SEAT_*` (assento/enchimento) são criados no jogo com material `deco_trim`/`deco_body` (o `DecoStyle` pinta).
- Teste de contato por raios: `PartFitSeat.problems` (TriangleMesh do caminhão sem rodas/peças). `PartFit.aabb_in` usa os
  vértices quando a peça está inclinada/cisalhada (a AABB girada "incha" e reprovava à toa).
- Sondas: `tools_dev/probe_seat_t214.gd -- --model=STEM --part=ID [--corner=x,z]`, `tools_dev/probe_pitch_t214.gd`.
  Prints de perto sem a garagem (janela): `tools_dev/shot_fit_t214.gd -- --body= --cab= --parts=a,b,c --top=ID
  --view=q34|side|front|back [--night] [--led=id:luz] --out=ABS.png` (monta no 2º quadro: no `_initialize` os nós ainda
  não estão na árvore e o `TruckNode._ready` não rodou).
- Luzes: `DecoLightDef` (`data/deco_lights/`), perfil `part_style.led/neon`, `GameState.set_part_light`. LED usa material
  `lamp_x@lens` (`LightPatterns.LENS_SUFFIX`, uniform `lens`); use `LightPatterns.is_animated(nome)` em vez de `ANIMATED.has`.
- Peças fora de linha: `RetiredParts` (migração com reembolso em `GameState._retire_old_parts`, idempotente).
- 2º nível: perfil `installed.andon_top`, `GameState.stack_ok/install_top/stack_candidates`, estilo `top: true` (cópia em
  `part_styles()` e no descritor), `TruckNode._mount_top`. "Cabe" = tabela `truck/stack_fit.json` (StackFit); mudou peça do
  deque, encaixe ou caminhão: `godot --headless --path game -s res://tools_dev/gen_stack_fit.gd` (o teste acusa se esquecer).
- T-216: canhões embaixo + caixa em cima = `StackArrange` (canhões 0,24 m à frente, caixa recua onde a viseira não deixa,
  pés `SEAT_post_*` atrás). Sonda: `tools_dev/probe_stack_t216.gd -- --model=STEM --lower=ID --upper=ID`.

## Ambientação (T-217)

- Flags da corrida (depois de `--`), código em `game/scripts/road3d/` (usadas para os "antes" das capturas e medições):
  - `--no-opposite`: sem a pista contrária (`OppositeLayout.enabled()`, `opposite_layout.gd`).
  - `--no-opp-traffic`: sem os carros da pista contrária; a estrada continua (`route_ambience.gd`).
  - `--no-opp-road`: sem a estrada da pista contrária; **também tira o tráfego**, porque o tráfego é criado dentro desse ramo (`route_ambience.gd`).
  - `--no-walls`: sem os muros de pedra dos cortes (`CutLayout.enabled()`, `cut_layout.gd`).
  - `--no-danchi`: sem os blocos de conjunto habitacional (`DanchiLayout.enabled()`, `danchi_layout.gd`).
  - `--no-landmarks`: sem os marcos de identidade de cada rota (`RouteLandmarks.enabled()`, `route_landmarks.gd`).
  - `--no-signs-t217`: sem as placas novas da T-217 (`SignsT217`, `route_ambience.gd`); as placas antigas continuam.
  - `--old-forest`: volta à floresta antiga; usa 1 tentativa de árvore por trecho (`slope_forest.gd`).
  - `--old-lamps`: volta ao poste antigo (`lamp_post`) em vez do poste de braço curvo (`roadside_3d.gd`, `lamp_model`).
  - `--no-exposure`: desliga a adaptação de exposição, só no Ultra (`exposure_adapt.gd`).
  - `--opp-near=a,b`: medição; define a faixa (em metros, à frente da câmera) em que os carros usam o modelo completo; fora dela entram os proxies. `0,0` deixa só os proxies (`opposite_traffic_3d.gd`).
- Registros por pista (static, por caminho da pista): `OppositeLayout.of(path)`, `CutLayout.of(path)`, `DanchiLayout.of(path)`.
  Quem registra é `RouteAmbience.prepare` (antes dos outros construtores); `of(path)` devolve `null` quando não há.
  Tudo é limpo por `RouteAmbience.release()` (chama os três `clear_all()`), que roda no `_exit_tree` de `race_scene_3d.gd`,
  para as tabelas não vazarem para outra cena ou teste.
- **Armadilha (MultiMesh)**: `visible_instance_count = 0` ainda desenha 1 cópia no renderizador Compatibility: esconda o nó (`visible = false`).
- Capturas (precisa de janela, sem `--headless`; **rode um processo Godot por vez** para não estourar a memória do PC):
  - `bash tools/capture_t217.sh PASTA [day night] [-- extras]`: prints com as mesmas poses antes/depois, câmera livre sem painel (`--tour-clean`).
    Lê o topo do script para o uso: `Q=3` = Ultra, `ROUTES=` e `POSES=` filtram rota e pose, `GAME=` aponta para outra pasta (o "antes" usa um worktree).
  - `bash tools/measure_t217.sh [QUADROS=3000] [day|night] [RES=1280x720]`: FPS médio, chamadas e triângulos em 6 pontos das 3 rotas, corrida de verdade.
    `MEASURE_EXTRA="--no-opposite ..."` para medir o antes; `MEASURE_Q="media ultra"` mede as duas qualidades (padrão só a média).
- Texturas novas de cenário 3D: `bash tools/import_textures_3d.sh [PASTA_res ...]` (padrão `game/assets/textures/t217`). Põe VRAM (`compress/mode=2`),
  mipmaps e mapa de normais nos arquivos `*_nrm*`/`*_normal*`, e roda `--import`. Sem isso a textura vira grão à distância (T-199).
- Todos os scripts usam `GODOT=` para apontar o executável (padrão `/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe`).

## Caminhões de homenagem (T-218)

- `--rival-body=ID` (depois de `--`): força o modelo do rival na corrida (`game/scenes/race/race3d.tscn`, `race_scene_3d.gd`,
  função `_bot_body`). Sem a flag, o rival da rota usa o dele ou sorteia entre `RIVAL_POOL`.
- `--demo --body=ID`: na garagem (`garage_debug.gd`), compra o modelo no perfil de teste (`user://demo_profile.json`) se não
  for dono, e monta com a cor de fábrica. Nunca grava no perfil real.
- Testes da T-218: `godot --headless --path game -s res://tests/run_tests.gd -- --only=homage` roda só
  `game/tests/test_homage_t218.gd` (o filtro `--only=` casa com o trecho do nome do arquivo).

## Peso do caminhão (T-219)

- Dados: `TruckFeel` (`game/scripts/data/truck_feel.gd`), valores em `game/data/feel/truck_feel.tres`.
  `TruckFeel.current()` devolve o que está em uso; `TruckFeel.use(f)` troca; `TruckFeel.legacy()` devolve os números de antes (comparação).
- Campos `sim_*` mudam a simulação: exigem subir o protocolo de rede (hoje 15, `game/scripts/net/protocol.gd`) e APK novo.
  Os demais campos são só visual, som ou haptic.
- Visual: `RaceFeel` (`game/scripts/road3d/race_feel.gd`); `TruckMotion` (`game/scripts/truck/truck_motion.gd`) calcula
  rolagem, cabeceio e emendas; `TruckNode.set_body_motion` aplica no modelo; `TruckWheels.apply` compensa as rodas para ficarem no chão.
- Haptics: `game/scripts/input/haptics.gd` (duração escalada pelo feel).
- Flags da corrida: `--feel-log=ARQ.csv` (telemetria por quadro); `--reduce-shake` (tremor reduzido, depuração, não grava).
- `measure_duel` (`game/tools_dev/measure_duel.gd`): `--feel=legacy`, `--feel-set=campo=valor,campo=valor`, `--no-hysteresis`,
  `--modes=1x1` (modos: `antigo`, `1x1_old`, `1x1`).
- Captura: `bash tools/capture_t219.sh PASTA_ABS [casos]` (casos: `crash lanes crash_lado brake_lado`).
  Gráfico: `godot --path game -s res://tools_dev/plot_feel_t219.gd -- --out=ABS.png`.
- Armadilha: `-s` com janela precisa de `root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED`, senão o desenho sai esticado.
- Armadilha: Movie Maker grava em D: (o C: fica sem espaço; cada caso gera ~450 MB de PNG).
- Pendência: `tools/capture_t219.sh` passa `--feel=res://...` via `EXTRA`, mas a corrida ainda não lê esse flag (só `measure_duel` lê `--feel=legacy`).

## Oficina lote 2 (T-231)

- Traseira, foguete e contorno de LED do baú: `game/scripts/truck/strip_fit.gd` (`class_name StripFit`). Fits:
  - fit `"stretch"` (foguete): grupos `HEAD_` (ponta de trás), `MID_` (módulo do meio, repetido) e `TAIL_` (ponta da frente).
  - fit `"strips"` (contorno de LED): o módulo `MID_` é repetido ao longo de cada faixa medida (`strips` do encaixe).
- Armadilha (PackedArray): ao tirar um PackedArray de um Dictionary ele é COPIADO. Um `append` nessa cópia se perde.
  Trabalhe numa variável e grave de volta no dicionário.
- Teste com `TruckNode` fora da árvore: chame `t._ready()` na mão para montar o modelo (ver `game/tests/test_parts_t231.gd`).
- Material `lamp_tail` (vermelho, `accessory_materials.gd`): está em `LightPatterns.STEADY_LIT` (`light_patterns.gd`), ou seja,
  acende à noite e fica escuro de dia.
- Placa de trás: `TruckPlateSpots._rear_holder` (`game/scripts/vehicle/truck_plate_spots.gd`) põe o fundo branco da placa
  na caixa da placa do para-choque traseiro, quando há peça montada ali.
- Comandos (ficam em `game/tools_dev/`, não em `tests/`):
  - `shot_t231.gd`: prints do caminhão inteiro com as peças (precisa de janela, não use `--headless`). Uso no cabeçalho do
    arquivo: `godot --path game --resolution 960x600 -s res://tools_dev/shot_t231.gd -- --body=base --cab=chata --parts=... --view=... --out=ABS.png`
    (ou `--batch=ABS.txt`).
  - `probe_t231.gd`: sonda sem tela, imprime malhas e problemas de encaixe:
    `godot --headless --path game -s res://tools_dev/probe_t231.gd -- --model=base_chata --parts=rocket_round,boxlight_dash_r`.
  - `bash tools/capture_t231.sh [PASTA_ABS]` (Git Bash, raiz do projeto): capturas e folhas de contato da T-231.
- Testes: `-- --only=t231` (roda `game/tests/test_parts_t231.gd`).
- Protocolo de rede agora 16 (`game/scripts/net/protocol.gd`): pecas do lote 2 e bots com pecas sorteadas. Mudou a massa
  e o descritor: cliente antigo não entra.

## Pinturas (T-232)

- Encaixe: `game/scripts/truck/paint_fit.gd` (`PaintFit`, fit `"paint"`). A arte vai no `rect` do socket medido no baú,
  com a janela de esticamento de 0,8 a 1,25 vezes a proporção da arte; a malha fica 5 mm para fora da lataria.
- Sonda sem tela: `godot --headless --path game -s res://tools_dev/probe_t232.gd -- [--model=STEM] [--parts=id1,id2]`
  (`tools_dev/probe_t232.gd`).
- Capturas e folhas: `bash tools/capture_t232.sh [PASTA_ABS]` (padrão `docs/capturas_t232`; precisa de janela para os prints).
- `shot_t231.gd` agora imprime `draw=` (chamadas de desenho) e `tri=` (triângulos) em cada print: use para ver o custo.
- Testes: `-- --only=paint_t232` (roda `game/tests/test_paint_t232.gd`).
- `catalog.json` (`game/assets/vehicles/dekotora/catalog.json`) é gravado pelo `tools/gen_t232_data.py` com `indent=2`.
- Protocolo de rede 17 (`game/scripts/net/protocol.gd`): pinturas no descritor (`mural`, `rear_paint`, `roof_paint`) e
  bots/rivais com pinturas sorteadas pela semente. Cliente antigo não entra.

## Oficina lote 4 (T-233)

- Comandos (raiz do projeto):
  - Build das peças: `blender -b --factory-startup -P blender/scripts/build_t233_parts.py -- [--only id1,id2] [--no-preview]` (ver a parte do Blender).
  - Captura: `bash tools/capture_t233.sh [PASTA_ABS]` (padrão: `docs/capturas_t233`).
  - Sonda de uma peça: `godot --headless --path game -s res://tools_dev/probe_t233.gd -- --part=ID` (ex.: `--part=fb_fan_plate`).
  - Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=t233` (roda `game/tests/test_parts_t233.gd`).
- Armadilha 1 (nomes): o Blender renomeia empties repetidos (`SIGNAL_L.006` vira o nó `SIGNAL_L_006` no Godot).
  Procure com curinga: `find_child("SIGNAL_L*", true, false)` (é o que `FrameFit` faz em `frame_fit.gd`).
- Armadilha 2 (fila do `queue_free`): `find_child` ainda acha uma peça que já está na fila do `queue_free` no mesmo quadro.
  Tire o nó do pai (`remove_child`) antes de chamar `queue_free`. Exemplo: `apply_loadout` em `truck_node.gd`,
  bloco marcado `T-233`.
- Encaixes por `fit` (`game/scripts/truck/frame_fit.gd`, `class_name FrameFit`, `FITS = ["bumper", "stay", "ladder", "runs"]`):
  - `bumper` (para-choque da frente): escala uniforme pela largura da cabine; `TOP_` fica no topo (embaixo do farol), `BOT_` acompanha o fundo, `CEN_` no meio.
    A seta vai para os pontos `SIGNAL_L/R` (lista vazia = sem seta).
  - `stay` (haste do retrovisor): largura pela cabine, altura pelo vidro de cada cabine.
  - `ladder` (escada): o degrau `MID_` se repete até o topo do baú; `TOP_` vai para o fim.
  - `runs` (saia): um pedaço (`HEAD_` + `MID_` repetido + `TAIL_`) em cada trecho livre medido embaixo do baú.
- Espelho de fábrica: `FrameFit.stock_boxes` lê o `hide` do encaixe `mirror_stay_L/R`; quando há haste de retrovisor da oficina,
  os triângulos do espelho de fábrica que caem nessa caixa somem (cache em `_hidden_cache`).
- Protocolo de rede 18 (`game/scripts/net/protocol.gd`): para-choque/saia/retrovisor no descritor e bots com essas peças sorteadas
  pela semente (descritor e massa mudaram). Cliente antigo não entra.

## Olhar para trás e para os lados (T-241)

- `RaceLook` (`game/scripts/road3d/race_look.gd`, `class_name RaceLook`): olhar segurando (soltar = volta suave, 0,24–0,34 s).
  Só visual: não toca na simulação nem na rede. Por cima de qualquer câmera da corrida.
- `RaceCamView.restore_base` e `RaceCamView.apply_look` (`game/scripts/road3d/race_cam_view.gd`), chamados em `_update_camera`
  de `race_scene_3d.gd`: `restore_base` antes da câmera da corrida, `apply_look` depois.
- Flag para captura: `--look=back|left|right` força o olhar (no celular, mostra o botão do olho apertado).
- Captura: `bash tools/capture_t241.sh docs/capturas_t241` (16 casos: pc/cel × dia/noite × frente/tras/esq/dir).
- Ações `look_back`, `look_left`, `look_right` no `game/project.godot`; `LocalInput.look_dir()` (`game/scripts/input/local_input.gd`) junta teclado, controle e toque.
- Celular: botão "look" em `TouchControls.button_layout` (`game/scripts/input/touch_controls.gd`). Segurar o botão = trás;
  deslizar com o mesmo dedo (ele fica preso ao olho) = esquerda/direita.
- Teclas: Q esquerda, E direita, X trás (Q+E também = trás). Controle: analógico direito (esquerda, direita, baixo = trás) e R3/RB = trás.
- Armadilha 1: a câmera de perseguição faz lerp a partir da PRÓPRIA posição do quadro anterior. Qualquer pose que a sobrescreva
  (o olhar) precisa ser restaurada no quadro seguinte (`restore_base`), senão a câmera parte da pose do olhar.
- Armadilha 2: `RaceCamRig.clamp_point` empurra para o lado um ponto que está sobre o baú, mesmo lá no alto. Quando a altura
  do ponto for maior que `BODY_TOP_H`, passe `me` com comprimento 0 (`Vector3(me.x, me.y, 0.0)`), como faz `RaceLook.world_target`.
- Sonda `-s res://tools_dev/probe_t246.gd -- <args da corrida> [--frames=240] [--hide=nome,...] [--probe-shot=arq.png]`: lista o que cruza a frente da cabine do jogador; para achar o culpado, esconda e tire print. As capturas usam o perfil real do PC (motor 0% = fumaça).

## Luzes de freio e setas (T-239)

- Freio: `TruckNode.set_brake(on, dt)` (`game/scripts/truck/truck_node.gd`) recebe `TruckSim.brake_lamp`. Todas as luzinhas, LEDs, neons e lanternas ficam vermelhos e fixos; farol e seta não mudam.
- `TruckSim.brake_lamp` (`game/scripts/sim/truck_sim.gd`) vai no snapshot como bit de freio (protocolo 19). Liga com 15% do pedal e desliga abaixo de 5% (`HardBrake.LAMP_ON` / `LAMP_OFF`, histerese).
- Seta mostrada: `TruckSim.shown_signal()` (só leitura). Vale a seta ligada ou, durante a troca de faixa, o lado para onde o caminhão vai.
- `TruckSignals` (`game/scripts/truck/truck_signals.gd`): seta = cópia acesa da lâmpada + halo âmbar (nó marcado com `meta` "halo", não por nome). Para testes: `spots` (de onde veio cada lado) e `box_of(i, root)`.
- Porta de trás: `RearDoorLamps.strip` e `RearDoorLamps.lamps_left` (`game/scripts/truck/rear_door_lamps.gd`). Caixa de luzes de fábrica: `StockRearLamps` (`stock_rear_lamps.gd`). Peças de luz: `LampMesh.pieces` (`game/scripts/truck/lamp_mesh.gd`).
- Armadilhas:
  - Tirar as luzes da porta DEPOIS de `_attach_lods` (senão os LODs ficam com luz).
  - Marcar nós com `meta` e não por nome.
  - Array literal não é `Array[Tipo]`: converta antes de atribuir a um array tipado.
- Comandos:
  - Antes/depois da captura: `bash tools/capture_t239.sh antes` ou `bash tools/capture_t239.sh depois`.
  - Sondagem da porta e das setas: `godot --headless --path game -s res://tools_dev/probe_t239.gd -- --truck=corpo:cabine`.
  - Só os testes de luz: `godot --headless --path game -s res://tests/run_tests.gd -- --only=lights_t239`.
  - Foto com freio ou seta: `shot_t231.gd` aceita `--brake` e `--signal=-1|1|2`.

## Cabine trocável (T-240)

- `TruckKit` (`game/scripts/truck/truck_kit.gd`): homenagem × qualquer cabine e baú antigo × `flat_wide`/`flat_quad` são
  montados de `truck/kit/` (malhas de mesmo material juntadas, cache por combinação). `TruckNode.model_path` devolve um
  caminho VIRTUAL para essas combinações: abra com `TruckNode.instantiate_model(body, cab)` e confira com
  `TruckNode.model_exists` (nunca `load(model_path)` / `ResourceLoader.exists`).
- Ao mover nós de uma cena instanciada para outra: zere o `owner` (e dos filhos) antes do `add_child`, senão aviso de dono.
- `BodyDef.factory_cab` (cabine de fábrica, vem na compra) e `BodyDef.default_cab` (rivais/bots). Protocolo 20.
- Testes: `-- --only=cab_swap` (`test_cab_swap_t240.gd`); sonda `tools_dev/probe_t240.gd`; capturas `tools/capture_t240.sh`.
- Foguete: `max_scale` no catálogo (1,65; `wide_k` 1,1, T-252) em `StripFit`; a faixa vem de `truck_measure.ROCKET_RUN` (0,85).
- **T-251**: a carga do kit estica até a cabine (`TruckKit._fit_body`/`stretch`/`front_shift`/`gap`; medidas em `truck/kit/*.json`
  gravadas pelo `build_t240_kits.py`; malhas `frame_*` = chassi que não estica). Testes `-- --only=cab_gap`. Capturas
  antes/depois (T-251 e T-252): `bash tools/capture_t251.sh [cabines|t252|tudo]` → `docs/capturas_t251/` (o "antes" usa
  `../t251_antes/game`, cópia do commit 2a868b6; `SKIP_ANTES=1` refaz só os "depois", reaproveitando os "antes").

## Oficina lote 5 (T-234)

- Build dos modelos (Blender, raiz do projeto): `blender -b --factory-startup -P blender/scripts/build_t234_parts.py -- [--only id1,id2] [--no-preview] [--no-art]`
  (`--no-art` não refaz interiores nem adesivos; `--no-preview` não grava as folhas).
- Capturas: `bash tools/capture_t234.sh [PASTA_ABS]` (Git Bash; precisa de janela, sem `--headless`; padrão `docs/capturas_t234`).
- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=t234` (`tests/test_parts_t234.gd`).
- Relatório de encaixe: `godot --headless --path game -s res://tools_dev/report_part_fit.gd` (seção `_lot5`, lote 5).
- Classe `Lot5Fit` (`scripts/truck/lot5_fit.gd`): fits `grille` (grade entre os faróis, estica na caixa da cabine), `stack`
  (escapamento no vão entre cabine e carga), `horn` (buzina no topo da carga) e `wheel` (calota em cada roda de fora).
- Classe `PaintFit` (`scripts/truck/paint_fit.gd`) também cobre o interior: entrada com `"alpha": true` (bordas somem aos poucos,
  brilho de vidro) e `"grid"` (malha curva que segue o para-brisa, em vez de um quadrado). `socket` = `interior`.
- **Armadilha (AABB vazio)**: `PartFit.aabb_in(node, root)` com um `MeshInstance3D` devolve caixa vazia (ele procura só os
  descendentes). Use `PartFit.rel_xform(mi) * mi.mesh.get_aabb()`.
- **Armadilha (Blender, eixo)**: `M.torus(axis=...)` já gira o objeto. Não sobrescreva `rotation_euler` depois.
- **Armadilha (relatório)**: `report_part_fit.gd` soma os lotes; um socket novo (como `interior` na `_lot3`) que não está na lista
  de um lote derruba a função inteira com `SCRIPT ERROR` e o relatório sai incompleto. Confira "Total geral" e as linhas `Pinturas:`/`Lote`.
- **Commit de arquivo compartilhado** (quando outra tarefa tem mudanças não commitadas no mesmo arquivo): monte o blob só com a
  sua parte: `git hash-object -w arquivo` e depois `git update-index --cacheinfo 100644,<hash>,<caminho>`; então `git commit`.
- **T-256**: `Lot5Grille` (`game/scripts/truck/lot5_grille.gd`) inclina a grade e cria o colar e a arte na lata; as opções novas do estilo são `side` (both/left/right) e `art` (12–15), e as ações são `set_part_side` e `set_part_art`; a buzina usa os encaixes `horn_r`/`horn_l`; as capturas saem com `bash tools/capture_t256.sh`; o `shot_t231.gd` aceita `--side=id:left` e `--art=id:13`; armadilha: um nó extra dentro de uma peça escalada ou inclinada precisa de `transform = peca.transform.affine_inverse() * xf`.
- **T-259**: a classe `Lot5Band` (`game/scripts/truck/lot5_band.gd`) monta o adesivo da lataria a partir dos dados `band` do encaixe da grade (lido em `lot5_grille.gd`); capturas com `bash tools/capture_t259.sh` (vista `ref34` do `shot_t231.gd`, dia e noite).
- **T-258**: `PaintFit.group_of` (`game/scripts/truck/paint_fit.gd`) decide o grupo da pintura (`pinturas`/`wallpapers`; sem o campo `group` = `pinturas`); o filtro da garagem é `GarageShop.filter_paints` (`game/scripts/ui/garage_shop.gd`); testes com `-- --only=paint_groups` (`test_paint_groups_t258.gd`).

## Retrovisor colado e escada ao lado da porta (T-263)

- Retrovisor (fit `stay`): `StayFit` (`game/scripts/truck/stay_fit.gd`). O encaixe `mirror_stay_*` traz `pillar` (coluna do
  para-brisa medida por raios: `[x, z, nx, nz]` por altura) e `pad_y` (faixa livre); a peça traz `vfit.pads` ([x, altura]
  de cada braço). Cada ponto ganha uma chapa (grupo `PADF_`) encostada na lataria e um espaçador (`PADS_`, tubo de 1 m
  esticado) até o braço, no nó `PADS` (espaço do ponto de encaixe, sem a escala da peça). Meta `pads` = ponto na lataria +
  normal (para o teste).
- Espelho de fábrica: `hide_parts` do encaixe = uma caixa por pedaço da malha + material (`m`). `FrameFit.stock_boxes` +
  `stock_mats` + `boxes_for(malha)`; some o triângulo com os 3 vértices dentro (`tri_hidden`). Não use "centro na caixa":
  abre buraco na lataria (T-263, cabine HAYATE).
- Escada (fit `ladder` com `face_x`): `SideLadder` (`side_ladder.gd`): na lateral da cabine atrás da porta, base pela
  `lean` (inclina com a lateral), largura `width` (encolhe até 0,6×), espaçadores no meio a cada 0,45 m pelos `gaps`
  medidos; meta `contacts`. Sem `face_x` cai no jeito antigo.
- Contato: `FrameContact` (`frame_contact.gd`), chamado por `FrameFit.problems` (e `PartFit.check_part` chama
  `FrameFit.problems` para fits do lote 4). A malha do caminhão é montada sem o espelho de fábrica.
- Prints: `shot_t231.gd` vistas `mirror_*` (relativas ao `SOCKET_mirror_stay_l`), `lad_*` (relativas ao `SOCKET_ladder_r`),
  `ladder_ref` e `--ghost` (monta e esconde as peças). Capturas `bash tools/capture_t263.sh`. Sonda `tools_dev/probe_t263.gd`.
- Armadilha: classe nova (`class_name`) só existe para `-s` depois de `godot --headless --path game --import`.
- Armadilha: a comparação com as capturas do jogo original vai para `docs/Referencias/oficina/t263/` (fora do Git), nunca
  para `docs/capturas_*`.

## Escada na quina da frente da carga (T-267)

- Americana e Canter: encaixe `ladder_*` com `"on": "cargo"` (lateral da carga atrás da quina; mesmo `SideLadder`).
  `SideLadder.in_free` só põe espaçador dentro de `sp_free`; com `sp_free`, `gap_at` devolve -1 onde o vão medido (a
  cada 1 cm) muda mais de 1 cm (friso) e `add_spacers` tenta 3 cm acima.
- Testes `-- --only=ladder_cargo` (`tests/test_ladder_cargo_t267.gd`: na quina, por fora, caixa de LED acima da borda,
  não cobre lâmpada de fábrica, contato e vão de 4 cm detectado). `test_parts_t233` só espera "sem lugar" no tanque
  com americana (`NO_LADDER_STEMS`).
- Prints: `bash tools/capture_t267.sh [prints|folhas|tudo]` (vistas novas `lad_34` e `lad_side` do `shot_t231.gd`).

## Saias grandes (T-265)

- Fit `"skirt"` (em `FrameFit.FITS`): `SkirtFit.apply` lê os `MOTIF_*`/`MAT_*` do .glb, apaga o .glb e monta com
  `SkirtMesh` (quad/ribbon/bar/copy, uma malha por material) a partir do encaixe (`runs`, `arcs`, `floor_y`, `depth`) e do
  desenho do catálogo (`skirt.rows`: `bar`/`dash`/`motif`/`rail`, `t` em fração da altura; `arch`, `posts`). Contas puras
  em `SkirtShape` (`col_lo`, `columns` com coluna dupla na lateral do arco, `spans`, `arch_lines`, `spread`, `dashes`).
- LOD: malhas `<pid>_lod1_*` com `visibility_range_begin` 35 m (meta `part_lod`); metas `skirt_tris`/`skirt_tris_lod`.
- Zona protegida com `round` (roda): `PartFit.zone_overlaps` (caixa) e `PartFit.zone_has` (vértice). Use sempre essas
  duas em vez de `overlap(... zv["box"])`.
- Godot: frente = vértices em sentido HORÁRIO; `SkirtMesh.quad` recebe anti-horário visto da normal e inverte.
- Testes `-- --only=t265` (`tests/test_parts_t265.gd`: fundo ≤ 0,25 m, saia atrás da última roda, nenhum vértice a menos
  de 5 cm do pneu, raios na espessura da saia sem bater na lataria/tanque, LOD, luzes, quebrada, cor do neon).
- Armadilha: trecho que começa DENTRO do arco (poste da lona em cima da roda) tem a borda quase vertical; a fita de
  largura fixa (friso do recorte) saía 2 cm para fora do trecho. Friso de borda usa `SkirtMesh.ribbon(..., clip_z=true)`.
  Depurar vértice fora da caixa: `-s res://tools_dev/probe_t265_out.gd -- --stem=dekotora_truck_tarp_americana[,..] [--part=ID] [--side=R]`.
- `dimensions_m` da saia = a maior saia montada (um lado) num caminhão jogável, lida dos encaixes pelo `build_t265_parts.py`
  (rode depois do `build_sockets.py`); `test_accessories` aceita até 11,5 m só para fit "skirt".
- Prints: vistas `sk_side`, `sk_ref`, `sk_arch`, `sk_front`, `sk_left`, `sk_low`, `sk_far` (com `--fov=12`) do
  `shot_t231.gd`; `bash tools/capture_t265.sh [rodada NOME|folhas|previas|tudo]`.

## Para-choques grandes (T-264)

- Cinco peças `fb_wrap_*` (`game/data/parts/`, fit `bumper` com `wrap`): `BumperWrap` (`game/scripts/truck/bumper_wrap.gd`) ajusta
  altura, largura das abas e comprimento; `FrameContact` mede o contato (costas no nariz, abas na lateral sem entrar).
  Ids: `fb_wrap_lamps` (054–055), `fb_wrap_tower` (056–057), `fb_wrap_chrome` (058), `fb_wrap_deck4` (059–060),
  `fb_wrap_deck_wide` (061–062). Bots sorteiam lamps/deck4; o chefe usa deck_wide. Protocolo 23.
- Testes `-- --only=t264` (`tests/test_parts_t264.gd`). Sonda: `godot --headless --path game -s res://tools_dev/probe_t264.gd`.
- Prints: `bash tools/capture_t264.sh [rodada NOME|folhas|tudo]` (→ `docs/capturas_t264/`; `rodada` compara com a arte de
  terceiros em `docs/Referencias/oficina/t264/`, fora do Git).
- Armadilha: a faixa CEN não encolhe junto com a faixa do meio; o fundo da torre e da grade tem de ir em MID, senão passa
  do chão nas cabines baixas.

## Murais praia (T-266)

- 8 imagens de `docs/Murais/Paria` no grupo Wallpapers: 3 murais (um desenho por lado), 2 traseiras e 1 teto, em
  `game/assets/vehicles/dekotora/paint_wall/{mural,rear,roof}/`. Murais 1536x512.
- O corte segue o rosto: `focus` e `keep` no `PaintFit` são opcionais (pinturas antigas ficam iguais).
- Testes `-- --only=paint_t266` (`tests/test_paint_t266.gd`); prints `bash tools/capture_t266.sh [PASTA_ABS]`.
- Armadilha: `catalog.json` e `pt-BR.json` podem ter mudanças de outra tarefa no disco; commite por blob (só as entradas da tarefa).

## Murais das imagens do Marco (T-299)

- UMA textura por imagem (`assets/vehicles/dekotora/paint_t299/<stem>.jpg` + `_emit.png`) e várias peças por recorte:
  `PaintFit.tex_uv(art, p)` lê os opcionais da arte no catálogo: `crop` [x, y, w, h] (UV, v = 0 no topo), `flip`
  (espelho, SÓ imagem sem texto) e `rot` (teto: recorte girado 90° anti-horário). `aspect`/`focus`/janela são da arte
  como aparece. Sem os campos = textura inteira (pinturas antigas iguais). Cobre GateFit e caçamba (tudo passa por `build`).
- Variantes por proporção (mesma textura, `PaintFit.art_for` pega a mais perto): mural 3:1 + faixa 20:1 (tampas), traseira
  1,17 + 2,2 (caçamba) + 5:1 (tampa de trás), teto 1:3.
- Dados: `python -I tools/import_murais_t299.py [--scan] [--force] [--sheet PASTA_ABS]` (varre docs/Murais, só gera o que
  falta; tabela `blender/scripts/lib/t299_murais.py`). Entradas do catálogo têm a chave `t299` (os testes da T-232 pulam
  elas na contagem/"arte única"). Prints `bash tools/capture_t299.sh [prints|garagem|folhas|tudo]`; testes `-- --only=paint_t299`.
- T-303 (anime da T-242, Wallpapers) usa a mesma ferramenta: texturas em `paint_t303/`, chave `t299.task = "T-303"`
  (o `test_paint_t299` filtra pela tarefa; o da T-303 é `-- --only=paint_t303`); prints `bash tools/capture_t303.sh`.
- Armadilha: outro agente pode commitar `pt-BR.json` inteiro com os seus nomes dentro; confira `git show HEAD:...` antes
  de montar o blob.

## Pinturas exclusivas do Chefe 1 (T-337)

- Mesma ferramenta da T-299 (bloco T-337 em `lib/t299_murais.py`): opcionais novos por imagem `base` (pasta fora de
  docs/Murais), `max` (tamanho da textura), `roof_upright` (teto 1:3 sem giro) e `compose` (lateral composta, pixels em
  `lib/t337_compose.py`, geometria em `COMPOSE`); por peça `price`/`fame`/`reward_of`/`rarity`/`fame_min`.
- Peça de chefe = `reward_of` + id no `reward_part` da etapa (`tools/gen_t313_campaign.py`). Peça ACRESCENTADA a um prêmio
  já lançado: põe também em `CampaignProgress.ADDED_REWARDS` (quem já venceu ganha uma vez, `given` no perfil).
- Garagem: `GarageShop.boss_locked(d)` = cadeado + "Vença <chefe>" no cartão; modo de teste libera (`can_buy` também).
  Print destravado: `--demo --boss-won` (garagem). Prints `bash tools/capture_t337.sh`; testes `-- --only=paint_t337`.
- Armadilha: a ferramenta só grava nome pt-BR que FALTA (a T-309 limpou kanji de nomes; antes ela revertia). O en.json é
  à mão (`tools/i18n_add.py ... --lang en`).
- Pinturas de PERSONAGEM (T-397 Reika Nakamura, T-398 Takeshi Mori, T-458 Miyuki Kanzaki, Ren Kurogane e Renji Kuroda): copie o bloco T-458 de `lib/t299_murais.py`
  (`base` = pasta do chefe, `reward_of`, `max`, `roof_upright`/`roof_own_aspect`, `name_en`); a pasta precisa estar em
  `PERSON_PAINTS` (comparado sem caixa, em NFC). Lado sem nome no arquivo: cabeça/rosto para a frente (esquerdo = a
  esquerda da imagem). Testes `-- --only=paint_t458`; prints `bash tools/capture_t458.sh`.
  T-477 (Daichi Shirogane, pasta "Pintura Caminha"): um chefe só, `test_paint_t477` confere o encaixe nos 56 modelos
  (`PF.models()` de `tests/test_part_fit.gd`, só os que têm a face medida). No PC do Marco o `python` do PATH (C:\Python314)
  está quebrado: rode a ferramenta com o Python 3.13 de `AppData/Local/Programs/Python/Python313`.
- **Armadilha (T-458)**: a ferramenta REGRAVA os .tres com `price`/`fame` da tabela. Mudou valor de pinturas de chefe à mão
  no .tres? Mude também na tabela, senão a próxima execução volta o valor antigo (aconteceu com o commit c4d72b3d).

## Modo de teste do Marco (T-268)

- Opções > Avançado > "Modo de teste (dinheiro infinito, tudo liberado)". Guardado em `user://settings.cfg`, seção `[advanced]`,
  chave `dev_unlock` (`Settings.dev_unlock`).
- `GameState.set_dev_unlock(on)` guarda o dinheiro real ao ligar e devolve ao desligar (gastos do teste somem). Dinheiro
  `DEV_CASH` 99.999.999; Fama `DEV_FAME` 99.999. Só local: o servidor online não muda.

## Garagem em 3 áreas (T-271)

- Arquivos (`game/scripts/ui/`): `garage_screen.gd` (estado: `_tab`, `_sub`, `_slot`, `_sel`; `_refresh` redesenha tudo,
  `_select(id)` troca só a seleção e a ficha), `garage_layout.gd` (esqueleto por proporção 27 : 49 : 24, barra de cima e de
  baixo), `garage_categories.gd` (abas e subcategorias, `sub_of_slot`, `slots_of`), `garage_slot_picker.gd` (seletor do
  encaixe), `garage_cards.gd` (cartão e estados `GarageCards.State`), `garage_shop.gd` (cartões das peças, pintura, luzes,
  adesivos, comprar), `garage_lists.gd` (modelo, mecânica, reparo), `garage_sheet.gd` / `garage_sheet_more.gd` (ficha),
  `garage_style.gd` (paleta da garagem e animações), `part_thumbs.gd` (miniaturas com reserva).
- Encaixe novo: entra em `GarageDecoNav.AREAS` (lugar) e aparece sozinho na subcategoria certa; `GarageCategories.SPLIT`
  manda `hubcaps` para Rodas e `interior` para Interior.
- Miniaturas: `godot --path game --resolution 640x400 -s res://tools_dev/make_thumbs_t271.gd -- [--kind=parts|bodies|cabs|all]
  [--only=id1,id2] [--out=ABS] [--sheet=ABS.png]` (janela; ~4 min tudo). Depois `--import` e, nos `.import` NOVOS de
  `assets/ui/thumbs/`, troque `compress/mode=0` por `1` e `lossy_quality` para `0.85` (WebP com perda) e rode `--import` de
  novo. Peça nova sem miniatura: o teste `test_garage_t271` acusa; a tela mostra o ícone de reserva.
- Armadilhas: (1) `Button.clip_text = true` com tamanho mínimo 0 numa HBox sem expandir = botão sem texto (a barra de baixo
  usa `clip_text = false`); (2) Label com `OVERRUN_TRIM_ELLIPSIS` e `SIZE_SHRINK_CENTER` encolhe até "PRÉ…" (a etiqueta da
  prévia não corta: o nome é encurtado no código); (3) o "Modo de teste" do Marco (T-268) deixa o dinheiro infinito: o
  `run_tests.gd` o desliga na memória antes de cada arquivo e o `--demo` da garagem também; (4) janela de 1920x1080 num
  monitor de 1080 de altura sai com 1061 (barra de título): `--shot-size=WxH` deixa a janela sem borda no tamanho exato;
  (5) script `-s` que cita uma classe que usa autoload (ex.: `GarageDecoNav` → `UiTheme` → `AudioBus`) dá "Identifier not
  found" na compilação: carregue com `load(...)` em tempo de execução.
- Depuração: `--cat=<sub>` (ex.: `--tab=model --cat=cab`), `--slot=`, `--deco=paint|lights|decals`, `--preview=ID`,
  `--shot-size=1920x1080`. Prints: `bash tools/capture_t271.sh [PASTA] [RES ...]` (padrão `docs/capturas_t271`, 3 resoluções;
  `CASES="modelo frente_noite ..."` escolhe os casos).
- Testes: `-- --only=garage` (`test_garage_t271.gd`, `test_garage_deco_nav.gd`, `test_garage_preview.gd`, `test_garage_camera.gd`).
- T-592: as fichas escrevem em `scr._sheet` (rola); os botões de ação vão em `GarageSheet.actions(box)` (= barra fixa `SheetFoot`; fora da garagem cai no `box` com o título Ações); secundárias com `GarageActionBar.keys(ab, specs)` (2 por linha). `scr._right` = ficha inteira (rolagem + barra). Lista com mais conteúdo: `ScrollMoreHint.attach(scroll)`. Teste `-- --only=garage_action_pinned_t592`; capturas `bash tools/capture_t592.sh PASTA 1.3 1200x540 [casos]`; depuração `--sel=<id>`.

## Caminhão de fábrica limpo (T-272 etapa 2)

- `StockClean.strip(model, sockets)` (`game/scripts/truck/stock_clean.gd`), chamado no `TruckNode._ready` logo depois do
  `RearDoorLamps.strip` (depois de `_attach_lods`, antes do cromo e do `_apply_light_materials`: precisa dos nomes dos
  materiais). Corta por peça solta (`LampMesh.pieces`): luzinha = 12 triângulos, maior lado ≤ 0,12 m, nunca `lamp_white`;
  marcador lateral âmbar 4 × 7 × 16 cm; andon = `andon_panel` + o que está dentro dele (kanji, luzinhas) + moldura/pés
  `chrome`; neon de baixo = `lamp_cyan` comprido e baixo. LODs (meta `lod`): sai a peça a menos de 7 cm de uma tirada
  do modelo cheio. `StockClean.left(...)` conta o que sobrou (testes). Corte comum: `LampMesh.without(mesh, tris)`.
- **Armadilha**: as zonas `front_lamp_*` dos encaixes foram medidas por raios e ENGLOBAM as pontas da sobrancelha de
  luzinhas: não use como "guarda" de luz funcional (use `headlight_`/`blinker_`/`rear_lamp_`).
- `TruckNode.factory_deco = true` (antes do `add_child`) volta a decoração antiga (luzinhas, andons, neon, mural
  sol/montanha, placas): só para capturas "antes" (`shot_t231.gd --factory-deco`, `--paint=#hex`).
- Mural de fábrica limpo: a malha `mural` FICA (adesivos/`DecalPlacer.bau_box` usam), sem textura, cor =
  `set_paint_color`, sem emissão (`MuralGlow` só na decoração antiga e nas pinturas compradas).
- Placas: `TruckNode.show_plates` (falso) — caminhão Dekotora sem placa; o trânsito tem as dele.
- Peça de fábrica de um modelo: `PartDef.factory_of` (só cabe/monta nele; `TruckNode.apply_loadout` pula em outro
  modelo) + `BodyDef.factory_parts` (`GameState.buy_body` dá e instala; `_grant_factory_parts` na migração, uma vez por
  modelo em `factory_granted`). Bots: `TruckConfig.with_factory_parts(ids, body)`. Hoje só `mural_geisha_pinkbox`.
- Sonda: `godot --headless --path game -s res://tools_dev/probe_t272.gd -- --truck=pinkbox:jac [--clean] [--mats=lamp_]`
  ou `--all [--clean]`. Prints: `bash tools/capture_t272e2.sh [prints|folhas|tudo] [PASTA_MEDIA_DO_DOCX]`
  (→ `docs/capturas_t272_e2/`). Testes `-- --only=stock_clean`.

## Montagem por cabine e por carga + modelos salvos (T-273)

- Perfil: a montagem EM USO continua em `installed`/`decals`/`paint` (cor da CARGA) + `cab_paint` (cor da CABINE);
  `builds` = {"cab": {cabine: build}, "body": {modelo: build}} guarda as que sairam de uso; `presets` = {"cab": [...],
  "body": [...]} (ate 10 de cada). Contas puras em `ProfileBuilds` (`scripts/data/profile_builds.gd`: `CAB_SLOTS`,
  `capture`, `put`, `migrate`); regras com posse/encaixe/Fama em `BuildOps` (`scripts/data/build_ops.gd`: `switch_to`,
  `default_build`, `plan`, `paint_allowed`, `clean_decals`). Encaixe novo cai na CARGA: se for da cabine, ponha em `CAB_SLOTS`.
- **Troque cabine/carga sempre por `GameState.select_cab/select_body`** (guarda a montagem que sai). Escrever
  `profile["cab"]`/`profile["body"]` direto (testes, `--demo`, `race_demo`, `bot_client`) NAO guarda: as pecas vao junto
  (comportamento antigo, de proposito para a depuracao). `buy_body` comeca a carga de fabrica. Canter: a chave da cabine
  e "canter" (`BuildOps.cab_key`).
- Pintura: `TruckNode.set_paint_colors(carga, cabine)`; `set_paint_color(c)` = as duas iguais (bots/rivais). `PaintSplit`
  divide as malhas `paint_white*` pelo corte `box.front_z - 0,03` (so quando as cores diferem; cache por malha).
  Sonda `godot --headless --path game -s res://tools_dev/probe_t273.gd -- [--truck=leve:jac] [--verbose]`.
- Acoes de rede (protocolo 24): `select_body`, `select_cab`, `set_paint` ("cab|body:#hex"), `set_decals` (JSON),
  `set_light_pattern`, `save_preset`/`load_preset`/`delete_preset` ("cab|body:nome", `ProfileBuilds.split_arg`). A
  garagem nao escreve mais pintura/adesivos/luzes direto no perfil (o `s_profile` desfazia online).
- Garagem: MODELO > SALVOS (`ui/garage_presets.gd`: parte fixa no `left_fixed`, cartoes na rolagem, ficha com o que
  falta); PINTURA tem CARGA / CABINE (`GarageShop.paint_part`); `GaragePreview.set_paint(hex, part)`; o palco recria o
  caminhao sozinho se o perfil mudou de carga/cabine (`GarageStage.refresh_truck`).
- Save: NUNCA suba `SAVE_VERSION` (o `load_profile` cria perfil novo com outra versao). Campos novos = opcionais +
  `ProfileBuilds.migrate`. Conferir um perfil real sem tocar nele: `godot --headless --path game -s
  res://tools_dev/check_migrate_t273.gd -- --profile=ABS.json` (migra uma copia e compara; imprime `MIGRATE_T273 OK`).
- Testes `-- --only=t273` (`test_builds_t273.gd` com a fixture `tests/fixtures/profile_v1_t273.json`, espelho
  cliente -> servidor, pintura em 2 cores; `test_garage_presets_t273.gd` na garagem de verdade). Prints:
  `bash tools/capture_t273.sh [PASTA] [RES ...]` (`--demo --t273=<passo>`, `GarageDebugT273`).
- Armadilha: `const X := ClasseGlobal` nao compila ("isn't a constant expression"): use o nome da classe direto.
- Armadilha: teste que monta `TruckNode` precisa de `const IN_TREE := true` (sem arvore o `_ready` nao roda e `model` e null).

## Peças retiradas, compatibilidade real e grade × frisos (T-272 etapa 3)

- Retirar peça: id em `RetiredParts.IDS` (+ encaixe que ficou vazio em `SLOTS`); NUNCA apague o `.tres`/`.glb`/entrada do
  catálogo/nome/miniatura (preço do reembolso, saves antigos, rede). A migração (`GameState._retire_old_parts`) devolve o preço
  cheio, limpa `owned`, `part_style`, `installed` e as montagens `builds`; com o modo de teste ligado paga em `money_real`.
  Tire o encaixe também de `GarageDecoNav.AREAS`. Troque a peça em demo/debug (`apply_demo_profile`, `GarageDebug.DEMO_PARTS`,
  `race_demo.gd`, `result_screen.gd`) e nos testes.
- "Cabe?" = `PartRules.fits(d, body, cab)` / `reason_key` (fábrica, `PartDef.fit_cabs`/`fit_bodies`, encaixe medido).
  `GameState.can_buy`/`can_install` recusam com motivo pt-BR; `refusal_reason(acao, arg)` vai no `s_error` do servidor.
  Bots/rivais: `TruckConfig.bot_part_ids(seed, body, cab)` e `PartRules.fitting_ids(ids, body, cab)`.
- Exclusivos: `PartRules.EXCLUSIVE` (grade × frisos); `drop_conflicts(installed, slot_que_entrou)`; perfil com os dois fica
  com `KEEP_ON_CONFLICT` (a grade). Prévia (`GaragePreview.loadout`) e modelo salvo (`BuildOps.plan`, motivo `conflict`) seguem.
- Conferir um perfil real sem tocar nele: `godot --headless --path game -s res://tools_dev/check_migrate_t272e3.gd --
  --profile=ABS.json` (`MIGRATE_T272E3 OK`). Prints `bash tools/capture_t272e3.sh` (`--slot-list` abre a lista de encaixes,
  `--retired-demo` mostra o aviso do reembolso). Testes `-- --only=retired_t272`; rede `bash tools/net_test.sh` (`T272E3_REDE`).
- Armadilha: o Godot do Marco pode estar ABERTO e gravando o `profile.json` real durante a sessão (código antigo carregado):
  compare sempre com o backup do scratchpad antes de concluir que foi uma ferramenta sua.

## Frente da T-272 etapa 4a (grades por família, extensões, faróis auxiliares, frisos, LED do retrovisor)

- `FrontFit` (`truck/front_fit.gd`, fits `lip`/`aux`/`trim`): a forma é feita no jogo (`FrontMesh` extends `SkirtMesh`) pela
  frente do para-choque INSTALADO (`BumperFace.of_model`: peça no `SOCKET_front_bumper` ou o clássico no `MOUNT_FRONT_BUMPER`,
  medida por raios com cache no nó; sem peça = grade de fábrica do encaixe `front_lip.face`). Contas puras em `FrontShape`
  (`lip_spans`, `aux_spot`, `aux_cap`). `TruckNode.apply_loadout` monta extensão e faróis por ÚLTIMO (`FrontFit.ordered`).
- Regra "cabe?" dos faróis: `PartRules.reason_key(d, body, cab, installed)` → `reason.unfit_bumper`; `aux_room` do catálogo =
  lista de cabines com lugar; `PartRules.drop_dependents` (GameState.install/uninstall/preview) tira os faróis ao trocar para
  um para-choque sem lugar. Ficha: aviso `AuxDrop`. Grades: `PartDef.fit_cabs` → `reason.unfit_cab`; frisos sem encaixe →
  `reason.unfit_trim`.
- LED do retrovisor: `MirrorLed.apply(n, entry, style)` antes do `_finish_part`; estilo `ledopt` (1/0), `GameState.set_part_ledopt`
  (paga `led_option.price` só na 1ª vez), ação `set_part_ledopt`; garagem `GarageDecoStyle._led_option`. `shot_t231.gd --ledopt=id:1`.
- Conferência: `FrontFit.problems` (contato por raios ≤ 1,2 cm sem entrar, zonas protegidas, chão ≥ 0,14 m), em
  `PartFit.check_part`; testes `-- --only=front_t272`; relatório seção "frente T-272 e4a". Prints `bash tools/capture_t272e4a.sh`.
- Armadilha: `RegEx.create_from_string("_\d+$")` não compila (escape inválido na string do GDScript): use `"_[0-9]+$"`.
- Armadilha: o modelo carregado por `PartFit.load_model` NÃO passou pelo `StockClean`: a malha do caminhão ainda tem as
  luzinhas da sobrancelha; para conferir contato com a chapa, monte a malha sem as malhas `lamp_*` (`FrontFit._truck_mesh`).
- Protocolo 26.

## Teto e laterais da T-272 etapa 4b (deque HAYATE, contorno grande, escada, para-lamas, degraus com LED)

- Para-lamas: `FenderFit` (`truck/fender_fit.gd`, fit `fender`, encaixes `fenders_r/l` com `axles`: zc, yc, r, x_in/x_out,
  x_lim, r_in, `room` a cada 5°). Um arco por eixo de trás feito no jogo (FrontMesh); `outer_radii`/`runs` = contas puras.
  O lado esquerdo NÃO é espelhado (vem medido do lado dele: `apply` zera a escala). O para-lama de fábrica some pelo anel
  (`FenderFit.stock_rings` + `FrameFit.hide_stock(..., rings)`, rodas nunca, `_is_wheel`); `TruckNode._after_frame_parts`
  liga quando há peça de fit `fender`. Conferência `FenderFit.problems` (caixas + vértice fora do cilindro do pneu, mesmo
  com a isenção `fenders` na zona da roda + nada abaixo de 0,10 m), chamada no `PartFit.check_part`.
- Deque nas HAYATE: `DeckTail.add` (no `SocketSeat.seat`, depois do `_seat_deck`): plataforma `SEAT_tail` até o
  `roof_end_z` quando o teto livre atrás do deque passa de 0,60 m. Malha no espaço do deque (inversa do transform).
- Contorno grande: encaixe `box_light_*` com `strip_w` 0,06 / `strip_t` 0,045; módulos em `accessories/boxlight_t272/`
  (dash 0,30 m; bulb/block/neon 0,45 m: `stretch.mid`). Triângulos do catálogo = módulo × pior caso de módulos lido dos encaixes.
- Degraus com LED: clássicos (`MOUNT_STEP_*`) com `style: "deco"` (cor do LED pela garagem); `led_of` = id do aprovado.
- Testes `-- --only=side_t272`; prints `bash tools/capture_t272e4b.sh [prints|folhas|tudo] [PASTA_MEDIA_DOCX]`.
- Armadilha: `test_ladder_cargo_t267` conta luzes atrás da escada: passe o modelo pelo `StockClean.strip` antes (as luzinhas
  que o jogo tira não contam). `test_accessories` espelho: fit `fender` = lado L medido (escala +1, centro em x < 0).
- Armadilha: `make_thumbs_t271.gd` com muitas peças pode deixar a janela "Não respondendo" por minutos; rode em lotes
  menores em segundo plano e confira a linha `THUMBS ok=`.

## Vozes dos rivais e botão de voz (T-276)

- Dados: `data/voices/lines/line_XX.tres` (`VoiceLineDef`: ja/romaji masculino, `ja_f`/`romaji_f` feminino, pt, tom,
  gatilhos, intensidade, `strong`, duração alvo), `data/voices/voices/<id>.tres` (`VoiceDef`: gênero, idade, arquétipo,
  24 falas, `overrides` "ja|romaji|pt|dur" — o educado fala keigo), `data/voices/voice_rules.tres` (`VoiceRules`: recargas,
  chances por gatilho). **Fonte dos textos = `tools/gen_voice_data_t276.py`** (`python -I`); depois rode
  `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd` (regrava `docs/AUDIO_VOZES.md` e
  `docs/audio_vozes.csv`; o teste confere o número de linhas do CSV).
- Sim (puro, roda no servidor): `sim/voice_bank.gd` (texto por voz, `pick`, roda `wheel_line`, `substitute` para "Falas
  fortes", `audio_path`), `sim/voice_triggers.gd` (eventos + estado → pedidos; só bots), `sim/voice_director.gd` (regras;
  `step(sim, evs)` devolve eventos `voice`; `request_player`; `inject` para testes). Nunca dentro do `RaceSim.step`: o
  cliente online não pode gerar falas (o servidor manda).
- Apresentação: `road3d/voice_race.gd` (cola na corrida: diretor offline, V/botão/roda, abertura), `audio/voice_player.gd`
  (1 fala por vez, barramentos Voice/VoiceRadio/VoiceTunnel do `AudioBus._setup_voice_buses`, ducking `AudioBus.set_duck`),
  `ui/hud/voice_subtitle.gd`, `ui/hud/voice_wheel.gd`. Botão de toque `voice` em `TouchControls.button_layout`
  (`LocalInput.touch_voice*`). Garagem `ui/garage_voices.gd` (chamado no fim de `GarageHorns.build`).
- Arquivos: `assets/audio/voices/<voz>/<voz>_<fala>.ogg` (.mp3/.wav também). Falta arquivo = `VoicePlayer.play` devolve
  false e a legenda aparece (sem aviso no console).
- Depuração: `-- --voice-log` imprime `VOZ t=... caminhao=... fala=... gatilho=... audio=... lugar=0|1|2`;
  `--no-strong-voices`; cena `scenes/tools/voice_test.tscn` (`-- --burst` sem tela imprime `VOICE_TEST`).
- **Armadilha**: a fala da abertura cheia é tocada pelo `VoiceRace` (cliente), não pelo diretor; por isso o diretor com
  `skip_start` deixa o rival 3 s quieto na largada (`START_QUIET_S`).
- **Armadilha**: `BotDriver.provoke` não pode mudar a sequência do RNG do bot: o sorteio do duelo é sempre feito e só a
  comparação muda (senão os testes de corrida mudam de resultado).
- Testes `-- --only=voices_t276`; rede `tools/net_test.sh` (linha `T276_REDE`).
- **Duração real (T-280)**: o diretor segura o canal por `VoiceBank.duration` = maior entre o alvo (`VoiceLineDef.duration`/override)
  e a duração REAL do .ogg (`VoiceDef.audio_durations`). Depois de gerar/trocar qualquer fala rode
  `python tools/gen_voices.py --durations` (mede no Blender, grava `game/data/voices/audio_durations.json` e roda o
  `gen_voice_data_t276.py`); o teste `voices_t280` falha se faltar. 72 dos 78 arquivos eram mais longos que o alvo.
- **Armadilha**: `VoiceRules.current()` devolve o .tres em cache (o mesmo objeto para todos): em teste, `d.rules = d.rules.duplicate()`
  antes de mudar recargas, senão vaza para os testes seguintes.
- **Voz nova com jeito próprio (T-292)**: escolha um dos 5 perfis (as 24 falas) e dê o texto da voz em `VOICE_TEXT`
  (`gen_voice_data_t276.py`, "ja|romaji|pt|dur" por fala, mesmos ids), a marcação do v3 por tom em `VOICE_TAGS` e a
  nota de direção em `VOICE_NOTE` (`tools_dev/gen_voice_docs_t276.gd`), o nome da garagem em `voice.name.<id>` (i18n;
  sem a chave fica o nome do arquétipo), prévia/alvo de F0/`SPREAD_PREF`/`DESIGN_SETTINGS` em `tools/gen_voices.py`.
  Voz nova muda o sorteio dos bots (`VoiceBank.bot_voice` pela semente, servidor e cliente): **sobe o protocolo**.
- Voice Design em 2 passos: `--design VOZ --previews-only` (gera e mede as 3 prévias; ~107 créditos) → ouvir/comparar
  com `python tools/voice_compare.py --new VOZ` (timbre MFCC, F0, melodia contra as vozes que existem) → `--adopt VOZ
  --pick N` (cria sem novo gasto). **Armadilhas**: a prévia precisa de ≥ 100 caracteres (HTTP 422); prévia só de
  exclamações + "tenor" deu voz de menino (270–350 Hz) e "soft, delicate girl" deu voz infantil (420–450 Hz): diga
  "clearly male, mid-range, not a boy" / "natural medium pitch, not childish" e use frases normais na prévia.
- **Outra PESSOA, não outro tom (T-294)**: o Voice Design devolve sempre o mesmo "falante médio" (6 masculinas a
  0,08–0,65 entre si). Para vozes distintas use a biblioteca: `python tools/voice_library.py --fetch` (prévias grátis,
  filtro ja-JP/custo 1×/sem moderação/aviso ≥ 365 d) → `python tools/voice_compare.py --library male` e a matriz
  `--matrix [--v2]` (referência FIXA `tools/voice_timbre_ref.json`: mesma pessoa ≈ 0,07, pessoas diferentes ≈ 1,0) →
  `--add VOZ=ID` (vira `cfg["candidates"]`, modelo eleven_v4) → `tools/voice_personas_t294.py` (texto/ritmo por
  personagem) → `gen_voices.py --candidate` (grava em `assets/audio/voices_v2/`; o jogo não muda) → `--export`
  (`candidates.json`, botão NOVA da `voice_test.tscn`, classe `VoiceCandidates`). **Armadilhas**: a medida em 3 falas
  curtas gritadas é dominada pela entrega (mesma pessoa 0,1–0,7): decida pelo falante (prévia longa) e pelo ouvido;
  "middle-aged" contém "aged" (filtro de idade por palavra pega errado); `aud` não grava WAV S16 (use `wave` no
  voice_post); o `--write-movie` precisa da pasta já criada; não copie nome/descrição da biblioteca para docs.

## T-272 etapa 5: rodas girando (sonda e armadilhas)

- Sonda `tools_dev/probe_wheels_t272.gd` (55 combinações × pneu + 6 peças de roda; base ortonormal girando, centro da
  roda parado, peça fora do eixo, elipse e aro torto); as funções `measure`/`shape_of` são estáticas e o teste
  `tests/test_wheels_t272.gd` usa a sonda por `preload`.
- Pontos `MOUNT_WHEEL_*` são do eixo: `TruckKit._fit_body` não os estica (`TruckKit.is_axle_mount`). Peça de roda fica
  sempre no centro do eixo (`TruckWheels.part_transform` só usa a distância ao longo do eixo do ponto).
- Armadilha: `for arr in [a, b]: arr.resize(n)` NÃO muda `a`/`b` quando são Packed*Array (são valores): o laço mexe em
  cópias, o índice estoura e cada erro impresso deixa o script minutos parado.
- Armadilha: `var x: Array[Node3D] = [] if c else f()` dá SCRIPT ERROR (Array sem tipo) e o `_process` do `-s` para sem
  sair (processo fica pendurado): use `if`.
- Armadilha: GDScript não tem `%e` nem `%+f` no `%`: o texto sai sem formatar.
- `shot_t231.gd --spin=GRAUS [--steer=x]` gira as rodas no print; vistas `wheels_rear` e `wheel_front` pela posição real
  das rodas de fora da direita. Sequência antes/depois: `bash tools/capture_t272e5.sh` (o "antes" roda num worktree).

## T-272 etapa 6: traseira, placas e LED da porta (T-279)

- Para-choque traseiro: `RearFit` (`truck/rear_fit.gd`; encaixe `rear_bumper.rear` medido no Blender): `apply` (escala pela
  largura; `align: top_front` põe o topo-frente da peça no ponto, usado pelo clássico `rb_decorative`), `add_hidden`
  (conjunto de fábrica some com peça), `strip_plate` (retângulo branco da placa de fábrica, P8, no `_ready` depois do
  `StockClean`), `update` (suportes `RB_MOUNT` na cor `plastic_black`). Tudo junto em `TruckNode._refresh_stock` (um só
  `FrameFit.hide_stock` para espelho + para-lama + para-choque).
- Placas: `PlateFit` (`truck/plate_fit.gd`, fit `plate`, encaixes `plate_front`/`plate_rear`, lugares `plate_front`/`plate`).
  `AccessoryCatalog.attach` só pendura; quem põe no lugar é `TruckNode._place_plates` → `TruckPlateSpots.spots` →
  `PlateFit.place` (+ `tint_holders`). A placa (quad do `LicensePlates`) só aparece com moldura comprada (ou `show_plates`/
  `factory_deco`). `PlateSpot.triangle_meshes` ignora malhas sob `SOCKET_plate_*` (`PlateSpot.in_plate`).
- **Armadilha**: raio "de dentro" acha a face da FRENTE de um bloco (tanque: placa ficava dentro do bloco de trás). Use
  `PlateSpot.surface_z_window` (raio vem de longe, 1º toque, aceita até 2 raios num pino saliente).
- **Armadilha**: `FrameFit._without` deixa um triângulo degenerado [0,0,0] quando a superfície fica vazia: em teste que conta
  triângulos "que sobraram", pule os degenerados.
- Sonda `godot --headless --path game -s res://tools_dev/probe_rear_t272.gd -- [--only=stems] [--parts=ids] [--verbose]`;
  testes `-- --only=rear_t272`; prints `bash tools/capture_t272e6.sh` (o "antes" num worktree; vistas `rb_*`, `plate_close`,
  `plate_low`, `plate_fclose`).

## T-281: faróis auxiliares em qualquer para-choque

- Lugar = `FrontShape.aux_place(f, r, y_cap, x_cap)` na frente medida (`BumperFace.of_model_with_lip`: para-choque + extensão
  montada): modos `face` (como a 4a), `under` (pendurado, alça até `BumperFace.bottom_y`, grade com `bot` medido por raio de
  baixo), `tight` (folga mínima, janela redonda), `top` (em pé no topo, `top` medido por raio de cima, por dentro de
  `FrontShape.aux_x_cap(data)` = borda de dentro dos faróis da cabine). O nó guarda `aux_mode`/`aux_spot` e os contatos
  `front_contacts` (frente), `front_contacts_up` (alça) e `front_contacts_down` (pé), conferidos em `FrontFit.problems`.
- Regra: catálogo `aux_room` (agora pela medida, sem filtro de desenho) + `aux_stock_block` das extensões (de fábrica +
  extensão sem lugar) → `reason.unfit_bumper_lip`. Regerar: `tools_dev/front_t272.gd -- --room=ABS.json` e
  `python -I tools/apply_aux_room_t272.py ABS.json` (o diff do catálogo deve tocar só `aux_room`/`aux_stock_block`).
- `FrontFit.ordered`: extensão ANTES dos faróis (os faróis medem a extensão). Sonda `tools_dev/probe_aux_t281.gd` (`--map`
  desenha a grade: `.` vão, `#` estrutura, `*` luz). `shot_t231.gd --rules` (só o que a loja deixa) e `--label=`.
- Armadilha: `var a: Array[String] = [x] if c else [y, x]` dá SCRIPT ERROR e o executor de testes conta o teste como "ok":
  procure `SCRIPT ERROR` na saída, não só a linha final.
- Placa traseira pendurada fora do meio por modelo: `TruckPlateSpots.HANG_X` (tanque = lado esquerdo).

## T-282: segunda parte do teto (baú/cilindro) por cima ou por baixo do deque

- Lugar `roof_box` (`RoofBox`, `truck/roof_box.gd`): peças com socket `andon` e `stack.kind = "roofbox"` (catálogo
  `roofbox: box|cylinder`, `deck_tail` liga/desliga o `DeckTail`). `RoofBox.roles(defs, styles, data)` decide no
  `TruckNode.apply_loadout` quem vai no 2º nível (`_mount_top`): POR CIMA = a peça em cima do deque; POR BAIXO = o deque em
  cima dela. `DeckStack.fits` com roofbox = só a altura (`SocketSeat.stack_fits`), sem a tabela `stack_fit.json`.
- Estilo `pos` (`GameState.set_part_pos`, ação `set_part_pos`, protocolo 28). Exclusivo com `andon_top` (PartRules.EXCLUSIVE +
  `install_top`). Prévia: `GaragePreview.pos_override` + `styles(gs)` (o palco usa); ficha `ui/garage_roof_box.gd`
  (`RoofPos`, `Pos_top`/`Pos_under`); `buy_install` grava a posição vista.
- Prints: `shot_t231.gd --pos=id:under --view=roof_stack` (vista pelo SOCKET_andon); garagem `--preview=ID --preview-pos=under`.
- Armadilha (de novo): `var a: Array[String] = [x, y] if c else [y, x]` = SCRIPT ERROR; use `reverse()`.
- T-450 (RoofPerch): deques de caixa com `base` = false (Deque com sobrancelhas neon, Capa de teto com 3 luzes) levam o baú
  POR CIMA em 4 pés cromados, via `CrestStack.add_posts` (agora público). `RoofBox.why_not` devolve o motivo quando não cabe:
  `no_deck`, `top_shape`, `too_tall` ou `under_shape` (textos em `garage.roof_pos.why.*`). A ficha mostra a posição real
  (`GarageRoofBox.effective`). Sonda: `game/tools_dev/probe_roofbox_t450.gd -- --bodies= --cabs= --verbose`; teste
  `-- --only=roofbox_t450`; capturas `bash tools/capture_t450.sh`. Peças novas (só troca/acrescenta as próprias entradas no
  `catalog.json`): `blender -b --factory-startup -P blender/scripts/build_t450_parts.py -- [--only ids]`.

## T-283: cargas abertas (caçamba, graneleira, Lona verde)

- Encaixes medidos em `blender/scripts/lib/t283_measure.py` (raios só na malha da face; `clear_ladders` tira o LED de
  trás da escada da quina): caçamba `mural_*`/`rear_paint`/`dump_cover`; graneleira/lona `gate_r/gate_l/gate_rear`; as três
  `box_light_r/l/rear`. Mudou malha de carga aberta? `build_sockets.py -- --only dump_chata,...`.
- Tampas: `GateFit` (montada no `TruckNode.apply_loadout`, não no `AccessoryCatalog.attach`, porque depende do estilo
  `img`: color | factory | id de mural/pintura que o jogador tem; meta `gate_img`). `GameState.set_part_img`, ação
  `set_part_img` (protocolo 29). Ficha `ui/garage_gate.gd`. Mural na graneleira: compra liberada, instalação recusada
  (`reason.use_gates`; `GameState._fit_key`).
- Caçamba tapada: `DumpCover` (lona feita no jogo pela caixa `dump_cover.bed`), peça grátis `dump_tarp_roll`.
- Peças de fábrica NOVAS para quem já tinha o modelo: `factory_granted_t283` (a graneleira é grátis e não está em
  `owned_bodies`: o laço usa `body_owned`); `select_body` chama `_grant_factory_parts` antes de trocar.
- `shot_t231.gd --img=gate_paint_r:mural_ryu_kumo`; prints `bash tools/capture_t283.sh`; testes `-- --only=open_t283`.

## T-288: retrato do duelo desenhado e proposta do neon de chão

- Retrato das faixas do duelo = `assets/textures/duel/driver_base.png` + `driver_shirt.png` (256 px, camisa em cinzas que o
  `DuelBand._crest` multiplica pela cor do caminhão; o desenho olha para a esquerda e a faixa do jogador espelha). Desenho em
  `tools_dev/duel_art_driver.gd` (kit da T-204, tela 1024 com `VIEW_ORIGIN`/`VIEW_ZOOM`); gerar com
  `godot --path game -s res://tools_dev/make_duel_art.gd -- --only=driver` (janela) e conferir os `.import` (`compress/mode=2`,
  mipmaps). Print grande nas 3 cores: `-s res://tools_dev/shot_bust_t288.gd -- --out=ABS.png`. `DuelBust` não existe mais.
- Proposta de peça SEM entrar no catálogo: estender o `shot_t231.gd` (`extends "res://tools_dev/shot_t231.gd"`, sobrescrever
  `_mount` chamando `super._mount(j)` e montar a geometria por código). Exemplo `tools_dev/proposal_underglow_t288.gd`
  (`--ug=MODELO:cor`; trechos `side_skirts_*.runs` cortados pelas rodas reais `t.wheels.wheels`: algumas cargas têm UM trecho
  que passa atrás dos pneus). `bash tools/capture_t288.sh [neon|folhas]`.
- `len` é função global do GDScript: não use como nome de parâmetro.

## T-291: neon de chão entre as rodas (4 peças novas)

- `UnderglowFit` (`truck/underglow_fit.gd`, fit `underglow`, encaixe `side_skirts_r/l`, .glb = `fender_mats.glb` só pelos
  materiais): `layout(data, side)` = linha do neon {x, y, spans} pelos `runs` da saia, cortada pelo pneu na altura da peça
  (`tyre_half`, zona `wheel_*` + `TYRE_GAP`), topo `AXLE_GAP` abaixo do eixo e trechos bloqueados da TABELA
  `truck/underglow_fit.json`. Desenho por `underglow.kind` (tube/dash/twin/led) com `FrontMesh`; mancha no chão = malha
  `<id>_floor_glow_floor_ug` (material `glow_*`: `AccessoryGlow`; `UnderglowFit.is_floor_glow`).
- Tabela: `godot --headless --path game -s res://tools_dev/measure_underglow_t291.gd [-- --check]` (triângulos da malha real
  na laje da linha, `UnderglowCheck.measure`). Rode de novo se mudar a malha de um caminhão, os encaixes ou as constantes
  da linha (`UnderglowFit.params()` vai gravado; o teste acusa).
- Conferência `UnderglowCheck.problems` (no `PartFit.check_part`): zonas/pneu, chão ≥ 0,15 m, caixa de cada elemento ×
  triângulos (`tri_hits_box`). A malha do `PartFit.load_model` NÃO passou pelo `StockClean`: o neon de fábrica (lamp_cyan
  em x = ±0,98) está lá; por isso as superfícies `lamp_*`/`glow_*` ficam fora da conta.
- Sonda `godot --headless --path game -s res://tools_dev/probe_underglow_t291.gd -- [--only=base_chata,canter] [--why]`
  (`--why` diz qual malha/material cada elemento cruza). Dados: `python -I tools/gen_t291_data.py` (.tres, pt-BR, catálogo;
  triângulos do pior caso vêm da sonda). Prints `bash tools/capture_t291.sh [prints|garagem|folhas|tudo]`. Testes
  `-- --only=underglow_t291`. Rede: `T291_REDE` no `tools/net_test.sh`.
- Armadilhas: `AABB.grow(-x)` em caixa achatada (LED = quadrado) dá "AABB size is negative" a cada chamada (use
  `UnderglowCheck.shrunk`); `\` para quebrar linha dentro de lambda num `.filter(func...)` dá Parse Error; o `AccessoryGlow`
  procurava a cor só em `LightPatterns.ANIMATED` e o LED com lente (`lamp_x@lens`) deixava o chão preto (agora
  `is_animated`); peça comprida rente ao chão: meta `no_tilt` (amassada não gira, `TruckNode.set_part_state`).
- T-386 (neon encostado no chassi): a linha sobe até `ceil - TOP_GAP`. O `ceil` fica na tabela `underglow_fit.json`
  (`game/assets/vehicles/dekotora/truck/underglow_fit.json`) e é medido por `UnderglowCheck.ceiling` (moda de raios para cima).
  `KIND_TOP`/`kind_raise` por desenho (cada um sobe até o topo dele encostar). Com a linha subida vale `INSET_LIFTED` 0,28.
  `SLAB_TOP` precisa ser menor que `TOP_GAP`.
- Sonda: `godot --headless --path game -s res://tools_dev/probe_underglow_ceil_t386.gd -- [--only=base_chata] [--profile] [--cut=z] [--short]`.
- Armadilha: os raios do `ceil` têm de cobrir a mesma largura da laje (`SLAB_X`); com raios mais estreitos, a caçamba, o tanque
  e a lona ficavam bloqueados quase inteiros.

## T-289: APK em cópia limpa e medidor de desempenho

- APK de teste (só quando o Marco pedir): `bash tools/export_apk_clean.sh [PASTA_DA_COPIA] [SUFIXO_DO_ANTERIOR]` (sai do
  HEAD; avisa se `game/` tem mudança sem commit). Instalar: `adb install -r builds/kaido-bakuso-debug.apk`.
- Medidor: `PerfProbe` (`scripts/debug/perf_probe.gd`) criado pela `race_scene_3d` quando `PerfProbe.enabled()` (build de
  debug + Opções > Avançado, ou `-- --perf` no PC). Relatórios em `user://perf/` (no celular:
  `adb shell run-as com.gdm.chromedynasty cat files/perf/resumo.txt`), logcat `PERF_T289`. Testes `-- --only=perf_probe`.
- Armadilha: `PackedFloat32Array` dentro de um Dictionary é VALOR: `(d[k] as PackedFloat32Array).append(x)` não muda nada;
  pegue, mude e guarde de volta. `--only=` aceita um filtro só (lista com vírgula = 0 testes).
- O print do menu `--screen=options` mostra "Parse Error ... race3d.tscn:6" ao sair (já acontecia no HEAD da T-288: a
  leitura da corrida em segundo plano é cortada pelo fim do print); não é erro do jogo.

## Som do motor pelos favoritos do Marco (T-298)

- Análise "o que os favoritos têm em comum": `python -P tools/audio_t298_analyze.py [extra.wav ...]` (mede as demos de
  `docs/audio_t197|t220|t260`, marca os 8 favoritos, tabela de efeito e "distância aos favoritos" dos extras).
  **Armadilha**: `docs/audio_t298` repete nomes da T-197 (`depois_6cil_cabine`...); o script prefixa os extras com a pasta
  (`t298/...`), senão um sobrescreve o outro no dicionário.
- Gravar antes × depois do jogo: `bash tools/render_t298_audio.sh antes|depois|eleven` (Movie Maker, janela; roteiro DIRIGIR).
  Grave o "antes" ANTES de mexer em `game/` (cada gravação abre um Godot novo, que lê os arquivos do momento).
- Camada de ronco aberto só no caminhão do jogador: `"open_near_only": true` em `EngineSounds.SYN_EXHAUST` (rivais = `positional`).
- Regerar uma voz dos loops: `python -P tools/synth_truck_audio.py --only syn_i6_` (o filtro `i6` pega também o `i6t`).

## Menu principal novo e nome do jogo (T-300)

- Nome: `config/name` = "Chrome Dynasty: Truck Dekotora", mas a pasta de dados continua a antiga por
  `config/use_custom_user_dir=true` + `custom_user_dir_name="godot/app_userdata/Kaido Bakuso"` (minúsculo: igual no Windows,
  que não liga para maiúsculas, e no servidor Linux). **Nunca** tire isso: o perfil do Marco "sumiria". Package id continua.
- Logo: `ChromeLogo` (`ui/components/chrome_logo.gd`, um shader; as passadas do texto são marcadas pela cor do vértice:
  magenta = cromo, ciano = dourado) + `NeonSeal` (爆走). Splash: `scenes/tools/make_splash_t300.tscn` (precisa de janela).
- Padrões japoneses: `JpPattern` (seigaiha/asanoha/kumo/sakura/kikko; `JpPattern.FUNCS` é reaproveitado pelo shader das faixas).
- Menu: `ui/menu/menu_home.gd` (layout), `menu_banner.gd` (Button: foco = hover; `quiet` no 1º foco não move a câmera;
  `finish_confirm()` = fim dos 0,3 s, os testes chamam direto), `menu_banner_look.gd` (visual de cada faixa), `menu_plates.gd`,
  `menu_radio.gd`, `driving_diary.gd`. Fundo: `MenuBgTruckStop` + `MenuStopBuild` (peças), `MenuStopGround` (chão molhado com
  reflexo falso das luzes registradas por `add_light`, máx. 12), `MenuStopLife` (chuva, vapor, insetos, escape, carros, trem).
- `MenuBackdrop.focus_spot(id)` / `spot_frame(id)` (`len_k: 0` = lugar fixo; 1 = segue o comprimento do caminhão), movimento
  de grua automático (sobe e recua enquanto o alvo está longe), parallax, `honk()`, `truck_hit(pos)`.
- Depuração: `-- --menu-focus=ID`, `--menu-horn`, `--menu-train`, `--screen=diary`, `--menu-tour=PASTA [--tour-every=S]
  [--tour-no-frames] [--tour-ids=a,b]` (prints de cada lugar + quadros da transição; com `--write-movie X.avi` vira vídeo),
  `--perf` também no menu (PerfProbe, rota "menu_principal"). Folha de contato sem Pillow:
  `godot --headless --path game -s res://tools_dev/contact_sheet_t300.gd -- --out=X.png --cols=3 --w=640 A.png B.png`
  (passe os caminhos num array do bash: a pasta do usuário tem espaço).
- **Armadilha**: `sign` é função global do GDScript (não use como nome de função estática: "Too many arguments for sign()").
- **Armadilha (teste de toque)**: num teste sem quadros, rode `notification(Container.NOTIFICATION_SORT_CHILDREN)` nos
  containers e converta a posição com `root.get_final_transform() * pos` antes de `push_input` (base 960x540 -> janela).
- **Armadilha (índice do git compartilhado)**: outro agente commitando ao mesmo tempo usa o MESMO índice; prepare os seus
  blobs só imediatamente antes do seu commit.
- **T-323 (casinha de Fretes e loja da Campanha)**: `MenuStopT323` (glb de `build_t323_menu.py`, sem imagem dentro:
  materiais trocados pelo NOME da superfície em `materials(q)`), `MenuStopTerrace` (mapa de papel, piso, luminária,
  fumaça), `FreightClerk` (idle/greet/bow; `greet()` espera 0,9 s a câmera chegar; `bow()` pelo `stage.on_screen("market")`)
  + `ClerkLook` (SkeletonModifier3D: pescoço 40% / cabeça 60%, máx. 50°). `-- --no-t323` volta às caixas. Num teste sem
  quadros: `clerk._process(dt)` e `clerk.anim.advance(s)`; câmera assentada = `focus_spot(id)` + `_place_camera(1.0)` 3×.
  Prints `bash tools/capture_t323.sh` (o aceno aparece com `--shot-delay` ~2,3 s). Testes `-- --only=menu_t323`.
- **T-329 (prédio grande + garagem nova)**: `MenuStopT329` (glb de `build_t329_menu.py`; materiais `t329_*` + os `t323_*`
  da oficina por dentro, trocados pelo nome). Portas = nós `Gate_A/B` (origem na base): `MenuStopT329.roll(garage, k)`.
  Sem a luz rebatida do Ultra (SDFGI) o interior fica escuro no Compatibility: ganho da luz por qualidade (`inside_gain`,
  meta "gain" na OmniLight). `-- --no-t329` = menu da T-323 (`--no-t323` desliga as duas). Prints `bash tools/capture_t329.sh`,
  testes `-- --only=menu_t329`. **Armadilha**: nas prévias do Blender (Eevee) as faces de trás aparecem (sem culling): o
  que parece buraco/faixa escura na prévia pode não existir no Godot; confira sempre no print do jogo.

## Personagem 3D do rival (T-301)

- Modelo: `blender -b --factory-startup -P blender/scripts/build_t301_rival1.py [-- --only glb,portrait,preview]` (lê o .fbx
  de `docs/Referencias/chefe_01/Rival1`, fora do Git; textura 1024/512, animação renomeada para "idle"). Depois do
  `--import`, as texturas extraídas do .glb vêm em compress/mode=0: ponha `compress/mode=2` e `detect_3d/compress_to=0`
  nos `.jpg.import` e importe de novo (ETC2 no celular; o teste confere).
- `RivalFigure.create(id)` (`scripts/people/rival_figure.gd`; ids em `MODELS`/`PORTRAITS`), `RivalDef.figure` liga o rival
  ao modelo. `RivalPortrait.make(rival, legenda, largura, compacto)` = "foto" no estilo do menu (sem figura = piloto
  desenhado da T-288). `CampaignBriefing` = tela da Campanha. `DuelIntro.rival_figure` + `FIGURE_MIN_QUALITY`/`FIGURE_POS`.
- Depuração: `-- --rival-figure=rival1|none` na corrida (qualquer rota), `--screen=campaign` no menu.
- **Armadilha**: não sobrescreva `name` no `_ready` de um Control que outra tela procura pelo nome (`BossPlate`).
- **Cigarro aceso (T-316)**: `LitCigarette` (`scripts/people/lit_cigarette.gd`) num `BoneAttachment3D` filho do `Skeleton3D`
  do modelo (`RivalFigure.CIGARETTE`: osso, ponta do filtro e direção no espaço do osso). Achar um ponto no rosto:
  `tools_dev/rival_closeup_t316.gd -- --markers=x,y,z;...` (bolinhas coloridas no espaço do osso da cabeça, com janela).
  Mesmos números no Blender: `blender/scripts/lib/t316_cigarette.py` (glTF do Rival1 sem correção de eixo dos ossos).
- **Armadilha (brilho sem luz)**: material `UNSHADED` ignora `emission`; para brilhar use `albedo_color` HDR (> 1) e mantenha o
  verde < 1, senão o laranja satura para amarelo (tonemap linear).
- **Armadilha (CPUParticles3D)**: `direction` é no espaço do nó; num nó inclinado a fumaça sai de lado. Use `top_level = true`
  e ponha o `global_transform` (base identidade) na ponta a cada quadro; com `preprocess`, chame `restart()` só depois que o
  osso já está no lugar (2º quadro), senão a coluna pré-formada nasce em (0,0,0).

## Mapa da estrada na Campanha (T-304)

- `RoadMap` (`ui/components/road_map.gd`): mapa 2D por `_draw` (lon/lat -> pixels em `to_px`; cidades em `CITY`, estradas de
  cada trecho em `ROADS`, mar em `SEA` — o polígono precisa ser simples, senão `draw_colored_polygon` não desenha nada; o teste
  confere com `Geometry2D.triangulate_polygon`). Rota nova = pôr as cidades e a estrada dela nessas tabelas.
- Prints da Campanha: `-- --campaign-demo=novo|meio|chefe|recusa|fama|tudo --screen=campaign` (perfil de teste
  `user://demo_profile.json`; "meio"/"chefe" ligam o modo de teste só na memória para o rival aceitar).

## Dopamina T-308 (etapa 1: cerimônia do resultado)

- Tela de resultado = `ui/result_screen.gd` + linha do tempo PURA `ui/result_ceremony.gd` (`step(dt)` devolve eventos
  `coin/pay_done/fame_done/stamp/highlight/done`; `skip()` sem sons) + `ui/result_grade_plate.gd` (placa laqueada) +
  `ui/result_highlight.gd` (faixa NOVO RECORDE). Nota pura `data/race_grade.gd` (`RaceGrade.of(res)`, S=0..C=3);
  faixas `data/race_highlights.gd` (chamado no começo de `GameState.apply_race_result`, ANTES de gravar o recorde;
  servidor também: vai no resultado em `grade`/`highlights`).
- Filho de Container que precisa de `scale` (placa caindo): ponha num `Control` simples e posicione à mão
  (`fit_child_in_rect` zera a escala). `visible = false` num filho de HBox tira o espaço dele: esconda o conteúdo.
- Depuração: `-- --demo=result|result_first|result_lose|result_timeout --result-at=S` (congela em S s). Prints
  `bash tools/capture_t308.sh e1` (`--window=WxH` = tamanho exato, PC 1920x1080 e celular 2400x1080).
- Interface SEM kanji/kana (T-309): só pt-BR/en; japonês só em letreiros do mundo 3D. Sons de UI sintetizados: `python -P tools/synth_t308_audio.py [--only nome]`.
- i18n sem reformatar: `python -I tools/i18n_add.py CHAVE_ANTERIOR novas.json`.
- **Armadilha (testes)**: tocar som num teste (`AudioBus.play_sfx`, botão com `pressed.emit()` toca `ui_select`) deixa
  "ObjectDB instances leaked" no fim: use `quiet = true` na tela e chame o handler direto.
- **T-310 (tela de resultado nova)**: grupos em `ui/result_cards.gd` (A–E, empurram o que anima em `anim`), barras
  `ui/result_bar.gd`, danos `ui/result_damage_row.gd`, `components/pop_holder.gd` (anima filho de Container: impact /
  slide / slide_r / fade), `components/shine_sweep.gd` (brilho que passa). Câmera do resultado = corte "result" da
  `RaceCinema` (`result_pose`; começa em `_open_result`; o corte de largada não sobrescreve se `_result_shown`).
  Prints `bash tools/capture_t310.sh`. O "-- --demo=result*" abre a tela na largada (sem correr).
- **Texto que precisa caber (T-312)**: `LabelFit.attach(label, min_px, wrap, max_lines)` (`ui/components/label_fit.gd`): diminui a
  fonte até caber na largura dada pelo layout e, com `wrap`, quebra em linhas; `LabelFit.fits(l)` para testes. Caso de prints
  `--demo=result_long` (nomes de peça de 44 letras + 2 destaques). Orçamento: o painel do resultado tem 540 unidades de altura em
  qualquer tela 16:9/20:9; confira o pior caso no print, não só no teste.
- **Armadilha (Godot)**: Label com `autowrap` E `clip_text`/`text_overrun_behavior` ligado informa altura mínima de 1 px: a linha
  do container não cresce e aparece "…". Ao quebrar linha use `OVERRUN_NO_TRIMMING` + `max_lines_visible`.
- **Armadilha (Godot)**: mudar a fonte/quebra de um Label DENTRO do `resized` (que roda durante a arrumação do pai) não rearruma o
  pai (o `queue_sort` é ignorado enquanto ele arruma): chame `update_minimum_size.call_deferred()`.
- **Armadilha (teste sem quadros)**: `update_minimum_size` é adiado; para medir layout num teste, rode
  `notification(Container.NOTIFICATION_SORT_CHILDREN)` em todos os containers várias vezes (4–6 passadas).
- Peça com durabilidade 0 (pinturas/murais) = sempre "ok" em `DamageModel.part_state` (igual ao `apply_impact`, que as pula).

## Dopamina T-308 etapa 2 (combo, rival reage, pausa dramática, vibração) — ligada na corrida pela T-321

- `sim/style_combo.gd` (observador puro: lê RaceSim + eventos, nunca muda a física), `road3d/dramatic_pause.gd` (escala do tempo
  só offline; online = 1), `road3d/race_dopamine.gd` (cola: `RaceScene3D._setup_dopamine`), `ui/hud/combo_meter.gd`
  (`RaceHud.combo`, lugar `HudLayout.combo_at/combo_s`, abaixo dos relógios; `warning_rects()` = caixas do EventHud).
- Ordem no tick offline: `sim.drain_events()` → `+= _dopamine.after_step(evs)` (combo) → `+= _voice.after_step(evs)` (o rival
  reage ao combo) → `_handle_events` (→ `_dopamine.on_event`). Pausa: `_acc += dt * _dopamine.time_scale(dt)` (chamado 1 vez
  por quadro, antes do hit-stop); soco de FOV tirado no fim de `_update_camera` e devolvido no começo (`_fov_punch`).
- Online: `Room.step_tick` roda o `StyleCombo` (eventos no `s_events`, protocolo 30 igual) e `Room._finish` aplica o bônus.
  `tools/net_test.sh` linha `T321_REDE` (o cliente automático imprime `COMBO_REDE`).
- `combo_break` sai SEMPRE que a corrente zera (o HUD precisa zerar); o aviso "COMBO PERDIDO" só de x3 (`BREAK_MIN`).
- Opções `Settings.combo_hud` / `Settings.fx_drama` (Gráficos); flags `--no-combo-hud`, `--no-drama`, `--combo-demo=N`
  (medidor parado em xN com o brilho; prints `bash tools/capture_t321.sh [PASTA] [pc_x5 pc_x10 cel_x5 cel_x10 ...]`).
- Testes `-- --only=combo_` (`test_combo_t308` peças + `test_combo_scene_t321` cena real, servidor, layout, vibração).
- **Armadilha (teste na cena)**: chame `race._process(dt)` à mão (o executor não roda quadros); o `ComboMeter._process`
  também não roda: avance com `meter._process(s)`. Tire os bots da frente (2 km) e limpe o trânsito antes.
- Gatilhos do rival (T-312) em `sim/voice_triggers.gd`: `retake` (passou de volta quem o passou em até 30 s; substitui o
  `overtake`), `rival_close_pass` / `rival_combo` (eventos `combo` do StyleCombo no mesmo array de eventos; combo x10, x20...),
  `rival_scrape` (evento `event_scrape` do jogador; rivais a menos de 60 m). Falas = as que existem, tabela `TRIGGERS` de
  `tools/gen_voice_data_t276.py` → `python -I tools/gen_voice_data_t276.py` + `-s res://tools_dev/gen_voice_docs_t276.gd`.
- **Armadilha (teste)**: bot ao lado na mesma altura encosta no jogador que vai reto (3 batidas em 18 s) e zera o combo; o teste
  do observador larga o bot 40 m à frente.
- **T-594**: a pausa dramática não muda mais o tempo (`RaceDopamine.update(dt)` em vez de `time_scale`; `_acc += dt`); só soco da câmera + clarão. Medir quadros na ultrapassagem: `-s res://tools_dev/measure_overtake_t594.gd -- --route=ROTA --autoplay --quality=1 --life=off --no-rain --no-intro` (sem `--fps-log`/`--debug-events`: cada print faz flush e cria pico). Teste `-- --only=overtake_no_delay_t594`.

## Campanha por capítulos, diálogo e chefe (T-313)

- Dados: `CampaignDef` (`data/campaign/campaign.tres`: capítulos + placas futuras do mapa) → `CampaignChapterDef`
  (`ch1_kanto.tres`: etapas em ordem, `map_view`) → `CampaignStageDef` (rota, rival, hora, Fama, prêmio, `reward_part`
  com vírgula, cidades do mapa, falas `intro/outro_win/outro_lose` = [{who, expr, key, voice}], `legacy_route`).
  **Fonte = `python -I tools/gen_t313_campaign.py`** (regrava os .tres e as chaves pt/en pelo `i18n_add.py`). Arrays
  tipados de Resource no .tres: `Array[ExtResource("id_do_script")]([...])`, não `Array[Resource]`.
- Progresso puro: `CampaignProgress` sobre `profile.campaign` (`record`, `next_stage`, `status` = won/current/fame/locked,
  `migrate` uma vez via `migrated`). `new_profile()` já cria com `migrated: 1` (senão um frete vencido depois "migraria").
  GameState: `campaign()`, `campaign_next()`, `start_stage(stage)` (pending_stage/route/contrato), `apply_campaign_result`
  (prêmio só na 1ª vitória; modo de teste paga em `money_real`), `campaign_outro` (a tela mostra o diálogo de depois).
- Corrida: `RaceScene3D._stage()` (só offline e se a rota bate): rival, hora e o chefe (`BossSetup.apply`: motor do
  jogador + torque, `BotDriver.set_boss`). O estilo do rival (`RivalDef.part_style` → `styles_for`) vale também nos fretes.
- `BotDriver.boss` vazio = rival normal SEM mudar a sequência do RNG; cortar na frente ignora o próprio jogador no
  `_lane_side_clear(..., ignore)`. Teste de IA: um "jogador" empurrado para o acostamento precisa voltar (senão o chefe
  nunca corta: `prey.lane` fora da pista).
- Tela: `CampaignBriefing.build(gs)` escolhe a etapa; `press_race()` → `DialogueBox` → `race_pressed`. `DialogueBox`
  (`quiet` nos testes; `advance()`; `mood_motion` puro). Prints `bash tools/capture_t313.sh`; depuração
  `--campaign-demo=...`, `--campaign-dialog=intro|skip`, `--dialog-line=N`, `--campaign-map=japan|settle`.
- Mapa `RoadMap`: texturas `assets/ui/map/*_relief.png` (VRAM + mipmaps) com limites em `JAPAN_RECT`/`KANTO_RECT` = o
  `.json` (o teste compara). `view()` interpola em escala log; `to_px` cobre o controle. Placas fora da vista colam na borda.
- Sem cache `static var` de Resource (vaza "resources still in use"); `load()` já guarda.

## Editor de rivais / Modo Criador (T-314)

- Rivais em `data/rivals/<id>/rival.tres` + `nivel_1..3.tres`: **sempre** por `RivalCatalog.find(id)` / `.level(id, n)` /
  `.all()` / `.all_part_ids(rv)` (nunca `load("res://data/rivals/%s.tres")`; `DirAccess.get_files_at` não vê as pastas).
  Testes que mexem nos rivais apontam `RivalCatalog.root` para `user://...` e DEVOLVEM `RivalCatalog.DIR` no fim (static var).
- Caminhão do rival na corrida = `RivalAppearance.choose(profile, rv, stage_id, force)` + `RivalTruck.build(lv)` (GameState fora da
  árvore com o nível como perfil). `--rival-level=N` força; linha `RIVAL_T314`. Encontro conta em `_show_result` (offline).
- Editor (`scripts/creator/`, `scenes/creator/`): fora dos presets de lançamento (`exclude_filter`); código de lançamento NÃO pode
  citar classes de lá (o teste confere main/options/race/game_state). Portão = `CreatorGate` (`scripts/ui/`). Abrir: `-- --creator`.
- Garagem do editor = `extends "res://scripts/ui/garage_screen.gd"` + `RivalSandbox` (troca `gs.profile`/`save_path`/`_mute_actions`
  e devolve no `_exit_tree`). Prints `bash tools/capture_t314.sh`; testes `-- --only=t314`; congelar sem tela
  `-s res://tools_dev/freeze_rivals_t314.gd`.
- **Armadilha**: `ResourceLoader.exists(path)` devolve true para arquivo APAGADO enquanto ele está no cache do `load()`: ao apagar,
  `ResourceLoader.get_cached_ref(path).resource_path = ""` (`RivalStore._forget`). Ao gravar um objeto novo num caminho já
  carregado, `res.take_over_path(path)` antes do `ResourceSaver.save`.
- **Armadilha**: o `ResourceSaver` grava as chaves de Dictionary em ordem alfabética (a ordem de inserção some ao recarregar).
- **Armadilha (layout)**: `ScrollContainer` com rolagem horizontal desligada tem a largura mínima do conteúdo: um caption/Label sem
  quebra ou um GridContainer de 4 colunas alarga a tela inteira. `--editor-sizes` lista os controles mais largos.
- **T-508 (telas do Criador cabendo em 960x540)**: use `EditorLayout` (`scripts/creator/editor_layout.gd`): `toolbar()`/`tools()`
  (botões que quebram linha), `flow()` para linhas longas, `slim(ob)` em OptionButton de itens longos (`fit_to_longest_item`
  alargava a tela: nomes de voz) e `keep_text(b)` em `GarageStyle.chip_button` com texto. **Armadilha**: `chip_button` usa
  reticências (`OVERRUN_TRIM_ELLIPSIS`) e então a largura mínima ignora o texto: tecla com ícone aparecia SÓ com o ícone;
  `clip_text = false` não basta. E sem desligar o `GarageKeys.fit` a fonte encolhe um passo por redimensionamento até o mínimo.
  Prints: `--creator --window=960x540 --editor-select=boss_kanto --editor-view=list|levels|voice --shot=ABS.png` (e 1200x540).

## Garagem no kit de UI (T-333)

- Visual da garagem: `GarageKit` (tema com as fontes do kit, placa, vidro, sulco, título gravado, linha de LCD,
  lâmpadas), `GarageKitStyle` (KitStyle + lâmpada no canto, anel, amostra de laca/lente, clipe), `GarageKeys` (teclas,
  neon da ação principal, amostras), `GarageKitBars` (título, placas de madeira, faixas de vidro, entrada, etiqueta com
  preço e carimbo). `GarageStyle` manteve a API antiga (cores = KitPalette; `chip_button` = tecla). Tecla escolhida =
  `GarageKeys.style(b, true)` (afundada + dourada + lâmpada; meta `kit_on`).
- **Armadilha (fontes sem reserva)**: Saira/Barlow/Share Tech Mono NÃO têm ✔ ✓ ✕ ◉ ◀ ▶ ☀ ☾ ← → (viram quadradinho).
  Use lâmpada (`GarageKit.lamp_text`) ou ícone. `tests/test_garage_t333.gd` percorre a garagem nas 2 línguas e acusa.
- **Armadilha (ícone em cima no Button)**: com `vertical_icon_alignment = TOP` o Button pede a altura da textura
  ORIGINAL (o brasão `_s.svg` tem 48 px) mesmo com `icon_max_width`: a aba pedia ~60 de altura. As abas desenham o
  brasão como filho (`KamonIcon` com âncora no topo) e a tecla tem meta `kit_top` (espaço em cima do texto).
- **Armadilha (texto que alarga o painel)**: botão com texto longo e `clip_text = false` alarga a coluna. Use
  `GarageKeys.fit(b, max, min, wrap)`: encolhe a fonte até caber; `wrap` quebra em 2 linhas (nomes dos encaixes).
- **Armadilha (animação de posição em container)**: a entrada tween-a `position`; se a janela muda de tamanho no meio
  (print com `--shot-size`, celular girando, o editor que acrescenta a barra do rival), a peça fica no lugar velho.
  No fim do tween chame `queue_sort()` no container pai (`GarageKitBars.intro`).
- **Armadilha (lista que empurra a tela)**: a lista de encaixes fica no `left_fixed` (fora da rolagem): ela tem rolagem
  própria e altura = o que a TELA deixa (`viewport - barras - margens`), recalculada em `size_changed` da viewport
  (`GarageSlotPicker._fit_list`). Não use o tamanho atual da placa (realimenta e nunca encolhe).
- Prints: `bash tools/capture_t333.sh [PASTA] [TAMANHOS]` (`CASES=...`, `GAME=` para o "antes" numa cópia).

## Mercado de fretes no kit (T-334)

- `FreightMarket` (tela, escolha, sinais) + `FreightKit` (etiqueta de carga, vidro do trecho bloqueado, `Arrow`) +
  `FreightSheet` (folha + neon) + `FreightDebug`. Reaproveita `GarageKit`/`GarageKeys`/`GarageKitBars` e
  `GaragePreviewUi.make_tappable` (toque escolhe; Enter/A aceita; foco do teclado escolhe). `fm.ui` tem as peças.
- **Armadilha (TouchScroll)**: chame `make_tappable` (que põe STOP) ANTES de pôr o cartão na lista; o TouchScroll só
  troca STOP por PASS quando o nó entra (se for depois, o cartão segura o arraste e a lista não rola por toque).
- **Armadilha (nome repetido)**: irmãos com o mesmo `name` viram `@PanelContainer@N` ao entrar; teste por meta
  (`locked_route`), não por `find_children("Locked")`.
- **Armadilha (seta)**: Barlow e Share Tech Mono não têm "→" (a Saira tem); use `FreightKit.arrow(cor)`.
- Prints `bash tools/capture_t334.sh` (menu com `--screen=market` + `--demo-body=`/`--campaign-demo=`, nunca o perfil
  do Marco); testes `-- --only=freight_t334`.
- T-584: o mercado lista rotas por `FreightRouteCatalog.shown_of_stretch` (filtra pela edição); `accept_contract` zera `pending_stage` (fase abandonada não vira o frete). Teste `-- --only=t584`.

## Diário no kit (T-335)

- `DrivingDiary` (tela; `rows()` = textos, testes antigos; `entries()` = o que a página imprime) + `DiaryKit` (página
  pautada `PageStyle`, entradas de 2 pautas, `intro` pulável) + `CareerConfirm` + `SafetyKey` (kit) + `DiaryDebug`.
- **Armadilha (call_deferred com objeto que morre)**: `X.call_deferred(self)` de um nó que os testes libertam no mesmo
  quadro dá "Cannot convert argument 1 from Object to Object". Só agende quando precisa (`DiaryDebug.arg() == "career"`).
- **Armadilha (som nos testes)**: tecla que toca `AudioBus.play_ui` num teste deixa o MP3 tocando no fim ("2 ObjectDB
  instances leaked"); a `SafetyKey` não toca som sem janela.
- Share Tech Mono não tem ō/ū (nomes de rival): linha com nome de rival usa `KitPalette.text()`.
- Prints `bash tools/capture_t335.sh` (`--screen=diary` + `--campaign-demo=`/`--demo-body=` + `--diary-demo=`).

## Opções no kit (T-336)

- `OptionsPanel` (tela, abas, `_show(id)`, `ui`) + `OptionsPages` (conteúdo; opção nova entra aqui, no grupo do assunto)
  + `OptionsKit` (linhas: `group`, `toggle`, `slider`, `choice`, `level`, `field`, `hint`). Peças `LedSlider` (HSlider
  com estilos vazios e textura transparente do tamanho do botão: o HSlider usa o tamanho do "grabber" para mapear o
  mouse) e `LevelSelector`. Opção nova precisa de linha em `TOGGLES`/`CHOICES`/`SLIDERS` de `tests/test_options_t336.gd`.
- **Armadilha (settings.cfg nos testes)**: o executor não roda o `_ready` do Settings (valores padrão na memória); gravar
  nos testes apagaria as opções do PC. `OptionsKit.save_path` aponta para um arquivo de teste (`_open` do teste).
- **Armadilha (PlaceholderTexture2D)**: como ícone de um controle desenha um ponto magenta; use `ImageTexture` vazia.
- **Armadilha (HSlider)**: não tem `is_hovered()` (só BaseButton): guarde o hover em `mouse_entered/exited`.
- Linha clicável com um Button dentro, num TouchScroll: o TouchScroll põe tudo em PASS, então o clique no Button sobe
  para a linha também; a linha ignora o clique que caiu no retângulo do Button (senão vira 2 vezes).
- Botão com som num teste: chame o último `pressed.get_connections()` (o do jogo; o 1º é o som do `UiTheme.button`).
- Prints `bash tools/capture_t336.sh` (`--screen=options --options-tab=... --options-scroll=end`; `pausa` =
  `race3d.tscn -- --paused --pause-options --decorated`); testes `-- --only=options_t336`.

## Câmera de dentro da cabine (T-325)

- Código em `scripts/road3d/cockpit/` (só visual local; `scripts/sim/` e `scripts/net/` não podem citar "Cockpit", o teste
  confere). Cola `CockpitGlue` (tecla F = ação `cockpit_view`, botão do volante no `RaceCamButton.cockpit_icon`), criada em
  `race_scene_3d._setup_cockpit`; a corrida chama `apply` só no ramo da câmera da corrida (depois de demo, alinhamento,
  cortes); `begin_frame`/`end_frame` escondem a cabine quando outro plano assumiu. Estado lido em `_cockpit_state`.
- `CockpitView` é filho do **modelo** do caminhão (`TruckNode.model`): herda o balanço do RaceFeel e as pancadas.
  Posições saem de `CockpitLayout.compute(TruckNode.cab_measure(), shown_cab())` (vidro medido; volante à DIREITA, +X).
- **Armadilha (vidro)**: o vidro dos caminhões é opaco e escuro de propósito (esconde a cabine vazia): dentro, esconda os
  materiais `glass`/`glass_wind` (`CockpitView.is_glass`; `glass_lens` são faróis, fica). **Armadilha (HAYATE)**: as
  cabines HAYATE têm um plano escuro e painéis dos dois lados DENTRO da cabine (`plastic_black`, `paint_white_panel`):
  `CockpitView.cull_mesh` tira os triângulos com centro dentro de `interior_box()` só enquanto se está dentro.
  Achar o que tapa a vista: `--cockpit-debug` (lista) e `--cockpit-hide=nome,...` (esconde pelo nome do nó).
- Malhas por código com `CockpitMesh` (tubo, caixa, elipsoide, perfil extrudado, cristal): a ordem dos vértices é
  escolhida pela NORMAL (Godot: frente no sentido horário); passe normais certas e esqueça o sentido.
- Mostrador = `CockpitDials` desenhado uma vez numa SubViewport (vazio sem tela); ponteiros e luzes no shader
  `CockpitLook.CLUSTER_SHADER` (uniforms `ang_a/ang_b`, `lamps_a/lamps_b`): zero nó por ponteiro.
- Espelhos: `CockpitMirrors` (2 SubViewports alternadas, ambiente leve como o `RearMirror`); seguem `RearMirror.enabled`.
- Sem tela (testes) a cabine só é montada quando usada (`CockpitGlue.ensure_view`; `view` pode ser null). Com tela ela é montada
  no carregamento (sem soluço no 1º F).
- Prints `bash tools/capture_t325.sh`; testes `-- --only=cockpit`. Flags `--cockpit`/`--no-cockpit` não gravam.

## Kit de UI e resultado novo (T-328)

- Direção: `docs/DIRECAO_UI.md` (paleta, 3 fontes, materiais, mocks). Peças em `scripts/ui/kit/` (cada uma com
  `make(...)` estático; desenho por `KitStyle`, um StyleBox sem imagem) e cenas em `scenes/ui/kit/`. Cores SÓ de
  `KitPalette`; fontes `KitPalette.display()/text()/mono()`; tema `KitPalette.theme()` (`data/ui/theme.tres`, regerar com
  `godot --headless --path game -s res://tools_dev/gen_kit_theme_t328.gd`).
- **Armadilha (altura das linhas)**: fonte com o NotoSansJP de reserva pega a altura do Noto (Barlow 13 px virava linha
  de 20). As fontes do kit não têm reserva. Saira tem linha de 1,6x o tamanho: título grande usa `GoldText.tight_font(px)`.
- **Armadilha (brasão serrilhado)**: o filtro padrão do projeto é Nearest; `KamonIcon` usa LINEAR_WITH_MIPMAPS e os
  `_l.svg` são importados a 2x (`svg/scale=2.0`, `mipmaps/generate=true` no `.import`).
- "Reduzir efeitos da interface": `KitPalette.reduced_fx()` (lê `Settings.fx_ui_reduce`); peça nova com brilho/piscar/
  quique precisa respeitar.
- Resultado: `ResultScreen` (placa), `ResultHeader` (faixa, selo, nota, neon do recorde), `ResultKitCards` (grupos),
  `ResultDemo` (demos), tempos em `ResultCeremony` (`seal()`, `count_k(i)`, `hanko()`, `neon()`). Espaços da economia
  escondidos por `ResultScreen.economy_slots`. A tela tem UM Button (o teste conta).
- Teste de "cabe na tela" sem quadros: os Labels quebrados e os holders (PopHolder, sobreposição do carimbo) só
  atualizam o tamanho mínimo no quadro seguinte; nos testes chame `update_minimum_size()` + `minimum_size_changed.emit()`
  em todos os Controls entre as passadas de layout (`_refresh_min` em `tests/test_result_t328.gd`).
- Prints: `bash tools/capture_t328.sh [PASTA] [TAMANHOS]` (`GRUPO=anim` só a entrada); folhas do kit e das marcas:
  `godot --path game --resolution 1920x1080 res://tools_dev/kit_sheet_t328.tscn -- --sheet=kit|marcas --out=ABS.png`
  (base 1280x720 só na folha).

## Garagem: 2º nível do deque na Segunda parte do teto (T-338)

- O 2º nível do deque (`andon_top`) é comprado/posto na lista do encaixe `roof_box` ("Segunda parte do teto"). A ficha do Deque frontal só tem a nota `StackMoved`.
- **T-352**: os deques que cabem em cima (`GarageDeckStack.candidates(gs)` = `stack_candidates`) entram como CARTÕES NORMAIS
  na grade da `roof_box` (`GarageShop.build_slot_cards`, `shop.slot_open`). O mesmo PartDef (encaixe `andon`) muda de papel
  pelo encaixe aberto: `GarageDeckStack.is_top_item(scr._slot, d)` → estado INSTALLED = `on_top`, ficha com as ações
  normais (`Primary`, `BuyOnly`, `PreviewShow`, `Remove`, `Sell`) que chamam `install_top`/`uninstall(DeckStack.SLOT)`,
  prévia com `GaragePreview.top` (deque em cima, sem o baú) e comparação `gs.preview({"install_top": id})`. Sem seção nem
  botões próprios (`DeckStackSection`, `Put_`/`TakeOff_` não existem mais). Testes `-- --only=roofbox_t352`.
- Prints com rolagem: flags da garagem `--left-scroll=end|N` / `--right-scroll=end|N` (`garage_debug.gd`; rola a lista da esquerda ou a ficha da direita antes do print).

## Placas do teto da carga (T-339)

- Lugar `cargo_sign` ("Placas do teto da carga", vai com a CARGA): `CargoSign` (`scripts/truck/cargo_sign.gd`), encaixe
  `fit` = `cargo_sign`. Só baú fechado (`BOX_ONLY_PREFIX` em `part_rules.gd`; cargas abertas e tanque não têm).
- Estilo `pos`: `both` (as duas pontas), `front` ou `rear`. Trocado na garagem com `GameState.set_part_pos` (ficha
  FRENTE/TRÁS/AS DUAS em `scripts/ui/garage_cargo_sign.gd`, de graça). Lados `"F"` / `"B"` no
  `AccessoryCatalog.attach(truck, id, side)`.
- Encaixe `SOCKET_cargo_sign` derivado do `roof_paint` em `blender/scripts/lib/t339_cargo_sign.py` (chamado pelo
  `build_sockets.py`). Se mudar o foguete, o contorno do teto ou o teto, rode `python -I tools/gen_t339_sockets.py`
  (`--check` só confere).
- Modelos: `blender -b --factory-startup -P blender/scripts/build_t339_parts.py [-- --only id1,id2]`; dados
  `python -I tools/gen_t339_data.py`.
- Garagem: `--preview=csign_neon --preview-pos=front` (`garage_debug.gd`).
- Testes: `-- --only=cargo_sign` (`tests/test_cargo_sign_t339.gd`); prints `bash tools/capture_t339.sh`.
- Protocolo 31.
- Armadilha: tampas da graneleira (`gate_fit`) sem `img` no estilo agora ficam em cor lisa (`GateFit.image_of`).
  Não é bug: é o padrão limpo da T-339.

## Modo das luzes por peça e neon de chão (T-340)

- Modo (fixas/sequencial/alternado/respirando) = estilo `pattern` da PEÇA (`PartLights`, `GameState.set_part_pattern`, ação
  `set_part_pattern`, protocolo 32); a ficha mostra `GarageDecoStyle.mode_row` em toda peça com `PartLights.has_lights`. A seção
  DECORAÇÃO > LUZES saiu; `profile.light_pattern` = só o padrão do caminhão (modelo, peça sem modo, rivais/bots).
- `TruckNode._apply_light_materials(n, modo)`: material por "cor#modo" (peça com modo) ou "cor" (segue `set_light_pattern`).
  Teste/consulta: `TruckNode.part_light_mode(id)`, `AccessoryGlow.floor_mode(no)`. A conta do padrão é uma só
  (`LightPatterns.PATTERN_FN`), usada pelas lâmpadas e pela mancha do chão (onda alinhada; use `shader_code()`/`floor_code()`).
- Cor da luz de peça CLÁSSICA: `PartLights.RECOLOR` (hoje só `underglow_neon_dx`), mesma grade/preço (`set_part_light`).
- Prints: flags da garagem `--part-mode=id:modo,...`, `--part-light=id:papel:luz,...` (com `--demo`) e `--shot-seq=N:ms`
  (N quadros espaçados: a onda andando). `bash tools/capture_t340.sh`; testes `-- --only=light_modes_t340`.

## Som próprio de cada escapamento e motor mais real (T-347)

- Perfil = `ExhaustSoundDef` em `data/audio/exhsnd_*.tres`, listado em `data/audio/exhaust_sounds.tres` (`ExhaustSoundSet`; sem
  varrer pasta: funciona exportado). `kind` base = escape da oficina (`exh_*`), outlet = peça do encaixe `exhaust_stacks`
  (SOMA ao escape: `ExhaustSound.resolve`). Spec do diesel leva `exh_fx` + `outlet`; `from_descriptor` acha a peça em `parts`
  (online sem mudar protocolo). Peça nova de escapamento alto = um `.tres` + uma linha no índice.
- Barramento do escape: jogador `EngineExh` (EQ + passa-baixa que abre com acelerador/giro a cada quadro + distorção + eco do
  túnel desligado fora do túnel), outros `EngineExhR_<combo>` fixo e compartilhado (`ExhaustFx`). Turbina e chacoalho ficam
  FORA do escape. Cabine = muda só o envio do `EngineExh` (`set_interior`). Túnel: `RaceAudio.set_tunnel` (race_scene).
- Momentos (puro, testável): `EngineEvents` (vruum, estalos ao soltar, troca: corte/estalo/pssh/queda do assobio, blip na
  redução, lenta viva, assentar na chegada). Troca explícita: `EngineAudio.on_shift(dir, boost)` ANTES do `update` do quadro
  (RaceAudio e cena de teste); a detecção pelo giro continua para os rivais (guarda de 0,6 s evita evento duplo).
- **Armadilha (medida)**: o EQ do Godot é soma de filtros de banda: com tudo em 0 dB o EQ10 dá **+3,26 dB** plano e o EQ6
  +0,9..+2,6 dB. `ExhaustFx.EQ10_OFFSET_DB`/`EQ6_OFFSET_DB` compensam; perfil sem tom não leva EQ. Medir efeitos sem ouvir:
  `godot --headless --path game -s res://tools_dev/measure_fx_t347.gd -- --chain=eq10|eq6|lp|dist|full:exh_x[+peca]` (o
  driver Dummy do headless MIXA: `AudioEffectCapture` funciona sem janela).
- **Armadilha**: distorção ATAN do Godot perde volume em drive baixo (0,3 = −9 dB): `ExhaustFx.drive_makeup_db` + pre_gain.
- Amostras novas `syn_exh_crack_*`/`syn_exh_bwap_*`: `python -P tools/synth_t347_sfx.py`. Gravar antes × depois:
  `bash tools/render_t347_audio.sh antes|depois` (grave o antes ANTES de mexer em game/); medir `python -P tools/audio_t347_compare.py`;
  CPU `powershell -File tools/bench_t347_fx.ps1 [-Light] [-Tunnel]`. Testes `-- --only=t347`; cena de teste com a linha
  "Escapamento alto" e "Dentro de um túnel", `--cfg=...:out|cab:PECA|-[:tunnel]`.

## Interior da cabine detalhado (T-348)

- Kit do Blender `assets/vehicles/dekotora/interior/interior_kit_t348.glb` (um nó `M_<peça>` por peça, material = região
  ou chave fixa, sombra ambiente na cor do vértice) colocado por `CockpitProps` nas medidas de `CockpitLayout` e juntado
  na malha da casca por material (`CockpitKit.place` → `CockpitMesh.add_arrays`, que respeita espelho/escala).
- Regiões e acabamentos: `CockpitTrim` (fábrica sóbria por família jp/us/hayate; peças de interior repintam regiões;
  `resolve(fam, interior, overrides)` para o futuro editor). Materiais: `CockpitLook` (um ShaderMaterial por região, todos
  com o MESMO `CockpitShaders.INTERIOR`: sol pelas janelas no `light()`, AO da cabine, luz rebatida, luz do painel/teto).
  O shader trabalha no espaço da cabine: `look.set_cab(lay)` uma vez e `look.set_cab_xf(view.global_transform)` por quadro.
- Mão (`hand_t348.glb`, modelo do Marco) e volante (`wheel_t348.glb`, modelo de IA reduzido): `CockpitDriver` usa se
  existirem; sem os arquivos volta à mão/volante por código da T-325.
- **Armadilha (glTF)**: nó com sufixo `_wheel` vira `VehicleWheel3D` na importação (o nome do MeshInstance some). Use
  outro nome (`M_steer`). **Armadilha (Blender)**: as paredes de um corte booleano herdam o material do cortador
  (`t348_geo.cut` devolve o material do objeto).
- Regerar: `blender -b --factory-startup -P blender/scripts/build_t348_interior.py` (kit + textura de detalhe),
  `build_t348_hands.py`, `build_t348_wheel.py` (originais em `docs/Referencias/Cabine_interior_mao/`, fora do Git) e
  `godot --path game -s res://tools_dev/make_interior_atlas_t348.gd` (atlas; precisa de janela); depois `--import` e
  conferir `compress/mode=2` nas PNG e `generate_lods=false` nos .glb.
- Prints `bash tools/capture_t348.sh [PASTA] [casos]` (`_baixo` = `--cockpit-pitch=-12`); testes `-- --only=interior_t348`
  e `cockpit`; sondas `tools_dev/probe_t348_layout.gd`, `probe_t348_glb.gd`; `--no-perf` tira o medidor dos prints.

## Mãos do motorista (T-351)

- `hand_t348.glb` é uma mão DIREITA na pegada de força: o aro cruza a palma na diagonal (`DIAG_DEG` 30°), cada falange
  gira até encostar no tubo de `wheel_t348.json` "tube_r" e o que sobra dentro é empurrado para a superfície (toro de
  verdade). O .json traz `wrist`, `fore_dir` (punho → cotovelo), `cuff`/`cuff_r` (corte da luva), `hand: "right"`.
- `CockpitDriver`: gira a mão em volta do aro (≤ 30°, `ELBOW_AIM`) para o antebraço apontar para um cotovelo natural;
  manga sai do punho da própria luva (`SLEEVE_IN_M`); cotovelo por alcance de 2 ossos (`ik_elbow`, antebraço 0,28 m).
  O aro do volante do modelo (faixa achatada 6,6 × 1,5 cm) foi trocado por um tubo redondo do jogo; o miolo continua.
- **Armadilha (FBX)**: o `hand.fbx` chega com OUTRA pose gravada nos ossos (não a de repouso): zere `matrix_basis` de
  todos os ossos antes de posar, senão a malha e os ossos não batem. **Armadilha**: o `hand.fbx` é mão ESQUERDA
  (polegar do lado de `normal × dedos`); o build espelha (e inverte as faces) para virar direita.
- Sondas: `godot --path game -s res://tools_dev/probe_t351_hands.gd -- --out=PASTA [--cabs=..] [--angle=..] [--shift=1]`
  (closes de cada mão + distância de cada vértice ao aro), `probe_t351_wheel.gd` (seção do aro do modelo); folha antes ×
  depois `godot --headless --path game -s res://tools_dev/sheet_t351.gd -- --antes=D --depois=D --out=X.jpg --each=D`;
  testes `-- --only=hands_t351`.

## Climas e durações (T-354)

- Pedido de captura: `godot --path game ... -- --climate=night|night_rain|day|dusk`.
- `RaceClimate` em `scripts/data/race_climate.gd` (4 climas: noite, noite com chuva, dia, entardecer).
- Precedência do clima: etapa da Campanha > sala online > `GameState.pending_climate` > teste rápido do Criador > `--time=` / `--climate=`.
- `--no-rain` desliga a chuva.
- Medidores em `tools_dev/`: `measure_section_times.gd` (`-- --seeds=3`), `measure_route_load_t354.gd` (`[-- --only=ROTA]`), `probe_lane_t354.gd`.
- Armadilha: curva de 1,0 ou mais logo depois de reta longa faz o caminhão com acelerador no fundo sair da faixa (o teste `lane_following` acusa).
- Os maciços dissolvem entre 6,9 e 7,9 km (`MassifLook.FADE_FAR`).
- Captura da tela de escolha da corrida rápida: `godot --path game ... -- --screen=quick [--quick-route=test|kanto_1_coast|kanto_2_viaduct|kanto_3_mountain] [--quick-climate=night_rain]`.
- `GameState.pending_quick` marca a corrida rápida. Regra: corrida rápida não grava recorde, não conta encontro e não tem prazo (`race_scene_3d._quick()`).
- Recordes: `RaceRecord.store` grava o tempo junto com o comprimento do trecho (`best_len`, em metros). Recorde sem `best_len` fica escondido e o antigo vai para `old_best` quando um novo o substitui (nada é apagado).
- Armadilha: recorde montado à mão em teste precisa de `RaceRecord.LEN_KEY: RaceRecord.route_length(id)`; sem isso ele aparece como "sem recorde".

## Fim da corrida parado (T-353)
Sem ticks depois do fim (offline: corrida acabou e o atraso da tela passou; online: resultado mostrado), a cena chama sim.park_all() a cada quadro: rodas e som do motor leem o estado e param junto. Teste: -- --only=finish_stop_t353 (cena real race3d.tscn).

## Auditoria das peças (T-373)

Só medição: nada de peça, preço ou regra muda. Resultado completo em `docs/AUDITORIA_PECAS.md` (seção 7 tem os comandos).
Rodar sempre na raiz do projeto, em Git Bash, com `source tools/env.sh` (define `$GODOT`).

- Medir tudo (sem tela, ~30 min): `"$GODOT" --headless --path game -s res://tools_dev/audit_parts_t373.gd`
- Só uma fase ou poucas peças: `... -- --phase=static,matrix,random,mounted,bodies --only=id1,id2 --limit=N`
  (fase que não roda fica com o resultado anterior do JSON). `bodies` foi parada por falta de memória: rodar com o PC livre.
- Tabelas: `PYTHONIOENCODING=utf-8 python -I tools/report_t373.py`
- Imagens (janela, ~15 min): `GODOT=$GODOT PYTHONIOENCODING=utf-8 python -I tools/capture_t373.py --problems`
  (`--cats=frente,teto,laterais,traseira,pinturas`, `--sheets-only`)
- Teste da medida: `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=part_overlap`
- Saídas: `docs/capturas/pecas/medidas_t373.json` (dados), `medidas_t373.md` (tabelas geradas, não editar à mão).

Armadilhas:
- (a) `TriangleMesh.intersect_ray` devolve a normal sempre virada CONTRA o raio, então não diz de que lado o raio bateu.
  Para saber o lado, use o sentido do triângulo pelo `face_index`: `PartOverlap.Solid.normals[face_index]`.
- (b) `MeshAudit.tris` aceita `Mesh`, mas `BoxMesh` é um `PrimitiveMesh` e não tem `surface_get_primitive_type` (só `ArrayMesh` tem).
  Hoje a função protege com `mesh is ArrayMesh`; se mudar essa checagem, ela precisa aceitar `PrimitiveMesh` sem chamar esse método.

### Parte 2: correções de encaixe (T-381)

Só transformação e encaixe; nenhum modelo, preço ou forma de obter peça mudou. Resultado e tabelas: `docs/AUDITORIA_PECAS.md`, seção 8.
Mesmos comandos de medição (`audit_parts_t373.gd --phase=matrix,bodies,mounted --only=...`); dados depois: `docs/capturas/pecas/medidas_t381_depois.json`.

- Refazer a tabela do ajuste fino (~15 min): `"$GODOT" --headless --path game -s res://tools_dev/gen_part_nudge_t381.gd`
  Opções: `-- --parts=id1,id2 --merge` (refaz só essas peças, mantém o resto), `-- --dry` (só imprime), `--models=stem1,stem2`.
  Rodar de novo se mudar o modelo de um caminhão, um encaixe ou uma dessas peças. Saída: `game/assets/vehicles/dekotora/truck/part_nudge.json`.
- Em que malha do caminhão a peça entra ou atravessa: `"$GODOT" --headless --path game -s res://tools_dev/probe_who_t381.gd -- --part=ID --body=alubox --cab=chata [--tris] [--axle]`
- `room` dos para-lamas (Blender) × lataria do jogo: `"$GODOT" --headless --path game -s res://tools_dev/probe_fender_room_t381.gd -- --all`
  (ou `-- --body=alubox --cab=chata [--part=fender_extension]`)
- O que sobra do para-lama de fábrica em volta do eixo: `"$GODOT" --headless --path game -s res://tools_dev/probe_stock_fender_t381.gd -- --body=alubox --cab=chata [--part=fender_extension]`
- Custo (PC): `"$GODOT" --headless --path game -s res://tools_dev/time_fender_t381.gd -- [--body=alubox] [--cab=chata] [--n=5]`
- Teste: `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=part_overlap`

Classes novas e metas:
- `PartNudge` (`game/scripts/truck/part_nudge.gd`): lê a tabela `part_nudge.json` (ajuste fino medido por peça, cabine e carga) e a aplica
  em `TruckNode.apply_loadout`. A chave é o nome do modelo da carroceria (`stem`). Só ajuste de até 8 cm.
- Metas gravadas no nó da peça: `part_snap_hide` (caixa do que a peça atravessou; `PartSnap.hide_boxes`), `part_nudge` (ajuste aplicado)
  e `plate_clear` (folga da placa comprada na frente da extensão).
- `FenderFit.walls`: raios na lataria real ao montar o para-lama; o arco para antes da parede que sobra.
- `PlateFit.front_clear`: quanto a moldura da placa precisa andar para ficar na frente do que estiver na área dela (máximo 8 cm).
- `Lot5Fit.grown_by_snap`: a caixa do encaixe aceita o quanto a buzina (ou peça parecida) desceu ao encostar.

Armadilhas T-381:
- (a) A lataria em cache na auditoria precisa incluir `PartSnap.hide_boxes` na chave. Sem isso, a peça nova reaproveita a lataria de outra
  montagem com suporte escondido ou não. Ver `test_part_overlap_scene_t373.gd` (chave `k|mirror|fender|hide_boxes`).
- (b) `PartOverlap.against(..., full=false)` não conta contato: uma peça que só encosta vira "cruza" falso. Para veredito de encosta use `full=true` (padrão).
- (c) A placa comprada só vai para o lugar no quadro seguinte (`_place_plates` roda depois). Nos testes, chame `t.call("_place_plates")` antes de medir.
- (d) Parâmetro de função com o mesmo nome de uma variável interna dá Parse Error, e o `-s` trava sem mensagem clara. Dê nomes diferentes (ex.: `part_id` em vez de `id` se já existir `id`).

## Campanha oficial de 12 fases e chuva com raios (T-380)

- Fonte única: `tools/campaign_story_t380.py` → `python -I tools/gen_t370_data.py` (personagens e fases; numa fase que já existe só troca as
  linhas da música) e `python -I tools/gen_t313_campaign.py` (campanha + textos + `docs/CAMPANHA_HISTORIA.md`). `gen_t369_rivals.py` só troca
  as linhas de identidade de um `rival.tres` que já existe (o Modo Criador mexe no resto).
- Ids antigos → novos em `IdAliases` (`scripts/data/id_aliases.gd`); `CharacterRegistry`/`StageCatalog`/`CampaignDef.stage` aceitam o id antigo;
  `CampaignProgress.upgrade_ids` renomeia as chaves do save uma vez (`campaign.ids = 2`). Em teste que monta save antigo à mão depois de
  `data()`, apague `d["ids"]` para simular o save velho.
- Rival apagado/renomeado: `RivalCatalog.find_or_stub(id, onde)` dá bot genérico com aviso; teste `-- --only=rival_refs_t511` lista referências a rival inexistente (linhas RIVAL_AUSENTE_T511); ids renomeados em `IdAliases.RIVALS`.
- Trocar música: linha em `tools/musicas.csv` + `bash tools/recalibrar_tudo.sh`. Duração SEMPRE lida (`AudioStream.get_length()`).
- `RouteStretch` corta a pista antes de um EVENTO fixo (some daquela fase), nunca antes de túnel/ponte/trecho de 2 faixas.
- Climas só da Campanha: `day_rain`, `dusk_rain` (`RaceClimate.CAMPAIGN_IDS`); `RaceClimate.IDS` (lobby/corrida rápida) continua com 4.
- **Armadilha (shader canvas_item)**: `return` dentro de `fragment()` é erro de compilação; o ColorRect com shader quebrado desenha
  BRANCO na tela inteira. Use uma variável de saída e ponha `color = Color(1,1,1,0)` no ColorRect como proteção.
- **Armadilha (prints de raio)**: o relógio da `RainStorm` começa alguns quadros depois do `--shot-delay`; para pegar o clarão use
  `--strike-at` uns 0,15 s antes do instante do print e `--storm-log` (imprime `STORM raio t=...`).
- Busca dos nomes antigos: `tests/test_old_names_t380.gd` (lista de exceções explícita; nome novo de arquivo/doc com nome antigo = falha).

## T-386: canhões do deque afastados e placa csign_classic maior

- `PodSpread` (`truck/pod_spread.gd`): afasta os canhões do deque (nós `POD*`) até a largura dos deques de caixa. Chamado em
  `SocketSeat.seat` (`PodSpread.apply`) e em `place_upper`/`fit_on` (canhões em cima de caixa). O limite é a caixa do encaixe,
  não o `width`, porque o `width` da americana é 0,56.
- `CargoSign.scale_vec`/`sign_grow` no catálogo: a placa cresce pelo campo `sign_grow` (`csign_classic` = 1,25 em largura e
  altura); a espessura não muda.

## Tetos raros (T-382)

Três peças do deque frontal fora da loja (`shop_hidden`), liberadas só no editor de rivais. Detalhes: `docs/AUDITORIA_PECAS.md`, seção 10.
Rodar sempre na raiz do projeto, em Git Bash, com `source tools/env.sh` (define `$GODOT` e `$BLENDER`).

- Refazer modelos e catálogo: `"$BLENDER" -b --factory-startup -P blender/scripts/build_t382_parts.py [-- --only id --no-preview]`,
  depois `"$GODOT" --headless --path game --import`
- Medidas por cabine: `"$GODOT" --headless --path game -s res://tools_dev/measure_t382.gd`
- Imagens (janela): `GODOT=$GODOT PYTHONIOENCODING=utf-8 python -I tools/capture_t382.py [--sheets-only]`
- Testes: `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=rare_roofs_t382` e `-- --only=part_overlap`
- **Armadilha (a)**: `PartFit.socket_parts` deixa as entradas com `"rare": true` fora das tabelas e lotes dos deques (`stack_fit.json`,
  `test_part_fit`, `test_deck_stack`), a menos que o pedido peça o slot `"rare"`.
- **Armadilha (b)**: peça com `shop_hidden` só aparece em `GameState.all_parts()` com a flag `unlock_flag` ligada
  (`PartUnlocks.EDITOR_FLAGS`). Teste ou script que espera a peça na lista precisa ligar a flag antes.
- **Armadilha (c)**: o `--only` de `game/tools_dev/make_thumbs_t271.gd` também acha as peças fora da loja (T-382).

## Peças clássicas retiradas com substituta (T-389)

- `RetiredParts.T389` (`game/scripts/data/retired_parts.gd`): id da clássica → substitutas em ordem, todas no MESMO encaixe. `RetiredParts.has()` já inclui essas 11: loja, garagem, bots, rivais e servidor tratam como peça retirada.
- Migração: `LegacyParts.migrate(profile)` (`game/scripts/data/legacy_parts.gd`, pura, sem cena). É chamada em `GameState.migrate_profile`, depois de `ProfileBuilds.migrate` e **antes** de `_retire_old_parts` (que filtra peça retirada). Troca a clássica em toda montagem (em uso, guardadas e modelos salvos), dá a substituta de graça onde ela ficou montada e devolve o preço cheio da clássica (uma vez só).
- Regra da substituta = "mesma cara": `LegacyParts.substitute(id, body, cab)`. Se a clássica aparecia no caminhão, vale a 1ª substituta que cabe; se estava só guardada (não cabia), a 1ª que também não cabe; sem caminhão, a 1ª da lista.
- Registro no perfil: `legacy_t389` (`LegacyParts.KEY`: `refunded`, `granted`, `swapped`, `total`, `v`). Uma clássica já registrada nunca paga de novo.
- Aviso: `legacy_notice` (`LegacyParts.NOTICE`). `GameState.take_legacy_notice()` lê e apaga (uma vez). A garagem mostra o texto com `legacy_text(n)` de `game/scripts/ui/garage_screen.gd`. Esse script NÃO tem `class_name`: use `load("res://scripts/ui/garage_screen.gd").legacy_text(n)`.
- Backup: `GameState._backup_profile(tag)` grava em `backups_root` + `tag/`; a migração usa `tag = "t389"`, então o padrão é `user://backups/t389/`. Os testes trocam `backups_root` para `user://test_backups/` (`tests/run_tests.gd`); o teste da T-389 usa `user://test_backups_t389/`.
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=legacy_parts_t389` (`tests/test_legacy_parts_t389.gd`; fixture `tests/fixtures/profile_t389_beto.json`).
- **Teste novo que precisa de uma dessas peças deve COMPRAR A SUBSTITUTA, não a clássica.** A clássica não se compra mais (`gs.buy` devolve falso). A lista das 11 está em `retired_parts.gd` (`T389`); para pegar a substituta certa use `LegacyParts.substitute(id, body, cab)`.

## Modelos Meshy da T-390

- Modelos Meshy da T-390: teste `-- --only=meshy_t390`; depois de qualquer `--import` dos .glb novos, rodar `bash tools/import_textures_3d.sh game/assets/props/workshop game/assets/vehicles/dekotora/accessories/meshy game/assets/vehicles/dekotora/interior/meshy game/assets/vehicles/dekotora/interior/meshy/lod`.

## Pinturas de chefe na 2ª vitória (T-397)

- Regra do Marco: pintura de chefe é LENDÁRIA e só sai depois de vencer o chefe `RivalDef.reward_wins` vezes na Campanha (padrão 2; a 2ª vitória contra a Reika Nakamura = f02 + f08). Vitórias valem só em fases de chefe DIFERENTES (`BossRewards.wins`); a mesma fase não conta de novo.
- `game/scripts/data/boss_rewards.gd` (`BossRewards`, puro): `paints_of(rival)` = peças com `PartDef.reward_of` = id do chefe nos encaixes de pintura (mural, traseira, teto); `items_of(rival)` = pinturas + `RivalDef.win_rewards` (`"part:<id>"` ou `"mech:<id>"`); `unlocked_by(stage, campaign)`; `due(profile, campaign)` lista o que já deve ser entregue; `is_boss_paint(d)`.
- Entrega: `BossRewards.due` → `GameState.grant_boss_item(key)` (de graça, UMA vez). A marca fica em `profile["campaign"]["given"]` (`CampaignProgress._given`, mesmo mecanismo da T-337): quem já tem o item não ganha de novo; a checagem roda ao fim de cada corrida da Campanha e ao abrir o perfil (idempotente).
- Peça nova com `reward_of` entra sozinha na lista; não precisa mexer em `boss_rewards.gd`.
- Garagem de teste: `--boss-won=<rival>` (ex.: `--boss-won=boss_punk` = Reika Nakamura) lido em `game/scripts/ui/garage_debug.gd`; com `--demo` aplica a vitória em todas as fases de chefe desse rival (destrava as pinturas dele).
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=paint_t397` (`tests/test_paint_t397.gd`).
- **Armadilha (nome da Reika Nakamura)**: o nome dela é SEMPRE "Reika Nakamura" (com sobrenome). `test_old_names_t380` falha se aparecer o primeiro nome sem o sobrenome em textos ou no código (exceto a tabela de aliases de `tools/campaign_story_t380.py`).

## Lona estampada e pinturas do Takeshi Mori (T-398)

- Nas cargas lonadas a pintura vai NA LONA (`TarpSkin`, `game/scripts/truck/tarp_skin.gd`): Lona verde/graneleira = mural
  nos 2 lados, traseira e teto da lona; caçamba = teto em cima da "Lona da caçamba" (`reason.needs_dump_tarp` sem ela;
  `PartRules.drop_dependents` tira o teto quando a lona sai). `TruckNode.apply_loadout` monta essas pinturas DEPOIS do laço
  (`_mount_tarp_paints`), porque a lona da caçamba precisa existir antes.
- A forma vem de `TarpMeasure` (raios só contra a malha da lona: `truck_tarp` na Lona verde, `truck_plastic_trim` acima de
  1,72 m na graneleira, a malha do `DumpCover`), cache por modelo. Grade = colunas ao longo da face, linhas da barra até a
  quina (normal > 45° = face vizinha); linhas extras perto da quina, senão a corda reta entra na lona de fábrica.
- Material: `StandardMaterial3D` com `detail_uv_layer = DETAIL_UV_2` (o nome no 4.7 é `detail_uv_layer`, não
  `detail_uv_layout`), detalhe MUL + normal do tecido (`tarp_t398/`, `python -I tools/gen_tarp_fabric_t398.py`),
  `vertex_color_use_as_albedo` (barra, costura, vãos), rim leve, `MuralGlow.setup` (acende à noite como os murais).
- Bots não estampam a lona (`TruckConfig.bot_part_ids`). Sondas: `-s res://tools_dev/probe_tarp_skin_t398.gd` (linhas
  `TARP_T398 ... tris= medida_ms=`), vistas `tarp_close`/`tarp_l34`/`tarp_edge` no `shot_t231.gd`; prints
  `bash tools/capture_t398.sh`; testes `-- --only=paint_t398`.
- Importador: pasta `Pintura Caminhão` (sem o "do") aceita (`PERSON_PAINTS`); teto em pé com a própria proporção
  `roof_own_aspect`; mural com `mural_aspect` = proporção da imagem (sem corte de 1%).

## Vozes dos chefes (T-394)

- Falas próprias de uma voz: `game/data/voices/<voz>/falas.tres` (Resource `VoiceLinesDef` com itens `VoiceOwnLine`,
  `game/scripts/data/voice_lines_def.gd` e `voice_own_line.gd`). Hoje só as 7 vozes de chefe (`chefe_01` a `chefe_07`) têm.
- Fonte das falas: `tools/falas_chefes_t394.py`. Depois de mudar qualquer fala, rode `python -I tools/gen_vozes_chefes_t394.py`
  e depois `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd` (os documentos saem de `tools_dev/voice_docs_t394.gd`).
  Não existe `--only=voices_t394`: o gerador de documentos gera tudo de uma vez.
- Abertura de duelo: `VoiceBank.opening_line(voice_id, context, allow_strong, rng)` (`game/scripts/sim/voice_bank.gd`) escolhe a fala
  pelo contexto; o contexto vem de `RivalAppearance.duel_context(rv, level)` (`game/scripts/data/rival_appearance.gd`),
  que devolve `"rematch"` (revanche), `"final"` (último chefe) ou `""`.
- Regra: voz que tem falas próprias fala SÓ essas na corrida (`VoiceBank.candidates`); as falas de banco da voz ficam de reserva.
- Armadilha: romaji antigo com macron em maiúscula (a forma com "ū" maiúsculo do nome de um chefe) quebra
  `game/tests/test_old_names_t380.gd`. Use sempre o nome novo dos chefes ao escrever falas ou dados.

## Interior como peças (T-391)

- Peças: `game/data/parts/int_*_t390.tres` (6, em 5 encaixes `int_seat`, `int_wheel`, `int_cluster`, `int_console`, `int_hang`), todas com `shop_hidden = true` e `unlock_flag = &"interior_t391"` (só o editor de rivais liga). Não têm `accessory_id`: `TruckNode.apply_loadout` pula; só aparecem na cabine (`CockpitView`).
- Armadilha: testes que varrem `data/parts` precisam pular `InteriorParts.is_interior(d)`. Já é feito em `tests/test_part_overlap_scene_t373.gd`.
- `game/scripts/data/interior_parts.gd` (`InteriorParts`, puro): lista de slots (`SLOTS`), `MODELS` (id da peça -> modelo, tipo de encaixe e `display`), `is_interior`, `has_model`, `fit_of(installed)`.
- Cabine: `game/scripts/road3d/cockpit/cockpit_fit.gd` (`CockpitFit`, medidas do encaixe), `cockpit_parts.gd` (`CockpitParts`, monta as peças), `cockpit_display.gd` (`CockpitDisplay`, mostradores do jogo em shader de 7 segmentos). Sem peça instalada vale o interior de fábrica da T-348 (`wheel_t348`, banco do kit, mostradores desenhados).
- Garagem: `game/scripts/ui/garage_interior.gd` (`GarageInterior`), aberta por CÂMERA > POR DENTRO.
- Corrida: a câmera de dentro (T-325, tecla F) mostra as peças e o painel; volante gira e painel mostra velocidade e marcha (`cockpit_driver.gd`, `cockpit_glue.gd`).
- Materiais do interior (Meshy): `look.textured()` usa `finish 11` com `use_vcol 0`. Não mudar isso sem rodar `--only=interior_t391`.
- Comandos: ver a linha "Peças de interior da cabine (T-391)" em `docs/STATUS.md` (garagem `--interior-parts=all|hybrid --view=inside`; corrida `--cockpit --interior-parts=all`).
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=interior_t391` (`tests/test_interior_t391.gd`, 11/11). Prints: `bash tools/capture_t391.sh [PASTA] [casos]`.

## Props de oficina (T-392)

- Layout em `game/scripts/props/prop_layout.gd` (`PropLayout`): o tier de cada prop é a qualidade mínima em que ele aparece.
- Props repetidos vão em MultiMesh (`PropDecor`, `PropFrame`).
- Prop novo precisa passar em `-- --only=props_t392` antes de ir para o jogo.
- Armadilha: não guardar `Mesh` ou `Shader` em `static var`. O Godot acusa "resources still in use at exit".
- Armadilha: lambdas copiam a variável local. Para injetar a hora (relógio), mude o dicionário com merge em vez de trocá-lo por outro.
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=props_t392`. Cena de prints: `game/scenes/tools/props_view_t392.tscn` (args `--place=garage|office --views=... --out=PASTA [--day] [--quality=N] [--measure] [--no-props]`).

## Peças dos chefes (T-399)

Peças exclusivas do Daichi (`boss_oyabun`, dragão) e do Renji (`boss_suit`, art déco). Catálogo: campo `boss_t399` = dono e
`rare: true` (fora das tabelas/lotes das famílias). Fora da loja com a flag `boss_parts_t399` (`PartUnlocks.EDITOR_FLAGS`).
- Modelos e catálogo: `"$BLENDER" -b --factory-startup -P blender/scripts/build_t399_parts.py [-- --only id --no-preview]`
  (geometria em `accessories/boss_daichi_t399.py`, `boss_renji_t399.py`, kit `t399_kit.py`), depois `--import`.
- Dados (.tres + textos pt-BR/en): `python -I tools/gen_t399_data.py`. Neon de chão "uroko"/"deco": `UnderglowFit.segment`.
- Testes: `-- --only=boss_parts_t399`; sonda `-s res://tools_dev/probe_t399.gd -- --geo --fit --body=longo --cab=curta [--ids=...]`.
- Imagens (janela): `GODOT=$GODOT PYTHONIOENCODING=utf-8 python -I tools/capture_t399.py [--sheets-only]` → `docs/capturas_t399/`.
- **Armadilha (a)**: escapamento novo fica "solto" ~2,8 cm em algumas cargas até ganhar o ajuste fino medido:
  `-s res://tools_dev/gen_part_nudge_t381.gd -- --parts=ID --merge` (os da loja têm `part_nudge`; sem ele o teste reprova).
- **Armadilha (b)**: `roof_t382.sweep` troca de referencial quando a curva fica de pé e torce o tubo (triângulos virados em
  bigode/chifre). Use `t399_kit.sweep` (anel transportado).
- **Armadilha (c)**: a caixa da placa (`t231_kit.plate_box`) e o friso de cima do traseiro (`rear_t231._lip`) têm faces no
  mesmo plano também nas peças da loja; o teste da T-399 aceita só esses pares (`KIT_COPLANAR`).
- **Armadilha (d)**: `previews/` tem `.gdignore`: as prévias não entram no APK (o peso conta só .glb e miniaturas).

## Rodas da Meshy (T-407)

Comandos (Git Bash, raiz do projeto, depois de `source tools/env.sh`):
- `"$BLENDER" -b --factory-startup -P blender/scripts/build_t407_wheels.py -- --only id1,id2,id3 --sheet PASTA`
- `python -I tools/gen_t407_data.py`
- `bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/accessories/meshy/wheels_t407 game/assets/vehicles/dekotora/accessories/meshy/wheels_t407/lod`
- `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=wheels_t407`
- `PYTHONIOENCODING=utf-8 python -I tools/capture_t407.py`

Armadilhas:
- **Ordem no sorteio**: os ids começam com `wheel_` para ficarem por último no sorteio das peças fora da loja do
  `test_part_overlap` (a lista de ids sai em ordem alfabética).
- **LOD**: `TruckWheels.attach_part` lê `model_lod` e `lod_m`; o LOD1 tem a meta `part_lod`, que as medidas de encaixe ignoram.
- **Triângulos**: o importador do Godot solta de 0 a 3 triângulos do `.glb` que o Blender conta; o teste aceita 0,5% no catálogo.
- **Cubo de fábrica**: a roda nova fica por cima do cubo de fábrica, que sobra além da face do pneu. Para medir, use
  `game/tools_dev/probe_t407_wheel_face.gd` (`godot --headless --path game -s res://tools_dev/probe_t407_wheel_face.gd`).

## Peças da Meshy com luz e LOD (T-416)

- Blender: `build_t416_daichi.py -- --only ID` (1 peça por processo; malha original de 1,4 mi) e `build_t416_interior.py`
  (lib `lib/t416_meshy.py`: redução + UV nova + bake de cor/normal + emissão da Meshy só como MÁSCARA de luz).
- Triângulo da Meshy vira material do jogo pela textura gravada: ouro = `paint_gold` (matcap), luz = `lamp_tail` (fixa,
  acende à noite) ou `lamp_ruby` (anima; fase na UV.x para `light_anim`), resto = textura `t416_<id>` sem metal.
- LOD em peça comum: `model_lod` + `lod_m` no catálogo -> `AccessoryCatalog.add_lod` (em `attach` e em
  `TruckNode._mount_top`); LOD1 filho `part_lod1` com meta `part_lod` (as medidas ignoram). Rodas continuam em TruckWheels.
- Interior com materiais por CHAVE do CockpitLook: `.json` `"look_keys": true` -> `CockpitParts` troca cada superfície por
  `look.mat(nome)`. Chaves novas: `velvet_purple`, `lacquer`, `lantern`, `eye_red`. Pasta própria `interior/meshy_t416/`
  (o teste `meshy_t390` varre a pasta da T-390 e exige textura).
- Kinds novos do InteriorParts: `chandelier` (encaixe `int_hang`, pivô no gancho; `CockpitView.chandelier` balança;
  `look.set_lamp` = luz âmbar da cabine) e `shifter` (encaixe novo `int_shift`; `CockpitDriver` tira a manopla).
- Exclusivas alternativas: `PartDef.alt_of` = id da outra exclusiva do mesmo rival e encaixe (sem aviso "same_slot").
- Armadilhas: (a) grade com relevo mais fundo que ~11 cm sai da caixa do encaixe; (b) baú mais alto que ~0,67 m não
  cabe em cima do deque nas cabines altas; (c) triângulo < 1e-8 m² reprova (`MeshAudit`): triangule e apague no Blender;
  (d) o lustre no lugar do da T-234 bate no retrovisor interno (vai 16 cm para trás); (e) a peça de cima do deque não
  passa por `attach` (`_mount_top`): o LOD dela é ligado lá.
- Teste `-- --only=meshy_parts_t416`; prints `python -I tools/capture_t416.py`.

## Sons da largada/chegada (T-409)

- **FinishSlam** (`game/scripts/audio/finish_slam.gd`): lê `RaceCinema.cut_kind()` e `cut_elapsed()` depois da câmera; toca o TAM TAM TAM uma vez por corrida, no corte lateral.
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=t409`.
- Atualizado na T-421 (2026-11-15): o FinishSlam toca na linha com `race_finish` (escolha B, 3,0 s; `FinishSlam.HIT_S` = 1,26). O raio do duelo não tem som próprio: a queda do raio toca `duel_bolt_thunder.wav` (troca de `duel_thunder`, que abria com 0,5 s de chiado). `duel_thunder` segue para guardiões e chuva. `BOLT_T409` está desligado; os arquivos da T-409 são reserva sem uso.
- Armadilha: em teste IN_TREE que toca som, faça `player.stop()` e `player.stream = null` no fim; senão aparecem `ObjectDB instances leaked` e `resources still in use`.

## Som do motor padrão 'el' (T-418)

- Padrão = `el` desde a T-418 (`game/data/audio/engine_audio.tres`: `mode` e `mode_mobile` = "el"). Os sintetizados e os loops antigos continuam como opção.
- Testes que precisam dos sintetizados devem fixar `mode_override = "loops"` (ver `tests/test_t197_audio.gd`).
- Refazer uma voz do el: `python -P tools/el_engine_t404.py --voices v8`. Depois de regerar, voltar com `git checkout` os `.ogg` que não mudaram (a codificação OGG não sai byte a byte igual) e rodar `--measure --voices v8` para o relatório bater com os md5.

## Som do motor de cada cabine (T-501)

- Perfil por cabine: `game/data/audio/cabsnd_<cabine>.tres` (`CabSoundDef`); fonte = tabela de `tools/gen_t501_cab_sounds.py` (`python -I`). Nunca edite o .tres à mão sem levar a mudança para o script.
- Regras puras em `scripts/audio/cab_sound.gd`: `cab_of(desc)` (body `canter` = cabine `canter`; sem `cab` = ""), `merge_fx` (soma na cor do escape `exh_fx`), `frame_fx` / `pitch_mul` (tom por giro), `problems`, `distance`.
- `EngineSounds.spec(..., outlet, cab)` e `from_descriptor` (lê `cab`/`body` do descritor). Todo lugar que monta um descritor à mão para o som (garagem, menu, rivais offline) precisa passar `cab` e `body`.
- Ronco grave: camadas `sub:<camada>` no barramento `EngineSub` (só o caminhão do jogador). `_add_layer(..., key)` permite tocar o mesmo som duas vezes.
- Fallback: `cab_sounds = false` em `engine_audio.tres` ou `-- --cab-sound=off`; modo "old" não usa cabine. Rivais: chave do barramento compartilhado inclui `+c_<cabine>`.
- Amostras: `source tools/env.sh && bash tools/render_t501_audio.sh` (janela, Movie Maker) e medidas `"$BLENDER" -b -P tools/audio_t501_measure.py`. O Python do sistema NÃO tem numpy: conversão de WAV só com a biblioteca padrão, medidas no Python do Blender.
- Teste: `-- --only=cab_sound_t501`.
- **T-506: a cabine NÃO escolhe mais o som.** `cab_of` saiu; `CabSound.sound_of(desc)` lê `desc["engine_sound"]` (só os ids de
  `EngineSoundShop.IDS`; curta/chata/desconhecido = ""). Descritor montado à mão para o som: passe `body` (Canter = motor leve)
  e `engine_sound` (`EngineSoundShop.playing(gs.profile, gs.dev_unlock())`), nunca `cab`.

## Sons de motor compráveis (T-506)

- Itens: `game/data/engine_sounds/<id>.tres` (`EngineSoundItem`: ordem, tipo de venda, raridade, ¥, cor da miniatura). Regras puras
  (servidor roda igual): `scripts/shop/engine_sound_shop.gd` (`owns`, `usable`, `playing`, `buy_yen`, `equip`, `grant_gems`,
  `take_back`, `sanitize`, ações `buy_engine_sound` / `set_engine_sound` via `GameState.apply_action`/`refusal_reason`).
- Perfil: `engine_sounds` {id: {paid|gems_tx, at}} (do jogador) e `engine_sound` (do caminhão em edição; está em
  `TruckSwap.MECH_FIELDS`, então cada caminhão da frota guarda o seu). Comprado com gema só vale com `esnd:<id>` na carteira.
- Gema: `shop_buy {"offer": "esnd:<id>", "pay": "gem"|"yen"}` (ShopActions, `loja_gemas`). Estorno: `apply_revocations` tira.
- Áudio: o som comprado toca `el_cab_<id>_*` em QUALQUER voz (`CabSound.own_loops` não confere mais a voz); volume pela
  voz medida nos loops (`gain_db_own` usa `CabSoundDef.loops_voice`).
- Garagem: `ui/garage_sounds.gd` (MECÂNICA > SOM, sub `sound`); miniaturas = forma de onda real
  (`godot --headless --path game -s res://tools_dev/make_sound_thumbs_t506.gd`, depois `--import`).
  Captura: `--demo --t506=flat_quad,jac:americana` (compra os dois, usa o 1º, abre a ficha da americana) + `--shot=...`.
- Teste: `-- --only=engine_sound_shop` (9). Protocolo 38.

## Peças da Meshy do lote 2 (T-419)

- Peças (Blender, a partir da raiz; ID = id da peça, vários separados por vírgula): `"$BLENDER" -b --factory-startup -P blender/scripts/build_t419_parts.py -- --only ID[,ID] [--no-preview]`
- Dados: `python -I tools/gen_t419_data.py`
- Texturas: `bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/accessories/meshy_t419 game/assets/vehicles/dekotora/accessories/meshy_t419/lod`
- Teste: `-- --only=meshy_parts_t419`
- Capturas: `PYTHONIOENCODING=utf-8 python -I tools/capture_t419.py [--only=ext,editor,thumbs]`
- Sonda de encaixe: `godot --headless --path game -s res://tools_dev/probe_t419.gd -- --ids=... --stem=...`
- Armadilhas:
  1. O juiz de encosto (`StripFit` / `FrameFit`) mede pelos VÉRTICES: uma caixa de 8 vértices só encosta nas pontas.
     Corte o para-choque ao longo de x (`dense_x`), em faixas.
  2. O LOD1 do catálogo, num fit "bumper", fica fora do merge: ele precisa de `part_lod` e de
     `AccessoryCatalog.set_lod_ranges`.
  3. Triângulo grande da Meshy com lanterna pintada num canto acende inteiro se a classe for pela média da cor.
     Classifique pela fração de amostras (70%).

## Peças dos chefes T-421 (Meshy, 12 peças)

- Peças (Blender, a partir da raiz; ID = id da peça, vários separados por vírgula): `"$BLENDER" -b --factory-startup -P blender/scripts/build_t421_parts.py -- --only ID[,ID]`
- Foguetes (barras e foguetes de verdade): `"$BLENDER" -b --factory-startup -P blender/scripts/build_t421_rockets.py`
- Dados: `python -I tools/gen_t421_data.py`
- Texturas: `bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/accessories/meshy_t421 game/assets/vehicles/dekotora/accessories/meshy_t421/lod`
- Teste: `-- --only=meshy_parts_t421`
- Sonda de encaixe: `godot --headless --path game -s res://tools_dev/probe_t421.gd -- --ids=... --stem=...`
- Capturas: `PYTHONIOENCODING=utf-8 python -I tools/capture_t421.py [--only=ext,editor,thumbs]`
- Capturas T-425: `PYTHONIOENCODING=utf-8 python -I tools/capture_t425.py --tag=antes|depois`
- T-430: seção dos foguetes medida com `tools_dev/probe_t430.gd` (corte exato no meio; `--rows` imprime ao longo do comprimento); teste `-- --only=rocket_section_t430` (meio >= 90% da largura e 88% da altura do rocket_round).
- Armadilhas:
  1. Só o alto das costas da viseira encosta na testa. Por isso a viseira precisa de algo na altura toda nas costas (a régua preta) e o tampo com pelo menos 40% da altura.
  2. No para-choque da frente, TOP + BOT ≤ 0,28 m, para caber nas cabines chatas largas (vão de 0,345 m).
  3. No aviso de exclusivas, a "âncora" é a 1ª peça em ordem alfabética de arquivo. Os ids novos vêm depois dela.
  4. Foguete da Meshy usa HEAD/MID/TAIL (T-425); o catálogo guarda `module_tris`/`module_tris_lod` e `triangles` = pior caso (2 lados, 10,6 m).
  5. Decida a classe de material ANTES de cortar a malha. A luz é limitável por `lamp_where`.
  6. Outra sessão mexe em `catalog.json` e nos `i18n`: commite esses arquivos por blob (só a sua parte), nunca o arquivo inteiro.
  7. Depois de regerar .glb, rode `godot --headless --path game --import` antes dos testes, senão o teste lê o modelo antigo.

## HUD, T-410

- Arquivos: `ui/components/hud_frame.gd` (`HudFrame`, molduras do kit), `ui/hud/hud_icons.gd` (`HudIcons`, 19 ícones por código), `ui/components/hud_trim.gd` (`HudTrim`, detalhes: andon, ondas, faixa de aviso, parafusos de latão, LED). Fontes Saira e Barlow. Tudo por código, sem shader.
- Ordem de desenho: cada polígono, círculo ou linha é uma chamada de desenho. Desenhe as formas ANTES do texto em cada peça; senão a fonte some atrás da moldura.
- Pontos pequenos: prefira retângulos (`draw_rect`); um polígono de 8 pontos custa mais que um retângulo.
- Níveis de detalhe: qualidade 0, 1 e 2+. Perfil baixo = só retângulos. "Reduzir efeitos" da interface desliga o movimento.
- Medir o custo de desenho: `godot --path game res://tools_dev/hud_probe_t410.tscn -- --quality=0|1|2 --state=race|damage|count|go --measure [--only=gauge|strip|segments|clocks|radar|self]`. Medido: 183 → 185 / 198 / 265 (baixo / médio / alto).
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=hud_t410`.
- Armadilha: em `DamageSegments`, defina `size` antes de testar `index_at` fora da árvore.

## Peças externas da Meshy na loja (T-423)

Peças: `wheel_spike_chrome` (aro), `stack_shield_chrome` (chaminé), `grille_crest_chrome` (grade, só cabines japonesas) e `fb_fog_chrome` (para-choque), todas incomuns, fama mínima 20. Pasta `game/assets/vehicles/dekotora/accessories/meshy_t423/`. Comandos (Git Bash, na raiz, depois de `source tools/env.sh`):

- Modelos: `"$BLENDER" -b --factory-startup -P blender/scripts/build_t423_parts.py -- --only ID` (o aro sozinho; até 3 das outras por processo).
- Dados: `python -I tools/gen_t423_data.py`.
- Texturas: `bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/accessories/meshy_t423 game/assets/vehicles/dekotora/accessories/meshy_t423/lod`.
- Teste: `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=meshy_parts_t423` (7/7).
- Capturas: `PYTHONIOENCODING=utf-8 python -I tools/capture_t423.py`.
- Ajuste de encaixe da chaminé: `"$GODOT" --headless --path game -s res://tools_dev/gen_part_nudge_t381.gd -- --parts=stack_shield_chrome --merge`.

## Torii e leque com baú (T-424)

- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=crest_roofbox_t424` (cerca de 12 min).
- Capturas: `PYTHONIOENCODING=utf-8 python -I tools/capture_t424.py`.
- Armadilhas:
  1. `--only=roofbox` também roda o teste da T-424, porque o nome contém "roofbox".
  2. "crest" é um tipo próprio de `stack`: `stack_pair_ok` recusa, e a regra fica em `CrestStack` (`deck_stack.gd` e `socket_seat.gd` chamam antes).
  3. Os pés se chamam `SEAT_crest_post_*` (BoxMesh), e os testes os tratam como apoio.

Armadilhas:
- (a) Para-choque cujo miolo fica atrás das asas precisa de barra e painel densos nas costas; senão o PartSnap não encosta nas cabines de nariz redondo.
- (b) Nicho de placa no para-choque faz a placa comprada entrar na borda: deixe o nicho liso.
- (c) Escapamento novo precisa de `gen_part_nudge_t381.gd -- --parts=ID --merge` (comando acima).
- (d) Redução por colapso estraga chapa furada: sem LOD1 ou LOD0 mais alto.

## Buzina na viseira e sondas da T-408

- A buzina com viseira embaixo sobe até apoiar nela: `HornClear` (`game/scripts/truck/horn_clear.gd`, máx. 10 cm, 4 mm de folga).
- Sondas (`-s res://tools_dev/...`): `probe_mesh_t408.gd` (estático), `probe_zfight_t408.gd -- --ids=` (montado, lista pares) e `probe_pairs_t408.gd -- --jobs=cab:carga:a+b`.

## Escapamento alto × caçamba (T-428)

- StackHide esconde o protetor perfurado da caçamba quando há peça no slot `exhaust_stacks` (`hide_parts` dos encaixes).
- Armadilha: quem guarda a lataria medida em cache (test part_overlap, audit_parts_t373, gen_part_nudge_t381) precisa ter `_stack_on` na chave.

## Degraus da oficina (T-429)

- Fit `step` (StepFit, `game/scripts/truck/step_fit.gd`). Encaixe `steps_r/l` com `anchor`, `len`, `drop`, `out` e `mode` (`under` ou `side`).
- Teste: `-- --only=steps_t429` (7/7).
- Sonda: `probe_steps_t429.gd -- --body= --cab= --part= [--near=x0,y0,z0,x1,y1,z1]`.
- Vistas no `shot_t231.gd`: `step_34`, `step_side`, `step_back34`, `step_low`, `step_cab`, `step_l34`.
- Armadilha: a folga do PartOverlap é medida pelos vértices, então chapa grande precisa ser dividida (`grid_box`).

## Economia (T-432)

- `ResultDemo` nunca tem dinheiro escrito à mão: o valor sai de `_money` em `game/scripts/ui/result_demo.gd`.
- Teste: `-- --only=pay_t432` (`game/tests/test_pay_t432.gd`).
- Medição: `game/tools_dev/measure_economy_t432.gd`.

## Economia (T-434)

- Interruptores nos testes: `EconomyFlags.use_for_tests(...)` fixa os interruptores do teste; `EconomyFlags.reset_cache()` limpa o cache depois de mudar (`game/scripts/economy/economy_flags.gd`).
- Relógio de teste: `TimeProvider.fake_now` (segundos unix) e `TimeProvider.fake_ticks` (ms desde o início); `-1` = relógio real (`game/scripts/economy/time_provider.gd`).
- Para simular fechar e abrir o jogo, use `ClockGuard.reset_session()` (`game/scripts/economy/clock_guard.gd`).
- Avançar `fake_now` sem avançar `fake_ticks` conta como "pulo" de relógio e não dá tempo.
- Antes de `GameState.apply_race_result`, chame `EcoGame.settle(gs, res, ctx)` (`game/scripts/economy/eco_game.gd`).
- `--check-only` não compila scripts que usam autoloads. Isso é normal e não é erro do código.

## Dano lateral e linha das batidas (T-436)

- Encosto lateral entre caminhões: constantes `SIDE_SOFT_DV`, `SIDE_HARD_DV` e `SIDE_SOFT_MULT` em `game/scripts/sim/collision.gd` (7 m/s, 11 m/s e 8%); a função é `Collision.side_damage_mult`.
- O risco do mural usa `TruckSim.side_scuff` × `DamageModel.MURAL_SCRATCH_PER_HIT`, não `side_hits`.
- `EcoGame.note_crash_cost(gs, res, truck)` deve ser chamado depois de `settle` e antes de `apply_race_result` (o perfil ainda tem as peças como estavam antes da corrida).
- Demos da linha das batidas: `--demo=result_crash` (com a linha) e `--demo=result_clean` (nada custou).
- `game/tools_dev/measure_economy_t432.gd` grava `hits` (por tipo, mais `side_log`) e `side_scuff`.
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=side_damage_t436`.

## Carregamentos (T-445)

- Medidor: `bash tools/measure_t445.sh campaign|garage`. Imprime as linhas `FLOW_T445` (cada etapa do caminho) e `LOAD_T208` (leitura da corrida). Flags: `--menu-wait=S`, `--intro-wait=S`, `--no-prefetch`, `--no-warmup`, `--hold=LISTA`.
- Armadilha 1: `load_threaded_request(..., true)` (com sub-threads) trava a thread principal: um `load()` feito durante a leitura espera a leitura inteira. No jogo, use sempre o 3º argumento `false`.
- Armadilha 2: `queue_redraw` e `scale` não aparecem com `RenderingServer.force_draw` no meio de um `_ready`; para animar nesse caso use `position`.
- Teste: `godot --headless --path game -s res://tests/run_tests.gd -- --only=loading_t445` (5 testes).

## Conta no servidor (T-454)

- Código em `game/scripts/account/`. Interruptor `-- --server --account=on` (desligado = servidor antigo). Chaves só por
  ambiente: `SUPABASE_URL`, `SUPABASE_SECRET_KEY` (nunca imprimir, nunca em arquivo do projeto). Guia: `docs/conta/README.md`.
- O `Crypto` do 4.7.2 confere **ES256** (P-256): o JWT traz a assinatura r||s (64 bytes) e o mbedTLS quer DER
  (`JwkKey.ecdsa_raw_to_der`); a chave pública do JWK vira PEM por `JwkKey.from_jwk` (prefixo SPKI fixo). `Crypto.sign` com chave EC
  devolve DER (testes: `JwkKey.ecdsa_der_to_raw`).
- **Armadilha (HTTPRequest)**: só funciona com o nó DENTRO da árvore (`ERR_UNCONFIGURED`, "!is_inside_tree()"). Em script `-s`,
  faça `root.add_child.call_deferred(no)` e comece as chamadas num `call_deferred`.
- RPC: argumento novo no FIM com valor padrão (`c_hello(..., access_token := "")`, `s_welcome(..., account_json := "")`) continua
  compatível com quem manda menos argumentos (conferido no `net_test`): não precisa subir o protocolo.
- Testes `-- --only=t454` (Supabase falso pelo `HttpQueue.fake`, síncrono); rede `ACCOUNT=1 bash tools/net_test.sh` (linha `T454_REDE`);
  Supabase real só leitura: `tools_dev/account_probe_t454.gd`. Chaves de teste descartáveis em `game/tests/fixtures/jwt_test_*`.

## Conta no jogo: login e cadastro (T-456)

- Autoload `Account` (`scripts/autoload/account.gd`): convidado (anônimo do Supabase), Google pelo navegador com PKCE
  (`GoogleLogin` + `OAuthLoopback` em `127.0.0.1:47365/47366`), sessão criptografada (`SessionStore`), renovação do token
  e `Net.hello_gate` (renova antes do `c_hello`, espera no máximo 3 s). Fica inerte com `--server`, `--bot-client` e em
  headless (sem rede automática). Testes usam uma instância própria com `manual = true` + `demo = true` + `setup(...)` com
  `HttpQueue.fake` (nunca tocam `user://account/` nem o nome do Marco).
- Telas: `scripts/ui/account/` (`AccountGate` decide no `main_menu`; `WelcomeScreen`, `OnboardingFlow`, `OnboardingSteps`,
  `AccountOptions`). Abrir sem mexer no perfil: `-- --onboarding` ou `--onboarding=name|character|cab|body|colors|summary`
  (perfil `user://demo_profile.json` e estado em `user://account/demo/`). Nunca aparece em headless, com `--shot=`,
  `--screen=` etc. (exceto com `--onboarding`).
- Testes: `-- --only=t456`. Sonda real do lado do jogo: `-s res://tools_dev/account_client_probe_t456.gd [-- --create-guest]`.
- **Armadilha (Godot 4.7.2, Windows):** `StreamPeerTCP.get_available_bytes()` devolve 0 mesmo com bytes chegando; leia
  com `get_partial_data(N)` direto (o resultado vazio é normal).
- **Armadilha:** `PackedByteArray` dentro de `Dictionary` é cópia: `(d["buf"] as PackedByteArray).append_array(x)` não
  muda o dicionário. Faça `var b: PackedByteArray = d["buf"]; b.append_array(x); d["buf"] = b`.
- `--check-only` e os comandos desta skill precisam do executável: no PC do Marco é
  `D:\DEV\Godot\Godot_v4.7.2-stable_win64_console.exe` (fora do PATH; `godot` sozinho não existe no Git Bash).

## Google nativo no Android e exportação com Gradle (T-457)

- Pacote Android: **`com.gdm.chromedynasty`** (antes `com.marco.kaidobakuso`; é outro app no celular). Preset Android com
  `use_gradle_build=true`, Min SDK 26, Target SDK 36, só arm64. `game/android/` (modelo Gradle) fica fora do Git.
- APK de teste: `APK_OUT=builds/<nome>.apk bash tools/export_apk_clean.sh` (cópia limpa + `--install-android-build-template
  --export-debug`; confere assinatura, `aapt2 dump badging` e se o `GdmGoogleSignIn` está no dex). **Exporte sempre com
  `GRADLE_USER_HOME=D:/DEV/android-tools/gradle-home`** e `TMP/TEMP` no D: (o C: do PC do Marco tem ~3 GB livres); o script já faz.
- Plugin próprio em Java: `android_plugins/gdm_google_sign_in/` → `bash tools/build_google_signin_plugin.sh` → `.aar` em
  `game/addons/gdm_google_sign_in/bin/`. O `export_plugin.gd` (EditorPlugin, ligado em `[editor_plugins]`) devolve o `.aar`
  (caminho relativo a `res://addons/`) e as dependências Maven; versões iguais às do `build.gradle` (o teste `t457` confere).
- Lado do jogo: `GoogleNative` (ponte, sinais `google_id_token(token)` e `google_failed(code, detail)`) e `GoogleLogin`
  (nativo → `SupabaseAuth.sign_in_id_token` com o nonce CRU; o Google recebe `raw.sha256_text()`). Falhou = navegador;
  cancelou = "cancelled". Testes `-- --only=t457` (ponte falsa).
- **Armadilha (singleton JNI):** `Object.has_method()` não enxerga os métodos Java do singleton Android. Teste a presença
  chamando um método (`bridgeVersion()`), nunca com `has_method`.
- **Armadilha:** script de teste não carrega `EditorPlugin` com segurança no executor de testes; leia o `.gd` como texto.
- SHA-1 da chave de debug deste PC (para o Client ID Android): `keytool -list -v -keystore %APPDATA%\Godot\keystores\debug.keystore`
  com a senha das Configurações do Editor (nunca imprima a senha). Hoje: `1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`.

## Tela de carregamento (T-473)

- Troca de cena: SEMPRE `SceneFader.go(get_tree(), "res://...tscn")` (também a abertura em `main.gd`). Ele lê a cena e o
  retrato do rival com `LoadJob` (`scripts/ui/loading/load_job.gd`, progresso real, arquivo que falta = falha tratada) e abre
  `scenes/ui/TelaCarregamento.tscn` (`LoadingScreen`) só se passar de 0,3 s; regras em `LoadPlan` (`load_plan.gd`).
- Cena pesada que monta tudo num `_ready`: chame `SceneFader.progress(get_tree(), fração)` em alguns pontos (a corrida já
  chama em `_built`; o menu chama 0,2 e 0,6). Sem fader (testes, cena aberta direto) não faz nada.
- **Armadilha (força o quadro)**: dentro de um `_ready` longo só `modulate`, `position` e `visible` aparecem no
  `RenderingServer.force_draw`; texto novo, `queue_redraw` e `scale` esperam o laço principal. Por isso a tela já nasce com
  tudo pronto (dicas e frases com alpha 0, LEDs como ColorRects, % como odômetro de colunas de dígitos).
- **Armadilha (headless)**: `--quit-after 90` termina o jogo no meio da leitura em segundo plano do menu e aparece um falso
  `Parse Error: Failed ... main_menu.tscn:6`. Para conferir a abertura sem tela use `--quit-after 1500`.
- O 3D da cena antiga fica desligado (`get_viewport().disable_3d`) enquanto a cortina opaca está na frente, e também no
  quadro forçado quando já existe câmera 3D; volta antes de trocar a cena.
- Linhas no console: `LOAD_T473 tela apareceu ...`, `LOAD_T473 <cena>: total N ms, tela X s`; marca `LOAD_T208 cena_montada`.
- Prints: `bash tools/capture_t473.sh [PASTA]` (demo, 10 casos + `contact_sheet.png`); fluxo real com
  `-- --loading-shot=ABS.png` (grava a tela no meio de uma troca de verdade, ex.: `tools_dev/measure_load_t445.gd --flow=campaign`).
  Demo: `godot --path game res://scenes/ui/TelaCarregamento.tscn -- --loading-demo=0.42|anim --loading-stage=f05|none
  --loading-kind=race|menu|garage --loading-tip=S [--lang=en] [--reduce-ui-fx]`.
- Dicas: `loading.tip.01..NN` em todos os `data/i18n/*.json`; mudou a quantidade, mude `LoadingTips.COUNT`. No máximo
  `LoadingTips.MAX_CHARS` letras; siga os termos fixos do `test_text_tone_t362` (pedir passagem, embalo, ONLINE).
- Testes: `-- --only=loading` (`test_loading_screen_t473.gd` + `test_loading_t445.gd`).

## Vozes no celular (T-461)

- Fala de diálogo da Campanha: `CampaignVoice.resolve/dialogue` (`scripts/data/campaign_voice.gd`): id do `.tres` se a
  voz do rival tem o arquivo, senão uma fala própria do chefe pelo momento (grupo + expressão). Ids gravados por
  `tools_dev/fill_campaign_voices_t461.gd` (`-- --check` só confere). **Armadilha**: `tools/gen_t313_campaign.py`
  regrava os ids antigos do banco ("07"): rode a ferramenta T-461 depois.
- "Tem áudio" = `VoiceReady` (`scripts/sim/voice_ready.gd`) pelos DADOS (`VoiceDef.audio_durations`), nunca pelo disco:
  o preset Server exclui `assets/audio/*`. Lista do jogador e bots = `VoiceReady.ids()`; mudou o conjunto de vozes
  completas = muda o sorteio dos bots = sobe o protocolo. Depois de gerar falas: `python tools/gen_voices.py --durations`.
- Tocar fala fora da corrida: `VoiceOneShot.play(holder, player, voz, fala, onde, quem, quiet)`; leitura em segundo
  plano: `VoiceCache.of().warm([...])` (nó filho do AudioBus; `VoiceCache.fetch(path)` nos testes sem AudioBus).
  Não guarde `AudioStreamPlayer` em `static var` (recurso preso na saída); o "OUVIR" usa o nó `AudioBus/VoicePreview`.
- Log: `VoiceLog.attempt(...)` imprime `VOZ_T461 ...` com `--voice-log`, tag `voice_log` ou debug no Android.
- Lista de escolha: `VoicePickList.build(box, gs)` (cadastro passo "voice" e garagem). Vozes faltando:
  `tools_dev/voices_missing_t461.gd` → `docs/VOZES_FALTANDO.md`. Testes `-- --only=t461`.

## Vozes dos chefes: auditoria e prioridade (T-483)

- Voz de chefe = `VoiceDef.uso == "chefe"` (`VoiceDirector._is_boss`). Nos MUST (`duel_start`, `win`, `lose`) o chefe
  não sorteia, ignora `_next_talk` (8 s), na chegada ignora o alcance, corta fala de rival comum/a dele de corrida e espera
  até `VoiceRules.boss_pending_s`. Rival comum segue as regras antigas (os testes da T-276 dependem disso).
- **Armadilha**: `tests/test_voices_ui_t461.gd` mede o alcance com o `duel_start` do `chefe_01`: a largada continua com a
  regra de 700/220 m; só `win`/`lose` do chefe ignoram a distância.
- Corrida simulada sem mover nada: `tools_dev/boss_voice_sim_t483.gd` (sim de 2 caminhões, `rules.check_every` enorme,
  relógio empurrado à mão, eventos `overtake`/`truck`/`traffic`/`finish` montados à mão). Relatório:
  `tools_dev/audit_boss_voices_t483.gd` reescreve só o trecho entre `GERADO:INICIO`/`GERADO:FIM` do doc. Testes `-- --only=boss_voices_t483`.
- **Armadilha**: `tools_dev/gen_voice_docs_t276.gd` hoje regrava `docs/AUDIO_VOZES.md` com diferenças além do assunto
  (apaga a nota da T-461 no topo, muda tabelas, mexe no `REVISAO_JAPONES.md`): confira o `git diff` antes de commitar.

## Molduras dos chefes (T-479)

- `BossFrames.para(personagem, fase)` (`scripts/ui/kit/boss_frames.gd`): 1-5 N1, 6-10 N2, 11-12 única; sem arquivo =
  genérica. Dados em `CharacterDef.frame_n1/frame_n2` (prefixo). Componente `scenes/ui/kit/BossPortrait.tscn`
  (`BossPortrait.make(id, fase, BossFrames.Shape.ROUND, px)`); animação pura `BossPortraitFx` (`apply_time(t)`).
- Gerar: `-s res://tools_dev/gen_boss_frames_t479.gd` (sem janela) → `--import`; arquivo NOVO: `-- --patch-imports` +
  `--import` de novo (liga mipmaps). Folhas/GIF (janela): `-s res://tools_dev/boss_frames_sheet_t479.gd -- --out=ABS`.
- **Armadilha (headless)**: `get_viewport().get_final_transform()` vem com escala minúscula sem tela; o componente usa
  no mínimo 1 para decidir a textura pequena.
- **Armadilha (lambda)**: lambda do GDScript copia `int`/`float` locais; contador mudado dentro dela não volta (o
  `gif_writer.gd` usa variáveis do objeto).
- **Armadilha (old_names)**: a busca de nomes antigos confunde a palavra genérica com maiúscula no começo (o acento não conta como letra); escreva sempre em minúscula.
- Glifo de kanji em SVG: `TextServer.font_get_glyph_contours` da NotoSansJP (`orn_c.gd`, `kanji_d`). GIF de revisão:
  `tools_dev/gif_writer.gd`. Testes `-- --only=boss_frames_t479`.

## Mistura de áudio (T-463)

- Números em `game/data/audio/audio_mix.tres` (`AudioMixDef`): volumes de fábrica dos 4 sliders (`music_volume`,
  `engine_volume`, `sfx_volume`, `voice_volume`), `music_player_db`, `voice_trim_db`, EQ6 do Motor/Ambiente, ducking
  (`duck_max_db` -4, `AudioMixDef.clamp_duck` em todo `AudioBus.set_duck`), teto do limitador do Master.
- Barramentos montados por `MixBuses.setup` (`scripts/audio/mix_buses.gd`): `Ambient` → SFX (loop de ambiente novo:
  `p.bus = AudioMixDef.ambient_bus()`), EQ "t463_eq" no começo de Engine/Ambient, limitador "t463_limiter" no Master.
- Ganho por faixa: `MusicGainDef.gain_db(nome|caminho)` / `gain_of_stream(s)` (`data/audio/music_gain.tres`). Player de
  música novo: `volume_db = AudioMixDef.current().music_player_db + MusicGainDef.gain_of_stream(s)`. Música nova:
  `D:/Blender/blender.exe -b --factory-startup -P tools/music_loudness_t463.py -- --write` (~4 min) e depois
  `-P tools/music_mix_t463.py` (tabela da mistura + espectros em `docs/audio_t463/`).
- Opções: slider mexido chama `Settings.touch_audio(chave)`; o arquivo guarda `mix_version` e `touched`; não mexido
  segue a fábrica (`AudioMixDef.read_saved`). Antes x depois: `-- --mix=old`. Testes `-- --only=audio_mix_t463`.

## Diálogos (T-466)

- Todo aviso/confirmação/escolha modal: `Dialogos.aviso(titulo, texto)`, `Dialogos.confirmar(titulo, texto, sim, nao, perigo)`
  ("sim"/"nao"), `Dialogos.mostrar({...})` (spec completa no topo de `scripts/ui/kit/dialogos.gd` e em `docs/DIALOGOS.md`),
  `Dialogos.vip_em_breve(nome)`. Resposta: `d.answered.connect(...)` ou `await d.answered`. **Nunca** `AcceptDialog`,
  `ConfirmationDialog`, `PopupPanel`, `FileDialog`, `Popup.new`, `OS.alert` fora de `scripts/creator/` (o teste
  `test_dialogos_t466` varre o projeto; lista suspensa nova = linha em `DROPDOWN_OK` com o motivo).
- O diálogo é um `CanvasLayer` (80) filho de `pai` (padrão: a cena atual). Fila estática: só um na tela. Testes:
  `Dialogos.fechar_todos()` no começo, `Dialogos.atual()` para achar o aberto, `(d.buttons[id] as Button).pressed.emit()`,
  `d._input(InputEventAction ui_cancel)` para o Esc. Precisa `const IN_TREE := true` (no `_initialize` o root ainda não está
  na árvore: o `_ready` não roda).
- **Armadilha (fila presa)**: um diálogo aberto que não é respondido nem libertado deixa os próximos na fila. `queue_free()`
  do PAI conta como fechado (o serviço olha os ancestrais), mas `queue_free()` de um filho (o corpo) não.
- **Armadilha (foco adiado)**: `grab_focus.call_deferred()` num botão de diálogo que já fechou dá `!is_inside_tree()`;
  use uma lambda que confere `is_inside_tree()`.
- Funções prontas por diálogo: `CareerConfirm.ask`, `OptionsPages.ask_reset`, `GaragePresets.ask_delete`, `EcoUi.fuel_notice`,
  `CampaignBriefing.reward_dialog`, `ProtagonistPicker.ask(pai, pode_cancelar)`.
- Kanji do título só com `Dialogos.kanji_on = true` (desligado: regra T-309). Retrato = `BossPortrait` (id de CharacterDef).
- Prints: `bash tools/capture_t466.sh` (`tools_dev/dialogos_demo_t466.tscn -- --dlg-case=...`, perfil de demonstração).

## Escolha da voz do jogador (T-484)

- Componente `VoicePicker` (`scripts/ui/kit/voice_picker.gd`, cena `scenes/ui/kit/VoicePicker.tscn`): `var p :=
  VoicePicker.make(gs, px); box.add_child(p)`; `gs` precisa de `player_voice()` e `set_voice(id)` (GameState ou um
  FakeGs nos testes). `p.show_tab("m"|"f")`, `p.cards[vid]` (`VoiceCard`: `play_key`, `line`, `on`), `p.last_line`.
  Prints: `p.apply_debug_args()` lê `--voice-tab=f`, `--voice-listen=N`, `--voice-names`.
- Dados: `PlayerVoiceCatalog.current()` (`data/voices/player_voices.tres`): `pickable(g)`, `number_of`, `gender_of`,
  `sample_of`, `is_blocked`, `to_confirm`; `use(c)` troca nos testes (volte com `use(null)`). Voz nova do jogador =
  uma `PlayerVoiceEntry` nova (próximo número da aba) + `voice.pick.name.<id>` em pt-BR e en (o teste cobra).
- Nome na tela: `VoicePickList.short_name(vid)` ("Voz N" ou o nome aprovado) e `full_name(vid)` ("Voz 3 · masculina").
  Nunca mostre `VoiceDef.id`, `display_name`, `elevenlabs_name` nem `timbre_pt` (tem "(biblioteca, T-295)").
- **Armadilha**: `Button` não é contêiner: os filhos do cartão ficam num VBox ancorado (`PRESET_FULL_RECT`) e a altura
  do cartão com a legenda é calculada à mão (`Font.get_multiline_string_size`) em `VoiceCard._fit_height`.
- **Armadilha**: script `-s` que usa classes de UI não compila no `_initialize` (os autoloads `AudioBus`/`Settings` ainda
  não existem); carregue o código num `process_frame` (`load(...).new().run(root)`), como faz o executor de testes.
- Testes `-- --only=voice_picker_t484`; capturas `bash tools/capture_t484.sh`.

## Perfil do jogador (T-485)

- Foto do jogador em qualquer tela: `AvatarDraw.local(gs)` (foto do aparelho se ligada, senão a galeria) →
  `{id, tex, region, photo}`; outro jogador online: `AvatarDraw.of_loadout(desc)` (SÓ id da galeria). Desenhar:
  `AvatarDraw.circle(ci, av, centro, r)` (polígono com UV = recorte redondo sem shader) ou `square(ci, av, rect)`;
  peça do kit `AvatarBadge.make(av, px)` (`chosen` = aro dourado + lâmpada verde, `focused` = aro ciano).
- Dados: `AvatarCatalog` (`data/profile/avatars.tres`, `AvatarEntry` id/gender/image/face_crop); perfil
  `ProfileInfo` (`profile.perfil`: avatar, photo, renames, titulo_atual/titulos_ganhos/moldura_atual reservados);
  `GameState.set_avatar(id)` (ação `set_avatar`, protocolo 37) e `set_avatar_photo(on)`. Arte nova dos bustos:
  `python -I tools/gen_avatars_t485.py` → `--import`.
- Foto própria: `AvatarPhoto.import_file(caminho)` / `save_image(img)` (quadrado 256 px; `AvatarPhoto.path` troca o
  arquivo nos testes); sem `static var` com textura (vazaria na saída). Seletor do sistema:
  `ProfileActions.pick_photo(titulo, done)` (`DisplayServer.file_dialog_show`; headless = `{"error": "no_picker"}`).
  Não abra `FileAccess.file_exists` antes de ler: o Android pode devolver `content://`.
- Nome: `ProfileActions.rename(gs, texto, settings, account)` (NameRules + `NameChange`: 1ª grátis, custo só com
  `perfil_troca_nome_custo` e preço em `ProfileCoins`; testes `ProfileCoins.test_price`).
- Carreira: `CareerStats` (`profile.stats`, `schema` próprio; NÃO suba `SAVE_VERSION`: servidor antigo descarta save
  com versão maior). Ganchos já no `GameState` (compra, reparo, pintura, resultado, prêmio) e no
  `ServerHost._apply_money_only`. Gasto novo = `CareerStats.note_spend(profile, "parts|trucks|repair|paint", valor)`.
  Tempo de jogo só com `GameState.count_play_time` (jogo com tela).
- **Armadilha (placa do resultado)**: a placa da vitória tem 540 de altura em qualquer 16:9/20:9 e o caso
  `result_long` fica no limite: qualquer linha nova no `ResultHeader` estoura `test_result_t328` (a foto e o nome
  foram para o fim da faixa do título, sem altura extra).
- Prints: `bash tools/capture_t485.sh`; demo `-- --screen=profile --profile-demo [--profile-tab=...] [--profile-avatar=ID]
  [--profile-photo=CAMINHO] [--profile-scroll=end]`; corrida `--decorated --profile-avatar=ID "--profile-name=NOME"`.
  Testes `-- --only=profile_t485`.

## Desempenho: montagem em etapas, threads, aquecimento e pool (T-462)

- Cena pesada: divida o `_ready` em etapas com `StagedBuild` (`add(nome, fração, Callable)`); `StagedBuild.wanted(tree,
  online, args)` decide: com `SceneFader` + offline + flags da lista `STAGED_OK_FLAGS` = uma etapa por quadro (deixe a
  raiz em `PROCESS_MODE_DISABLED` até acabar e exponha `is_building()`: o fader espera); senão `run_all()` (testes,
  headless, online, capturas). Progresso sem forçar quadro: `SceneFader.report(tree, f)`.
- Aquecer shaders atrás da tela: `await ShaderWarmup.warm_behind_screen(raiz_3d, de, ate)` (menu e garagem) ou
  `_warm.load_mode = true` (corrida). Picos da abertura vinham do próprio aquecimento rodando durante ela.
- Geometria pesada em thread: só arrays (`SurfaceTool.commit_to_arrays`) no `WorkerThreadPool`; nós e `ArrayMesh` na
  thread principal (`RoadMesh/OppositeRoad3D/TerrainPatch.begin_build` + `finish_build`). Cache estático preguiçoso
  (ex.: `PontesKit.profile()`) tem de ser preenchido antes na thread principal; `Settings` não pode ser lido na thread.
  Confira a malha: `godot --headless --path game -s res://tools_dev/probe_road_build_t462.gd -- --route=ROTA` (hash igual).
- **Armadilha (SurfaceTool.commit)**: com superfície vazia o `commit(mesh)` não adiciona nada e o
  `surface_set_material(count-1)` seguinte pinta a superfície ANTERIOR. Quem trocar por `commit_to_arrays` precisa
  repetir isso (`OppositeRoad3D._chunk_nodes`) para não mudar a aparência.
- **Armadilha (saída com segfault)**: lambda conectada a sinal de servidor que nunca dispara no headless
  (`RenderingServer.frame_pre_draw`) sobrevive ao script e derruba o Godot na saída. Use método (`_on_first_pre_draw`).
- **Armadilha (`_exit_tree`)**: os filhos saem da árvore ANTES do pai; `is_inside_tree()` do filho já é falso no
  `_exit_tree` do pai. Para "nunca entrou na árvore" use `get_parent() == null`.
- Efeitos: `NodePool` (`prewarm` na montagem, `take()` esconde/mostra, `give()` devolve). Nada de `.new()` de nó, malha ou
  partícula no meio da corrida. Som/fala lidos na hora contam em `AudioBus.sync_loads` / `VoiceCache.sync_loads`.
- Medir: `bash tools/measure_t462.sh [rota] [quadros]` (corrida, picos e FPS) e `bash tools/measure_t445.sh campaign|garage`.
  Teste: `-- --only=perf_t462` (9 testes, inclui a proibição de `load()` novo em código da corrida).

## Loja fase 1: carteira, catálogo e compras (T-489)

- Interruptores: `ShopFlags.is_on(nome)` (`scripts/shop/shop_flags.gd`, `data/shop/flags.tres`); `compra_real` SEMPRE falso
  (`LOCKED_OFF`, nem `use_for_tests` liga). Testes: `ShopFlags.use_for_tests(ShopFlags.all_on())` e no fim `use_for_tests(null)`.
  Linha de comando só em build de depuração: `-- --shop=all|off|loja_gemas,passe`.
- Carteira = funções puras `Wallet` (`scripts/economy/wallet.gd`) sobre `profile.wallet` (schema próprio; NÃO suba
  SAVE_VERSION). Iene continua `profile.money`. Nada na carteira escreve `money` (gema nunca vira ¥).
- Compra = ação de servidor: `gs.apply_action("shop_buy", JSON {offer:"part:<id>"|"kit:<id>", pay:"gem"|"yen"})` ->
  `ShopActions` (motivo em `gs.refusal_reason`). O cliente só pede (`ShopClient.request_buy`, offline = "offline").
  Servidor de teste nos testes: `ProfileStore.new("user://test_profiles_xxx/").get_profile(codigo)` (mesmo do servidor).
- Dinheiro real: `ShopPurchases.apply(gs, verificado)` com o retorno de `StubPurchaseProvider.verify(token)`; o stub
  simula `next_state` (purchased/pending/cancelled/failed), `confirm_pending`, `simulate_renewal/expiry/refund`.
- **Armadilha**: método `_set(...)` num RefCounted colide com `Object._set(StringName, Variant)` (Parse Error de
  assinatura): use outro nome.
- **Armadilha**: erro de script dentro de um `test_*` NÃO vira FALHA no executor (aparece "ok"): procure `SCRIPT ERROR` na saída.
- Porta das telas: `ShopEntry.open(tipo, pai)` (sem tela = "Em breve"); confirmação `ShopConfirm.spec/ask`. Prints:
  `tools_dev/dialogos_demo_t466.tscn -- --dlg-case=shop_loja|...|shop_confirm`. Testes `-- --only=shop_t489`.

## Loja: decisões do Marco nos dados (T-491)

- Números da loja ficam em `data/shop/catalog.tres` (vagas `truck_slots_free`/`truck_slot_gems`, menores `min_age`/
  `adult_age`/`minor_monthly_limit_brl_cents`, troca de nome `rename_gems`/`rename_cooldown_days`), `vip.tres`
  (`benefits` com ids de `VipDef.BENEFITS`, `extra_truck_slots`, `rename_cooldown_days`), `pass_s1.tres`
  (`premium_usd_ref_cents`/`premium_brl_ref_cents`) e `brl_ref_cents` em cada pacote. Centavos = só referência: o preço
  que o jogador vê vem do Google Play.
- Kits: `data/shop/kits/*.tres`. `ShopRules.kit_block(kit)` diz por que um kit não vende ("empty" = peças ainda não feitas,
  "above_shop:<id>" = peça acima do teto da loja de ¥); o servidor recusa qualquer kit bloqueado.
- Menores: `ShopRules.real_money_refusal(cat, idade, responsavel_ligou, gasto_mes, preco, pacote)` (pura, sem tela);
  idade < 0 = desconhecida = tratada como menor. `cat.visible_packs(idade)` esconde `hidden_for_minors`.
- Troca de nome: `ProfileCoins.rename_price()` lê `rename_gems` do catálogo; o interruptor `perfil_troca_nome_custo`
  continua desligado (troca grátis) e o stub não tem saldo (gema só no servidor). Testes `-- --only=shop_t491`.

## Vagas de caminhão (T-493)

- Atrás de `ShopFlags.is_on("vagas_caminhao")` (`TruckFleet.on()`). Desligado: nenhum código da frota escreve no perfil (o
  teste `fleet_t493` confere que o perfil não ganha `fleet`). Gancho único no GameState: `FleetOps.ensure(gs)` (cria na 1ª
  vez com cortesia e normaliza; sem interruptor não faz nada) em `migrate_profile`, `select_body`, `select_cab`, `buy_body`.
- Regra pura em `TruckFleet` (`scripts/shop/truck_fleet.gd`): estado de cada vaga `state(p, i, cat, vip)` →
  blocked/free/occupied/locked_truck; vagas de gema = itens `slot:truck:<n>` da carteira (`gem_slots`). Ações em `FleetOps`
  (`fleet_main`, `fleet_add` "slot:modelo", `fleet_remove`, `fleet_lock`) pelo `apply_action`; na tela use
  `gs.fleet_do(acao, arg)` (devolve "" ou a chave de `fleet.reason.*`; "!texto" = motivo já traduzido da garagem).
  Comprar vaga: `ShopClient.request_buy(gs, TruckFleet.OFFER, "gem")` (só online, como toda gema).
- O principal = campos de sempre do perfil. Caminhão de outra vaga no palco: `stage.set_fleet_view(FleetOps.view(gs, i))`
  (`{}` volta ao perfil; a garagem limpa sozinha fora de MODELO > VAGAS). `GarageCategories.subs_of(tab)` em vez de
  `SUBS` quando a lista depende do interruptor.
- Testes ligam com `ShopFlags.use_for_tests(ShopFlags.all_on())` e voltam com `use_for_tests(null)`; servidor =
  `ProfileStore`. Prints: `bash tools/capture_t493.sh` (`--demo --shop=vagas_caminhao,vip --t493=<caso>`).
- **Armadilha**: perfil novo não tem a chave `body` (o padrão "base" vem de `get`); nos testes use `profile.get("body", "base")`.

## Caminhão = cabine + baú, editar qualquer um, mecânica por caminhão (T-500)

- Revê a T-493 (a definição "modelo de carga = caminhão" saiu). Frota `schema` 2 (`TruckFleetMigrate.upgrade` migra a 1).
- **Dois ponteiros**: `main` = caminhão da corrida; `edit` = o caminhão nos campos de sempre do perfil (body, cab,
  installed, paint, cab_paint, decals + mecânica `TruckSwap.MECH_FIELDS`). Toda ação da garagem mexe no caminhão em edição
  sem mudar nada (cliente e servidor). Trocar: `fleet_edit "<vaga>"` (`TruckSwap.swap_edit`). `fleet_main` só muda a corrida.
- **Nunca leia o "principal" pelos campos do perfil quando a frota está ligada**: use `gs.truck_descriptor()` (faz
  `TruckSwap.as_principal` numa cópia). A cena da corrida lê os campos direto, por isso a garagem chama
  `gs.fleet_end_edit()` no `_exit_tree` e o `migrate_profile` (carregar / servidor adotar) volta a edição ao principal.
- Peças únicas: `TruckUnits` (`owned/users/spare`, chave "body:<id>"/"cab:<id>" em `fleet.units`); preço de cabine em
  `ShopCatalog.truck_cab_yen` (vazio = todas grátis). Na garagem: `FleetOps.needs_unit(gs, kind, id)` (precisa comprar mais
  um), `FleetOps.piece_block` (motivo), `fleet_buy "cab:<id>"`; baú usa o `buy_body` de sempre (paga mais uma unidade e
  mantém a cabine com a frota ligada). Canter não usa unidade de cabine.
- Trancado agora é por vaga (`fleet.locked = [vaga]`, `fleet_lock "<vaga>"`). Dois caminhões podem ter o mesmo baú grátis:
  `TruckFleet.slot_of_body` não existe mais (use `TruckUnits.users`).
- Prints `bash tools/capture_t500.sh` (`--demo --shop=vagas_caminhao,vip --t500=slots|editing|mech|in_use|pick`).
  Testes `-- --only=fleet_t500`, `-- --only=garage_fleet_t500` (+ os da T-493).

## VIP (T-496)

- Atrás de `ShopFlags.is_on("vip")` (`VipState.on()`). VIP de verdade = `VipState.active(p)` (interruptor + direito `vip`
  na carteira, que só o servidor escreve); benefício = `VipState.has(p, id)`; números em `data/shop/vip.tres`.
- Contadores do servidor em `wallet.perks` (`VipPerks`): atalhos e vale do dia, trocas de nome, visual do mês. Ações de
  servidor `vip_voucher "<peça>"`, `vip_monthly ""`, `name_change {"name"}` (`VipActions`, pelo `apply_action`; motivo
  `VipActions.text(refusal)`). Na tela use `VipUi.ask(gs, acao, arg)` (online = servidor; depuração offline = local).
- Ligar/desligar o VIP nos testes: `StubPurchaseProvider.purchase("vip_monthly")` + `ShopPurchases.apply(gs, stub.verify(tok))`;
  cancelar = `stub.simulate_expiry(tok)` + apply. Na tela de depuração: `VipUi.debug_subscribe(gs)` / `debug_cancel(gs)`
  (guarda o stub em meta do GameState: limpe `vip_test_store`/`vip_test_token` no fim do teste).
- `RepairQueue.enqueue(..., mechanics)` com fila por mecânico (`bay`; sem chave = bay 0, save igual ao de antes);
  `fit_mechanics` quando o VIP acaba. `ProfileBuilds.max_presets(p)` no lugar de `MAX_PRESETS`.
- Troca de nome: `NameChange.server_flow()` (vip ou loja_gemas) muda tudo para o servidor; o cliente marca o pedido
  (`mark_waiting`) e `Net._adopt_profile` aplica o nome aceito (`on_server_profile`).
- Modo foto: `PhotoCapture.shoot(no_3d, tamanho)` (SubViewport com o mesmo World3D e câmera copiada; headless = null),
  `PhotoCard.layout/render`. **Armadilha**: `CanvasLayer` não é `CanvasItem` (array tipado `Array[CanvasItem]` não aceita).
  **Armadilha**: lambda com `call_deferred` que captura um nó já liberado dá "Lambda capture at index 0 was freed": use método.
- Prints `bash tools/capture_t496.sh`; testes `-- --only=vip_t496`.

## Acelerar automático (T-465)

- Regra pura `AutoThrottle` (`scripts/input/auto_throttle.gd`): `access(online, profile)` = "ok" | "online_vip" (online,
  `vip` ligado, sem VIP) | "online_off" (online com `vip` desligado: não oferece); `active(opção, online, perfil)`;
  `throttle(pedal, freio, on)` = 1 no fundo, 0 com freio >= `BRAKE_LIFT` (o freio solta o acelerador).
- Só a ENTRADA muda: `LocalInput.auto_throttle` (a corrida liga em `_setup_auto_throttle`; Opções na pausa reaplicam em
  `_refresh_auto_throttle`). Simulação, `Commands` e protocolo iguais; o servidor não diferencia (trava = cliente, pelo
  direito `vip` que veio do servidor: `Wallet.keep_server_copy`).
- Tela: `Settings.auto_throttle` (grupo Geral de Opções > Controles, dica muda pelo VIP; sem VIP com `vip` ligado = aviso
  âmbar + CONHECER O VIP), pedal da tela com placa AUTO (`TouchControls.auto_on`), tag AUTO no velocímetro
  (`SpeedGauge.auto_throttle`), linha ACELERA = AUTO na dica de controles, aviso na contagem (junto do aviso da carga).
- Depuração: `--opt=auto_throttle=true` (não grava), `--auto-throttle-as=online_vip|online_off` (aviso do online numa
  corrida offline). **Armadilha**: em `-s` (SceneTree) o `AutoThrottle` não compila (depende de `VipState` → `UiTheme` →
  autoload `AudioBus`); ferramentas copiam a regra (`tools_dev/measure_auto_throttle_t465.gd`).
- Prints `bash tools/capture_t465.sh`; testes `-- --only=auto_throttle_t465`.

## Prédio da Loja e tela da Loja (T-494)

- Prédio: `MenuStopShop` (`scripts/ui/menu_bg/menu_stop_shop.gd`), montado por `MenuBgTruckStop` em `loja` (dict: node,
  doors, open/goal, sign, board, lights). Lugar da câmera `spot_frame("shop")`; `_spot_changed` põe `loja.goal`;
  `MenuStopShop.animate` corre as portas. `-- --no-t494` tira. Tocar: `stage.shop_hit(pos)` (só com `stage.spot == "shop"`).
- **Prop estático barato:** `BoxBatch` (`scripts/ui/menu_bg/box_batch.gd`) junta caixas coloridas numa malha com até 4
  superfícies (SOLID / LIT unshaded / GLOW unshaded x3 / GLASS), cor por vértice, sem textura. Use em vez de 1 `box()` por peça.
- **Armadilha (memória de vídeo):** cada tamanho de fonte (e cada `outline_size`) de `Label3D` cria um cache de letras;
  4 letreiros com tamanhos diferentes custaram +13 MB de vídeo. Use UM `font_size` e varie o `pixel_size`.
- **Armadilha:** `GarageKit.well()` já tem um VBox dentro (`get_meta("inner")`): ponha o conteúdo nele, nunca `w.add_child`
  (fica por cima). `Object.get_meta(nome, null)` sem a chave imprime ERROR: use `has_meta` antes.
- Tela: `ShopEntry.open("loja"|"gemas"|"kits"|"passe", pai, aba)` → `ShopScreen` (CanvasLayer 65, VIP 70 por cima).
  Abas = interruptores (`ShopScreen.tabs_on()`), conteúdo `ShopTabs`/`ShopTabExtras`. Dinheiro real: `ShopTestStore.buy`
  (loja falsa só em depuração offline). Garagem abre MODELO > VAGAS pelo meta `ShopScreen.JUMP_META`.
- Prints `bash tools/capture_t494.sh`; medidas `bash tools/measure_t494.sh cel pc baixa`; testes `-- --only=shop_t494`.

## Cor das peças: o que a grade oferece (T-509)

- A cor L/R (`DecoStyle.apply`) pinta só os papéis `deco_body`/`deco_trim`/`deco_led`/`deco_neon` que a peça TEM montada.
  A garagem usa a tabela medida `assets/vehicles/dekotora/truck/part_color_roles.json` (`PartColorRoles`): `offered()`
  (uma cor por visual diferente; fica a atual, senão a de fábrica, senão a mais barata), `swatch()` (papel de maior área +
  faixa), `has_role()` (grade de LED/neon e `PartLights.has_lights`), `paintable()` (sem corpo nem painel = "Cor fixa").
- **Mudou peça, fit que gera malha ou criou peça da oficina**: `godot --headless --path game -s res://tools_dev/audit_color_t509.gd -- --write-roles`
  (~1,5 min; `--only=id1,id2` refaz só essas, `--out=ABS.json` grava a medida). Teste `-- --only=part_color_t509` (~1 min)
  acusa tabela velha, cor oferecida igual a outra e grade de luz que não muda nada.
- `materials_used` do catálogo lista papéis a mais (ex.: frisos de cromo com `deco_led`/`deco_neon`): não use para decidir
  o que a peça mostra; use `PartColorRoles`.
- Comparar capturas sem olho: `-s res://tools_dev/pixel_diff_t509.gd -- A.png B.png ...` (sem tela; % de pixels diferentes).
- **Armadilha (teste que monta centenas de peças num quadro)**: o executor não roda quadros, então o que a montagem manda
  apagar com `queue_free` (setas, placas, assentos) fica na árvore e cada `apply_loadout` varre mais nós (15 min em vez de
  1). Tire a peça e apague na hora o que estiver `is_queued_for_deletion()` (`_flush` em `tests/test_part_color_t509.gd`).
- **Armadilha (heredoc)**: texto com crases num `<<EOF` sem aspas vira comando do bash. Use `<<'EOF'` ou a ferramenta Write.

## Visão de dentro no celular: botão do volante (T-514)

- Botão `cockpit` em `TouchLayout.build(hud, s, insets, lefty, cockpit=true)`: logo acima da CAMERA (mesma coluna, áreas de toque
  a 1 unidade). Está em `TouchLayout.TAPS` (vale ao soltar perto do botão). `TouchControls.tapped("cockpit")` →
  `race_scene_3d._on_touch_tap` → `CockpitGlue.toggle()`; `CockpitGlue.toggled(wanted)` acende o botão (`TouchControls.set_lit`).
- Toda tecla/botão que entra ou sai da cabine passa por `CockpitGlue.toggle()` (F, ícone do PC, segurar CAMERA, C dentro,
  botão da tela); nunca escreva `wanted` direto, senão a luz do botão da tela fica errada.
- Opção `Settings.touch_cockpit` entra em `TouchControls.layout_key()` (o HUD refaz o layout). Botão novo nos controles na tela:
  rode `touch_t362`, `hud_t202`, `combo_scene_t321` (o combo embaixo dos relógios no 20:9 tem só ~1 unidade de folga acima
  do volante) e `hint_t362`.
- `--touch-lefty` força o canhoto sem gravar (capturas). Prints `bash tools/capture_t514.sh [PASTA] [casos]`; teste
  `-- --only=touch_cockpit_t514`.

## Rotas de frete com música (T-513)

- `FreightRouteDef` (`scripts/data/freight_route_def.gd`) **estende `StageDef`**: duração lida do .ogg, `ref_time()` = música +
  `margin_s` (2 s nos fretes, 5 nas fases), `StageCalibrator`/`warnings()` iguais. Extra: `traffic` (-1 = do trecho), `race_route()`
  (trecho + trânsito + `extra_length_m`), `climate_id()`, `deadline(perishable)` = ref × `deadline_mult` (1,2).
  Catálogo `FreightRouteCatalog` (`data/freight_routes/rNN.tres`, `root` trocável nos testes como o `StageCatalog`).
- Contrato: `route` = trecho base (NÃO mude: Fama, rival, cidades, cansaço, recordes, saves), `froute` = rota de frete.
  T-518: a rota é escolhida pelo jogador (`Contracts.with_route`); `assign_routes`/`last_froute` saíram.
  `Contracts.deadline_of` usa a rota; `start_stage` tira o `froute` (fase corre a pista dela).
- Corrida: `FreightRace.route_for(gs, route, quick, online)` (null na Campanha, rápida, teste de rival, online, outro trecho);
  música = `FreightRace.stream_of(fr)` no mesmo parâmetro da música da fase do `RaceAudio.setup` (null = música de antes).
  Depuração `-- --froute=r03` (linha `FRETE_T513`).
- Prévia de música em tela: `MusicPreview` (nó; `toggle(id, stream)`, 10 s a partir de 30%, abaixa o player do `AudioBus`;
  sem janela só muda o estado). Folha do frete: `FreightSheet.build(..., on_listen, listening)`.
- Fonte das rotas: `python -I tools/gen_t513_fretes.py` (cria rota/CSV/textos; rota existente só troca as linhas da música).
  `bash tools/recalibrar_tudo.sh` já inclui. Música nova de frete: loudness `music_loudness_t463.py -- --write` (mede `music/frete/`).
- **Armadilha (heredoc)**: em `bash` use SEMPRE `<<'EOF'` (com aspas) para texto com crases; `<<EOF` executa o que está entre
  crases (na T-513 isso rodou `bash tools/recalibrar_tudo.sh` sem querer). Para editar docs prefira a ferramenta Edit.
- **Armadilha (folha que não cabe)**: `tests/test_freight_t334.gd` exige a folha inteira sem rolar em 960x540 (324 px). Tecla
  do kit dentro da folha: afine o stylebox (`content_margin_top/bottom` = 2) ou ela pede 27 px de altura.
- Testes `-- --only=freight_routes_t513` (11; o da calibração roda o bot nas 10 rotas, ~1 min), `freight_t334`, `test_contracts`.
- Editor: `scenes/creator/freight_editor.tscn` (aba "Rotas de frete" a partir de FASES); `stage_editor.gd write_map()` põe as rotas
  no `docs/MAPA_FASES_PERSONAGENS.md`.

## Fretes com escolha livre da rota (T-518)

- O quadro (`Contracts.generate`) NÃO põe mais `froute`; a rota vem da escolha: `Contracts.with_route(c, "r03")` = cópia com
  `froute` + prazo da rota (rota de outro trecho/sem música = cópia sem rota). O quadro salvo nunca muda.
- Mercado: `FreightMarket.cards` (id -> `FreightRouteCard` row; metas `froute`, `slip`, `listen`, `locked`, `played`),
  `open_route`, `_open(id, animate)` (cargas do trecho entram logo abaixo do cartão), `_listen_route(id)`, `_reveal(id)` (rola
  até o cartão; não roda sem tela). `_rows` = só as etiquetas da rota aberta. Partes fixas em `FreightMarketLayout`.
- Rotas jogadas: `FreightPlays` (`profile.freight_routes`: n, won, best, len; `note(profile, contract, res)` no
  `apply_race_result`; `migrate` uma vez do `contracts.done`). Melhor tempo escondido se `len` ≠ pista calibrada de hoje.
- Amanhecer: `RaceClimate.DAWN` / `FREIGHT_IDS` (editor das rotas, `key()`); `IDS`/`CAMPAIGN_IDS` sem ele. `WeatherIcon`
  desenha "dawn" (sol meio nascido, horizonte azul). No papel, o ícone vai num disco azul-noite (a lua é cortada com #0b1222).
- Depuração: `--market-route=r08`, `--market-demo=played` (perfil de demonstração). Prints `bash tools/capture_t518.sh`.
- Armadilha: um botão dentro de um cartão `make_tappable` não dispara o toque do cartão (`_on_button`); a tecla ▶ do cartão
  só toca a prévia. Abrir outra rota para a prévia só se for de outra rota.

## Modo cinema: gravar vídeo e fotos (T-515)

- Porta única `CinemaHook.create(owner, "race"|"garage"|"menu")` (`scripts/debug/cinema_hook.gd`): só em build de depuração
  com `-- --cinema=ABS.json`; o código fica em `scripts/cinema/` (fora dos 3 presets: `exclude_filter`). Nunca cite classes de
  `scripts/cinema/` no código do jogo (chame por `call()`), como o Modo Criador.
- Gravar: `"$PY" -I tools/cinema/record.py tools/cinema/shots/<roteiro>.json [--res WxH] [--set chave=json] [--suffix _x]`
  (Movie Maker com JANELA; `game/override.cfg` temporário impõe a resolução porque `window_width_override=1440` do projeto
  ignora o `--resolution`; corta nas marcas `CINEMA_MARK`; música do jogo mutada por padrão `--opt=music_volume=0.0`).
  Folha: `tools/cinema/sheet.py`; entrega ao site: `tools/cinema/deliver.py`. Guia das chaves: `tools/cinema/README.md`.
- 2560x1440 grava a ~7% do tempo real (40 s ≈ 10 min); 4K a 4% e 49 MB/s. Uma gravação por vez (Godot ~4 GB).
- ffmpeg do PC: `C:\Program Files\DownloadHelper CoApp\ffmpeg.exe` (n6.0, sem `drawtext`/libass: textos de vídeo saem do
  Godot em PNG e entram com `overlay`).
- **Armadilha**: `--check-only -s` em script que usa autoload (Settings, AudioBus, Net) acusa "Identifier not found" falso;
  valide rodando a cena. Class_name nova em `scripts/cinema/` precisa de `--import` antes (senão "not declared in scope").
- **Armadilha**: janela/`root.size` maior que o monitor não muda a tempo num `-s`; para imagem de tamanho exato use uma
  `SubViewport` (`tools_dev/labeled_sheet_t515.gd`, folha com legenda).
- **Armadilha**: o galpão da garagem (`garage_hall.glb`) tem o letreiro "CHROME DYNASTY GARAGE" (T-525; antes "KAIDO GARAGE") juntado na malha `hall_neon_pink`
  (não dá para esconder só ele); nas fotos dos chefes a câmera alta (el 13°) deixa o letreiro fora do quadro.

## Cromo na garagem e teto do baú (T-522)

- Na garagem (`GarageStage.in_hall`) o caminhão recebe `TruckNode.chrome_hall = true` antes do `add_child` e o cromo vira
  `ChromeHall` (`scripts/truck/chrome_hall.gd`, via `ChromeMatcap.material(mode, target, hall)`; mesmo `resource_name`).
  Corrida/menu/servidor: padrão `false` (matcap de antes). Teste `-- --only=chrome_hall_t522`.
- **Armadilha (z-fight)**: no baú (`blender/scripts/truck3d/body.py`, `_box`) `roof_panel` (aço) e `trim_top` (cromo) têm o
  topo na MESMA altura. Mancha/triângulo que "segue a câmera" num teto plano = suspeite de faces coplanares antes de mexer
  no reflexo. Diagnóstico rápido: trocar `EMISSION` do shader por uma cor de depuração (o que não colorir é outro
  material) e listar as faces viradas para cima por material/altura (`surface_get_arrays` + histograma de y).
- Sonda de câmera na garagem sem Movie Maker (vários ângulos, noite/dia, Forward+ ou celular):
  `"$PY" -I tools/cinema/garage_probe.py PASTA_ABS nome --cab flat_wide --body longo [--day] [--angles full|four|sweep]
  [--compat --quality 1]` (~2 min; roteiro de cinema com eventos `cam` + `photo`; perfil descartável).
- Uniforms `source_color` são sRGB (0,2 vira ~0,03 linear): cores escuras de reflexo somem; ajuste olhando captura.

## Cromo da corrida e "assento" de 1 mm (T-526)

- `ChromeMatcap.SHADER` tem `vertex()`: face de cromo virada para cima (normal do MUNDO, y > 0,9) recebe a profundidade do plano
  `seat` = 1 mm abaixo, deslizando o vértice na linha de visão (`MODELVIEW_*`, volta ao modelo com
  `transpose(MODELVIEW_NORMAL_MATRIX)`): mesmos pixels, sem fresta. `ChromeHall` (garagem) usa 1 mm geométrico.
- **Armadilha (folga de 2 mm)**: os scripts das peças levantam frisos/barras cromadas 2 mm (`off=0.002`) sobre a superfície.
  Qualquer deslocamento de cromo >= 2 mm afunda esses frisos (e folgas de exatamente N mm viram z-fight novo). Antes de mexer
  em `seat`, rode a auditoria: `godot --headless --path game -s res://tools_dev/chrome_seat_audit_t526.gd -- --seat=0.001
  [--dir=res://...] [--out=ABS.txt]` (~6 min nos 360 .glb; FLUSH = empate resolvido, REVEAL = o que passa a aparecer).
- **Armadilha (luz atrás de luminária)**: listras largas com degraus num lugar só, que NÃO somem com `shadow_bias`, = sombra
  de um objeto fino visto de lado e colado na luz (na garagem: painel de LED a 0,5 m da luz principal). Teste de raio
  `Geometry3D.segment_intersects_triangle` da luz até a superfície diz quem faz sombra. Correção da garagem:
  `GarageStage.no_panel_shadow` (painéis do teto sem sombra).
- Prints da corrida antes x depois: `bash tools/capture_t526.sh PASTA [casos]` (perfil `--decorated`, câmeras far/cinema/olhar
  para trás/fixa no teto/celular). Teste `-- --only=chrome_seat_t526`.

## Tela de título (T-521)

Toda abertura nova do app mostra a imagem do título (`title_screen.gd`) com ENTRAR / TOQUE PARA JOGAR. Flags: `-- --title` (forçar), `--no-title` (pular), `--title-account=` (simular conta), `--touch`, `--title-enter-after=` (entra sozinho, para captura). Capturas: `tools/capture_t521.sh`. Teste: `-- --only=title_screen_t521`.

## Edição DEMO e APK da demo (T-519)

- Demo = a MESMA build com a feature tag `demo` (preset **"Android Demo"**, `custom_features="demo"`; mesmo pacote
  `com.gdm.chromedynasty`, mesmo login/save). No PC: `-- --edition=demo`. Dados: `game/data/edition/demo.tres` (`EditionDef`:
  `stages` f01–f04, chaves de texto `demo.*`, `freeze_economy`); quem lê: `GameEdition` (`scripts/data/game_edition.gd`).
- Regras: `CampaignProgress.status` devolve "locked" (motivo `demo.stage_locked`) para fase fora da edição, mesmo vencida num
  save do completo; `next_stage`/`counts` só olham as fases da edição; `EconomyFlags` ignora user file e `--eco=` com
  `freeze_economy`; a edição NUNCA escreve no perfil. Aviso `DemoBadge` (título topo, menu embaixo, cabeçalho da Campanha);
  `TitleScreen.version()` ganha "-demo"; caixa "Fim da demo" em `CampaignBriefing.show_demo_end()`.
- Testes forçam a edição com `GameEdition.use_for_tests(GameEdition.demo_def())` e voltam com `use_for_tests(null)` (o
  `TestCase` não tem before/after). Teste `-- --only=demo_edition_t519`.
- APK: `APK_OUT=builds/x.apk APK_PRESET="Android Demo" bash tools/export_apk_clean.sh /d/DEV/tmp_claude/<pasta_vazia>`
  (sem `APK_PRESET` = "Android", completo). Um export por vez. A tag aparece no `assets/project.binary` do APK.
- Fase nova na demo = só editar `stages` do `demo.tres`. Arquivos dos chefes fora da demo continuam no APK (save compatível).

## Idade, termos e responsável (T-541)

- Toda pergunta "pode X?" (online, compra, conta na nuvem, pacote de R$ 250) passa por `LegalGate` (`scripts/account/legal/`).
  Regras puras em `AgeRules`; arquivo `user://account/legal.json` (`LegalState`). Telas: `LegalFlow.open_over(pai, passo, so_um)`
  (`scripts/ui/legal/`), na mesma estrutura das telas do início (véu, placa de aço, título dourado, neon embaixo à direita).
- Não valem sem tela (testes, `--server`, `--bot-client`) nem, só em build de depuração, com argumentos de captura
  (`LegalGate.SKIP_PREFIXES`; tela nova de captura = acrescente lá). Release/demo: nada pula.
- Testes: `LegalGate.use_for_tests(ARQ_TEMP)` + `LegalGate.clock`, e no fim `LegalGate.reset_tests()`; `LegalLinks.testing = true`
  não abre o navegador; `LegalScreens.quit_fn` não fecha o teste. `-- --only=age_gate_t541`.
- Capturas: `-- --legal=lights|age|rules|block|guardian|pin|panel [--legal-age=AAAA-MM]` ou `bash tools/capture_t541.sh PASTA RES pt|en`.
- `Tr.t(chave, [args])` com args numa chave sem `%s` dá erro: só passe args para chaves que têm `%s`.

## Excluir conta e créditos (T-542)

- Teste: `-- --only=t542`.
- Capturas: `APPDATA=<pasta isolada> bash tools/capture_t542.sh PASTA [960x540|1200x540] [pt|en]`.
- Flag de depuração: `--account-demo=guest|google|ask|done|wipe|offline|pending|left|credits` (use com `--screen=options --options-tab=account`).
  Só na versão de teste; usa `user://account/demo/` e o Supabase falso.
- `credits.json` é gerado por `python tools/build_legal_pages.py`.
- Teste do Supabase falso: `python -I tools/test_account_deletion_t542.py`.

## Tamanho da interface no celular (T-586)

- UM ponto: `UiScale` (`scripts/ui/ui_scale.gd`) muda `get_tree().root.content_scale_factor`. Automático: PC 1,0; celular 3,6 / altura em polegadas (1,0..1,35).
  Chamado por `Settings._ready` (`UiScale.watch`), por `SceneFader` antes de trocar de cena e no `scene_changed`. Corrida (`UiScale.NATIVE_SCENES`) = 1,0.
- `UiScaleFit` (nó na raiz) baixa o fator por tela se os containers de cima pedem mais que a tela (`needed_size`, `fit_factor`). Log: `-- --ui-scale-log` (`UISCALE_T586`).
- `UiScale.compact()` = tela com menos de 465 unidades de altura (só com fator grande; PC nunca): use para apertar partes fixas (garagem: 4 colunas nas subabas, miniatura 44).
- Opção `Settings.ui_size` (0 auto, 1 100%, 2 115%, 3 130%) em Opções > Gráficos. Capturas do celular: `bash tools/capture_t586.sh PASTA 1.3 1200x540 [telas]` (`EXTRA=--ui-scale-log`).
- Armadilha: não chame um método de `_set` num Node (é o `Object._set(StringName, Variant)`): o script não compila e derruba os autoloads.
- Tela nova: precisa caber em 960x540 E não depender de altura fixa; com 1,3 o celular vê ~923x415 (o `UiScaleFit` reduz, mas então a tela não cresce).

## Logo da empresa (T-595)

- `CompanySplash` (`scripts/ui/company_splash.gd`, camada 110): tela do logo GDM, ~2 s, pulável. Aberta em `main.gd` junto com `SceneFader.go`. Flags: `--logo`, `--no-logo`, `--logo-shot=ABS.png` (captura), `--quit-after-logo`.
- `BrandLogo.make(h)` / `BrandLogo.attach_corner(tela)` (`scripts/ui/components/brand_logo.gd`): logo pequeno no canto. Usado no carregamento, título, idade/termos, boas-vindas e no topo de Créditos e licenças.
- Teste: `-- --only=splash_logo_t595`.
- Capturas: `bash tools/capture_t595.sh PASTA 1200x540 1|1.3`.
- Tela nova de captura que não deve mostrar o logo: acrescente o prefixo em `TitleLayout.SKIP_PREFIXES` ou `CompanySplash.SKIP_EXTRA`.

## Progressão / Oficina (T-593)

- Godot: o executável é `D:\DEV\Godot\Godot_v4.7.2-stable_win64_console.exe` (não há `godot` no PATH).
- Física por nível: `godot --headless --path game -s res://tools_dev/measure_progression_t593.gd -- --out=ABS.csv [--top-b]`.
- Campanha: `godot --headless --path game -s res://tools_dev/measure_progression_campaign_t593.gd -- --rule=matrix|atual|proposta|solo --stages=f01,... --player=1,T,5 --seeds=3 [--no-traffic] [--rain=0.85] [--pilot=good|cautious] --out=ABS.csv`.
- Armadilhas:
  - O bot jogador é pior que humano no duelo: compare níveis entre si, não a porcentagem.
  - Com 1 semente o trânsito domina o tempo: use `--no-traffic`.
  - `boss_s` = tempo do jogador quando o jogador vence (não é o tempo do chefe).
- Documentos: `docs/PROGRESSAO.md` (12 perguntas na seção 12), `docs/PROGRESSAO_ATUAL.md`.

## Oficina com níveis (T-600)

- Interruptores em `data/economy/flags.tres`: `progressao_desempenho` (aba OFICINA, níveis na corrida/online),
  `progressao_travas_campanha` (N3/N4/N5 pedem f03/f06/f10), `progressao_sala_igual` (sala "igual" = N3). Desligados =
  jogo de antes (MECÂNICA). No jogo: Opções > Avançado (build de teste); linha de comando `-- --eco=progressao_desempenho,...`.
- Código: dados `data/performance/` (`PerfLevelDef`, `tuning.tres` = `PerfTuning`), regras `PerfRules` (interruptor, edição,
  preço), `PerfCatalog` (níveis), `PerfProfile` (níveis no perfil, por caminhão, migração versionada), `PerfOps` (compra/trava,
  a MESMA regra no cliente e no servidor: ação `perf_up <categoria>`), `PerfApply` (UM ponto aplica na `TruckSim`, chamado pelo
  `TruckConfig.apply` com a chave `perf` do descritor), `RivalPerf` (chefe/rival acompanha), `RoomPerf` (sala livre/igual).
- UI: `ui/garage_perf.gd` (lista + ficha), `perf_bar.gd`, `perf_segments.gd`; `GarageCategories.tabs()` troca MECÂNICA por
  OFICINA e põe escape/som/buzina na DECORAÇÃO. Textos `perf.*` e falas `mechanic.tab_perf_*`/`perf_*` no i18n.
- `PerfStats.measure(desc, with_lane, with_brake)` roda o `TruckSim` de verdade; as corridas ficam em cache SEPARADO por parte
  (aceleração = motor/turbo; frenagem = + freios; troca de faixa = tudo menos chassi). Na garagem: 1ª abertura ~130 ms e
  tocar em Motor ~85 ms no PC (`tools_dev/measure_garage_perf_t600.gd`); Pneus/Suspensão/Chassi ~14 ms. Teste que prova
  que o cache dividido dá o mesmo número: `test_shared_runs_are_exactly_the_own_runs`. Escala das barras: `bar_ref` no tuning.
- Testes: `-- --only=_t600` (34). Regressão com os interruptores ligados sem mexer no flags.tres:
  `-- --eco-base=progressao_desempenho,progressao_travas_campanha,progressao_sala_igual` (runner) ou
  `ECO_BASE=... bash tools/run_tests_parts.sh SAIDA.txt`. Rede: `PERF=1 bash tools/net_test.sh` (linha `T600_REDE: OK`).
- Capturas: `bash tools/capture_t600.sh PASTA {1|1.3|1.35} 1200x540 [lock ready demo engine exhaust oyassan]`; flags de
  depuração da garagem (só com `--demo`): `--perf-flags`, `--perf=tires:2,engine:3`, `--perf-won=f03,f06`, `--perf-money=N`,
  `--sel=<categoria>`, `--mech-say=perf_<categoria>` (fala aparece 3,2 s depois, para sair no print dos 6 s).
- Tabela final: `godot --headless --path game -s res://tools_dev/perf_table_t600.gd -- --out=ABS.md` (em `docs/BALANCEAMENTO.md`).
- Armadilha: teste que confere "a categoria X não mexe em Y" precisa de `PerfStats.split = false` (senão lê a corrida
  compartilhada do cache e passa sem medir).

## Medição da corrida (T-601)

- Medidor de intensidade (headless, sementes fixas, não muda nada do jogo):
  `godot --headless --path game -s res://tools_dev/race_intensity_t601.gd -- --who=chefes|rivais --styles=forte --seeds=3 [--flag=on] [--rival=proto --proto=v2 --proto-risk=0.08] [--rival-light] --out=ABS_DIR`
  - `--who=chefes` (12 fases contra o chefe) ou `rivais` (3 rotas de frete); `--flag=off` é o jogo de hoje (padrão), `on` liga a Oficina.
  - `--rival=proto` usa o protótipo da proposta (`tools_dev/rival_proto_t601.gd`); `--proto=v1|v2`; `--rival-light` = peças decorativas com o peso do jogador.
  - Saída em `ABS_DIR`: `intensidade_<tag>.csv`, `distancia_<tag>.csv` e `vozes_<tag>.csv`. Use caminho absoluto.
- Custo da simulação com 12 adversários (13 caminhões, por tick de 1/30 s): `godot --headless --path game -s res://tools_dev/sim12_cost_t601.gd -- [--routes=...] [--secs=120] [--bots=12] [--out=ABS.csv]`.
- Armadilhas:
  1. `game/scenes/dev/` entra no APK; só `tools_dev/*` fica de fora (filtro de exportação). Não ponha ferramenta de medição em `scenes/dev/`.
  2. O bot "jogador" é pior que um humano. Use o estilo `forte` para medir e compare regras entre si (mesmo bot, regra antiga × nova), não contra um humano imaginado.
  3. Não meça tempo de quadro com outro agente rodando Godot ao mesmo tempo (`tasklist | grep -i godot` antes).

## Corrida intensa e chefes com personalidade (T-604)

- Interruptores (desligados = corrida de antes, bit a bit): `ritmo_disputa` (cérebro de disputa nos rivais),
  `rivais_adaptativos` (modelo do jogador), `chefes_personalidade` (chefe com o caminhão da tela + perfil),
  `dificuldade_ajustavel` (tabela de dificuldade para todos). Opções > Avançado ou `-- --eco=ritmo_disputa,...`.
  Quem monta a corrida lê os interruptores (`RaceAISetup`); a simulação nunca lê.
- Código: dados `data/ai/` (gerados por `python -I tools/gen_ai_data_t604.py`: NÃO edite os .tres à mão, edite o gerador),
  `RivalBehavior`, `DisputeRules` (estados + tabela de dificuldade), `AdaptationRules`, `BossProfile`; simulação
  `DisputeState` <- `DisputeMoves` <- `DisputeBrain` (um por bot, `BotDriver.brain`), `PlayerModel` (janela de 30/40 s),
  `DisputeContext` (um por corrida). Montagem: `RaceAISetup.context/attach/boss_truck` em `race_scene_3d._spawn_field`
  e `room.gd` (servidor: só bots ganham cérebro; o modelo só observa humanos; protocolo igual, 39).
- `RaceAISetup.boss_truck`: corpo do modelo (`TruckConfig.apply(descriptor)`), peças escaladas para pesar o que as do
  jogador pesam, motor do jogador + `DisputeRules.boss_power_diff` + `BossProfile.power_add` (Oficina desligada) ou nível
  do `RivalPerf` (ligada), depois os multiplicadores fixos do perfil.
- Medir: `race_intensity_t601.gd -- --who=chefes --styles=forte --seeds=4 --eco=p32 --out=ABS` (p32 = os 4 interruptores);
  resumo `python -I docs/corrida/resumo_t604.py ARQ.csv [--por=fase|estilo|chefe]`; caminhões
  `boss_trucks_t601.gd -- --p32`; custo `sim12_cost_t601.gd -- --kinds=hoje,p32`.
- Testes: `-- --only=_t604`. Regressão ligada: `ECO_BASE=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel bash tools/run_tests_parts.sh SAIDA.txt`.
- Armadilhas:
  1. O cérebro tem RNG próprio (`hash("dispute:<seed>")`): nunca use o RNG do `BotDriver`, senão a corrida com o
     interruptor desligado deixa de ser igual à de antes.
  2. Defender = "um movimento por aproximação" (`defend_moves`); sem isso o bot-jogador nunca passa e a medição mente.
  3. Classe nova com `class_name` só aparece depois de `godot --headless --path game --import`.
  4. Python no Windows: `print` com "≤" quebra no cp1252; os scripts de resumo fazem `sys.stdout.reconfigure(encoding="utf-8")`.
  5. `BossSetup.engine(t, desc, bonus)` só soma bônus POSITIVO (`maxf(bonus, 0)`): motor menor que o do jogador tem de ser
     aplicado depois (`t.engine.max_torque *= 1 + bonus`), como faz o `boss_truck`. Confira na coluna `motor` do
     `boss_trucks_t601.gd -- --p32` (antes todos os negativos davam 1400, igual ao jogador).
  6. Nada de clima em `scripts/sim/`: o `test_campaign_t380` proíbe rain/weather/chuva/raio nos arquivos da simulação.
     Efeito de chuva = atributo do caminhão montado fora (`boss_truck(..., rain)`).
  7. O bot forte vence na CURVA (~10% acima da segura); motor e velocidade final quase não mudam o resultado (o limitador
     quase nunca é atingido: máx. ~108 km/h nas fases). Para mexer na dificuldade de um chefe, aderência e risco
     pesam mais que motor. Com 6 sementes, cada vitória = 17 pontos: confirme com os 7 estilos (`--seeds=3`, 252 corridas).
  8. Comparar antes × depois: `python -I docs/corrida/antes_depois_t604.py ANTES.csv DEPOIS.csv --por=fase|estilo|chefe|rota`.
### Etapa 2 (T-606): rivais leves e vozes da disputa

- Rival comum com peças pesando como as do jogador: `RaceAISetup.match_parts_weight(t, player)` (com `light_rivals()` =
  `ritmo_disputa`), chamado em `race_scene_3d._spawn_field` e no `race_intensity_t601.gd`. Servidor não usa.
- Vozes: o cérebro emite eventos `{"type":"ai","what":...}` (`DisputeState._emit`, fila de no máximo 64);
  `DisputeVoice.collect(sim, drivers, evs, out)` (chamado no `VoiceDirector` depois de `VoiceTriggers.from_state`) os
  drena e vira pedidos com os gatilhos de `VoiceRules.DISPUTE_TRIGGERS`; `shove_given` sai dos eventos de contato lateral.
  `chase_start`/`recovered_contact`/`risk_taken` nascem em `DisputeBrain._voice_marks` (limiares em `DisputeRules`,
  seção "T-606"). Teste: `-- --only=t606` (inclui "a voz nunca muda a corrida").
- Falas próprias dos chefes: fonte `tools/falas_chefes_t606.py` (somada em `falas_chefes_t394.py`; gatilhos por voz em
  `triggers_of`); depois `python -I tools/gen_vozes_chefes_t394.py` (falas.tres + CSV), áudio
  `python -I tools/gen_falas_chefes_t422.py --voz chefe_0N --only id1,id2 --takes 3 --cap N --clone` (`--check` = saldo),
  `python -I tools/importar_vozes_personagem.py --aplicar` (Blender `D:/Blender/blender.exe`, durações no voz.tres) e
  `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd` (AUDIO_VOZES, CSV, REVISAO_JAPONES).
  Vozes do banco: gatilhos em `tools/gen_voice_data_t276.py` (`TRIGGERS`, `CHANCES`) -> `lines/line_XX.tres` e
  `voice_rules.tres` (o gerador grava também `duel_range_m = 700.0`).
- Armadilhas:
  1. Arquivo com CRLF (a maioria): editar com Python em modo texto troca tudo para LF e o diff vira o arquivo inteiro.
     Leia/escreva em binário ou use o Edit; confira `git diff --stat`.
  2. O `test_old_names_t380` procura os nomes antigos (o do dragão com R maiúsculo, o nome da chefe 2 sem sobrenome...) em TODO o
     repositório, inclusive no romaji das falas e nesta skill: o dragão do Daigo se escreve 龍 / "ryū" minúsculo no meio
     da frase; a chefe 2 é sempre "Reika Nakamura" por extenso.
  3. Cada voz do banco precisa de uma fala NÃO forte para cada gatilho novo (senão, com "Falas fortes" desligado, o
     `test_corrida_vozes_t606` falha).
  4. Uma corrida de teste de 90 s quase não gera fala de disputa com as regras reais (8 s por rival, uma por vez): o teste
     duplica as regras com cooldown 1 e chance 1,0.
  5. Fala nova de chefe sem áudio deixa `test_voices_t461`/`boss_voices_t483` vermelhos até importar o áudio
     (`VoiceReady.complete` exige duração de toda fala da corrida).


### Etapa 2 (T-606), resto: telas, editor, vitrine, efeitos, ultrapassagens

- Interruptores novos: `corrida_cinematica` e `corrida_intensa` (`EconomyFlags.NAMES`, `flags.tres`, Opções > Avançado
  com `options.eco.<nome>`). Todos os 6 da corrida juntos: `--eco-base=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel,corrida_cinematica,corrida_intensa`.
- Telas: `DuelStyleCard` (quadro ESTILO DO CHEFE na abertura; `DuelCards.style_of`), `DiaryBosses` (`--diary-demo=bosses`),
  `RivalDifficulty` (perfil `rival_difficulty` 0..3, Chefão = 3 só com a Campanha zerada; grava também o
  `Settings.boss_difficulty` antigo) + `RivalDifficultyRow` (Opções, Corrida Rápida, briefing).
- Editor: `RivalDef.behavior_tweaks` (só o que difere do perfil base) -> `RivalBehavior.with_tweaks`; `RaceAISetup.boss_behavior(prof, nivel, rv)`.
  `RivalBehaviorView` (seção COMPORTAMENTO) e `RivalBehaviorTest.run(rv, fase, 60)` (corrida pura, semente 7001, piloto =
  `BotDriver` HARD). Print: `-- --creator --editor-select=boss_kanto_02 --editor-view=behavior --shot=ARQ`.
- Vitrine: `RaceScene3D._race_frame(delta, dt)` = um quadro da corrida offline (o modo cinema chama várias vezes por
  quadro real para avançar a corrida REAL: chaves `ff_s`, `scan`, `find`, `out` do roteiro; `RaceCinema.on_events` +
  `scripts/cinema/showcase_moments.gd`). Orquestrador `tools_dev/showcase_t606.gd` (processo filho por semente, para em 150 s).
- Efeitos: `RaceCinematic` (road3d, anexado em `_setup_dopamine` só com o interruptor; `fov_offset`, `on_event`, `update`,
  `add_photo`); `DieselMix.doppler_max` (0,06 -> 0,10 enquanto anexado, volta no `_exit_tree`); `RaceAudio.extra_wind_db`
  / `slip_wind_db`; som "lento" = `AudioServer.playback_speed_scale` (volta a 1,0 sozinho). `ReduceEffects.apply(settings, on)`
  = "Reduzir efeitos" (`Settings.fx_reduce_all`).
- Ultrapassagens: `PassKinds` (sim; `RaceSim.pass_kinds`, null = desligado) põe `kind`/`clear_m` no evento `overtake`;
  `StyleCombo` lê `kind` (tight +2, forced −2); `RaceIntense` (banner, FOV +2 no vácuo) + `IntenseHud` (arco de pressão no
  canto do retrovisor, vento ao lado do velocímetro; `--intense-demo` acende tudo para print). Online a sala não classifica.
- Testes: `-- --only=t606` (33), `cinematica_t606` (bit a bit com e sem efeitos), `intensa_t606`.
- Armadilhas:
  6. Corrida do `race3d.tscn` em teste NÃO é determinística entre instâncias: os eventos de pista saem de `randi()`
     (`RaceDemo.track_events`). Para comparar duas corridas, `seed(N)` antes de instanciar a cena.
  7. `gs.new_profile()` recarrega os interruptores: chame `EconomyFlags.use_for_tests` DEPOIS dele.
  8. Objeto liberado vira `null` na comparação: leia `race.get("_x") != null` ANTES do `race.free()`.
  9. `RaceSim.add_truck(z, x)` (z primeiro). Faixa vizinha no centro = 1,08 m de folga (`StyleCombo.X_TO_M` 7,2;
     `TruckSim.WIDTH_X` 0,35): "limpa" (> 1,5 m) só pulando faixa ou fora do centro.
  10. O modo cinema sem `route` usa a pista de TESTE (2,9 km): todo roteiro de corrida precisa de `route` (e `--route=` no processo).
  11. Mexer num `class_name` novo com um processo do Godot rodando em segundo plano: o filho pode abrir antes do `--import`
      e travar no erro de script (parece "corrida travada").

### Replay de 8 s na tela de resultado (T-611)

- Interruptor: `corrida_cinematica` (o mesmo dos efeitos). Desligado = `RaceReplay.attach` devolve null e a cena é a de antes.
- Código (`scripts/road3d/`): `RaceReplay` (fachada: grava, nota os eventos, toca, câmera, etiqueta REPLAY),
  `RaceReplayRecorder` (anel de 8 s a 30 Hz; clipe = 6 s antes e 2 s depois do melhor momento; `finish()` corta o pendente
  ou cai nos últimos 8 s), `RaceReplayClip` (quadros + busca/mistura; carro que renasceu > 30 m não é arrastado),
  `RaceReplayMoment` (notas dos eventos; empate = o mais recente). `Traffic3D.nodes()` / `pose_car(i, xf, dist)`.
- Ganchos na `race_scene_3d` (todos `if _replay != null`): attach em `_setup_dopamine`; `_update_visuals` chama
  `_replay.drive(dt)` (tocando, ele põe caminhões e carros e a cena pula `_update_truck_nodes` + `_traffic3d.refresh()`),
  senão `record(dt, correndo)`; `on_event` em `_handle_events`; câmera em `_update_camera_base` antes do corte do resultado;
  túnel segue `_replay.player_z()`; `play(layer)` no fim de `_open_result`.
- Grava o que foi DESENHADO (transform dos nós), não a sim: interpolado, com tranco e balanço já aplicados.
- Print/depuração: `godot --path game res://scenes/race/race3d.tscn -- --window=1920x1080 --route=kanto_3_mountain
  --demo=close --start=3900 --start-speed=22 --eco=corrida_cinematica,corrida_intensa --replay-shot=ABS.png
  [--replay-shot-at=S] --replay-shot-quit` (o rival começa ao lado: sai "passed_tight"). Console: `REPLAY_T611 gravacao: ...`
  (média/pico em µs por quadro gravado, tamanho do anel e do clipe) e `REPLAY_T611 momento=...`.
- Custo medido (PC, janela 1920x1080, sem outro Godot aberto): ~22 µs por quadro gravado (1 a cada 2 quadros a 60 FPS),
  pico ~0,14–0,23 ms no corte do clipe (fatias nativas do `PackedFloat32Array`, nada de laço por float); anel 129 KB.
- Testes: `-- --only=replay_t611` (8; inclui a mesma corrida de 20 s bit a bit com e sem o replay e com ele tocando).
- Armadilhas:
  1. `--start=` além do fim da corrida termina na hora e gera um "photo" falso (todos cruzam juntos): use um z antes da chegada.
  2. A câmera do resultado deixa o caminhão sob o painel quando são dois caminhões lado a lado: o enquadramento usa
     `unproject_position` e vira a câmera até o ponto mais à direita ficar em 42% da tela (`FIT_X`).
  3. O "Parse Error" em `race_scene_3d.gd` / `rain_drops.gdshader` / `race3d.tscn:6` ao fechar um print do menu é o mesmo
     problema antigo da leitura em segundo plano cortada pela saída (aparece depois do `CAPTURA:`; com `--shot-delay=6`
     não aparece). Não é erro do jogo.

### Etapa 3 (T-621): trânsito fixo, dificuldade e interruptores ligados

- **Trânsito fixo da rota** (`RouteDef.traffic_groups`, só com `ritmo_disputa`): `TrafficGroups` (`scripts/sim/`) põe carros
  "estacionados" (z = −100000) no FIM de `TrafficSim.cars`; cada grupo entra na pista quando o caminhão da FRENTE chega a
  `appear_m` (320 m) do seu z, cada carro na sua faixa e velocidade, nunca troca de faixa, não cede à buzina, não renasce
  (estaciona de vez quando todos passaram). Sem RNG: a sequência do trânsito comum não muda. Liga em `RaceAISetup.fixed_traffic(route)` →
  `sim.set_traffic_groups(list)` (cena, sala do servidor, ferramenta de medição, teste de rival). Online: `traffic_groups`
  no setup (protocolo 40), o cliente monta a mesma lista (o snapshot casa os carros por índice). Trecho mais longo
  (`RouteStretch`): os grupos repetem a cada comprimento da rota (`TrafficGroups.for_stretch`). Visual: `Traffic3D` esconde
  os estacionados; `RaceCinema._spawn_crash` ignora carro de grupo.
- **Dificuldade (só decisões, `DisputeRules`):** `fight_ease`, `aggr_mult`, `defense_mult`, `defend_cap`, `lead_duel_slow`
  (1 = como antes) e `cruise_pace` agora LIGADO (`DisputeState.cruise_cap`: pedal fora da briga, fração de 140 km/h; quase
  não muda nada porque as curvas mandam). Fácil é a única linha dos botões novos que muda.
- **Pedágio:** o chefe com IA de disputa aperta o jogador UMA faixa por vez e nunca para uma faixa fechada (`BotDriver._duel`,
  só com `brain`): antes o chefe do Difícil atravessava a ilha do pedágio na largada (Difícil ficava mais FÁCIL que o Normal).
- **Online classifica as ultrapassagens:** a `Room` liga `sim.pass_kinds` com `corrida_intensa` do servidor; ultrapassagem
  forçada marca o dano (carga) para o snapshot.
- Ferramenta: `race_intensity_t601.gd -- --groups=PAT@INICIO+CADA|none`, `--rule=CAMPO[:IDX]=V`, `--prof=RIVAL:CAMPO[:IDX]=V`,
  `--beh=RIVAL_nN:CAMPO=V` (só na memória; tag `_g…`/`_x`; use uma pasta `--out` por experimento). Resumo:
  `python -I docs/corrida/resumo_t621.py A.csv B.csv --por=fase|chefe|estilo|nivel|rota`.
- Testes: `-- --only=_t621` (transito_fixo, dificuldade).
- Armadilhas:
  1. Grupo que "parede" as 3 faixas devagar não aproxima ninguém: atrasa os dois igual (o bot-jogador perde mais que o chefe).
  2. `race_sim.gd`, `bot_driver.gd`, `dispute_*.gd`, `traffic_3d.gd` são CRLF: edite lendo em binário e regrave CRLF.
  4. `--prof`/`--beh`/`--rule` só valem porque a ferramenta guarda o recurso alterado (`_poked`): recurso sem referência é
     liberado e o próximo `load()` relê do disco (a alteração some sem aviso). Confira que o resultado MUDA.
  3. Mudou `game/data/ai/` → regenere com `python -I tools/gen_ai_data_t604.py` (não edite os .tres à mão) e só depois
     de nenhum Godot estar rodando uma medição (o processo lê os .tres ao começar).
