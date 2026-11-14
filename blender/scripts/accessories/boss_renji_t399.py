"""Pecas exclusivas do chefe Renji Kuroda (rival `boss_suit`, homem de terno), T-399 lote 1: tema "Art deco noir"
(arranha-ceu dos anos 1930, a era dos chefes de terno risca de giz).

Do retrato (docs/Personagens/Renji Kuroda - Homem com terno): terno preto risca de giz de tres pecas, camisa branca,
relogio de aco, alfinete de lapela e lenco de bolso prateados. Aqui: laca preta (papel deco_body), CROMO fixo nas
caneluras (o risco de giz), LAMPADAS DE LETREIRO brancas frias (lamp_ice, fixas) e neon fino (papel deco_neon; cor de
fabrica preto_ciano). Nada de dourado nem de dragao (sao do Daichi); nenhum tema que o jogo ja tenha (o catalogo tem
japones tradicional, neon/LED, anime e cromo liso; nao tem art deco, leque de raios nem arranha-ceu).

  hub_deco_renji      calota: leque de raios cromados em volta de um miolo em degraus, anel de neon
  grille_deco_renji   grade japonesa: caneluras cromadas, torre em degraus com raios no meio (CEN_), linhas de neon
  fb_deco_renji       para-choque da frente (3 faixas, caixa alta): fileira de lampadas de letreiro, frisos de
                      velocidade, leques de raios ao lado da placa
  rb_deco_renji       para-choque traseiro: lanternas em "torres" com coroa em degraus, caneluras, leque sobre a placa,
                      fileira de lampadas embaixo
  visor_deco_renji    viseira: letreiro de lampadas entre frisos cromados, V em degraus no meio
  skirt_deco_renji    saia (montada pelo jogo): leques de raios, fileira de lampadas, neon e friso fino
  stack_deco_renji    escapamento: coluna preta canelada com 3 recuos de arranha-ceu, lampadas e agulha cromada
  deck_crown_renji    PECA EPICA (deque frontal, familia rara como os tetos da T-382): COROA DE ARRANHA-CEU, podio
                      canelado e 3 andares com arcos de raios e janelas que acendem de baixo para cima ate a agulha
                      (light_anim "sequence")
Desenho nosso (nada copiado).
"""
from __future__ import annotations

import math

from mathutils import Vector

from lib import mesh3d as M

from . import front_t233 as F
from . import grille_horn_t234 as G
from . import rear_t231 as RB
from . import roof_t382 as R
from . import skirt_t265 as S
from . import t211_kit as K
from . import t231_kit as T
from . import t233_kit as Q
from . import t399_kit as X
from . import visor_t211 as V

CAP_R = 0.34
STACK_H = 2.85


# ----------------------------------------------------------------------------- calota

def hub_deco_renji(m):
    o = [M.cylinder("disc", CAP_R - 0.012, 0.024, (0.012, 0, 0), m["body"], axis="X", seg=16)]
    o.append(M.torus("rim", CAP_R - 0.014, 0.018, (0.026, 0, 0), m["chrome"], axis="X", seg=16, tube_seg=4))
    o.append(M.torus("neon", 0.270, 0.008, (0.030, 0, 0), m["neon"], axis="X", seg=16, tube_seg=4))
    for k in range(12):                                  # leque de raios (longo/curto alternado)
        a = 2 * math.pi * k / 12
        ln = 0.15 if k % 2 == 0 else 0.10
        r0 = 0.105
        c = r0 + ln / 2
        o.append(M.box(f"ray_{k}", (0.016, 0.022, ln), (0.034, math.sin(a) * c, math.cos(a) * c), m["chrome"], bevel=0.0, seg=1,
                       rot=(math.degrees(-a), 0, 0)))
    for k, (r, x0, x1, mat) in enumerate(((0.100, 0.024, 0.044, "body"), (0.076, 0.044, 0.062, "chrome"),
                                          (0.052, 0.062, 0.080, "body"), (0.026, 0.080, 0.094, "chrome"))):
        o.append(M.cylinder(f"step_{k}", r, x1 - x0, ((x0 + x1) / 2, 0, 0), m[mat], axis="X", seg=8))
    for ob in o:                                         # (miolo da roda de fabrica atras do disco, sem entrar)
        ob.location.x += 0.012
    return o


