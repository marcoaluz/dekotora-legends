"""Barras do encaixe Foguete dos chefes (T-421), no formato das da T-231 (rocket_t231.py): uma por lado (a esquerda é
espelhada no jogo), origem no encaixe "rocket_r" (borda de FORA da faixa do teto da carga, ponta de TRÁS), cresce para a
frente (+Y) e para dentro (-X). Grupos que o jogo monta pelo comprimento da carga (StripFit, fit "stretch"):
  HEAD_  tampa de trás (y 0..HEAD)   MID_  módulo do meio (repetido, perfil constante)   TAIL_  tampa da frente.

  rocket_ryu_daichi   tubo de laca preta com faixas de escamas de ouro e miolo de neon vermelho (lado de fora), anéis
                      de ouro; tampa de trás com disco de neon; na frente a CABEÇA DE DRAGÃO dourada (olhos lamp_tail).
  rocket_deco_renji   calha art déco em degraus (preto, frisos cromados), miolo de neon ciano no topo e na lateral,
                      braçadeiras cromadas; tampas escalonadas (arranha-céu deitado) com ponta de neon.
Desenho nosso (kit t399_kit: dragão, escamas uroko).
"""
from __future__ import annotations

import bmesh
from mathutils import Vector

from lib import mesh3d as M

from . import t399_kit as X

BAND = 0.17
HEAD = 0.10
MOD = 1.00
TAIL = 0.24
CX = -BAND / 2


def _tube(name, r, y0, y1, z, mat, seg=10, x=CX, r1=None):
    import math
    o = M.cylinder(name, r, y1 - y0, (x, (y0 + y1) / 2, z), mat, axis="Y", seg=seg, bevel=0.0,
                   **({"radius2": r1} if r1 is not None else {}))
    o.rotation_euler.y = math.radians(180.0 / seg)
    return o


def _tag(objs, group):
    for ob in objs:
        ob.name = group + "_" + ob.name
    return objs


def _rail(o, m, y0, y1, name):
    o.append(X.box(name, CX - 0.06, CX + 0.06, y0, y1, 0.0, 0.022, m["trim"]))


# ----------------------------------------------------------------------------- Daichi

def rocket_ryu_daichi(m):
    r, z = 0.060, 0.022 + 0.060
    head, mid, tail = [], [], []
    xo = CX + r                                   # lado de fora do tubo
    _rail(head, m, 0.0, HEAD, "rail_h")
    head += [_tube("tube_h", r, 0.03, HEAD, z, m["body"]), _tube("ring_h", r * 1.10, 0.02, 0.05, z, m["gold"]),
             _tube("tip", r * 0.80, 0.0, 0.03, z, m["neon"])]
    _rail(mid, m, HEAD, HEAD + MOD, "rail_m")
    mid.append(_tube("tube_m", r, HEAD, HEAD + MOD, z, m["body"]))
    mid.append(X.box("core", xo - 0.006, xo + 0.008, HEAD, HEAD + MOD, z - 0.014, z + 0.014, m["neon"]))   # miolo de neon
    for k, yc in enumerate((HEAD + 0.25, HEAD + 0.75)):                      # anéis de ouro
        mid.append(_tube(f"ring{k}", r * 1.09, yc - 0.03, yc + 0.03, z, m["gold"]))
    for k in range(8):                                                       # faixa de escamas de ouro em cima do neon
        yc = HEAD + 0.0625 + k * 0.125
        for row, dz in enumerate((0.030, -0.030)):
            sc = X.uroko(f"uroko{k}_{row}", 0.07, 0.032, 0.008, m["gold"])
            sc.location = (CX + 0.050, yc, z + dz)            # (nasce na superfície do tubo, sai para fora)
            mid.append(sc)
    y0 = HEAD + MOD
    _rail(tail, m, y0, y0 + 0.10, "rail_t")
    tail.append(_tube("neck", r, y0, y0 + 0.055, z, m["body"], r1=r * 0.72))
    tail.append(_tube("collar", r * 1.08, y0, y0 + 0.03, z, m["gold"]))
    tail += X.dragon_head("dragon", Vector((CX, y0 + 0.045, z + 0.010)), Vector((0, 1, 0)), 0.80, m, body="gold",
                          eye="lamp_tail", whiskers=False)
    return _tag(head, "HEAD") + _tag(mid, "MID") + _tag(tail, "TAIL")


