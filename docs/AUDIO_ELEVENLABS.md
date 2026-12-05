# Áudio — prompts do ElevenLabs

Marco gera cada som no ElevenLabs e salva **com o nome exato** na pasta indicada.
Prompts em inglês (o modelo responde melhor). Gere 2 a 4 variações de cada e escolha a melhor.

## Como gerar

- **Efeitos e motores**: ElevenLabs → *Sound Effects*. Cole o prompt, ajuste a duração indicada.
  Para loops, ligue a opção de **loop** se estiver disponível; se não, gere e o Claude corta o ponto de loop.
- **Música**: ElevenLabs → *Music*. Marque instrumental quando houver a opção.
- Formatos: efeitos em **WAV**, música em **MP3 ou WAV** (o Claude converte para OGG).
- Licença: plano gratuito serve para testes (uso não comercial, exige crédito). Para publicar, gerar de novo num plano pago.

## 1. Motores (`game/assets/audio/engines/`)

Cada motor tem 4 loops em rotação **constante** (sem acelerar no meio), para o jogo misturar por RPM.
Dica: sempre inclua "steady constant RPM, no acceleration, seamless loop".

### Motor 6 cilindros padrão — `i6_std_*.wav`

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `i6_std_idle.wav` | 4 s | Heavy truck inline-six diesel engine idling, real semi truck, deep diesel clatter and low rumble, recorded outside near the exhaust, steady constant RPM, no acceleration, seamless loop |
| `i6_std_low.wav` | 4 s | Heavy truck inline-six diesel engine at steady low RPM pulling a heavy load, deep chugging diesel knock and rumble, real semi truck recorded from behind, no acceleration, seamless loop |
| `i6_std_mid.wav` | 4 s | Heavy truck inline-six diesel engine at steady medium RPM cruising on the highway, gritty diesel growl with mechanical clatter, real semi truck recorded from behind, no acceleration, seamless loop |
| `i6_std_high.wav` | 4 s | Heavy truck inline-six diesel engine at steady high RPM under full power, loud rough diesel roar, real semi truck recorded from behind, no acceleration, seamless loop |

### Motor 6 cilindros preparado — `i6_tuned_*.wav`

Mesmos 4 prompts trocando o começo por: *"Tuned high-performance inline-six diesel truck engine, aggressive and raspy, ..."*

### Motor V8 — `v8_*.wav`

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `v8_idle.wav` | 4 s | Monster truck racing V8 engine idling, loud choppy cammed idle, sharp crisp crackling barks from open headers, raw metallic rasp, recorded right next to the headers, steady RPM, no acceleration, seamless loop |
| `v8_low.wav` | 4 s | Monster truck racing V8 engine at steady low RPM under load, loud snarling bark with crisp crackling rasp from open headers, raw and metallic, recorded right next to the headers, no acceleration, seamless loop |
| `v8_mid.wav` | 4 s | Monster truck racing V8 engine at steady medium RPM, loud aggressive raw roar with crackling rasp through open headers, recorded close, no acceleration, seamless loop |
| `v8_high.wav` | 4 s | Monster truck racing V8 engine at steady high RPM at full throttle, ear splitting raw screaming roar with harsh crackling rasp through open headers, recorded close, no acceleration, seamless loop |

### Turbo, escape e freio-motor

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `turbo_single_whine.wav` | 3 s | Real diesel truck turbocharger at full boost recorded close under the hood, airy rushing hiss of air sucked into the compressor with a thin metallic whistle on top, mechanical industrial sound, steady, seamless loop |
| `turbo_twin_whine.wav` | 3 s | Two big diesel truck turbochargers at full boost recorded close under the hood, thick roaring rush of intake air and hiss with a faint metallic whistle, mechanical industrial sound, steady, seamless loop |
| `turbo_blowoff_1.wav` | 1 s | Big truck turbo blow-off valve release, sharp loud pssshh air burst |
| `turbo_blowoff_2.wav` | 1 s | Diesel truck turbo dump valve venting when the driver lifts off the throttle, quick sharp burst of compressed air hiss, pneumatic psssh |
| `exhaust_straight_layer.wav` | 4 s | Straight-pipe truck exhaust rumble, raw loud low frequency popping drone, steady, no acceleration, seamless loop |
| `jake_brake.wav` | 3 s | Semi truck engine brake (jake brake) loud machine-gun like braaap, steady, seamless loop |
| `engine_damaged_rattle.wav` | 3 s | Damaged diesel engine knocking and rattling, metallic clatter and misfires, steady, seamless loop |
| `engine_start.wav` | 3 s | Heavy diesel truck engine cranking and starting up, settling into idle |

### Perfis de escapamento (T-173)

Cada escapamento (exceto o padrão) tem o **próprio som do motor** em 3 camadas (marcha lenta, média e alta carga) e, com turbina,
o **próprio assobio** (loop) e o **próprio "pssh"**. O escape padrão continua usando as camadas do motor (`i6_*`/`v8_*`).
Mapa no código: `ExhaustDef.sound_profile` (`game/data/engines/exh_*.tres`) e `EngineSounds` (`game/scripts/audio/engine_sounds.gd`).

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `exh_rasp_idle.wav` | 4 s | Heavy diesel semi truck with a straight-pipe exhaust idling, raw raspy diesel crackle and rumble, recorded from behind near the tailpipe, steady constant RPM, no acceleration, seamless loop |
| `exh_rasp_mid.wav` | 4 s | Heavy diesel semi truck with a straight-pipe exhaust at steady medium RPM under load, raspy aggressive diesel snarl, recorded from behind near the tailpipe, no acceleration, seamless loop |
| `exh_rasp_high.wav` | 4 s | Heavy diesel semi truck with a straight-pipe exhaust at steady high RPM under full power, loud raw raspy diesel roar, recorded from behind near the tailpipe, no acceleration, seamless loop |
| `exh_stack_idle.wav` | 4 s | Big rig semi truck with tall vertical chrome exhaust stacks idling, deep booming diesel bass rumble, recorded outside in open air, steady constant RPM, no acceleration, seamless loop |
| `exh_stack_mid.wav` | 4 s | Big rig semi truck with tall vertical chrome exhaust stacks at steady medium RPM, deep powerful diesel thunder from the stacks, recorded outside, no acceleration, seamless loop |
| `exh_stack_high.wav` | 4 s | Big rig semi truck with tall vertical chrome exhaust stacks at steady high RPM under full power, massive deep diesel roar from the stacks, recorded outside, no acceleration, seamless loop |
| `exh_pop_idle.wav` | 4 s | Heavy diesel truck with a short cut chrome exhaust idling, rough lumpy diesel idle with occasional random pops, recorded from behind, steady constant RPM, no acceleration, seamless loop |
| `exh_pop_mid.wav` | 4 s | Heavy diesel truck with a short cut chrome exhaust at steady medium RPM, rough gritty diesel exhaust with occasional random crackles and pops, recorded from behind, no acceleration, seamless loop |
| `exh_pop_high.wav` | 4 s | Heavy diesel truck with a short cut chrome exhaust at steady high RPM, loud crackling diesel roar with random pops and bangs, recorded from behind, no acceleration, seamless loop |
| `exh_rasp_turbo_whine.wav` | 3 s | Small fast spinning turbocharger on a diesel truck at full boost recorded close, bright airy hiss with a sharp thin metallic whistle, mechanical industrial sound, steady, seamless loop |
| `exh_stack_turbo_whine.wav` | 3 s | Huge diesel big rig turbocharger at full boost recorded close, deep heavy rushing air roar like a jet intake with a low metallic whir, mechanical industrial sound, steady, seamless loop |
| `exh_pop_turbo_whine.wav` | 3 s | Diesel truck turbocharger at full boost recorded close, gritty rushing air hiss with a metallic whistle, mechanical industrial sound, steady, seamless loop |
| `exh_rasp_blowoff.wav` | 1 s | Sport turbo blow-off valve, short sharp high pitched psssh air release |
| `exh_stack_blowoff.wav` | 1 s | Huge diesel truck turbo dump valve, long deep loud whoosh of air release |
| `exh_pop_blowoff.wav` | 1 s | Diesel truck turbo blow-off valve releasing pressure, short loud pneumatic psssh of compressed air, then one dry exhaust backfire bang |