# ----------------------------------------------------------------------------- grade (familia japonesa)

def _tower_emblem(m, y=0.060):
    """Torre em degraus cromada com miolo preto, janelas acesas e raios saindo de tras (grupo CEN_: nao deforma)."""
    def stepped(w, h, inset):
        hw = w / 2 - inset
        z0, z1 = -h / 2 + inset, h / 2 - inset
        steps = [(hw, z0), (hw, 0.06), (hw * 0.72, 0.06), (hw * 0.72, 0.15), (hw * 0.45, 0.15), (hw * 0.45, 0.23),
                 (hw * 0.20, 0.23), (hw * 0.20, z1)]
        right = steps
        left = [(-x, z) for x, z in reversed(steps)]
        return right + left
    o = [M.plane_extrude("tower", stepped(0.36, 0.58, 0.0), 0.030, (0, y, 0), m["chrome"], plane="XZ", bevel=0.003)]
    o.append(M.plane_extrude("tower_in", stepped(0.36, 0.58, 0.022), 0.010, (0, y + 0.019, 0), m["trim"], plane="XZ", bevel=0.0))
    for k, x in enumerate((-0.07, 0.0, 0.07)):
        o.append(M.box(f"win_{k}", (0.022, 0.008, 0.20), (x, y + 0.027, -0.12), m["neon"], bevel=0.0, seg=1))
    face = K.Face((0.40, y - 0.02, 0.0), (-0.80, 0, 0), (0, 0, 0.40))
    o += X.sunburst("sun", face, 0.5, 0.25, 0.21, 0.29, 9, m["chrome"], a0=math.radians(18), a1=math.radians(162),
                    w=0.014, off=0.0, depth=0.012)
    return Q.tag(o, "CEN")


def grille_deco_renji(m):
    o = [G._back(m)] + G._frame(m, m["chrome"], bar=0.05, depth=0.055)
    x0, x1 = -G.GW / 2 + 0.07, G.GW / 2 - 0.07
    n = 23
    for k in range(n):                                   # caneluras (risco de giz); abre espaco para a torre
        x = x0 + (x1 - x0) * k / (n - 1)
        if abs(x) < 0.21:
            continue
        o.append(Q.tubes(f"flute_{k}", [((x, 0.034, -G.GH / 2 + 0.07), (x, 0.034, G.GH / 2 - 0.07))], 0.010, m["chrome"], seg=6))
    for k, z in enumerate((-0.30, -0.27)):               # linhas de velocidade em neon embaixo
        o.append(M.box(f"speed_{k}", (G.GW - 0.12, 0.010, 0.012), (0, 0.020, z), m["neon"], bevel=0.0, seg=1))
    o += _tower_emblem(m)
    return o


# ----------------------------------------------------------------------------- para-choque da frente (caixa alta)

def fb_deco_renji(m):
    f = F._box(m, t=0.14, mm=0.28, b=0.12, D=0.38, ch=0.16)
    f.signals(s0=0.10, s1=0.90, t0=0.2, t1=0.8)
    _, mt, _ = f.band("top")
    f.top += X.bulbs("bulb", mt, T.grid_pts(0.05, 0.95, 0.5, 0.5, 17, 1), 0.017, m["ice"])
    f.top.append(K.bar_on("pin_top", mt, 0.02, 0.10, 0.98, 0.16, m["chrome"], depth=0.006))
    f.mid += F._stripes(f, m["chrome"], ts=((0.18, 0.22), (0.48, 0.52), (0.78, 0.82)), s0=0.0, s1=1.0, depth=0.006)
    _, mm, _ = f.band("mid")
    for k, (a, b) in enumerate(((0.02, 0.24), (0.76, 0.98))):
        for j, (t0, t1) in enumerate(((0.18, 0.22), (0.48, 0.52), (0.78, 0.82))):
            f.mid.append(K.bar_on(f"speed_{k}_{j}", mm, a, t0, b, t1, m["chrome"], depth=0.006))
    f.plate(h=0.22, s0=0.40, s1=0.60)
    _, cm, _ = f.center_face(0.22)
    for k, cs in enumerate((0.31, 0.69)):
        f.cen += X.sunburst(f"sun{k}", cm, cs, 0.08, 0.025, 0.16, 7, m["chrome"], w=0.012, off=0.006, depth=0.010)
        f.cen.append(K.quad_panel(f"sun_base{k}", cm, cs - 0.03, 0.02, cs + 0.03, 0.14, m["neon"], off=0.008, depth=0.008))
    rb, mb, lb = f.band("bot")
    f.bot.append(K.bar_on("neon_low", mb, 0.03, 0.40, 0.97, 0.58, m["neon"], depth=0.008))
    return f.objects()


