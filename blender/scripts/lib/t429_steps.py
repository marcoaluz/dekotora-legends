"""T-429 (decisão 5 da T-408): encaixe `steps_r/l` = degraus da oficina embaixo da porta, medido em cada caminhão.

O `build_sockets.py` chama `add(sk, zones, m)` depois de medir todos os outros encaixes (com o caminhão importado na cena).
Raios de FORA para dentro numa grade z × y da lateral baixa da cabine (rodas fora): `ox(y)` = a lataria mais saliente
naquela altura dentro de um trecho z. O degrau é uma caixa (costas em `x_b`, para fora até `x_b + out`, do topo `y_t`
descendo `drop`, ao longo do trecho):
  - livre: nada da lataria dentro da caixa (ox <= x_b em todas as alturas da caixa);
  - encostado (sem flutuar): ou o TOPO fica logo embaixo de algo que passa por cima dele ("under": a borda de baixo da
    cabine, da caixa lateral de fábrica ou do degrau de fábrica; as costas entram TUCK para baixo dela), ou as COSTAS
    encostam na lataria ("side": painel liso da HAYATE);
  - não passa da roda (zona `wheel_*` + GAP), do para-choque (com as abas), dos escapamentos, da escada, da saia, dos
    para-lamas nem de nenhuma outra caixa de encaixe/zona protegida; em cima da porta só até a zona dela (não cobre);
  - para fora no máximo PROT_MAX além da lateral da cabine; embaixo nunca abaixo de Y_FLOOR.
Trechos candidatos: na frente e atrás da roda da frente, perto da porta. Escolhe o que deixa o topo mais perto de
Y_PREF (prefere "under"), depois o mais comprido. Os 2 lados usam a MESMA medida (grade dos 2 lados juntos, x sem sinal):
o degrau é simétrico. Coordenadas do Godot (x direita, y cima, frente = -z). Determinístico.
"""
from __future__ import annotations

import numpy as np

NOM_LEN = 0.50          # m: comprimento nominal das peças (= build_t429_steps.NOM_LEN)
NOM_DROP = 0.36         # m: altura nominal (topo até embaixo do degrau de baixo)
NOM_OUT = 0.26          # m: fundo nominal (costas até a frente do degrau de baixo)
LEN_MIN, LEN_MAX = 0.20, 0.62   # m: trecho mais curto que LEN_MIN não leva degrau; o mais longo usa LEN_MAX
DROP_MIN = 0.27         # m (= StepFit.DROP_MIN x NOM_DROP)
OUT_MIN = 0.18          # m (= StepFit.OUT_MIN x NOM_OUT)
Y_FLOOR = 0.18          # m: nada do degrau abaixo disto
Y_PREF = 0.64           # m: topo preferido (altura de um 1o degrau de verdade)
Y_TOP = 0.95            # m: topo mais alto
TUCK = 0.06             # m: no "under", as costas entram isto para baixo da borda de cima
PROT_MAX = 0.24         # m: o degrau sai no máximo isto além da lateral da cabine
GAP = 0.012             # m: folga das zonas e das outras caixas (em z) e embaixo de outra caixa (em y)
DZ, DY = 0.02, 0.01     # m: passo da grade de raios
OVER = 0.02             # m: algo por cima só conta como "encosta" se passar isto para fora das costas
BACK = 0.003            # m: as costas ficam isto fora da lataria
REACH_FRONT, REACH_BACK = 0.45, 0.95   # m: trechos da frente da porta - REACH_FRONT até o fim dela + REACH_BACK


def _r(v) -> float:
    return round(float(v), 3)


def _grid(tree, zs, ys) -> np.ndarray:
    """x (sem sinal) da lataria mais saliente em cada (z, y), os 2 lados juntos (máximo); -9 = nada."""
    from mathutils import Vector
    g = np.full((len(zs), len(ys)), -9.0)
    for sx in (1, -1):
        for i, z in enumerate(zs):
            for j, y in enumerate(ys):
                hit = tree.ray_cast(Vector((sx * 3.0, -float(z), float(y))), Vector((-sx, 0, 0)), 3.2)
                if hit[0] is not None:
                    g[i, j] = max(g[i, j], hit[0].x * sx)
    return g


def _boxes(sk: dict, zones: dict) -> list:
    """Caixas que o degrau não pode cruzar (x sem sinal): todos os encaixes e zonas (menos a porta: tratada à parte)."""
    from lib import socket_rules as R
    out = []
    for k, v in sk.items():
        if k.startswith("steps_"):
            continue
        for b in R.boxes_of(v):
            out.append((k, b))
    for k, zv in zones.items():
        if not k.startswith("door_"):
            out.append((k, zv["box"]))
    return out


def _abs_x(b: list) -> tuple:
    """Faixa |x| de uma caixa (as caixas dos 2 lados contam no lado medido: medida espelhada)."""
    x0, x1 = b[0][0], b[1][0]
    if x0 >= 0:
        return x0, x1
    if x1 <= 0:
        return -x1, -x0
    return 0.0, max(-x0, x1)


