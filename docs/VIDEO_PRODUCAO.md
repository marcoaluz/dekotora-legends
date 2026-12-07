# Produção de vídeo e fotos (T-515)

Como o jogo é gravado para o trailer, os clipes do site e as fotos. Ferramentas em `tools/cinema/` (ver o README de lá).

## 1. Ambiente (descoberta, 2026-11-27)

| Item | Resultado |
| --- | --- |
| Movie Maker do Godot 4.7.2 | **Funciona com janela** (`--write-movie X.avi --fixed-fps 60`): grava imagem (MJPEG) e áudio (PCM 16 bits, 48 kHz, estéreo) em tempo fixo, sempre sincronizados (o jogo anda 1/60 s por quadro, por mais lento que o PC desenhe). Sem janela (`--headless`) não grava imagem. |
| Placa de vídeo | AMD Radeon RX 580 (Forward+ / Ultra funcionando) |
| Memória | 16 GB (cerca de 7 GB livres); o Godot gravando usa ~4 GB. **Uma gravação por vez.** |
| Disco | D: com ~110 GB livres. 1 s de vídeo bruto 1440p ≈ 25–30 MB; 4K ≈ 49 MB. |
| ffmpeg | **Não está no PATH.** Achado em `C:\Program Files\DownloadHelper CoApp\ffmpeg.exe` (n6.0, estático, junto com `ffprobe.exe`): tem libx264, libvpx-vp9, libwebp, libopus, aac, `xfade`, `loudnorm`, `ebur128`, `overlay`. **Não tem** `drawtext` nem `subtitles/ass` (compilado sem freetype/libass). Os scripts usam esse caminho (variável `FFMPEG` troca). |
| Textos do trailer | Como o ffmpeg não escreve texto, os letreiros saem do **próprio Godot** (PNG transparente com as fontes do jogo: Saira ExtraCondensed, Barlow Semi Condensed, Share Tech Mono) e entram no vídeo com `overlay`. Fica até melhor: fonte e cor iguais às do jogo. |

## 2. Testes de resolução

| Teste | Resolução gravada | Duração | Tempo para gravar | Tamanho | Áudio | Efeitos |
| --- | --- | --- | --- | --- | --- | --- |
| Corrida noite com chuva, `--resolution 1920x1080` | **1440x810** (o `--resolution` é ignorado: `window_width_override=1440` do projeto manda) | 20 s | 2 min 59 s (11% do tempo real, com ~20 s de carregamento) | 251 MB | sim, média −14,1 dB, pico −0,5 dB, sincronizado (tempo fixo) | chuva, brilho (glow), reflexo do asfalto molhado, faróis: todos presentes |
| A mesma, com `game/override.cfg` 3840x2160 | **3840x2160** | 15 s | 5 min 56 s (4% do tempo real) | 738 MB | igual (−14,2 dB) | todos presentes; a imagem 1:1 fica macia (o FSR2 nativo do Ultra é um antisserrilhado temporal e as texturas são pensadas para o celular: o 4K não ganha detalhe) |
| Modo cinema 1280x720 (teste do roteiro) | 1280x720 | 15 s | 1 min 34 s (18%) | 155 MB | sim | todos |

**Escolha: 2560x1440 (QHD) a 60 quadros/s** como gravação bruta. Motivo: dá a cópia 1440p pedida e um 1080p bem nítido
(reduzido), grava em ~2x menos tempo e espaço que o 4K, e o 4K não mostra mais detalhe (texturas do celular + FSR2).
O tamanho é imposto por um `game/override.cfg` temporário (o `record.py` escreve antes e apaga depois, mesmo com erro;
o arquivo está no `.gitignore`). Qualidade do MJPEG 0,92.

## 3. Comandos exatos

```bash
# Git Bash, na raiz do projeto
PY="/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python"   # o python do PATH está quebrado
"$PY" -I tools/cinema/record.py tools/cinema/shots/<roteiro>.json [--res 2560x1440] [--set hud=false --suffix _semhud] [--keep] [--preview]
bash tools/cinema/record_all.sh [prefixos...] [-- opções do record.py]
"$PY" -I tools/cinema/sheet.py video/raw/<nome>.avi --every 2          # folha de contato (1 quadro a cada 2 s)
```

Por baixo, o `record.py` roda (exemplo de corrida):