# ----------------------------------------------------------------------------- para-choque traseiro

def rb_deco_renji(m):
    H = 0.60
    o, face = RB._body(m, H)
    RB._lip(o, m, H)
    o += T.plate_box("plate", face, 0.40, 0.14, 0.60, 0.66, m)
    for nm, (s0, s1) in (("r", (0.08, 0.33)), ("l", (0.67, 0.92))):
        o += T.square_lamps(f"tower_{nm}", face, s0, 0.16, s1, 0.66, 4, 3, m, fill=0.80)
        w = s1 - s0
        for k, (a, b) in enumerate(((0.0, 1.0), (0.14, 0.86), (0.30, 0.70))):     # coroa em degraus da torre de luz
            o.append(K.bar_on(f"crown_{nm}{k}", face, s0 + a * w, 0.69 + 0.045 * k, s0 + b * w, 0.73 + 0.045 * k, m["chrome"],
                              depth=0.010))
    o += X.flutes("flute_m", face, 0.345, 0.385, 0.16, 0.86, 2, m["chrome"], w=0.010, depth=0.010)
    o += X.flutes("flute_n", face, 0.615, 0.655, 0.16, 0.86, 2, m["chrome"], w=0.010, depth=0.010)
    o += X.flutes("flute_er", face, 0.012, 0.060, 0.16, 0.86, 2, m["chrome"], w=0.010, depth=0.010)
    o += X.flutes("flute_el", face, 0.940, 0.988, 0.16, 0.86, 2, m["chrome"], w=0.010, depth=0.010)
    o += X.sunburst("sun", face, 0.5, 0.71, 0.025, 0.15, 9, m["chrome"], w=0.010, off=0.006, depth=0.010)
    o.append(K.quad_panel("sun_core", face, 0.485, 0.70, 0.515, 0.76, m["neon"], off=0.008, depth=0.008))
    o += X.bulbs("bulb", face, T.grid_pts(0.04, 0.96, 0.075, 0.075, 23, 1), 0.014, m["ice"])
    return o


# ----------------------------------------------------------------------------- viseira

def visor_deco_renji(m):
    o = [V.flap("flap", m["body"])]
    o.append(V.front_strip("pin_top", -V.W / 2 + 0.02, V.W / 2 - 0.02, V.FZ1 - 0.010, V.FZ1 + 0.002, m["chrome"], off=0.006, depth=0.010))
    o.append(V.front_strip("pin_bot", -V.W / 2 + 0.02, V.W / 2 - 0.02, V.FZ0 - 0.002, V.FZ0 + 0.010, m["chrome"], off=0.006, depth=0.010))
    o.append(V.front_strip("neon", -V.W / 2 + 0.03, V.W / 2 - 0.03, V.FZ0 + 0.012, V.FZ0 + 0.022, m["neon"], off=0.005, depth=0.008))
    face = K.Face((V.W / 2 - 0.03, V.D + 0.004, V.FZ0), (-(V.W - 0.06), 0, 0), (0, 0, V.FZ1 - V.FZ0))
    pts = [(s, 0.58) for s in [0.03 + 0.94 * k / 26 for k in range(27)] if abs(s - 0.5) > 0.085]
    o += X.bulbs("bulb", face, pts, 0.014, m["ice"], depth=0.016)
    for k, (a, b) in enumerate(((0.43, 0.57), (0.45, 0.55), (0.47, 0.53))):          # V em degraus no meio
        o.append(K.bar_on(f"chev_{k}", face, a, 0.70 - 0.24 * k, b, 0.86 - 0.24 * k, m["chrome"], depth=0.012))
    return o


