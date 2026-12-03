# Corrida de hoje: levantamento e causa da "corrida morta" (T-601, PROMPT 32 Parte 1)

Data: 2026-12-03. Commit medido: `2a8c4c91` (versão do jogo 0.1.0). **Nada do jogo foi alterado** nesta tarefa: só
documentos e ferramentas em `game/tools_dev/`. Proposta para aprovar: `docs/CORRIDA_E_CHEFES.md`.

## 0. Resumo para o Marco (a causa em 6 linhas)

1. **O rival é mais lento que o caminhão dele por regra.** A IA tem um teto de pedal (`SPEED_FRACTION` = 72 / 86 / 97% da
   velocidade máxima; chefe 95 / 99 / 100%) e um teto de curva (85 / 92 / 100% da velocidade segura). Você pisa 100% e ainda
   passa da velocidade segura da curva (até +30%, raspando o pneu). Em toda reta e toda curva você ganha alguns metros.
2. **Não existe "perseguir".** A velocidade que o rival quer **nunca sobe** quando você está na frente: é a regra "sem
   borracha" (BALANCEAMENTO.md, linha 158). O duelo só existe quando vocês estão a menos de **16 m**; com o duelo ele só
   consegue **frear** para ficar ao seu lado, nunca acelerar mais.
3. **Ele não procura o vácuo, não defende e não ataca de volta.** Depois que você passa e abre uns 20 m, o rival comum não
   tem mais nenhuma ação contra você (o chefe só "fecha a porta" quando ELE está na frente).
4. **O "boost" do chefe não faz nada na velocidade.** O chefe aperta o Passing para "te alcançar", mas o Passing só faz bots
   abrirem caminho e assusta humanos; não dá força.
5. **O trânsito afasta ainda mais.** O bot espera 0,8 a 1,6 s atrás de um carro lento antes de desviar; você desvia na hora.
6. **O caminhão do chefe é igual para todos.** Em 5 dos 7 chefes o caminhão (Canter, graneleira, baú longo...) é só a
   aparência: na simulação todos são o caminhão padrão de 12 m e 8 t com o motor copiado do seu +10%.

Resultado medido (seção 9): **quem fica na frente vai embora**. O rival ultrapassado volta ao contato em poucas corridas e
há longos trechos sem nenhum evento. Isso vale nos dois sentidos: quando o chefe (mais torque) passa o bot de teste, o bot
também nunca volta.

## 1. Como medir (reproduzível)

| O quê | Comando (raiz do projeto, Git Bash; `G=D:/DEV/Godot/Godot_v4.7.2-stable_win64_console.exe`) |
| --- | --- |
| Intensidade, 12 fases × 7 estilos × 3 sementes | `"$G" --headless --path game -s res://tools_dev/race_intensity_t601.gd -- --who=chefes --seeds=3 --commit=HASH --out=ABS/docs/corrida` |
| Rivais comuns (3 rotas) | `... -- --who=rivais --seeds=3 --out=...` |
| Com a Oficina ligada (flag `progressao_desempenho`) | `... -- --flag=on ...` |
| Referência humana forte / IA protótipo | `... -- --styles=forte` / `... -- --rival=proto` |
| Caminhões dos chefes como a corrida monta | `"$G" --headless --path game -s res://tools_dev/boss_trucks_t601.gd -- [--native] [--flag=on --level=3] --out=ABS.csv` |
| Custo da simulação com 12 adversários | `"$G" --headless --path game -s res://tools_dev/sim12_cost_t601.gd -- --out=ABS.csv` |
| Quadro com 12 adversários (janela) | `"$G" --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/measure_frame12_t601.gd -- --route=kanto_2_viaduct --autoplay --quality=1 --life=off --no-rain --no-intro --secs=60 --opponents=12 --tag=NOME --out=ABS.csv` |
| Tabelas e gráficos | `python -I docs/corrida/graficos.py [chefes_atual rivais_atual chefes_flag]` |
| Storyboard | `python -I docs/corrida/storyboard.py` |

Cada linha do CSV `docs/corrida/intensidade_*.csv` traz: seed, versão do jogo, commit, modo (flag), fase, rota, trecho (km),
rival, nível do rival, chefe, dificuldade do chefe e do bot, caminhão do jogador, níveis de Oficina, hora, clima, trânsito,
estilo, resultado, tempos, todos os contadores abaixo e um campo de eventos (massa dos dois, peças, ações do estilo).

**Definições** (`game/tools_dev/intensity_meter_t601.gd`): distância = z do jogador − z do rival (positivo = jogador na
frente). **Em contato** = até 30 m. **Corrida morta** = rival a mais de 100 m por 10 s ou mais (conta o trecho inteiro).
**Rival largado** = depois de você passar, ele ficou a mais de 50 m; **retomou** = depois de largado voltou a menos de 20 m ou
passou de volta. **Evento marcante** = ultrapassagem entre os dois, batida entre os dois, quase-batida (menos de 0,9 m de folga
lateral sem encostar), passada rente no trânsito, batida forte no trânsito/obstáculo, o rival fechando/espelhando/cortando a
menos de 30 m, começo de um lado a lado, susto do Passing do rival, o rival saindo da pista perto de você; eventos a menos de
3 s um do outro contam como um. **Assistência** = 0 em todas as corridas (não existe assistência no jogo).

