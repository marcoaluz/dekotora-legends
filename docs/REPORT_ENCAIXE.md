# Relatório de encaixe das peças da oficina (gerado)

Gerado por `godot --headless --path game -s res://tools_dev/report_part_fit.gd` (T-211). Não edite à mão.
Regras: `game/scripts/truck/part_fit.gd`; encaixes e zonas: `game/assets/vehicles/dekotora/truck/sockets/*.json`
(gerados por `blender/scripts/build_sockets.py`). Teste automático: `game/tests/test_part_fit.gd`.

## Matriz caminhão × lote 1 (17 deques + 14 viseiras)

| Caminhão | Deques OK | Viseiras OK | Escala deque | Escala viseira | Encaixes que se cruzam / entram em zona | Falhas |
| --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| alubox_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| alubox_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| alubox_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| alubox_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| alubox_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| base_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| base_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| base_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| base_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| base_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| base_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| canter | 17/17 | 14/14 | 0.85–0.85 | 0.90–0.90 | nenhum | nenhuma |
| carreta (guardada) | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| dump_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| dump_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| dump_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| dump_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| dump_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| dump_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| graneleira_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| graneleira_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| graneleira_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| graneleira_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| graneleira_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| graneleira_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| leve_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| leve_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| leve_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| leve_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| leve_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| leve_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| longo_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| longo_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| longo_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| longo_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| longo_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| longo_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| pinkbox_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| pinkbox_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| pinkbox_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| pinkbox_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| pinkbox_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| pinkbox_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| tanker_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| tanker_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| tanker_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| tanker_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| tanker_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| tanker_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |
| tarp_americana | 17/17 | 14/14 | 0.70–0.70 | 0.92–0.92 | nenhum | nenhuma |
| tarp_chata | 17/17 | 14/14 | 0.85–0.86 | 1.03–1.03 | nenhum | nenhuma |
| tarp_curta | 17/17 | 14/14 | 0.89–0.91 | 1.01–1.01 | nenhum | nenhuma |
| tarp_flat_quad | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| tarp_flat_wide | 17/17 | 14/14 | 1.12–1.15 | 1.15–1.15 | nenhum | nenhuma |
| tarp_jac | 17/17 | 14/14 | 0.91–0.93 | 1.06–1.06 | nenhum | nenhuma |

**Total: 1736 de 1736 combinações cabem** (peça dentro da caixa, fora da lataria e de toda zona protegida).

## Matriz caminhão × lote 2 (T-231: 11 para-choques traseiros, 7 foguetes, 3 contornos do baú)

