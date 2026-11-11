# Animações do mecânico (Oyassan) — rig `meshyrig`, arquivo `game/assets/characters/oyassan/oyassan.glb`

Feito nas T-364 e T-368. O arquivo tem 15.011 triângulos, 24 ossos e 15 clipes. Os clipes da biblioteca da Meshy foram pedidos de
uma vez (10 ações, 30 créditos, tarefa `01a1cb89-2407-7540-84c1-a1c3d74f98a8`) e os de andar e correr vêm grátis com o rig
(tarefa `01a1cb86-8b6e-70e1-9251-ed6543e69ef8`). Os clipes "comer", "mapa" e "acenar" são nossos (feitos por script, 0 créditos).

| Estado no jogo (`MechanicActor.STATE_CLIP`) | Clipe no arquivo | Origem | Id na Meshy | Duração | Loop |
|---|---|---|---|---|---|
| `idle` parado | `Idle` | biblioteca, categoria DailyActions | 0 | 3,2 s | sim |
| `talk` falando (gesticula) | `Talk_Passionately` | biblioteca, DailyActions | 308 | 8,2 s | sim |
| `wave` acenar | `acenar` | script (`make_character_clips.py`) | — | 2,5 s | não |
| `wave_big` aceno grande | `Big_Wave_Hello` | biblioteca, DailyActions | 28 | 4,3 s | não |
| `angry` bravo | `Stand_Talking_Angry` | biblioteca, DailyActions | 311 | 16,6 s | não |
| `think` pensando | `Confused_Scratch` | biblioteca, DailyActions | 36 | 9,2 s | não |
| `win` vitória | `Victory_Cheer` | biblioteca, BodyMovements | 59 | 7,5 s | não |
| `shrug` dar de ombros | `Shrug` | biblioteca, DailyActions | 317 | 1,6 s | não |
| `agree` concordar | `Agree_Gesture` | biblioteca, DailyActions | 25 | 10,4 s | não |
| `mock` rir / debochar | `Scheming_Hand_Rub` | biblioteca, DailyActions | 318 | 2,6 s | não |
| `lose` derrota | `Head_Hold_in_Pain` | biblioteca, BodyMovements | 391 | 3,0 s | não |
| `eat` comendo salgadinho | `comer` | script | — | 8,0 s | sim |
| `map` olhando o mapa na mesa | `mapa` | script | — | 8,0 s | sim |
| `walk` andar | `walk` | rig da Meshy (grátis) | — | 0,8 s | sim |
| `run` correr | `run` | rig da Meshy (grátis) | — | 0,5 s | sim |

Os gestos que não repetem voltam para `idle` quando acabam (ou depois de `max_s` segundos, no caso dos longos, como `Agree_Gesture`).
Na biblioteca **não há** "apontar" nem "comer": por isso `comer`, `mapa` e `acenar` são feitos por script
(IK de 2 ossos nos braços, FK na coluna e na cabeça; ver `tools/meshy/make_character_clips.py`).

## Como refazer o arquivo
`bash tools/meshy/build_oyassan.sh` (Git Bash, raiz do projeto). Ele lê `game/assets/characters/oyassan/_raw/v2/` (arquivos baixados da
Meshy, fora do Git; expiram em 3 dias lá) e grava o `oyassan.glb` (textura em 1024 px, ~3 MB).

## O salgadinho
`game/assets/characters/oyassan/props/snack_bag.glb` (1.500 triângulos, 26 cm, textura 512): o "Snack Bag Prop 3D" da conta (tarefa
`d9a9d444-0596-4abe-99a4-d2419fda57c4`). Fica preso ao osso `LeftHand` (`CharacterProp`/`BoneAttachment3D`) e só aparece no estado `eat`.
