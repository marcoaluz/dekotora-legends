# Diagnóstico do celular (T-460, lote CELULAR-2026-11, 2026-11-18)

Só diagnóstico: nenhum código do jogo foi corrigido. A única mudança no jogo é uma **instrumentação temporária** das vozes
(linhas `VOZ`/`VOZ_T460` no logcat, só no APK de teste Android; commit `e6480229`, marcada `T-460 TEMP`; a T-461 tira).
Linhas de arquivo = commit `e6480229`. Nenhum número de celular foi inventado: o que diz "a medir no celular" depende do
aparelho do Marco.

## 0. Resumo

| # | Problema do Marco | Causa mais provável | Certeza |
| --- | --- | --- | --- |
| a1 | Vozes mudas nos DIÁLOGOS (antes/depois da fase, reação do chefe) | Dados: os ids de fala dos diálogos (`"07"`, `"19"`...) não existem nas vozes dos chefes (que só têm `intro_1`, `taunt_1`...); metade das falas nem tem id | **Confirmada** (PC e PCK exportado: 0 de 55 falas com id acham arquivo, nas 12 fases) |
| a2 | Vozes mudas na CORRIDA | No PC e no PCK exportado as vozes da corrida TOCAM (`audio=true`). Os arquivos estão todos no APK. Causa só-Android **não reproduzida**; contribuem: 6 vozes de bots sem áudio, rival só fala a até 220 m, jogador só pelo botão VOZ, fala da abertura junto com o taiko | Parcial: confirmar com o APK de teste (logcat) |
| b | Vibração sem efeito | Pulsos curtos demais (14 a 28 ms nos eventos comuns) e vibração só em batida/curva/freada; permissão e opção estão certas | Provável |
| c | Música baixa | Música da fase ~ -19 dBFS no arquivo, -4 dB no player e -1,9 dB no volume padrão (≈ -25 dBFS); motor ~ -14 dBFS a 0 dB; abaixa mais 7 dB quando alguém fala | Provável (medido nos arquivos) |
| d | Som da intro do duelo sumiu | Desde a T-380 (`e999b0c2`) a música da fase só começa no verde e a do menu é cortada: a abertura ficou só com efeitos. Antes tocava `boss_enka_rock` (chefe) / `race_night_synthwave` / `race_day_rock` | Confirmada no código e no git |
| e | Travadas e carregamento demorado | Montagem da corrida inteira num `_ready` síncrono: **14,4 s no PC** (quente) com a thread principal parada; picos de 50 a 150 ms na largada e em trechos novos | Medido no PC; celular a medir |
| f | Abertura / login | Já existem: splash → menu com assinatura sonora → Boas-vindas (Google / convidado) → cadastro em 6 passos → Campanha (T-456/T-457) | Levantado |
| g | Diálogos e avisos | 0 `AcceptDialog`/`ConfirmationDialog` nativos no jogo; 20 tipos de aviso/confirmação próprios (tabela g) | Levantado |
| h | Prêmio, mapa, fluxo da fase | `campaign_briefing.gd:314` (prêmio), `road_map.gd` + lista de cartões (mapa), fluxo na tabela h | Levantado |

**Pergunta-chave para o Marco (decide T-461):** na corrida, a **legenda** do rival aparece (nome + frase embaixo)?
Sim = o jogo decide falar e o problema é só o som; Não = o rival não está falando (distância/gatilhos/dados).

## 1. Causas por problema

### (a) Vozes: hipóteses investigadas

| Hipótese | Onde | Evidência | Veredito |
| --- | --- | --- | --- |
| Filtro de exportação tira as vozes | `game/export_presets.cfg:8-10` (`include_filter="*.json"`, `exclude_filter` só creator, `meshy_t420/truck`, addon do Google) | APK final tem 398 `.ogg.import` + 398 `.oggvorbisstr` de voz (tabela 2); índice do `assets.sparsepck` lista os mesmos 398 | **Descartada** |
| `DirAccess` em `res://` procurando `.ogg` (no APK só há `.import`/`.remap`) | `game/scripts/sim/voice_bank.gd:39-61` (lista `.tres` tirando `.remap`); áudio por `ResourceLoader.exists` em `voice_bank.gd:330-337`, não por listagem de `.ogg` | Sonda rodada DENTRO do PCK exportado do preset Android (`--main-pack`): 34 vozes, falas e arquivos achados igual ao editor | **Descartada** (no PCK); a leitura de assets do Android (Gradle + sparse PCK) só se prova no aparelho: linha `VOZ_T460 banco` |
| Áudio no APK é ponteiro do LFS / vazio | `.gitattributes` (`*.ogg` no LFS); `tools/export_apk_clean.sh` só confere ponteiros de ttf/mp3/blend | `yankii_m35_01.oggvorbisstr` no APK = 23.021 bytes, igual ao PC; 398 arquivos com média 24 KB | **Descartada** (risco futuro: o script não confere `.ogg`) |
| Diálogo antes/depois da fase e reação do chefe | `game/data/campaign/f01.tres`...`f12.tres` (`"voice": "07"`, `"19"`, `""`); toca em `game/scripts/ui/components/dialogue_box.gd:197-199` e `reaction_box.gd:123-125` (caminho vazio = sai calado) | Sonda `tools_dev/diag_voices_t460.gd`: 12 fases, 110 falas do rival, 55 com id, **0 com arquivo** (as vozes `chefe_0X` só têm `chefe_0X_intro_1.ogg` etc.) | **Confirmada** (todas as plataformas) |
| `voice_id` vazio padrão do jogador/rival | Jogador: `game/scripts/autoload/game_state.gd:631-633` (padrão `yankii_m35`); rivais: `game/data/rivals/*/rival.tres` (`chefe_01..07`, `anego_f30`, `reigi_m30`, `yankii_m35`) | Todas essas vozes têm áudio (tabela 2) | **Descartada** para jogador e rivais da campanha |
| Voz dos bots sem áudio | `voice_bank.gd:346-350` (`bot_voice` sorteia entre as 17 vozes de uso "jogador"); usado em `game/scripts/road3d/race_scene_3d.gd:545` | 5 das 17 têm 0 arquivo (`kozo_f18`, `kozo_m19`, `oyaji_f60`, `yankii_f22`, `yankii_m20`) e `fierce_f20` tem 3 de 30: ~1/3 dos bots da corrida rápida/online são mudos | **Contribui** (corrida rápida e online) |
| Barramento Vozes mudo / volume 0 | Padrão `voice_volume = 0.9` em `game/scripts/autoload/settings.gd:46`; `audio_bus.gd:146` + `:149-153` (muda o barramento se ≤ 0,001) | Pacote novo `com.gdm.chromedynasty` começa com config limpa (0,9). Só fica mudo se o Marco baixou o volume das vozes | Pouco provável; conferir em OPÇÕES > Áudio > Volume das vozes; linha `VOZ_T460 tocar ... vol= mudo=` |
| Gatilhos: 1 fala a cada 8 s, distância, chance | `game/scripts/data/voice_rules.gd:14-27` (8 s por rival, só a até 220 m de um humano, folga 0,35 s); chances em `game/data/voices/voice_rules.tres`; filtro em `game/scripts/sim/voice_director.gd:174-181` e `:153` | PC, Costa, 50 s: 5 falas (largada, liderança, batida, dano, liderança). Chefe que abre mais de 220 m = silêncio até ele voltar | **Contribui** (silêncios longos), não explica "nenhuma" |
| "Falas fortes" desligada | `settings.gd:47` (padrão ligada); `voice_bank.gd:222-237` | Desligada só tira as falas fortes do sorteio; não zera | Descartada |
| Voz do jogador | `game/scripts/road3d/voice_race.gd:156-178` | O jogador só fala ao tocar no botão VOZ (segurar = roda de 4 falas); nunca sozinho | Esperado (explicar ao Marco) |
| Fala da abertura do duelo encoberta | `voice_race.gd:206-220` (fala na fase "bands"); `game/scripts/road3d/duel_intro.gd:310-311` (taiko a -9 dB no mesmo instante) | No PC toca (`audio=true`), mas sai junto com o taiko | Pode mascarar; ouvir no celular |
| Algo só do Android (leitura de asset, driver de áudio) | `game/scripts/audio/voice_player.gd:55-90` (carrega e toca); música e efeitos usam o mesmo `ResourceLoader.exists` + `load` (`audio_bus.gd:205-213`) e tocam no celular | Não reproduzido no PC nem no PCK. APK: voz e música têm o mesmo tipo e a mesma compressão (Defl) | **Em aberto**: APK de teste com logcat (seção 5) |

