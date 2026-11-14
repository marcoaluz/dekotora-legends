"""Tetos raros (T-382, pedido do Marco, parte 3): tres pecas do deque frontal (encaixe "andon") com silhuetas proprias.

  deck_torii   portal dourado (torii) sobre a cabine: 2 colunas, travessa curva (kasagi) com as pontas para cima,
               placa de letreiro, 7 lanternas de papel (chochin) penduradas e a corda trancada (shimenawa) com os
               papeis em zigue-zague (shide). As lanternas acendem EM ONDA (de um lado para o outro).
  deck_sensu   leque dobravel gigante (sensu) em pe atras na cabine: 9 paineis pregueados com pintura de ondas
               (seigaiha, celula 12 do atlas), 10 varetas e o pino (kaname). A borda de cada painel acende EM SEQUENCIA.
  deck_pagoda  torre de andons empilhados em 3 andares (pagode), telhadinhos curvos com as quinas para cima, cada
               andar com a sua cor de luz (ciano, ambar, rosa) e a sua fase; ponteira cromada com joia acesa.

Convencao = deque (accessories/deck_t211.py): +Y frente, +X direita, +Z cima, metros; origem = encaixe (base, atras, no
centro). Base sempre do tamanho da caixa da peca (o jogo poe o assento/saia em volta da caixa, SocketSeat._add_skirt).
Largura nominal 2,10 m (o jogo escala pela largura do teto), fundo <= 0,92 m, altura <= 1,18 m (cabe abaixo do topo da
caixa do encaixe em todas as cabines, inclusive a HAYATE, escala 1,15).

ANIMACAO: as luzes que andam (lanternas, bordas do leque, andares) levam a FASE na UV.x (0..1, a mesma em todos os
vertices de um elemento). O jogo usa o modo de assinatura da peca (catalogo "light_anim": wave | sequence | tiers;
LightPatterns.signature_k), que le essa fase: um material por cor, sem script por lampada.
Desenho nosso (nada copiado).
"""
from __future__ import annotations

import math

import bmesh
from mathutils import Vector

from lib import mesh3d as M

from . import t211_kit as K

W = 2.10
ART_WAVES = 12                     # celula do atlas: ondas seigaiha (t211_atlas.py)


def extra_materials() -> dict:
    """Lampadas de cor fixa (andares do pagode) e os materiais da corda/papel do torii (nao mudam com a cor L/R)."""
    return {
        "lamp_cyan": K._mat("lamp_cyan", "#21e6ff", 0.0, 0.5, 2.5),
        "lamp_amber": K._mat("lamp_amber", "#ffb347", 0.0, 0.5, 2.5),
        "lamp_pink": K._mat("lamp_pink", "#ff2e88", 0.0, 0.5, 2.5),
        "rope": K._mat("rope_straw", "#c9a55a", 0.0, 0.85),
        "paper": K._mat("shide_paper", "#f2efe6", 0.0, 0.6),
    }


# ----------------------------------------------------------------------------- formas (bmesh, normais recalculadas)

def phase(o, ph: float):
    """Fase da animacao na UV.x de todos os vertices do objeto (UV.y = 0,5)."""
    me = o.data
    uvl = me.uv_layers.get("UVMap") or me.uv_layers.new(name="UVMap")
    for d in uvl.data:
        d.uv = (ph, 0.5)
    return o


def box(name, x0, x1, y0, y1, z0, z1, mat):
    v = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
    f = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7)]
    return K.mesh_from(name, v, f, mat)


def obox(name, o, u, v, lu, lv, lw0, lw1, mat):
    """Caixa orientada: comprimento `lu` ao longo de `u` a partir de `o`, largura `lv` centrada em `v`, espessura de
    `lw0` a `lw1` ao longo de w = u x v."""
    o, u, v = Vector(o), Vector(u).normalized(), Vector(v).normalized()
    w = u.cross(v).normalized()
    pts = []
    for a in (0.0, lu):
        for b in (-lv / 2, lv / 2):
            for c in (lw0, lw1):
                pts.append(o + u * a + v * b + w * c)
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    return K.mesh_from(name, [tuple(p) for p in pts], f, mat)


