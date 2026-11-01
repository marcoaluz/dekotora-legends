"""T-272 etapa 6 (traseira, docx imagem 10): para-choque traseiro LIGADO ao caminhão, placas e LED da traseira.
Medidas na malha real (coordenadas do Godot: x direita, y cima, frente = -z; traseira do baú em z ~ 0).

- `pieces`: peças soltas (ilhas com os vértices iguais juntados) de todas as malhas menos as rodas, com o material;
- longarinas (`rails`): peças compridas (> 2,5 m) e estreitas do chassi, uma por lado, e onde elas TERMINAM atrás;
- conjunto do para-choque de fábrica (`assembly`): o que fica atrás do fim das longarinas e abaixo do fundo da carga
  (barra de proteção, barra das lanternas, lanternas, suportes): some quando há para-choque da oficina (a peça traz as
  lanternas e a placa) — o jogo esconde os triângulos (FrameFit.hide_stock, caixa justa por peça + material);
- placa de fábrica (`plate`): o retângulo branco da placa (P8 do Marco: caminhão Dekotora sem placa) some sempre; o
  lugar dele é o da placa comprada quando não há para-choque da oficina;
- para-choque de fábrica solto (base/leve/longo/carreta, alumínio/rosa/lona, caçamba): suportes (`stock_braces`) do
  jeito de um caminhão de verdade: a longarina continua até a barra (+ chapa de pendurar quando a barra fica abaixo
  dela) ou uma escora curta até o suporte mais perto;
- lugar do para-choque da oficina (`part`): topo encostado no fundo da carga (raios para cima), frente encostada no que
  fica do caminhão (raios de trás para a frente, sem o conjunto de fábrica), 1 cm por baixo da quina de trás da carga.
Determinístico (grades fixas de raios)."""
from __future__ import annotations

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

RAIL_LEN = 2.5                     # m: peça do chassi mais comprida que isto (e estreita) = longarina
RAIL_W = 0.25                      # m: largura máxima de uma longarina (alma + abas)
RAIL_X = (0.3, 0.8)                # m: |x| do centro da longarina
ASM_BEHIND = 0.02                  # m: o conjunto de fábrica começa pelo menos isto atrás do fim das longarinas
TOUCH = 0.015                      # m: peças a menos disto se tocam
NEAR_MAX = 0.30                    # m: escora curta até um suporte a no máximo isto na frente da barra solta
RB_H, RB_D = 0.62, 0.29            # m: maior altura e fundo (com as lanternas) dos para-choques da oficina (rear_t231)
RB_NOM_W = 2.40                    # m: largura nominal dos para-choques da oficina
TUCK = 0.01                        # m: a frente da peça entra isto embaixo da quina de trás da carga
GAP_TOP = 0.006                    # m: folga entre o topo da peça e o fundo da carga
FACE_GAP = 0.005                   # m: folga entre a frente da peça e o que fica do caminhão
BRACE_T = 0.05                     # m: espessura da chapa de pendurar / escora
PLATE_W, PLATE_H = (0.40, 0.60), (0.17, 0.30)    # m: faixa de tamanho do retângulo branco da placa de fábrica


def pieces() -> list:
    """Ilhas de todas as malhas (menos rodas): {"m": material, "lo", "hi", "faces": [[(x,y,z) Godot] ...]}."""
    import bmesh
    out = []
    for o in sorted(bpy.data.objects, key=lambda o: o.name):
        if o.type != "MESH" or o.name.startswith("wheel_"):
            continue
        base = o.name.split(".")[0]
        bm = bmesh.new()
        me = o.to_mesh()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        o.to_mesh_clear()
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
        bm.faces.ensure_lookup_table()
        seen = set()
        for f in bm.faces:
            if f.index in seen:
                continue
            isl, stack = [], [f]
            seen.add(f.index)
            while stack:
                g = stack.pop()
                isl.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if h.index not in seen:
                            seen.add(h.index)
                            stack.append(h)
            faces = [[(v.co.x, v.co.z, -v.co.y) for v in g.verts] for g in isl]
            vs = np.array([p for fc in faces for p in fc])
            out.append({"m": base, "lo": vs.min(0), "hi": vs.max(0), "faces": faces})
        bm.free()
    return out