```
godot --path game --write-movie video/raw/<nome>_full.avi --fixed-fps 60 --quit-after <seguranca>
      res://scenes/race/race3d.tscn -- --cinema=<roteiro.json> --opt=show_fps=false --quality=3 --route=... --climate=...
      --no-cockpit --mirror=on [--nohud] --event-seed=11 --no-intro|--intro=full [--start=M --start-speed=V]
```

e depois corta o filme nas marcas `CINEMA_MARK start/end` sem recomprimir (`ffmpeg -ss T -i full.avi -frames:v N -c copy`).

O que fica desligado em TODA gravação: contador de FPS (`--opt=show_fps=false`, não grava nas opções), modo de teste
do Marco (desligado só na memória), "Toque para pular" da abertura do duelo, câmera de dentro salva nas opções
(`--no-cockpit`), perfil real (perfil descartável `user://cinema_profile.json`). O cursor do mouse não aparece: o Movie
Maker grava só a imagem do jogo. A dica "1 TOQUE: SETA · 2 TOQUES: TROCA DE FAIXA" da contagem é do HUD do jogo e fica
nas versões COM HUD.

## 4. O que existe hoje em `site/.../a/` (81 arquivos; o que vai ser substituído mantém o MESMO nome)

| Arquivo | Bytes | Formato | Situação |
| --- | --- | --- | --- |
| `clip-lanes.mp4` / `clip-lanes.webp` | 2.291.341 / 40.558 | H.264 854x480, 13,0 s, AAC / pôster | **substituir** (HUD antigo) |
| `clip-crash.mp4` / `clip-crash.webp` | 2.101.285 / 34.626 | H.264 854x480, 11,0 s, AAC / pôster | **substituir** (HUD antigo) |
| `trailer-pt.mp4` / `trailer-en.mp4` | 3.869.038 / 3.874.376 | H.264 1280x720, 25,1 s, AAC | **substituir** depois do roteiro aprovado (C) |
| `trailer-poster.webp` | 52.740 | 1280x720 | **substituir** com o trailer |
| `play-night-1600/960.webp` | 214.846 / 100.074 | 1600x900 / 960x540 | **refazer** (mostra "FPS 75") |
| `play-day-pt-1600/960.webp`, `play-day-en-1600/960.webp` | 178.392 / 83.346, 177.398 / 82.784 | 1600x900 / 960x540 | **refazer** (contador FPS ao lado de POSIÇÃO) |
| `play-cockpit-960.webp` | 83.288 | 960x540 | **refazer** ("FPS 75") |
| `play-mobile-960.webp` | 81.612 | 960x432 (20:9) | **refazer** ("FPS 75") |
| `menu-1600/960.webp` | 159.146 / 77.856 | 1600x900 / 960x540 | **refazer** (dinheiro do modo de teste 100.024.533 ¥ e "4 de 4 etapas") |
| `freight-1600/960.webp` | 102.886 / 54.380 | 1600x900 / 960x540 | **refazer** (mercado antigo: 2 contratos, "Rival: Daigo Tanaka", sem as rotas da T-513) |
| `result-1600/960.webp` | 107.674 / 54.792 | 1600x900 / 960x540 | refazer junto (pedido do item 9) |
| `boss-day-1440.webp`, `boss-night-1440.webp`, `boss-night-960.webp` | 69.454 / 74.212 / 39.868 | 1440x810, 960x540 | manter (comparação dia/noite; sem FPS) |
| `g-cab-1600/960`, `g-int-day-1600/960`, `g-int-night-1600/960`, `g-mech-1600/960`, `g-slots-1600/960`, `g-tarp-960` | 56–139 KB | 1600x900 / 960x540 | manter (garagem atual, sem FPS); `g-cab`, `g-int-*`, `g-mech`, `g-tarp` não são usados pelo `index.html` hoje |
| `neon-cyan-1600`, `neon-pink-1600/960` | 66.792 / 66.532 / 33.600 | 1600x900 / 960x540 | manter (sem FPS); não usados pelo `index.html` hoje |
| `r-coast-*`, `r-mountain-*`, `r-viaduct-*` (13 arquivos) | 28–90 KB | 1280x720, 960x540, 736x414 | manter (cenário sem HUD/FPS); só `r-mountain-day-1280/960` e `r-viaduct-night-1280/960` são usados |
| `e-*-512.webp` (9), `p-*-512.webp` (11) | 34–108 KB | 512x640 | manter (brasões e retratos) |
| `m-boss_enka_rock.mp3`, `m-f01.mp3`, `m-f02.mp3`, `m-f12.mp3`, `m-garage_chill.mp3`, `m-menu_citypop.mp3`, `m-race_day_rock.mp3`, `m-race_night_synthwave.mp3`, `m-signature.mp3` | 197.530 a 1.401.095 | MP3 (14 s a 1:40) | **NÃO apagar** (músicas tocáveis do site: assunto da T-517; regra do Marco: no site as músicas só são mencionadas) |

