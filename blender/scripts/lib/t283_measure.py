"""T-272 etapa 8 (T-283; decisão do Marco 2026-11-04, ★ D1–D4): faces das cargas ABERTAS medidas por raios.

- caçamba (`dump`): laterais e traseira da caçamba (malha `truck_dump_bed`) = encaixes `mural_r`/`mural_l`/`rear_paint`
  (os murais e pinturas da traseira que já existem passam a caber, D2) e o encaixe `dump_cover` (lona preta enrolada por
  cima, D1: o jogo faz a lona pela caixa da caçamba);
- graneleira e lona verde: tampas laterais e traseira (malhas `truck_mural` / `truck_box_alu`) = encaixes `gate_r`/`gate_l`/
  `gate_rear` (imagem ou cor de cada tampa, D3; a cobertura de lona não é tocada);
- nas três: contorno de LED nas bordas de cima e de baixo de cada face = `box_light_r`/`box_light_l`/`box_light_rear` (D4).
Os raios só enxergam a malha da face (BVH só dela): corda, lona pendurada e ferragens na frente continuam na frente da
pintura. Retângulo no formato de `paint_measure` (c, n, u, v, w, h). Determinístico.
"""
from __future__ import annotations

import numpy as np

from . import paint_measure as PM, truck_measure as TM

PANELS = {"dump": ["truck_dump_bed"], "graneleira": ["truck_mural"], "tarp": ["truck_box_alu"]}
# traseira: a tampa de tras da graneleira e a chapa pintada (`paint_white_panel`), nao o mural
REAR_PANELS = {"graneleira": ["truck_mural", "truck_paint_white_panel"]}
LED_W = 0.06                         # = socket_rules.LED_W (faixa do contorno grande)
LED_T = 0.045
LED_IN = 0.012                       # m: a faixa fica isto para dentro da borda do retângulo
INF_Z = 1e9
MIN_H = 0.20                         # m: face mais baixa que isso não vira encaixe


def _face_rect(tree, lamps, origin, ea, eb, na, nb, n, u, v):
    f = PM._face(tree, lamps, origin, ea, eb, na, nb, n)
    if not f:
        return None
    plane, i0, i1, j0, j1 = f
    return PM._rect(origin, ea, eb, plane, n, i0, i1, j0, j1, u, v)


def faces(data: dict, m: dict, body: str) -> dict:
    """{socket: rect} das faces da carga aberta (vazio para outras cargas)."""
    names = PANELS.get(body)
    bx = m.get("box")
    if not names or not bx:
        return {}
    tree = TM._bvh(include=set(names))
    lamps = TM._cat(data["objs"], [k for k in data["objs"] if k.startswith("truck_lamp")])
    pv = TM._cat(data["objs"], names)
    if pv.shape[0] == 0:
        return {}
    y0, y1 = float(pv[:, 1].min()) + 0.01, float(pv[:, 1].max()) - 0.01
    z0, z1 = float(pv[:, 2].min()) + 0.01, float(pv[:, 2].max()) - 0.01
    hw = float(np.abs(pv[:, 0]).max())
    st = PM.STEP
    out = {}
    side_keys = ("mural_r", "mural_l") if body == "dump" else ("gate_r", "gate_l")
    for key, sx in zip(side_keys, (1, -1)):
        na, nb = int((y1 - y0) / st), int((z1 - z0) / st)
        origin = (sx * hw, y0, z0)
        u = (0, 0, -1) if sx > 0 else (0, 0, 1)
        r = _face_rect(tree, lamps, origin, (0, 1, 0), (0, 0, 1), na, nb, (sx, 0, 0), u, (0, 1, 0))
        if r and r["h"] >= MIN_H:
            out[key] = r
    if body == "dump":                                  # topo das laterais (a lona deita nelas; a cabeceira e mais alta)
        side = pv[np.abs(pv[:, 0]) > hw - 0.06]
        out["_bed"] = {"side_top": round(float(side[:, 1].max()), 3) if side.shape[0] else round(y1, 3),
                       "rear_z": round(float(pv[:, 2].max()), 3), "front_z": round(float(pv[:, 2].min()), 3)}
    rnames = REAR_PANELS.get(body, names)
    rtree = TM._bvh() if rnames != names else tree       # (graneleira: a tampa de tras e outra malha; no kit o nome muda)
    rv = TM._cat(data["objs"], rnames)
    rz = max(float(rv[:, 2].max()) if rv.shape[0] else -INF_Z, float(bx["rear_z"]) if body != "dump" else -INF_Z)
    ry0 = y0
    ry1 = y1
    na, nb = int((ry1 - ry0) / st), int((2 * hw - 0.02) / st)
    origin = (-hw + 0.01, ry0, rz)
    r = _face_rect(rtree, lamps, origin, (0, 1, 0), (1, 0, 0), na, nb, (0, 0, 1), (1, 0, 0), (0, 1, 0))
    if r and r["h"] >= MIN_H:
        out["rear_paint" if body == "dump" else "gate_rear"] = r
    else:
        print(f"[t283] {body}: sem tampa de tras (rz {rz:.3f}, x {hw:.2f}, y {ry0:.2f}..{ry1:.2f}, {r})")
    return out


