"""Kit da T-399 (pecas exclusivas dos dois ultimos chefes): formas comuns aos dois estilos.

Daichi Shirogane (yakuza, "Ryujin"): DRAGAO dourado (corpo varrido com espinhos, cabeca com chifres e bigodes),
brasao de familia (kamon de 3 virgulas, mitsudomoe) e escamas (uroko). Laca preta + ouro + vermelho.
Renji Kuroda (homem de terno, "Art deco noir"): leque de raios (sunburst), caneluras cromadas (o risco de giz do terno),
degraus de arranha-ceu (ziggurat), lampadas de letreiro (marquee). Preto + cromo + luz branca fria.

Convencao igual as outras pecas da oficina: +Y frente, +X direita, +Z cima, metros. Materiais por papel (t211_kit) +
fixos: paint_gold (ouro), paint_red (vermelho laca), lamp_ice (lampada branca fria), lamp_tail (lanterna).
FASE da animacao propria (catalogo "light_anim") na UV.x de cada elemento aceso (roof_t382.phase).
Desenho nosso (nada copiado).
"""
from __future__ import annotations

import math

import bmesh
from mathutils import Vector

from lib import mesh3d as M

from . import roof_t382 as R
from . import t211_kit as K
from . import t233_kit as Q

phase = R.phase
box = R.box
lathe = R.lathe
obox = R.obox


def sweep(name, pts, radius, seg, mat):
    """Tubo ao longo de `pts` (tampas em ponta), como roof_t382.sweep, mas com o anel TRANSPORTADO de um ponto ao outro
    (sem o salto do referencial quando a curva fica de pe: o salto torcia o tubo e virava triangulos nos bigodes/chifres).
    `radius(i, ang)` = raio no ponto i e no angulo da secao."""
    pts = [Vector(p) for p in pts]
    n = len(pts)
    tans = [(pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized() for i in range(n)]
    t0 = tans[0]
    ref = Vector((0, 0, 1)) if abs(t0.z) < 0.9 else Vector((1, 0, 0))
    nn = (ref - t0 * ref.dot(t0)).normalized()
    rings = []
    for i, p in enumerate(pts):
        t = tans[i]
        nn = (nn - t * nn.dot(t))
        if nn.length < 1e-6:
            alt = Vector((1, 0, 0)) if abs(t.x) < 0.9 else Vector((0, 1, 0))
            nn = alt - t * alt.dot(t)
        nn.normalize()
        bb = t.cross(nn)
        ring = []
        for k in range(seg):
            a = 2 * math.pi * k / seg
            ring.append(tuple(p + (nn * math.cos(a) + bb * math.sin(a)) * radius(i, a)))
        rings.append(ring)
    return R._rings_solid(name, [[tuple(pts[0])]] + rings + [[tuple(pts[-1])]], mat)


def materials(atlas=None) -> dict:
    """Papeis da T-211 + lanterna/placa (T-231) + seta/ouro/ambar (T-233) + vermelho laca e lampada fria."""
    m = Q.materials(atlas)
    m["red"] = K._mat("paint_red", "#c8202f", 0.35, 0.32)
    m["ice"] = K._mat("lamp_ice", "#dff4ff", 0.0, 0.4, 2.5)
    return m


def _up_frame(t: Vector, up=Vector((0, 0, 1))):
    """Normal (o mais perto de `up`) e binormal de uma direcao `t`."""
    ref = up if abs(t.dot(up)) < 0.95 else Vector((1, 0, 0))
    n = (ref - t * ref.dot(t)).normalized()
    return n, t.cross(n).normalized()


def spikes(name, pts, every, h, w, mat, start=2, stop=2, up=Vector((0, 0, 1)), phases=False, radius=None):
    """Espinhos (barbatana) ao longo da linha `pts`: tetraedro baixo apontando para o lado de cima da curva.
    `radius(i)` = raio do corpo no ponto (o espinho nasce na superficie). `phases` = cada espinho com a sua fase
    (0..1 do rabo para a cabeca) num objeto proprio. Devolve lista de objetos."""
    pts = [Vector(p) for p in pts]
    n = len(pts)
    out = []
    bm = bmesh.new()
    idx = list(range(start, n - stop, every))
    for k, i in enumerate(idx):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        nn, bb = _up_frame(t, up)
        r = radius(i) if radius else 0.0
        base = pts[i] + nn * (r * 0.85)
        a = base - t * w * 0.5 - bb * w * 0.22
        b = base - t * w * 0.5 + bb * w * 0.22
        c = base + t * w * 0.5
        tip = base + nn * h - t * w * 0.45
        if phases:
            bm2 = bmesh.new()
            vs = [bm2.verts.new(v) for v in (a, b, c, tip)]
            for f in ((0, 2, 1), (0, 1, 3), (1, 2, 3), (2, 0, 3)):
                bm2.faces.new([vs[j] for j in f])
            bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces[:])
            o = M._link(f"{name}_{k}", bm2, mat)
            out.append(phase(o, k / max(len(idx) - 1, 1)))
        else:
            vs = [bm.verts.new(v) for v in (a, b, c, tip)]
            for f in ((0, 2, 1), (0, 1, 3), (1, 2, 3), (2, 0, 3)):
                bm.faces.new([vs[j] for j in f])
    if not phases:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        out.append(M._link(name, bm, mat))
    else:
        bm.free()
    return out