def _tree(ps: list):
    verts, polys = [], []
    for p in ps:
        for fc in p["faces"]:
            i0 = len(verts)
            verts += [Vector((x, -z, y)) for x, y, z in fc]          # Godot -> Blender
            polys.append(list(range(i0, i0 + len(fc))))
    return BVHTree.FromPolygons(verts, polys) if polys else None


def _ray(tree, p, d, reach):
    """Distância do primeiro toque saindo de `p` (Godot) na direção `d` (Godot), ou None."""
    if tree is None:
        return None
    o = Vector((p[0], -p[2], p[1]))
    dv = Vector((d[0], -d[2], d[1]))
    hit = tree.ray_cast(o, dv, reach)
    return None if hit[0] is None else float(hit[3])


def _near(a: dict, b: dict, eps: float = TOUCH) -> bool:
    return bool(np.all(a["lo"] - eps <= b["hi"]) and np.all(b["lo"] - eps <= a["hi"]))


def _box(lo, hi, pad: float = 0.0) -> list:
    return [[round(float(v) - pad, 3) for v in lo], [round(float(v) + pad, 3) for v in hi]]


def _rails(ps: list, sill: float) -> dict:
    out = {}
    for p in ps:
        sz = p["hi"] - p["lo"]
        cx = (p["lo"][0] + p["hi"][0]) / 2
        if sz[2] < RAIL_LEN or sz[0] > RAIL_W or not (RAIL_X[0] <= abs(cx) <= RAIL_X[1]):
            continue
        if p["hi"][1] > sill - 0.04 or p["lo"][1] < 0.15:
            continue
        k = "r" if cx > 0 else "l"
        r = out.setdefault(k, {"lo": p["lo"].copy(), "hi": p["hi"].copy()})
        r["lo"] = np.minimum(r["lo"], p["lo"])
        r["hi"] = np.maximum(r["hi"], p["hi"])
    return {k: {"x0": round(float(v["lo"][0]), 3), "x1": round(float(v["hi"][0]), 3), "y0": round(float(v["lo"][1]), 3),
                "y1": round(float(v["hi"][1]), 3), "z": round(float(v["hi"][2]), 3)} for k, v in sorted(out.items())}


def _is_plate(p: dict, rz: float, sill: float) -> bool:
    sz = p["hi"] - p["lo"]
    c = (p["lo"] + p["hi"]) / 2
    return (p["m"] == "truck_paint_white" and PLATE_W[0] <= sz[0] <= PLATE_W[1] and PLATE_H[0] <= sz[1] <= PLATE_H[1]
            and sz[2] <= 0.06 and abs(c[0]) < 0.12 and c[2] > rz - 0.35 and c[1] < sill + 0.15)


def _clusters(items: list) -> list:
    groups = []
    for p in items:
        hit = [i for i, g in enumerate(groups) if any(_near(p, q) for q in g)]
        merged = [p]
        for i in hit:
            merged += groups[i]
        groups = [g for i, g in enumerate(groups) if i not in hit] + [merged]
    out = []
    for g in groups:
        lo = np.min([p["lo"] for p in g], 0)
        hi = np.max([p["hi"] for p in g], 0)
        out.append({"items": g, "lo": lo, "hi": hi})
    out.sort(key=lambda c: (round(float(c["lo"][2]), 3), round(float(c["lo"][1]), 3), round(float(c["lo"][0]), 3)))
    return out


def _overlap(a0, a1, b0, b1) -> float:
    return min(a1, b1) - max(a0, b0)


