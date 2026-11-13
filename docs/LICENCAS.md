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

## Sons da chuva (T-380: `game/assets/audio/sfx/ambient/amb_rain_loop.wav`, `rain_tyre_water_loop.wav`, `wiper_swish.wav`, `storm_thunder_far.wav`)

Sintetizados localmente por código (`tools/synth_t380_rain_audio.py`, numpy, sementes fixas). Não vêm de banco de sons
nem de IA: são do projeto. O trovão de perto reaproveita o `duel_thunder` que já existia (abertura do duelo, T-156/T-204).

## Retratos e vozes dos chefes

Retratos: imagens de conceito geradas pelo Marco (Meshy), em `docs/Personagens/`; vozes provisórias (ElevenLabs, T-375).
Origem já registrada em `docs/MESHY_ORCAMENTO.md` e `docs/AUDIO_VOZES.md`; nada mudou na T-380.