def dragon_head(name, base: Vector, fwd: Vector, s, m, up=Vector((0, 0, 1)), body="gold", eye="neon", eye_ph=None,
                horns=True, whiskers=True, jaw=True, seg=6):
    """Cabeca de dragao apontando para `fwd`, nascendo em `base` (fim do pescoco). `s` = escala (1 = cabeca de ~0,22 m).
    Cranio + focinho (varrido), mandibula aberta, 2 chifres para tras, 2 bigodes, olhos acesos, crina de espinhos."""
    f = Vector(fwd).normalized()
    nn, bb = _up_frame(f, up)
    P = lambda a, b, c: base + f * (a * s) + nn * (b * s) + bb * (c * s)  # noqa: E731
    o = []
    skull = [P(0.0, 0.0, 0), P(0.06, 0.012, 0), P(0.13, 0.010, 0), P(0.20, -0.004, 0), P(0.235, -0.010, 0)]
    rad = [0.050, 0.056, 0.046, 0.032, 0.018]
    o.append(sweep(name + "_skull", skull, lambda i, a: rad[i] * s * (1.0 + 0.18 * math.cos(2 * a)), seg, m[body]))
    if jaw:
        jw = [P(0.03, -0.035, 0), P(0.11, -0.060, 0), P(0.19, -0.078, 0)]
        o.append(sweep(name + "_jaw", jw, lambda i, a: (0.026, 0.020, 0.010)[i] * s, seg, m[body]))
        o.append(sweep(name + "_tongue", [P(0.08, -0.045, 0), P(0.16, -0.052, 0), P(0.23, -0.070, 0)],
                       lambda i, a: (0.010, 0.007, 0.003)[i] * s, 4, m["red"]))
    if horns:
        for sd in (-1, 1):
            hp = [P(0.07, 0.040, 0.026 * sd), P(0.02, 0.075, 0.040 * sd), P(-0.05, 0.100, 0.050 * sd), P(-0.12, 0.110, 0.046 * sd)]
            o.append(sweep(f"{name}_horn{sd}", hp, lambda i, a: (0.012, 0.010, 0.007, 0.003)[i] * s, 5, m[body]))
    if whiskers:
        for sd in (-1, 1):
            wp = [P(0.20, -0.004, 0.022 * sd), P(0.17, 0.010, 0.07 * sd), P(0.10, 0.000, 0.12 * sd), P(0.02, -0.04, 0.15 * sd),
                  P(-0.06, -0.08, 0.16 * sd)]
            o.append(sweep(f"{name}_whisk{sd}", wp, lambda i, a: (0.0055, 0.005, 0.0045, 0.0035, 0.002)[i] * s, 4, m[body]))
    for sd in (-1, 1):
        e = P(0.10, 0.034, 0.034 * sd)
        eo = sweep(f"{name}_eye{sd}", [e - bb * (0.006 * s * sd), e + bb * (0.012 * s * sd)], lambda i, a: 0.0105 * s, 6, m[eye])
        o.append(phase(eo, eye_ph) if eye_ph is not None else eo)
    mane = [P(-0.02 - 0.03 * k, 0.03, 0.0) for k in range(5)]
    o += spikes(name + "_mane", mane, 1, 0.05 * s, 0.035 * s, m["red"], start=0, stop=0, up=nn)
    return o