**Os 7 estilos** (`game/tools_dev/intensity_pilots_t601.gd`): limpo/ideal (100% de pedal, curva no limite seguro), agressivo
(curva +8%, Passing no rival, joga o caminhão na faixa dele quando lado a lado), defensivo (97%, curva −5%, entra na faixa do
rival que vem atrás), sempre pela esquerda (só passa pela esquerda; desiste depois de 6 s preso), freia tarde (curva +14%, só
freia forte), buzina e farol (buzina metade do tempo e Passing sempre que tem carga), foge na frente (curva +4%, buzina no
trânsito, Passing no rival). Extra: **forte** = referência de humano bom (curva +10%, desvia do trânsito sem esperar).
Atenção (armadilha da T-593): o "jogador" é um bot e é pior que uma pessoa; compare estilos e regras entre si.

## 2. (a) Como o rival decide hoje

Tudo em `game/scripts/sim/bot_driver.gd` (classe `BotDriver`), igual offline, no servidor e na predição.

| Parâmetro | Fácil / Normal / Difícil | Onde |
| --- | --- | --- |
| Pedal máximo (fração de 140 km/h) | 0,72 / 0,86 / 0,97 | `SPEED_FRACTION`, linha 13; usado na linha 276 |
| Margem na curva (sobre a velocidade segura) | 0,85 / 0,92 / 1,00 | `CURVE_MARGIN`, linha 14; `_safe_speed` linha 98 |
| Distância de reação ao obstáculo | 14 / 10 / 7 m (+ 1,3 s × velocidade) | `REACTION_M`, linha 15; linha 289 |
| Espera atrás do lento antes de desviar | 0,8 / 1,0 / 1,6 s | `STUCK_DELAY`, linha 17; linha 313 |
| Reação à seta do jogador | 0,7 / 0,35 / 0,15 s | `REACT_DELAY`, linha 18 |
| Chance de abrir duelo (por segundo, lado a lado) | 30 / 50 / 90% | `DUEL_CHANCE`, linha 19 |
| Duelo só a menos de | 16 m (enxerga a 70 m) | `DUEL_RANGE_M` / `DUEL_SEEK_M`, linhas 20–21 |
| Duelo: duração, "fechada" | 5–9 s; mira a sua faixa por 1,4 s a cada 1,6–3,2 s | linhas 22–24, 425–447 |
| Duelo nunca abaixo de | 80% do próprio ritmo | `DUEL_MIN_PACE`, linha 29 |
| Abre caminho para quem dá Passing atrás | sempre (até 35 m, mesma linha) | linhas 325–333 |

- **Rival comum × bot:** `rival = true` (rival da rota ou dificuldade ≥ Normal) liga o duelo (`_duel`, linha 362):
  emparelha, espelha a seta e empurra com a batida lateral normal.
- **Chefe** (`BotDriver.set_boss`, linha 89, valores de `game/data/campaign/boss_tuning.tres`, escolhidos por Opções >
  Dificuldade dos chefes, padrão Normal): pedal 95 / 99 / 100%, duelo 70 / 95 / 100%, fecha mais vezes e por mais tempo,
  reage à seta em 0,35 / 0,2 / 0,1 s, **corta na sua frente** depois de passar (6–34 m à frente, chance 35 / 65 / 90%, linhas
  393–404) e aperta o Passing quando você está até 45 m à frente (linhas 337–339). Caminhão: `BossSetup`
  (`game/scripts/road3d/boss_setup.gd`) copia o SEU motor/turbo/escape e dá +4 / +10 / +16% de torque.
- **Com a Oficina ligada** (flag `progressao_desempenho`, T-600, commit d3c80020): o chefe para de copiar o motor e recebe
  o nível `RivalPerf.boss_level` (sua média − 1 ± dificuldade, dentro da faixa da fase); rivais de frete = sua média − 1.
  A **IA é a mesma**: só o caminhão muda.
- **Nível 1 × Nível 2:** a IA é **a mesma** (a dificuldade vem do `RivalDef.difficulty`, não do nível). Muda só o caminhão
  (peças, cor, às vezes o motor). Como o N2 tem mais peças, ele fica **mais pesado e mais lento** (seção 8).
- **Editor de rivais (PROMPT 21, T-314)** expõe: nome, voz, retrato, dificuldade base (Fácil/Normal/Difícil), **agressividade
  0–100** (`RivalDef.aggression`), chefe e "caminhão do chefe N", Fama/Destaque mínimos, os 2 caminhões (peças, cor, motor,
  turbo, escape, freio-motor, pneu esportivo), buzina, padrão de luz. **A agressividade é gravada mas a IA não lê**
  (`rival_def.gd` linha 32: "the AI still uses difficulty").