def _blocked(boxes: list, zones: dict, xa: float, xb: float, ya: float, yb: float, za: float, zb: float) -> bool:
    for k, b in boxes:
        lo, hi = _abs_x(b)
        if min(hi, xb) - max(lo, xa) <= 0.001 or min(b[1][1], yb + GAP) - max(b[0][1], ya) <= 0.001:
            continue
        if min(b[1][2] + GAP, zb) - max(b[0][2] - GAP, za) <= 0.001:
            continue
        zv = zones.get(k)
        if zv and zv.get("round"):                     # roda: cilindro do pneu + 3 cm (os cantos da caixa ficam livres)
            zc, yc, r = zv["round"]
            cz = min(max(zc, za), zb)
            cy = min(max(yc, ya), yb)
            if (cz - zc) ** 2 + (cy - yc) ** 2 >= (r + GAP) ** 2:
                continue
        return True
    return False


def _door_cap(m: dict, za: float, zb: float) -> float:
    d = m["cab"]["door"]
    if zb > d["z"][0] and za < d["z"][1]:
        return d["y"][0] - 0.004                      # embaixo da zona da porta (não cobre a porta)
    return Y_TOP


def _try(g, gs_, zs, ys, i0, i1, boxes, zones, m, hw):
    """Melhor degrau no trecho zs[i0..i1] (inclusive) ou None. `g` = toda a lataria (nada dentro da caixa), `gs_` = só a
    lataria firme (sem lâmpadas/vidro: o degrau não "encosta" numa fileira de luz). Devolve a medida e a nota."""
    za, zb = float(zs[i0]) - DZ / 2, float(zs[i1]) + DZ / 2
    rows = g[i0:i1 + 1].max(axis=0)                   # lataria mais saliente em cada altura, no trecho
    solid = gs_[i0:i1 + 1].max(axis=0)
    cap = _door_cap(m, za, zb)
    best = None
    for j in range(len(ys) - 1, -1, -1):
        yt = float(ys[j])
        if yt > cap + 1e-6:
            continue
        drop = min(NOM_DROP, yt - Y_FLOOR)
        if drop < DROP_MIN - 1e-6:
            break
        band = (ys >= yt - drop - 1e-6) & (ys <= yt + 1e-6)
        ox = float(rows[band].max())
        os_ = float(solid[band].max())
        fx = float(solid[j + 1:j + 3].max()) if j + 1 < len(ys) else -9.0
        x_b = max(ox, 0.0) + BACK
        if fx >= x_b + OVER + TUCK * 0.5:               # algo firme por cima: o topo encosta embaixo dele
            x_b = max(x_b, fx - TUCK)
            mode = "under"
        elif os_ >= x_b - BACK - 0.005 and os_ >= hw - 0.35:   # costas na lataria firme (não no chassi lá dentro)
            mode = "side"
        else:
            continue
        out = min(NOM_OUT, hw + PROT_MAX - x_b)
        if out < OUT_MIN - 1e-6:
            continue
        if _blocked(boxes, zones, x_b - 0.004, x_b + out + 0.004, yt - drop - 0.004, yt + 0.002, za, zb):
            continue
        # topo perto do preferido; "under" antes de "side"; costas sem vão grande atrás (lateral da cabine = hw)
        score = abs(yt - Y_PREF) + (0.0 if mode == "under" else 0.06) + 0.5 * max(0.0, x_b - hw)
        if best is None or score < best["score"] - 1e-9:
            best = {"yt": yt, "drop": drop, "x_b": x_b, "out": out, "mode": mode, "za": za, "zb": zb, "score": score}
    return best


def _refine_top(tree, best: dict) -> None:
    """No "under", sobe o topo até 2 mm da borda de cima (raios de baixo para cima na faixa das costas)."""
    from mathutils import Vector
    if best["mode"] != "under":
        return
    lo = 99.0
    for z in np.arange(best["za"] + 0.01, best["zb"] - 0.005, 0.03):
        for x in np.arange(best["x_b"] + 0.004, best["x_b"] + TUCK, 0.012):
            for sx in (1, -1):
                hit = tree.ray_cast(Vector((sx * float(x), -float(z), best["yt"] - 0.05)), Vector((0, 0, 1)), 0.2)
                if hit[0] is not None:
                    lo = min(lo, hit[0].z)
    if best["yt"] < lo < best["yt"] + 0.03:
        best["yt"] = lo - 0.002