### (b) Vibração

| Hipótese | Onde | Evidência | Veredito |
| --- | --- | --- | --- |
| Falta permissão VIBRATE | `game/export_presets.cfg:42` | `aapt2 dump permissions` do APK final: `android.permission.VIBRATE` presente | Descartada |
| Opção não lida na corrida | `settings.gd:35` (padrão ligada), `:194` (lê), `game/scripts/ui/options_pages.gd:55` (interruptor); `game/scripts/input/haptics.gd:17-24` lê a opção a cada pulso | Caminho certo | Descartada |
| Pulsos curtos demais | `game/scripts/road3d/race_dopamine.gd:17-21` (buzina 14 ms, raspão 22 ms, ultrapassagem 28 ms, pausa 45 ms, marco 70 ms); `touch_controls.gd:20` (clique 15 ms, desligado por padrão `settings.gd:10`) | Muitos motores de vibração de celular não mostram pulso abaixo de ~30 ms | **Provável** |
| Vibra em poucos momentos | Batida `race_feel.gd:145,150` (30-160 ms); aviso de evento `race_scene_3d.gd:366` (60 ms); curva no limite/escapando e freada forte `race_scene_3d.gd:1353,1360` | Dirigindo sem bater, quase nada passa de 30 ms | **Provável** |
| Força (amplitude) | `game/data/feel/truck_feel.tres:39-40` (`haptic_strength 1.0`, `haptic_amplitude 0.8`) → `Input.vibrate_handheld(ms, 0.8)` | Normal | Descartada |
| Celular com vibração/toque do sistema desligado ou "Não perturbe" | Configuração do Android | Não dá para ver daqui | A conferir pelo Marco |

### (c) Música baixa

| Item | Onde | Valor |
| --- | --- | --- |
| Volume padrão da música | `settings.gd:16` | 0,8 (= -1,9 dB no barramento Music) |
| Volume padrão de efeitos/motor | `settings.gd:17`; `audio_bus.gd:142-145` | 1,0 (0 dB nos barramentos SFX/Engine/UI) |
| Música da fase no player | `game/scripts/audio/race_audio.gd:27` (`MUSIC_DB = -4.0`) | -4 dB |
| Música do menu/corrida rápida | `audio_bus.gd:296` | -4 dB |
| Abaixa quando alguém fala | `voice_rules.gd:27` (`duck_db -7`), `voice_player.gd` `_process` → `AudioBus.set_duck` | -7 dB em Music e Engine |
| Abaixa no trovão (chuva) | `race_audio.gd:154` | variável, volta em ~1 s |
| Arquivos das fases (medido, RMS) | `game/assets/audio/music/f01..f12*.ogg` | -16,7 a -20,9 dBFS (média ~ -19) |
| Músicas antigas da corrida (medido) | `race_day_rock.mp3`, `race_night_synthwave.mp3` | -14,0 dBFS (≈ 5 dB mais altas que as das fases) |
| Motor do jogador (medido) | `engines/el_*_on_1900.ogg` | -13,5 a -16,3 dBFS, várias camadas somadas, 0 dB |
| Pneu na estrada (medido) | `sfx/truck/tyre_road_loop.wav` | -14,6 dBFS |
| Vozes (medido) | `voices/*/*.ogg` | -17,5 a -19,9 dBFS |
| **Conta** | | música da fase ≈ -19 -4 -1,9 ≈ **-25 dBFS** contra motor ≈ **-14 dBFS**: ~10 dB abaixo; no alto-falante do celular os graves da música somem |

### (d) Som da intro do duelo