Novos (T-515): `boss-truck-NN-nX.webp` (1600x900), `-960.webp` (960x540) e `-4x3.webp` (1200x900), 36 arquivos, 2,9 MB.

## 5. Músicas que o vídeo pode usar

**Todas as músicas do jogo** (declaração do Marco, T-515, 2026-11-27: "todas as músicas do jogo são minhas, pago pro Suno";
registro em `docs/LICENCAS.md`). Trailer: `f12_daichi` (opção A do roteiro). No site as músicas continuam só mencionadas.

As gravações brutas têm a música que o jogo toca na hora (inclusive as "a confirmar"); a montagem troca a trilha.

## 6. Gravações feitas (2026-11-27) e entrega ao site

Tabela completa (arquivo, o que mostra, roteiro, resolução, duração, tamanho, tempo para gravar): `video/raw/INDEX.md`
(gerada por `tools/cinema/deliver.py index`; os AVI ficam fora do Git, ~13 GB no total).

- **19 gravações brutas em 2560x1440 60 fps, sem música do jogo**: a01 noite na costa (com e sem HUD), a02 dia na montanha
  (com e sem HUD), a03 entardecer/ponte, a04 chuva no viaduto e túnel (com e sem HUD), a05 chuva na montanha/túnel, a06 cabine,
  a07/a08/a09 duelos com Daigo Tanaka, Miyuki Kanzaki e Daichi Shirogane (abertura cheia, guardiões, placas, largada),
  a10 quatro caminhões (**simulação com bots**), a11 frete r03, a12 resultado com recibo, g01 montagem na garagem,
  m01 menu (parada 24h), m02 mercado de fretes, m03 diálogo da Campanha. Tempo de gravação: 1 min 40 s a 5 min 20 s cada.
- **Nada ficou abaixo de 1440p.** O 4K não foi usado (ver seção 2).

| Arquivo novo em `a/` | Tamanho | Formato | De onde |
| --- | --- | --- | --- |
| `clip-lanes.mp4` + `.webp` | 4,3 MB / 191 KB | H.264 1280x720 30 fps, 12,5 s, AAC (som do jogo, sem música) | a01, HUD atual |
| `clip-crash.mp4` + `.webp` | 4,0 MB / 101 KB | idem, 11,5 s | a01 (batida, peças, dano no HUD) |
| `clip-build.mp4` / `.webm` + `.webp` | 7,1 / 6,6 MB / 78 KB | H.264 e VP9 1280x720, 38 s, sem legenda | g01 inteiro |
| `clip-build-loop.mp4` / `.webm` + `.webp` | 3,2 / 2,7 MB / 67 KB | 12 s, sem som (giro de 360° com o neon aceso) | g01 26–38 s |
| `play-night-1600/960.webp`, `play-cockpit-960.webp`, `menu-1600/960.webp`, `result-1600/960.webp`, `freight-1600/960.webp` | 30–200 KB | mesmos nomes e tamanhos de antes, sem FPS, HUD e nomes atuais | a01, a06, m01, a12, m02 |
| `boss-truck-NN-nX.webp` (+ `-960`, `-4x3`) | 2,9 MB os 36 | 1600x900 / 960x540 / 1200x900 | fotos dos chefes (aprovação) |

Refeitas depois (2026-11-27, com o OK do Marco): `play-day-pt/en-1600/960` (roteiro `c01_dia_costa_hud`, PT e EN),
`play-mobile-960` (controles na tela, 2400x1080 → 960x432) e `g01_montagem` regravado (zoom no giro final);
`clip-build*` gerados de novo.