# ----------------------------------------------------------------------------- escapamento (arranha-ceu)

def stack_deco_renji(m):
    o = [M.box("base", (0.24, 0.14, 0.05), (0.0, 0, 0.025), m["body"], bevel=0.01, seg=1)]
    z0, z1, r = 0.05, 2.26, 0.052
    o.append(M.cylinder("column", r, z1 - z0, (0, 0, (z0 + z1) / 2), m["body"], axis="Z", seg=8))
    for k in range(8):                                   # caneluras cromadas
        a = 2 * math.pi * (k + 0.5) / 8
        o.append(M.box(f"flute_{k}", (0.010, 0.012, 1.80), (math.cos(a) * (r * 0.93 + 0.005), math.sin(a) * (r * 0.93 + 0.005), 1.22),
                       m["chrome"], bevel=0.0, seg=1, rot=(0, 0, math.degrees(a))))
    for z in (0.28, 2.16):
        o.append(M.cylinder(f"band_{z}", 0.090, 0.03, (0, 0, z), m["chrome"], axis="Z", seg=8))   # (encostam como as da loja)
    z = z1
    for k, (rr, h) in enumerate(((0.078, 0.14), (0.066, 0.12), (0.054, 0.10))):     # 3 recuos (setbacks)
        o.append(M.cylinder(f"tier_{k}", rr, h, (0, 0, z + h / 2), m["body"], axis="Z", seg=8))
        o.append(M.cylinder(f"cap_{k}", rr + 0.006, 0.012, (0, 0, z + h + 0.006), m["chrome"], axis="Z", seg=8))
        for j in range(3):
            a = math.radians(-60 + 60 * j)
            c = Vector((math.cos(a) * rr, math.sin(a) * rr, z + h * 0.55))
            o.append(X.sweep(f"bulb_{k}_{j}", [c, c + Vector((math.cos(a), math.sin(a), 0)) * 0.014], lambda i, a2: 0.010, 6, m["ice"]))
        z += h + 0.012
    o.append(M.torus("neon", 0.040, 0.008, (0, 0, z + 0.012), m["neon"], axis="Z", seg=12, tube_seg=4))
    o.append(M.cylinder("deck_ring", 0.090, 0.010, (0, 0, z + 0.075), m["chrome"], axis="Z", seg=8))   # mirante da agulha
    o.append(X.lathe("spire", [(0, z), (0.032, z), (0.024, z + 0.06), (0.012, z + 0.14), (0.004, STACK_H - 0.004), (0, STACK_H)],
                     8, 0, 0, m["chrome"]))
    for z in (0.60, 1.50, 2.30):                         # abracadeiras na altura das da loja (poste da quina da carga)
        o.append(M.box(f"clamp_{z:.2f}", (0.05, 0.12, 0.05), (-0.10, 0, z), m["body"], bevel=0.008, seg=1))
    o.append(M.box("stay_top", (0.05, 0.10, 0.20), (-0.10, 0, 2.70), m["body"], bevel=0.008, seg=1))       # presilha de cima (cabine)
    return o


# ----------------------------------------------------------------------------- PECA EPICA: coroa de arranha-ceu

CROWN_D = 0.86
TIERS = [  # (meia largura x, y de tras, y da frente, z de baixo, z de cima, altura do arco, fase das janelas)
    (0.64, 0.17, 0.69, 0.30, 0.48, 0.27, (0.15, 0.40)),
    (0.43, 0.25, 0.61, 0.48, 0.63, 0.21, (0.46, 0.66)),
    (0.25, 0.32, 0.54, 0.63, 0.75, 0.15, (0.72, 0.86)),
]