def dragon(name, pts, m, r_max=0.035, seg=6, body="gold", spine=None, spine_every=2, spine_h=None, spine_phases=False,
           head=True, head_s=1.0, eye="neon", up=Vector((0, 0, 1)), r_min_tail=0.25, eye_ph=None):
    """Dragao: corpo varrido por `pts` (do rabo para a cabeca), mais grosso no meio, fino no rabo; espinhos do lado de
    cima da curva (`spine` = papel do material, None = sem); cabeca no fim (apontando pela tangente)."""
    pts = [Vector(p) for p in pts]
    n = len(pts)

    def r_of(i):
        s = i / (n - 1)
        taper = min(1.0, r_min_tail + (1.0 - r_min_tail) * (s / 0.35)) if s < 0.35 else 1.0 - 0.18 * max(0.0, (s - 0.8) / 0.2)
        return r_max * taper

    o = [sweep(name + "_body", pts, lambda i, a: r_of(i) * (1.0 + 0.10 * math.cos(2 * a)), seg, m[body])]
    if spine:
        o += spikes(name + "_spine", pts, spine_every, spine_h or r_max * 1.25, r_max * 1.3, m[spine], start=2, stop=3,
                    up=up, phases=spine_phases, radius=r_of)
    if head:
        f = (pts[-1] - pts[-2]).normalized()
        o += dragon_head(name + "_head", pts[-1] - f * 0.01, f, head_s, m, up=up, body=body, eye=eye, eye_ph=eye_ph)
    return o


def tomoe_poly(r, rot=0.0):
    """Uma virgula do mitsudomoe no plano (a, b), raio do brasao `r`, sentido anti-horario: metade de baixo da cabeca
    redonda (centro a 0,45 r) e o rabo que corre em volta do centro afinando ate a borda."""
    hc, hr = 0.45 * r, 0.32 * r
    pts = []
    for k in range(9):                                  # cabeca: 180 -> 360 graus em volta do centro dela
        a = math.pi + math.pi * k / 8
        pts.append((hc + hr * math.cos(a), hr * math.sin(a)))
    tip = math.radians(150)
    for k in range(1, 8):                               # borda de fora do rabo
        f = tip * k / 7
        rr = (hc + hr) + 0.16 * r * (k / 7)
        pts.append((rr * math.cos(f), rr * math.sin(f)))
    for k in range(6, 0, -1):                           # borda de dentro, voltando
        f = tip * k / 7
        rr = (hc - hr) + ((hc + hr + 0.16 * r) - (hc - hr)) * (k / 7) ** 0.6
        rr = min(rr, (hc + hr) + 0.16 * r * (k / 7) - 0.02 * r)
        pts.append((rr * math.cos(f), rr * math.sin(f)))
    c, s_ = math.cos(rot), math.sin(rot)
    return [(x * c - y * s_, x * s_ + y * c) for x, y in pts]


