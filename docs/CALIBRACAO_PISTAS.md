# Calibração das pistas (T-370, refeita na T-380)

Cada fase dura a sua música **+ 5 s**. O bot de referência (caminhão médio, comportamento neutro, o mesmo para todas as fases) corre a pista na simulação sem gráficos; a ferramenta ajusta o comprimento (acrescenta ou corta trecho no FIM da rota, repetindo trechos simples da própria rota: as retas e a densidade de curvas são as dela, túneis, pontes e eventos não mudam de lugar) até o tempo dele bater o **tempo de referência = duração da música + margem (5 s)**, com erro de no máximo **±2 s**.

A calibração é **por fase** (`extra_length_m` em `game/data/stages/fNN.tres`): a mesma rota serve a várias fases com músicas diferentes (montanha = f01, f04, f06, f09, f12) e o arquivo da rota (`game/data/routes/`) nunca é alterado.

Gerado por `godot --headless --path game -s res://tools_dev/calibrar_pista.gd` (ou `bash tools/recalibrar_tudo.sh`). Não edite à mão: troque a música em `tools/musicas.csv` e rode de novo.

| Fase | Música | Duração | Referência (música + 5 s) | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |
|---|---|---|---|---|---|---|---|---|
| f01 | f01_daigo_n1.ogg | 3:50 (229.56 s) | 3:55 | 4.40 | 5.18 | +780 | 3:54 (234.13 s) | -0.43 s |
| f02 | f02_reika_n1.ogg | 4:00 (239.92 s) | 4:05 | 7.15 | 5.75 | -1397 | 4:05 (245.30 s) | +0.38 s |
| f03 | f03_takeshi_n1.ogg | 3:40 (219.60 s) | 3:45 | 6.25 | 5.98 | -273 | 3:45 (224.83 s) | +0.23 s |
| f04 | f04_ren_n1.ogg | 3:50 (230.00 s) | 3:55 | 4.40 | 5.19 | +789 | 3:55 (234.57 s) | -0.43 s |
| f05 | f05_miyuki_n1.ogg | 3:52 (232.40 s) | 3:57 | 6.25 | 6.36 | +109 | 3:58 (237.87 s) | +0.47 s |
| f06 | f06_daigo_n2.ogg | 4:12 (252.40 s) | 4:17 | 4.40 | 5.73 | +1327 | 4:18 (257.60 s) | +0.20 s |
| f07 | f07_takeshi_n2.ogg | 4:12 (252.04 s) | 4:17 | 6.25 | 6.77 | +518 | 4:17 (257.13 s) | +0.09 s |
| f08 | f08_reika_n2.ogg | 3:39 (218.60 s) | 3:44 | 7.15 | 5.29 | -1855 | 3:43 (223.33 s) | -0.27 s |
| f09 | f09_ren_n2.ogg | 4:10 (250.04 s) | 4:15 | 4.40 | 5.67 | +1268 | 4:15 (255.37 s) | +0.33 s |
| f10 | f10_miyuki_n2.ogg | 3:40 (219.68 s) | 3:45 | 6.25 | 5.98 | -270 | 3:45 (224.97 s) | +0.29 s |
| f11 | f11_renji.ogg | 4:24 (264.00 s) | 4:29 | 7.15 | 6.29 | -862 | 4:29 (268.60 s) | -0.40 s |
| f12 | f12_daichi.ogg | 5:10 (309.60 s) | 5:15 | 4.40 | 6.95 | +2553 | 5:14 (314.17 s) | -0.43 s |

## Rotas de frete (T-513): música + 2 s

Cada rota de frete (`game/data/freight_routes/rNN.tres`) dura a sua música **+ 2 s** (margem só dos fretes, `margin_s`; as fases dos chefes continuam com 5 s). Mesmo bot de referência, mesma tolerância de ±2 s. A carga do contrato (pesada, frágil) não muda o comprimento: o bot é sempre o mesmo. O trânsito da rota entra no tempo do bot. Prazo do contrato = referência × 1,2 (perecível × 0,8).