# ----------------------------------------------------------------------------- Renji

# perfil em degraus (x, z) a partir da borda de fora (x = 0) para dentro: zigurate de 0,16 x 0,11
PROF = [(0.0, 0.0), (0.0, 0.05), (-0.02, 0.05), (-0.02, 0.085), (-0.045, 0.085), (-0.045, 0.11), (-0.115, 0.11),
        (-0.115, 0.085), (-0.14, 0.085), (-0.14, 0.05), (-0.16, 0.05), (-0.16, 0.0)]
PX = -0.08                                       # centro do perfil


def _extrude(name, prof, y0, y1, mat, k=1.0):
    """Perfil (x, z) (escala k em volta do centro da base) extrudado de y0 a y1, tampas trianguladas."""
    bm = bmesh.new()
    pts = [(PX + (x - PX) * k, z * k) for x, z in prof]
    a = [bm.verts.new((x, y0, z)) for x, z in pts]
    b = [bm.verts.new((x, y1, z)) for x, z in pts]
    n = len(pts)
    for i in range(n):
        bm.faces.new([a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]])
    caps = [bm.faces.new(list(reversed(a))), bm.faces.new(b)]
    bmesh.ops.triangulate(bm, faces=caps)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def _caps(name, y0, y1, mat, k=1.0, t=0.006):
    """Frisos cromados em cima de cada degrau (escala k)."""
    o = []
    steps = [(-0.02, 0.0, 0.05), (-0.045, -0.02, 0.085), (-0.115, -0.045, 0.11), (-0.14, -0.115, 0.085), (-0.16, -0.14, 0.05)]
    for i, (xa, xb, z) in enumerate(steps):
        xa, xb = PX + (xa - PX) * k, PX + (xb - PX) * k
        o.append(X.box(f"{name}{i}", xa, xb, y0, y1, z * k, z * k + t, mat))
    return o


def rocket_deco_renji(m):
    head, mid, tail = [], [], []
    head.append(_extrude("body_h", PROF, 0.03, HEAD, m["body"]))
    head.append(_extrude("plate_h", PROF, 0.012, 0.03, m["chrome"], k=1.04))
    head.append(X.box("tip", PX - 0.030, PX + 0.030, 0.0, 0.012, 0.050, 0.095, m["neon"]))
    mid.append(_extrude("body_m", PROF, HEAD, HEAD + MOD, m["body"]))
    mid += _caps("cap_m", HEAD, HEAD + MOD, m["chrome"])
    mid.append(X.box("core", PX - 0.012, PX + 0.012, HEAD, HEAD + MOD, 0.110, 0.122, m["neon"]))       # miolo no topo
    mid.append(X.box("side", -0.002, 0.006, HEAD, HEAD + MOD, 0.016, 0.036, m["neon"]))             # lateral de fora
    for k, yc in enumerate((HEAD + 0.25, HEAD + 0.75)):                                             # braçadeiras
        mid.append(_extrude(f"clamp{k}", PROF, yc - 0.012, yc + 0.012, m["chrome"], k=1.06))
    y0 = HEAD + MOD
    yy = y0
    for i, (k, ln) in enumerate(((0.86, 0.07), (0.66, 0.07), (0.46, 0.06))):     # arranha-céu deitado
        tail.append(_extrude(f"step{i}", PROF, yy, yy + ln, m["body"], k=k))
        tail += _caps(f"cap_t{i}_", yy, yy + ln, m["chrome"], k=k)
        yy += ln
    tail.append(_extrude("tip_t", PROF, yy, yy + 0.03, m["neon"], k=0.30))
    return _tag(head, "HEAD") + _tag(mid, "MID") + _tag(tail, "TAIL")