def kamon(name, center, normal_axis, r, m, depth=0.016, ring="gold", fill="trim", comma="gold"):
    """Brasao de familia: disco (fundo) + aro + 3 virgulas (mitsudomoe), de frente para o eixo `normal_axis`
    ("+Y", "-Y", "+X", "-X"). Devolve objetos."""
    cx, cy, cz = center
    axis = normal_axis[-1]
    sgn = -1.0 if normal_axis.startswith("-") else 1.0
    o = []
    if axis == "Y":
        o.append(M.cylinder(name + "_disc", r, depth, (cx, cy + sgn * depth / 2, cz), m[fill], axis="Y", seg=16))
        o.append(M.torus(name + "_ring", r - 0.006, 0.008, (cx, cy + sgn * depth, cz), m[ring], axis="Y", seg=16, tube_seg=4))
    else:
        o.append(M.cylinder(name + "_disc", r, depth, (cx + sgn * depth / 2, cy, cz), m[fill], axis="X", seg=16))
        o.append(M.torus(name + "_ring", r - 0.006, 0.008, (cx + sgn * depth, cy, cz), m[ring], axis="X", seg=16, tube_seg=4))
    for k in range(3):
        poly = tomoe_poly(r * 0.80, rot=2 * math.pi * k / 3 + math.pi / 2)
        if axis == "Y":
            ob = M.plane_extrude(f"{name}_tomoe{k}", poly, 0.008, (cx, cy + sgn * (depth + 0.006), cz), m[comma], plane="XZ", bevel=0.0)
        else:
            ob = M.plane_extrude(f"{name}_tomoe{k}", poly, 0.008, (cx + sgn * (depth + 0.006), cy, cz), m[comma], plane="YZ", bevel=0.0)
        o.append(ob)
    return o


def uroko(name, w, h, d, mat):
    """Escama (triangulo apontando para baixo, borda chanfrada) no plano (y, z), saindo para +X ate `d`."""
    p = [(w / 2, h / 2), (-w / 2, h / 2), (0.0, -h / 2)]
    q = [(w * 0.30, h * 0.30), (-w * 0.30, h * 0.30), (0.0, -h * 0.22)]
    bm = bmesh.new()
    a = [bm.verts.new((0.0, y, z)) for y, z in p]
    b = [bm.verts.new((d, y, z)) for y, z in q]
    for k in range(3):
        bm.faces.new([a[k], a[(k + 1) % 3], b[(k + 1) % 3], b[k]])
    bm.faces.new(b)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


# ----------------------------------------------------------------------------- art deco (Renji)

def sunburst(name, face: K.Face, cs, ct, r0, r1, n, mat, a0=0.0, a1=math.pi, w=0.012, off=0.006, depth=0.010):
    """Raios em leque na face (centro em s, t da face; raios r0..r1 em metros, de a0 a a1 radianos a partir do eixo u)."""
    u, v = face.u.normalized(), face.v.normalized()
    c = face.at(cs, ct, off)
    o = []
    for k in range(n):
        a = a0 + (a1 - a0) * (k + 0.5) / n if n > 1 else (a0 + a1) / 2
        d = u * math.cos(a) + v * math.sin(a)
        side = u * -math.sin(a) + v * math.cos(a)
        o.append(obox(f"{name}_{k}", c + d * r0, d, side, r1 - r0, w, 0.0, depth, mat))
    return o


def flutes(name, face: K.Face, s0, s1, t0, t1, n, mat, w=0.012, off=0.004, depth=0.010):
    """Caneluras: `n` barrinhas verticais (frisos de giz do terno) entre s0..s1, de t0 a t1 na face."""
    W = face.u.length
    o = []
    for k in range(n):
        s = s0 + (s1 - s0) * (k + 0.5) / n
        o.append(K.bar_on(f"{name}_{k}", face, s - w / W / 2, t0, s + w / W / 2, t1, mat, off=off, depth=depth))
    return o


def bulbs(name, face: K.Face, pts, r, mat, depth=0.018, seg=6, ph=None):
    """Lampadas de letreiro (marquee): cilindros curtos saindo da face nos pontos (s, t). `ph` = fase por lampada."""
    bm = bmesh.new()
    out = []
    for k, (s_, t_) in enumerate(pts):
        c = face.at(s_, t_, 0.002)
        tip = c + face.n * depth
        o = sweep(f"{name}_{k}", [c, tip], lambda i, a: r, seg, mat)
        if ph is not None:
            phase(o, ph(k))
        out.append(o)
    bm.free()
    return out