def _stock_braces(cl: dict, anchors: list, rails: dict) -> list:
    """Suportes de uma barra de fábrica solta: por lado, escora curta até o suporte mais perto na frente dela; sem ele, a
    longarina continua até a barra (+ chapa de pendurar se a barra fica abaixo/acima da longarina)."""
    out = []
    lo, hi = cl["lo"], cl["hi"]
    for side, sx in (("r", 1), ("l", -1)):
        xa, xb = (0.15, float(hi[0])) if sx > 0 else (float(lo[0]), -0.15)
        best = None
        for a in anchors:
            ox = _overlap(xa, xb, a["lo"][0], a["hi"][0])
            oy = _overlap(lo[1], hi[1], a["lo"][1], a["hi"][1])
            gap = float(lo[2] - a["hi"][2])
            if ox >= 0.04 and oy >= 0.05 and -0.005 <= gap <= NEAR_MAX and (best is None or gap < best[0]):
                best = (gap, a, ox, oy)
        if best is not None:
            gap, a, _, _ = best
            x0, x1 = max(xa, a["lo"][0]), min(xb, a["hi"][0])
            y0, y1 = max(lo[1], a["lo"][1]), min(hi[1], a["hi"][1])
            cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
            hx, hy = min(0.05, (x1 - x0) / 2), min(0.08, (y1 - y0) / 2)
            out.append({"b": _box((cx - hx, cy - hy, a["hi"][2] - 0.01), (cx + hx, cy + hy, lo[2] + 0.01)), "kind": "strut"})
            continue
        r = rails.get(side)
        if r is None:
            continue
        out.append({"b": _box((r["x0"], r["y0"], r["z"] - 0.01), (r["x1"], r["y1"], lo[2] + 0.005)), "kind": "rail"})
        h = hi[1] - lo[1]
        if hi[1] < r["y0"] + 0.04:                  # barra abaixo da longarina: chapa de pendurar encostada na frente dela
            out.append({"b": _box((r["x0"], lo[1] + 0.3 * h, lo[2] - BRACE_T), (r["x1"], r["y0"] + 0.06, lo[2] + 0.005)),
                        "kind": "hanger"})
        elif lo[1] > r["y1"] - 0.04:                # barra acima da longarina
            out.append({"b": _box((r["x0"], r["y1"] - 0.06, lo[2] - BRACE_T), (r["x1"], hi[1] - 0.3 * h, lo[2] + 0.005)),
                        "kind": "hanger"})
    return out


def _part_place(tree, rz: float, sill: float, hw: float) -> dict:
    """Topo e frente do para-choque da oficina: topo no fundo da carga, frente no que fica do caminhão (raios)."""
    hwr = hw - 0.01
    s = min(max(2 * hwr / RB_NOM_W, 0.85), 1.15)
    H, D = RB_H * s, RB_D * s
    xs = [round(-hwr + 2 * hwr * i / 26, 4) for i in range(27)]
    face, top = rz - TUCK, sill - GAP_TOP
    for _ in range(6):
        old = (face, top)
        ys = np.arange(top - H, top + 1e-6, 0.02)
        far = -99.0
        for x in xs:
            for y in ys:
                d = _ray(tree, (x, float(y), 4.0), (0, 0, -1), 6.0)
                if d is not None:
                    far = max(far, 4.0 - d)
        if far > face - FACE_GAP:
            face = far + FACE_GAP
        low = 99.0
        for x in xs:
            for z in (face + 0.01, face + D / 2, face + D - 0.01):
                y0 = top - 0.10
                d = _ray(tree, (x, y0, z), (0, 1, 0), 1.5)
                if d is not None:
                    low = min(low, y0 + d)
        if low < top + GAP_TOP:
            top = low - GAP_TOP
        if abs(old[0] - face) < 1e-4 and abs(old[1] - top) < 1e-4:
            break
    return {"top": round(float(top), 3), "face": round(float(face), 3), "half_w": round(hwr, 3), "scale": round(s, 3),
            "h_max": round(H, 3), "d_max": round(D, 3)}


