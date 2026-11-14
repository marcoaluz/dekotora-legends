# REPORT_RIVAIS — rivais congelados (T-314)

Gerado pelo editor de rivais ("Congelar rivais") em 2026-11-14 05:01:13. Fonte: `game/data/rivals/<id>/` (rival.tres + nivel_1.tres + nivel_2.tres).
Regra de aparição (T-375): 1º encontro = Nível 1; do 2º em diante = Nível 2. A fase pode forçar o nível: fases 1 a 5 = Nível 1, 6 a 10 = Nível 2, 11 e 12 = nível único (Renji Kuroda e Daichi Shirogane têm 1 só caminhão, já no nível final; T-380). O contador de encontros fica no save (`rival_encounters`).

- Rivais: **11** · com todos os níveis prontos: **3** · níveis prontos: **8 de 20** (rival de nível único conta 1)
- Problemas: **12**

## Rivais

| Pos. | Rival | Id | Chefe | Dificuldade | Voz | Campanha | N1 | N2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Daigo Tanaka | `boss_kanto` | sim (chefe 1) | difícil | aniki_m40 (provisória) | cap. 1 etapa 1 chefe (`f01`), cap. 1 etapa 6 chefe (`f06`) | vazio | pronto |
| 2 | Trovão Rosa | `rival_coast` | não | fácil | anego_f30 (provisória) | — | pronto | pronto |
| 3 | Dragão de Aço | `rival_urban` | não | normal | yankii_m35 (provisória) | — | pronto | pronto |
| 4 | Lua Cromada | `rival_mountain` | não | normal | reigi_m30 (provisória) | — | pronto | pronto |
| 5 | Daigo Tanaka 2 | `boss_kanto_02` | sim (chefe 1) | difícil | chefe_01 | — | vazio | pronto |
| 6 | Reika Nakamura | `boss_punk` | sim (chefe 2) | normal | chefe_02 | cap. 1 etapa 2 chefe (`f02`), cap. 1 etapa 8 chefe (`f08`) | vazio | vazio |
| 7 | Takeshi Mori | `boss_veteran` | sim (chefe 3) | normal | chefe_03 | cap. 1 etapa 3 chefe (`f03`), cap. 1 etapa 7 chefe (`f07`) | vazio | vazio |
| 8 | Ren Kurogane | `boss_drift` | sim (chefe 4) | difícil | chefe_04 | cap. 1 etapa 4 chefe (`f04`), cap. 1 etapa 9 chefe (`f09`) | vazio | vazio |
| 9 | Miyuki Kanzaki | `boss_geisha` | sim (chefe 5) | difícil | chefe_05 | cap. 1 etapa 5 chefe (`f05`), cap. 1 etapa 10 chefe (`f10`) | vazio | vazio |
| 10 | Renji Kuroda | `boss_suit` | sim (chefe 6) | difícil | chefe_06 | cap. 1 etapa 11 chefe (`f11`) | vazio | nível único |
| 11 | Daichi Shirogane | `boss_oyabun` | sim (chefe 7) | difícil | chefe_07 | cap. 1 etapa 12 chefe (`f12`) | vazio | nível único |

## Poder de cada nível

| Rival | Nível | Status | Modelo | Peças | Massa (t) | Torque (N·m) | 0–100 (s) | Destaque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Daigo Tanaka | 1 | vazio | — | 0 | — | — | — | 0 |
| Daigo Tanaka | 2 | pronto | base + jac | 28 | 14,0 | 1400 | 28,6 | 508 |
| Trovão Rosa | 1 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Trovão Rosa | 2 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Dragão de Aço | 1 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Dragão de Aço | 2 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Lua Cromada | 1 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Lua Cromada | 2 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Daigo Tanaka 2 | 1 | vazio | — | 0 | — | — | — | 0 |
| Daigo Tanaka 2 | 2 | pronto | base + jac | 28 | 14,0 | 1400 | 28,6 | 508 |
| Reika Nakamura | 1 | vazio | — | 0 | — | — | — | 0 |
| Reika Nakamura | 2 | vazio | — | 0 | — | — | — | 0 |
| Takeshi Mori | 1 | vazio | — | 0 | — | — | — | 0 |
| Takeshi Mori | 2 | vazio | — | 0 | — | — | — | 0 |
| Ren Kurogane | 1 | vazio | — | 0 | — | — | — | 0 |
| Ren Kurogane | 2 | vazio | — | 0 | — | — | — | 0 |
| Miyuki Kanzaki | 1 | vazio | — | 0 | — | — | — | 0 |
| Miyuki Kanzaki | 2 | vazio | — | 0 | — | — | — | 0 |
| Renji Kuroda | 1 | vazio | — | 0 | — | — | — | 0 |
| Daichi Shirogane | 1 | vazio | — | 0 | — | — | — | 0 |

## Migração 3 → 2 níveis (T-375, 2026-11-12)

Regra: novo N1 = antigo N1; novo N2 = antigo N3 se pronto, senão antigo N2. Backup completo (os 3 níveis de cada rival) em `user://backups/rivais_3para2_<data>/`.

| Rival | Novo Nível 2 veio do | Por quê | Descartado (está no backup) | Status antigo Nível 2 / Nível 3 |
| --- | --- | --- | --- | --- |
| `boss_kanto` | antigo Nível 3 | o antigo Nível 3 estava pronto | nada (o outro nível estava vazio ou era igual) | vazio / pronto |
| `boss_kanto_02` | antigo Nível 3 | o antigo Nível 3 estava pronto | nada (o outro nível estava vazio ou era igual) | vazio / pronto |
| `rival_coast` | antigo Nível 3 | o antigo Nível 3 estava pronto | nada (o outro nível estava vazio ou era igual) | pronto / pronto |
| `rival_mountain` | antigo Nível 3 | o antigo Nível 3 estava pronto | nada (o outro nível estava vazio ou era igual) | pronto / pronto |
| `rival_urban` | antigo Nível 3 | o antigo Nível 3 estava pronto | nada (o outro nível estava vazio ou era igual) | pronto / pronto |

## Problemas e avisos

- Daigo Tanaka: o nível 1 está vazio.
- Daigo Tanaka 2: o nível 1 está vazio.
- Reika Nakamura: o nível 1 está vazio.
- Reika Nakamura: o nível 2 está vazio.
- Takeshi Mori: o nível 1 está vazio.
- Takeshi Mori: o nível 2 está vazio.
- Ren Kurogane: o nível 1 está vazio.
- Ren Kurogane: o nível 2 está vazio.
- Miyuki Kanzaki: o nível 1 está vazio.
- Miyuki Kanzaki: o nível 2 está vazio.
- Renji Kuroda: o nível 1 está vazio.
- Daichi Shirogane: o nível 1 está vazio.

Depois de congelar, o editor pode sair do build (já fica fora dos presets Android/Windows); os dados ficam. Ver `docs/EDITOR_RIVAIS.md`.