> **T-173 (2026-10-21):** os 15 sons acima e as 3 buzinas novas da seção 2 (`horn_ship_deep`, `horn_dual_tone`,
> `horn_musical_dekotora`) foram gerados com `tools/gen_audio.py` (**627 créditos**; conta em 61.873 de 131.000). Conferidos
> por análise (duração 4/3/1 s, loops estáveis; `exh_pop_high` saiu ~6 dB mais baixo e ganha +5 dB no jogo,
> `EngineSounds.LAYER_GAIN_DB`; `exh_stack_turbo_whine` saiu mais "whoosh" grave do que assobio). Marco: ouvir na
> ferramenta `scenes/tools/engine_audio_test.tscn` e pedir regeração (`python tools/gen_audio.py --only nome --force`).

> **T-178 (2026-10-21) — turbinas "de música de discoteca" refeitas; motores mais caminhão; V8 de monster truck.**
> Causa medida: os assobios da T-173 eram **notas puras** (`turbo_single_whine` = série harmônica perfeita 1141/2271/3402 Hz,
> `exh_pop_turbo_whine` com vibrato de sirene, `turbo_twin_whine` com batimento rítmico de 4 Hz) e o jogo subia o tom delas
> quase uma oitava com o boost (efeito "riser" de sintetizador). Na prévia OUVIR havia ainda um erro: antes de acelerar o
> boost valia 5,5, e a turbina tocava um guincho a ~4,6× o tom. O `turbo_blowoff_2` ("stu-tu-tu") também era tonal.
> Correção: prompts sem palavras que puxam tom ou ritmo (whine, constant pitch, siren, chirp, flutter, rhythmic, drone) e
> com ar, chiado e "mechanical industrial"; subida do tom da turbina 0,85→1,2 (`EngineAudio.turbo_pitch_for`); boost da
> prévia preso em 0..1 (`SoundPreview.boost_at`). Refeitos 28 sons (5 assobios, 2 pssh, 8 do 6 cilindros, 4 do V8, 9 dos
> perfis de escape), com `prompt_influence` 0,7 e 2 a 3 versões de cada, escolhidas por análise (planicidade espectral,
> pulsação, emenda do loop): **3.179 créditos** (conta em 65.052 de 131.000).
> Os sons de antes estão em `audio_backup/t178_antes/`. Todas as versões geradas estão em `audio_backup/t178_variantes*/`, e a
> escolhida de cada som está em `audio_backup/t178_escolhas.txt`: para trocar por outra versão, basta copiar, sem gastar créditos.
> Prévias OUVIR em WAV, antes e depois: `audio_backup/t178_previas_ouvir/`. Ferramentas (rodam no Blender): `tools/audio_analyze.py`,
> `tools/audio_spectro.py` e `tools/audio_preview_mix.py`. Novo no `gen_audio.py`: `--out-dir PASTA --variants N --influence 0.7`.
> Atenção: a marcha lenta do V8 tende a sair muito grave (mais de 80% abaixo de 150 Hz em 8 tentativas). Foi escolhida a com
> mais estalos, mas no alto-falante do celular ela soa mais baixa.

## 2. Caminhão (`game/assets/audio/sfx/truck/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `gear_shift_1.wav` | 1 s | Heavy truck gearbox shift clunk with short air hiss |
| `gear_shift_2.wav` | 1 s | Truck transmission gear change, mechanical thunk, quick |
| `air_brake_hiss.wav` | 1,5 s | Truck air brake release, loud sharp pneumatic hiss |
| `brake_squeal.wav` | 2 s | Heavy truck brakes squealing while slowing down |
| `tire_screech_loop.wav` | 3 s | Large truck tires screeching on asphalt in a hard turn, steady, seamless loop |
| `tire_gravel_loop.wav` | 3 s | Big truck tires rolling over gravel shoulder, crunching rumble, seamless loop |
| `horn_air_basic.wav` | 2 s | Loud deep truck air horn single blast |
| `horn_musical_1.wav` | 3 s | Japanese decorated truck musical air horn playing a short cheerful melody of five notes |
| `horn_musical_2.wav` | 3 s | Multi-tone train-style air horn chord on a big truck, dramatic |
| `horn_ship_deep.wav` | 3 s | Extremely deep and loud air horn of a huge truck sounding like a ship foghorn, single long sustained low blast, steady |
| `horn_dual_tone.wav` | 3 s | Two-tone truck air horn with a high trumpet and a low trumpet sounding together, long sustained loud blast, steady |
| `horn_musical_dekotora.wav` | 3 s | Japanese dekotora truck musical air horn playing a fast festive melody of eight rising and falling notes, loud bright trumpets |
| `passing_flash.wav` | 0,5 s | Quick electric click and whoosh of high beam headlights flashing |
| `pass_whoosh.wav` | 1 s | Huge truck passing extremely close at high speed, short deep air whoosh pass-by with a doppler sweep from left to right, heavy wind rush, no engine, no horn, silence after |
| `cargo_rattle_loop.wav` | 3 s | Loose cargo shaking and rattling inside a metal truck box, steady, seamless loop |
| `steel_plate_clank.wav` | 0,5 s | Heavy truck tire rolling fast over a loose steel road plate at road works, loud metallic clank and bang |
| `turn_signal_tick.wav` | 0,5 s | Single click of a truck turn signal flasher relay heard inside the cab, one short dry plastic tick at the very start, isolated, no reverb, silence after the click |
| `turn_signal_switch.wav` | 0,5 s | Truck turn signal stalk lever flicked on the steering column, one short crisp plastic snap click at the very start, isolated, no reverb, silence after |

