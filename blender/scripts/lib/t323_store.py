"""T-323: fachada da loja do drive-in (atrás da mesa do mapa da Campanha) e o terraço, em coordenadas Godot com a
origem na linha do vidro (x = STORE_X do jogo, z = -2); a loja fica para -x, o pátio para +x.

Loja de beira de estrada com artigos para caminhoneiro: vitrine de vidro com montantes de alumínio, piso, teto com
luminárias, estantes de metal e madeira do pacote Storage Solutions cheias de caixas de papelão, caixas plásticas,
sacos e embalagens coloridas, caixa registradora, cartazes colados no vidro. Terraço: mesa de madeira com pés de aço,
2 banquetas de vinil vermelho, cinzeiro com o cigarro aceso (a fumaça é do jogo), lata de café, caneta, caderno e
chaves. O mapa de papel, a luminária pendurada e os textos japoneses dos cartazes são do jogo (MenuStopT323).
"""
from __future__ import annotations

import math
import random

from . import t323_kit as K

DEPTH = 4.4
HALF = 8.0
GLASS_X = 0.05
GLASS_Y = (0.25, 2.7)
TABLE = (2.6, -4.5)             # centro da mesa (local)
TOP_Y = 0.79


def _shell(S):
    alu = (0.70, 0.72, 0.74)
    S.box("t323_plain", (0.3, 0.9, 2 * HALF + 0.2), (-0.1, 3.15, 0.0), col=(0.09, 0.09, 0.1))
    S.box("t323_metal", (0.12, GLASS_Y[0], 2 * HALF), (0.0, GLASS_Y[0] / 2, 0.0), col=(0.18, 0.18, 0.2))
    for z in (-8.0, -4.0, 0.0, 4.0, 8.0):
        S.box("t323_metal", (0.16, GLASS_Y[1] - GLASS_Y[0] + 0.1, 0.12), (0.06, (GLASS_Y[0] + GLASS_Y[1]) / 2, z), col=alu)
    for y in GLASS_Y:
        S.box("t323_metal", (0.14, 0.08, 2 * HALF), (0.06, y, 0.0), col=alu)
    for k in range(4):
        z0, z1 = -8.0 + k * 4.0 + 0.06, -4.0 + k * 4.0 - 0.06
        S.poly("t323_glass", [(GLASS_X, GLASS_Y[0] + 0.04, z0), (GLASS_X, GLASS_Y[0] + 0.04, z1), (GLASS_X, GLASS_Y[1] - 0.04, z1),
                              (GLASS_X, GLASS_Y[1] - 0.04, z0)], out=("n", 1, 0, 0))
    S.poly("t323_plain", [(-DEPTH, 0.004, -HALF), (0, 0.004, -HALF), (0, 0.004, HALF), (-DEPTH, 0.004, HALF)], col=(0.40, 0.41, 0.39),
           out=("n", 0, 1, 0))
    for k in range(int(2 * HALF / 0.6)):                         # rejunte do piso a cada 60 cm
        z = -HALF + k * 0.6
        S.poly("t323_plain", [(-DEPTH, 0.006, z), (0, 0.006, z), (0, 0.006, z + 0.012), (-DEPTH, 0.006, z + 0.012)],
               col=(0.45, 0.45, 0.42), out=("n", 0, 1, 0))
    S.poly("t323_plain", [(-DEPTH, 2.95, -HALF), (0, 2.95, -HALF), (0, 2.95, HALF), (-DEPTH, 2.95, HALF)], col=(0.84, 0.84, 0.82),
           out=("n", 0, -1, 0))
    S.poly("t323_plain", [(-DEPTH, 0, -HALF), (-DEPTH, 0, HALF), (-DEPTH, 2.95, HALF), (-DEPTH, 2.95, -HALF)], col=(0.72, 0.66, 0.55),
           out=("n", 1, 0, 0))
    for z, n in ((-HALF, 1), (HALF, -1)):
        S.poly("t323_plain", [(-DEPTH, 0, z), (0, 0, z), (0, 2.95, z), (-DEPTH, 2.95, z)], col=(0.72, 0.66, 0.55), out=("n", 0, 0, n))
    for x in (-1.0, -3.1):                                       # luminárias de teto
        for k in range(7):
            z = -6.6 + k * 2.2
            S.box("t323_plain", (0.24, 0.05, 1.3), (x, 2.92, z), col=(0.85, 0.85, 0.85))
            S.box("t323_glow", (0.16, 0.02, 1.2), (x, 2.89, z), col=(1.0, 0.98, 0.93))