Refeitos na T-522/T-525 (2026-11-30): `g01_montagem` regravado com o teto do baú corrigido (sem a mancha "colada") e o
letreiro novo **CHROME DYNASTY GARAGE**; `clip-build*` (montagem e laço) gerados de novo com
`deliver.py clips --only clip-build` e `trailer-poster.webp` com `trailer.py poster`. A gravação antiga ficou em
`video/raw/g01_montagem_antes_t522.avi`. **Continuam com o teto antigo e o letreiro "KAIDO GARAGE"**: o trailer 75 s, 15 s e
vertical (PT e EN), que usam 5 trechos do `g01`. Refazer = `trailer.py full|short|vertical` nas 2 línguas (o `g01` novo
tem o mesmo roteiro e os mesmos tempos) + QC; custo: ~1 h de máquina e ~140 MB novos no Git (6 arquivos do site).

**Refeitos na T-527 (2026-11-30, com o OK do Marco)**, depois da T-526 (teto do baú sem z-fight também na corrida, cromo
1 mm, painéis de LED da garagem sem sombra): regravadas, uma por vez, as tomadas que mostram o teto do baú ou a garagem
nos planos do trailer: `a01_noite_costa` (com e sem HUD), `a02_dia_montanha_semhud`, `a04_chuva_viaduto_tunel_semhud`,
`a09_duelo_daichi`, `a10_quatro_caminhoes`, `g01_montagem` e as fotos dos chefes (`d01_fotos_chefes`). As antigas ficaram
com `_antes_t526` (`video/raw/*_antes_t526.avi`, `video/raw/fotos_chefes_antes_t526/`). Mesmos roteiros e sementes: os
quadros repetem os de antes nos mesmos segundos (conferido lado a lado nos instantes usados). Diferenças que NÃO são do
teto: as falas do rival na legenda e o modelo dos bots no `a10` são sorteados (um dos 4 caminhões mudou). Não regravados
(não mostram o teto nem a garagem nos trechos usados): `m01` (menu, caminhão de frente baixo), `m02` (mercado),
`a07`/`a08` (abertura do duelo de frente). Trailers 75 s/15 s/vertical PT e EN e mestres 1440p montados de novo
(`trailer.py`), mestres antigos `video/work/*_antes_t526.mp4`. Site: trailers, pôster, `clip-lanes`, `clip-crash`,
`clip-build*`, `play-night-*` e as 36 fotos `boss-truck-*` (mesmos nomes; 4:3 = recorte 1200x900 a partir de x=200).
Ficam: `hero-rain` (câmera na altura da estrada, teto não aparece), `g-slots` (baú de lado, sem letreiro), `menu-*`.
Armadilha: o corte final do `record.py` falhou uma vez (ffmpeg 0xC0000142, pouca memória) com o `_full.avi` inteiro;
basta repetir o mesmo `ffmpeg -ss ... -c copy` do `record.py` e acrescentar a linha no `index.jsonl`.

### O que mudar no `index.html` (para a T-517)

- `clip-lanes` / `clip-crash`: mesmos nomes; agora 1280x720 (trocar `width="854" height="480"` por `1280`/`720`).
- Clipe de montagem: laço sem som no lugar de destaque da garagem
  `<video autoplay muted loop playsinline poster="a/clip-build-loop.webp"><source src="a/clip-build-loop.webm" type="video/webm"><source src="a/clip-build-loop.mp4" type="video/mp4"></video>`
  e a versão inteira com `controls` (`clip-build.webm`/`.mp4`, pôster `clip-build.webp`).
- Caminhões dos chefes: em cada `<article class="boss">`, uma faixa com as fotos
  `<img src="a/boss-truck-01-n1-960.webp" srcset="a/boss-truck-01-n1-960.webp 960w, a/boss-truck-01-n1.webp 1600w">`
  e legenda "Nível 1" / "Nível 2" (chefes 1 a 5); chefes 6 (Renji Kuroda) e 7 (Daichi Shirogane) só `-n1`. Recorte 4:3
  (`-4x3.webp`) para cartão pequeno. Nomes e donos conferidos com o site (iguais).
- Trailer e pôster: mesmos nomes (`trailer-pt.mp4`, `trailer-en.mp4`, `trailer-poster.webp`) depois da aprovação do roteiro.
- `m-*.mp3`: não mexidos (T-517 decide; regra: música só mencionada).

