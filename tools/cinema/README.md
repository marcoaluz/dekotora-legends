# Modo cinema (T-515): gravar o jogo para trailer, site e fotos

O modo cinema grava o jogo de verdade (mesmas regras, mesmo visual) com câmeras de cinema e um piloto automático.
Cada **tomada** é um arquivo JSON em `tools/cinema/shots/`. O Marco pode abrir no Bloco de Notas e mudar números,
câmeras e eventos sem mexer em código.

- Só funciona em build de **depuração** (`godot --path game`). O pacote de release (APK, .exe, servidor) não tem o
  código (`game/scripts/cinema/` está no `exclude_filter` dos 3 presets) e `CinemaHook` só abre com `OS.is_debug_build()`.
- O perfil usado é descartável (`user://cinema_profile.json`); o perfil e as opções do Marco não mudam.
- Sem contador de FPS, sem "Toque para pular", sem modo de teste, sem cursor (o Movie Maker grava só a imagem do jogo).

## Gravar

```bash
# Git Bash, na raiz do projeto
PY="/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python"
"$PY" -I tools/cinema/record.py tools/cinema/shots/a01_noite_costa.json            # 2560x1440, 60 quadros/s
"$PY" -I tools/cinema/record.py tools/cinema/shots/a01_noite_costa.json --set hud=false --suffix _semhud
"$PY" -I tools/cinema/record.py tools/cinema/shots/a02_dia_montanha.json --set lang='"en"' --suffix _en
bash tools/cinema/record_all.sh a01 a02 a07            # várias, uma depois da outra (prefixo do nome)
"$PY" -I tools/cinema/sheet.py video/raw/a01_noite_costa.avi --every 2   # folha de contato para conferir
```

Saída em `video/raw/` (fora do Git): `<nome>.avi` (MJPEG + áudio PCM, cortado nas marcas), `<nome>.log` e uma linha em
`video/raw/index.jsonl`. A tabela para leitura está em `video/raw/INDEX.md`.

## Chaves do roteiro (JSON)

| Chave | O que faz | Exemplo |
| --- | --- | --- |
| `scene` | `race` (corrida), `garage`, `menu` | `"race"` |
| `route` | trecho | `"kanto_1_coast"`, `"kanto_2_viaduct"`, `"kanto_3_mountain"` |
| `climate` | hora/clima | `night`, `night_rain`, `day`, `dusk`, `day_rain`, `dusk_rain` |
| `truck` | caminhão do jogador | `"marco"` (T-623: o caminhão salvo no perfil real do Marco, só lido; padrão dos roteiros desde a T-624), `"hero"` (o do clipe da garagem), `"boss_punk:2"` (nível 2 de um rival), `"factory"`, `"keep"` |
| `stage` | fase da Campanha (duelo de chefe) | `"f01"` (use junto `"intro": "full"` e o `route` da fase) |
| `quick` | corrida rápida (1 + 3 bots) | `true` |
| `intro` | abertura do duelo | `none`, `short`, `full` |
| `hud` | com ou sem HUD | `true` / `false` |
| `mirror` | retrovisor no HUD | `true` |
| `start_m`, `start_speed` | começar no metro X a Y m/s (pula a largada) | `1400`, `24` |
| `event_seed`, `seed` | sementes fixas (acidentes/obras e piloto): mesma gravação toda vez | `11`, `7` |
| `start` | onde a gravação começa: `go` (luz verde) ou `open` (primeiro quadro) | `"go"` |
| `pre_s` | segundos ANTES da largada que ficam no vídeo (contagem) | `2.0` |
| `duration_s` | duração da tomada (s) | `30` |
| `lang` | idioma da interface | `"pt-BR"`, `"en"` |
| `res` | resolução (padrão 2560x1440) | `"1920x1080"` |
| `args` | flags extras do jogo | `["--strike-at=4.5"]` (raio aos 4,5 s) |
| `ff_s` | T-606 vitrine: corre a corrida REAL mais rápido que o tempo até este segundo antes de gravar (mesmos quadros de 1/60 s) | `21.4` |
| `find`, `scan` | T-606 vitrine: tipo de momento procurado (`rente`, `encostao`, `batida`, `duelo`, `tunel`) e `true` = varre a corrida inteira, anota os momentos e fecha (quem usa é o `tools_dev/showcase_t606.gd`) | `"rente"`, `true` |
| `out` | T-606: arquivo onde a varredura grava os momentos | caminho absoluto |