> **T-170 (seta / pisca):** `turn_signal_tick` toca a cada vez que a lâmpada da seta acende (tom normal) e apaga (tom
> mais grave), sincronizado com o pisca (`SignalBlink`, 1,5 Hz); `turn_signal_switch` é o clique da alavanca a cada
> toque em < ou > (liga a seta, troca de faixa ou troca recusada). Ficam na seção 2 (caminhão), não na 4 (ambiente).

## 3. Batidas (`game/assets/audio/sfx/crash/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `bump_light_1.wav` | 1 s | Light metal bump between two heavy trucks, dull thud |
| `bump_light_2.wav` | 1 s | Two trucks lightly touching side to side, metal knock |
| `crash_heavy_1.wav` | 2 s | Violent heavy truck collision, loud crunching metal impact |
| `crash_heavy_2.wav` | 2 s | Huge truck slamming into another truck from behind, deep boom and metal crunch |
| `scrape_loop.wav` | 3 s | Metal scraping against metal as two trucks grind side by side, sparks, seamless loop |
| `chrome_part_break.wav` | 1,5 s | Chrome bumper ripping off a truck and clattering on asphalt |
| `lights_shatter.wav` | 1 s | Many small light bulbs and plastic covers shattering |
| `glass_break.wav` | 1 s | Truck side window glass breaking |
| `guardrail_hit.wav` | 1,5 s | Truck hitting a highway steel guardrail, loud clang and scrape |
| `car_hit.wav` | 1 s | Big truck hitting a small car, crunch of thin metal |
| `cone_hit.wav` | 1 s | Big truck knocking over a plastic traffic cone, hollow plastic thump and clatter on asphalt |
| `barrier_scrape.wav` | 1 s | Truck side scraping along plastic road barriers at a lane closure, short rough plastic scrape |
| `truck_body_slam.wav` | 1,5 s | Two heavy steel trucks slamming into each other, deep low boom with crunching metal body panels, short |
| `truck_side_bang.wav` | 1 s | Two big trucks banging side to side at highway speed, heavy hollow metal clang followed by a short scraping screech |
| `chrome_debris_scatter.wav` | 1,5 s | Small chrome metal pieces and plastic light fragments scattering and bouncing on asphalt after a crash |
| `car_tumble.wav` | 1,5 s | Small car flipping and tumbling on a highway after being hit by a big truck, thin metal crunching and glass cracking |

> **T-141 (2026-10-19):** `truck_body_slam`, `truck_side_bang`, `chrome_debris_scatter` e `car_tumble` foram gerados com
> `tools/gen_audio.py` (~100–250 créditos; conta em 60.935 de 131.000 depois). Marco: ouvir e pedir regeração se algum ficar ruim
> (`python tools/gen_audio.py --only nome --force`). Freio (`brake_squeal`, `air_brake_hiss`) e buzinas já existiam.
> `tools/gen_audio.py` agora acha a `.chaves.env` também quando roda numa worktree (procura nas pastas acima).

## 4. Ambiente (`game/assets/audio/sfx/ambient/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `wind_speed_loop.wav` | 5 s | Strong wind rushing past a fast moving truck cabin on a highway, steady, seamless loop |
| `highway_night_loop.wav` | 8 s | Distant Japanese highway at night, faint passing cars, calm ambience, seamless loop |
| `toll_gate.wav` | 2 s | Japanese highway toll gate electronic beep and barrier lifting |
| `pass_car_whoosh.wav` | 1,5 s | Car passing very close at high speed, doppler whoosh |
| `roadworks_loop.wav` | 5 s | Highway road works at night, diesel generator hum, distant jackhammer, faint warning beeps, seamless loop |
| `train_horn.wav` | 3 s | Deep low-pitched freight train horn, single long blast, no music, no melody, isolated |
| `train_pass.wav` | 6 s | Freight train passing at speed, steel wheels rolling over rail joints with rhythmic clack-clack, steady, no music, seamless loop |

## 5. Interface (`game/assets/audio/sfx/ui/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `ui_select.wav` | 0,3 s | Retro arcade menu select blip, short and bright |
| `ui_back.wav` | 0,3 s | Retro arcade menu back sound, short descending blip |
| `ui_buy.wav` | 1 s | Cash register cha-ching, retro game style |
| `ui_repair.wav` | 1,5 s | Mechanic wrench ratchet clicking quickly, then a metal clank |
| `ui_error.wav` | 0,5 s | Short low buzzer error sound, retro game |
| `countdown_beep.wav` | 0,5 s | Racing countdown beep, single tone |
| `countdown_go.wav` | 1 s | Racing start signal, higher long beep with excitement |
| `win_fanfare.wav` | 4 s | Short triumphant retro arcade victory fanfare with synths |
| `lose_jingle.wav` | 3 s | Short sad retro arcade game over jingle |
| `fame_up.wav` | 1 s | Sparkly shimmering chime, reward pickup |
| `event_alert_chime.wav` | 1 s | Japanese highway information board alert chime, clear two-tone electronic ding dong |
| `vs_taiko_hit.wav` | 1,5 s | Single powerful Japanese taiko drum hit with a deep boom and a short reverb tail, dramatic showdown intro stinger, no music |
| `duel_thunder.wav` | 3 s | Close lightning strike: one sharp electric crack followed by a deep rolling thunder rumble that fades out, no rain, no music |

> **T-139 (eventos de pista):** `cone_hit`, `barrier_scrape`, `steel_plate_clank`, `event_alert_chime` e `roadworks_loop` ainda
> **não foram gerados**. Enquanto não existem, o jogo toca sons de reserva (batida leve / bip da contagem) e o ruído das obras fica
> mudo. Para gerar: `python tools/gen_audio.py --only cone_hit,barrier_scrape,steel_plate_clank,event_alert_chime,roadworks_loop`
> e ouvir antes de aceitar.

