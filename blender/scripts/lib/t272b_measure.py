"""T-272 etapa 4b (teto e laterais): medidas por raios na malha real (coordenadas do Godot).

- `functional_lamps`: vértices das luzes que FICAM no caminhão de fábrica limpo (etapa 2, StockClean no jogo): sem as
  luzinhas de enfeite (peça solta de até 12 cm) nem os marcadores laterais âmbar (4 x 7 x 16 cm). O contorno de LED
  grande e a escada da quina usam só estas (antes as luzinhas que o jogo tira cortavam o contorno e estreitavam a escada).
- `fender_axles`: um para-lama por eixo de trás e por lado (1 no leve e no Canter, 2 no médio/graneleira/homenagens,
  3 no longo): centro e raio do pneu, largura do rodado de fora, raio de fora do para-lama de fábrica e, a cada 5 graus
  do arco, o espaço livre até a primeira coisa do caminhão (fundo do baú, chassi, tanque, para-barro) por raios.
Determinístico (grades fixas de raios, nada aleatório).
"""
from __future__ import annotations

import math

import bpy
import numpy as np
from mathutils import Vector

DECO_MAX = 0.12                    # m: = StockClean.DECO_MAX (luzinha de enfeite)
MARKER = (0.04, 0.07, 0.16)        # m: = StockClean.MARKER_DIMS
MARKER_TOL = 0.025

# --- para-lamas (T-272 4b, docx imagem 8)
FD_ANG = 5                         # graus entre os raios do arco (0 = para trás, 90 = em cima, 180 = para a frente)
FD_CLR = 0.045                     # m: folga mínima do pneu até o lado de dentro do para-lama (zona da roda = pneu + 3 cm)
FD_STOCK = 0.10                    # m: o para-lama de fábrica fica até isto acima do pneu (casca fina)
FD_REACH = 0.30                    # m: o espaço livre é medido até isto além do lado de dentro
FD_XS = 4                          # raios ao longo da largura do rodado


def _islands(o) -> list:
    """Peças soltas (ilhas) de uma malha em coordenadas do Godot: lista de arrays Nx3."""
    import bmesh
    me = o.to_mesh()
    me.transform(o.matrix_world)
    bm = bmesh.new()
    bm.from_mesh(me)
    o.to_mesh_clear()
    bm.verts.ensure_lookup_table()
    seen, out = set(), []
    for v in bm.verts:
        if v.index in seen:
            continue
        stack, isl = [v], []
        seen.add(v.index)
        while stack:
            q = stack.pop()
            isl.append(q.co.copy())
            for e in q.link_edges:
                w = e.other_vert(q)
                if w.index not in seen:
                    seen.add(w.index)
                    stack.append(w)
        a = np.array([[c.x, c.z, -c.y] for c in isl])
        out.append(a)
    bm.free()
    return out


def _removed(a: np.ndarray, amber: bool) -> bool:
    """A peça de luz sai no caminhão limpo (StockClean): luzinha pequena ou marcador lateral âmbar."""
    ext = a.max(0) - a.min(0)
    if float(ext.max()) <= DECO_MAX:
        return True
    if amber:
        d = sorted(float(x) for x in ext)
        if all(abs(d[i] - sorted(MARKER)[i]) <= MARKER_TOL for i in range(3)) and abs(float(a[:, 0].mean())) > 0.8:
            return True
    return False


def functional_lamps() -> np.ndarray:
    """Vértices (Godot) das lâmpadas que ficam no caminhão limpo."""
    keep = []
    for o in sorted(bpy.data.objects, key=lambda o: o.name):
        if o.type != "MESH" or not o.name.startswith("truck_lamp"):
            continue
        amber = "amber" in o.name
        for a in _islands(o):
            if not _removed(a, amber):
                keep.append(a)
    return np.concatenate(keep) if keep else np.zeros((0, 3))


def removed_lamp_faces(o) -> set:
    """Índices das faces de `o` que pertencem a luzinhas/marcadores que o jogo tira (para a BVH da escada da carga)."""
    import bmesh
    me = o.to_mesh()
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.transform(o.matrix_world)
    o.to_mesh_clear()
    bm.faces.ensure_lookup_table()
    seen, dead = set(), set()
    amber = "amber" in o.name
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, isl = [f], []
        seen.add(f.index)
        while stack:
            q = stack.pop()
            isl.append(q)
            for e in q.edges:
                for g in e.link_faces:
                    if g.index not in seen:
                        seen.add(g.index)
                        stack.append(g)
        a = np.array([[v.co.x, v.co.z, -v.co.y] for q in isl for v in q.verts])
        if _removed(a, amber):
            dead |= {q.index for q in isl}
    bm.free()
    return dead


# ----------------------------------------------------------------------------- para-lamas por eixo
def _wheel_sets(objs: dict) -> dict:
    """{(lado, zc): array de vértices do rodado} dos eixos de TRÁS (nós wheel_r_*), lado 1 = direita."""
    out: dict = {}
    for n, v in objs.items():
        if not n.startswith("wheel_r"):
            continue
        zc = round(float((v[:, 2].min() + v[:, 2].max()) / 2), 2)
        sx = 1 if float(v[:, 0].mean()) > 0 else -1
        out.setdefault((sx, zc), []).append(v)
    return {k: np.concatenate(v) for k, v in out.items()}