| Momento | O que tocava | Onde |
| --- | --- | --- |
| Antes da T-380 (até `e999b0c2`) | Música da corrida desde a montagem, durante toda a abertura: chefe = `boss_enka_rock.mp3`; noite = `race_night_synthwave.mp3`; dia = `race_day_rock.mp3` | `race_scene_3d.gd:511-517` + `race_audio.gd:73` (`play_music`) |
| Hoje, Campanha | Sem música na abertura: `stop_music(0.6)` na montagem e a música da fase só no verde | `race_audio.gd:60-71` e `:131-136`; `game/scripts/data/stage_def.gd:54` (`ACTIVE_IN_RACE = true`, ligado em `e999b0c2`) |
| Hoje, efeitos da abertura | freio a ar (-5 dB), trovão dos guardiões (-15 dB), taiko no título (0 dB) e nas faixas (-9 dB), trovão do raio | `duel_intro.gd:301-313` |
| Hoje, corrida rápida (sem fase) | Ainda toca a música antiga desde a abertura | `race_audio.gd:72-73` |

Conclusão: o "som da intro" que o Marco sente falta é quase certamente a música `boss_enka_rock` (chefes) tocando por
baixo da abertura. Confirmar com ele na T-470.

### (e) Travadas e carregamentos

| Hipótese | Onde | Evidência | Veredito |
| --- | --- | --- | --- |
| Corrida montada num `_ready` só (thread principal parada) | `race_scene_3d.gd:114-470` (marcas `LoadClock.mark` em `:448-473`) | PC quente: 14,4 s até `ready_fim` + 1,2 s até o 1º quadro (tabela 3) | **Principal** (no celular deve ser bem maior: a medir) |
| `load()` síncrono durante a corrida | `voice_player.gd:65` (fala que não estava aquecida); `audio_bus.gd:205-213` (som fora de `RACE_WARM`); diálogo `dialogue_box.gd:204` (fora da corrida) | Montagem: `route_landmarks.gd:82`, `traffic_3d.gd:85`, `finish_gantry.gd:223-224`, `rail_kit.gd:24` são na montagem, não no meio da corrida | Menor |
| Shaders compilando na 1ª vez | `game/scripts/road3d/shader_warmup.gd` | PC: picos de 117 a 150 ms nos primeiros quadros da abertura; 128 ms + 67 ms aos 65 s (z ≈ 1.000 m, Viaduto) = algo novo entrando na tela | Provável (picos) |
| Texturas sem ETC2/ASTC | `game/project.godot` (`import_etc2_astc=true`) | No PCK: 553 texturas ETC2 (180 MB); 1.208 sem compressão de vídeo (21 MB, quase tudo UI); 0 ASTC; 0 S3TC/BPTC | Descartada (ETC2 ok para o modo Compatibility) |
| Chamadas de desenho | `--fps-log` | PC, Viaduto, Média: 580 a 705 (pico 1.345 na largada), 310 a 440 mil triângulos, 98 MB de texturas, 192 MB de vídeo | A medir no celular |
| Sombras e luzes | `world_env.gd:110` (sol com sombra só na Alta); `duel_stage.gd:156`; farol por caminhão `truck/truck_node.gd:130-141` (SpotLight3D na Média); `world_env.gd:155` (glow na Média) | No Compatibility cada luz extra = mais passadas por objeto; glow = tela cheia extra | Suspeito, medir na T-462 |
| APK grande | STATUS (T-447): `assets/.godot` dentro do APK | APK final 386,9 MB (475 MB descompactado; 201 MB texturas, 85 MB cenas, 57 MB áudio OGG) | Afeta instalação e leitura, não o FPS |

### (f) Fluxo de abertura atual e conta

| Passo | O que acontece | Onde |
| --- | --- | --- |
| 1 | Splash do Godot (imagem `splash.png`, fundo azul-escuro) | `game/project.godot:20-21` |
| 2 | `main.tscn`: decide cliente/servidor e vai para o menu | `game/scripts/main.gd:9-38` |
| 3 | Menu: assinatura sonora "08 B" e depois a música do menu; pátio 3D do posto | `game/scripts/ui/main_menu.gd:23-25`, `:42` |
| 4 | Primeira abertura: Boas-vindas (Entrar com Google / Jogar como convidado) | `main_menu.gd:72-74` → `game/scripts/ui/account/account_gate.gd:25-77` → `welcome_screen.gd` |
| 5 | Cadastro em 6 passos (nome, personagem, cabine, baú, cores, resumo) → Campanha | `account/onboarding_flow.gd`, `onboarding_steps.gd` |
| 5b | Quem já tinha perfil: "Agora existem contas" (Ligar ao Google / Depois) → menu | `account_gate.gd:63-75` |
| 6 | Opções > Conta: estado, Ligar/Sair, trocar nome e personagem | `account/account_options.gd:9-` |

| Sistema de conta (já existe) | Estado | Onde |
| --- | --- | --- |
| Autoload `Account` (convidado anônimo do Supabase, sessão criptografada, renovação) | Pronto (T-456) | `game/scripts/autoload/account.gd`, `scripts/account/client/*` |
| Google nativo no Android (Credential Manager) | Pronto, não testado no celular (T-457) | `scripts/account/client/google_native.gd`, `android_plugins/gdm_google_sign_in` |
| `client_config.json` dentro do APK | Sim no APK final (T-459) | `game/data/account/client_config.json` (fora do Git) |
| Servidor com conta (`--account=on`) | Pronto, DESLIGADO | `scripts/account/server_accounts.gd`, `scripts/net/server_main.gd` |
| Login obrigatório | Não (sempre dá para jogar como convidado) | `account_gate.gd` |

### (g) Diálogos, avisos, toasts e confirmações

Nenhum `AcceptDialog`, `ConfirmationDialog`, `PopupPanel` ou `FileDialog` do Godot no jogo (só 10 usos no editor de rivais,
`scripts/creator/`, que fica fora do APK). Todo aviso é próprio:

| # | Componente | Tipo | Arquivo:linha | Quando aparece |
| --- | --- | --- | --- | --- |
| 1 | `CareerConfirm` | Confirmação (placa de aço, CANCELAR/SIM) | `scripts/ui/menu/career_confirm.gd:1-84`; aberto em `main_menu.gd:236-238` (chamadas `:71` e `:221`) | NOVA CARREIRA (Diário) |
| 2 | `SafetyKey` | Tecla com tampa (2 toques) | `scripts/ui/kit/safety_key.gd:19`; `menu/driving_diary.gd:141`; `options_pages.gd:151` | NOVA CARREIRA; APAGAR PERFIL (Opções) |
| 3 | Prêmio da Campanha | Painel modal (sombra + COLETAR) | `scripts/ui/menu/campaign_briefing.gd:314-363` (chamado em `:311`) | 1ª vitória numa fase |
| 4 | Escolha do protagonista | Modal | `campaign_briefing.gd:134-148` → `components/protagonist_picker.gd` | 1ª vez na Campanha |
| 5 | `DialogueBox` | Diálogo com retrato (toque avança) | `scripts/ui/components/dialogue_box.gd`; `campaign_briefing.gd:284-298` | Antes e depois de cada fase |
| 6 | `ReactionBox` | Falas do chefe no resultado | `components/reaction_box.gd:37`; `result_screen.gd:108` | Tela de resultado contra chefe |
| 7 | Tanque vazio (economia nova) | Modal (ESPERAR / CORRIDA RÁPIDA) | `scripts/ui/eco/eco_ui.gd:59-`; `freight_market.gd:269`; `campaign_briefing.gd:277` | Só com o interruptor `combustivel` |
| 8 | Botões "em breve" (anúncio, gemas) | Botão desligado com dica | `eco_ui.gd:47-54` | Só com os interruptores `ganchos_*` |
| 9 | Aviso rápido da garagem (`flash`) | Toast | `scripts/ui/garage_screen.gd:405`; chamadas `garage_screen.gd:63,66,490,496`, `garage_presets.gd:101,106,161,178`, `garage_roof_box.gd:89,93`, `garage_deck_stack.gd:42`, `garage_sheet_more.gd:81,149`, `eco/eco_repair_sheet.gd:45`, `garage_debug.gd:55` | Comprou, salvou modelo, não cabe, reembolso |
| 10 | Avisos únicos da garagem (peças retiradas / clássicas) | Toast uma vez | `garage_screen.gd:61-66` | 1ª garagem depois da migração |
| 11 | Boas-vindas / conta | Tela + texto de estado | `account/welcome_screen.gd:70,96,100,103`; `account_gate.gd:63` | 1ª abertura |
| 12 | Cadastro | Mensagem de erro no passo | `account/onboarding_flow.gd:106,133,149` | Nome recusado etc. |
| 13 | Opções > Conta | Teclas Ligar/Sair | `account/account_options.gd:9-74` | Opções |
| 14 | Sala online | Texto de estado | `scripts/ui/lobby_screen.gd:78` | Online |
| 15 | Pausa | Menu (Continuar, Revanche, Desistir, Opções, Controles) sem confirmação | `scripts/ui/pause_menu.gd:22-57` | Pausa na corrida |
| 16 | Aviso de evento da pista | HUD + som + vibração | `scripts/ui/event_hud.gd`; `race_scene_3d.gd:358-366` | Acidente/obras à frente |
| 17 | Aviso de carga antes da largada | HUD | `scripts/ui/race_hud.gd:249-256` | Frete com carga especial |
| 18 | Peça danificada | Popup no HUD | `scripts/ui/hud/damage_segments.gd:139` | Batida |
| 19 | Dica do mapa no menu | Balão | `scripts/ui/menu/menu_map_tip.gd:11`; `main_menu.gd:86` | Menu |
| 20 | Imagem trancada na garagem | Bloco com opções | `scripts/ui/garage_gate.gd:9-26` | Pintura sem a imagem |
| - | Toast da câmera livre | Debug | `scripts/debug/freecam_overlay.gd:182` | Só depuração |

### (h) Prêmio, mapa e fluxo da fase

| Item | Onde | Como é hoje |
| --- | --- | --- |
| Tela "você ganhou um item" | `campaign_briefing.gd:314-363` (`_show_reward`) | Painel `UiTheme` (não usa o kit da T-328): título dourado, + dinheiro, + Fama, miniatura e nome de cada peça, botão COLETAR, som `record_sparkle` |
| Prêmios de chefe (pinturas, 2ª vitória) | `game_state.gd:154`, `:1645-1681` (`BossRewards`) | Entregues direto; a tela do fim mostra "Peça exclusiva na garagem" |
| Mapa da Campanha | `scripts/ui/components/road_map.gd` (`setup` `:68`; toque `:115-120` só alterna zoom Japão ↔ Kantō) | Mapa de relevo com trechos, VOCÊ e o chefe |
| Seleção de fase | `campaign_briefing.gd:150-235` (lista rolável de `StageCard`, `components/stage_card.gd`), `select_stage` `:257-270` | 12 cartões à direita; tocar escolhe e remonta a tela |
| Fluxo | `main_menu.gd:191-197` → `campaign_briefing.gd` (`build` `:46`) → CORRER `press_race` `:273-281` → `DialogueBox` intro → `game_state.gd:1622` `start_stage` → `SceneFader.go` race3d → abertura do duelo 8,9 s + contagem 3 s → corrida → resultado (`ReactionBox`) → menu → Campanha `_outro` `:300-312` (diálogo de depois) → prêmio da 1ª vitória | |

## 2. Arquivos de voz: projeto x APK

Método: `unzip -l` do `builds/chrome-dynasty-final-2026-11-17-gdm.apk` (Gradle: arquivos soltos em `assets/` + índice
`assets/assets.sparsepck`, lido com um leitor de PCK v4 em Python); e sonda `diag_voices_t460.gd` rodando dentro de um PCK
exportado do preset Android (`--export-pack "Android"` + `--main-pack`). "Falas" = falas que a voz pode dizer (banco + próprias).