def _goods(S, P, rack_polys, at, ry, rng, sparse=False):
    """Mercadorias em cada nível da estante (níveis = tábuas viradas para cima)."""
    c = S.cells["props"]
    levels = sorted({round(max(p[1] for p in pts), 2) for pts, _u, m in rack_polys
                     if "Wood" in m and K._normal(pts)[1] > 0.9})
    xs = [p[0] for pts, _u, _m in rack_polys for p in pts]
    zs = [p[2] for pts, _u, _m in rack_polys for p in pts]
    length = max(xs) - min(xs)
    depth = max(zs) - min(zs)
    packs = c["packs"]
    for li, y in enumerate(levels):
        if y > 2.45 or (sparse and li % 2 == 1):
            continue
        gap = (levels[li + 1] - y) if li + 1 < len(levels) else 0.6
        s = -length / 2 + 0.08
        while s < length / 2 - 0.25:
            kind = rng.random()
            if kind < 0.42:
                name = rng.choice(["PaperBox01", "PaperBox02", "PaperBox04"])
                sz = K.size_of(P[name])
                sc = min(1.25, (gap - 0.06) / sz[1]) if gap < sz[1] * 1.25 + 0.06 else 1.25
                w = max(sz[0], sz[2]) * sc
                n_stack = 2 if sz[1] * sc * 2 < gap - 0.05 and rng.random() < 0.5 else 1
                for k in range(n_stack):
                    loc = (s + w / 2, y + k * sz[1] * sc, rng.uniform(-0.05, 0.05))
                    _place(S, P[name], at, ry, loc, rng.uniform(-6, 6) + 90 * rng.randint(0, 1), sc, c["cardboard"],
                           (1.0, rng.uniform(0.9, 1.0), rng.uniform(0.82, 0.95)))
            elif kind < 0.62:
                name, cell = rng.choice([("PlasticBox02_Blue", "plastic_blue"), ("PlasticBox02_Yellow", "plastic_yellow"),
                                         ("PlasticBox02_Grey", "plastic_grey"), ("PlasticBox02_Grey", "plastic_green")])
                sz = K.size_of(P[name])
                sc = min(0.7, (gap - 0.05) / sz[1])
                w = sz[0] * sc
                _place(S, P[name], at, ry, (s + w / 2, y, 0.0), 0.0, sc, c[cell])
            elif kind < 0.0:                                      # sacos plásticos: pareciam pedras e custam 400 tri
                name = rng.choice(["PlasticBag01", "PlasticBag02", "PlasticBag03"])
                sz = K.size_of(P[name])
                sc = min(0.9, (gap - 0.05) / sz[1])
                w = max(sz[0], sz[2]) * sc
                tint = rng.choice([(1, 1, 1), (0.9, 0.95, 1.0), (1.0, 0.92, 0.8)])
                _place(S, P[name], at, ry, (s + w / 2, y, 0.0), rng.uniform(0, 360), sc, c["bag"], tint)
            else:                                                 # fileira de embalagens coloridas (frente com arte)
                cols = rng.randint(3, 6)
                cell_i = rng.randint(0, 15)
                r_, c_ = divmod(cell_i, 4)
                du, dv = (packs[2] - packs[0]) / 4, (packs[3] - packs[1]) / 4
                sub = (packs[0] + c_ * du, packs[3] - (r_ + 1) * dv, packs[0] + (c_ + 1) * du, packs[3] - r_ * dv)
                pw, ph, pd = rng.uniform(0.14, 0.22), min(gap - 0.06, rng.uniform(0.18, 0.3)), rng.uniform(0.1, 0.18)
                w = cols * (pw + 0.01)
                for k in range(cols):
                    for row in range(2):
                        loc = (s + k * (pw + 0.01) + pw / 2, y + ph / 2, depth / 2 - pd / 2 - 0.04 - row * (pd + 0.01))
                        _box(S, at, ry, (pw, ph, pd), loc, sub)
            s += w + rng.uniform(0.02, 0.08)


def _xf(at, ry, p):
    q = K.rot_y(p, ry)
    return (at[0] + q[0], at[1] + q[1], at[2] + q[2])