def _arch(m, name, hx, y_face, sgn, zb, rz, ph):
    """Arco de raios de pe na face (sgn +1 = frente, -1 = tras): placa de fundo, janelas acesas em leque, raios e aro
    cromados. As janelas acendem uma a uma (`ph` = faixa de fases)."""
    rx, rx0, rz0 = hx, hx - 0.055, rz - 0.040
    o = []
    y0 = y_face - sgn * 0.015
    y1 = y_face + sgn * 0.012
    o.append(X.half_disc(name + "_back", 0.0, min(y0, y1), max(y0, y1), zb, rx - 0.004, rz - 0.004, m["body"], n=14))
    n = 7
    yw = y_face + sgn * 0.020
    o += X.fan_windows(name + "_win", 0.0, yw, zb, rx0 * 0.24, rz0 * 0.24, rx0 * 0.96, rz0 * 0.96, n, m["neon"],
                       ph=lambda k: ph[0] + (ph[1] - ph[0]) * k / (n - 1), depth=sgn * 0.006)
    yr0, yr1 = y_face + sgn * 0.012, y_face + sgn * 0.030
    o.append(X.half_ring(name + "_ring", 0.0, min(yr0, yr1), max(yr0, yr1), zb, rx0, rz0, rx, rz, m["chrome"], n=14))
    for k in range(n + 1):                               # raios entre as janelas
        a = math.pi * k / n
        p0 = Vector((rx0 * 0.18 * math.cos(a), 0, rz0 * 0.18 * math.sin(a)))
        p1 = Vector((rx0 * math.cos(a), 0, rz0 * math.sin(a)))
        d = (p1 - p0)
        ln = d.length
        d.normalize()
        side = Vector((-d.z, 0, d.x))
        org = Vector((0, yr0, zb)) + p0
        o.append(X.obox(f"{name}_ray{k}", org, d, side, ln, 0.016, 0.0, sgn * -0.018, m["chrome"]))
    o.append(X.half_disc(name + "_hub", 0.0, min(yr0, yr1), max(yr0, yr1), zb, rx0 * 0.20, rz0 * 0.20, m["chrome"], n=8))
    return o


def deck_crown_renji(m):
    D = CROWN_D
    o = R.base_plinth(m, D)
    o.append(X.box("podium", -0.96, 0.96, 0.03, D - 0.03, 0.058, 0.28, m["body"]))
    o.append(X.box("cornice", -0.98, 0.98, 0.012, D - 0.012, 0.279, 0.300, m["chrome"]))
    f0 = K.Face((0.96, D - 0.03, 0.058), (-1.92, 0, 0), (0, 0, 0.222))
    o += X.flutes("flute_f", f0, 0.02, 0.98, 0.08, 0.66, 25, m["chrome"], w=0.012)
    o += X.bulbs("bulb", f0, T.grid_pts(0.03, 0.97, 0.84, 0.84, 19, 1), 0.014, m["ice"], ph=lambda k: 0.0)
    for sd in (1, -1):
        fs = K.Face((0.96, 0.03, 0.058), (0, D - 0.06, 0), (0, 0, 0.222)) if sd > 0 else \
            K.Face((-0.96, D - 0.03, 0.058), (0, -(D - 0.06), 0), (0, 0, 0.222))
        o += X.flutes(f"flute_s{sd}", fs, 0.04, 0.96, 0.08, 0.90, 9, m["chrome"], w=0.012)
    for i, (hx, yb, yf, z0, z1, rz, ph) in enumerate(TIERS):
        o.append(X.box(f"tier{i}", -hx, hx, yb, yf, z0, z1, m["body"]))
        o.append(X.box(f"tier{i}_cap", -hx - 0.006, hx + 0.006, yb - 0.006, yf + 0.006, z1 - 0.012, z1 + 0.002, m["chrome"]))
        o += _arch(m, f"arch{i}f", hx, yf, 1, z1, rz, ph)
        o += _arch(m, f"arch{i}b", hx, yb, -1, z1, rz, ph)
        for sd in (1, -1):
            fs = K.Face((hx, yb, z0), (0, yf - yb, 0), (0, 0, z1 - z0 - 0.012)) if sd > 0 else \
                K.Face((-hx, yf, z0), (0, -(yf - yb), 0), (0, 0, z1 - z0 - 0.012))
            o += X.flutes(f"tflute{i}{sd}", fs, 0.08, 0.92, 0.06, 0.94, 5, m["chrome"], w=0.012)
    zt = TIERS[-1][4]
    cy = (TIERS[-1][1] + TIERS[-1][2]) / 2
    o.append(X.lathe("spire", [(0, zt), (0.075, zt), (0.060, zt + 0.05), (0.050, zt + 0.09), (0.036, zt + 0.15),
                               (0.004, 1.165), (0, 1.17)], 8, 0.0, cy, m["chrome"]))
    o.append(X.phase(M.torus("spire_ring", 0.062, 0.011, (0, cy, zt + 0.07), m["neon"], axis="Z", seg=12, tube_seg=4), 1.0))
    return o


