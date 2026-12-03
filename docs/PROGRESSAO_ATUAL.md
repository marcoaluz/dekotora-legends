# Progressão de desempenho: o que existe HOJE no código (T-593, PROMPT 31, Parte 1)

Data: 2026-12-03. Levantamento feito lendo o código e medindo na simulação real (Godot 4.7.2 headless). **Nada do
jogo foi mudado.** A proposta está em `docs/PROGRESSAO.md`.

Medições: `game/tools_dev/measure_progression_t593.gd` (resultado em `docs/progressao/fisica_niveis.csv`, linhas
`hoje:*`). Caminhão de teste: baú padrão (8 t vazio + 4 t de carga) com os para-choques de fábrica, 12.220 kg.

## Resumo em 8 linhas

1. **Motor, turbo e escape funcionam de verdade** na simulação (torque → aceleração e retomada).
2. **Freio-motor (`jake_brake`) funciona**, mas o efeito é pequeno (só com o pé fora do acelerador, acima de 1.500 rpm).
3. **Pneus esportivos (`tires_sport`) NÃO fazem nada na pista.** O jogo cobra 30.000 ¥, guarda `sport_tires: true` no
   perfil, mas esse campo não entra no descritor do caminhão nem na simulação. O "desgaste +10%" também não existe.
4. **A roda (calota) é só visual** (e Destaque/peso como qualquer peça). Não mexe em aderência.
5. **"Aderência" no código** = um número calculado só pelo PESO (`grip = (12.000 / massa)^0,3`). Ela decide a velocidade
   segura de cada curva, a força da troca de faixa e o aviso de curva. Nada que se compra muda esse número, só o peso.
6. **Velocidade final é igual para todos: 140 km/h** (limitador fixo). Motor e turbo só fazem chegar lá mais rápido e
   segurar a velocidade na subida.
7. **O chefe da Campanha COPIA o motor/turbo/escape do jogador** e ganha +4% / +10% / +16% de torque (Fácil / Normal /
   Difícil). Ou seja: hoje comprar motor não dá vantagem nenhuma contra chefe.
8. **Online:** o servidor monta o caminhão pelo PERFIL guardado nele (o cliente não escolhe motor), mas o servidor ainda
   ADOTA o perfil inteiro do cliente quando o cliente chega com `rev` maior (jogou offline): dá para trapacear editando o save.

## 1. Tudo que hoje muda o desempenho

| Item | Valor | Preço (hoje / com `curva_preco` ×4) | Onde entra na simulação |
| --- | --- | --- | --- |
| `eng_i6_std` (de fábrica) | 1.400 N·m, corte 2.400 rpm, +0 kg | grátis | `data/truck_config.gd:48` → `sim/engine_model.gd:47-57` |
| `eng_i6_tuned` | 1.750 N·m (+25%), corte 2.600, **+80 kg** | 60.000 / 240.000 ¥ | idem; peso em `truck_config.gd:55` |
| `eng_v8` | 2.200 N·m (+57%), corte 2.500, **+300 kg** | 150.000 / 600.000 ¥ | idem |
| `turbo_none` | — | grátis | `engine_model.gd:98-113` |
| `turbo_single` | +18% de torque em alta, atraso 0,8 s, a partir de 1.500 rpm | 40.000 / 160.000 ¥ | idem |
| `turbo_twin` | +30%, atraso 1,1 s, a partir de 1.300 rpm | 85.000 / 340.000 ¥ | idem |
| `exh_straight` / `exh_stack` / `exh_chrome_cut` | +3% / +2% / +2,5% de torque; Destaque 10 / 16 / 12; som próprio | 18.000 / 28.000 / 22.000 ¥ (×4) | `engine_model.gd:113` (`exhaust_bonus`) |
| `jake_brake` (freio-motor) | +35% no freio-motor | 25.000 / 100.000 ¥ | `engine_model.gd:116-118` |
| `tires_sport` | arquivo diz "aderência +12%, desgaste +10%" | 30.000 / 120.000 ¥ | **em lugar nenhum** (só `game_state.gd:1139/1177` liga e desliga o campo) |
| Peso das peças de decoração | 0 a 130 kg cada | — | massa real (`truck_sim.gd:109-111`) e inércia ×1,5 (`truck_sim.gd:116-120`, `truck_feel.tres sim_parts_inertia`) |
| Carga do frete | 4 t padrão; acima disso pesa ×1,25 na inércia | — | `truck_sim.gd:116-120` (`sim_cargo_inertia`) |
| Carga "pesada" (contrato) | tração −10% | — | `truck_sim.gd:291-292` |
| Modelo (`BodyDef`) | massa vazia, comprimento, agilidade, torque (Canter tem motor menor) | — | `truck_config.gd:49-53` |
| Dano no motor / direção | potência × (0,5 + 0,5 × saúde); direção puxa para um lado | reparo | `truck_sim.gd:161-163` |
| `TruckFeel` (campos `sim_*`) | limite de tração 29.000 N, troca de marcha 0,45 s, inércia da carga/peças, resposta da faixa | — | `engine_model.gd:115`, `truck_sim.gd:116-126, 312-318` |

