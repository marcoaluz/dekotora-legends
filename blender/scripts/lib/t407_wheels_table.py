"""T-407: tabela das 6 rodas da Meshy (lote 1). Só dados, sem bpy. Usada por build_t407_wheels.py e tools/gen_t407_data.py.

Campos: id (= id da peça e do catálogo; prefixo "wheel_" para ficar depois das outras peças fora da loja na ordem
alfabética do sorteio do test_part_overlap), src (pasta do refino em docs/Referencias/Meshy lote1), task/preview_task
(ids da Meshy), use, e os ajustes do build (ver build_t407_wheels.DEFAULTS). `flip` = lado da face de ver, conferido
na folha (o automático do build acerta nas 6; fica fixo aqui para o resultado não depender da heurística).
"""
from __future__ import annotations

WHEELS: list = [
    {"id": "wheel_chrome_spokes", "flip": 1, "src": "w1_spokes_refine", "task": "01a1db40-a625-741c-9e5f-0b773e8a7d6c",
     "preview_task": "01a1db36-8180-722c-a4c5-0bc49dfb33ca", "chrome_all": True,
     "use": "roda cromada de 8 raios largos, porcas e tampa do cubo (tudo cromo do jogo)",
     "name_pt": "Roda cromada de raios", "name_en": "Chrome spoke wheel"},
    {"id": "wheel_deep_dish", "flip": 1, "src": "w2_deepdish_refine", "task": "01a1db40-b85b-75fa-94a7-49e4e118fc59",
     "preview_task": "01a1db3b-fae7-737f-810d-41f2e87c17cf", "chrome_val": 0.62,
     "use": "prato fundo: aba larga cromada com rebites, 14 raios pretos recuados, porcas e cubo cromados",
     "name_pt": "Roda prato fundo", "name_en": "Deep dish wheel"},
    {"id": "wheel_star", "flip": 1, "src": "w3_star_refine", "task": "01a1db40-c936-72a3-acc3-b27310d2aec7",
     "preview_task": "01a1db3c-0c80-72b3-87f3-0cef6142e60d", "lip": 0.95, "wall_cls": 1,
     "use": "estrela de 5 pontas dourada no miolo, aba cromada",
     "name_pt": "Roda estrela", "name_en": "Star wheel"},
    {"id": "wheel_turbine", "flip": 1, "src": "w4_turbine_refine", "task": "01a1db40-da28-729a-b3a8-fce3c3973ab7",
     "preview_task": "01a1db3c-1c74-741c-8682-2f53024793ee",
     "use": "turbina: 20 pás curvas cromadas em volta do cubo",
     "name_pt": "Roda turbina", "name_en": "Turbine wheel"},
    {"id": "wheel_neon", "flip": -1, "src": "w5_neon_refine", "task": "01a1db40-e8c0-72ae-8c86-7e80f326caf6",
     "preview_task": "01a1db3c-2cdc-704a-b189-54ee1630e031", "neon_hue": [0.42, 0.62], "lamp": "lamp_cyan", "disc_q": 90.0,
     "use": "roda preta de 9 raios finos com filetes de neon (a luz é do jogo: máscara por código)",
     "name_pt": "Roda neon", "name_en": "Neon wheel"},
    {"id": "wheel_rusty_work", "flip": -1, "src": "w6_rusty_refine", "task": "01a1db40-fa92-7780-ac16-57a346104f4a",
     "preview_task": "01a1db3c-3fac-7452-a617-dcdb4024be71", "chrome": False, "gold": False,
     "use": "roda de aço de trabalho, pintura vermelha gasta e ferrugem (só textura, sem cromo)",
     "name_pt": "Roda enferrujada de trabalho", "name_en": "Rusty work wheel"},
]