def _place(S, polys, at, ry, loc, rot, sc, cell, col=(1, 1, 1)):
    S.mesh("t323_props", polys, at=_xf(at, ry, loc), ry=ry + rot, scale=sc, cell=cell, col=col)


def _box(S, at, ry, size, loc, cell):
    """Embalagem: caixa com a arte da célula em todas as faces (frente = +z da estante)."""
    S.box("t323_props", size, _xf(at, ry, loc), mode="cell", cell=cell, ry=ry)


def _racks(S, P):
    rng = random.Random(3230)
    racks = [("Shelving04", -1.3, -6.0), ("Shelving07", -1.3, -1.9), ("Shelving04", -1.3, 5.9),
             ("Shelving03", -3.4, -6.0), ("Shelving07", -3.4, -1.9), ("Shelving03", -3.4, 2.2), ("Shelving04", -3.4, 6.0)]
    for name, x, z in racks:
        polys = P[name]
        sz = K.size_of(polys)
        if sz[2] > sz[0]:                                      # deixa o comprimento em x (o código das mercadorias usa x)
            polys = [([K.rot_y(q, 90) for q in pts], u, m) for pts, u, m in polys]
        ry_face = 90.0                                         # comprimento ao longo do vidro (z); frente (+z) para o vidro
        at = (x, 0.0, z)
        for pts, uvs, m in polys:
            q = [_xf(at, ry_face, p) for p in pts]
            if "Wood" in m:
                S.poly("t323_wood", q, "wood")
            else:
                S.poly("t323_metal", q, col=(0.20, 0.21, 0.22))
        _goods(S, P, polys, at, ry_face, rng, sparse=x < -2.0)
    # caixa registradora e balcão (perto da porta, z 1..3,4)
    S.box("t323_plain", (0.6, 0.95, 2.4), (-0.75, 0.475, 2.2), col=(0.55, 0.12, 0.14))
    S.box("t323_wood", (0.7, 0.04, 2.5), (-0.75, 0.97, 2.2), mode="wood")
    S.box("t323_plain", (0.34, 0.16, 0.34), (-0.8, 1.07, 1.6), col=(0.15, 0.15, 0.16))
    S.box("t323_plain", (0.26, 0.2, 0.03), (-0.8, 1.27, 1.48), col=(0.15, 0.15, 0.16), front_cell=S.cells["decals"]["screen"],
          front_mat="t323_decal_glow")


def _posters(S):
    d = S.cells["decals"]
    for cell, z0, z1, y0, y1 in (("poster_a", -7.4, -6.6, 1.1, 2.17), ("poster_b", -3.6, -2.95, 1.25, 2.12),
                                 ("notice_a", 0.4, 0.75, 1.35, 1.83), ("poster_a", 4.4, 5.2, 1.1, 2.17)):
        S.poly("t323_decal", [(GLASS_X - 0.012, y0, z1), (GLASS_X - 0.012, y0, z0), (GLASS_X - 0.012, y1, z0),
                              (GLASS_X - 0.012, y1, z1)], "cell", cell=d[cell], out=("n", 1, 0, 0))