# ----------------------------------------------------------------------------- saia (enfeites; o jogo monta a saia)

def fan_motif(m, n):
    """Leque de raios de 5 laminas (meio disco), base em x = 0 saindo para +X."""
    import bmesh
    bm = bmesh.new()
    r0, r1, c = 0.015, 0.095, (0.0, -0.045)
    for k in range(5):
        a0 = math.pi * (k + 0.12) / 5
        a1 = math.pi * (k + 0.88) / 5
        poly = [(c[0] + r0 * math.cos(a0), c[1] + r0 * math.sin(a0)), (c[0] + r1 * math.cos(a0), c[1] + r1 * math.sin(a0)),
                (c[0] + r1 * math.cos(a1), c[1] + r1 * math.sin(a1)), (c[0] + r0 * math.cos(a1), c[1] + r0 * math.sin(a1))]
        a = [bm.verts.new((0.0, y, z)) for y, z in poly]
        b = [bm.verts.new((0.012, y * 0.96, z * 0.96 + 0.0)) for y, z in poly]
        for j in range(4):
            bm.faces.new([a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]])
        bm.faces.new(b)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return M._link(n, bm, m["chrome"])


def bulb_motif(m, n):
    return S.marker(n, 0.030, 0.030, 0.012, m["ice"])


def _p(pid, kind, build, name, en, color="preto_ciano", **kw):
    d = {"id": pid, "kind": kind, "build": build, "name": name, "en": en, "default_color": color, "owner": "boss_suit"}
    d.update(kw)
    return d


PARTS = [
    _p("hub_deco_renji", "wheel", hub_deco_renji, "Calota de leque art déco", "Art deco sunburst hubcap"),
    _p("grille_deco_renji", "grille", grille_deco_renji, "Grade do arranha-céu", "Skyscraper grille"),
    _p("fb_deco_renji", "front", fb_deco_renji, "Para-choque de letreiro art déco", "Art deco marquee front bumper",
       vfit={"top": 0.14, "mid": 0.28, "bot": 0.12}),
    _p("rb_deco_renji", "rear", rb_deco_renji, "Para-choque das torres de luz", "Light tower rear bumper"),
    _p("visor_deco_renji", "visor", visor_deco_renji, "Viseira de letreiro art déco", "Art deco marquee visor"),
    _p("skirt_deco_renji", "skirt", None, "Saia de leques e risca de giz", "Sunburst pinstripe skirts",
       motifs={"fan_chrome": fan_motif, "bulb_ice": bulb_motif},
       skirt={"rows": [{"k": "bar", "t": [0.82, 0.835], "m": "chrome", "d": 0.006},
                       {"k": "motif", "t": 0.68, "h": 0.095, "w": 0.19, "pitch": 0.40, "shrink": 0.5, "o": "fan_chrome",
                        "m": "chrome"},
                       {"k": "motif", "t": 0.53, "h": 0.03, "w": 0.03, "pitch": 0.13, "o": "bulb_ice", "m": "lamp_ice"},
                       {"k": "bar", "t": [0.43, 0.455], "m": "deco_neon"},
                       {"k": "bar", "t": [0.395, 0.405], "m": "chrome", "d": 0.006}]}),
    _p("stack_deco_renji", "stack", stack_deco_renji, "Chaminé arranha-céu", "Skyscraper stack"),
    _p("underglow_deco_renji", "underglow", None, "Neon de chão risca de giz", "Pinstripe underglow", ug_kind="deco"),
    _p("deck_crown_renji", "crown", deck_crown_renji, "Coroa do arranha-céu", "Skyscraper crown", light_anim="sequence"),
]
