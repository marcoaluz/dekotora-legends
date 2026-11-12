# REPORT_RIVAIS — rivais congelados (T-314)

Gerado pelo editor de rivais ("Congelar rivais") em 2026-11-12 00:35:01. Fonte: `game/data/rivals/<id>/` (rival.tres + nivel_1.tres + nivel_2.tres).
Regra de aparição (T-375): 1º encontro = Nível 1; do 2º em diante = Nível 2 (a etapa pode forçar um nível: o chefe pode usar o Nível 2 no duelo final).

- Rivais: **11** · com os 2 níveis prontos: **3** · níveis prontos: **8 de 22**
- Problemas: **14**

## Rivais

| Pos. | Rival | Id | Chefe | Dificuldade | Voz | Campanha | N1 | N2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Ryū | `boss_kanto` | sim (chefe 1) | difícil | aniki_m40 (provisória) | cap. 1 etapa 1 chefe (`ch1_boss_ryu`) | vazio | pronto |
| 2 | Trovão Rosa | `rival_coast` | não | fácil | anego_f30 (provisória) | — | pronto | pronto |
| 3 | Dragão de Aço | `rival_urban` | não | normal | yankii_m35 (provisória) | — | pronto | pronto |
| 4 | Lua Cromada | `rival_mountain` | não | normal | reigi_m30 (provisória) | — | pronto | pronto |
| 5 | Ryū 2 | `boss_kanto_02` | sim (chefe 1) | difícil | aniki_m40 (provisória) | — | vazio | pronto |
| 6 | Reika | `boss_punk` | sim (chefe 2) | normal | yankii_f22 (provisória) | cap. 1 etapa 2 chefe (`ch1_boss_punk`) | vazio | vazio |
| 7 | Gen | `boss_veteran` | sim (chefe 3) | normal | oyaji_m60 (provisória) | cap. 1 etapa 3 chefe (`ch1_boss_veteran`) | vazio | vazio |
| 8 | Yuma | `boss_drift` | sim (chefe 4) | difícil | kozo_m19 (provisória) | cap. 1 etapa 4 chefe (`ch1_boss_drift`) | vazio | vazio |
| 9 | Kikuno | `boss_geisha` | sim (chefe 5) | difícil | reigi_f32 (provisória) | cap. 1 etapa 5 chefe (`ch1_boss_geisha`) | vazio | vazio |
| 10 | Tōdō | `boss_suit` | sim (chefe 6) | difícil | leader_m35 (provisória) | cap. 1 etapa 6 chefe (`ch1_boss_suit`) | vazio | vazio |
| 11 | Shishido | `boss_oyabun` | sim (chefe 7) | difícil | boss_m50 (provisória) | cap. 1 etapa 7 chefe (`ch1_boss_oyabun`) | vazio | vazio |

## Poder de cada nível

| Rival | Nível | Status | Modelo | Peças | Massa (t) | Torque (N·m) | 0–100 (s) | Destaque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ryū | 1 | vazio | — | 0 | — | — | — | 0 |
| Ryū | 2 | pronto | base + jac | 28 | 14,0 | 1400 | 28,6 | 508 |
| Trovão Rosa | 1 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Trovão Rosa | 2 | pronto | pinkbox + flat_wide | 13 | 13,1 | 1400 | 26,0 | 191 |
| Dragão de Aço | 1 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Dragão de Aço | 2 | pronto | dump + flat_quad | 6 | 14,6 | 1400 | 29,3 | 106 |
| Lua Cromada | 1 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Lua Cromada | 2 | pronto | tanker + flat_wide | 7 | 15,0 | 1400 | 30,2 | 117 |
| Ryū 2 | 1 | vazio | — | 0 | — | — | — | 0 |
| Ryū 2 | 2 | pronto | base + jac | 28 | 14,0 | 1400 | 28,6 | 508 |
| Reika | 1 | vazio | — | 0 | — | — | — | 0 |
| Reika | 2 | vazio | — | 0 | — | — | — | 0 |
| Gen | 1 | vazio | — | 0 | — | — | — | 0 |
| Gen | 2 | vazio | — | 0 | — | — | — | 0 |
| Yuma | 1 | vazio | — | 0 | — | — | — | 0 |
| Yuma | 2 | vazio | — | 0 | — | — | — | 0 |
| Kikuno | 1 | vazio | — | 0 | — | — | — | 0 |
| Kikuno | 2 | vazio | — | 0 | — | — | — | 0 |
| Tōdō | 1 | vazio | — | 0 | — | — | — | 0 |
| Tōdō | 2 | vazio | — | 0 | — | — | — | 0 |
| Shishido | 1 | vazio | — | 0 | — | — | — | 0 |
| Shishido | 2 | vazio | — | 0 | — | — | — | 0 |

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

- Ryū: o nível 1 está vazio.
- Ryū 2: o nível 1 está vazio.
- Reika: o nível 1 está vazio.
- Reika: o nível 2 está vazio.
- Gen: o nível 1 está vazio.
- Gen: o nível 2 está vazio.
- Yuma: o nível 1 está vazio.
- Yuma: o nível 2 está vazio.
- Kikuno: o nível 1 está vazio.
- Kikuno: o nível 2 está vazio.
- Tōdō: o nível 1 está vazio.
- Tōdō: o nível 2 está vazio.
- Shishido: o nível 1 está vazio.
- Shishido: o nível 2 está vazio.

Depois de congelar, o editor pode sair do build (já fica fora dos presets Android/Windows); os dados ficam. Ver `docs/EDITOR_RIVAIS.md`.