### 1.1 O que cada item faz de verdade (medido, caminhão de 12,2 t)

| Item (como o jogo usa hoje) | 0–100 km/h | 60–120 km/h | 0–100 baú cheio | Subida 6% baú cheio | 100–0 (frenagem) |
| --- | --- | --- | --- | --- | --- |
| de fábrica | 23,7 s | 23,5 s | 45,0 s | 96 km/h | 75,8 m |
| `eng_i6_tuned` | 19,3 s (−19%) | 18,0 s (−24%) | 36,0 s | 113 km/h | 75,0 m |
| `eng_v8` | 17,8 s (−25%) | 14,3 s (−39%) | 31,9 s | 127 km/h | 78,6 m (mais pesado) |
| `turbo_single` | 21,4 s (−10%) | 20,2 s (−14%) | 40,1 s | 105 km/h | 75,7 m |
| `turbo_twin` | 20,2 s (−15%) | 18,2 s (−22%) | 37,4 s | 112 km/h | 75,7 m |
| `exh_straight` | 23,1 s (−3%) | 22,7 s | 43,7 s | 98 km/h | 75,7 m |
| `jake_brake` | igual | igual | igual | igual | 75,5 m (−0,4%) |
| `tires_sport` | **igual em tudo** (não está ligado) | | | | |

Achado: nas marchas 1 e 2 a força é cortada pelo limite de tração (29.000 N, `engine_model.gd:115`). Por isso +57% de
torque (V8) vira "só" −25% no 0–100; o ganho maior aparece na retomada e na subida.

## 2. A física hoje

| Assunto | Como funciona | Onde |
| --- | --- | --- |
| **Aderência** | `grip() = (12.000 / massa)^0,3`. Só o peso muda. Caminhão de 12 t = 1,0; com +1.240 kg de decoração = 0,97 (−3%). | `sim/truck_sim.gd:243-244` |
| **Curva** | velocidade segura = √(0,5 × grip ÷ (curva × 7,9e-4)): curva 1,0 = 90 km/h. Acima dela o pneu "raspa" (perde velocidade, canta, desliza até 0,5 m); acima de +30% **perde a faixa** (é empurrado para fora até a velocidade cair). Aviso no HUD ~2 s antes. | `sim/curve_grip.gd:13-70`, `truck_sim.gd:283-286, 315-320` |
| **Troca de faixa** | seta + 2º toque; a força lateral = autoridade (velocidade e **grip**) × fator de massa (`(12.000 / inércia)^0,4`). Vazio 1,27 s, baú cheio + decoração 1,93 s (a 80 km/h). | `truck_sim.gd:125-126, 311-320`, `truck_feel.tres` |
| **"Derrapagem"** | não existe derrapagem livre: é o "raspar" e o "perder a faixa" da curva acima. Batida lateral empurra para a faixa vizinha (`Collision._shove`) e solta fumaça. | `curve_grip.gd`, `sim/collision.gd:149-175` |
| **Aceleração** | torque × curva de torque × (1 + escape) × (1 + turbo × pressão) × dano × modelo, 6 marchas automáticas, limite de tração; ÷ inércia (carga e peças pesam mais). | `sim/engine_model.gd:82-119`, `truck_sim.gd:288-298` |
| **Velocidade final** | **140 km/h para todos** (`MAX_SPEED = 38,9 m/s`); vácuo dá +2 m/s. O caminhão chega a ~136 km/h em 4 km e encosta devagar no limite. | `engine_model.gd:7, 110` |
| **Frenagem** | força fixa 60.000 N para todos (`BRAKE_FORCE`) + freio-motor; não há item que mude o freio de serviço. | `truck_sim.gd:9, 296` |
| **Balanço do baú** | **só visual** (rolagem, cabeceio, `TruckMotion` lendo `truck_feel.tres roll_*/pitch_*`). Não muda a simulação. Não existe suspensão no jogo. | `game/scripts/truck/truck_motion.gd` |
| **Dano** | dano = 4 × Δv × massa do outro ÷ 1000; as peças da zona absorvem de fora para dentro; a sobra vai para motor/direção/carga. Encosto lateral entre caminhões vale 8% (T-436). Carro do trânsito de lado (1,2 t a 6 m/s) = 28,8 de dano: a saia (80 de durabilidade) quebra na 3ª batida. Não existe "chassi" nem proteção que se compre. | `sim/damage_model.gd:21-52`, `sim/collision.gd:275-277` |
| **Chuva** | **só visual e som** (gotas, raios, asfalto molhado). Nenhum arquivo de `sim/` lê clima ou chuva. As fases 3, 8 e 10 têm chuva (`data/stages/f03.tres climate = "day_rain"` etc.). | `data/race_climate.gd`, `data/stages/*.tres` |