| Caminhão | Para-choques OK | Escala | Foguetes OK | Faixa / comprimento do foguete | Contornos OK | Contorno (m: dir/esq/teto) | Falhas |
| --- | --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 12/12 | 1.03 | 7/7 | 0.29 / 8.13 m | 12/12 | 20.7/20.7/21.0 | nenhuma |
| alubox_chata | 12/12 | 1.03 | 7/7 | 0.29 / 8.16 m | 12/12 | 20.7/20.7/21.0 | nenhuma |
| alubox_curta | 12/12 | 1.03 | 7/7 | 0.29 / 9.24 m | 12/12 | 22.9/22.9/23.2 | nenhuma |
| alubox_flat_quad | 12/12 | 1.03 | 7/7 | 0.29 / 8.16 m | 12/12 | 20.7/20.7/21.0 | nenhuma |
| alubox_flat_wide | 12/12 | 1.03 | 7/7 | 0.29 / 8.16 m | 12/12 | 20.7/20.7/21.0 | nenhuma |
| alubox_jac | 12/12 | 1.03 | 7/7 | 0.29 / 9.15 m | 12/12 | 22.7/22.7/23.0 | nenhuma |
| base_americana | 12/12 | 1.08 | 7/7 | 0.29 / 7.74 m | 12/12 | 19.1/19.1/21.1 | nenhuma |
| base_chata | 12/12 | 1.08 | 7/7 | 0.29 / 7.74 m | 12/12 | 19.1/19.1/21.1 | nenhuma |
| base_curta | 12/12 | 1.08 | 7/7 | 0.29 / 8.94 m | 12/12 | 21.7/21.7/23.5 | nenhuma |
| base_flat_quad | 12/12 | 1.08 | 7/7 | 0.29 / 7.74 m | 12/12 | 19.1/19.1/21.1 | nenhuma |
| base_flat_wide | 12/12 | 1.08 | 7/7 | 0.29 / 7.74 m | 12/12 | 19.1/19.1/21.1 | nenhuma |
| base_jac | 12/12 | 1.08 | 7/7 | 0.29 / 8.39 m | 12/12 | 20.5/20.5/22.4 | nenhuma |
| canter | 12/12 | 0.95 | 7/7 | 0.29 / 4.54 m | 12/12 | 11.4/11.4/14.0 | nenhuma |
| carreta (guardada) | 12/12 | 1.03 | 7/7 | 0.29 / 13.03 m | 12/12 | 27.1/27.1/30.8 | nenhuma |
| dump_americana | 12/12 | 1.06 | só baú fechado | — | 8/8 | 12.6/12.6/0.0 | nenhuma |
| dump_chata | 12/12 | 1.06 | só baú fechado | — | 8/8 | 13.3/13.3/0.0 | nenhuma |
| dump_curta | 12/12 | 1.06 | só baú fechado | — | 8/8 | 15.1/15.1/0.0 | nenhuma |
| dump_flat_quad | 12/12 | 1.06 | só baú fechado | — | 8/8 | 13.3/13.3/0.0 | nenhuma |
| dump_flat_wide | 12/12 | 1.06 | só baú fechado | — | 8/8 | 13.3/13.3/0.0 | nenhuma |
| dump_jac | 12/12 | 1.06 | só baú fechado | — | 8/8 | 14.8/14.8/0.0 | nenhuma |
| graneleira_americana | 12/12 | 1.00 | só baú fechado | — | 8/8 | 15.1/15.1/0.0 | nenhuma |
| graneleira_chata | 12/12 | 1.00 | só baú fechado | — | 8/8 | 15.8/15.8/0.0 | nenhuma |
| graneleira_curta | 12/12 | 1.00 | só baú fechado | — | 8/8 | 18.3/18.3/0.0 | nenhuma |
| graneleira_flat_quad | 12/12 | 1.00 | só baú fechado | — | 8/8 | 15.8/15.8/0.0 | nenhuma |
| graneleira_flat_wide | 12/12 | 1.00 | só baú fechado | — | 8/8 | 15.8/15.8/0.0 | nenhuma |
| graneleira_jac | 12/12 | 1.00 | só baú fechado | — | 8/8 | 17.1/17.1/0.0 | nenhuma |
| leve_americana | 12/12 | 1.03 | 7/7 | 0.29 / 4.89 m | 12/12 | 12.4/12.4/15.0 | nenhuma |
| leve_chata | 12/12 | 1.03 | 7/7 | 0.29 / 4.94 m | 12/12 | 12.3/12.3/15.2 | nenhuma |
| leve_curta | 12/12 | 1.03 | 7/7 | 0.29 / 6.09 m | 12/12 | 14.8/14.8/17.5 | nenhuma |
| leve_flat_quad | 12/12 | 1.03 | 7/7 | 0.29 / 4.94 m | 12/12 | 12.3/12.3/15.2 | nenhuma |
| leve_flat_wide | 12/12 | 1.03 | 7/7 | 0.29 / 4.94 m | 12/12 | 12.3/12.3/15.2 | nenhuma |
| leve_jac | 12/12 | 1.03 | 7/7 | 0.29 / 5.59 m | 12/12 | 13.8/13.8/16.5 | nenhuma |
| longo_americana | 12/12 | 1.03 | 7/7 | 0.29 / 9.29 m | 12/12 | 20.7/20.7/23.8 | nenhuma |
| longo_chata | 12/12 | 1.03 | 7/7 | 0.29 / 9.34 m | 12/12 | 20.8/20.8/24.0 | nenhuma |
| longo_curta | 12/12 | 1.03 | 7/7 | 0.29 / 10.49 m | 12/12 | 23.1/23.1/26.3 | nenhuma |
| longo_flat_quad | 12/12 | 1.03 | 7/7 | 0.29 / 9.34 m | 12/12 | 20.8/20.8/24.0 | nenhuma |
| longo_flat_wide | 12/12 | 1.03 | 7/7 | 0.29 / 9.34 m | 12/12 | 20.8/20.8/24.0 | nenhuma |
| longo_jac | 12/12 | 1.03 | 7/7 | 0.29 / 9.99 m | 12/12 | 22.0/22.0/25.3 | nenhuma |
| pinkbox_americana | 12/12 | 1.03 | 7/7 | 0.29 / 7.74 m | 12/12 | 20.5/20.5/20.8 | nenhuma |
| pinkbox_chata | 12/12 | 1.03 | 7/7 | 0.29 / 7.74 m | 12/12 | 20.5/20.5/20.8 | nenhuma |
| pinkbox_curta | 12/12 | 1.03 | 7/7 | 0.29 / 8.69 m | 12/12 | 22.5/22.5/22.8 | nenhuma |
| pinkbox_flat_quad | 12/12 | 1.03 | 7/7 | 0.29 / 7.74 m | 12/12 | 20.5/20.5/20.8 | nenhuma |
| pinkbox_flat_wide | 12/12 | 1.03 | 7/7 | 0.29 / 7.74 m | 12/12 | 20.5/20.5/20.8 | nenhuma |
| pinkbox_jac | 12/12 | 1.03 | 7/7 | 0.29 / 8.59 m | 12/12 | 22.3/22.3/22.6 | nenhuma |
| tanker_americana | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_chata | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_curta | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_flat_quad | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_flat_wide | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_jac | 12/12 | 0.97 | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_americana | 12/12 | 1.03 | só baú fechado | — | 8/8 | 15.5/15.5/0.0 | nenhuma |
| tarp_chata | 12/12 | 1.03 | só baú fechado | — | 8/8 | 16.3/16.3/0.0 | nenhuma |
| tarp_curta | 12/12 | 1.03 | só baú fechado | — | 8/8 | 18.4/18.4/0.0 | nenhuma |
| tarp_flat_quad | 12/12 | 1.03 | só baú fechado | — | 8/8 | 16.3/16.3/0.0 | nenhuma |
| tarp_flat_wide | 12/12 | 1.03 | só baú fechado | — | 8/8 | 16.3/16.3/0.0 | nenhuma |
| tarp_jac | 12/12 | 1.03 | só baú fechado | — | 8/8 | 18.2/18.2/0.0 | nenhuma |

