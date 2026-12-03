# Hoje × protótipo da IA de disputa (gerado por docs/corrida/comparar.py)

Jogador = estilo **forte** (referência de humano bom: curva +10%, desvia do trânsito na hora). Rival = chefe da fase.
Mesmo caminhão, mesma física, mesmas sementes (7001-7003). O protótipo só muda DECISÕES (perseguir/vácuo/atacar/defender); `assistência s` = 0 em tudo.

## Geral

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A. IA de hoje, Oficina desligada (chefe = seu motor +10%) | 36 | 69 | 0.2 | 0.5 | 163 | 384 | 132 | 54 | 16 | 44 | 111 | 18 de 52 | 0 |
| B. protótipo (risco +3%), Oficina desligada | 36 | 56 | 0.2 | 0.6 | 134 | 324 | 123 | 49 | 16 | 50 | 128 | 22 de 58 | 0 |
| C. IA de hoje, Oficina ligada (chefe no seu nível) | 36 | 75 | 0.1 | 0.4 | 260 | 623 | 149 | 67 | 15 | 44 | 104 | 14 de 47 | 0 |
| D. protótipo (risco +3%), Oficina ligada | 36 | 86 | 0.0 | 0.2 | 224 | 508 | 148 | 66 | 11 | 47 | 114 | 2 de 38 | 0 |
| E. IA de hoje, Oficina ligada, peças do chefe pesando como as suas | 36 | 33 | 0.6 | 0.9 | 88 | 278 | 60 | 25 | 33 | 17 | 74 | 42 de 73 | 0 |
| F. protótipo (risco +8%), Oficina ligada, peças pesando como as suas | 36 | 19 | 0.4 | 0.9 | 114 | 358 | 72 | 29 | 31 | 17 | 82 | 43 de 73 | 0 |

## Por fase: A. IA de hoje, Oficina desligada (chefe = seu motor +10%)

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 0 | 0.0 | 1.0 | 37 | 90 | 7 | 3 | 34 | 16 | 95 | 1 de 4 | 0 |
| f02 Reika Nakamura | 3 | 33 | 1.0 | 1.7 | 94 | 331 | 80 | 33 | 24 | 19 | 80 | 5 de 8 | 0 |
| f03 Takeshi Mori | 3 | 100 | 0.7 | 1.0 | 137 | 343 | 99 | 47 | 19 | 22 | 73 | 4 de 6 | 0 |
| f04 Ren Kurogane | 3 | 0 | 0.0 | 1.0 | 42 | 116 | 20 | 8 | 44 | 10 | 74 | 0 de 3 | 0 |
| f05 Miyuki Kanzaki | 3 | 33 | 0.3 | 1.0 | 266 | 849 | 134 | 55 | 18 | 23 | 72 | 2 de 5 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 187 | 396 | 179 | 72 | 5 | 61 | 143 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 67 | 0.0 | 0.3 | 180 | 403 | 141 | 61 | 13 | 49 | 83 | 3 de 5 | 0 |
| f08 Reika Nakamura | 3 | 100 | 0.0 | 0.0 | 200 | 362 | 164 | 76 | 7 | 60 | 141 | 0 de 3 | 0 |
| f09 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 190 | 349 | 199 | 81 | 5 | 82 | 189 | 0 de 3 | 0 |
| f10 Miyuki Kanzaki | 3 | 100 | 0.0 | 0.0 | 212 | 537 | 140 | 66 | 12 | 36 | 79 | 2 de 5 | 0 |
| f11 Renji Kuroda | 3 | 100 | 0.0 | 0.0 | 182 | 389 | 168 | 66 | 7 | 55 | 133 | 1 de 4 | 0 |
| f12 Daichi Shirogane | 3 | 100 | 0.0 | 0.0 | 233 | 445 | 252 | 84 | 4 | 95 | 174 | 0 de 3 | 0 |

## Por fase: B. protótipo (risco +3%), Oficina desligada

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 0 | 0.3 | 1.3 | 40 | 120 | 26 | 10 | 48 | 10 | 78 | 0 de 3 | 0 |
| f02 Reika Nakamura | 3 | 0 | 0.3 | 1.3 | 87 | 249 | 60 | 25 | 30 | 14 | 99 | 4 de 7 | 0 |
| f03 Takeshi Mori | 3 | 0 | 0.3 | 1.3 | 145 | 466 | 139 | 58 | 24 | 18 | 68 | 4 de 7 | 0 |
| f04 Ren Kurogane | 3 | 33 | 0.3 | 1.0 | 66 | 195 | 48 | 19 | 30 | 16 | 69 | 3 de 6 | 0 |
| f05 Miyuki Kanzaki | 3 | 0 | 0.0 | 1.0 | 175 | 455 | 155 | 61 | 16 | 27 | 104 | 3 de 6 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 172 | 406 | 172 | 69 | 5 | 110 | 223 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 100 | 0.0 | 0.0 | 163 | 394 | 128 | 54 | 8 | 35 | 67 | 0 de 3 | 0 |
| f08 Reika Nakamura | 3 | 67 | 0.0 | 0.3 | 93 | 216 | 58 | 26 | 9 | 46 | 132 | 2 de 5 | 0 |
| f09 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 189 | 319 | 213 | 87 | 5 | 109 | 221 | 0 de 3 | 0 |
| f10 Miyuki Kanzaki | 3 | 100 | 0.3 | 0.3 | 158 | 451 | 111 | 53 | 9 | 58 | 120 | 3 de 6 | 0 |
| f11 Renji Kuroda | 3 | 67 | 0.3 | 0.7 | 133 | 266 | 135 | 52 | 8 | 35 | 108 | 3 de 6 | 0 |
| f12 Daichi Shirogane | 3 | 100 | 0.0 | 0.0 | 182 | 353 | 227 | 75 | 4 | 117 | 245 | 0 de 3 | 0 |