| Voz | Uso | Quem usa | `.ogg` no projeto | No APK (`.import` / áudio importado) | No índice do PCK | Falas com áudio / falas da voz |
| --- | --- | --- | --- | --- | --- | --- |
| yankii_m35 | jogador | jogador (padrão), rival Viaduto, bots | 24 | 24 / 24 | 24 | 24 / 30 |
| anego_f30 | jogador | rival Costa, bots | 24 | 24 / 24 | 24 | 24 / 30 |
| reigi_m30 | jogador | rival Montanha, bots | 24 | 24 / 24 | 24 | 24 / 30 |
| aniki_m40 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| boss_m50 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| cool_f30 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| gentle_f18 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| leader_m35 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| oyaji_m60 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| reigi_f32 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| rookie_m18 | jogador | bots | 24 | 24 / 24 | 24 | 24 / 30 |
| fierce_f20 | jogador | bots | 3 | 3 / 3 | 3 | **3 / 30** |
| kozo_f18 | jogador | bots | 0 | 0 | 0 | **0 / 30** |
| kozo_m19 | jogador | bots | 0 | 0 | 0 | **0 / 30** |
| oyaji_f60 | jogador | bots | 0 | 0 | 0 | **0 / 30** |
| yankii_f22 | jogador | bots | 0 | 0 | 0 | **0 / 30** |
| yankii_m20 | jogador | bots | 0 | 0 | 0 | **0 / 30** |
| chefe_01 | chefe | Daigo Tanaka (f01, f06) | 19 | 19 / 19 | 19 | 19 / 49 (as 19 próprias) |
| chefe_02 | chefe | Reika Nakamura (f02, f08) | 19 | 19 / 19 | 19 | 19 / 49 |
| chefe_03 | chefe | Takeshi Mori (f03, f07) | 19 | 19 / 19 | 19 | 19 / 49 |
| chefe_04 | chefe | Ren Kurogane (f04, f09) | 19 | 19 / 19 | 19 | 19 / 49 |
| chefe_05 | chefe | Miyuki Kanzaki (f05, f10) | 19 | 19 / 19 | 19 | 19 / 49 |
| chefe_06 | chefe | Renji Kuroda (f11) | 18 | 18 / 18 | 18 | 18 / 48 |
| chefe_07 | chefe | Daichi Shirogane (f12) | 18 | 18 / 18 | 18 | 18 / 48 |
| rival_01 a rival_10 | rival | ninguém (rascunhos, `status = "aguardando"`) | 0 cada | 0 | 0 | 0 / 30 cada |
| **Total** | | | **398** | **398 / 398** | **398** | |

Os chefes só falam as falas próprias na corrida (`voice_bank.gd:227-232`), e todas têm áudio. As 30 do banco ficam de reserva
e não têm arquivo na voz do chefe: é isso que os diálogos da Campanha pedem (seção 1a).

Diálogos da Campanha (sonda, igual no PC e no PCK exportado):

| Fase | Chefe (voz) | Falas do rival nos diálogos | Com id de fala | Com arquivo |
| --- | --- | --- | --- | --- |
| f01 | Daigo (chefe_01) | 9 | 6 (07, 19, 20, 19, 25, 16) | 0 |
| f02 | Reika Nakamura (chefe_02) | 9 | 5 | 0 |
| f03 | Takeshi (chefe_03) | 9 | 4 | 0 |
| f04 | Ren (chefe_04) | 9 | 5 | 0 |
| f05 | Miyuki (chefe_05) | 9 | 3 | 0 |
| f06 | Daigo (chefe_01) | 9 | 5 | 0 |
| f07 | Takeshi (chefe_03) | 9 | 4 | 0 |
| f08 | Reika Nakamura (chefe_02) | 9 | 5 | 0 |
| f09 | Ren (chefe_04) | 9 | 5 | 0 |
| f10 | Miyuki (chefe_05) | 9 | 3 | 0 |
| f11 | Renji (chefe_06) | 9 | 3 | 0 |
| f12 | Daichi (chefe_07) | 11 | 7 | 0 |
| **Total** | | **110** | **55** (55 / 110 sem id nenhum) | **0** |

## 3. Tempos e picos

PC = Windows 10, Radeon RX 580, modo Compatibility, qualidade Média, sem vida do cenário, sem chuva, janela 1280×576
(imitando o celular). Ferramenta: `bash tools/measure_t445.sh campaign|garage` e corrida com `--fps-log`.

| Etapa | Medido no PC (1ª rodada, cache frio) | Medido no PC (quente) | Celular |
| --- | --- | --- | --- |
| Abrir o jogo → 1º quadro do menu | 15,9 s | 6,9 s (6,87 e 6,85 s) | a medir no celular |
| Menu → Campanha (1º quadro da tela) | 4,5 s | 0,85 s | a medir no celular |
| CORRER → diálogo | 0,29 s | 0,20 s | a medir no celular |
| Diálogo → corrida montada (1º quadro da abertura) | 21,1 s | 15,6 s | a medir no celular |
| Preparar a abertura | 0,54 s | 0,40 s | a medir no celular |
| Corrida → resultado | 0,45 s | 0,41 s | a medir no celular |
| Resultado → menu | 2,1 s | 2,0 s | a medir no celular |
| Menu → garagem (até a garagem aparecer) | - | 8,8 s (o carregamento aparece em 81 ms) | a medir no celular |
| Garagem → menu | - | 2,0 s | a medir no celular |

Montagem da corrida por etapa (PC quente, `LOAD_T208`, rota da f01):

| Etapa | ms | Etapa | ms |
| --- | --- | --- | --- |
| céu e estrada | 1.436 | beira da estrada | 1.982 |
| ponte e mobília | 519 | pessoas e ambiente | 1.502 |
| placas (kit) | 815 | cenário (fim) | 160 |
| eventos, pedágio, túnel | 550 | vida, efeitos, trânsito | 127 |
| ferrovia | 1.946 | caminhão do jogador | 411 |
| viaduto | 258 | caminhão do rival | 1.924 |
| cenário distante (scenic) | 1.212 | câmera, HUD, toque | 230 |
| cidade | 58 | áudio | 345 |
| postes | 57 | abertura montada | 530 |
| **até `ready_fim`** | **14.396** | **até o 1º quadro** | **15.589** |

Corrida no PC (Viaduto, Média, 75 s com piloto automático):