### Câmeras (`cameras`: lista `{"at": segundo, "cam": tipo, ...}`)

`chase` (a câmera do jogo), `cockpit` (dentro da cabine), `side_low` (baixa de lado), `front_low` (frontal baixa),
`tele_rear` (teleobjetiva de trás), `crane` (grua subindo), `rival` (por cima do ombro, olhando o rival), `overtake`
(entre os dois na ultrapassagem), `drone` (alta, seguindo), `orbit` (volta lenta em torno), `roadside` (parada na beira
da estrada: o caminhão passa; `ahead`, `off`, `h`), `hero` (bem perto da frente do caminhão).
Opções: `"side": 1` (direita) ou `-1` (esquerda), `"blend": 1.0` (segundos de transição suave; 0 = corte), `"fov": 40`.

### Eventos da corrida (`events`: `{"at": segundo, "do": ...}`)

`horn` (buzina, `dur`), `passing` (farol alto, `dur`), `lane` (`"to": "left"|"right"|"1"|"2"|"3"`), `crash` (põe um carro
lento `ahead_m` metros à frente e segue reto por `dur` segundos: batida com faísca, fumaça e peça caindo), `brake`
(`dur`, `force`), `full` (acelerador no fundo, reto), `lift` (alivia), `rival_ahead` (rival `gap_m` à frente: vácuo).

### Eventos da garagem e do menu

Garagem: `tab`, `sub`, `cab`, `body`, `paint`, `slot`, `preview`, `buy` (as mesmas funções dos botões), `view`, `night`,
`ui`, `spin` (câmera girando, graus/s), `zoom`, `wheels`, e para as fotos `truck`, `frame`, `photo`, `check`.
Menu: `focus` (lugar do pátio: campaign, freight, garage, multiplayer, quick, shop, settings, diary), `horn`, `ui`.

### Cenas da vitrine (T-606)

`godot --headless --path game -s res://tools_dev/showcase_t606.gd [-- --only=s01 --seeds=6 --truck=hero]` roda a corrida real de cada
cenário (passada rente na serra à noite, encostão e revanche, batida do chefe, duelo na chuva, túnel, largada) com algumas
sementes, acha o momento no que a simulação contou e grava `shots/s0N_*.json` começando 3 s antes, sem HUD. Tabela em
`docs/corrida/t606/vitrine/momentos.csv`. Depois grave como qualquer roteiro (`python tools/cinema/record.py shots/s01_....json`).
Cenário sem momento nas sementes tentadas não gera roteiro (aumente `--seeds`). O caminhão (`--truck=`, padrão `marco`) muda a
corrida: trocou o caminhão, varra de novo (os `ff_s` antigos não valem).

## Arquivos

- `game/scripts/debug/cinema_hook.gd`: a porta (única parte que vai no jogo; não faz nada sem `--cinema=`).
- `game/scripts/cinema/`: `race_cinema.gd`, `cinema_cams.gd`, `garage_cinema.gd`, `menu_cinema.gd`, `cinema_profile.gd`,
  `cinema_photo.gd`, `cinema_shot.gd`.
- `tools/cinema/garage_probe.py` (T-522): fotos de sonda da garagem em vários ângulos, sem filme (`--compat` = celular).
- `tools/cinema/deliver.py ... --only clip-build`: entrega só os arquivos do site com esse começo de nome.
- `tools/cinema/record.py`, `record_all.sh`, `sheet.py`; geradores dos roteiros `gen_shots_t515.py`, `gen_photos_t515.py`
  (rodar de novo SOBRESCREVE os JSON: edite os JSON direto ou o gerador, não os dois).