def _terrace(S):
    tx, tz = TABLE
    S.box("t323_wood", (1.0, 0.045, 1.7), (tx, TOP_Y - 0.0225, tz), mode="wood")
    S.box("t323_plain", (1.02, 0.02, 1.72), (tx, TOP_Y - 0.05, tz), col=(0.22, 0.14, 0.08))
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        S.box("t323_metal", (0.04, TOP_Y - 0.06, 0.04), (tx + sx * 0.42, (TOP_Y - 0.06) / 2, tz + sz * 0.76), col=(0.18, 0.18, 0.2))
    for sz in (-1, 1):
        S.box("t323_metal", (0.84, 0.06, 0.03), (tx, TOP_Y - 0.09, tz + sz * 0.76), col=(0.18, 0.18, 0.2))
    for sx in (-1, 1):
        S.box("t323_metal", (0.03, 0.06, 1.5), (tx + sx * 0.42, TOP_Y - 0.09, tz), col=(0.18, 0.18, 0.2))
    for dz in (-1.12, 1.12):                                         # banquetas
        bx, bz = tx + 0.12, tz + dz
        S.cyl("t323_plain", 0.19, 0.08, (bx, 0.6, bz), col=(0.55, 0.06, 0.08), seg=18)
        S.cyl("t323_metal", 0.195, 0.025, (bx, 0.59, bz), col=(0.75, 0.76, 0.78), seg=18, caps=False)
        for k in range(4):
            a = math.tau * (k + 0.5) / 4
            S.tube("t323_metal", (bx + 0.12 * math.cos(a), 0.6, bz + 0.12 * math.sin(a)),
                   (bx + 0.2 * math.cos(a), 0.0, bz + 0.2 * math.sin(a)), 0.012, col=(0.75, 0.76, 0.78), seg=6)
        for k in range(8):
            a0, a1 = math.tau * k / 8, math.tau * (k + 1) / 8
            S.tube("t323_metal", (bx + 0.17 * math.cos(a0), 0.24, bz + 0.17 * math.sin(a0)),
                   (bx + 0.17 * math.cos(a1), 0.24, bz + 0.17 * math.sin(a1)), 0.009, col=(0.75, 0.76, 0.78), seg=5)
    # sobre a mesa: cinzeiro com bitucas e o cigarro aceso, lata de café, caneta, caderno, chaves
    ax, az = tx - 0.33, tz + 0.66
    S.cyl("t323_metal", 0.07, 0.028, (ax, TOP_Y, az), col=(0.62, 0.63, 0.65), seg=16)
    S.cyl("t323_plain", 0.055, 0.004, (ax, TOP_Y + 0.025, az), col=(0.12, 0.11, 0.1), seg=14)
    for k, (dx, dz, r) in enumerate(((0.02, -0.01, 30), (-0.025, 0.015, -50), (0.0, 0.03, 110))):
        a = math.radians(r)
        p0 = (ax + dx, TOP_Y + 0.032, az + dz)
        p1 = (ax + dx + 0.03 * math.cos(a), TOP_Y + 0.034, az + dz + 0.03 * math.sin(a))
        S.tube("t323_plain", p0, p1, 0.004, col=(0.92, 0.88, 0.8) if k else (0.85, 0.6, 0.3), seg=5)
    c0 = (ax + 0.06, TOP_Y + 0.03, az - 0.01)
    c1 = (ax + 0.135, TOP_Y + 0.036, az - 0.035)
    S.tube("t323_plain", c0, c1, 0.0045, col=(0.96, 0.95, 0.92), seg=6)
    S.tube("t323_plain", (c0[0] - 0.02, c0[1] - 0.001, c0[2] + 0.007), c0, 0.0048, col=(0.85, 0.55, 0.25), seg=6)
    S.cyl("t323_glow", 0.0047, 0.006, (c1[0], c1[1] - 0.0047, c1[2]), col=(1.0, 0.35, 0.05), seg=6)
    can = S.cells["decals"]["can"]
    S.cyl("t323_decal", 0.033, 0.12, (tx + 0.3, TOP_Y, tz + 0.55), seg=14, cell=can, wrap=True)
    S.cyl("t323_metal", 0.03, 0.006, (tx + 0.3, TOP_Y + 0.12, tz + 0.55), col=(0.8, 0.8, 0.82), seg=14)
    S.cyl("t323_plain", 0.0045, 0.14, (tx + 0.05, TOP_Y + 0.006, tz - 0.25), col=(0.1, 0.25, 0.7), axis="z", seg=6)
    S.box("t323_plain", (0.16, 0.012, 0.22), (tx - 0.28, TOP_Y + 0.006, tz - 0.62), col=(0.2, 0.25, 0.45), ry=-12)
    S.poly("t323_decal", [(tx - 0.35, TOP_Y + 0.0125, tz - 0.71), (tx - 0.22, TOP_Y + 0.0125, tz - 0.73),
                          (tx - 0.20, TOP_Y + 0.0125, tz - 0.53), (tx - 0.33, TOP_Y + 0.0125, tz - 0.51)],
           "cell", cell=S.cells["decals"]["paper"], out=("n", 0, 1, 0))
    S.box("t323_metal", (0.05, 0.008, 0.025), (tx + 0.33, TOP_Y + 0.004, tz - 0.6), col=(0.8, 0.75, 0.4), ry=30)
    S.box("t323_plain", (0.04, 0.01, 0.08), (tx + 0.38, TOP_Y + 0.005, tz - 0.63), col=(0.9, 0.2, 0.5), ry=30)
    return {"smoke": c1, "table": (tx, TOP_Y, tz)}


def build(S, P):
    S.y_floor = 0.0
    _shell(S)
    _racks(S, P)
    _posters(S)
    return _terrace(S)
