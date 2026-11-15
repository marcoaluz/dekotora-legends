"""T-421: 10 peças da Meshy (lote dos chefes Daichi e Renji) viram peças exclusivas do jogo.

Daichi (boss_oyabun):
  deck_torii_daichi        topo: portal torii dourado com dois dragões e lanternas vermelhas (lamp_ruby, acendem em onda)
                           num estrado de laca com neon vermelho; deque (andon), alternativa do deck_oyabun_daichi
  visor_ryu_uroko_daichi   viseira em placa: escamas de ouro e neon vermelho na borda da frente, dragões nas pontas
  visor_ryu_megane_daichi  viseira "óculos" curva (laca, ouro, neon vermelho), baixa, com as pontas para trás
  rocket_ryu_missile_daichi foguete de dragão de verdade na ponta da frente da faixa do teto da carga (olhos lamp_tail)
Renji (boss_suit):
  deck_fan_renji           topo: leque art déco de arranha-céus com neon ciano num estrado preto e cromo (deque)
  visor_deco_sky_renji     viseira em placa: silhuetas de arranha-céus cromadas e neon ciano, torres nas pontas
  visor_deco_specs_renji   viseira "óculos" cromo e preto com neon ciano
  rocket_deco_ship_renji   foguete art déco (aletas encolhidas para caber na faixa)
  fb_deco_sky_renji        para-choque dianteiro art déco (aletas de arranha-céu, neon ciano), faixas TOP/MID/BOT
  rb_deco_sky_renji        para-choque traseiro com 2 lanternas ciano verticais (neon) e lanternas de freio (lamp_tail)
As barras esticáveis do encaixe Foguete (rocket_ryu_daichi, rocket_deco_renji) são feitas à mão: build_t421_rockets.py.

Uso (raiz do projeto; um programa por vez; 1 peça por processo é o mais leve):
    blender -b --factory-startup -P blender/scripts/build_t421_parts.py -- --only ID[,ID...] [--no-preview]

Fonte: docs/capturas/novos/pecas_t421/glb/<src>.glb (10-13 mil faces, só cor na imagem; NÃO vão ao Git).
Como a T-419: sem bake, a UV e a imagem da Meshy ficam (reduzidas); cada triângulo vira um material do jogo pela cor:
cinza claro = `chrome`, dourado = `paint_gold`, neon = `deco_neon` (cor do chefe pelo DecoStyle), lanterna = `lamp_tail`
/ `lamp_ruby`, o resto = textura `t421_<id>` sem metal. A classe é decidida ANTES de mexer na malha (só usa a UV) e as
luzes podem ser limitadas a uma região da malha original (`lamp_where`: olhos do dragão, lanternas do torii).
LOD1 (troca a 15 m) = a mesma malha reduzida (colapso), textura pequena. Saída: game/assets/vehicles/dekotora/
accessories/meshy_t421/<id>.glb, lod/<id>_lod1.glb, <id>.json, entrada no catalog.json, prévia previews/t421_<id>_day.png
e folha docs/capturas_t421/t421_blender_<id>.png. Determinístico.
"""
from __future__ import annotations

import json
import os
import shutil
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t211_kit as K  # noqa: E402
from accessories import t399_kit as X  # noqa: E402
from lib import mesh3d as M  # noqa: E402
from lib import t407_wheel_geo as WG  # noqa: E402
from lib import t416_meshy as T  # noqa: E402
from lib import t421_ops as O  # noqa: E402
from lib.t421_ops import CHROME, GOLD, LAMP, NEON, TEX  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = "game/assets/vehicles/dekotora"
FOLDER = "accessories/meshy_t421"
SRC = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t421", "glb")
TMP = os.path.join(ROOT, "blender", "renders", "t421", "tmp")
SHEETS = os.path.join(ROOT, "docs", "capturas_t421")
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; peças dos chefes, encaixe T-421, 2026-11-15)"
CAPS = "pedido do Marco (T-421, 2026-11-15): peças da Meshy dos chefes Daichi e Renji; ouro, cromo, neon e luz acesos"
LOD_M = 15.0
ROUGH = 0.34
W_NOM = 2.3                                    # para-choque da frente: largura nominal (= os da oficina)
PLAT_W, PLAT_D, PLAT_H = 2.0, 0.86, 0.10       # estrado do topo (deque): como o deck_oyabun_daichi (2,11 x 0,91)
R_HEAD, R_MOD = 0.10, 1.00                     # foguete: tampa de trás e módulo do meio (vazios: só a ponta da frente)
R_CX = -0.085                                  # centro da seção da faixa do foguete (0,17 m, cresce para dentro)
R_SC = 1.65                                    # o jogo alarga a seção 1,65x (faixa de 0,294 m): o comprimento compensa
DAICHI, RENJI = "boss_oyabun", "boss_suit"