| Medida | Medido no PC | Celular |
| --- | --- | --- |
| FPS médio | 46 a 50 | a medir no celular |
| Chamadas de desenho | 580 a 705 (pico 1.345 na largada) | a medir no celular |
| Triângulos | 310 a 440 mil | a medir no celular |
| Texturas / vídeo | 98 MB / 192 MB | a medir no celular |
| Quadros acima de 50 ms | 117 a 150 ms nos primeiros quadros; depois 54 ms (22,9 s), 50 ms (39,1 s), 128 + 67 ms (65 s, z ≈ 1.000 m), 63 ms (69,8 s) | a medir no celular |

### Roteiro de medição no celular (Marco)

Base: `docs/MEDICAO_CELULAR.md` (instalação, medidor e as 6 corridas). Para este lote:

| Passo | O que fazer | O que mandar |
| --- | --- | --- |
| 1 | Instalar o APK de teste da seção 5 (é o pacote `com.gdm.chromedynasty`, igual ao final: o save continua) | - |
| 2 | Cabo ligado, no PC: `D:\DEV\android-tools\sdk\platform-tools\adb.exe logcat -c` e depois `adb.exe logcat -s godot > builds\logcat_t460.txt` (deixe rodando) | - |
| 3 | Cronometrar no celular (relógio do celular ou do PC): abrir o jogo até o menu; menu → garagem; menu → Campanha → CORRER → fim do diálogo → abertura do duelo começar | os 4 tempos |
| 4 | OPÇÕES > Avançado > Medidor de desempenho: ligar; jogar a fase f01 até o fim | o relatório copiado (colar no WhatsApp) |
| 5 | Durante a fase: tocar no botão VOZ 3 vezes e reparar se a legenda do rival aparece | "legenda aparece? sim/não" |
| 6 | Parar o logcat (Ctrl+C) e mandar `builds\logcat_t460.txt` | o arquivo (tem as linhas `LOAD_T208`, `VOZ`, `VOZ_T460`, `PERF_T289`) |
| 7 | OPÇÕES > Áudio: anotar Volume das vozes, Música, Efeitos e se "Falas fortes" está ligada; OPÇÕES > Controles: Vibração do celular ligada? | os valores |

## 4. O que vai mudar (tarefas seguintes)

| Problema | Causa (resumo) | Tarefa | O que a tarefa muda (proposta) |
| --- | --- | --- | --- |
| a1 Diálogos mudos | ids `"07"`/`"19"` nos `f*.tres` não existem nas vozes `chefe_0X`; metade das falas sem id | **T-461** | Ligar cada fala do diálogo a uma fala própria do chefe que existe (ou gravar falas de diálogo); sonda `diag_voices_t460.gd` como teste (0 → todas) |
| a2 Vozes na corrida | Não reproduzido; bots com voz sem áudio; 220 m; abertura junto do taiko | **T-461** | Ler o logcat do APK de teste; tirar do sorteio dos bots as 6 vozes sem áudio (ou gravar); afastar a fala da abertura do taiko; tirar a instrumentação `T-460 TEMP`; conferir `.ogg` no `export_apk_clean.sh` |
| e Carregamento e travadas | Corrida inteira num `_ready` (14,4 s no PC); picos de shader | **T-462** | Montar por partes entre quadros/threads, aquecer o que dá pico, medir no celular com o roteiro acima; avaliar luzes/glow na Média e o tamanho do APK |
| c Música baixa | Música ~10 dB abaixo do motor | **T-463** | Subir a música da fase (ganho e/ou normalizar os .ogg), rever o ducking; Marco decide o nível ouvindo no celular |
| b Vibração | Pulsos de 14-28 ms; poucos eventos | **T-464** | Mínimo de ~40-60 ms, mais eventos, botão "Testar vibração" nas Opções; conferir a config do aparelho |
| Auto acelerar (pedido do Marco) | Não existe opção hoje; acelerador em `scripts/input/local_input.gd:45` | **T-465** | Opção em Settings/Opções + acelerador automático no `LocalInput` (freio continua manual); decisão de design com o Marco |
| g Diálogos e avisos | 20 tipos próprios, estilos misturados (kit e `UiTheme`) | **T-466** | Padronizar pelo kit a partir da tabela g (Marco escolhe quais) |
| h Prêmio | `_show_reward` em painel simples | **T-467** | Tela de prêmio nova no kit (`campaign_briefing.gd:314-363`) |
| f Login / iniciar | Fluxo da T-456/T-457 já existe; abertura de 6,9 s no PC | **T-468** | Ajustar splash → Boas-vindas → menu conforme o Marco pedir; testar Google nativo no celular |
| h Mapa | `road_map.gd` só alterna zoom; escolha na lista de cartões | **T-469** | Mapa com escolha de fase direto nele (conforme pedido) |
| d Intro do duelo | Sem música na abertura desde a T-380 | **T-470** | Voltar uma música por baixo da abertura (ex.: `boss_enka_rock` nos chefes) até o verde; Marco confirma qual |

## 5. APK de teste

| Item | Valor |
| --- | --- |
| Arquivo | `builds/chrome-dynasty-teste-2026-11-18-t460.apk` (fora do Git), 386.862.481 bytes, SHA-256 `7ad4ac194183f6720d31db8719b0b86635b3187210fe1eaa17bfa6572097c839` |
| Pacote / assinatura | `com.gdm.chromedynasty`, Min 26 / Target 36, arm64, chave de debug SHA-1 `1D:CB:6A:65:...:67:06` (a mesma do APK final: instala por cima e mantém o save), protocolo 35, plugin do Google e `client_config.json` dentro, 0 `sb_secret_` |
| Commit | `e6480229` (instrumentação temporária); sem as mudanças não commitadas da T-473 que estavam no disco |
| Vozes dentro | 398 arquivos de voz (igual ao APK final); os 4 scripts instrumentados mudaram de tamanho no APK (conferido) |
| Cópia limpa | `D:/DEV/tmp_claude/apk_t460_e6480229` (vários GB, como as das T-457/T-459; apagar com o OK do Marco) e o PCK de simulação `D:/DEV/tmp_claude/t460/android_sim.pck` (386 MB) |
| O que tem a mais | Linhas no logcat (só Android + build de debug): `VOZ_T460 banco ...` (quantas falas/vozes o celular achou), `VOZ t=... audio=true/false` (cada fala da corrida), `VOZ_T460 tocar ... vol= mudo= master=` (barramento), `VOZ_T460 dialogo voz= fala= arquivo=` (falas dos diálogos) |
| Como ler | `adb.exe logcat -s godot` (seção 3, passo 2) |