Lote 2: **1424 de 1424** combinações cabem. Para-choque traseiro: largura do baú, atrás de tudo o que fica
embaixo dele (substitui o para-choque e as lanternas de fábrica de baixo: leva lanternas próprias e a caixa da
placa), topo a 0,93 m (abaixo das setas). Foguete e contorno: faixas medidas por raios na lataria real
(`truck_measure.box_edges`); conferidos vértice a vértice (`StripFit.problems`).

## Matriz caminhão × pinturas (T-232: 12 murais com os 2 lados, 12 traseiras, 9 tetos)

| Caminhão | Murais OK | Lateral (m) | Traseiras OK | Traseira (m) | Tetos OK | Teto (m) | Falhas |
| --- | --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 30/30 | 8.15 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.18 | nenhuma |
| alubox_chata | 30/30 | 8.20 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.20 | nenhuma |
| alubox_curta | 30/30 | 9.28 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 9.28 | nenhuma |
| alubox_flat_quad | 30/30 | 8.20 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.20 | nenhuma |
| alubox_flat_wide | 30/30 | 8.20 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.20 | nenhuma |
| alubox_jac | 30/30 | 9.18 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 9.20 | nenhuma |
| base_americana | 30/30 | 8.13 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 8.15 | nenhuma |
| base_chata | 30/30 | 8.13 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 8.15 | nenhuma |
| base_curta | 30/30 | 9.40 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 9.38 | nenhuma |
| base_flat_quad | 30/30 | 8.13 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 8.15 | nenhuma |
| base_flat_wide | 30/30 | 8.13 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 8.15 | nenhuma |
| base_jac | 30/30 | 8.82 × 1.98 | 40/40 | 2.40 × 1.90 | 13/13 | 2.42 × 8.80 | nenhuma |
| canter | 30/30 | 4.42 × 1.73 | 40/40 | 2.10 × 1.83 | 13/13 | 2.17 × 4.83 | nenhuma |
| carreta (guardada) | 30/30 | 13.05 × 1.85 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 13.07 | nenhuma |
| dump_americana | 30/30 | 6.60 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| dump_chata | 30/30 | 6.65 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| dump_curta | 30/30 | 7.55 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| dump_flat_quad | 30/30 | 6.65 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| dump_flat_wide | 30/30 | 6.65 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| dump_jac | 30/30 | 7.42 × 1.08 | 40/40 | 2.45 × 1.10 | 0/0 | — | nenhuma |
| graneleira_americana | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| graneleira_chata | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| graneleira_curta | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| graneleira_flat_quad | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| graneleira_flat_wide | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| graneleira_jac | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| leve_americana | 30/30 | 4.80 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 5.10 | nenhuma |
| leve_chata | 30/30 | 4.80 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 5.20 | nenhuma |
| leve_curta | 30/30 | 6.03 × 1.80 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 6.38 | nenhuma |
| leve_flat_quad | 30/30 | 4.80 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 5.20 | nenhuma |
| leve_flat_wide | 30/30 | 4.80 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 5.20 | nenhuma |
| leve_jac | 30/30 | 5.45 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 5.85 | nenhuma |
| longo_americana | 30/30 | 9.20 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 9.53 | nenhuma |
| longo_chata | 30/30 | 9.20 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 9.60 | nenhuma |
| longo_curta | 30/30 | 10.43 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 10.78 | nenhuma |
| longo_flat_quad | 30/30 | 9.20 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 9.60 | nenhuma |
| longo_flat_wide | 30/30 | 9.20 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 9.60 | nenhuma |
| longo_jac | 30/30 | 9.85 × 1.70 | 40/40 | 2.27 × 1.88 | 13/13 | 2.38 × 10.25 | nenhuma |
| pinkbox_americana | 30/30 | 7.90 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.00 | nenhuma |
| pinkbox_chata | 30/30 | 7.90 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.00 | nenhuma |
| pinkbox_curta | 30/30 | 9.00 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 9.03 | nenhuma |
| pinkbox_flat_quad | 30/30 | 7.90 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.00 | nenhuma |
| pinkbox_flat_wide | 30/30 | 7.90 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.00 | nenhuma |
| pinkbox_jac | 30/30 | 8.82 × 2.23 | 40/40 | 2.27 × 2.13 | 13/13 | 2.38 × 8.93 | nenhuma |
| tanker_americana | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_chata | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_curta | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_flat_quad | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_flat_wide | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tanker_jac | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_americana | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_chata | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_curta | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_flat_quad | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_flat_wide | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |
| tarp_jac | só baú fechado | — | só baú fechado | — | só baú fechado | — | nenhuma |

Pinturas: **3076 de 3076** combinações cabem (os murais contam os 2 lados numa combinação). Cada face é um retângulo
medido por raios no plano real da lataria (`blender/scripts/lib/paint_measure.py`), por dentro do contorno de LED;
a arte nunca sai espelhada (u × v = normal) e fica fora das zonas protegidas (a traseira é tinta na porta: isenta só
de `rear_doors`). Conferido por `PaintFit.problems`.

## Matriz caminhão × lote 4 (T-233: 11 para-choques da frente, 6 retrovisores, 3 escadas; T-265: 8 saias grandes)