def measure(tree, solid_tree, sk: dict, zones: dict, m: dict) -> dict | None:
    """Medida do degrau (sem sinal de x) ou None se não cabe."""
    c = m["cab"]
    hw = float(c["half_w"])
    d0, d1 = c["door"]["z"]
    zs = np.round(np.arange(d0 - REACH_FRONT, d1 + REACH_BACK + 1e-6, DZ), 3)
    ys = np.round(np.arange(Y_FLOOR, Y_TOP + 0.03 + 1e-6, DY), 3)
    g = _grid(tree, zs, ys)
    gs_ = _grid(solid_tree, zs, ys)
    boxes = _boxes(sk, zones)
    # colunas livres de caixa/zona na faixa do degrau (|x| perto da lateral, de Y_FLOOR até o topo preferido)
    free = [not _blocked(boxes, zones, hw - 0.30, hw + PROT_MAX, Y_FLOOR, Y_PREF - 0.04, float(z) - DZ / 2,
                         float(z) + DZ / 2) for z in zs]
    runs, start = [], None
    for i, f in enumerate(free + [False]):
        if f and start is None:
            start = i
        elif not f and start is not None:
            runs.append((start, i - 1))
            start = None
    nmax = int(round(LEN_MAX / DZ)) - 1
    nmin = int(round(LEN_MIN / DZ)) - 1
    dc = (d0 + d1) / 2
    best = None
    for a, b in runs:
        if b - a < nmin:
            continue
        # sub-trechos de até LEN_MAX: o mais perto do meio da porta primeiro, depois os vizinhos (passo 2 colunas)
        n = min(nmax, b - a)
        cands = []
        for s in range(a, b - n + 1, 2):
            cands.append((abs((zs[s] + zs[s + n]) / 2 - dc), s, s + n))
        cands.append((abs((zs[b - n] + zs[b]) / 2 - dc), b - n, b))
        for _, i0, i1 in sorted(cands)[:12]:
            r = _try(g, gs_, zs, ys, i0, i1, boxes, zones, m, hw)
            if r is None:
                # trecho com algo no meio: encurta pelas pontas até LEN_MIN
                for k in range(1, n - nmin + 1):
                    r = (_try(g, gs_, zs, ys, i0 + k, i1, boxes, zones, m, hw)
                         or _try(g, gs_, zs, ys, i0, i1 - k, boxes, zones, m, hw))
                    if r:
                        break
            if r is None:
                continue
            r["len"] = r["zb"] - r["za"]
            r["dist"] = abs((r["za"] + r["zb"]) / 2 - dc)
            key = (round(r["score"], 3), -round(r["len"], 2), round(r["dist"], 2))
            if best is None or key < best["key"]:
                r["key"] = key
                best = r
    if best is None:
        return None
    _refine_top(solid_tree, best)
    return best


SOFT = ("wheel_", "truck_lamp", "truck_glass", "truck_led", "truck_neon", "truck_andon")


def add(sk: dict, zones: dict, m: dict) -> dict | None:
    """Põe os encaixes `steps_r` e `steps_l` (medida espelhada) ou tira (não cabe). Devolve a medida."""
    from lib import truck_measure as TM
    for k in ("steps_r", "steps_l"):
        sk.pop(k, None)
    b = measure(TM._bvh(), TM._bvh(exclude=SOFT), sk, zones, m)
    if b is None:
        return None
    yt, drop, xb, out, za, zb = b["yt"], b["drop"], b["x_b"], b["out"], b["za"], b["zb"]
    zc = (za + zb) / 2
    for side, sx in (("r", 1), ("l", -1)):
        x0, x1 = sx * (xb - 0.004), sx * (xb + out + 0.004)
        sk["steps_" + side] = {
            "fit": "step", "anchor": [_r(sx * xb), _r(yt), _r(zc)],
            "box": [[_r(min(x0, x1)), _r(yt - drop - 0.004), _r(za)], [_r(max(x0, x1)), _r(yt + 0.002), _r(zb)]],
            "len": _r(zb - za), "drop": _r(drop), "out": _r(out), "mode": b["mode"],
        }
    return b


def update_json(src_json: str, truck_src, out_json: str) -> dict | None:
    """Só os degraus num JSON de encaixes que já existe (sem regerar os outros encaixes: os do jogo podem ter sido medidos
    por versões anteriores das medidas, e as caçambas têm o `hide_parts` da T-428). Importa o caminhão (`truck_src`, o
    mesmo do build_sockets), mede com os encaixes e zonas DO ARQUIVO e regrava o arquivo com os encaixes `steps_r/l` e
    os problemas de projeto conferidos de novo. Devolve a medida (ou None)."""
    import json
    from lib import socket_rules as R
    from lib import truck_measure as TM
    with open(src_json, encoding="utf-8") as f:
        cur = json.load(f)
    TM.import_truck(truck_src)
    b = add(cur["sockets"], cur["protected"], cur["measure"])
    probs = R.check(cur["sockets"], cur["protected"])
    probs += [f"{k}: {v['problem']}" for k, v in cur["sockets"].items() if "problem" in v]
    cur["design_problems"] = probs
    with open(out_json, "w", encoding="utf-8", newline="\n") as f:
        json.dump(cur, f, ensure_ascii=False, indent=1)
    return b