## Por fase: C. IA de hoje, Oficina ligada (chefe no seu nível)

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 0 | 0.3 | 1.3 | 38 | 107 | 15 | 6 | 46 | 10 | 54 | 3 de 6 | 0 |
| f02 Reika Nakamura | 3 | 0 | 0.7 | 1.7 | 47 | 156 | 26 | 10 | 45 | 10 | 63 | 5 de 6 | 0 |
| f03 Takeshi Mori | 3 | 100 | 0.0 | 0.0 | 344 | 852 | 156 | 77 | 9 | 36 | 87 | 0 de 3 | 0 |
| f04 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 193 | 369 | 177 | 80 | 7 | 76 | 151 | 0 de 3 | 0 |
| f05 Miyuki Kanzaki | 3 | 100 | 0.0 | 0.0 | 259 | 1021 | 138 | 65 | 12 | 31 | 90 | 1 de 4 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 270 | 531 | 206 | 88 | 5 | 61 | 110 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 67 | 0.3 | 0.7 | 360 | 895 | 167 | 73 | 9 | 35 | 93 | 2 de 5 | 0 |
| f08 Reika Nakamura | 3 | 100 | 0.0 | 0.0 | 311 | 744 | 167 | 86 | 6 | 63 | 117 | 0 de 3 | 0 |
| f09 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 228 | 400 | 200 | 87 | 5 | 64 | 142 | 0 de 3 | 0 |
| f10 Miyuki Kanzaki | 3 | 67 | 0.0 | 0.3 | 440 | 1098 | 125 | 66 | 19 | 42 | 98 | 1 de 4 | 0 |
| f11 Renji Kuroda | 3 | 100 | 0.0 | 0.0 | 351 | 714 | 200 | 87 | 5 | 51 | 131 | 0 de 3 | 0 |
| f12 Daichi Shirogane | 3 | 67 | 0.0 | 0.3 | 276 | 593 | 208 | 74 | 9 | 50 | 114 | 2 de 4 | 0 |

## Por fase: D. protótipo (risco +3%), Oficina ligada

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 33 | 0.3 | 1.0 | 64 | 191 | 41 | 17 | 26 | 18 | 114 | 1 de 4 | 0 |
| f02 Reika Nakamura | 3 | 0 | 0.0 | 1.0 | 106 | 297 | 46 | 18 | 37 | 15 | 76 | 1 de 4 | 0 |
| f03 Takeshi Mori | 3 | 100 | 0.0 | 0.0 | 259 | 575 | 136 | 68 | 9 | 35 | 100 | 0 de 3 | 0 |
| f04 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 179 | 309 | 172 | 78 | 7 | 86 | 181 | 0 de 3 | 0 |
| f05 Miyuki Kanzaki | 3 | 100 | 0.0 | 0.0 | 250 | 653 | 140 | 65 | 9 | 38 | 95 | 0 de 3 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 238 | 480 | 209 | 88 | 5 | 79 | 139 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 100 | 0.0 | 0.0 | 325 | 737 | 148 | 68 | 7 | 37 | 115 | 0 de 3 | 0 |
| f08 Reika Nakamura | 3 | 100 | 0.0 | 0.0 | 295 | 678 | 146 | 74 | 6 | 56 | 113 | 0 de 3 | 0 |
| f09 Ren Kurogane | 3 | 100 | 0.0 | 0.0 | 240 | 475 | 198 | 86 | 5 | 47 | 112 | 0 de 3 | 0 |
| f10 Miyuki Kanzaki | 3 | 100 | 0.0 | 0.0 | 194 | 477 | 123 | 60 | 6 | 28 | 71 | 0 de 3 | 0 |
| f11 Renji Kuroda | 3 | 100 | 0.0 | 0.0 | 271 | 596 | 202 | 87 | 5 | 54 | 108 | 0 de 3 | 0 |
| f12 Daichi Shirogane | 3 | 100 | 0.0 | 0.0 | 269 | 632 | 215 | 80 | 5 | 70 | 138 | 0 de 3 | 0 |