| Caminhão | Para-choques OK | Altura livre / faixa do meio | Retrovisores OK | Escadas OK | Saias OK | Trechos da saia (dir., m) | Falhas |
| --- | --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.61 + 1.75 + 0.74 + 1.09 | nenhuma |
| alubox_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.65 + 1.77 + 0.76 + 1.10 | nenhuma |
| alubox_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.73 + 1.77 + 0.76 + 1.10 | nenhuma |
| alubox_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.65 + 1.77 + 0.76 + 1.10 | nenhuma |
| alubox_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.65 + 1.77 + 0.76 + 1.10 | nenhuma |
| alubox_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.63 + 1.75 + 0.74 + 1.09 | nenhuma |
| base_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.50 + 1.73 + 0.68 + 1.14 | nenhuma |
| base_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.50 + 1.73 + 0.68 + 1.14 | nenhuma |
| base_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.77 + 1.73 + 0.68 + 1.14 | nenhuma |
| base_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.50 + 1.73 + 0.68 + 1.14 | nenhuma |
| base_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.50 + 1.73 + 0.68 + 1.14 | nenhuma |
| base_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.21 + 1.73 + 0.70 + 1.15 | nenhuma |
| canter | 11/11 | 0.37 m / ×0.92 | 6/6 | 3/3 | 8/8 | 2.98 + 1.49 | nenhuma |
| carreta (guardada) | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 0.92 + 0.54 + 5.34 + 0.74 + 0.74 + 1.09 | nenhuma |
| dump_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 4.82 | nenhuma |
| dump_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 4.83 | nenhuma |
| dump_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 1.19 + 4.83 | nenhuma |
| dump_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 4.83 | nenhuma |
| dump_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 4.83 | nenhuma |
| dump_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 1.13 + 4.83 | nenhuma |
| graneleira_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.39 + 1.77 + 0.74 + 1.09 | nenhuma |
| graneleira_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.39 + 1.77 + 0.74 + 1.09 | nenhuma |
| graneleira_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.57 + 1.75 + 0.74 + 1.10 | nenhuma |
| graneleira_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.39 + 1.77 + 0.74 + 1.09 | nenhuma |
| graneleira_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.39 + 1.77 + 0.74 + 1.09 | nenhuma |
| graneleira_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.05 + 1.75 + 0.74 + 1.10 | nenhuma |
| leve_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.45 + 0.45 + 1.09 | nenhuma |
| leve_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.48 + 0.45 + 1.09 | nenhuma |
| leve_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.69 + 0.45 + 1.09 | nenhuma |
| leve_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 0.45 + 1.09 | nenhuma |
| leve_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 0.45 + 1.09 | nenhuma |
| leve_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.19 + 0.47 + 1.10 | nenhuma |
| longo_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.45 + 1.85 + 0.74 + 0.74 + 1.09 | nenhuma |
| longo_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.48 + 1.85 + 0.74 + 0.74 + 1.09 | nenhuma |
| longo_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.69 + 1.85 + 0.74 + 0.74 + 1.09 | nenhuma |
| longo_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 1.85 + 0.74 + 0.74 + 1.09 | nenhuma |
| longo_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 1.85 + 0.74 + 0.74 + 1.09 | nenhuma |
| longo_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.19 + 1.87 + 0.76 + 0.76 + 1.10 | nenhuma |
| pinkbox_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.48 + 1.75 + 0.74 + 1.09 | nenhuma |
| pinkbox_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.48 + 1.75 + 0.74 + 1.09 | nenhuma |
| pinkbox_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.50 + 1.75 + 0.74 + 1.09 | nenhuma |
| pinkbox_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 1.75 + 0.74 + 1.09 | nenhuma |
| pinkbox_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.48 + 1.75 + 0.74 + 1.09 | nenhuma |
| pinkbox_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.42 + 1.77 + 0.74 + 1.09 | nenhuma |
| tanker_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | sem lugar atrás da porta | 8/8 | 1.43 + 4.88 | nenhuma |
| tanker_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.47 + 4.89 | nenhuma |
| tanker_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.55 + 4.88 | nenhuma |
| tanker_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.47 + 4.89 | nenhuma |
| tanker_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.47 + 4.89 | nenhuma |
| tanker_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.47 + 4.89 | nenhuma |
| tarp_americana | 11/11 | 0.75 m / ×1.58 | 6/6 | 3/3 | 8/8 | 1.42 + 0.98 + 1.94 + 1.88 | nenhuma |
| tarp_chata | 11/11 | 0.89 m / ×1.64 | 6/6 | 3/3 | 8/8 | 1.42 + 0.98 + 1.94 + 1.88 | nenhuma |
| tarp_curta | 11/11 | 0.45 m / ×1.04 | 6/6 | 3/3 | 8/8 | 2.14 + 0.48 + 1.50 + 0.66 + 0.68 + 1.36 | nenhuma |
| tarp_flat_quad | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.42 + 0.98 + 1.94 + 1.88 | nenhuma |
| tarp_flat_wide | 11/11 | 0.34 m / ×0.48 | 6/6 | 3/3 | 8/8 | 1.42 + 0.98 + 1.94 + 1.88 | nenhuma |
| tarp_jac | 11/11 | 0.53 m / ×1.33 | 6/6 | 3/3 | 8/8 | 2.12 + 0.52 + 1.47 + 0.67 + 0.67 + 1.37 | nenhuma |