> **T-168 (ferrovia):** `train_horn` (buzina grave de trem de carga, 3 s) e `train_pass` (passagem com rodas e juntas
> dos trilhos, 6 s, gerado com a opção de loop do ElevenLabs) foram gerados com `tools/gen_audio.py` em `sfx/ambient/`.
> **Ainda não ligados ao jogo** (tarefa separada). Marco: ouvir e pedir regeração se algum ficar ruim (`--only nome --force`).

> **T-204 (abertura nova do duelo):** `duel_thunder` (raio entre os caminhões) era **sintetizado**
> (`python tools/synth_duel_audio.py` grava `sfx/ui/duel_thunder.wav`, sem créditos). **T-206 (2026-10-23): agora é do
> ElevenLabs**: `sfx/ui/duel_thunder.mp3` (gerado com `python tools/gen_audio.py --only duel_thunder`) tem prioridade
> sobre o `.wav`. O `.wav` sintetizado foi mantido como reserva (não apagar). Para regerar: `--only duel_thunder --force`
> (atenção: o `--all` também gera este, porque o script só procura o `.mp3`). O taiko do título é o `vs_taiko_hit` de antes.

> **T-409: o raio usa `duel_bolt_t409.wav`** (sintetizado por `python -P tools/synth_t409_sfx.py` sobre o `duel_thunder`); o `duel_thunder` continua no ronco dos guardiões e na chuva.

> **T-156 (abertura frente a frente):** `vs_taiko_hit` (tambor no banner VS) foi gerado com `tools/gen_audio.py`
> (conta em ~61.100 de 131.000 créditos). Os outros sons da cena já existiam: motor acelerando parado = as camadas
> do motor (`i6_*`/`v8_*`) com o giro subindo e descendo; buzina de provocação do rival = `horn_musical_1` (ou a
> buzina musical das peças dele). Marco: ouvir e pedir regeração se quiser (`python tools/gen_audio.py --only vs_taiko_hit --force`).

## 6. Multiplayer (`game/assets/audio/sfx/net/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `player_join.wav` | 1 s | Friendly two-note chime, someone joined the lobby |
| `player_leave.wav` | 1 s | Soft descending two-note chime |
| `all_ready.wav` | 1,5 s | Energetic rising synth stinger, everyone ready |

## 7. Música (`game/assets/audio/music/`)

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `menu_citypop.mp3` | 2 min | Instrumental 1980s Japanese city pop, funky slap bass, bright synth pads, electric piano, groovy drums, nostalgic night drive mood, loopable |
| `garage_chill.mp3` | 2 min | Instrumental relaxed Japanese city pop lo-fi, mellow electric piano, soft funk bass, warm late night garage mood, loopable |
| `race_night_synthwave.mp3` | 2 min 30 s | Instrumental fast synthwave, 140 BPM, driving arpeggios, punchy drums, neon highway at night, high energy, loopable |
| `race_day_rock.mp3` | 2 min 30 s | Instrumental upbeat Japanese arcade racing rock, 150 BPM, distorted guitar riffs, synth lead, energetic drums, loopable |
| `boss_enka_rock.mp3` | 2 min 30 s | Instrumental dramatic rock fused with Japanese enka melody, shamisen-like lead, heavy guitars and drums, rival showdown, loopable |
| `lobby_wait.mp3` | 1 min 30 s | Instrumental chill funky waiting music, light synth and bass groove, 100 BPM, loopable |
| `results_win.mp3` | 10 s | Short instrumental victory jingle, city pop style, bright brass synths |
| `results_lose.mp3` | 8 s | Short instrumental melancholic city pop jingle, slow electric piano |

## Checklist de entrega

- [ ] Nomes exatamente como na tabela
- [ ] Pastas certas
- [ ] Avisar o Claude: "Áudio da seção X salvo". Ele confere duração, volume e cria os loops.

## Chave da API
A chave fica em `.chaves.env` (raiz do projeto, fora do git) na variavel `ELEVENLABS_API_KEY`. Nunca escreva o valor em docs ou commits.

## 8. Ambiente por bioma e chuva — T-189 (`game/assets/audio/sfx/ambient/`)

Ainda **faltam** (o jogo funciona sem eles: o som é pulado; a cidade usa `highway_night_loop` até chegar o dela).
Todos são loops: gere 20–30 s, sem começo/fim marcado, volume constante. O nome precisa terminar em `_loop`.
Use "Sound Effects" do ElevenLabs, duração máxima, "Prompt influence" alto.

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `amb_cicadas_day_loop.mp3` | 25 s | Loopable ambience of Japanese summer cicadas (minminzemi and aburazemi) in a mountain forest, steady dense chorus, distant, no wind, no voices, no music |
| `amb_sea_waves_loop.mp3` | 25 s | Loopable ambience of gentle ocean waves on a sandy beach heard from a coastal highway, soft surf and wash, distant seagulls very faint, no voices, no music |
| `amb_city_day_loop.mp3` | 25 s | Loopable daytime Japanese city ambience heard from an elevated expressway, distant traffic hum, faint crosswalk chime, far construction, no clear voices, no music |
| `amb_city_night_loop.mp3` | 25 s | Loopable night Japanese city ambience under an elevated expressway, low traffic hum, distant train, faint neon buzz, no clear voices, no music |
| `amb_night_frogs_crickets_loop.mp3` | 25 s | Loopable summer night ambience in Japanese rice fields, frogs croaking and crickets chirping, calm, distant, no wind, no voices, no music |
| `amb_birds_day_loop.mp3` | 25 s | Loopable daytime countryside ambience, small birds chirping in trees, occasional distant crow, calm, no wind, no voices, no music |
| `amb_rain_loop.mp3` | 25 s | Loopable steady medium rain on asphalt and on a truck roof, close and wide, light splashes, no thunder, no music |

Já existem e passaram a tocar (T-189): `train_horn.mp3` (buzina distante quando um trem entra no alcance) e
`train_pass.mp3` (passagem perto), ambos posicionais.

## 9. Motor diesel sintetizado, bonde e freio a ar — T-197 (não precisa do ElevenLabs)

O som dos caminhões e do bonde agora é **gerado por código** (`python tools/synth_truck_audio.py`, só numpy, sempre
igual). Nada para gerar no ElevenLabs: tudo já está no jogo. Os arquivos ficam ao lado dos antigos, em `.wav`:

| Arquivo(s) | O que é |
| --- | --- |
| `engines/syn_<voz>_on_<rpm>.wav` / `_off_<rpm>` | motor acelerando / sem acelerar (a 700 rpm o "off" é a marcha lenta). Vozes: `i6` (6 cil. padrão), `i6t` (preparado), `v8`, `i4` (Canter). RPM: 700, 1000, 1400, 1900, 2500 |
| `engines/syn_<voz>_jake_<rpm>.wav` | freio-motor (jake brake) em 1300, 1800, 2400 rpm |
| `engines/syn_<voz>_open_<rpm>.wav` | ronco rasgado de escape aberto (reto, chaminés, cromado) em 1000, 1600, 2300 rpm |
| `engines/syn_exh_pop_1/2.wav` | estalos do cromado cortado ao tirar o pé |
| `sfx/truck/gear_air_pfft.wav`, `air_brake_park.wav`, `tyre_road_loop.wav` | "pfft" do câmbio a ar, "tssss" ao parar, rodagem dos pneus |
| `sfx/ambient/tram_bell.wav`, `tram_run_loop.wav` | sino "chin-chin" do bonde e o rodar leve dele (zumbido elétrico, trilho, rangido) |

- O jogo usa o **mp3 primeiro** se existir um com o mesmo nome. Então, se o Marco quiser trocar um destes por um do
  ElevenLabs, basta gerar com o nome abaixo: o `.wav` sintetizado fica só como reserva.
- Som antigo para comparar: `-- --engine-sound=old` na linha de comando, ou "Som antigo" na cena de teste.

**Opcional** (só se o sintetizado não agradar; gere 2–3 versões e escolha):

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `tram_bell.mp3` | 2 s | Japanese streetcar bell, two quick light metallic dings "chin chin" from a small bell on a tram, close, dry, no music, no voices |
| `tram_run_loop.mp3` | 20 s | Loopable sound of a modern light rail tram running at steady medium speed heard from the roadside, soft electric motor hum, light steel wheels on rails, occasional rail joint clicks, faint flange squeal, no horn, no bell, no voices, no music |
| `air_brake_park.mp3` | 1 s | Heavy truck parking air brake release, short sharp pneumatic hiss "pssht" when the truck stops, close, no engine, no music |
| `tyre_road_loop.mp3` | 20 s | Loopable heavy truck tyre roll noise on dry asphalt at highway speed, steady low road roar, no engine, no wind gusts, no music |

Não recomendo voltar a gerar **motores** no ElevenLabs: o gerador não segura um giro fixo (o tom e o ritmo mudam
dentro do arquivo), e o jogo precisa de loops em RPM exato para a troca de marcha e o freio-motor soarem certos.

## 10. Peso do caminhão — T-219 (sons procedurais; ElevenLabs só se o Marco aprovar)

Já estão no jogo, **gerados por código** (`python tools/synth_feel_audio.py`, numpy, sempre iguais). O volume de cada um fica
em `game/data/feel/truck_feel.tres` (grupo "Som"; −80 desliga).

| Arquivo | Quando toca |
| --- | --- |
| `sfx/crash/impact_thud_deep.wav` | pancada GRAVE somada às batidas do jogador (força ≥ 4 m/s) |
| `sfx/truck/chassis_creak.wav` | rangido da estrutura ao começar uma freada forte e no balanço grande do baú (no máx. 1 a cada 2,2 s) |
| `sfx/truck/road_joint_thump.wav` | "ta-dum" das rodas em cada emenda do viaduto da cidade e das pontes |
| `sfx/truck/body_rumble_loop.wav` | vibração da carroceria, sobe volume e tom com a velocidade |
| (já existia) `sfx/ambient/wind_speed_loop.mp3` | vento: agora +2 dB (`wind_gain_db`) |

Se o sintetizado não agradar, gere com **o mesmo nome em `.mp3`** (o jogo usa o mp3 primeiro). **Não gerar sem o Marco aprovar**
(créditos). Prompts sugeridos (2–3 versões de cada):

| Arquivo | Duração | Prompt |
| --- | --- | --- |
| `impact_thud_deep.mp3` | 1 s | Deep heavy low-frequency thud of a loaded 12 ton truck chassis slamming into a car, body and frame boom, sub-bass impact, no glass, no metal scrape, no voices, no music |
| `chassis_creak.mp3` | 1 s | Heavy truck cargo box and steel frame creaking and groaning under hard braking, slow metal twisting stress sound, close, no brakes hiss, no engine, no music |
| `road_joint_thump.mp3` | 0.5 s | Truck tyres hitting a highway bridge expansion joint at speed, two quick low thumps "ta-dum" front and rear axle, dull and heavy, no engine, no music |
| `body_rumble_loop.mp3` | 10 s | Loopable low rumble and vibration inside a heavy truck body at highway speed, steady sub-bass road drone with slight rattling panels, no engine note, no wind gusts, no music |

## 11. Som do motor de verdade — T-220 (sem ElevenLabs)

**Não gerar motores no ElevenLabs.** A análise da T-220 (`docs/audio_t220/analise.txt`) mediu os 22 loops de motor do
ElevenLabs: **nenhum** tem a frequência de ignição certa para o giro em que o jogo os toca (a 2300 rpm um 6 cilindros
explode 116 vezes por segundo; os loops ficam em 50 Hz). O caminho agora é:

1. **Diesel procedural** (já no jogo, opção "Som do motor" em Opções > Áudio): `game/data/audio/voice_i6.tres`.
2. **Gravações reais CC0** que o Marco baixa (lista em `docs/AUDIO_FONTES.md`), recortadas por
   `python tools/cut_loops.py --list audio_src/engine/cortes.txt`. Viram `engines/rec_i6_<on|off>_<rpm>.wav`
   e substituem os `syn_` quando os 10 arquivos (ON e OFF em 700, 1000, 1400, 1900, 2500 rpm) existirem.

| Arquivo | O que é |
| --- | --- |
| `game/data/audio/engine_audio.tres` | modo padrão (`loops` / `synth` / `mix`) no PC e no celular, taxa do sintetizador, corte da mistura (300 Hz), volume |
| `game/data/audio/voice_i6.tres` | voz do 6 cil. padrão: cilindros, irregularidade, estouro, ruído, ressonâncias (grave 105 Hz, médio 520 Hz) |
| `engines/rec_<voz>_<on\|off>_<rpm>.wav` | (futuro) loops de gravação real, feitos pelo `cut_loops.py` |
| `docs/audio_t220/*.wav` | gravações do jogo na mesma rampa 700 → 2400 rpm: antes (ElevenLabs, loops T-197) × depois (sintetizador PC, leve, mistura) |