def _face_touch(tree, place: dict, rails: dict) -> dict:
    """Por lado: algo do caminhão encosta na frente da peça (raios da frente para a frente, a menos de 2 cm) em pelo
    menos 15 cm de largura, abaixo da quina da carga (12 cm abaixo do topo)? Então a longarina não precisa continuar até
    ela (ex.: escoras cromadas da caçamba)."""
    out = {}
    face, top = place["face"], place["top"]
    for side, sx in (("r", 1), ("l", -1)):
        hits = []
        for i in range(40):
            x = sx * (0.2 + (place["half_w"] - 0.2) * i / 39)
            for y in np.arange(top - 0.45, top - 0.12, 0.03):
                d = _ray(tree, (x, float(y), face - 0.001), (0, 0, -1), 0.03)
                if d is not None and d <= 0.02:
                    hits.append(abs(x))
                    break
        out[side] = bool(hits) and (max(hits) - min(hits)) >= 0.15
    return out


def rear_mount(m: dict) -> dict:
    """Tudo da traseira (ver o cabeçalho). Chame com o caminhão importado na cena (TM.import_truck)."""
    bx = m["box"]
    rz, sill, hw = float(bx["rear_z"]), float(bx["bottom_y"]), min(float(bx["half_w"]), 1.30)
    ps = pieces()
    rails = _rails(ps, sill)
    rail_end = min([r["z"] for r in rails.values()] or [rz - 0.5])
    plates, asm, kept = [], [], []
    for p in ps:
        sz = p["hi"] - p["lo"]
        if _is_plate(p, rz, sill):
            plates.append(p)
        elif (p["lo"][2] > rail_end + ASM_BEHIND and p["lo"][1] < sill - 0.03 and p["hi"][1] <= sill + 0.012
              and sz[0] <= 2.7 and abs(p["lo"][0]) <= hw + 0.2 and abs(p["hi"][0]) <= hw + 0.2
              and not p["m"].startswith(("truck_rubber", "truck_paint_white_box", "truck_mural"))):
            asm.append(p)
        else:
            kept.append(p)
    tree = _tree(kept)
    # conjunto de fábrica: grupos que se tocam; solto = nenhum toca o que fica do caminhão
    cls = _clusters(asm)
    tied_i = {i for i, c in enumerate(cls) if any(_near(c, k) for k in kept)}
    for _ in range(4):                               # (grupo que toca um grupo já preso também está preso)
        more = {i for i, c in enumerate(cls) if i not in tied_i and any(_near(c, cls[t]) for t in tied_i)}
        if not more:
            break
        tied_i |= more
    tied = [c for i, c in enumerate(cls) if i in tied_i]
    loose = [c for i, c in enumerate(cls) if i not in tied_i]
    anchors = [{"lo": k["lo"], "hi": k["hi"]} for k in kept] + [{"lo": q["lo"], "hi": q["hi"]} for c in tied for q in c["items"]]
    braces = []
    for c in loose:
        if c["hi"][0] - c["lo"][0] >= 0.8:           # (barra; peças pequenas soltas ficam como estão)
            braces += _stock_braces(c, anchors, rails)
    place = _part_place(tree, rz, sill, hw)
    touch = _face_touch(tree, place, rails)
    for k, r in rails.items():
        r["touch"] = touch.get(k, False)
    stock_back = max([float(c["hi"][2]) for c in cls if c["hi"][0] - c["lo"][0] >= 0.8] or [rz + 0.2])
    plate = None
    if plates:
        lo = np.min([p["lo"] for p in plates], 0)
        hi = np.max([p["hi"] for p in plates], 0)
        plate = {"c": [0.0, round(float(lo[1] + hi[1]) / 2, 3), round(float(hi[2]), 3)],
                 "w": round(float(hi[0] - lo[0]), 3), "h": round(float(hi[1] - lo[1]), 3)}
    return {
        "sill_y": round(sill, 3), "rail_end_z": round(rail_end, 3), "rails": rails,
        "hide_parts": sorted([{"b": _box(p["lo"], p["hi"], 0.004), "m": p["m"]} for p in asm], key=lambda d: (d["m"], d["b"])),
        "plate_parts": sorted([{"b": _box(p["lo"], p["hi"], 0.004), "m": p["m"]} for p in plates], key=lambda d: (d["m"], d["b"])),
        "stock_braces": braces, "stock_loose": len(loose), "stock_back_z": round(stock_back, 3),
        "plate": plate, "part": place,
    }