Lote 4: **1537 de 1537** combinações cabem (a carreta guardada não conta). Para-choque: encosta na frente do
nariz de fábrica, entre 0,16 m do chão e 3 cm abaixo do farol mais baixo; a faixa do meio estica/encolhe (coluna
"faixa do meio", para o leque de 0,42 m). Retrovisor (T-263): base colada na coluna do para-brisa medida por
raios (chapa + espaçador em cada ponto de fixação, sem vão, nunca no vidro nem na porta), até 0,50 m para fora; o
espelho de fábrica some inteiro. Escada (T-263, capturas 111–113): na LATERAL da cabine, logo atrás da porta e do
vidro dela, inclinada com a lateral, com espaçadores até a lataria, estribo embaixo e caixa de LED acima do teto
(T-267: na americana e no Canter a porta vai até o fim da cabine e a escada vai na LATERAL DA CARGA, logo atrás da
quina da frente, por fora do contorno de LED e entre as luzes de marcação; o tanque fica sem escada: lateral curva).
Saia (T-265, capturas 085–094): da frente do baú até a traseira (também atrás da roda de trás), de embaixo do baú até
0,22 m do chão, com recorte em ARCO em volta de cada roda (pneu + 7 cm, maior onde o para-lama de fábrica pede);
tanque, bateria, degraus e postes da lona cortam a saia (medido por raios na altura que a saia ocupa). A zona da roda
é o cilindro do pneu + 3 cm. Coluna "Trechos da saia": comprimento de cada trecho do lado direito, da frente para trás.
Conferido vértice a vértice (`FrameFit.problems`) e, no retrovisor e na escada, CONTATO por raios na malha
real (`FrameContact`: haste ≤ 6 mm no ponto que encosta e canto solto ≤ 2,2 cm; espaçador da escada ≤ 1 cm).

## Matriz caminhão × para-choques grandes (T-264: 5 peças com abas até a roda, capturas 054–062)

| Caminhão | Grandes OK | Altura livre | Aba (dir. / esq., m atrás das costas) | Lado de dentro da aba (x, m) | Para por | Falhas |
| --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| alubox_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| alubox_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| alubox_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| alubox_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| alubox_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| base_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| base_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| base_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| base_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| base_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| base_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| canter | 5/5 | 0.37 m | 0.65 / 0.65 | 1.066 / 1.066 | roda/paralama | nenhuma |
| carreta (guardada) | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| dump_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| dump_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| dump_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| dump_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| dump_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| dump_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| graneleira_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| graneleira_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| graneleira_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| graneleira_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| graneleira_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| graneleira_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| leve_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| leve_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| leve_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| leve_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| leve_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| leve_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| longo_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| longo_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| longo_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| longo_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| longo_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| longo_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| pinkbox_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| pinkbox_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| pinkbox_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| pinkbox_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| pinkbox_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| pinkbox_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| tanker_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| tanker_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| tanker_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| tanker_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| tanker_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| tanker_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |
| tarp_americana | 5/5 | 0.75 m | 0.34 / 0.34 | 1.242 / 1.224 | roda/paralama | nenhuma |
| tarp_chata | 5/5 | 0.89 m | 0.39 / 0.39 | 1.208 / 1.208 | porta | nenhuma |
| tarp_curta | 5/5 | 0.45 m | 0.75 / 0.75 | 1.209 / 1.209 | roda/paralama | nenhuma |
| tarp_flat_quad | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| tarp_flat_wide | 5/5 | 0.34 m | 0.80 / 0.80 | 1.274 / 1.274 | roda/paralama | nenhuma |
| tarp_jac | 5/5 | 0.53 m | 0.40 / 0.40 | 1.267 / 1.267 | porta | nenhuma |

Para-choques grandes: **275 de 275** combinações cabem (a carreta guardada não conta). A peça encosta na frente do
nariz (como a T-233) e cresce até 0,62–0,82 m de altura onde o farol deixa; as ABAS dobram a quina e correm pela
lateral até a roda da frente (zona da roda − 2 cm), ou até a frente da porta quando o para-choque passa da altura dela
(zona `door_*` começa em 0,62 m), ou antes de um paralama/degrau que sai mais de 5 cm (`truck_measure._wrap`, raios).
O lado de dentro da aba fica 4 mm fora da lataria mais saliente; uma tampa fecha o vão da quina arredondada (perfil
medido). Conferido vértice a vértice nas caixas (frente + 2 abas + 2 tampas) e CONTATO por raios (`FrameContact._bumper`:
costas ≤ 1,2 cm do nariz, aba ≤ 1,2 cm da lateral em algum ponto e sem entrar nela).

## Matriz caminhão × lote 5 (T-234: grades, escapamentos, buzinas, calotas e interiores)

| Caminhão | Grades OK | Escapamentos OK | Buzinas OK | Calotas OK | Interiores OK | Falhas |
| --- | --- | --- | --- | --- | --- | --- |
| alubox_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| alubox_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| alubox_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| alubox_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| alubox_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| alubox_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| base_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| base_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| base_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| base_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| base_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| base_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| canter | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| carreta (guardada) | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| dump_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| dump_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| dump_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| dump_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| dump_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| dump_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| graneleira_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| graneleira_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| graneleira_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| graneleira_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| graneleira_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| graneleira_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| leve_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| leve_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| leve_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| leve_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| leve_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| leve_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| longo_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| longo_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| longo_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| longo_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| longo_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| longo_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| pinkbox_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| pinkbox_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| pinkbox_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| pinkbox_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| pinkbox_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| pinkbox_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tanker_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| tanker_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tanker_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tanker_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tanker_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tanker_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tarp_americana | 1/1 | 3/3 | — | 3/3 | 3/3 | nenhuma |
| tarp_chata | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tarp_curta | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tarp_flat_quad | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tarp_flat_wide | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |
| tarp_jac | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | nenhuma |