## 3. (b) Diagnóstico da corrida morta (o item mais importante)

**O que o rival faz depois de ser ultrapassado:** nada de diferente. Ele continua com a mesma velocidade desejada de antes
(`desired = min(vmax × pedal, curva segura × margem)`, `bot_driver.gd` linhas 276–283), desvia do trânsito do mesmo jeito e,
se você ainda estiver a menos de 16 m e ao lado, pode abrir um duelo, que só serve para **ficar ao seu lado** (linha 422:
`v_keep = sua velocidade + dz × 0,3`, limitado por `desired`).

| Pergunta do prompt | Resposta (com o código) |
| --- | --- |
| Velocidade alvo fixa? | **Sim.** Só depende de curva, trânsito, obras e do duelo; o duelo só reduz. Regra "sem borracha" (BALANCEAMENTO.md:158). |
| Existe estado "recuperar" ou "atacar"? | **Não.** Os únicos "estados" são duelo (lado a lado) e, no chefe, cortar na frente depois de passar. |
| Usa o vácuo? | **Só por acaso.** O vácuo existe na física (`race_sim.gd` 120–148: até 28 m, mesma linha, +20% de tração e +2 m/s na velocidade máxima), mas a IA nunca se alinha atrás de você para pegá-lo. |
| Reage a você logo à frente? | Só a menos de 16 m (duelo) e à sua seta (a menos de 24 m). O chefe aperta o Passing (até 45 m), que **não dá velocidade** (`truck_sim.gd` 315–320: o Passing só gasta a barra; `race_sim.gd` 142: susto no humano). |
| Por que a distância só aumenta? | (1) pedal do rival 86–99% contra os seus 100%; (2) curva: ele freia na velocidade segura × 0,92–1,0 e você passa até +30% raspando; (3) trânsito: ele espera 0,8–1,6 s antes de desviar; (4) nenhum mecanismo para encurtar a distância. Em cada reta, curva e carro do trânsito você ganha metros e ele não tem como devolver. |

**O que NÃO existe hoje (com honestidade):** o rival **não defende a faixa** quando você vem atrás (só o chefe, e só depois de
passar); **não cola na traseira** para pegar o vácuo; **não tenta fechar** se você não estiver ao lado; **não retoma o ritmo**
(não há "pisar mais" quando está atrás); **não comete erro** (nunca passa da velocidade segura, nunca escapa da curva, só
erra por batida no trânsito); **não aproveita os seus erros** (se você bate, ele passa, mas porque continuou no ritmo dele, não
porque viu a chance); **não observa o que você faz** (nenhum contador de padrão, buzina, farol, frenagem). A única reação ao
jogador além do duelo é o **mau humor** quando você usa o botão de VOZ (`provoke`, linha 265: abre duelo com certeza).

**Em dados:** gráficos de distância jogador − rival por fase em `docs/corrida/distancia_chefes_atual_fNN.png` (os 7 estilos,
semente 7001) e `docs/corrida/distancia_rivais_atual_*.png`; números na seção 9. Exemplo de referência:
`docs/corrida/distancia_rivais_atual_kanto_1_coast.png` (Trovão Rosa): todos os estilos passam o rival entre 40 e 80 s, a
distância cresce em degraus (cada degrau = um carro do trânsito que o rival demora a passar ou uma curva) e só "volta" quando
**o jogador** fica preso no trânsito, nunca por iniciativa do rival.

## 4. (c) Como é uma ultrapassagem hoje

| O que o jogo detecta | Onde | Feedback hoje |
| --- | --- | --- |
| Ultrapassagem (`overtake`): um caminhão fica mais de 1 m à frente de outro que estava atrás | `race_sim.gd` 150–166 | Faixa "ULTRAPASSOU" no HUD (`race_scene_3d.gd` 1295), som `fame_up` (`audio/race_audio.gd` 222), vibração curta (`race_dopamine.gd` 111), combo +3/+5 e soco de câmera + clarão no chefe (T-321/T-594), corte "overtake" na câmera Cinema, fala do rival (`overtake`/`overtaken`/`retake`) |
| Passada rente no trânsito (`combo` why=close / very) | `style_combo.gd` | Combo +3, soco de câmera no "very", vibração, fala `rival_close_pass` |
| Vácuo (`draft`) | `race_sim.gd` 120–148 | Só força: **sem indicador no HUD nem som** |
| Passing (`passing_active`) | `truck_sim.gd` 315 | Bots abrem caminho; humano à frente leva susto (`passing_scare`: tremor 0,4 e buzina) |
| Batida entre caminhões (`truck`) / empurrão de faixa (`shove`) | `collision.gd` 76–176 | Faíscas, pedaços, chacoalhada, tremor, fumaça no pneu do empurrado, voz `crash_*` |
| Quase-batida entre os dois caminhões | — | **Não existe** (só "rente" com carro do trânsito) |