O que **não existe** (e o PROMPT 31 cita): pneu com efeito real, desgaste de pneu, suspensão, chassi/proteção, freio
melhor, velocidade final diferente por caminhão, motor "em níveis" (são 3 motores soltos), estrelas 1★–5★ nas peças.

## 3. Como rivais e chefes recebem desempenho

| Quem | Desempenho hoje | Onde |
| --- | --- | --- |
| **Chefe da Campanha (offline)** | caminhão do nível do rival (peças, modelo; motor do nível se `custom_mech`) e depois **o motor/turbo/escape/freio-motor do JOGADOR** + `power_bonus` 4% / 10% / 16% (dificuldade dos chefes em Opções > Jogo). Pneus e peso não são copiados. IA de chefe: `speed_fraction` 0,95/0,99/1,0, emparelha, fecha a faixa, corta na frente, usa Passing. | `road3d/race_scene_3d.gd:862-892`, `road3d/boss_setup.gd:10-23`, `data/campaign/boss_tuning.tres` |
| **Nível 1 e 2 do chefe** | é o **caminhão** (decoração, modelo, cabine) de cada encontro: f01–f05 nível 1, revanches f06–f10 nível 2, f11/f12 nível único (`StageDef.rival_level`). Não é nível de desempenho. | `data/stages/f*.tres`, `data/rival_appearance.gd:59-66`, `data/rival_truck.gd:21-34` |
| **Rival de frete / bots** | motor de fábrica, peças sorteadas pela semente (pesam); dificuldade do bot (`BotDriver`: 72/86/97% da velocidade máxima, margem de curva 0,85/0,92/1,0, reação). | `data/truck_config.gd:93-172`, `sim/bot_driver.gd:13-24` |
| **Bots do online** | iguais aos de frete, montados pelo servidor pela semente. | `net/room.gd:208-231` |

## 4. Multiplayer

| Pergunta | Resposta | Onde |
| --- | --- | --- |
| O cliente manda motor/turbo/upgrade? | Manda o descritor, mas o servidor **ignora** e usa `gs.truck_descriptor()` do perfil guardado no servidor; do cliente só aceita tinta, cabine, buzina, voz e avatar. | `net/server_main.gd:145-165` |
| O descritor leva os pneus? | **Não** (só `jake`). Por isso `tires_sport` também não valeria online. | `autoload/game_state.gd:1240-1253` |
| O servidor confere compras? | As compras de mecânica passam pelo `apply_action` do perfil do servidor (preço e saldo). | `autoload/game_state.gd:1155-1182` (`_act("buy_mech")`) |
| Brecha | ao conectar, se o perfil do cliente tem `rev` maior, o servidor **adota o perfil do cliente inteiro** (só a carteira de gemas e as vagas ficam as do servidor). Um save editado com `eng_v8` passa. Já registrado em `CONTA_LOJA.md` (E2) e `ECONOMIA.md` seção 6. | `net/profile_store.gd:54-63` |
| Simulação igual no cliente e no servidor | sim: `TruckConfig.apply` nos dois; os campos `sim_*` do `TruckFeel` exigem subir o protocolo (hoje 38). | `net/room.gd:203`, `net/client_sync.gd:50`, `net/protocol.gd:5` |

## 5. Economia e garagem hoje

- Mecânica fica na aba **MECÂNICA** da garagem: Motor, Turbo, Escape, Extras (freio-motor, pneus esportivos), Som e
  Buzina (`ui/garage_categories.gd:9-24`). Comprar = pagar e guardar em `owned_mech`; instalar = escolher qual usa.
- Preço com a economia nova (`curva_preco`, desligada): ×4 (`economy/eco_game.gd:33-34`). A soma de toda a mecânica de
  hoje com ×4 = 1.832.000 ¥ (~42 vitórias do casual).
- **Demo** (`data/edition/demo.tres`): fases f01–f04 e `freeze_economy = true` (economia de HOJE, interruptores
  desligados). A próxima demo pede fases 1 a 5: falta pôr `f05` em `stages`.
- O simulador de economia dá +3% de chance de vitória por nível de motor/turbo (`docs/economia/parametros.json`,
  `por_nivel_mecanica`), um número estimado, não medido.

## 6. Achado da medição com bots (vale para a Parte 2)

Na pista de verdade (trânsito, eventos, duelo), o tempo do bot muda **pouco** com o desempenho: o que mais pesa é ficar
preso no trânsito e o chefe fechando a faixa. Um bot "jogador" com tudo de fábrica perde do chefe de fábrica na fase 1
(o bot não briga de volta com o chefe; um humano costuma ir melhor). Detalhes e números em `docs/PROGRESSAO.md`, seção 6.