Lote 5: **762 de 762** combinações cabem (a carreta guardada não conta). Grade: encosta na frente da cabine entre os
faróis e estica na caixa de cada cabine. Escapamento: no vão entre a cabine e a carga. Buzina: no topo da carga
(caçamba sem topo plano não tem). Calota: em cada roda de fora. Interior: pintura no retângulo do para-brisa (`PaintFit`).
Conferido vértice a vértice (`Lot5Fit.problems`, `Lot5Fit.wheel_problems`). T-272 e4a: cada grade só nas cabines da
família dela (`PartDef.fit_cabs`); nas cabines planas HAYATE a grade cobre o painel da grade de fábrica.

## Matriz caminhão × frente da T-272 etapa 4a (extensões, faróis auxiliares, frisos; para-choque de fábrica)

| Caminhão | Extensões OK | Faróis auxiliares | Frisos OK | Falhas |
| --- | --- | --- | --- | --- |
| alubox_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| alubox_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| alubox_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| alubox_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| alubox_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| alubox_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| base_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| base_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| base_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| base_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| base_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| base_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| canter | 5/5 | 5/5 | 3/3 | nenhuma |
| carreta (guardada) | 5/5 | 5/5 | 3/3 | nenhuma |
| dump_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| dump_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| dump_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| dump_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| dump_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| dump_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| graneleira_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| graneleira_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| graneleira_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| graneleira_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| graneleira_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| graneleira_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| leve_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| leve_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| leve_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| leve_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| leve_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| leve_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| longo_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| longo_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| longo_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| longo_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| longo_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| longo_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| pinkbox_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| pinkbox_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| pinkbox_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| pinkbox_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| pinkbox_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| pinkbox_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| tanker_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| tanker_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| tanker_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| tanker_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| tanker_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| tanker_jac | 5/5 | 5/5 | 3/3 | nenhuma |
| tarp_americana | 5/5 | 5/5 | não cabe (sem chapa reta) | nenhuma |
| tarp_chata | 5/5 | 5/5 | 3/3 | nenhuma |
| tarp_curta | 5/5 | 5/5 | 3/3 | nenhuma |
| tarp_flat_quad | 5/5 | 5/5 | 3/3 | nenhuma |
| tarp_flat_wide | 5/5 | 5/5 | 3/3 | nenhuma |
| tarp_jac | 5/5 | 5/5 | 3/3 | nenhuma |

Frente T-272 e4a: **688 de 688** combinações cabem (a carreta guardada não conta). Conferido por raios
(`FrontFit.problems`): encosta no para-choque/na chapa (≤ 1,2 cm, sem entrar), nenhum vértice em zona protegida e a
extensão acima de 0,14 m do chão. Com cada para-choque da oficina: `game/tests/test_front_t272.gd`.

## Matriz caminhão × neon de chão entre as rodas (T-291: 4 modelos, os 2 lados)