**O que falta:** indicador de pressão (alguém colado atrás / você colado nele), vácuo legível (HUD/som/vento), whoosh e Doppler
forte na passada, sinal do rival antes de atacar (pisca, farol), consequência da "fechada" (hoje só a batida normal), tipos de
ultrapassagem (limpa / apertada / forçada).

## 5. (d) Câmeras e efeitos

| Item | Hoje | Onde | Cinematográfico? |
| --- | --- | --- | --- |
| Câmera de perseguição | 5 modos (perto, padrão, longe, cinema, órbita) + retrovisor + olhar para trás/lados + cabine | `race_cam_rig.gd`, `race_cam_view.gd`, `cockpit/` | Cinema = diretor com cortes (inclusive corte automático na ultrapassagem), mas é um modo à parte |
| FOV | 62° base + 0,45°/m·s até +20° (vento de velocidade) | `race_scene_3d.gd` 467, `speed_fx.gd` 93, `truck_feel.tres` | sim, sutil |
| Tremor | contínuo acima de 95 km/h (0,045 m), batida até 0,32 m, "Reduzir tremor" ×0,25 | `speed_fx.gd`, `race_feel.gd`, `truck_feel.tres` | sim |
| Linhas de velocidade | acima de 110 km/h (shader de tela) | `speed_fx.gd` | sim |
| Borrão radial | só Ultra, opcional | `speed_blur.gd` | sim (PC) |
| Faíscas, pedaços, fumaça de pneu, marcas | pool MultiMesh, 1 chamada | `impact_fx.gd`, `brake_fx.gd` | sim |
| Hit-stop (congelamento 60–90 ms) | só batidas grandes do jogador, offline | `race_feel.gd` | sim (é o único que mexe no tempo, offline) |
| Largada/chegada | corte lateral 1–2 s, clarão na saída do túnel, abertura do duelo de 8,9 s | `race_cinema.gd`, `duel_intro.gd` | sim |
| Túnel | luz de sódio piscando, eco | `tunnel_3d.gd` | sim |
| Chuva / raios | spray, gotas na lente, raios 8–25 s, trovão | `rain_fx.gd`, `rain_storm.gd` | sim |
| Faróis, neon, lanternas, rastro | sim | `truck_node`, `light_streaks` | — |

Não existe: câmera lenta (a pausa dramática foi tirada a pedido do Marco na T-594), photo-finish, câmera reagindo à disputa
(só ao modo Cinema). Não há uma opção única "Reduzir efeitos": são chaves separadas (`fx_speed`, `fx_impact`, `fx_drama`,
`fx_reduce_flash`, `fx_reduce_shake`, `fx_life`, `fx_motion_blur`, `Settings`).
Custo: medido no PC na seção 10 (efeitos ≈ 0 ms na média com 12 adversários); o celular do Marco **não foi medido** (sem aparelho no adb).

## 6. (e) Sensação de velocidade

Hoje: FOV que abre com a velocidade (até +20°), tremor contínuo, linhas de velocidade nas bordas, borrão (Ultra), vento
(`wind_speed_loop`, `audio/race_audio.gd`) e pneu no asfalto, motor com Doppler nos rivais (`engine_audio.gd`, ±6%), emendas do
viaduto, objetos de cenário passando (postes, placas, trânsito contrário, `RaceLife`). **Falta:** kick de FOV na entrada do
vácuo/Passing, vento mais forte colado atrás de outro caminhão, vibração na passada rente contra caminhão (só contra carro),
whoosh na ultrapassagem, motor do rival mais alto quando colado (mix de tensão).

## 7. (f) Vozes e gatilhos

26 gatilhos (`game/scripts/data/voice_rules.gd` linha 7): behind_close, blocked_traffic, cut_suffered, front_braking,
crash_suffered, crash_side, crash_given, traffic_hit, heavy_damage, rival_crash, overtake, overtaken, lead_pressured,
lead_comfortable, pressing, target_slow, given_way, boost, duel_start, win, lose, provoked, retake, rival_close_pass,
rival_scrape, rival_combo. Regras (`game/data/voices/voice_rules.tres`): o mesmo rival fala no máximo a cada **8 s**, só a
até 220 m de um humano, o mesmo gatilho de estado espera 12 s, checagem a cada 0,5 s, chance por gatilho (ex.: overtaken 0,8,
pressing 0,35, lead_comfortable 0,3, boost 0,6; sem valor = 0,5). Quais disparam de verdade em cada fase: tabela "Falas do
rival por gatilho" em `docs/corrida/tabelas_chefes_atual.md` (e `tabelas_rivais_atual.md`). Resumo: o que mais toca é
`lead_comfortable` ("estou folgado na frente") e `rival_combo`; `behind_close`, `cut_suffered`, `retake` quase nunca tocam,
porque a situação (rival colado atrás, rival passando de volta) quase não acontece. Nenhuma fala está ligada a um
COMPORTAMENTO do rival (fechar a porta, sumir no retrovisor, empurrar), porque esses comportamentos não existem.