## 6. Métodos

| O quê | Como |
| --- | --- |
| Conteúdo do APK | `unzip -l` / `unzip -v` do APK final; leitor de PCK v4 (Python, script no scratch) para o `assets.sparsepck` |
| Permissões | `aapt2 dump permissions` |
| PCK exportado | `godot --headless --path game --export-pack "Android" D:/DEV/tmp_claude/t460/android_sim.pck` (386 MB, sem ERROR) + `--main-pack` com a sonda e com uma corrida (`--voice-log`: `audio=true`) |
| Vozes na corrida (PC) | `--goto=res://scenes/race/race3d.tscn --route=kanto_1_coast --autoplay --voice-log` |
| Níveis de áudio | Python do Blender (`aud` + numpy): RMS e pico de música, vozes e motor |
| Tempos | `tools/measure_t445.sh` (2 rodadas) e corrida com `--fps-log` |

## 7. Correção das vozes (T-461)

| Causa (seção 1a) | O que mudou | Onde |
| --- | --- | --- |
| a1 Diálogos mudos (ids do banco nas vozes de chefe) | Cada fala do rival nos diálogos (intro, fim, reação) aponta para uma fala PRÓPRIA do chefe com arquivo, escolhida pelo momento (abertura/provocação/vitória/derrota; revanche e chefe final usam as falas `rematch_`/`final_`). Gravado nos `f01..f12.tres` por `tools_dev/fill_campaign_voices_t461.gd`; se o editor de fases trocar o rival, `CampaignVoice` escolhe na hora pela emoção. **110 de 110** falas tocam (antes 0 de 55) | `scripts/data/campaign_voice.gd`, `dialogue_box.gd`, `reaction_box.gd` |
| a2 Bots com voz sem áudio | Bots e lista do jogador só usam vozes com TODAS as falas geradas (`VoiceReady`, pelos dados `audio_durations`, porque o servidor exporta sem `assets/audio/*`). Protocolo 36 | `scripts/sim/voice_ready.gd`, `voice_bank.gd` (`bot_voice`), `net/room.gd`, `net/server_main.gd` |
| a2 Chefe a mais de 220 m fica mudo | Duelo 1 contra 1: o rival fala até 700 m (rádio) | `voice_rules.gd` (`duel_range_m`), `voice_director.gd` |
| a2 Fala da abertura junto do taiko | Quando o rival fala na entrada das faixas, o 2º taiko não toca | `duel_intro.gd` (`voice_line`), `race_scene_3d.gd` |
| e Leitura síncrona da fala | `VoiceCache` (filho do AudioBus): a tela de carregamento já lê em segundo plano a voz do jogador e a do rival; a Campanha lê a voz do chefe ao abrir; a corrida e os diálogos pegam da memória | `scripts/audio/voice_cache.gd`, `scene_fader.gd`, `load_plan.gd`, `campaign_briefing.gd` |
| Instrumentação `T-460 TEMP` | Retirada. No lugar: `VOZ_T461 onde= quem= voz= fala= arquivo= achou= tocou=` (+ barramento), só com `--voice-log`, a tag `voice_log` ou build de debug no Android | `scripts/audio/voice_log.gd` |
| `export_apk_clean.sh` não conferia `.ogg` | Confere `.ogg`/`.wav` como ponteiro do LFS | `tools/export_apk_clean.sh` |

Vozes que faltam gerar: `docs/VOZES_FALTANDO.md` (6 vozes, 141 falas). Causa só-Android: continua não reproduzida no PC;
o logcat com `VOZ_T461` mostra cada tentativa (achou/tocou/volume do barramento) no APK de teste.

## 8. Desempenho (T-462)

PC = o mesmo da seção 3 (Windows 10, i3-8100 + Radeon RX 580), modo Compatibility, qualidade Média, sem vida do cenário,
sem chuva, janela 1280×576. "Antes hoje" = o código de antes da T-462 (commit `33bf3980`) medido no mesmo dia e no mesmo
PC, porque o PC mudou muito de um dia para o outro (a T-460 mediu com outro processo pesado rodando). Celular: **a medir
pelo Marco** (roteiro abaixo); nenhum número de celular aqui.

### O que mudou

| Item do pedido | O que foi feito | Onde |
| --- | --- | --- |
| 1 Aquecer shaders na tela | O `ShaderWarmup` (T-362, 963 tipos de malha na corrida) roda atrás da tela de carregamento em lotes grandes, antes da abertura aparecer; menu (1ª abertura) e garagem também aquecem atrás da tela (1 passada) | `road3d/shader_warmup.gd` (`load_mode`, `warm_behind_screen`), `race_scene_3d.gd`, `ui/main_menu.gd`, `ui/garage_screen.gd` |
| 2 Pool de objetos | Faíscas, pedaços, clarões, fumaça do motor e da freada, pisca-alerta, fumaça e triângulo do carro acidentado feitos na montagem e reaproveitados; o trânsito já era fixo (T-183) | `road3d/node_pool.gd`, `truck/fx_3d.gd`, `road3d/brake_fx.gd`, `road3d/wreck_fx.gd` |
| 3 Sem `load()` na corrida | Vozes de todos os caminhões lidas em segundo plano na montagem (antes só jogador e rival: bots da corrida rápida liam na hora); contadores `AudioBus.sync_loads` / `VoiceCache.sync_loads`; teste que corre 10 s e exige 0 e que falha com `load()` novo no código da corrida | `race_scene_3d.gd` (`_setup_voices`), `autoload/audio_bus.gd`, `tests/test_perf_t462.gd` |
| 4 Montagem em etapas | `_ready` da corrida = 18 etapas (`StagedBuild`), uma por quadro com a tela animando e progresso real; geometria da estrada, da outra pista e do terreno numa thread (malha idêntica, conferida por hash); online/testes/servidor/capturas montam de uma vez como antes | `ui/loading/staged_build.gd`, `road3d/build_threads.gd`, `road_mesh.gd`, `opposite_road_3d.gd`, `terrain_patch.gd`, `scene_fader.gd` |
| 5 Texturas ETC2/ASTC | Conferido, **nada mudado**: as texturas grandes do cenário, caminhões, murais e guardiões já são VRAM (ETC2) com mipmaps (182 MB de fonte); UI em 2D sem compressão de vídeo de propósito (pixel art, 35 MB lossy + 24 MB lossless); as 485 texturas lossless do 3D somam só 1,1 MB de fonte | `assets/**/*.import` |
| 6 Chamadas de desenho, luzes, sombras | Conferido, **nada mudado** (mudaria a aparência): na Média o sol não tem sombra (só na Alta, 2 cortes, 90 m), farol `SpotLight3D` por caminhão só à noite, luz do pedágio e do túnel, glow ligado. Propostas para o Marco decidir abaixo | `world_env.gd`, `truck/truck_node.gd` |

