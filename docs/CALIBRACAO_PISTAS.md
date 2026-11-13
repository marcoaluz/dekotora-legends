# Calibração das pistas (T-370, refeita na T-380)

Cada fase dura a sua música **+ 5 s**. O bot de referência (caminhão médio, comportamento neutro, o mesmo para todas as fases) corre a pista na simulação sem gráficos; a ferramenta ajusta o comprimento (acrescenta ou corta trecho no FIM da rota, repetindo trechos simples da própria rota: as retas e a densidade de curvas são as dela, túneis, pontes e eventos não mudam de lugar) até o tempo dele bater o **tempo de referência = duração da música + margem (5 s)**, com erro de no máximo **±2 s**.

A calibração é **por fase** (`extra_length_m` em `game/data/stages/fNN.tres`): a mesma rota serve a várias fases com músicas diferentes (montanha = f01, f04, f06, f09, f12) e o arquivo da rota (`game/data/routes/`) nunca é alterado.

Gerado por `godot --headless --path game -s res://tools_dev/calibrar_pista.gd` (ou `bash tools/recalibrar_tudo.sh`). Não edite à mão: troque a música em `tools/musicas.csv` e rode de novo.

| Fase | Música | Duração | Referência (música + 5 s) | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |
|---|---|---|---|---|---|---|---|---|
| f01 | f01_daigo_n1.ogg | 3:50 (229.56 s) | 3:55 | 4.40 | 5.18 | +780 | 3:54 (234.13 s) | -0.43 s |
| f02 | f02_reika_n1.ogg | 4:00 (239.92 s) | 4:05 | 7.15 | 5.75 | -1397 | 4:05 (245.30 s) | +0.38 s |
| f03 | f03_takeshi_n1.ogg (provisória) | 3:50 (229.56 s) | 3:55 | 6.25 | 6.28 | +33 | 3:55 (234.67 s) | +0.11 s |
| f04 | f04_ren_n1.ogg | 3:50 (230.00 s) | 3:55 | 4.40 | 5.19 | +789 | 3:55 (234.57 s) | -0.43 s |
| f05 | f05_miyuki_n1.ogg | 3:52 (232.40 s) | 3:57 | 6.25 | 6.36 | +109 | 3:58 (237.87 s) | +0.47 s |
| f06 | f06_daigo_n2.ogg | 4:12 (252.40 s) | 4:17 | 4.40 | 5.73 | +1327 | 4:18 (257.60 s) | +0.20 s |
| f07 | f07_takeshi_n2.ogg | 3:40 (219.60 s) | 3:45 | 6.25 | 5.98 | -273 | 3:45 (224.83 s) | +0.23 s |
| f08 | f08_reika_n2.ogg | 3:39 (218.60 s) | 3:44 | 7.15 | 5.29 | -1855 | 3:43 (223.33 s) | -0.27 s |
| f09 | f09_ren_n2.ogg | 4:10 (250.04 s) | 4:15 | 4.40 | 5.67 | +1268 | 4:15 (255.37 s) | +0.33 s |
| f10 | f10_miyuki_n2.ogg | 3:40 (219.68 s) | 3:45 | 6.25 | 5.98 | -270 | 3:45 (224.97 s) | +0.29 s |
| f11 | f11_renji.ogg | 4:24 (264.00 s) | 4:29 | 7.15 | 6.29 | -862 | 4:29 (268.60 s) | -0.40 s |
| f12 | f12_daichi.ogg | 5:10 (309.60 s) | 5:15 | 4.40 | 6.95 | +2553 | 5:14 (314.17 s) | -0.43 s |

## Quanto cada rota aguenta

A rota não pode ficar menor do que depois do seu último túnel, ponte, trecho de 2 faixas ou evento fixo. Por isso cada rota tem uma duração mínima de música (o bot na rota cortada ao máximo, menos 5 s). Música mais curta que o mínimo não fecha em ±2 s (a ferramenta avisa); mais longa sempre fecha (acrescenta trecho no fim).

| Rota | Comprimento natural (km) | Bot na rota natural | Comprimento mínimo (km) | Bot na rota mínima | Música mínima (bot − 5 s) |
|---|---|---|---|---|---|
| kanto_3_mountain | 4.40 | 3:17 | 2.63 | 2:05 | 2:00 |
| kanto_2_viaduct | 7.15 | 5:09 | 2.76 | 2:04 | 1:59 |
| kanto_1_coast | 6.25 | 3:53 | 3.01 | 2:02 | 1:57 |

Aviso de duração: só quando a música fica fora de 2:30 a 6:00. Tempo limite da corrida de cada fase = tempo de referência × 1,25 (configuração da fase, `time_limit_mult`; não liga a nenhuma regra de economia).