PARTS = {
    "deck_torii_daichi": {
        "src": "c1_topo_daichi", "kind": "deck", "owner": DAICHI, "alt_of": "deck_oyabun_daichi", "style": "daichi",
        "classes": (GOLD, LAMP), "lamp": "red", "lamp_mat": "lamp_ruby", "lit_frac": 0.45,
        # lanternas penduradas na trave de baixo (o vermelho do telhado fica laca, textura)
        "lamp_where": lambda c: (c[:, 2] > -0.27) & (c[:, 2] < -0.04) & (np.abs(c[:, 0]) < 0.36),
        "top_w": 1.24, "tex": 256, "lod_tex": 128, "tris": 7000, "lod": 1800,
        "name": "Deque do portal torii do dragão", "en": "Dragon torii gate deck"},
    "deck_fan_renji": {
        "src": "c2_topo_renji", "kind": "deck", "owner": RENJI, "alt_of": "deck_crown_renji", "style": "renji",
        "classes": (CHROME, NEON), "neon": "cyan", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        "top_w": 1.24, "tex": 256, "lod_tex": 128, "tris": 7000, "lod": 1800,
        "name": "Deque do leque de arranha-céus", "en": "Skyscraper fan deck"},
    "visor_ryu_uroko_daichi": {
        "src": "d1b_viseira_daichi", "kind": "visor", "owner": DAICHI, "alt_of": "visor_ryu_daichi",
        "classes": (GOLD, NEON), "neon": "red", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        # a aba de trás/suportes (y > 0,07) sai: as costas do tampo encostam na testa (enchimento do jogo)
        "s": 1.5, "ends": 0.40, "cut_y": 0.07, "top_z": 0.016, "orn_k": 0.8,
        "tex": 256, "lod_tex": 128, "tris": 4500, "lod": 1600,
        "name": "Viseira das escamas de ouro", "en": "Golden scale visor"},
    "visor_deco_sky_renji": {
        "src": "d2b_viseira_renji", "kind": "visor", "owner": RENJI, "alt_of": "visor_deco_renji",
        "classes": (CHROME, NEON), "neon": "cyan", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        # torres e silhuetas acima do tampo baixam (0,45): o tampo fica com mais de 40% da altura (regra da viseira)
        "s": 1.5, "ends": 0.40, "cut_y": None, "top_z": -0.032, "orn_k": 0.45,
        "tex": 256, "lod_tex": 128, "tris": 4500, "lod": 1600,
        "name": "Viseira da linha de arranha-céus", "en": "Skyline visor"},
    "visor_ryu_megane_daichi": {
        "src": "d1_viseira_daichi", "kind": "wrap", "owner": DAICHI, "alt_of": "visor_ryu_daichi",
        "classes": (GOLD, NEON), "neon": "red", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        # fundo: a lente do meio (y até -0,02) com 0,45 m; as hastes de trás achatadas em 2 cm junto da testa
        "width": 2.1, "height": 0.18, "ymap": [(-0.2927, 0.45), (-0.02, 0.02), (0.2937, 0.0)],
        "tex": 256, "lod_tex": 128, "tris": 5000, "lod": 1700,
        "name": "Viseira óculos do dragão", "en": "Dragon goggle visor"},
    "visor_deco_specs_renji": {
        "src": "d2_viseira_renji", "kind": "wrap", "owner": RENJI, "alt_of": "visor_deco_renji",
        "classes": (CHROME, NEON), "neon": "cyan", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        "width": 2.1, "height": 0.18, "ymap": [(-0.2976, 0.45), (-0.09, 0.02), (0.2976, 0.0)],
        "tex": 256, "lod_tex": 128, "tris": 5000, "lod": 1700,
        "name": "Viseira óculos art déco", "en": "Art deco goggle visor"},
    "rocket_ryu_missile_daichi": {
        "src": "a1_foguete_daichi", "kind": "rocket", "owner": DAICHI, "alt_of": "rocket_ryu_daichi",
        "classes": (GOLD, NEON, LAMP), "neon": "red", "lamp": "red", "lamp_mat": "lamp_tail", "lit_frac": 0.45,
        "lamp_where": lambda c: c[:, 0] < -0.33,          # olhos/brasas na cabeça do dragão (o resto = neon)
        "body_r": 0.097, "fin_k": 1.0, "tex": 256, "lod_tex": 128, "tris": 4500, "lod": 1400,
        "name": "Foguete do dragão", "en": "Dragon rocket"},
    "rocket_deco_ship_renji": {
        "src": "a2_foguete_renji", "kind": "rocket", "owner": RENJI, "alt_of": "rocket_deco_renji",
        "classes": (CHROME, NEON), "neon": "cyan", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        "body_r": 0.070, "fin_k": 0.5, "tex": 256, "lod_tex": 128, "tris": 4500, "lod": 1400,
        "name": "Foguete art déco", "en": "Art deco rocket"},
    "fb_deco_sky_renji": {
        "src": "b1_pc_dianteiro_renji", "kind": "front", "owner": RENJI, "alt_of": "fb_deco_renji",
        # neon da imagem é um ciano escuro com um risco claro: limiar de brilho baixo
        "classes": (CHROME, NEON), "neon": "cyan", "neon_v": 0.16, "lamp_mat": "lamp_tail", "lit_frac": 0.35,
        # altura ORIGINAL -> altura no jogo (m): BOT até -0,44, MID até -0,16 (estica), TOP (barra de cima + aletas);
        # TOP + BOT <= 0,28 m: cabe nas cabines chatas largas (0,345 m de vão, o MID encolhe até 5%)
        "zmap": [(-0.238, -0.55), (-0.12, -0.44), (-0.03, -0.16), (0.09, -0.09), (0.24, 0.0)],
        "heights": (0.16, 0.28, 0.11), "target": 0.55,
        # fundo (y ORIGINAL -> m): barras da frente com 0,24 m, braços dos lados achatados nas costas
        "ymap": [(-0.182, 0.24), (-0.09, 0.004), (0.184, 0.0)],
        "signal": (0.42, 0.0), "back_plate": True, "tex": 256, "lod_tex": 128, "tris": 6000, "lod": 2000,
        "name": "Para-choque das aletas de arranha-céu", "en": "Skyscraper fin bumper"},
    "rb_deco_sky_renji": {
        "src": "b2_pc_traseiro_renji", "kind": "rear", "owner": RENJI, "alt_of": "rb_deco_renji",
        "classes": (CHROME, NEON), "neon": "cyan", "lamp_mat": "lamp_tail", "lit_frac": 0.5,
        "width": 2.42, "depth": 0.30, "height": 0.62, "tex": 256, "lod_tex": 128, "tris": 5000, "lod": 1700,
        "name": "Para-choque traseiro das colunas de luz ciano", "en": "Cyan light column rear bumper"},
}
COLOR = {DAICHI: "preto_vermelho", RENJI: "preto_ciano"}
PREVIEW_COLORS = {DAICHI: ("#15171c", "#15171c", "#ff2d4a", "#ff2d4a"), RENJI: ("#15171c", "#15171c", "#3dff7a", "#21e6ff")}


