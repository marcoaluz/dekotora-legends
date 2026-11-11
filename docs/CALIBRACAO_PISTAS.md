# Calibração das pistas (T-370)

Cada fase dura o mesmo que a sua música. O bot de referência (caminhão médio, comportamento neutro, o mesmo para todas as fases) corre a pista na simulação sem gráficos; a ferramenta ajusta o comprimento (acrescenta ou corta trecho no FIM da rota, repetindo trechos simples dela) até o tempo dele bater o **tempo de referência = duração da música − margem (12 s)**, com erro de no máximo ±3%.

Gerado por `godot --headless --path game -s res://tools_dev/calibrar_pista.gd` (ou `bash tools/recalibrar_tudo.sh`). Não edite à mão: troque a música em `tools/musicas.csv` e rode de novo.

| Fase | Música | Duração | Referência | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |
|---|---|---|---|---|---|---|---|---|
| ch1_boss_ryu | fase_prov_3min.wav | 3:00 | 2:48 | 4.40 | 3.70 | -697 | 2:48 | -0.0% |
| ch1_boss_punk | fase_prov_5min.wav | 5:00 | 4:48 | 7.15 | 6.67 | -477 | 4:49 | +0.2% |
| ch1_boss_veteran | fase_prov_4min.wav | 4:00 | 3:48 | 6.25 | 6.11 | -143 | 3:49 | +0.4% |
| ch1_boss_drift | fase_prov_4min.wav | 4:00 | 3:48 | 4.40 | 5.10 | +703 | 3:50 | +0.9% |
| ch1_boss_geisha | fase_prov_4min.wav | 4:00 | 3:48 | 6.25 | 6.11 | -143 | 3:49 | +0.4% |
| ch1_boss_suit | fase_prov_5min.wav | 5:00 | 4:48 | 7.15 | 6.67 | -477 | 4:49 | +0.2% |
| ch1_boss_oyabun | fase_prov_5min.wav | 5:00 | 4:48 | 4.40 | 6.45 | +2046 | 4:49 | +0.5% |

## Quanto cada rota aguenta

A rota não pode ficar menor do que depois do seu último túnel, ponte, trecho de 2 faixas ou evento fixo. Por isso cada rota tem uma duração mínima de música (o bot de referência na rota cortada ao máximo) e uma natural (a rota como está). Música MAIS CURTA que o mínimo não fecha dentro de ±3% (a ferramenta avisa); mais longa sempre fecha (acrescenta trecho no fim).

| Rota | Comprimento natural (km) | Bot na rota natural | Comprimento mínimo (km) | Bot na rota mínima | Música mínima (bot + 12 s) |
|---|---|---|---|---|---|
| kanto_3_mountain | 4.40 | 3:17 | 3.68 | 2:47 | 2:59 |
| kanto_2_viaduct | 7.15 | 5:09 | 5.97 | 4:15 | 4:27 |
| kanto_1_coast | 6.25 | 3:53 | 4.96 | 3:08 | 3:20 |

Tempo limite da corrida de cada fase = tempo de referência × 1,25 (configuração da fase, `time_limit_mult`; não liga a nenhuma regra de economia).