## Por fase: E. IA de hoje, Oficina ligada, peças do chefe pesando como as suas

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 33 | 0.7 | 0.3 | 62 | 179 | 30 | 13 | 37 | 12 | 74 | 2 de 5 | 0 |
| f02 Reika Nakamura | 3 | 0 | 0.0 | 0.0 | 63 | 238 | 42 | 17 | 45 | 12 | 76 | 2 de 4 | 0 |
| f03 Takeshi Mori | 3 | 0 | 0.3 | 1.3 | 73 | 286 | 44 | 19 | 33 | 15 | 64 | 5 de 8 | 0 |
| f04 Ren Kurogane | 3 | 67 | 0.7 | 1.0 | 42 | 104 | 13 | 6 | 38 | 12 | 51 | 6 de 9 | 0 |
| f05 Miyuki Kanzaki | 3 | 33 | 1.0 | 0.7 | 99 | 340 | 70 | 29 | 35 | 12 | 40 | 7 de 10 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 190 | 389 | 169 | 71 | 9 | 52 | 171 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 67 | 1.7 | 2.0 | 158 | 523 | 122 | 50 | 24 | 18 | 81 | 6 de 9 | 0 |
| f08 Reika Nakamura | 3 | 33 | 0.3 | 1.0 | 65 | 270 | 31 | 15 | 40 | 13 | 62 | 0 de 3 | 0 |
| f09 Ren Kurogane | 3 | 33 | 0.0 | 0.7 | 86 | 232 | 52 | 22 | 34 | 14 | 59 | 3 de 5 | 0 |
| f10 Miyuki Kanzaki | 3 | 0 | 0.3 | 1.3 | 100 | 420 | 67 | 30 | 25 | 20 | 91 | 4 de 6 | 0 |
| f11 Renji Kuroda | 3 | 0 | 0.7 | 1.7 | 74 | 222 | 65 | 25 | 24 | 15 | 69 | 3 de 6 | 0 |
| f12 Daichi Shirogane | 3 | 33 | 1.3 | 1.0 | 39 | 134 | 11 | 4 | 47 | 9 | 50 | 4 de 5 | 0 |

## Por fase: F. protótipo (risco +8%), Oficina ligada, peças pesando como as suas

| configuração | corridas | vitória jogador % | ultrap. dadas | ultrap. sofridas | dist. média m | dist. máx m | corrida morta s | morta % | em contato % | s entre eventos | maior s sem evento | contato perdido → recuperado | assistência s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo Tanaka | 3 | 0 | 0.0 | 0.0 | 51 | 121 | 25 | 11 | 26 | 23 | 100 | 1 de 3 | 0 |
| f02 Reika Nakamura | 3 | 33 | 1.3 | 1.0 | 96 | 276 | 71 | 28 | 30 | 16 | 66 | 6 de 8 | 0 |
| f03 Takeshi Mori | 3 | 33 | 0.7 | 1.3 | 74 | 197 | 66 | 28 | 30 | 13 | 45 | 4 de 6 | 0 |
| f04 Ren Kurogane | 3 | 0 | 0.0 | 1.0 | 41 | 106 | 21 | 8 | 45 | 10 | 77 | 2 de 4 | 0 |
| f05 Miyuki Kanzaki | 3 | 0 | 0.7 | 0.7 | 473 | 1810 | 150 | 58 | 18 | 21 | 111 | 3 de 6 | 0 |
| f06 Daigo Tanaka | 3 | 100 | 0.0 | 0.0 | 153 | 330 | 140 | 59 | 10 | 34 | 132 | 0 de 3 | 0 |
| f07 Takeshi Mori | 3 | 0 | 0.3 | 1.3 | 113 | 338 | 121 | 48 | 25 | 16 | 73 | 6 de 9 | 0 |
| f08 Reika Nakamura | 3 | 0 | 0.3 | 1.3 | 68 | 246 | 44 | 19 | 40 | 13 | 67 | 4 de 7 | 0 |
| f09 Ren Kurogane | 3 | 33 | 0.0 | 0.7 | 45 | 116 | 20 | 8 | 38 | 16 | 103 | 4 de 6 | 0 |
| f10 Miyuki Kanzaki | 3 | 0 | 0.0 | 1.0 | 98 | 294 | 79 | 35 | 25 | 14 | 59 | 5 de 8 | 0 |
| f11 Renji Kuroda | 3 | 33 | 0.3 | 1.0 | 121 | 350 | 114 | 43 | 26 | 16 | 88 | 4 de 7 | 0 |
| f12 Daichi Shirogane | 3 | 0 | 1.0 | 1.0 | 37 | 109 | 12 | 4 | 55 | 8 | 66 | 4 de 6 | 0 |