## 8. (g) e (h) Caminhões dos chefes e o que muda na pista

Medido com `tools_dev/boss_trucks_t601.gd` (CSVs em `docs/corrida/caminhoes_chefes_*.csv`). "Na corrida hoje" = como
`race_scene_3d._spawn_field` monta (linhas 862–901): se o nível **não tem mecânica própria**, o jogo chama só
`TruckSim.set_loadout(peças)` e **o modelo (Canter, graneleira...) não entra na física** (fica o caminhão padrão de 8 t e
12 m); depois o `BossSetup` copia o motor do jogador +10% (Normal).

| Chefe | Nível | Visual | Mecânica própria | Na física hoje | Massa | 0–100 | Freio 100–0 | Troca de faixa | Curva 1,0 segura | Empurrão (massa/jogador) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Jogador de fábrica | — | baú base | — | base | 12,2 t | 23,7 s | 76 m | 1,27 s | 90 km/h | 1,00 |
| 1 Daigo Tanaka | N1 | baú leve, cabine JAC | não | padrão 8 t/12 m | 12,8 t | 23,4 s | 81 m | 1,33 s | 90 | 1,05 |
| 1 Daigo Tanaka | N2 | baú base, JAC | não | padrão | 14,0 t | 26,4 s | 92 m | 1,43 s | 89 | 1,14 |
| 2 Reika Nakamura | N1 / N2 | baú leve, cabine curta | não | padrão | 12,9 / 13,8 t | 23,6 / 25,9 s | 82 / 90 m | 1,33 / 1,40 s | 90 / 89 | 1,05 / 1,13 |
| 3 Takeshi Mori | N1 / N2 | graneleira, chata | não | padrão | 12,6 / 13,7 t | 22,8 / 25,6 s | 79 / 89 m | 1,30 / 1,40 s | 90 / 89 | 1,03 / 1,12 |
| 4 Ren Kurogane | N1 / N2 | **Canter** (leve), chata | não | **padrão 12 m** | 12,9 / 13,8 t | 23,7 / 25,9 s | 82 / 90 m | 1,33 / 1,40 s | 90 / 89 | 1,06 / 1,13 |
| 5 Miyuki Kanzaki | N1 / N2 | baú longo, JAC | N2 sim | padrão / longo | 13,0 / 14,0 t | 23,9 / 26,4 s | 83 / 92 m | 1,33 / 1,43 s | 90 / 89 | 1,06 / 1,14 |
| 6 Renji Kuroda | único | alubox, JAC | não | padrão | 14,0 t | 26,4 s | 92 m | 1,43 s | 89 | 1,14 |
| 7 Daichi Shirogane | único | alubox, JAC, V8 | sim (V8 vira o seu motor +10%) | alubox | 14,1 t | 26,9 s | 94 m | 1,43 s | 88 | 1,15 |

Velocidade final: **136 km/h para todos** (a velocidade máxima é a mesma regra para todos os caminhões, `engine_model.gd`
linha 7 = 140 km/h, e o limitador da linha 110). Resistência a dano: **igual para todos** (`damage_mult` 1,0; sem Oficina).
Área frontal / vácuo: **não existe** na física (o vácuo é igual para qualquer caminhão). Estabilidade da carga: **igual**
(só o tipo de carga do contrato muda; o chefe não leva carga especial).

**O caminhão muda o jeito de correr? Não.** Hoje os 7 chefes são, na pista, o mesmo caminhão com 0,6 a 1,9 t a mais de peças.
Diferenças reais: ±2 s no 0–100, ±10 m de frenagem, ±0,1 s na troca de faixa, empurrão 3–15% maior que o seu. **O Nível 2
fica mais pesado e mais lento que o Nível 1** (mais peças), ao contrário do que a "revanche" promete.

**Existe caminhão pequeno e leve?** Existe nos dados: o **Canter** (`data/bodies/canter.tres`: 3,5 t vazio, 7 m, agilidade
1,1, torque ×0,55) é o caminhão do **Ren Kurogane**, mas hoje ele só aparece no visual. Se o modelo entrasse na física
("como desenhado", `caminhoes_chefes_como_desenhado.csv`): 6,4 t, 7 m, 0–100 em 23,6 s, **freia em 42 m**, troca de faixa em
**0,90 s**, curva segura **99 km/h**, empurrão 0,52 (é empurrado). O Daichi com o V8 dele faria 0–100 em 20,9 s.

**Atributos da tabela do item 4.1 que já existem na simulação:** aceleração (massa, torque, `torque_mult` do modelo),
velocidade final (igual para todos, só o vácuo passa dela), frenagem (massa; `brake_mult` da Oficina), agilidade (`agility`
do modelo, massa via `lane_mass_factor`), aderência (só peso hoje; `grip_mult` da Oficina), estabilidade em alta (escape da
curva `escape_add` da Oficina; o balanço do baú é só visual), resistência a dano (`damage_mult` da Oficina), empurrão (massa
real em `collision.gd`). **Teriam de ser criados:** área frontal (vácuo proporcional ao tamanho de quem está na frente),
estabilidade da carga por modelo, velocidade final por caminhão (hoje é uma regra global) e "nervosismo" em alta velocidade.