def strips_of(rect: dict) -> list:
    """Faixas de LED (formato do contorno do baú) nas bordas de cima e de baixo do retângulo, no plano dele."""
    c, n, u, v = (np.array(rect[k], float) for k in ("c", "n", "u", "v"))
    w, h = float(rect["w"]), float(rect["h"])
    base = c - n * PM.OFFSET + n * 0.004
    out = []
    for sy in (1, -1):
        mid = base + v * sy * (h / 2 - LED_W / 2 - LED_IN)
        a = mid - u * (w / 2 - LED_IN)
        b = mid + u * (w / 2 - LED_IN)
        out.append({"a": [round(float(x), 3) for x in a], "b": [round(float(x), 3) for x in b],
                    "n": [float(x) for x in n], "w": [float(x) for x in v]})
    return out


def sockets(m: dict, body: str, strip_box) -> dict:
    """Encaixes novos a partir das faces medidas (`m["open_faces"]`)."""
    fs = {k: v for k, v in m.get("open_faces", {}).items() if not k.startswith("_")}
    bed2 = m.get("open_faces", {}).get("_bed", {})
    s = {}
    for k, r in fs.items():
        s[k] = {"fit": "face", "rect": r}
    led = {"mural_r": "box_light_r", "gate_r": "box_light_r", "mural_l": "box_light_l", "gate_l": "box_light_l",
           "rear_paint": "box_light_rear", "gate_rear": "box_light_rear"}
    for k, r in fs.items():
        segs = strips_of(r)
        s[led[k]] = {"anchor": [0.0, 0.0, 0.0], "strips": segs, "boxes": [strip_box(g, LED_W, LED_T) for g in segs],
                     "fit": "strips", "strip_w": LED_W, "strip_t": LED_T}
    bx = m.get("box")
    if body == "dump" and bx:
        s["dump_cover"] = {"anchor": [0.0, round(bx["top_y"], 3), 0.0], "fit": "dump_cover",
                           "bed": {"half_w": round(bx["half_w"], 3), "top_y": round(bx["top_y"], 3),
                                   "front_z": round(bx["front_z"], 3), "rear_z": bed2.get("rear_z", round(bx["rear_z"], 3)),
                                   "side_top": bed2.get("side_top", round(bx["top_y"], 3))}}
    return s


def clear_ladders(sk: dict, strip_box) -> None:
    """A escada da quina da carga (americana) fica na frente da lateral: o contorno começa atrás dela (2 cm)."""
    for side in ("r", "l"):
        lad, led = sk.get("ladder_" + side), sk.get("box_light_" + side)
        if not lad or not led or "box" not in lad:
            continue
        zmax = float(lad["box"][1][2]) + 0.02
        segs = []
        for g in led["strips"]:
            a, b = list(g["a"]), list(g["b"])
            if a[2] < b[2]:
                a[2] = max(a[2], zmax)
            else:
                b[2] = max(b[2], zmax)
            if abs(b[2] - a[2]) > 0.3:
                segs.append(dict(g, a=[round(x, 3) for x in a], b=[round(x, 3) for x in b]))
        led["strips"] = segs
        led["boxes"] = [strip_box(g, LED_W, LED_T) for g in segs]
