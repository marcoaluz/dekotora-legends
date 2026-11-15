"""T-423: tabela das 4 peças externas da Meshy (T-390) que viram peças da LOJA. Só dados, sem bpy.

Usada por blender/scripts/build_t423_parts.py (modelos) e tools/gen_t423_data.py (.tres e textos).
Fontes (fora do Git, plano pago da Meshy): o aro vem do FBX original (docs/Referencias/Novos Itens 3D/, 791 mil
triângulos, pipeline da T-407 com bake); escapamento, grade e para-choque vêm dos .glb já reduzidos da T-390
(game/assets/vehicles/dekotora/accessories/meshy/<src>.glb, 4.476 triângulos, cor/ORM gravados), pipeline da T-419
(sem bake: malha e UV ficam, material por triângulo pela cor e pelo metal).

Economia CONGELADA (T-423): preço, Destaque e fama mínima = faixa "incomum" do encaixe equivalente já na loja
(PROPOSTA para o Marco; docs/BALANCEAMENTO.md). Nada inventado fora dessas faixas.
"""
from __future__ import annotations

NOVOS = "docs/Referencias/Novos Itens 3D"

PARTS: dict = {
    # ---------------------------------------------------------------- aro (pipeline T-407)
    "wheel_spike_chrome": {
        "kind": "rim", "slot": "hubcaps", "zones": ["wheels"],
        "src_dir": NOVOS + "/Meshy_AI_assets_20261114_024717/"
                   "Meshy_AI_Dekotora_Chrome_Wheel_3D_20261110_image-to-3d-texture_720eb632",
        "src_name": "Dekotora_Chrome_Wheel",
        # campos do build_t407 (ver build_t407_wheels.DEFAULTS); a ponteira do cubo sai mais que o miolo
        "rim": {"flip": -1, "depth": 0.13, "spoke_m": 0.20, "chrome_val": 0.55, "tris": 3000},
        "price": 24000, "fame": 16, "fame_min": 20, "weight": 48, "dur": 70,
        "name_pt": "Aro cromado de ponteira", "name_en": "Chrome spike rim",
        "desc_pt": "Aro de aço cromado com oito janelas, dez porcas e uma ponteira cônica no cubo.",
        "desc_en": "Chrome steel rim with eight windows, ten lug nuts and a cone spike on the hub.",
    },
    # ---------------------------------------------------------------- escapamento (fit "stack")
    "stack_shield_chrome": {
        "kind": "stack", "slot": "exhaust_stacks", "zones": ["left", "right"], "src": "stack_single",
        "z_cut": 0.27,            # corta o cotovelo em J de baixo (fica o tubo reto)
        "z_ext": 0.30,            # o tubo liso entre z_cut e z_ext estica até a altura das chaminés da loja
        "height": 2.85,           # = nominal das chaminés da loja (stack_j_amber 2,81 m)
        "drop_brackets": [(0.50, 0.80), (1.06, 1.38)],   # orelhas de fixação para +x (saíam da caixa do encaixe)
        "bracket_x": 0.055, "bracket_y": -0.124,
        "tex_band": (0.33, 1.49),  # proteção furada + abraçadeiras: sempre textura (os furos não viram cromo liso)
        # sem LOD1: o colapso estraga a proteção furada (vira espinhos); LOD0 já cabe no orçamento (<= 4.500)
        "tex": 512, "lod_tex": 256, "tris": 4300, "lod": 0, "classes": ("chrome",),
        "price": 30000, "fame": 20, "fame_min": 20, "weight": 90, "dur": 60,
        "name_pt": "Chaminé com proteção furada", "name_en": "Perforated shield stack",
        "desc_pt": "Chaminé alta com proteção de calor furada, abraçadeiras e ponta em bisel com reflexo azulado de calor.",
        "desc_en": "Tall stack with a perforated heat shield, clamps and a mitred tip with a bluish heat tint.",
    },
    # ---------------------------------------------------------------- grade (fit "grille", pipeline T-419)
    "grille_crest_chrome": {
        "kind": "grille", "slot": "grille", "zones": ["front"], "src": "grille_meshy",
        "z_top": 0.28,            # tira a "tampa" de cima (vem com a frente inteira da Meshy)
        "y_cut": 0.15,            # tira a caixa de trás; o resto é achatado:
        "y_map": [(0.15, 0.0), (0.36, 0.02), (0.61, 0.09)],   # y original -> fundo (m): relevo de 9 cm
        "y0": 0.02, "fit_w": 1.36, "fit_h": 0.86, "cen": 0.15,
        "tex": 512, "lod_tex": 256, "tris": 4300, "lod": 1500, "classes": ("chrome",),
        "fit_cabs": ["chata", "jac", "curta", "canter"],
        "price": 22000, "fame": 16, "fame_min": 20, "weight": 60, "dur": 50,
        "name_pt": "Grade do brasão cromado", "name_en": "Chrome crest grille",
        "desc_pt": "Grade cromada de barras largas, brasão no meio e painéis entalhados nas laterais.",
        "desc_en": "Chrome grille with wide bars, a crest in the middle and carved side panels.",
    },
    # ---------------------------------------------------------------- para-choque (fit "bumper", pipeline T-419)
    "fb_fog_chrome": {
        "kind": "front", "slot": "front_bumper", "zones": ["front"], "src": "bumper_meshy",
        "y_cut": 0.44,            # tira as asas que iam 1 m para trás (fica 0,59 m de fundo, cabe nos 0,62 do encaixe)
        "width": 2.3,             # largura nominal (= W_NOM dos para-choques da oficina)
        # faixas na altura ORIGINAL (z da T-390) -> altura no jogo (m): TOP / MID (estica por cabine) / BOT
        "bands": (0.22, -0.22), "heights": (0.14, 0.30, 0.12), "target": 0.62,
        "signal": (0.95, 0.30), "lamp": "lamp_amber", "lamp_frac": 0.55,
        "plate_flat": (0.29, -0.19, 0.11),   # nicho da placa (meia largura, z de baixo, z de cima, originais): fica liso
        # (3.600 da Meshy + ~750 da barra e do painel de fixação densos = LOD0 <= 4.500)
        "tex": 512, "lod_tex": 256, "tris": 3600, "lod": 1500, "classes": ("chrome", "lamp"),
        "price": 29000, "fame": 18, "fame_min": 20, "weight": 300, "dur": 190,
        "name_pt": "Para-choque de neblina cromado", "name_en": "Chrome fog lamp bumper",
        "desc_pt": "Para-choque largo e cromado com faróis de neblina amarelos e fileiras de luzes âmbar que acendem à noite.",
        "desc_en": "A wide chrome bumper with yellow fog lamps and rows of amber lights that glow at night.",
    },
}

ORDER = ["wheel_spike_chrome", "stack_shield_chrome", "grille_crest_chrome", "fb_fog_chrome"]
LICENSE = "Meshy AI, plano pago (informado pelo Marco em 2026-11-14; T-390), peça da loja na T-423 (2026-11-15)"