**(h) Chefe × rival comum, N1 × N2:**

| | Rival comum (frete) | Chefe (Campanha) | N2 / revanche |
| --- | --- | --- | --- |
| Pedal máximo | 72–97% (pela dificuldade dele) | 95 / 99 / 100% (Opções) | igual ao N1 |
| Motor | o do caminhão dele (ou o padrão) | o SEU +4 / 10 / 16% (sem Oficina) ou nível RivalPerf (com Oficina) | igual |
| Duelo lado a lado | chance 30–90% | 70–100%, fecha mais e por mais tempo | igual |
| Corta na sua frente | não | sim (35–90%), depois de passar | igual |
| Passing para "alcançar" | não | sim (sem efeito na velocidade) | igual |
| Caminhão na física | padrão 8 t/12 m + peças | idem (salvo mecânica própria) | **mais pesado** (mais peças) |
| Comportamento | igual para todos os rivais | igual para os 7 chefes | **nenhuma mudança de comportamento** |

## 9. (2) Medição da intensidade atual

Tabelas completas (por fase, estilo, chefe, fase × estilo e falas): `docs/corrida/tabelas_chefes_atual.md`,
`tabelas_rivais_atual.md`, `tabelas_chefes_flag.md`. Gráficos: `docs/corrida/grafico_por_fase_*.png`,
`grafico_por_estilo_*.png`, `grafico_por_chefe_*.png`, `distancia_*_fNN.png`.

**Chefes, IA de hoje, Oficina desligada** (252 corridas = 12 fases × 7 estilos × 3 sementes; `tabelas_chefes_atual.md`).
"Jogador" = bot difícil com o estilo indicado e o caminhão de fábrica; meta da Parte 2 entre colchetes.

| Fase | Chefe (nível) | Rota, hora, clima | Vitória do jogador | Dist. máx (média / pior) | Corrida morta | Em contato | s entre eventos [15–25] | Maior trecho sem evento, média / pior [≤ 40] | Com Oficina (1 semente): morta / maior sem evento |
|---|---|---|---|---|---|---|---|---|---|
| f01 | Daigo Tanaka (N1) | montanha, noite | 19% | 170 / 417 m | 55 s (22%) | 20% | 25 | 118 / 208 s | 53 s / 103 s |
| f02 | Reika Nakamura (N1) | viaduto, entardecer | 14% | 286 / 834 m | 64 s (26%) | 25% | 21 | 104 / 210 s | 46 s / 102 s |
| f03 | Takeshi Mori (N1) | costa, dia com chuva | 33% | 557 / 1538 m | 125 s (55%) | 17% | 24 | 93 / 173 s | 133 s / 110 s |
| f04 | Ren Kurogane (N1) | montanha, noite | 24% | 175 / 493 m | 63 s (26%) | 20% | 29 | 142 / 214 s | 136 s / 178 s |
| f05 | Miyuki Kanzaki (N1) | costa, entardecer | 19% | 539 / 1102 m | 124 s (51%) | 18% | 26 | 109 / 214 s | 110 s / 112 s |
| f06 | Daigo Tanaka (N2) | montanha, entardecer | 81% | 230 / 417 m | 116 s (45%) | 8% | 74 | 157 / 254 s | 195 s / 156 s |
| f07 | Takeshi Mori (N2) | costa, dia | 48% | 639 / 1062 m | 142 s (58%) | 13% | 65 | 119 / 220 s | 122 s / 121 s |
| f08 | Reika Nakamura (N2) | viaduto, noite com chuva | 62% | 390 / 795 m | 116 s (54%) | 13% | 43 | 103 / 188 s | 136 s / 78 s |
| f09 | Ren Kurogane (N2) | montanha, noite | 86% | 208 / 371 m | 116 s (46%) | 8% | 69 | 157 / 255 s | 137 s / 138 s |
| f10 | Miyuki Kanzaki (N2) | costa, entardecer com chuva | 52% | 492 / 1575 m | 95 s (42%) | 19% | 31 | 87 / 205 s | 96 s / 94 s |
| f11 | Renji Kuroda | viaduto, noite | 71% | 423 / 913 m | 155 s (60%) | 10% | 49 | 127 / 228 s | 196 s / 124 s |
| f12 | Daichi Shirogane | montanha, noite | 90% | 254 / 443 m | 169 s (55%) | 6% | 79 | 190 / 302 s | 114 s / 125 s |
| **todas** | | | 50% | 364 / 1575 m | **112 s (45%)** | **15%** | **45** | **126 / 302 s** | 123 s / 120 s |