| Caminhão | Neon OK | Altura da linha | Trechos direita (m) | Trechos esquerda (m) | Falhas |
| --- | --- | --- | --- | --- | --- |
| alubox_americana | 4/4 | 0.34 m | 0.58 + 1.44 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| alubox_chata | 4/4 | 0.34 m | 0.61 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| alubox_curta | 4/4 | 0.34 m | 1.69 + 1.46 + 0.33 + 0.79 | 0.93 + 1.80 + 0.33 + 0.79 | nenhuma |
| alubox_flat_quad | 4/4 | 0.34 m | 0.61 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| alubox_flat_wide | 4/4 | 0.34 m | 0.61 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| alubox_jac | 4/4 | 0.34 m | 1.60 + 1.45 + 0.33 + 0.79 | 0.84 + 1.81 + 0.33 + 0.79 | nenhuma |
| base_americana | 4/4 | 0.34 m | 0.46 + 1.46 + 0.33 + 0.87 | 1.80 + 0.33 + 0.87 | nenhuma |
| base_chata | 4/4 | 0.34 m | 0.46 + 1.46 + 0.33 + 0.87 | 1.80 + 0.33 + 0.87 | nenhuma |
| base_curta | 4/4 | 0.34 m | 1.73 + 1.46 + 0.33 + 0.87 | 0.97 + 1.80 + 0.33 + 0.87 | nenhuma |
| base_flat_quad | 4/4 | 0.34 m | 0.46 + 1.46 + 0.33 + 0.87 | 1.80 + 0.33 + 0.87 | nenhuma |
| base_flat_wide | 4/4 | 0.34 m | 0.46 + 1.46 + 0.33 + 0.87 | 1.80 + 0.33 + 0.87 | nenhuma |
| base_jac | 4/4 | 0.34 m | 1.18 + 1.45 + 0.33 + 0.87 | 0.42 + 1.81 + 0.33 + 0.87 | nenhuma |
| canter | 4/4 | 0.29 m | 2.47 + 0.99 | 0.99 | nenhuma |
| carreta (guardada) | 4/4 | 0.34 m | 0.62 + 4.93 + 0.33 + 0.33 + 0.79 | 0.62 + 4.93 + 0.33 + 0.33 + 0.79 | nenhuma |
| dump_americana | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| dump_chata | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| dump_curta | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| dump_flat_quad | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| dump_flat_wide | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| dump_jac | 4/4 | 0.34 m | 1.45 + 0.33 + 0.51 | 1.81 + 0.33 + 0.51 | nenhuma |
| graneleira_americana | 4/4 | 0.34 m | 0.36 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| graneleira_chata | 4/4 | 0.34 m | 0.36 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| graneleira_curta | 4/4 | 0.34 m | 1.53 + 1.45 + 0.33 + 0.79 | 0.77 + 1.81 + 0.33 + 0.79 | nenhuma |
| graneleira_flat_quad | 4/4 | 0.34 m | 0.36 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| graneleira_flat_wide | 4/4 | 0.34 m | 0.36 + 1.46 + 0.33 + 0.79 | 1.80 + 0.33 + 0.79 | nenhuma |
| graneleira_jac | 4/4 | 0.34 m | 1.00 + 1.45 + 0.33 + 0.79 | 1.81 + 0.33 + 0.79 | nenhuma |
| leve_americana | 4/4 | 0.34 m | 0.42 + 0.79 | 0.51 + 0.79 | nenhuma |
| leve_chata | 4/4 | 0.34 m | 0.45 + 0.79 | 0.51 + 0.79 | nenhuma |
| leve_curta | 4/4 | 0.34 m | 1.66 + 0.79 | 0.90 + 0.51 + 0.79 | nenhuma |
| leve_flat_quad | 4/4 | 0.34 m | 0.45 + 0.79 | 0.51 + 0.79 | nenhuma |
| leve_flat_wide | 4/4 | 0.34 m | 0.45 + 0.79 | 0.51 + 0.79 | nenhuma |
| leve_jac | 4/4 | 0.34 m | 1.15 + 0.79 | 0.39 + 0.50 + 0.79 | nenhuma |
| longo_americana | 4/4 | 0.34 m | 0.42 + 1.55 + 0.33 + 0.33 + 0.79 | 1.91 + 0.33 + 0.33 + 0.79 | nenhuma |
| longo_chata | 4/4 | 0.34 m | 0.45 + 1.55 + 0.33 + 0.33 + 0.79 | 1.91 + 0.33 + 0.33 + 0.79 | nenhuma |
| longo_curta | 4/4 | 0.34 m | 1.66 + 1.55 + 0.33 + 0.33 + 0.79 | 0.90 + 1.91 + 0.33 + 0.33 + 0.79 | nenhuma |
| longo_flat_quad | 4/4 | 0.34 m | 0.45 + 1.55 + 0.33 + 0.33 + 0.79 | 1.91 + 0.33 + 0.33 + 0.79 | nenhuma |
| longo_flat_wide | 4/4 | 0.34 m | 0.45 + 1.55 + 0.33 + 0.33 + 0.79 | 1.91 + 0.33 + 0.33 + 0.79 | nenhuma |
| longo_jac | 4/4 | 0.34 m | 1.15 + 1.56 + 0.33 + 0.33 + 0.79 | 0.39 + 1.90 + 0.33 + 0.33 + 0.79 | nenhuma |
| pinkbox_americana | 4/4 | 0.34 m | 0.45 + 1.45 + 0.33 + 0.79 | 1.81 + 0.33 + 0.79 | nenhuma |
| pinkbox_chata | 4/4 | 0.34 m | 0.45 + 1.45 + 0.33 + 0.79 | 1.81 + 0.33 + 0.79 | nenhuma |
| pinkbox_curta | 4/4 | 0.34 m | 1.47 + 1.45 + 0.33 + 0.79 | 0.71 + 1.81 + 0.33 + 0.79 | nenhuma |
| pinkbox_flat_quad | 4/4 | 0.34 m | 0.45 + 1.45 + 0.33 + 0.79 | 1.81 + 0.33 + 0.79 | nenhuma |
| pinkbox_flat_wide | 4/4 | 0.34 m | 0.45 + 1.45 + 0.33 + 0.79 | 1.81 + 0.33 + 0.79 | nenhuma |
| pinkbox_jac | 4/4 | 0.34 m | 1.38 + 1.46 + 0.33 + 0.79 | 0.63 + 1.80 + 0.33 + 0.79 | nenhuma |
| tanker_americana | 4/4 | 0.34 m | 0.40 + 1.45 + 0.33 + 0.57 | 1.81 + 0.33 + 0.57 | nenhuma |
| tanker_chata | 4/4 | 0.34 m | 0.43 + 1.46 + 0.33 + 0.57 | 1.80 + 0.33 + 0.57 | nenhuma |
| tanker_curta | 4/4 | 0.34 m | 1.52 + 1.45 + 0.33 + 0.57 | 0.76 + 1.81 + 0.33 + 0.57 | nenhuma |
| tanker_flat_quad | 4/4 | 0.34 m | 0.43 + 1.46 + 0.33 + 0.57 | 1.80 + 0.33 + 0.57 | nenhuma |
| tanker_flat_wide | 4/4 | 0.34 m | 0.43 + 1.46 + 0.33 + 0.57 | 1.80 + 0.33 + 0.57 | nenhuma |
| tanker_jac | 4/4 | 0.34 m | 1.43 + 1.46 + 0.33 + 0.57 | 0.67 + 1.80 + 0.33 + 0.57 | nenhuma |
| tarp_americana | 4/4 | 0.34 m | 0.39 + 0.78 + 0.37 + 0.71 | 1.14 + 0.37 + 0.71 | nenhuma |
| tarp_chata | 4/4 | 0.34 m | 0.39 + 0.78 + 0.37 + 0.71 | 1.14 + 0.37 + 0.71 | nenhuma |
| tarp_curta | 4/4 | 0.34 m | 1.42 + 0.84 + 0.70 | 0.66 + 0.64 + 0.86 + 0.70 | nenhuma |
| tarp_flat_quad | 4/4 | 0.34 m | 0.39 + 0.78 + 0.37 + 0.71 | 1.14 + 0.37 + 0.71 | nenhuma |
| tarp_flat_wide | 4/4 | 0.34 m | 0.39 + 0.78 + 0.37 + 0.71 | 1.14 + 0.37 + 0.71 | nenhuma |
| tarp_jac | 4/4 | 0.34 m | 1.33 + 0.32 + 0.81 + 0.71 | 0.57 + 0.68 + 0.81 + 0.71 | nenhuma |