| Rota | Nome | Música | Duração | Referência (música + 2 s) | Trecho base | Hora/clima | Trânsito | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| r01 | Praia de Chigasaki | frete_01.ogg | 3:52 (231.60 s) | 3:54 | Trecho 1 · Rodovia costeira | Amanhecer | trânsito leve | 6.25 | 6.26 | +7 | 3:54 (233.57 s) | -0.03 s |
| r02 | Porto de Odawara | frete_02.ogg | 3:50 (230.00 s) | 3:52 | Trecho 1 · Rodovia costeira | Noite | trânsito normal | 6.25 | 5.59 | -661 | 3:52 (232.27 s) | +0.27 s |
| r03 | Cabo de Manazuru | frete_03.ogg | 4:04 (244.00 s) | 4:06 | Trecho 1 · Rodovia costeira | Noite com chuva | trânsito leve | 6.25 | 6.52 | +266 | 4:06 (245.80 s) | -0.20 s |
| r04 | Noite de Atami | frete_04.ogg | 4:02 (241.60 s) | 4:04 | Trecho 1 · Rodovia costeira | Noite | trânsito pesado | 6.25 | 5.93 | -319 | 4:03 (243.20 s) | -0.40 s |
| r05 | Baía de Tóquio | frete_05.ogg | 3:58 (238.40 s) | 4:00 | Trecho 2 · Viaduto urbano | Amanhecer | trânsito normal | 7.15 | 5.65 | -1502 | 4:00 (240.33 s) | -0.07 s |
| r06 | Anel do Shutokō | frete_06.ogg | 3:49 (229.04 s) | 3:51 | Trecho 2 · Viaduto urbano | Dia | trânsito pesado | 7.15 | 5.19 | -1965 | 3:51 (231.17 s) | +0.13 s |
| r07 | Pontes de Shinagawa | frete_07.ogg | 3:49 (228.60 s) | 3:51 | Trecho 2 · Viaduto urbano | Entardecer com chuva | trânsito normal | 7.15 | 5.44 | -1709 | 3:50 (230.50 s) | -0.10 s |
| r08 | Lagos do Fuji | frete_08.ogg | 4:59 (299.36 s) | 5:01 | Trecho 3 · Montanha (chefe) | Amanhecer | trânsito leve | 4.40 | 6.74 | +2341 | 5:01 (301.07 s) | -0.29 s |
| r09 | Estrada de Fujinomiya | frete_09.ogg | 4:32 (272.00 s) | 4:34 | Trecho 3 · Montanha (chefe) | Dia | trânsito normal | 4.40 | 6.12 | +1718 | 4:34 (274.03 s) | +0.03 s |
| r10 | Subida de Gotemba | frete_10.ogg | 4:03 (242.92 s) | 4:05 | Trecho 3 · Montanha (chefe) | Dia com chuva | trânsito pesado | 4.40 | 5.24 | +838 | 4:05 (244.70 s) | -0.22 s |

## Quanto cada rota aguenta

A rota não pode ficar menor do que depois do seu último túnel, ponte, trecho de 2 faixas ou evento fixo. Por isso cada rota tem uma duração mínima de música (o bot na rota cortada ao máximo, menos 5 s). Música mais curta que o mínimo não fecha em ±2 s (a ferramenta avisa); mais longa sempre fecha (acrescenta trecho no fim).

| Rota | Comprimento natural (km) | Bot na rota natural | Comprimento mínimo (km) | Bot na rota mínima | Música mínima (bot − 5 s) |
|---|---|---|---|---|---|
| kanto_3_mountain | 4.40 | 3:17 | 2.63 | 2:05 | 2:00 |
| kanto_2_viaduct | 7.15 | 5:09 | 2.76 | 2:04 | 1:59 |
| kanto_1_coast | 6.25 | 3:53 | 3.01 | 2:02 | 1:57 |

Nas rotas de frete a música mínima é o bot na rota mínima **menos 2 s** (a margem dos fretes).

Aviso de duração: só quando a música fica fora de 2:30 a 6:00. Tempo limite da corrida de cada fase = tempo de referência × 1,25 (configuração da fase, `time_limit_mult`; não liga a nenhuma regra de economia).