| Estilo (todas as fases) | Vitória | Dist. máx | Corrida morta | Em contato | s entre eventos | Maior sem evento | Quase-batidas | Batidas c/ rival |
|---|---|---|---|---|---|---|---|---|
| limpo/ideal | 47% | 377 m | 93 s (38%) | 14% | 48 | 129 s | 4,0 | 1,9 |
| agressivo | 72% | 339 m | 123 s (49%) | 17% | 41 | 128 s | 24,9 | 8,7 |
| defensivo | 25% | 312 m | 91 s (36%) | 14% | 45 | 130 s | 1,8 | 0,9 |
| sempre pela esquerda | 42% | 386 m | 107 s (43%) | 12% | 43 | 133 s | 3,9 | 1,8 |
| freia tarde | 56% | 393 m | 123 s (49%) | 21% | 37 | 102 s | 4,1 | 1,9 |
| buzina e farol | 58% | 376 m | 124 s (51%) | 13% | 53 | 130 s | 4,9 | 2,2 |
| foge na frente | 50% | 361 m | 121 s (49%) | 12% | 46 | 126 s | 4,1 | 2,0 |

**Rivais comuns** (63 corridas, 3 rotas × 7 estilos × 3 sementes; `tabelas_rivais_atual.md`): vitória 56%, distância máxima
média 435 m (pior 1680 m), corrida morta 98 s (39%), em contato 24%, 35 s entre eventos, maior trecho sem evento 108 s
(pior 204 s). Depois de você passar o rival comum, ele **ficou para trás para sempre em 25 de 45 corridas**.

**Referência "humano forte"** (curva +10%, desvia na hora; 36 corridas; `docs/corrida/prototipo/comparacao.md`): com a IA de hoje e a Oficina desligada o jogador forte vence 69% e o rival passa **54% da corrida a mais de 100 m** (132 s); com a Oficina ligada (chefe no seu nível) vence 75% e a corrida morta **sobe** para 149 s (67%), porque o chefe continua mais pesado (peças). Quem perde o contato (> 50 m) volta em só **18 de 52** vezes (Oficina desligada) e **14 de 47** (ligada). No f06 (Daigo N2) o jogador abre **66 m nos primeiros 22 s** só na arrancada (chefe 1,8 t mais pesado: 0–100 em 26,4 s contra 23,7 s) e nunca mais é alcançado.

**Leitura dos números (o que importa):**
1. **Nenhuma fase cumpre a meta.** Só **3 de 252** corridas ficaram sem nenhum trecho de mais de 40 s sem evento; o maior
   trecho sem evento é de **126 s** em média (pior 302 s). Em média o rival passa **45% da corrida a mais de 100 m**.
2. **Quem fica para trás não volta, nos dois sentidos.** Nas fases 1–5 (chefe N1 com o seu motor +10%) o chefe passa o
   jogador uma vez e vai embora (vitória do jogador 14–33%); nas fases 6–12 (N2 mais pesado, Renji e Daichi pesados) é o
   jogador que larga na frente e vai embora (vitória 52–90%). Em nenhum dos dois casos há disputa depois.
3. **O estilo quase não muda nada**: todos os 7 estilos ficam entre 91 e 124 s de corrida morta. Prova de que o problema
   não é como você dirige: é o rival não ter resposta.
4. **A Oficina ligada não resolve** (123 s de corrida morta): ela muda o caminhão, não o comportamento.
5. **"Fase mais difícil" hoje = chefe mais leve, não mais esperto**: o N2 (mais peças, mais pesado) perde mais que o N1.
6. **O duelo quase não acontece**: a fala `duel_start` tocou **0 vezes** em 252 corridas; `retake` (o rival retomando) 0;
   `behind_close` (colado atrás) 0–3 por fase. As falas que mais tocam são `lead_comfortable` ("estou folgado") e
   `blocked_traffic`.

## 10. Tempo de quadro com 12 adversários

Medido em 2026-12-03 no PC do Marco (Windows, 4 núcleos lógicos, 16 GB). **Contaminação:** durante a medição havia outro
Godot do outro agente rodando (testes da T-600): 3 processos no início do custo da simulação e 1 durante as 4 corridas em
janela (`quadro_contaminacao`: registro no fim do LOG). Trate os números como **teto** (pior caso). O jogo de hoje nunca tem
mais de 4 caminhões (corrida rápida 1 + 3, online 4, Campanha 1 × 1): 12 adversários é o caso de estresse do PROMPT 32,
montado só para medir (`tools_dev/race12_t601.tscn`). Sem `--fps-log` e sem prints durante a corrida.

**Simulação (o que o servidor também roda), por tick de 1/30 s, sem janela** (`docs/corrida/custo_sim12.csv`, 120 s por rota):