def _rings_solid(name, rings, mat, closed_loop=False):
    """Superficie fechada por aneis com o mesmo numero de vertices: quads entre aneis vizinhos; anel de 1 vertice =
    ponta (leque de triangulos). `closed_loop` = o ultimo anel liga no primeiro (secao fechada, ex.: telhado)."""
    bm = bmesh.new()
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    pairs = list(zip(vr[:-1], vr[1:]))
    if closed_loop:
        pairs.append((vr[-1], vr[0]))
    for a, b in pairs:
        if len(a) == 1 and len(b) == 1:
            continue
        if len(a) == 1:
            for k in range(len(b)):
                bm.faces.new([a[0], b[k], b[(k + 1) % len(b)]])
        elif len(b) == 1:
            for k in range(len(a)):
                bm.faces.new([a[k], a[(k + 1) % len(a)], b[0]])
        else:
            n = len(a)
            for k in range(n):
                bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def lathe(name, prof, seg, cx, cy, mat):
    """Solido de revolucao em volta de um eixo vertical em (cx, cy). `prof` = [(raio, z)], com raio 0 nas pontas."""
    rings = []
    for r, z in prof:
        if r <= 1e-6:
            rings.append([(cx, cy, z)])
        else:
            rings.append([(cx + r * math.cos(2 * math.pi * k / seg), cy + r * math.sin(2 * math.pi * k / seg), z) for k in range(seg)])
    return _rings_solid(name, rings, mat)


def sweep(name, pts, radius, seg, mat):
    """Tubo ao longo de `pts` (com tampas em ponta); `radius(i, ang)` = raio no ponto i e no angulo da secao."""
    pts = [Vector(p) for p in pts]
    n = len(pts)
    rings = []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        ref = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        nn = (ref - t * ref.dot(t)).normalized()
        bb = t.cross(nn)
        ring = []
        for k in range(seg):
            a = 2 * math.pi * k / seg
            ring.append(tuple(p + (nn * math.cos(a) + bb * math.sin(a)) * radius(i, a)))
        rings.append(ring)
    return _rings_solid(name, [[tuple(pts[0])]] + rings + [[tuple(pts[-1])]], mat)


