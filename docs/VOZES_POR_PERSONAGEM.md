# Vozes por personagem (T-393)

O Marco vai **refazer as vozes** de cada personagem e deixar os arquivos **na pasta do próprio personagem**, em
`docs/Personagens/<Nome - Apelido>/`. Este documento diz, para cada um: a pasta, o arquivo de voz que existe hoje, a voz
que o jogo usa hoje e o que falta. A ferramenta `tools/importar_vozes_personagem.py` leva os arquivos para o jogo.

Nada aqui gera áudio nem gasta crédito do ElevenLabs. As vozes antigas **não são apagadas**: ficam no banco como reserva.

## Onde colocar os arquivos (convenção)

```
docs/Personagens/Takeshi Mori - Gordinho/
    Homem_Adulto_gord.mp3        <- amostra do timbre (como hoje; a ferramenta só lista, não importa)
    voz/                          <- pasta NOVA: uma fala por arquivo
        01.mp3
        15 venha.mp3              <- pode ter texto depois de um ESPAÇO; o código é o que vem antes
        boss_intro.mp3
```

- **Nome do arquivo = código da fala.** Chefes: `01` a `30` (banco de 30 falas da T-375, texto em
  `docs/audio_vozes_t375.csv` e `docs/AUDIO_VOZES.md`) e `boss_intro` (abertura do duelo), `boss_defeat` (o jogador
  venceu), `boss_win` (o jogador perdeu). Mecânico: o id da fala (`enter_1`, `tab_model_1`, ... `chat_4`, lista em
  `docs/AUDIO_MECANICO.md`).
- Também vale o nome completo que o jogo usa: `chefe_03_15.mp3`, `mechanic_enter_1.mp3`. `1.mp3` vira `01`.
- Formatos aceitos: `.mp3` (o que o ElevenLabs baixa), `.wav`, `.ogg`, `.flac`, `.m4a`.
- Cada chefe usa **24 das 30 falas** (o "perfil" da voz) + as 3 exclusivas. Fala fora do perfil é importada, mas o jogo
  não sorteia (a ferramenta avisa). Os perfis estão em `docs/AUDIO_VOZES.md`, seção de cada `chefe_0N`.
- Música da fase (arquivos que começam com número e traço, ex.: `1 - 男の道 — Otoko no Michi.mp3`) continua na raiz da
  pasta e não é voz.

## Como importar (o Marco roda)

Na raiz do projeto (Git Bash ou PowerShell):

1. `python -I tools/importar_vozes_personagem.py` — **só mostra** o que faria (padrão; não mexe em nada). Confira a lista:
   `NOVO`, `SUBSTITUI` (o antigo vai para backup), `IGUAL` (já importado), `ERRO` (nome não reconhecido).
2. `python -I tools/importar_vozes_personagem.py --aplicar` — converte e liga. Para uma pasta só: `--so Takeshi`.
3. Abra o jogo: Modo Criador > ficha do rival > Voz (ou a tela Banco de vozes) e toque em ouvir.

O que o `--aplicar` faz:

| Passo | Detalhe |
| --- | --- |
| Backup | arquivo do jogo que seria trocado vai antes para `docs/backup_vozes_<data>/<voz>/` |
| Conversão | Python do Blender (`tools/voice_post.py`): mono 44,1 kHz, corta silêncio do começo/fim, volume igual entre falas, OGG Vorbis |
| Destino | `game/assets/audio/voices/<voz>/<voz>_<código>.ogg` (chefe) ou `game/assets/audio/voices/mechanic/mechanic_<id>.ogg` |
| Ligação (chefe) | `game/data/voices/<voz>/voz.tres`: durações reais (`audio_durations`) e `status = "pronta"`; `game/data/characters/<id>.tres`: `voice_id`; `game/data/rivals/<rival>*/rival.tres`: `voice` (a corrida usa a do rival). Só a linha da voz muda em cada arquivo |
| Registro | `docs/backup_vozes_<data>/ligacoes.json` = voz antiga → nova de cada personagem/rival (para desfazer) |
| Godot | roda `godot --headless --path game --import` sozinho se achar o Godot |

Opções: `--forcar` (refaz o que já está igual), `--sem-ligar` (só grava o áudio, não troca voz de ninguém),
`--jogo PASTA` e `--personagens PASTA` (para testar numa cópia; foi assim que a ferramenta foi testada).

**Cuidado:** `python -I tools/gen_voices_t375.py` reescreve os `voz.tres` dos chefes (volta para "aguardando" e apaga as
durações). Se rodar esse gerador, rode o importador de novo com `--aplicar --forcar`.

## Tabela por personagem (estado em 2026-11-14)

"Voz hoje" = `voice_id` do personagem (`game/data/characters/`) e `voice` do rival (`game/data/rivals/`). "Voz de chefe
reservada" = a voz exclusiva criada na T-375 para ele (`suggested_for`), ainda sem áudio ("aguardando"); é para ela que a
ferramenta leva as falas novas.