| Rota | Adversários | IA média / p99 | Física média / p99 | Observadores (combo + vozes) | Total médio / p99 | Bots a > 300 m do jogador |
|---|---|---|---|---|---|---|
| Costa | 1 / 3 / 12 | 0,11 / 0,22 / **0,87** ms (p99 1,6) | 0,41 / 0,62 / **1,65** ms (p99 3,1) | 0,02–0,06 ms | 0,53 / 0,87 / **2,58** ms (p99 4,4) | 0 / 8 / 25% |
| Viaduto | 1 / 3 / 12 | 0,11 / 0,22 / **0,92** ms (p99 2,3) | 0,59 / 0,82 / **2,04** ms (p99 5,3) | 0,02–0,06 ms | 0,72 / 1,07 / **3,02** ms (p99 7,5) | 0 / 6 / 10% |
| Montanha | 1 / 3 / 12 | 0,12 / 0,23 / **0,83** ms (p99 1,3) | 0,64 / 0,84 / **1,97** ms (p99 2,8) | 0,02–0,06 ms | 0,79 / 1,10 / **2,86** ms (p99 4,2) | 0 / 0 / 2% |
| IA do protótipo, 12 | | 0,94–0,96 ms (+5 a +10%) | igual | igual | 2,6–3,0 ms | |

Picos isolados de 30–90 ms no "máximo" aparecem em todas as configurações, inclusive com 1 bot: são da máquina
dividida com o outro Godot (o p99 fica entre 1 e 7,5 ms).

**Quadro inteiro na janela (como o jogo no PC; Compatibility, 1280×576, qualidade média, sem vida na cidade, sem chuva)**
(`docs/corrida/quadro12.csv`, 60 s depois da largada):

| Caso | Quadro médio / p95 / p99 / pior | > 33 ms / > 50 ms | Render CPU médio / p99 | Render GPU médio / p99 | Chamadas de desenho | Memória estática / vídeo | Nós |
|---|---|---|---|---|---|---|---|
| Viaduto, 3 adversários (o jogo de hoje) | 16,5 / 20,2 / 21,5 / 37,0 ms | 2 / 0 | 2,6 / 3,3 ms | 5,5 / 9,2 ms | 763 | 296 / 235 MB | 2 876 |
| Viaduto, **12 adversários**, efeitos ligados | **26,4** / 29,8 / 32,6 / 83,4 ms | 16 / 3 | 5,4 / 7,5 ms | 8,2 / 10,1 ms | 1 371 | 366 / 260 MB | 5 141 |
| Viaduto, 12, **efeitos desligados** (velocidade, impacto, drama, borrão) | 26,3 / 29,3 / 30,4 / 38,6 ms | 4 / 0 | 5,6 / 6,6 ms | 8,4 / 10,2 ms | 1 444 | 410 / 269 MB | 5 043 |
| Montanha, 12, efeitos ligados | 24,0 / 28,7 / 31,2 / 38,0 ms | 7 / 0 | 4,5 / 6,9 ms | 7,4 / 9,3 ms | 1 402 | 339 / 229 MB | 4 732 |

**Separado como o prompt pede (12 adversários, viaduto, PC):** IA ≈ 0,9 ms por tick (0,5 ms por quadro a 60 FPS), física da
simulação ≈ 2,0 ms por tick (1,0 ms por quadro), física no quadro (`TIME_PHYSICS_PROCESS`, coluna `physics_medio` do CSV) 0,45–0,56 ms médio / p99 0,8–2,4 ms, renderização ≈ 5,4 ms de CPU + 8,2 ms de GPU, efeitos ≈ 0 ms na média
(26,3 × 26,4 ms; o que eles mudam é o pior pico, 38,6 × 83,4 ms, que pode ser ruído da máquina dividida), memória
+70 MB estática e +25 MB de vídeo em relação a 3 adversários. O resto do quadro (~10 ms) são os scripts de apresentação dos
13 caminhões (nós, luzes, rodas, som) e a espera da GPU. **Conclusão:** 9 caminhões a mais custam ~10 ms por quadro no PC;
a IA é a menor parte (menos de 1 ms). No celular a referência de 16,7 ms com 12 adversários não deve fechar a 60 FPS; o
alvo realista é 33 ms (modo 30 FPS), a confirmar no aparelho.

**Celular: NÃO medido** (nenhum aparelho no `adb devices`). Plano para o Marco (10 minutos): (1) ligar o celular no cabo
USB com a depuração USB ativa; (2) avisar o Claude, que confere `adb devices` e instala um APK de **depuração** só para a
medição (o APK só é gerado quando você pedir); (3) o Claude roda a mesma corrida de 12 adversários com `--autoplay` por 60 s,
duas vezes (efeitos ligados e desligados), e lê o tempo de quadro pelo `adb logcat`; (4) você só olha a tela e não toca em
nada. Resultado vai para esta seção, ao lado do PC.

## 11. Documentos citados que não estão no repositório

`docs/PROMPT_21` (editor de rivais), `PROMPT_23BC`, `PROMPT_27` e `PROMPT_28` não existem em `docs/`. Usei o que eles
viraram: código do editor (`scripts/creator/`, T-314), DECISOES.md, `docs/LOJA_PROPOSTA.md` (kits dos chefes, T-487/T-491),
`docs/AUDIO_VOZES.md`, `docs/AUDITORIA_VOZES_CHEFES.md`, `docs/CAMPANHA_HISTORIA.md` e STATUS.md.