def curved_beam(name, x0, x1, n, y0, y1, zb, h, mat):
    """Viga ao longo de X cuja base segue `zb(x)` (pontas curvas para cima), secao y0..y1 x h."""
    rings = []
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        z = zb(x)
        rings.append([(x, y0, z), (x, y1, z), (x, y1, z + h), (x, y0, z + h)])
    bm = bmesh.new()
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    for a, b in zip(vr[:-1], vr[1:]):
        for k in range(4):
            bm.faces.new([a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]])
    bm.faces.new(vr[0])
    bm.faces.new(vr[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def base_plinth(m, D, H=0.06, name="base"):
    """Base (dai) do tamanho da peca: fecha o teto da cabine em volta e da apoio a estrutura."""
    out = [K.wedge_box(name, W, D, H, 0.0, m["trim"], bevel=0.010)]
    out.append(box(name + "_lip", -W / 2 + 0.04, W / 2 - 0.04, D - 0.002, D + 0.010, 0.016, 0.040, m["chrome"]))
    return out


# ----------------------------------------------------------------------------- 1. torii

def deck_torii(m):
    x = extra_materials()
    D, yp = 0.92, 0.50
    o = base_plinth(m, D)
    for s in (-1, 1):                                         # colunas (levemente inclinadas para dentro)
        bx, tx = 0.80 * s, 0.775 * s
        o.append(sweep(f"pillar_{s}", [(bx, yp, 0.10), (tx, yp, 1.0)], lambda i, a: 0.058 if i == 0 else 0.052, 12, m["body"]))
        o.append(lathe(f"kamaki_{s}", [(0, 0.055), (0.076, 0.055), (0.078, 0.150), (0.066, 0.165), (0, 0.165)], 12, bx, yp, m["trim"]))
        o.append(lathe(f"daiwa_{s}", [(0, 0.925), (0.068, 0.925), (0.070, 0.975), (0, 0.975)], 12, tx, yp, m["trim"]))
    o.append(box("nuki", -0.97, 0.97, yp - 0.040, yp + 0.040, 0.660, 0.745, m["body"]))   # travessa de baixo
    o.append(box("gakuzuka", -0.035, 0.035, yp - 0.030, yp + 0.030, 0.740, 0.990, m["body"]))
    o.append(box("plaque", -0.205, 0.205, yp + 0.026, yp + 0.054, 0.775, 0.955, m["trim"]))
    face = K.Face((0.175, yp + 0.054, 0.795), (-0.35, 0, 0), (0, 0, 0.14))
    o.append(K.quad_panel("plaque_sign", face, 0.0, 0.0, 1.0, 1.0, m["sign"], off=0.003, uv_cell=5))

    def zb_shimaki(xx):
        return 0.985 + 0.050 * (abs(xx) / 1.00) ** 2.2

    def zb_kasagi(xx):
        return 1.045 + 0.075 * (abs(xx) / 1.07) ** 2.2

    o.append(curved_beam("shimaki", -1.00, 1.00, 16, yp - 0.055, yp + 0.055, zb_shimaki, 0.062, m["body"]))
    o.append(curved_beam("kasagi", -1.07, 1.07, 18, yp - 0.085, yp + 0.085, zb_kasagi, 0.066, m["trim"]))
    xs = [-0.94, -0.56, -0.28, 0.0, 0.28, 0.56, 0.94]
    for i, lx in enumerate(xs):                               # lanternas (chochin): papel aceso + tampas pretas
        ph = i / (len(xs) - 1)
        prof = [(0, 0.370), (0.046, 0.370), (0.062, 0.388), (0.072, 0.410), (0.077, 0.432), (0.073, 0.447),
                (0.080, 0.468), (0.076, 0.489), (0.080, 0.505), (0.073, 0.527), (0.064, 0.548), (0.046, 0.570), (0, 0.570)]
        o.append(phase(lathe(f"lantern_{i}", prof, 10, lx, yp, m["neon"]), ph))
        o.append(lathe(f"lantern_top_{i}", [(0, 0.566), (0.050, 0.566), (0.050, 0.596), (0, 0.596)], 10, lx, yp, m["trim"]))
        o.append(lathe(f"lantern_bot_{i}", [(0, 0.344), (0.050, 0.344), (0.050, 0.374), (0, 0.374)], 10, lx, yp, m["trim"]))
        o.append(box(f"cord_{i}", lx - 0.006, lx + 0.006, yp - 0.006, yp + 0.006, 0.594, 0.662, m["trim"]))
    for i in range(7):                                        # neon embaixo da travessa curva (corre junto com a onda)
        cx = -0.84 + i * 0.28
        z = zb_shimaki(cx)
        o.append(phase(box(f"neon_{i}", cx - 0.11, cx + 0.11, yp + 0.056, yp + 0.068, z - 0.002, z + 0.016, m["neon"]), i / 6))
    # corda trancada (shimenawa) entre as colunas, na frente da travessa, mais grossa no meio
    ry, n = yp + 0.092, 30
    pts = []
    for i in range(n + 1):
        s = i / n
        xx = -0.765 + 1.53 * s
        pts.append((xx, ry, 0.705 - 0.070 * (1.0 - (xx / 0.765) ** 2)))

    def rope_r(i, a):
        s = i / n
        return (0.024 + 0.012 * math.sin(math.pi * s)) * (1.0 + 0.20 * math.cos(3 * a - s * 2 * math.pi * 7))
    o.append(sweep("shimenawa", pts, rope_r, 10, x["rope"]))
    for k, sx in enumerate((-0.42, -0.14, 0.14, 0.42)):        # papeis em zigue-zague (shide)
        zt = 0.705 - 0.070 * (1.0 - (sx / 0.765) ** 2) - 0.020
        for j in range(3):
            off = 0.012 if j % 2 == 0 else -0.012
            o.append(box(f"shide_{k}_{j}", sx + off - 0.024, sx + off + 0.024, ry - 0.002, ry + 0.002,
                         zt - 0.046 * (j + 1), zt - 0.046 * j - 0.004, x["paper"]))
    return o


# ----------------------------------------------------------------------------- 2. leque (sensu)

FAN_N = 9
FAN_SPAN = math.radians(84.0)      # meia abertura (de cada lado do vertical)


def _fan_geom(yf, pz, A=0.030):
    span = 2 * FAN_SPAN / FAN_N

    def ang(i, u):                 # painel i, u 0..1 dentro dele
        return -FAN_SPAN + span * (i + u)

    def pleat(u):                  # vale nas varetas, crista no meio do painel
        return yf + A * (1.0 - abs(2.0 * u - 1.0))

    def pt(th, r, y):
        return (r * math.sin(th), y, pz + r * math.cos(th))
    return ang, pleat, pt


def _slab(name, samples, radii, front, back, pt, mat):
    """Chapa pregueada: `samples` = [(angulo, y_frente)], aneis `radii`; espessura ate y_frente + back (back < 0)."""
    na, nr = len(samples), len(radii)
    bm = bmesh.new()
    F = [[bm.verts.new(pt(th, r, y + front)) for (th, y) in samples] for r in radii]
    B = [[bm.verts.new(pt(th, r, y + back)) for (th, y) in samples] for r in radii]
    for j in range(nr - 1):
        for i in range(na - 1):
            bm.faces.new([F[j][i], F[j][i + 1], F[j + 1][i + 1], F[j + 1][i]])
            bm.faces.new([B[j][i], B[j + 1][i], B[j + 1][i + 1], B[j][i + 1]])
    for j in (0, nr - 1):                                     # bordas de dentro e de fora
        for i in range(na - 1):
            bm.faces.new([F[j][i], B[j][i], B[j][i + 1], F[j][i + 1]])
    for i in (0, na - 1):                                     # bordas dos lados
        for j in range(nr - 1):
            bm.faces.new([F[j][i], F[j + 1][i], B[j + 1][i], B[j][i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def _uv_art(o, cell, x0, x1, z0, z1):
    """UV plana (x, z) da peca inteira dentro da celula `cell` do atlas (pintura continua de um painel ao outro)."""
    cu, cv = 1.0 / K.ATLAS_COLS, 1.0 / K.ATLAS_ROWS
    col, row = cell % K.ATLAS_COLS, cell // K.ATLAS_COLS
    u0, v0 = col * cu, 1.0 - (row + 1) * cv
    pad = 0.004
    me = o.data
    uvl = me.uv_layers.get("UVMap") or me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co
            su = min(max((c.x - x0) / (x1 - x0), 0.0), 1.0)
            sv = min(max((c.z - z0) / (z1 - z0), 0.0), 1.0)
            uvl.data[li].uv = (u0 + pad + su * (cu - 2 * pad), v0 + pad + sv * (cv - 2 * pad))


def deck_sensu(m):
    D, yf, pz = 0.40, 0.16, 0.14
    r0, r1, rb, R = 0.36, 0.86, 0.855, 1.0
    ang, pleat, pt = _fan_geom(yf, pz)
    o = base_plinth(m, D)
    sub = 8
    samples = [(ang(i, k / sub), pleat(k / sub)) for i in range(FAN_N) for k in range(sub)] + [(ang(FAN_N - 1, 1.0), pleat(1.0))]
    art = _slab("paper", samples, [r0, 0.60, r1], 0.0, -0.008, pt, m["art"])
    _uv_art(art, ART_WAVES, -R, R, pz, pz + R)
    o.append(art)
    gap = math.radians(0.6)
    for i in range(FAN_N):                                    # borda acesa de cada painel (acende em sequencia)
        smp = []
        for k in range(sub + 1):
            u = k / sub
            th = ang(i, u)
            th = min(max(th, ang(i, 0.0) + gap), ang(i, 1.0) - gap)
            smp.append((th, pleat(u)))
        o.append(phase(_slab(f"band_{i}", smp, [rb, R], 0.003, -0.011, pt, m["neon"]), i / (FAN_N - 1)))
    for k in range(FAN_N + 1):                                # varetas (as 2 das pontas mais grossas)
        th = -FAN_SPAN + 2 * FAN_SPAN * k / FAN_N
        d = (math.sin(th), 0.0, math.cos(th))
        side = (math.cos(th), 0.0, -math.sin(th))
        guard = k in (0, FAN_N)
        L = (R + 0.03) if guard else (R + 0.022)
        w, t0, t1 = (0.040, -0.030, 0.030) if guard else (0.022, -0.022, 0.014)
        o.append(obox(f"rib_{k}", (d[0] * 0.02, yf, pz + d[2] * 0.02), d, side, L - 0.02, w, t0, t1, m["body"]))
    o.append(sweep("kaname", [(0, yf - 0.042, pz), (0, yf + 0.052, pz)], lambda i, a: 0.075, 16, m["chrome"]))
    o.append(phase(sweep("kaname_jewel", [(0, yf + 0.048, pz), (0, yf + 0.068, pz)], lambda i, a: 0.042, 12, m["neon"]), 0.0))
    o.append(K.mesh_from("stand", [(-0.16, 0.05, 0.055), (0.16, 0.05, 0.055), (0.16, 0.30, 0.055), (-0.16, 0.30, 0.055),
                                   (-0.07, 0.10, 0.125), (0.07, 0.10, 0.125), (0.07, 0.23, 0.125), (-0.07, 0.23, 0.125)],
                         [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7)], m["body"]))
    o.append(phase(box("base_neon", -0.95, 0.95, D - 0.003, D + 0.009, 0.044, 0.054, m["neon"]), 0.0))
    return o


# ----------------------------------------------------------------------------- 3. pagode

def _rect_ring(cx, cy, hx, hy, z, lift, ns):
    """Anel retangular (4 lados x ns pontos, comeca na quina da frente-direita, anti-horario visto de cima); `lift` sobe
    as quinas (telhado com as pontas para cima)."""
    corners = [(hx, hy), (-hx, hy), (-hx, -hy), (hx, -hy)]
    out = []
    for s in range(4):
        a, b = corners[s], corners[(s + 1) % 4]
        for j in range(ns):
            t = j / ns
            c = abs(2.0 * t - 1.0)
            out.append((cx + a[0] + (b[0] - a[0]) * t, cy + a[1] + (b[1] - a[1]) * t, z + lift * c ** 3))
    return out


def roof(name, cy, ex, ey, tx, ty, ix, iy, z0, z1, fascia, lift, mat, ns=6):
    """Telhadinho curvo (secao fechada): agua concava do beiral (ex, ey; z0) ao topo (tx, ty; z1), testeira, forro e a
    parede de dentro (escondida pelo andar). As quinas do beiral sobem `lift`."""
    rings = []
    for s in (0.0, 0.2, 0.45, 0.72, 1.0):
        hx, hy = ex + (tx - ex) * s, ey + (ty - ey) * s
        rings.append(_rect_ring(0.0, cy, hx, hy, z0 + (z1 - z0) * s ** 1.7, lift * (1.0 - s) ** 1.5, ns))
    rings.append(_rect_ring(0.0, cy, ix, iy, z0 - fascia, 0.0, ns))
    rings.append(_rect_ring(0.0, cy, ex, ey, z0 - fascia, lift, ns))
    return _rings_solid(name, rings, mat, closed_loop=True)


def eave_neon(name, cy, ex, ey, z0, fascia, lift, mat, ns=6):
    """Neon na testeira do beiral (anel fino por fora, acompanha as quinas que sobem)."""
    rings = [_rect_ring(0.0, cy, ex + 0.008, ey + 0.008, z0 - fascia - 0.002, lift, ns),
             _rect_ring(0.0, cy, ex + 0.008, ey + 0.008, z0 + 0.002, lift, ns),
             _rect_ring(0.0, cy, ex - 0.006, ey - 0.006, z0 + 0.002, lift, ns),
             _rect_ring(0.0, cy, ex - 0.006, ey - 0.006, z0 - fascia - 0.002, lift, ns)]
    return _rings_solid(name, rings, mat, closed_loop=True)


def _tier(m, name, cy, hx, hy, z0, z1, lamp, ph):
    """Andar (andon): paredes na cor da peca, janelas de luz nos 4 lados com 3 travessas e colunas nas quinas."""
    o = [box(name + "_wall", -hx, hx, cy - hy, cy + hy, z0, z1, m["body"])]
    h = z1 - z0
    faces = [K.Face((hx, cy + hy, z0), (-2 * hx, 0, 0), (0, 0, h)), K.Face((-hx, cy - hy, z0), (2 * hx, 0, 0), (0, 0, h)),
             K.Face((hx, cy - hy, z0), (0, 2 * hy, 0), (0, 0, h)), K.Face((-hx, cy + hy, z0), (0, -2 * hy, 0), (0, 0, h))]
    for k, f in enumerate(faces):
        o.append(phase(K.quad_panel(f"{name}_win_{k}", f, 0.10, 0.20, 0.90, 0.80, lamp, off=0.004, depth=0.006), ph))
        for j, s in enumerate((0.30, 0.50, 0.70)):
            o.append(K.bar_on(f"{name}_bar_{k}_{j}", f, s - 0.012, 0.18, s + 0.012, 0.82, m["trim"], off=0.006, depth=0.008))
    for sx in (-1, 1):
        for sy in (-1, 1):
            o.append(box(f"{name}_post_{sx}_{sy}", sx * hx - 0.018, sx * hx + 0.018, cy + sy * hy - 0.018, cy + sy * hy + 0.018,
                         z0, z1, m["trim"]))
    return o


def deck_pagoda(m):
    x = extra_materials()
    D, cy = 0.92, 0.46
    o = base_plinth(m, D)
    o.append(box("step", -0.72, 0.72, cy - 0.38, cy + 0.38, 0.056, 0.100, m["body"]))
    tiers = [  # (meia largura, meio fundo, z0, z1, luz) do andar; (beiral ex, ey, z0, testeira, topo tx, ty, z1, lift)
        ((0.53, 0.32, 0.098, 0.360, x["lamp_cyan"]), (0.82, 0.45, 0.360, 0.036, 0.43, 0.26, 0.470, 0.060)),
        ((0.42, 0.25, 0.445, 0.650, x["lamp_amber"]), (0.66, 0.37, 0.650, 0.032, 0.34, 0.20, 0.750, 0.050)),
        ((0.32, 0.19, 0.735, 0.900, x["lamp_pink"]), (0.52, 0.30, 0.900, 0.028, 0.04, 0.035, 1.000, 0.045)),
    ]
    for i, (t, r) in enumerate(tiers):
        ph = i / 2.0
        hx, hy, z0, z1, lamp = t
        o += _tier(m, f"tier{i}", cy, hx, hy, z0, z1, lamp, ph)
        ex, ey, rz0, fas, tx, ty, rz1, lift = r
        o.append(roof(f"roof{i}", cy, ex, ey, tx, ty, hx - 0.03, hy - 0.03, rz0, rz1, fas, lift, m["trim"]))
        o.append(phase(eave_neon(f"eave{i}", cy, ex, ey, rz0, fas, lift, m["neon"]), ph))
    prof = [(0, 0.985), (0.058, 0.985), (0.058, 1.005), (0.030, 1.012)]
    z = 1.012
    for k in range(5):                                        # aneis da ponteira (sorin)
        prof += [(0.040 - k * 0.003, z + 0.006), (0.040 - k * 0.003, z + 0.014), (0.022, z + 0.020)]
        z += 0.020
    prof += [(0.016, z + 0.004), (0, z + 0.004)]
    o.append(lathe("sorin", prof, 10, 0.0, cy, m["chrome"]))
    o.append(phase(lathe("hoju", [(0, z + 0.002), (0.028, z + 0.012), (0.034, z + 0.034), (0.022, z + 0.056), (0, z + 0.072)],
                         10, 0.0, cy, m["neon"]), 1.0))
    return o


PARTS = [
    {"id": "deck_torii", "name": "Torii dourado com lanternas", "build": deck_torii, "default_color": "dourado_ambar",
     "has_sign": True, "sign_cell": 5, "light_anim": "wave"},
    {"id": "deck_sensu", "name": "Leque gigante de ondas", "build": deck_sensu, "default_color": "preto_ciano",
     "has_sign": False, "sign_cell": -1, "light_anim": "sequence"},
    {"id": "deck_pagoda", "name": "Pagode de três andares", "build": deck_pagoda, "default_color": "vermelho_amarelo",
     "has_sign": False, "sign_cell": -1, "light_anim": "tiers"},
]
