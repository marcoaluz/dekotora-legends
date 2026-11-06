# REPORT_RIVAIS — rivais congelados (T-314)

Gerado pelo editor de rivais ("Congelar rivais") em 2026-11-06 11:02:00. Fonte: `game/data/rivals/<id>/` (rival.tres + nivel_1..3.tres).
Regra de aparição: 1º encontro = Nível 1, 2º = Nível 2, 3º em diante = Nível 3 (a etapa pode forçar um nível).

- Rivais: **4** · com os 3 níveis prontos: **3** · níveis prontos: **9 de 12**
- Problemas: **3**

## Rivais

| Pos. | Rival | Id | Chefe | Dificuldade | Voz | Campanha | N1 | N2 | N3 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Trovão Rosa | `rival_coast` | não | fácil | anego_f30 | cap. 1 etapa 1 (`ch1_s1_coast`) | pronto | pronto | pronto |
| 2 | Dragão de Aço | `rival_urban` | não | normal | yankii_m35 | cap. 1 etapa 2 (`ch1_s2_viaduct`) | pronto | pronto | pronto |
| 3 | Lua Cromada | `rival_mountain` | não | normal | reigi_m30 | cap. 1 etapa 3 (`ch1_s3_mountain`) | pronto | pronto | pronto |
| 4 | Ryū | `boss_kanto` | sim (chefe 1) | difícil | aniki_m40 | cap. 1 etapa 4 chefe (`ch1_boss_ryu`) | incompleto | incompleto | incompleto |

## Poder de cada nível

| Rival | Nível | Status | Modelo | Peças | Massa (t) | Torque (N·m) | 0–100 (s) | Destaque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Trovão Rosa | 1 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Trovão Rosa | 2 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Trovão Rosa | 3 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Dragão de Aço | 1 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Dragão de Aço | 2 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Dragão de Aço | 3 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Lua Cromada | 1 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Lua Cromada | 2 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Lua Cromada | 3 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Ryū | 1 | incompleto | base + jac | 20 | 13,6 | 1400 | 27,5 | 394 |
| Ryū | 2 | incompleto | base + jac | 20 | 13,6 | 1400 | 27,5 | 394 |
| Ryū | 3 | incompleto | base + jac | 20 | 13,6 | 1400 | 27,5 | 394 |

## Problemas e avisos

- Ryū · Nível 1: Grade larga de colmeia e neon não cabe: feita para outra cabine
- Ryū · Nível 2: Grade larga de colmeia e neon não cabe: feita para outra cabine
- Ryū · Nível 3: Grade larga de colmeia e neon não cabe: feita para outra cabine

Depois de congelar, o editor pode sair do build (já fica fora dos presets Android/Windows); os dados ficam. Ver `docs/EDITOR_RIVAIS.md`.