**Aplicado na T-517 (2026-11-27)**: os itens acima estão no `index.html` novo (clipes 1280x720, laço da montagem no
destaque da Garagem com a montagem inteira no mesmo quadro, fotos dos chefes com "Nível 1"/"Nível 2" e "Duelo único"
nos chefes 6 e 7, trailer 75 s / 15 s / vertical no topo). Os `m-*.mp3` saíram do site para
`site/chrome-dynasty-site-v3/musicas-fora-do-site/`. Detalhes: `docs/SITE_ANALISE_T517.md`.

## 7. Trailer (montado em 2026-11-27, roteiro aprovado)

Montagem: `"$PY" -I tools/cinema/trailer.py titles|full|short|vertical|poster|qc [--lang pt|en] [--h 1080|1440]` (planos no
topo do arquivo; letreiros PNG pelo Godot com as fontes do jogo; música `f12_daichi` 0:00–0:08,5 + 2:05–3:13 com fusão de 1 s,
som do jogo a 40% por baixo, `loudnorm` −14 LUFS / pico −1,5 dBTP). Os cortes seguem o roteiro; **não foram alinhados por
detecção automática de batida** (ajuste fino na tabela FULL, se o Marco quiser).

| Arquivo | Onde | Tamanho | Formato |
| --- | --- | --- | --- |
| `trailer-pt.mp4`, `trailer-en.mp4` (mestres) | `video/work/` (fora do Git) | 165 MB cada | 1920x1080 60 fps H.264 CRF 18 +faststart, AAC 192k, 75,0 s |
| `trailer-pt-1440.mp4`, `trailer-en-1440.mp4` | `video/work/` | 320 MB cada | 2560x1440 60 fps CRF 18 |
| `trailer-pt.mp4`, `trailer-en.mp4` (site, mesmos nomes) | `a/` | 40,2 MB cada | 1080p60, CRF 23 com teto de 5 Mbit/s |
| `trailer-pt-15s.mp4`, `trailer-en-15s.mp4` | `a/` (+ mestre em `video/work/`) | 8,2 MB cada | 15 s |
| `trailer-pt-vertical.mp4`, `trailer-en-vertical.mp4` | `a/` (+ mestre) | 11,1 MB cada | 1080x1920, 20 s |
| `trailer-poster.webp` (mesmo nome) | `a/` | 77 KB | 1280x720: caminhão herói na garagem com o logo |

QC (`trailer.py qc`): folhas `video/work/trailer-*_qc.png` (1 quadro a cada 2 s; a do PT está em `docs/capturas_t515/`).
Quadros pretos só nas cartelas de propósito (41–44 s "7 chefes. 12 fases."; fim da vertical). Volume: 75 s = −13,5 LUFS,
pico −1,5 dBFS; 15 s = −14,9 LUFS; vertical = −14,2 LUFS. Sem FPS/depuração; textos inteiros. Duração exata 75,0 / 15,0 / 20,0 s.
Pontos fracos conhecidos: letreiros do terço de baixo caem perto da legenda de fala do rival em 2 tomadas; a batida acontece
um pouco de lado; o letreiro "KAIDO GARAGE" aparece no giro da garagem (fica, decisão do Marco).

## 8. T-624 (2026-12-06): site e trailer de 30 s com o caminhão do Marco

Roteiros com `"truck": "marco"` (caminhão salvo no perfil real, Raio de Osaka: cabine jac, baú alubox, 29 peças), rivais
arrumados pelo Marco e whoosh v2. 19 gravações novas com sufixo `_t623` em `video/raw/` (as antigas ficaram), mesmas
configurações da T-608 (1920x1080; celular 2400x1080; a06/a12/m01/m02 em 2560x1440). A vitrine (s04, s06, s08, s09) foi
varrida de novo com esse caminhão: s09 = a Sakura passa rente (1,20 m) aos 48,8 s; s08 = batida de um carro roxo ao lado
no vácuo; o T30 e a foto `pass-tight` mudaram de segundo (tabelas em `deliver.py`/`trailer.py`). Site: 32 fotos e
`clip-lanes`/`clip-crash` refeitos (backup em `video/work/backup_site_t623/`), sem commit até o Marco aprovar. Trailer:
`video/work/trailer-30s-{pt,en}.mp4` (30,0 s, −14 LUFS, sem quadro preto), pôster e folhas `_qc.png`; os anteriores
ficaram `*_antes_t623.*`. Roteiro das gravações: `video/work/rec_t624.sh`.