def log(*a):
    print("[t421]", *a, flush=True)


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"only": "", "preview": True}
    i = 0
    while i < len(a):
        if a[i] == "--only":
            o["only"] = a[i + 1]
            i += 2
            continue
        if a[i] == "--no-preview":
            o["preview"] = False
        i += 1
    return o


# ---------------------------------------------------------------- lugar e medida de cada tipo

def place(ob, p: dict) -> dict:
    """Malha da Meshy (frente -Y, cima +Z) no lugar/medida da peça (frente +Y do jogo). Devolve as medidas."""
    me = ob.data
    co = T.coords(me)
    lo, hi = co.min(0), co.max(0)
    size = hi - lo
    cx, cy = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2
    info = {"src_min": [round(float(x), 4) for x in lo], "src_max": [round(float(x), 4) for x in hi]}
    k = p["kind"]
    if k == "front":
        s = W_NOM / size[0]
        zx, zy = [a for a, _ in p["zmap"]], [b for _, b in p["zmap"]]
        yx, yy = [a for a, _ in p["ymap"]], [b for _, b in p["ymap"]]
        fn = lambda c: np.column_stack([-(c[:, 0] - cx) * s, np.interp(c[:, 1], yx, yy),  # noqa: E731
                                        [O.pwl(float(z), zx, zy) for z in c[:, 2]]])
        ht, hm, hb = p["heights"]
        info.update({"scale_x": round(s, 4), "bands_m": [-(ht + hm + hb), -(ht + hm), -ht, 0.0], "zmap": p["zmap"]})
    elif k == "rear":                            # a face com as lanternas já olha para -Y = para trás do caminhão
        s = p["width"] / size[0]
        d, h = p["depth"], p["height"]
        fn = lambda c: np.column_stack([(c[:, 0] - cx) * s, (c[:, 1] - hi[1]) / size[1] * d,  # noqa: E731
                                        (c[:, 2] - hi[2]) / size[2] * h])
        info.update({"scale_x": round(s, 4), "depth": d, "height": h})
    elif k == "deck":                            # topo em pé no meio do estrado
        s = p["top_w"] / size[0]
        fn = lambda c: np.column_stack([-(c[:, 0] - cx) * s, -(c[:, 1] - cy) * s + PLAT_D / 2,  # noqa: E731
                                        (c[:, 2] - lo[2]) * s + PLAT_H])
        info.update({"scale": round(s, 4), "height": round(float(size[2] * s + PLAT_H), 3)})
    elif k == "visor":                           # placa: pontas na escala s, o meio estica até 2,1 m
        if p.get("cut_y") is not None:
            O.bisect(ob, (0, p["cut_y"], 0), (0, 1, 0), False)
            co = T.coords(me)
            lo, hi = co.min(0), co.max(0)
        s, e = p["s"], p["ends"]
        half = 1.05
        xs = [lo[0], -e, e, hi[0]]
        ys = [-half, -half + (-e - lo[0]) * s, half - (hi[0] - e) * s, half]
        tz, ok = p["top_z"], p["orn_k"]
        fz = lambda z: np.where(z <= tz, (z - lo[2]) * s, (tz - lo[2]) * s + (z - tz) * s * ok)  # noqa: E731
        fn = lambda c: np.column_stack([-np.interp(c[:, 0], xs, ys), -(c[:, 1] - hi[1]) * s, fz(c[:, 2])])  # noqa: E731
        info.update({"scale": s, "ends_src": e, "mid_stretch": round((ys[2] - ys[1]) / (2 * e) / s, 3),
                     "cut_y": p.get("cut_y"), "orn_k": ok})
    elif k == "wrap":                            # óculos: baixos (0,20 m), largura 2,1 m, lente na frente, hastes achatadas
        sx, sz = p["width"] / size[0], p["height"] / size[2]
        yx, yy = [a for a, _ in p["ymap"]], [b for _, b in p["ymap"]]
        fn = lambda c: np.column_stack([-(c[:, 0] - cx) * sx, np.interp(c[:, 1], yx, yy), (c[:, 2] - lo[2]) * sz])  # noqa: E731
        info.update({"scale": [round(sx, 4), round(sz, 4)], "ymap": p["ymap"]})
    else:                                        # foguete: eixo X da Meshy (bico em -X) -> +Y; seção na faixa
        r, fk = p["body_r"], p["fin_k"]
        cyz = np.array([(lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2])

        def fins(v):                             # aletas de lado encolhidas (fora do raio do corpo)
            a = np.abs(v)
            return np.sign(v) * np.where(a > r, r + (a - r) * fk, a)

        yw = float(np.abs(fins(co[:, 1] - cyz[0])).max()) * 2
        sc = min(0.160 / yw, 0.225 / size[2])
        sl = sc * R_SC
        y0 = R_HEAD + R_MOD
        fn = lambda c: np.column_stack([R_CX + fins(c[:, 1] - cyz[0]) * sc, y0 + (hi[0] - c[:, 0]) * sl,  # noqa: E731
                                        (c[:, 2] - lo[2]) * sc])
        info.update({"scale": round(sc, 4), "length": round(float(size[0] * sl), 3), "body_bottom": round(float((cyz[1] - r - lo[2]) * sc), 4),
                     "body_r": round(r * sc, 4)})
    O.map_co(me, fn)
    if k in ("deck", "visor", "wrap", "front"):
        pass                                     # (x e y trocam de sinal juntos = giro de 180 graus: faces iguais)
    return info


# ---------------------------------------------------------------- peças feitas à mão em volta

def _mats() -> dict:
    m = X.materials(None)
    m["lamp_tail"] = K._mat("lamp_tail", "#ff2a2a", 0.0, 0.4, 2.5)
    m["lamp_ruby"] = K._mat("lamp_ruby", "#ff2d4a", 0.0, 0.4, 2.5)
    m["plastic"] = K._mat("plastic", "#121214", 0.0, 0.55)
    return m


def phase_x(x: float, w: float) -> float:
    return min(1.0, max(0.0, (x + w / 2) / w))


def platform(m: dict, style: str) -> list:
    """Estrado do topo: caixa de laca (Daichi: frisos de ouro, kamon nos lados) ou preta (Renji: frisos cromados, caneluras);
    neon em pedaços na frente e atrás (a onda anda da esquerda para a direita)."""
    W, D, H = PLAT_W, PLAT_D, PLAT_H
    trim = m["gold"] if style == "daichi" else m["chrome"]
    o = [X.box("plat", -W / 2, W / 2, 0.0, D, 0.0, H, m["body"])]
    o.append(X.box("trim_f", -W / 2, W / 2, D - 0.004, D + 0.010, H - 0.022, H, trim))
    o.append(X.box("trim_b", -W / 2, W / 2, -0.010, 0.004, H - 0.022, H, trim))
    n = 16
    for side, (y0, y1) in (("f", (D - 0.002, D + 0.012)), ("b", (-0.012, 0.002))):
        for k in range(n):
            x0 = -W / 2 + 0.05 + k * (W - 0.10) / n
            x1 = x0 + (W - 0.10) / n - 0.014
            o.append(X.phase(X.box(f"neon_{side}{k}", x0, x1, y0, y1, 0.022, 0.044, m["neon"]), phase_x((x0 + x1) / 2, W)))
    for sd in (-1, 1):
        x0, x1 = (W / 2 - 0.002, W / 2 + 0.012) if sd > 0 else (-W / 2 - 0.012, -W / 2 + 0.002)
        o.append(X.phase(X.box(f"neon_s{sd}", x0, x1, 0.05, D - 0.05, 0.022, 0.044, m["neon"]), phase_x(sd * W / 2, W)))
        if style == "daichi":
            o += X.kamon(f"kamon{sd}", (sd * (W / 2 + 0.012), D * 0.5, H * 0.66), "+X" if sd > 0 else "-X", 0.026, m, depth=0.006)
    if style == "renji":
        for k in range(9):                        # caneluras cromadas no friso de cima (o risco de giz do terno)
            x = -W / 2 + 0.15 + k * (W - 0.30) / 8
            o.append(X.box(f"flute{k}", x - 0.006, x + 0.006, D + 0.004, D + 0.012, 0.050, H - 0.026, m["chrome"]))
    return o


def kit_objs(objs: list) -> list:
    M.apply_transforms(objs)
    for o in objs:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    M.smooth(objs, 35.0)
    return objs


def back_plate(m: dict, info: dict, ob_list: list):
    """Para-choque da frente: chapa cromada nas costas da faixa de baixo (como o bull-bar da T-419)."""
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()), float(co[:, 0].max())
    z0, z1 = float(co[:, 2].min()) + 0.01, ys[1] - 0.004
    o = M.box("plate", (x1 - x0, 0.012, z1 - z0), ((x0 + x1) / 2, 0.051, (z0 + z1) / 2), m["chrome"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    M.uv_world(o, tile=0.5)
    return o


def top_bar(m: dict, info: dict, ob_list: list, dense: bool):
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()), float(co[:, 0].max())
    z0, z1 = ys[2] + 0.006, -0.0005
    o = M.box("bar", (x1 - x0, 0.03, z1 - z0), ((x0 + x1) / 2, 0.015, (z0 + z1) / 2), m["plastic"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:
        O.dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def mid_panel(m: dict, info: dict, ob_list: list, dense: bool):
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()) + 0.04, float(co[:, 0].max()) - 0.04
    z0, z1 = ys[1] + 0.002, ys[2] - 0.002
    o = M.box("panel", (x1 - x0, 0.010, z1 - z0), ((x0 + x1) / 2, 0.005, (z0 + z1) / 2), m["plastic"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:
        O.dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def rear_plate(m: dict, ob_list: list, dense: bool):
    """Traseiro: chapa cromada nas costas (encosta no fim da carga/longarinas, como o rb_uroko_daichi)."""
    co = np.concatenate([T.coords(o.data) for o in ob_list])
    x0, x1 = float(co[:, 0].min()) + 0.03, float(co[:, 0].max()) - 0.03
    o = M.box("plate", (x1 - x0, 0.010, 0.30), ((x0 + x1) / 2, -0.017, -0.155), m["chrome"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:
        O.dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def tail_lamps(m: dict, ob_list: list) -> list:
    """Traseiro do Renji: lanternas de freio (lamp_tail) embaixo das colunas ciano, coladas na face de trás."""
    co = np.concatenate([T.coords(o.data) for o in ob_list])
    out = []
    xe = float(co[:, 0].max())
    z = float(co[:, 2].min()) + 0.09
    for sd in (-1, 1):
        x = sd * (xe - 0.20)
        sel = co[(np.abs(co[:, 0] - x) < 0.10) & (np.abs(co[:, 2] - z) < 0.06)]
        y = float(sel[:, 1].min()) - 0.002 if len(sel) else float(co[:, 1].min())
        o = X.box(f"tail{sd}", x - 0.11, x + 0.11, y - 0.018, y + 0.004, z - 0.030, z + 0.030, m["lamp_tail"])
        out.append(o)
    return kit_objs(out)


def saddles(m: dict, info: dict) -> list:
    """Foguete: 2 pés cromados do teto até o corpo (as aletas encostam, o corpo não)."""
    zb = info["body_bottom"] + 0.012
    y0 = R_HEAD + R_MOD
    L = info["length"]
    out = []
    for k, f in enumerate((0.28, 0.66)):
        y = y0 + L * f
        out.append(X.box(f"saddle{k}", R_CX - 0.022, R_CX + 0.022, y - 0.03, y + 0.03, 0.0, zb, m["chrome"]))
    return kit_objs(out)


def back_cap(m: dict, objs: list) -> list:
    """Viseira: régua de laca nas costas (largura do meio, ALTURA TODA da peça, como a aba das viseiras da T-399): o
    jogo inclina a viseira com o vidro (cisalha) e só o alto das costas chega na testa; o tampo da Meshy é mais baixo
    que os enfeites e ficava 2-6 cm longe dela (regra da viseira, PartFitSeat._visor_contact)."""
    co = np.concatenate([T.coords(o.data) for o in objs])
    hx = min(0.92, float(co[:, 0].max()) - 0.12)
    h = float(co[:, 2].max()) - 0.004
    return kit_objs([X.box("cap", -hx, hx, 0.0, 0.05, 0.0, h, m["body"])])


def signal_points(objs: list, p: dict, info: dict) -> list:
    sx, sz_src = p["signal"]
    co = np.concatenate([T.coords(o.data) for o in objs])
    half = info["scale_x"] * sx
    z = O.pwl(sz_src, [a for a, _ in p["zmap"]], [b for _, b in p["zmap"]])
    out = []
    for nm, x in (("SIGNAL_R", half), ("SIGNAL_L", -half)):
        sel = co[(np.abs(co[:, 0] - x) < 0.12) & (np.abs(co[:, 2] - z) < 0.06)]
        y = float(sel[:, 1].max()) + 0.012 if len(sel) else 0.2
        e = M.empty(nm, (x, y, z), size=0.1)
        e.scale = (0.11, 0.03, 0.035)
        out.append(e)
    return out


# ---------------------------------------------------------------- catálogo e prévias

def entry(pid: str, p: dict, mn, mx, tris: int, tris_lod: int, mats: list, info: dict) -> dict:
    size = mx - mn
    k = p["kind"]
    e = {"id": pid, "name": p["name"],
         "category": {"front": "front", "rear": "rear", "deck": "lighting", "visor": "front", "wrap": "front",
                      "rocket": "lighting"}[k],
         "model": f"res://assets/vehicles/dekotora/{FOLDER}/{pid}.glb",
         "model_lod": f"res://assets/vehicles/dekotora/{FOLDER}/lod/{pid}_lod1.glb", "lod_m": LOD_M,
         "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
         "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
         "triangles": tris, "triangles_lod": tris_lod,
         "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
         "materials_available": {}, "customizable": None,
         "preview": f"res://assets/vehicles/dekotora/previews/t421_{pid}_day.png", "license": LICENSE, "fit_warnings": [],
         "tier": "oficina", "style": "deco", "default_color": COLOR[p["owner"]], "has_sign": False, "sign_cell": -1,
         "captures": CAPS, "pods": 0, "stack": None, "rare": True, "boss_t421": p["owner"], "alt_of": p["alt_of"],
         "meshy": {"source": p["src"], "place": info}}
    if k == "front":
        ht, hm, hb = p["heights"]
        e.update({"mount_point": "SOCKET_front_bumper", "mount_point_left": None, "mirror_for_left": False,
                  "socket": "front_bumper", "fit": "bumper", "nominal_w": W_NOM,
                  "vfit": {"top": ht, "mid": hm, "bot": hb, "target": p["target"]}, "broken_tilt": [2.0, 4.0]})
    elif k == "rear":
        e.update({"mount_point": "SOCKET_rear_bumper", "mount_point_left": None, "mirror_for_left": False,
                  "socket": "rear_bumper", "fit": "uniform", "nominal_w": p["width"]})
    elif k == "deck":
        e.update({"mount_point": "SOCKET_andon", "mount_point_left": None, "mirror_for_left": False, "socket": "andon",
                  "fit": "uniform", "nominal_w": round(max(size.x, 2.10), 3), "light_anim": "wave",
                  # T-424: aceita o baú (2ª parte do teto): o topo vai em cima dele, encolhido (CrestStack no jogo)
                  "stack": {"kind": "crest", "base": False}})
    elif k in ("visor", "wrap"):
        e.update({"mount_point": "SOCKET_visor", "mount_point_left": None, "mirror_for_left": False, "socket": "visor",
                  "fit": "uniform", "nominal_w": 2.1})
    else:
        e.update({"mount_point": "SOCKET_rocket_r", "mount_point_left": "SOCKET_rocket_l", "mirror_for_left": True,
                  "socket": "rocket_r", "socket_left": "rocket_l", "fit": "stretch", "nominal_w": 0.17,
                  "stretch": {"head": R_HEAD, "mid": R_MOD, "tail": round(info["length"] + 0.002, 3)},
                  "min_scale": 0.7, "max_scale": R_SC, "wide_k": 1.0, "broken_tilt": [0.0, 5.0]})
    return e


VIEW = {"front": [(330, 14, 4.6), (0, 4, 4.2)], "rear": [(150, 14, 4.6), (180, 4, 4.2)],
        "deck": [(325, 18, 4.4), (0, 4, 4.0)], "visor": [(330, 28, 3.6), (0, 10, 3.2)],
        "wrap": [(330, 28, 3.6), (0, 10, 3.2)], "rocket": [(300, 20, 2.4), (90, 6, 2.2)]}


def previews(pid: str, p: dict, show: list, hide: list, m: dict, tag_lod: bool = False) -> list:
    from lib.part_preview import setup_render, set_night, shoot
    co, lights = setup_render((480, 360))
    K.recolor(m, *PREVIEW_COLORS[p["owner"]])
    for o in hide:
        o.hide_render = True
    for o in show:
        o.hide_render = False
    mn, mx = M.bounds([o for o in show if o.type == "MESH"])
    paths = []
    views = VIEW[p["kind"]][:1] if tag_lod else VIEW[p["kind"]]
    for vi, (az, el, dist) in enumerate(views):
        for tag, night in (("dia", False), ("noite", True)):
            set_night(lights, night)
            if vi == 0 and not night and not tag_lod:
                path = os.path.join(ROOT, OUT, "previews", f"t421_{pid}_day.png")
            else:
                path = os.path.join(TMP, f"prev_{pid}_{'lod1_' if tag_lod else ''}{vi}_{tag}.png")
            shoot(co, (mn + mx) / 2, az, el, dist, os.path.abspath(path))
            paths.append(os.path.abspath(path))
    set_night(lights, False)
    return paths


# ---------------------------------------------------------------- conversão

def convert(pid: str, p: dict, o: dict) -> None:
    tmp = os.path.join(TMP, pid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    ob = WG.import_glb(os.path.join(SRC, p["src"] + ".glb"))
    ob.name = pid
    src_img = None
    for mt in ob.data.materials:
        for n in mt.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image is not None:
                src_img = n.image
    n_src = T.tri_count(ob.data)
    O.weld(ob)
    O.clean(ob)
    # classe por triângulo ANTES de mexer na malha (só usa a UV); luz limitada a uma região da malha original
    px = O.image_px(src_img)
    cls = O.classify(ob.data, px, p)
    if p.get("lamp_where") is not None:
        cen = np.array([q.center[:] for q in ob.data.polygons])
        inside = p["lamp_where"](cen)
        off = (cls == LAMP) & ~inside
        log(pid, "luz: %d acesas, %d fora da região" % (int((cls == LAMP).sum()), int(off.sum())))
        cls[off] = NEON if NEON in p["classes"] else TEX
    m = _mats()
    alb = O.downsized(src_img, p["tex"], os.path.join(tmp, f"t421_{pid}_albedo.jpg"))
    tex = T.textured_material(f"t421_{pid}", alb, None, ROUGH)
    tex.diffuse_color = (*[float(x) for x in px[..., :3].reshape(-1, 3).mean(0) ** 2.2], 1.0)
    mats = [tex, m["chrome"], m["gold"], m[p["lamp_mat"]], m["neon"]]
    me = ob.data
    me.materials.clear()
    for mt in mats:
        me.materials.append(mt)
    me.polygons.foreach_set("material_index", cls.astype(np.int32))
    me.update()
    counts = {mats[k].name: int((cls == k).sum()) for k in sorted(set(int(c) for c in cls))}
    log(pid, "classes:", json.dumps(counts))
    info = place(ob, p)
    k = p["kind"]
    if k == "deck":                              # fase da onda: lanternas e neon pela posição em x
        T.set_phase(me, (p["lamp_mat"], "deco_neon"), lambda c: phase_x(c.x, p["top_w"]))
    if k == "front":                             # cortes das faixas (sem degrau quando o MID estica)
        ys = info["bands_m"]
        for z in (ys[1], ys[2]):
            O.split_plane(ob, (0, 0, z), (0, 0, 1))
    O.clean(ob)
    n0 = T.tri_count(me)
    if k == "front":
        ys = info["bands_m"]
        zc = np.array([q.center.z for q in me.polygons])
        top = O.separate_faces(ob, zc > ys[2], pid + "_top")
        zc = np.array([q.center.z for q in me.polygons])
        bot = O.separate_faces(ob, zc < ys[1], pid + "_bot")
        groups0 = {"MID": ob}
        if top:
            groups0["TOP"] = top
        if bot:
            groups0["BOT"] = bot
    elif k == "rocket":
        groups0 = {"TAIL": ob}
    else:
        groups0 = {"": ob}
    lod_groups = {}
    for g, gob in groups0.items():
        c = gob.copy()
        c.data = gob.data.copy()
        c.name = gob.name + "_l1"
        bpy.context.scene.collection.objects.link(c)
        lod_groups[g] = c
        O.decimate(gob, min(1.0, p["tris"] / n0))
        O.decimate(c, p["lod"] / n0)
    objs0 = O.by_material(groups0, pid)
    objs1 = O.by_material(lod_groups, pid + "_lod1")
    alb1 = O.downsized(src_img, p["lod_tex"], os.path.join(tmp, f"t421_{pid}_lod1_albedo.jpg"))
    tex1 = T.textured_material(f"t421_{pid}_lod1", alb1, None, ROUGH)
    tex1.diffuse_color = tex.diffuse_color
    for x in objs1:
        if x.data.materials[0] == tex:
            x.data.materials[0] = tex1
            x.name = x.name.replace(tex.name, tex1.name)
            x.data.name = x.name
    extra = []
    for objs, pre in ((objs0, pid), (objs1, pid + "_lod1")):
        lod0 = objs is objs0
        add = []
        if k == "front" and p.get("back_plate"):
            bp = back_plate(m, info, objs)
            bp.name = f"{pre}_BOT_chrome_plate"
            tb = top_bar(m, info, objs, lod0)
            tb.name = f"{pre}_TOP_plastic_plate"
            mp = mid_panel(m, info, objs, lod0)
            mp.name = f"{pre}_MID_plastic"
            add = [bp, tb, mp]
        elif k == "rear":
            rp = rear_plate(m, objs, lod0)
            rp.name = f"{pre}_chrome_plate"
            add = [rp]
            for t_ in tail_lamps(m, objs):
                t_.name = f"{pre}_lamp_tail_plate"
                add.append(t_)
        elif k == "deck":
            for x in kit_objs(platform(m, p["style"])):
                x.name = f"{pre}_{x.data.materials[0].name}_plate"
                add.append(x)
        elif k in ("visor", "wrap"):
            for x in back_cap(m, objs0):
                x.name = f"{pre}_deco_body_plate"
                add.append(x)
        elif k == "rocket":
            for x in saddles(m, info):
                x.name = f"{pre}_TAIL_chrome_plate"
                add.append(x)
        objs += add
    if k == "front":
        extra = signal_points(objs0, p, info)
    objs0[:] = O.join_same(objs0)
    objs1[:] = O.join_same(objs1)
    for x in objs0 + objs1:                      # sem triângulo degenerado depois de juntar
        O.clean(x)
    root0 = bpy.data.objects.new(pid, None)
    bpy.context.scene.collection.objects.link(root0)
    root1 = bpy.data.objects.new(pid + "_lod1", None)
    bpy.context.scene.collection.objects.link(root1)
    for x in objs0 + extra:
        x.parent = root0
    for x in objs1:
        x.parent = root1
    mn, mx = M.bounds(objs0)
    tris0, tris1 = M.count_tris(objs0), M.count_tris(objs1)
    used = sorted({s.material.name for ob2 in objs0 for s in ob2.material_slots if s.material})
    out = os.path.join(ROOT, OUT, FOLDER, pid + ".glb")
    O.export(out, [root0] + objs0 + extra)
    lp = os.path.join(ROOT, OUT, FOLDER, "lod", pid + "_lod1.glb")
    O.export(lp, [root1] + objs1)
    O.write_catalog(ROOT, OUT, entry(pid, p, mn, mx, tris0, tris1, used, info))
    meta = {"id": pid, "task": "T-421", "source": p["src"], "source_tris": n_src, "tris": tris0, "lod1_tris": tris1,
            "material_tris": counts, "place": info, "lod_m": LOD_M, "textures": {"albedo": p["tex"], "lod1_albedo": p["lod_tex"]},
            "glb_bytes": os.path.getsize(out), "lod1_glb_bytes": os.path.getsize(lp), "license": LICENSE}
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    log(pid, "LOD0 %d tri, LOD1 %d tri, tam %.3f x %.3f x %.3f m (x, fundo, altura), %s" % (
        tris0, tris1, (mx - mn).x, (mx - mn).y, (mx - mn).z, json.dumps(info)))
    if o["preview"]:
        p0 = previews(pid, p, objs0, objs1, m)
        p1 = previews(pid, p, objs1, objs0, m, tag_lod=True)
        from lib import preview as P
        os.makedirs(SHEETS, exist_ok=True)
        sheet = os.path.join(SHEETS, f"t421_blender_{pid}.png")
        P.contact_sheet(p0 + p1, sheet, cols=2)
        log("folha:", sheet)
    log("OK", pid)


def main() -> None:
    o = args()
    ids = [s for s in o["only"].split(",") if s]
    if not ids or any(i not in PARTS for i in ids):
        raise SystemExit("ERRO: use --only com ids destes: " + ", ".join(PARTS))
    for pid in ids:
        convert(pid, PARTS[pid], o)


main()