Neon de chão T-291: **220 de 220** combinações cabem (a carreta guardada não conta). Nos trechos livres medidos do
baixo da lateral (os da saia), 20 cm para dentro, cortado pelo pneu de cada roda na altura da peça (+7 cm) e pelo que
está na linha (tabela `truck/underglow_fit.json`, `tools_dev/measure_underglow_t291.gd`); topo 5 cm abaixo do eixo
(para-lamas acima). Conferido (`UnderglowCheck.problems`): nenhum vértice no pneu/zona protegida, nada abaixo de
0,15 m (fora a mancha no chão) e nenhum elemento cruza a lataria/chassi. Com as peças vizinhas: `test_underglow_t291.gd`.

**Total geral (lotes 1, 2, 4, 5, para-choques grandes, pinturas, frente T-272 e4a e neon de chão T-291): 9718 de 9718 combinações cabem.**

## Falhas

Nenhuma. (Na 1ª rodada o teste reprovou ~70 combinações: deques 2–3 cm mais largos que a caixa e canhões fundos
demais na cabine americana; corrigido no Blender: largura nominal = largura real da peça; canhões medidos pela
largura do teto. Imagem das caixas e zonas: `docs/capturas_t211/encaixes_zonas.png`.)

## Zonas protegidas e encaixes (exemplos)

**base_chata**: windshield, headlight_l, headlight_r, front_lamp_l, front_lamp_r, blinker_front_l, blinker_rear_l, blinker_front_r, blinker_rear_r, rear_lamp_l, rear_lamp_r, front_plate, rear_plate, door_l, door_r, wheel_f_L, wheel_f_R, wheel_r_L_1, wheel_r_L_3, wheel_r_R_1, wheel_r_R_3, rear_doors
encaixes: andon (seat), visor (seat), mirror_stay_r (stay), mirror_stay_l (stay), front_bumper (bumper), grille (grille), exhaust_stacks_r (point), exhaust_stacks_l (point), ladder_r (ladder), ladder_l (ladder), rocket_r (stretch), rocket_l (stretch), box_light_r (strips), box_light_l (strips), box_light_top (strips), box_light_rear (strips), side_skirts_r (skirt), side_skirts_l (skirt), rear_bumper (uniform), fenders_r (fender), fenders_l (fender), plate_front (plate), plate_rear (plate), mural_r (face), mural_l (face), roof_paint (face), rear_paint (face), hubcaps (none), decals (none), horn_r (horn), horn_l (horn), interior (face), front_lip (lip), aux_lights (aux), front_trim (trim)
**canter**: windshield, headlight_l, headlight_r, front_lamp_l, front_lamp_r, blinker_front_l, blinker_rear_l, blinker_front_r, blinker_rear_r, rear_lamp_l, rear_lamp_r, front_plate, rear_plate, door_l, door_r, wheel_f_L, wheel_f_R, wheel_r_L_1, wheel_r_R_1, rear_doors
encaixes: andon (seat), visor (seat), mirror_stay_r (stay), mirror_stay_l (stay), front_bumper (bumper), grille (grille), exhaust_stacks_r (point), exhaust_stacks_l (point), ladder_r (ladder), ladder_l (ladder), rocket_r (stretch), rocket_l (stretch), box_light_r (strips), box_light_l (strips), box_light_top (strips), box_light_rear (strips), side_skirts_r (skirt), side_skirts_l (skirt), rear_bumper (uniform), fenders_r (fender), fenders_l (fender), plate_front (plate), plate_rear (plate), mural_r (face), mural_l (face), roof_paint (face), rear_paint (face), hubcaps (none), decals (none), horn_r (horn), horn_l (horn), interior (face), front_lip (lip), aux_lights (aux), front_trim (trim)

Isenções declaradas: `front_plate` (a placa fica em cima do para-choque) e `blinker_front_*` (o para-choque novo
leva a seta junto) para `front_bumper`; `rear_plate` e `rear_lamp_*` (T-231: a peça leva lanternas e caixa da
placa próprias) para `rear_bumper`; rodas para `hubcaps`; `rear_doors` para `rear_paint` (T-232: tinta na porta).
T-233: o para-choque da frente leva a seta (pontos SIGNAL_L/R) e a caixa da placa; o espelho de fábrica (caixa
`hide` do encaixe `mirror_stay_*`) some enquanto a haste está montada.