def _hits(tree, o: Vector, d: Vector, reach: float) -> list:
    """Distâncias de todas as faces que o raio atravessa até `reach` (BVH acha a primeira; recomeça logo depois)."""
    out, t = [], 0.0
    for _ in range(12):
        h = tree.ray_cast(o + d * (t + 1e-4), d, reach - t)
        if h[0] is None:
            break
        t = t + 1e-4 + h[3]
        out.append(t)
    return out


def _axles(data: dict, tree) -> list:
    """Eixos de trás (os 2 lados), de trás para a frente, com o raio de fora do para-lama de fábrica (`stock`)."""
    out = []
    for (sx, zc), v in sorted(_wheel_sets(data["objs"]).items(), key=lambda kv: (-kv[0][0], -kv[0][1])):
        ys = v[:, 1]
        yc = float((ys.min() + ys.max()) / 2)
        r = float((ys.max() - ys.min()) / 2)
        ax = np.abs(v[:, 0])
        x_in, x_out = float(ax.min()), float(ax.max())
        xs = [x_in + (x_out - x_in) * (k + 0.5) / FD_XS for k in range(FD_XS)]
        # para-lama de fábrica: casca fina logo acima do pneu (entra e sai do raio antes de r + FD_STOCK)
        stock = 0.0
        for ang in range(30, 151, 10):
            a = math.radians(ang)
            d = Vector((0.0, -math.cos(a), math.sin(a)))
            for x in xs:
                o = Vector((sx * x, -zc, yc)) + d * (r + 0.005)
                hs = _hits(tree, o, d, FD_STOCK + 0.05)
                if len(hs) >= 2 and hs[0] < FD_STOCK and hs[1] - hs[0] < 0.09:
                    stock = max(stock, r + 0.005 + hs[1])
        out.append({"sx": sx, "zc": round(zc, 3), "yc": round(yc, 3), "r": round(r, 3), "x_in": round(x_in, 3),
                    "x_out": round(x_out, 3), "stock": round(stock, 3), "xs": xs})
    return out


def _tree_without_stock(axles: list):
    """BVH do caminhão (sem rodas) SEM o para-lama de fábrica: faces com os 3 vértices no anel do para-lama de cada eixo
    (entre o pneu e o raio de fora medido, na largura do rodado)."""
    import bmesh
    from mathutils.bvhtree import BVHTree
    bm = bmesh.new()
    for o in sorted(bpy.data.objects, key=lambda o: o.name):
        if o.type != "MESH" or o.name.startswith("wheel_"):
            continue
        me = o.to_mesh()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        o.to_mesh_clear()
    rings = [a for a in axles if a["stock"]]

    def in_ring(co) -> bool:
        x, y, z = co.x, co.z, -co.y
        for a in rings:
            if a["sx"] * x < a["x_in"] - 0.08 or a["sx"] * x > a["x_out"] + 0.08:
                continue
            d = math.hypot(z - a["zc"], y - a["yc"])
            if a["r"] + 0.01 <= d <= a["stock"] + 0.006 and y >= a["yc"] - 0.05:
                return True
        return False
    dead = [f for f in bm.faces if all(in_ring(v.co) for v in f.verts)]
    bmesh.ops.delete(bm, geom=dead, context="FACES")
    tree = BVHTree.FromBMesh(bm)
    bm.free()
    return tree, len(dead)


def fenders(data: dict, tree_full) -> dict:
    """{"r": [...], "l": [...]} eixos de trás de cada lado, de trás para a frente. Cada um: zc, yc, r (pneu), x_in/x_out
    (rodado de fora, sem sinal), stock (raio de fora do para-lama de fábrica, 0 = não tem), r_in (lado de dentro do
    para-lama novo: por fora do de fábrica, ou pneu + FD_CLR), room (a cada FD_ANG graus de 0 = para trás a 180 = para a
    frente: distância do centro até a 1ª coisa do caminhão SEM o para-lama de fábrica, no pior ponto da largura do
    rodado; null = livre até r_in + FD_REACH)."""
    axles = _axles(data, tree_full)
    tree, _ = _tree_without_stock(axles)
    out = {"r": [], "l": []}
    for a in axles:
        sx, r = a["sx"], a["r"]
        r_in = r + FD_CLR                     # (o jogo esconde o para-lama de fábrica quando há um novo)
        room = []
        for ang in range(0, 181, FD_ANG):
            t = math.radians(ang)
            d = Vector((0.0, -math.cos(t), math.sin(t)))
            best = None
            for x in a["xs"] + [a["x_out"] + 0.02]:
                o = Vector((sx * x, -a["zc"], a["yc"])) + d * (r + 0.005)
                h = tree.ray_cast(o, d, (r_in - r) + FD_REACH)
                if h[0] is not None:
                    dist = r + 0.005 + h[3]
                    best = dist if best is None else min(best, dist)
            room.append(None if best is None else round(best, 3))
        out["r" if sx > 0 else "l"].append({"zc": a["zc"], "yc": a["yc"], "r": round(r, 3), "x_in": a["x_in"],
                                            "x_out": a["x_out"], "stock": a["stock"], "r_in": round(r_in, 3),
                                            "dang": FD_ANG, "room": room})
    return out