## 12. Som novo dos motores, ElevenLabs afinado pelo giro — T-404 (2026-11-14)

Pedido do Marco: recriar o som dos motores usando a API do ElevenLabs (créditos autorizados). Estes clipes **não vão para
o jogo como estão**: são a matéria-prima. O ElevenLabs não segura um giro fixo (seção 11), então cada clipe é **afinado**
por `tools/el_engine_t404.py` para a frequência exata das explosões em cada ponto de giro do jogo e vira os loops
`game/assets/audio/engines/el_<voz>_<on|off>_<rpm>.ogg`. Como ouvir e comparar: `docs/audio_t404/README.md`.

- Conta em 2026-11-14: plano **Starter**, 30.000 créditos por mês, 0 usados no começo da tarefa (renova em 2026-12-10).
- Custo medido: **10 créditos por segundo** de efeito sonoro (clipe de 10 s = 100 créditos). O contador da conta
  atualiza com até ~1 minuto de atraso.
- Guarda de gasto da tarefa: teto de 12.000 créditos e **reserva de 15.000 para as vozes dos chefes** (131 falas =
  3.018 caracteres por tomada, ou seja, quase 5 tomadas de cada fala). O gerador para sozinho antes de passar disso.
- Gerar: `python -P tools/gen_engine_t404.py --batch N` (pula o que já existe; `--list` mostra; `--saldo` só consulta).
  Os mp3 ficam em `audio_backup/t404_fontes/` (no Git, para refazer os loops sem gastar de novo) e cada geração é
  registrada em `audio_backup/t404_fontes/lotes.json`. A tabela abaixo é regravada por `--tabela`.
- Modelo `eleven_text_to_sound_v2`, `prompt_influence` 0,6, opção de loop ligada, mp3 44,1 kHz 128 kbps.
- T-414 (conferência, 2026-11-14): nenhum clipe novo. Saldo consultado: 1.900 usados de 30.000, restam 28.100 (reserva
  das vozes dos chefes intacta). Clipes gerados e **não usados** nos loops (medidos ruins): `i6t_off_a`, `i6t_off_b` (zumbido de nota só),
  `i4_off_a`, `i4_off_b` (só grave, nada acima de 250 Hz), `i4_on_a` (linha grave baixa demais), `i6_low_a`, `i6_low_b`,
  `i6_high_a`, `i6_off_a` (o afinador usa um clipe por papel: lenta, carga e pé fora; ficaram as outras versões).
  Usados: 10 de 19. Medidas e demos: `docs/audio_t404/README.md`.

<!-- T-404:LOTES -->
| Lote | Id | Duração | Créditos | Prompt |
| --- | --- | --- | --- | --- |
| 1 | i6_idle_a | 10 s | 100 | Heavy-duty Japanese cab-over cargo truck, big inline-six turbo diesel engine idling, slow lumpy diesel clatter with every combustion knock clearly audible, steady constant RPM, no revving, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 1 | i6_low_a | 10 s | 100 | Heavy-duty Japanese cab-over cargo truck, big inline-six turbo diesel engine pulling a heavy load at steady low RPM, lugging, deep chugging combustion pulses and gritty growl, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 1 | i6_high_a | 10 s | 100 | Heavy-duty Japanese cab-over cargo truck, big inline-six turbo diesel engine at steady high RPM under full power, loud rough hard-edged diesel roar with mechanical clatter, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 1 | i6_off_a | 10 s | 100 | Heavy-duty Japanese cab-over cargo truck, big inline-six turbo diesel engine coasting at medium RPM with the driver's foot off the accelerator, no load, engine spinning down on overrun, hollow muffled mechanical whirr and soft exhaust burble, quieter, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | i6_low_b | 10 s | 100 | Old heavy diesel cargo truck engine lugging slowly at very low RPM, each cylinder firing as a separate deep thump, slow heavy chug chug chug rhythm with clearly separated exhaust pulses, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | i6_high_b | 10 s | 100 | Heavy diesel cargo truck engine held at high RPM, harsh fast staccato combustion knock like a machine gun over a deep growl, rattling injectors and valve clatter, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | i6_off_b | 10 s | 100 | Heavy diesel cargo truck engine with the driver's foot off the accelerator, engine braking at medium RPM, hollow fluttering exhaust pulses, soft bub bub bub burble from the tailpipe, no combustion roar, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i6t_idle_a | 10 s | 100 | Tuned high-performance inline-six diesel truck engine with a free-flowing straight exhaust idling, sharp crisp combustion crackle, every combustion knock clearly audible, lumpy and raspy, steady constant RPM, no revving, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i6t_on_a | 10 s | 100 | Tuned high-performance inline-six diesel truck engine with a straight-through exhaust held at high RPM, hard raspy snarling bark, fast staccato combustion knock like a machine gun, aggressive, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i6t_off_a | 10 s | 100 | Tuned inline-six diesel truck engine with a straight-through exhaust, driver's foot off the accelerator, engine braking at medium RPM, hollow raspy fluttering exhaust pulses, crackly burble from the open tailpipe, no combustion roar, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | v8_idle_a | 10 s | 100 | Big displacement V8 truck engine with open headers idling, loud choppy uneven cammed lope, every exhaust pulse clearly audible, raw and metallic, steady RPM, no revving, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | v8_on_a | 10 s | 100 | Big displacement V8 truck engine with open headers held at high RPM at full throttle, loud raw hard-edged roar, fast barking exhaust pulses, crackling rasp, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | v8_off_a | 10 s | 100 | Big displacement V8 truck engine with open headers, driver's foot off the accelerator, engine braking at medium RPM, deep fluttering burble and gurgle from the headers, no roar, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i4_idle_a | 10 s | 100 | Small light-duty Japanese delivery truck, 3-liter four-cylinder diesel engine idling, light tinny diesel clatter, every combustion knock clearly audible, slightly rattly, steady constant RPM, no revving, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i4_on_a | 10 s | 100 | Small light-duty Japanese delivery truck, 3-liter four-cylinder diesel engine held at high RPM under full power, busy buzzing rattly small diesel, fast staccato combustion knock, thin and urgent, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | i4_off_a | 10 s | 100 | Small light-duty Japanese delivery truck, four-cylinder diesel engine, driver's foot off the accelerator, engine braking at medium RPM, light hollow fluttering exhaust pulses, soft burble, no combustion roar, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 4 | i6t_off_b | 10 s | 100 | Tuned inline-six diesel truck engine decelerating in gear with the throttle closed, straight-through exhaust popping and crackling softly, hollow raspy overrun burble, irregular gurgling exhaust pulses, no sustained tone, no hum, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 4 | i4_on_b | 10 s | 100 | Small four-cylinder diesel delivery truck engine revving hard near its redline, strained busy rattling roar, very fast staccato combustion knock, thin metallic buzz, constant RPM, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 4 | i4_off_b | 10 s | 100 | Small four-cylinder diesel delivery truck engine decelerating in gear with the throttle closed at high RPM, light hollow overrun burble, quick soft fluttering exhaust pulses, no hum, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 5 | v8_on_b | 8 s | 80 | Big-block V8 truck engine with open headers held at constant high RPM on a dyno at full throttle, deep thundering rhythmic exhaust pulses in a fast even beat, strong steady bass drone with one clear pitch, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 5 | v8_on_c | 8 s | 80 | Big V8 truck engine pulling a heavy trailer uphill at steady medium RPM, deep chugging V8 rumble, heavy thumping exhaust pulses clearly separated in a regular rhythm, one constant pitch, no revving, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 5 | v8_off_b | 8 s | 80 | Big V8 truck engine with open headers decelerating in gear with the throttle closed at steady medium RPM, deep hollow rhythmic burble, soft regular exhaust pulses, one constant pitch, no roar, no hum, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |

Total da T-404: **2140 créditos** em 22 gerações (10 créditos por segundo de som).
<!-- T-404:FIM -->

## 13. Som do motor de cada cabine — T-501 (2026-11-24, sem ElevenLabs)

> **T-505:** este ajuste virou **reserva**. O som de cada cabine agora vem de loops próprios recriados no ElevenLabs (seção 14).

Nenhum clipe novo, nenhum crédito, modelo Fable não usado. Cada uma das 7 cabines deriva o seu som do **som principal**
(os loops da seção 12) em tempo de execução: tom por faixa de giro, cor somada ao equalizador do escape, abafador e
ressonância, aspereza, mistura das camadas e ronco grave uma oitava abaixo (americana e plana larga). Dados:
`game/data/audio/cabsnd_<cabine>.tres` (fonte `tools/gen_t501_cab_sounds.py`); código `scripts/audio/cab_sound.gd` +
`EngineSounds` / `EngineAudio`. Quadro dos 7 perfis: `docs/audio_t501/perfis.md`; amostras para ouvir e medidas:
`docs/audio_t501/README.md`. Pacote Android: +0 MB de áudio. Desligar: `cab_sounds = false` em `data/audio/engine_audio.tres`
ou `-- --cab-sound=off`.

## 14. Motor RECRIADO para cada cabine, ElevenLabs afinado pelo giro — T-505 (2026-11-25)

> **T-506 (2026-11-25):** a cabine **não escolhe mais o som**. Todo caminhão toca o som padrão (seção 12); 5 destes conjuntos
> viraram **sons de motor para comprar** na garagem (MECÂNICA > SOM), escolhidos por caminhão: americana = **Trovão V8**,
> jac = **Seda Turbo**, flat_wide = **Estradeiro**, flat_quad = **Cano Cantor**, canter = **Marimbondo**. A **curta não entra**
> (Marco: "ficou muito estranho"): os 10 `el_cab_curta_*.ogg` ficam no projeto (nada apagado), mas não tocam e saem do pacote
> por filtro de exportação (−0,28 MB). Nenhum crédito gasto na T-506. Regras e preço: `docs/LOJA_PROPOSTA.md` 1.4.1 e `docs/DECISOES.md`.

Pedido do Marco: "pegar o som do motor padrão e a gente recriar para as outras cabines para cada um ter o seu próprio som".
O ajuste por código da T-501 (seção 13) **não** era isso: agora cada cabine tem **loops próprios**, gerados no ElevenLabs
no mesmo método da seção 12 (clipes longos de lenta, carga e pé fora, afinados pelo giro e emendados). Modelo Fable não usado.

- Conta antes de gerar (2026-11-25): plano **Starter**, 6.166 de 30.000 usados, restavam 23.834 (8.834 acima da reserva
  de 15.000 das vozes dos chefes). Renova em 2026-12-10.
- Estimativa por escrito antes de gerar: 6 cabines x (10 + 8 + 8 s) = 156 s = **1.560 créditos** (10 por segundo), ~2.200
  com refações. Teto da tarefa: 4.000. Prova primeiro (americana, 260), depois as outras 5.
- Gasto real: **1.980 créditos** em 23 gerações (18 usadas, 5 rejeitadas). Saldo depois: 8.146 usados, restam 21.854
  (6.854 acima da reserva, intacta).
- A cara chata (padrão) **não** foi gerada: ela usa os loops do som padrão da seção 12 (`el_i6_*`), agora sem ajuste por cima.
- Gerar: `python -P tools/gen_engine_t505.py --batch N` (guarda de teto e reserva; `--list`, `--saldo`, `--tabela`).
  Os mp3 (escolhidos e rejeitados) ficam em `audio_backup/t505_fontes/` com o registro `lotes.json` (coluna "Usado").
- Loops: `"$BLENDER_PY" -P tools/el_cab_t505.py` (Python do Blender, tem numpy) → `game/assets/audio/engines/el_cab_<cabine>_<on|off>_<rpm>.ogg`
  (60 arquivos, 1,65 MB, OGG 72 kbps como na T-404), relatório `game/data/audio/el_cab_t505.json`; depois
  `tools/audio_t505_compare.py` (distância entre as cabines). Ouvir: `docs/audio_t505/README.md`.
- Prompts: cada cabine descreve o caminhão e o escape dela (americana V8 de capô comprido com chaminés, japonesa alta
  6 cil. turbo moderna, curta de escape curto anasalado, plana larga de estrada redonda, plana de 4 faróis de obra com cano
  que canta, Canter 4 cil. leve de cabine de lata).