def ziggurat(name, cx, cy, z0, steps, mat, cap=None, cap_h=0.008):
    """Degraus de arranha-ceu: `steps` = [(meia largura x, meio fundo y, altura)], de baixo para cima. `cap` = friso em
    cima de cada degrau (outro material, 2 mm mais largo)."""
    o = []
    z = z0
    for k, (hx, hy, h) in enumerate(steps):
        o.append(box(f"{name}_{k}", cx - hx, cx + hx, cy - hy, cy + hy, z, z + h, mat))
        if cap is not None:
            o.append(box(f"{name}_cap{k}", cx - hx - 0.004, cx + hx + 0.004, cy - hy - 0.004, cy + hy + 0.004, z + h - 0.001,
                         z + h + cap_h, cap))
        z += h + (cap_h if cap is not None else 0.0)
    return o, z


def half_ring(name, cx, y0, y1, cz, rx0, rz0, rx1, rz1, mat, n=14):
    """Arco (meia elipse) de pe no plano XZ: raio de dentro (rx0, rz0), de fora (rx1, rz1), espessura de y0 a y1."""
    rings = []
    for k in range(n + 1):
        a = math.pi * k / n
        ci, si = math.cos(a), math.sin(a)
        rings.append([(cx + rx0 * ci, y0, cz + rz0 * si), (cx + rx1 * ci, y0, cz + rz1 * si),
                      (cx + rx1 * ci, y1, cz + rz1 * si), (cx + rx0 * ci, y1, cz + rz0 * si)])
    bm = bmesh.new()
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    for a, b in zip(vr[:-1], vr[1:]):
        for k in range(4):
            bm.faces.new([a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]])
    bm.faces.new(vr[0])
    bm.faces.new(vr[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def half_disc(name, cx, y0, y1, cz, rx, rz, mat, n=14):
    """Meia elipse cheia de pe (placa de fundo do arco), de y0 a y1."""
    prof = [(rx * math.cos(math.pi * k / n), rz * math.sin(math.pi * k / n)) for k in range(n + 1)]
    bm = bmesh.new()
    a = [bm.verts.new((cx + x, y0, cz + z)) for x, z in prof]
    b = [bm.verts.new((cx + x, y1, cz + z)) for x, z in prof]
    for k in range(n):
        bm.faces.new([a[k], a[k + 1], b[k + 1], b[k]])
    bm.faces.new([a[-1], a[0], b[0], b[-1]])
    bm.faces.new(a)
    bm.faces.new(b[::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(name, bm, mat)


def fan_windows(name, cx, y, cz, rx0, rz0, rx1, rz1, n, mat, ph=None, gap=0.10, depth=0.006):
    """Janelas acesas em leque (setores entre os raios) numa meia elipse, de frente para +Y (ou -Y se depth < 0)."""
    o = []
    for k in range(n):
        a0 = math.pi * (k + gap) / n
        a1 = math.pi * (k + 1 - gap) / n
        p = [(cx + rx0 * math.cos(a0), cz + rz0 * math.sin(a0)), (cx + rx1 * math.cos(a0), cz + rz1 * math.sin(a0)),
             (cx + rx1 * math.cos(a1), cz + rz1 * math.sin(a1)), (cx + rx0 * math.cos(a1), cz + rz0 * math.sin(a1))]
        bm = bmesh.new()
        f = [bm.verts.new((x, y, z)) for x, z in p]
        b = [bm.verts.new((x, y - depth, z)) for x, z in p]
        bm.faces.new(f)
        bm.faces.new(b[::-1])
        for j in range(4):
            bm.faces.new([f[j], b[j], b[(j + 1) % 4], f[(j + 1) % 4]])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        ob = M._link(f"{name}_{k}", bm, mat)
        if ph is not None:
            phase(ob, ph(k))
        o.append(ob)
    return o