### Antes / depois

| Medida | Antes (T-460, 18/11) | Antes hoje (`33bf3980`) | Depois (T-462) | Celular |
| --- | --- | --- | --- | --- |
| Diálogo → corrida pronta (tela fecha) | 15,6 s | 8,46 s e 7,66 s | 7,22 s e 6,82 s | a medir no celular |
| Diálogo → abertura do duelo começa | — | 8,94 s e 7,99 s | 7,36 s e 6,96 s | a medir no celular |
| Etapa "céu e estrada" | 1.436 ms | 1.192 e 1.206 ms | 192 e 183 ms (thread) | a medir no celular |
| Etapa "cenário distante" + "pessoas e ambiente" | 2.714 ms | 2.084 e 2.185 ms | 1.109 e 1.070 ms (terreno e outra pista em thread) | a medir no celular |
| 1º quadro da corrida (render) | 1,2 s | 0,75 a 1,5 s, na frente da abertura | dentro da tela de carregamento (0,6 s) + aquecimento 0,7 s | a medir no celular |
| Picos > 50 ms na abertura visível | 117 a 150 ms | 8 a 10 picos, até 145 ms | 1 pico de 51–53 ms (no fim do esmaecer) | a medir no celular |
| Picos > 50 ms na corrida (Viaduto, ~75 s) | 54, 50, 128+67, 63 ms | 0 | 0 | a medir no celular |
| FPS médio na corrida (Viaduto) | 46 a 50 | 55,6 a 69,3 | 56,7 a 69,2 (igual) | a medir no celular |
| Chamadas de desenho (Viaduto) | 580 a 705 (pico 1.345) | 599 a 668 (pico 996) | 603 a 674 (pico 929) — igual, nada mudou no cenário | a medir no celular |
| Triângulos / texturas | 310–440 mil / 98 MB | 463–530 mil / 85,4 MB | 464–525 mil / 85,4 MB (igual) | a medir no celular |
| Abrir o jogo → tela fecha no menu | 6,9 s (sem a tela) | 6,46 e 6,56 s | 6,65 e 6,93 s (+0,2–0,4 s: aquecimento do menu atrás da tela) | a medir no celular |
| Menu → garagem (tela fecha) | 8,8 s | 3,34 s | 3,50 s (+0,16 s: aquecimento atrás da tela) | a medir no celular |
| Peso do APK | 386.862.481 bytes (APK T-460) | — | sem mudança de asset nem de import (+~40 KB de scripts): a confirmar no APK novo | — |

Meta: **sem pico acima de 50 ms na corrida no PC = cumprida** (0 picos; o único que sobra, 51–53 ms, é no esmaecer da tela,
antes do verde). **Load 30% mais rápido que o medido (14,4/15,6 s) = cumprida** (6,8–7,2 s, −54%). Contra o "antes hoje"
no mesmo PC o ganho é de 11 a 19% (7,66–8,46 → 6,82–7,22 s) e a abertura do duelo passou a começar lisa. No celular o
ganho das threads deve ser maior (8 núcleos, GDScript mais lento) e o aquecimento atrás da tela é o que mais conta na
1ª corrida (sem cache de shader): **a confirmar pelo Marco**.

### Propostas que mudam a aparência (NÃO feitas; decisão do Marco)

| Proposta | Ganho esperado | O que muda na tela |
| --- | --- | --- |
| (a) Na Média, sem a luz de farol (`SpotLight3D`) do RIVAL à noite | No Compatibility cada luz extra é mais uma passada em cada objeto que ela toca (a 70 m) | O farol do rival continua aceso; só não ilumina o asfalto à frente dele |
| (b) Na Média, sem o glow | Uma passada de tela cheia a menos por quadro | Luzes e neon sem halo (fica mais "chapado") |
| (c) Próximo passo de carregamento (sem mudar a aparência): ferrovia, beira da estrada e cidade na thread | ~1 s a menos no PC | Nada (mesma malha) |

### Roteiro de medição no celular (Marco)

Base: `docs/MEDICAO_CELULAR.md` (instalação, medidor de desempenho e as 6 corridas). Com o APK novo:

| Passo | O que fazer | O que mandar |
| --- | --- | --- |
| 1 | Depois de instalar, abrir o jogo **2 vezes** (a 1ª monta o cache de gráficos do celular): cronometrar do toque no ícone até o menu aparecer, nas duas | os 2 tempos |
| 2 | Menu → GARAGEM: cronometrar até a garagem aparecer | o tempo |
| 3 | Campanha → CORRER → passar o diálogo: cronometrar do último toque até a abertura do duelo começar. Reparar: a tela de carregamento anima o tempo todo? A abertura começa sem engasgar? | o tempo + sim/não |
| 4 | OPÇÕES > Avançado > Medidor de desempenho: ligar; jogar a fase f01 até o fim, depois o Viaduto (Trecho 2) na Média | os relatórios (quadros > 50 ms e o "1% pior") |
| 5 | Numa corrida, bater de propósito 3 ou 4 vezes (faíscas e pedaços) e frear forte | travou na batida? sim/não |
| 6 | Opcional (com cabo): `adb logcat -s godot` durante o passo 3 e mandar as linhas `LOAD_T208` e `AQUECIMENTO_T362` | o arquivo |