<!-- T-505:LOTES -->
| Lote | Id | Duração | Créditos | Usado | Prompt |
| --- | --- | --- | --- | --- | --- |
| 1 | americana_idle_a | 10 s | 100 | sim | American long-nose conventional semi truck, huge big-bore V8 diesel engine with tall chrome stacks idling, deep rough rumbling lope, gravelly hoarse throaty exhaust pulses, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 1 | americana_on_a | 8 s | 80 | sim | American long-nose conventional semi truck, huge big-bore V8 diesel engine with tall chrome stacks pulling a heavy trailer at steady medium-high RPM, deep hoarse growling roar, heavy thumping exhaust pulses in a regular rhythm, one constant low pitch, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 1 | americana_off_a | 8 s | 80 | sim | American long-nose conventional semi truck, huge big-bore V8 diesel engine with tall chrome stacks driver's foot off the accelerator, engine braking at medium RPM, deep gurgling hoarse burble from the tall stacks, regular rhythm, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | jac_idle_a | 10 s | 0 | sim | Modern Japanese high-roof cab-over heavy truck, refined smooth 13-liter inline-six turbo diesel engine idling, quick light clean diesel tick, tight and refined, faint turbo whistle, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | jac_on_a | 8 s | 180 | sim | Modern Japanese high-roof cab-over heavy truck, refined smooth 13-liter inline-six turbo diesel engine held at high RPM under full power, fast smooth buzzing diesel with a clean higher-pitched tone, crisp quick staccato knock, turbo whistle on top, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | jac_off_a | 8 s | 80 | sim | Modern Japanese high-roof cab-over heavy truck, refined smooth 13-liter inline-six turbo diesel engine driver's foot off the accelerator, engine braking at medium RPM, light clean fluttering exhaust pulses, soft hollow whirr, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | curta_idle_a | 10 s | 100 | sim | Short-wheelbase Japanese cab-over truck, small high-revving inline-six diesel with a short nasal exhaust pipe idling, nervous fast nasal diesel chatter, hollow honking midrange from the short pipe, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | curta_on_a | 8 s | 80 | sim | Short-wheelbase Japanese cab-over truck, small high-revving inline-six diesel with a short nasal exhaust pipe revving high at steady RPM under load, nasal honking buzzy snarl, quick sharp staccato knock, urgent, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | curta_off_a | 8 s | 80 | nao: mais escuro que o curta_off_b | Short-wheelbase Japanese cab-over truck, small high-revving inline-six diesel with a short nasal exhaust pipe driver's foot off the accelerator at medium RPM, quick nasal popping burble, fast hollow exhaust pulses, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_wide_idle_a | 10 s | 100 | sim | Wide flat-faced Japanese long-haul highway truck, big smooth low-revving inline-six diesel engine idling, deep round mellow diesel thrum, smooth even pulses, no rattle, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_wide_on_a | 8 s | 80 | nao: so grave (centro 80 Hz, nada acima de 250 Hz) | Wide flat-faced Japanese long-haul highway truck, big smooth low-revving inline-six diesel engine cruising under load at steady high RPM, deep round smooth roar, full warm bass drone with even pulses, no rasp, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_wide_off_a | 8 s | 80 | sim | Wide flat-faced Japanese long-haul highway truck, big smooth low-revving inline-six diesel engine driver's foot off the accelerator at medium RPM, soft deep round burble, smooth even exhaust pulses, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_quad_idle_a | 10 s | 100 | sim | Old 1970s Japanese flat-nose construction dump truck, worn inline-six diesel engine with a ringing steel exhaust pipe idling, rattly metallic diesel clatter, loose valve tick, tinny ringing pipe resonance, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_quad_on_a | 8 s | 80 | sim | Old 1970s Japanese flat-nose construction dump truck, worn inline-six diesel engine with a ringing steel exhaust pipe at steady high RPM under full load, harsh metallic raspy midrange growl, ringing singing exhaust pipe, mechanical clatter, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | flat_quad_off_a | 8 s | 0 | sim | Old 1970s Japanese flat-nose construction dump truck, worn inline-six diesel engine with a ringing steel exhaust pipe driver's foot off the accelerator at medium RPM, metallic hollow rattling burble, the exhaust pipe ringing, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | canter_idle_a | 10 s | 180 | sim | Small Japanese light-duty cab-over delivery truck, little 4-cylinder diesel engine under a thin tin cab idling, light buzzy whirring small diesel, thin tin cab rattle, slight hiss on top, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | canter_on_a | 8 s | 80 | sim | Small Japanese light-duty cab-over delivery truck, little 4-cylinder diesel engine under a thin tin cab revving high at steady RPM, buzzing zippy small diesel, thin tinny drone with a whine, hissy top, fast staccato knock, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 2 | canter_off_a | 8 s | 80 | nao: so grave (centro 67 Hz), como os i4_off da T-404 | Small Japanese light-duty cab-over delivery truck, little 4-cylinder diesel engine under a thin tin cab driver's foot off the accelerator at medium RPM, light whirring buzz, soft quick fluttering exhaust pulses, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | flat_wide_on_b | 8 s | 80 | sim | Wide flat-faced Japanese long-haul highway truck, big inline-six diesel engine cruising under load at steady high RPM, full round warm growl with clearly audible fast even combustion pulses, smooth mellow mid-range engine roar, no rasp, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | curta_idle_b | 10 s | 100 | nao: mais escuro (centro 134 Hz) que o curta_idle_a | Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight exhaust, idling fast and nervous, bright nasal honking exhaust tone, quick crisp combustion ticks, tinny midrange, steady constant RPM, no revving, every combustion knock clearly audible, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | curta_on_b | 8 s | 80 | nao: mais escuro (centro 245 Hz) que o curta_on_a | Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight exhaust revving high at steady RPM, nasal honking midrange snarl like a trumpet, fast sharp staccato combustion knock like a machine gun, bright and urgent, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 3 | curta_off_b | 8 s | 80 | sim | Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight exhaust, driver's foot off the accelerator at medium-high RPM, quick nasal crackling exhaust pops, fast hollow bub bub bub burble, bright, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |
| 4 | canter_off_b | 8 s | 80 | sim | Small four-cylinder diesel delivery truck engine decelerating in gear with the throttle closed at medium RPM, light buzzy overrun whirr, quick fluttering exhaust pulses, tinny cab rattle, no deep bass, no hum, constant RPM, no revving, no gear changes, real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise |

Total da T-505: **1980 créditos** em 23 gerações (10 créditos por segundo de som).
<!-- T-505:FIM -->

## Vozes dos rivais e do jogador (T-276)

Falas em japonês (11 vozes, 30 falas, 24 por voz): textos exatos, prompts de Voice Design, nomes dos arquivos e direção em
`docs/AUDIO_VOZES.md` (planilha `docs/audio_vozes.csv`). Arquivos em `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg`.
