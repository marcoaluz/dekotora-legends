# Licenças e origem dos assets (T-380)

Este arquivo registra **de onde veio** cada grupo de assets e o que se sabe sobre o uso. Fontes e outras licenças já
registradas antes continuam em `game/assets/LICENCAS.md` (fontes OFL etc.).

## Músicas das 12 fases da Campanha (`game/assets/audio/music/f01_*.ogg` a `f12_*.ogg`)

| Item | Registro |
| --- | --- |
| Origem | Geradas pelo **Marco no Suno**, **plano pago (informado pelo Marco, 2026-11-13)** |
| Direitos | **Afirmados pelo Marco** em 2026-11-13 (ele declara ter os direitos sobre as músicas) |
| Termos do Suno | **Não verificados pelo Claude.** Nenhuma conferência dos termos de uso comercial foi feita nesta tarefa |
| Arquivos originais | `docs/Personagens/<pasta do chefe>/<n> - <título>.mp3` (fora do jogo); a tabela fase → arquivo está em `tools/musicas.csv` |
| Conversão | MP3 → OGG Vorbis 128 kbps, 48 kHz, pelo Blender (`tools/converter_musicas_t380.py`); duração idêntica à do MP3 |

**Nota:** guarde o comprovante da assinatura paga do Suno da época em que as músicas foram geradas (fatura ou e-mail
de cobrança). É o que mostra que as faixas foram feitas com o plano pago, se um dia a loja ou alguém perguntar.

A música da fase 3 (`f03_takeshi_n1.ogg`) é **o mesmo arquivo** da fase 1 (provisório, ver `docs/DECISOES.md`, T-380).

## Músicas das 10 rotas de frete (T-513: `game/assets/audio/music/frete/frete_01.ogg` a `frete_10.ogg`)

| Item | Registro |
| --- | --- |
| Origem | Geradas pelo **Marco no Suno, assinatura paga** (declaração do Marco, T-515, 2026-11-27). Os 10 MP3 foram colocados por ele em `game/assets/audio/music/frete/` (2026-11-26) |
| Direitos | **Do Marco** (declaração do Marco, T-515: "todas as músicas do jogo são minhas, pago pro Suno") |
| Termos do Suno | **Não verificados pelo Claude** |
| Arquivos originais | Movidos (cópia conferida byte a byte) para `docs/Fretes/<n> - <título>.mp3`, fora do jogo e fora do Git (como `docs/Personagens/`); a tabela rota → arquivo está em `tools/musicas.csv` (linhas r01..r10) |
| Conversão | MP3 → OGG Vorbis 128 kbps, 48 kHz, pelo Blender (`tools/converter_musicas_t380.py`); duração idêntica à do MP3. Volume: ganho no jogo para -14 LUFS (`game/data/audio/music_gain.tres`, T-463); o arquivo não é alterado |

| Rota | Arquivo do jogo | Original (título) | Duração |
| --- | --- | --- | --- |
| r01 | frete_01.ogg | 1 - 夢桜 — Yumezakura | 3:52 |
| r02 | frete_02.ogg | 4 - 涙の港 — Namida no Minato | 3:50 |
| r03 | frete_03.ogg | 3 - 最後の灯 — Saigo no Akari | 4:04 |
| r04 | frete_04.ogg | 5 - 男の背中 — Otoko no Senaka | 4:02 |
| r05 | frete_05.ogg | 2 - 明日へ咲く花 — Ashita e Saku Hana | 3:58 |
| r06 | frete_06.ogg | 6 - 突き抜けろ (Tsukinukero) | 3:49 |
| r07 | frete_07.ogg | 8 - 青春の残響 (Seishun no Zankyō) | 3:49 |
| r08 | frete_08.ogg | 9 - 風の行方 — Kaze no Yukue | 4:59 |
| r09 | frete_09.ogg | 7 - 蒼炎 — Sōen | 4:32 |
| r10 | frete_10.ogg | 10 - 鬼神の宴 — Kishin no Utage | 4:03 |

## Todas as músicas do jogo (declaração do Marco, T-515, 2026-11-27)

O Marco declarou: **"todas as músicas do jogo são minhas, pago pro Suno"**. Vale para TODA música em
`game/assets/audio/music/` (Campanha `f01`–`f12`, fretes `frete_01`–`frete_10`, `menu_citypop`, `garage_chill`,
`race_night_synthwave`, `race_day_rock`, `boss_enka_rock`, `lobby_wait`, `results_win/lose`, `chrome_dynasty_signature`).
Com isso nenhuma música do jogo está mais "a confirmar": qualquer uma pode entrar no trailer e nos vídeos de divulgação.

- Não há contrato ou licença escrita além dessa declaração; os termos do Suno **não foram conferidos pelo Claude**.
  Guarde o comprovante da assinatura paga do Suno da época de cada geração.
- Atenção (só registro, sem mudar nada): `docs/AUDIO_ELEVENLABS.md` (seção 7) lista as músicas do menu, garagem, corrida,
  chefe, lobby e resultado com prompts do ElevenLabs Music. Vale a declaração do Marco acima; se alguma delas tiver sido
  feita no ElevenLabs, o que conta é o plano pago da conta na data da geração.

## Sons da chuva (T-380: `game/assets/audio/sfx/ambient/amb_rain_loop.wav`, `rain_tyre_water_loop.wav`, `wiper_swish.wav`, `storm_thunder_far.wav`)

Sintetizados localmente por código (`tools/synth_t380_rain_audio.py`, numpy, sementes fixas). Não vêm de banco de sons
nem de IA: são do projeto. O trovão de perto reaproveita o `duel_thunder` que já existia (abertura do duelo, T-156/T-204).

## Retratos e vozes dos chefes

Retratos: imagens de conceito geradas pelo Marco (Meshy), em `docs/Personagens/`; vozes provisórias (ElevenLabs, T-375).
Origem já registrada em `docs/MESHY_ORCAMENTO.md` e `docs/AUDIO_VOZES.md`; nada mudou na T-380.