| Personagem | Pasta em docs/Personagens | Amostra de voz que existe hoje | Voz hoje (personagem / rival) | Áudio da voz de hoje | Voz de chefe reservada | Falta |
| --- | --- | --- | --- | --- | --- | --- |
| Daigo Tanaka (chefe, fases 1 e 6) | `Daigo Tanaka - Primeiro Chefe` | `Homem_Jovem_adulto_ch1.mp3` (24 s) | `aniki_m40` / `boss_kanto`, `boss_kanto_02` = `aniki_m40` | 24 falas (voz de jogador) | `chefe_01` (kansai, 34 anos) | 24 falas do perfil + 3 exclusivas |
| Reika Nakamura (chefe) | `Reika Nakamura - Gotica` | `Mulher_jovem_animada.mp3` (16 s) | `yankii_f22` / `boss_punk` = `yankii_f22` | **nenhum arquivo** (hoje ela só tem legenda) | `chefe_02` (26 anos) | 24 + 3 |
| Takeshi Mori (chefe, fases 3 e 7) | `Takeshi Mori - Gordinho` | `Homem_Adulto_gord.mp3` (13 s) | `oyaji_m60` / `boss_veteran` = `oyaji_m60` | 24 falas (voz de jogador) | `chefe_03` (66 anos) | 24 + 3 |
| Ren Kurogane (chefe) | `Ren Kurogane - Jovem` | `Homem_voz_energica_jovem.mp3` (14 s) | `kozo_m19` / `boss_drift` = `kozo_m19` | **nenhum arquivo** | `chefe_04` (21 anos) | 24 + 3 |
| Miyuki Kanzaki (chefe) | `Miyuki Kanzaki - Queixa` (o apelido virou Gueixa na T-385; a ferramenta acha a pasta pelo nome, com qualquer apelido) | `MUlher_voz_normal.mp3` (14 s) | `reigi_f32` / `boss_geisha` = `reigi_f32` | 24 falas (voz de jogador) | `chefe_05` (kyoto, 34 anos) | 24 + 3 |
| Renji Kuroda (chefe) | `Renji Kuroda - Homem com terno` | `Homem_Jovem_boa.mp3` (24 s) | `leader_m35` / `boss_suit` = `leader_m35` | 24 falas (voz de jogador) | `chefe_06` (52 anos) | 24 + 3 |
| Daichi Shirogane (chefe) | `Daichi Shirogane - Yakuza` | `Homem_voz_forte_centrada.mp3` (20 s) | `boss_m50` / `boss_oyabun` = `boss_m50` | 24 falas (voz de jogador) | `chefe_07` (hiroshima, 62 anos) | 24 + 3 |
| Oyassan, o Mecânico (garagem) | `Mecanico` | `Homem_jovem_serio.mp3` (19 s) | sem `voice_id` (as falas da garagem têm arquivo próprio) | **nenhum arquivo** (`game/assets/audio/voices/mechanic/` não existe; hoje só texto) | não usa o banco: `mechanic_<id>.ogg` | 22 falas em **português** (`docs/AUDIO_MECANICO.md`) |
| Kaito e Aiko (protagonistas) | não têm pasta (as imagens ficam soltas na raiz de `docs/Personagens`) | — | `voice_id` vazio: o jogador escolhe uma das 17 vozes de jogador na garagem (Vozes) | 17 vozes de jogador (`game/assets/audio/voices/<voz>/`) | — | nada (fora desta convenção; ver decisão 4) |

Duração das amostras: `docs/INVENTARIO_PERSONAGENS_2026-11.md`. Vozes antigas de rascunho (T-375) ficam em
`game/data/voices/chefe_0N/` e `rival_NN/` (só texto e descrição, sem áudio).

## Decisões pendentes (Marco)

1. **O que você vai entregar por personagem?**
   (a) **um arquivo por fala** (24 do perfil + 3 exclusivas por chefe; 22 do mecânico) — *recomendado*: é o que o jogo
   toca, e a ferramenta já está pronta para isso;
   (b) só **uma amostra do timbre** (como os mp3 de hoje) e o Claude gera as falas no ElevenLabs a partir dela — gasta
   créditos (27 falas × 7 chefes + 22 do mecânico = 211 gerações) e precisa da sua autorização com o custo antes;
   (c) as duas coisas: amostra para referência + falas.
2. **Qual voz recebe as falas?** (a) a voz de chefe já reservada (`chefe_01` … `chefe_07`, uma por chefe) — *recomendado*,
   é o que a ferramenta faz; (b) uma voz nova com o nome do personagem (ex.: `takeshi_mori`). Mudar para (b) é trocar
   a tabela `TARGET_OVERRIDE` no topo da ferramenta.
3. **Idioma:** chefes em **japonês** (o texto do banco é japonês, a legenda vem em pt/en) e o mecânico em **português**
   (como está em `docs/AUDIO_MECANICO.md`). Confirmar.
4. **Protagonistas:** continuam escolhendo uma das 17 vozes de jogador (sem pasta). Se quiser uma voz fixa para Kaito
   e Aiko, é uma decisão de design nova.
5. **Falas exclusivas dos chefes** (`boss_intro`, `boss_defeat`, `boss_win`): o texto ainda está "a escrever" em
   `game/data/voices/chefe_0N/voz.tres` (tarefa T-394).

## Para a T-394 (voz de cada chefe, falas novas, editor ouvindo)

- Reaproveitar `tools/importar_vozes_personagem.py`: ele já resolve pasta → personagem (pelo nome) → voz de chefe
  (`suggested_for`) → rivais (`rival_id` e `rival_id_NN`), valida o código da fala contra o banco e o perfil, faz
  backup, converte e grava as durações. As funções `build_plan()` (só leitura) e `apply()` podem ser chamadas por outro
  script; `--jogo/--personagens` permitem testar numa cópia (ver o teste manual na T-393, LOG).
- Se a T-394 escrever as falas exclusivas ou mudar os perfis, faça isso em `tools/gen_voices_t375.py` **e** preserve
  `status` e `audio_durations` (hoje o gerador apaga os dois; ver "Cuidado" acima).
- Reika Nakamura (`yankii_f22`) e Ren Kurogane (`kozo_m19`) estão hoje em vozes **sem nenhum arquivo**: são os primeiros que ganham com
  a importação.
