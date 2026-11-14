"""Pecas exclusivas do chefe Daichi Shirogane (rival `boss_oyabun`, yakuza), T-399 lote 1: tema "Ryujin" (deus dragao).

Do retrato (docs/Personagens/Daichi Shirogane - Yakuza): haori preto com DRAGOES dourados e ondas, tatuagem de dragao
vermelho, brasao de familia (kamon) no peito, contas de oracao. Aqui: laca preta (papel deco_body), OURO fixo
(paint_gold), vermelho laca (paint_red) e neon vermelho (papel deco_neon; cor de fabrica preto_vermelho).

Cada funcao segue a convencao do encaixe dela (ver o modulo da familia citado):
  hub_ryu_daichi       calota (wheel_stack_t234): dragao enrolado em espiral sobre disco de laca, aro de ouro, neon
  grille_ryu_daichi    grade japonesa (grille_horn_t234): ondas acesas, barras de ouro, CARA DE DRAGAO no meio (CEN_)
  fb_ryu_daichi        para-choque da frente (front_t233, 3 faixas): GARRAS de dragao de ouro nas pontas, ondas acesas
  rb_ryu_daichi        para-choque traseiro (rear_t231): dragao de ouro de ponta a ponta sobre as lanternas, brasoes
  visor_ryu_daichi     viseira (visor_t211): fileira de escamas de ouro sobre neon, pontas de garra
  skirt_ryu_daichi     saia (skirt_t265, montada pelo jogo): escamas de ouro, friso de ouro e neon
  stack_ryu_daichi     escapamento (wheel_stack_t234): dragao subindo em espiral pela chamine, cabeca no topo
  deck_oyabun_daichi   deque frontal (deck_t211): caixa de laca com ondas acesas e dragao na frente, brasoes nos lados;
                       aceita a segunda parte do teto em cima (stack box)
  roofbox_ryu_daichi   segunda parte do teto (roof_t282): bau de laca com o DRAGAO de ouro enrolado por cima; a crista
                       de neon acende EM ONDA do rabo a cabeca (light_anim "wave")
Desenho nosso (nada copiado).
"""
from __future__ import annotations

import math

from mathutils import Vector

from lib import mesh3d as M

from . import front_t233 as F
from . import grille_horn_t234 as G
from . import rear_t231 as RB
from . import t211_kit as K
from . import t231_kit as T
from . import t233_kit as Q
from . import t399_kit as X
from . import visor_t211 as V

CAP_R = 0.34
STACK_H = 2.85
ART_WAVES = 12


# ----------------------------------------------------------------------------- calota

def hub_ryu_daichi(m):
    o = [M.cylinder("disc", CAP_R - 0.012, 0.024, (0.012, 0, 0), m["body"], axis="X", seg=16)]
    o.append(M.torus("rim", CAP_R - 0.014, 0.020, (0.026, 0, 0), m["gold"], axis="X", seg=16, tube_seg=4))
    o.append(M.torus("lip", CAP_R - 0.050, 0.009, (0.030, 0, 0), m["neon"], axis="X", seg=14, tube_seg=3))
    pts = []
    n = 16
    for k in range(n):                                   # espiral: de fora (rabo) para dentro (cabeca)
        t = k / (n - 1)
        a = math.radians(90) + t * math.radians(330)
        r = 0.250 - 0.120 * t
        pts.append((0.048 + 0.012 * t, math.cos(a) * r, math.sin(a) * r))
    o += X.dragon("drg", pts, m, r_max=0.030, seg=5, spine=None, head=False, up=Vector((1, 0, 0)), r_min_tail=0.3)
    f = (Vector(pts[-1]) - Vector(pts[-2])).normalized()
    o += X.dragon_head("hd", Vector(pts[-1]), f, 0.62, m, up=Vector((1, 0, 0)), horns=True, whiskers=False, jaw=False, seg=5)
    o.append(M.cylinder("boss", 0.045, 0.03, (0.04, 0, 0), m["gold"], axis="X", seg=8))
    return _out(o, HUB_LIFT)


HUB_LIFT = 0.012          # m para fora da face do pneu (o miolo da roda de fabrica fica atras do disco, sem entrar)


def _out(objs, dx):
    for ob in objs:
        ob.location.x += dx
    return objs


# ----------------------------------------------------------------------------- grade (familia japonesa)

def _dragon_face(m, s=1.0, y=0.075):
    """Cara de dragao vista de frente (grupo CEN_: nao deforma): mascara de ouro (testa, bochechas com espinho, focinho
    com narinas largas), sobrancelhas vermelhas, olhos e narinas acesos, presas, chifres em galho, bigodes longos em S e
    crina de chamas vermelhas nas bochechas."""
    half = [(0.0, 0.170), (0.070, 0.165), (0.120, 0.130), (0.160, 0.075), (0.215, 0.030), (0.150, 0.000), (0.130, -0.050),
            (0.095, -0.080), (0.125, -0.115), (0.095, -0.165), (0.030, -0.150), (0.0, -0.140)]
    poly = [(x * s, z * s) for x, z in half] + [(-x * s, z * s) for x, z in reversed(half[1:-1])]
    o = [M.plane_extrude("face", poly, 0.034, (0, y, 0), m["gold"], plane="XZ", bevel=0.004)]
    o.append(M.plane_extrude("ridge", [(-0.018 * s, 0.150 * s), (0.018 * s, 0.150 * s), (0.026 * s, -0.050 * s), (-0.026 * s, -0.050 * s)],
                             0.014, (0, y + 0.022, 0), m["gold"], plane="XZ", bevel=0.002))
    o.append(M.cylinder("pearl", 0.030 * s, 0.014, (0, y + 0.034, 0.128 * s), m["neon"], axis="Y", seg=10))
    beard = [(-0.06, -0.150), (0.06, -0.150), (0.0, -0.215)]
    o.append(M.plane_extrude("beard", [(x * s, z * s) for x, z in beard], 0.012, (0, y - 0.006, 0), m["red"], plane="XZ", bevel=0.0))
    snout = [(0.0, -0.040), (0.070, -0.060), (0.090, -0.100), (0.070, -0.140), (0.0, -0.130)]
    ps = [(x * s, z * s) for x, z in snout] + [(-x * s, z * s) for x, z in reversed(snout[1:-1])]
    o.append(M.plane_extrude("snout", ps, 0.020, (0, y + 0.024, 0), m["gold"], plane="XZ", bevel=0.003))
    for sd in (-1, 1):
        eye = [(0.035, 0.080), (0.110, 0.058), (0.092, 0.032), (0.040, 0.048)]
        pe = [(sd * x * s, z * s) for x, z in eye]
        if sd < 0:
            pe = pe[::-1]
        o.append(M.plane_extrude(f"eye{sd}", pe, 0.010, (0, y + 0.020, 0), m["neon"], plane="XZ", bevel=0.0))
        brow = [(0.022, 0.100), (0.135, 0.084), (0.150, 0.110), (0.030, 0.118)]
        pb = [(sd * x * s, z * s) for x, z in brow]
        if sd < 0:
            pb = pb[::-1]
        o.append(M.plane_extrude(f"brow{sd}", pb, 0.014, (0, y + 0.024, 0), m["red"], plane="XZ", bevel=0.0))
        o.append(M.cylinder(f"nostril{sd}", 0.020 * s, 0.010, (sd * 0.045 * s, y + 0.038, -0.118 * s), m["neon"], axis="Y", seg=6))
        fang = [(0.045, -0.140), (0.060, -0.140), (0.052, -0.185)]
        pf = [(sd * x * s, z * s) for x, z in fang]
        if sd < 0:
            pf = pf[::-1]
        o.append(M.plane_extrude(f"fang{sd}", pf, 0.012, (0, y + 0.012, 0), m["chrome"], plane="XZ", bevel=0.0))
        hp = [(sd * 0.070 * s, y, 0.140 * s), (sd * 0.130 * s, y - 0.01, 0.200 * s), (sd * 0.220 * s, y - 0.02, 0.240 * s),
              (sd * 0.310 * s, y - 0.03, 0.232 * s), (sd * 0.360 * s, y - 0.035, 0.195 * s)]
        o.append(X.sweep(f"horn{sd}", hp, lambda i, a: (0.030, 0.026, 0.020, 0.012, 0.004)[i], 6, m["gold"]))
        bp = [(sd * 0.190 * s, y - 0.016, 0.232 * s), (sd * 0.205 * s, y - 0.02, 0.258 * s), (sd * 0.190 * s, y - 0.024, 0.268 * s)]
        o.append(X.sweep(f"hornb{sd}", bp, lambda i, a: (0.014, 0.009, 0.003)[i], 5, m["gold"]))
        wp = [(sd * 0.080 * s, y + 0.035, -0.105 * s), (sd * 0.170 * s, y + 0.035, -0.100 * s), (sd * 0.260 * s, y + 0.03, -0.070 * s),
              (sd * 0.330 * s, y + 0.02, -0.020 * s), (sd * 0.360 * s, y + 0.01, 0.030 * s), (sd * 0.335 * s, y, 0.062 * s)]
        o.append(X.sweep(f"whisk{sd}", wp, lambda i, a: (0.013, 0.012, 0.010, 0.008, 0.006, 0.003)[i], 5, m["gold"]))
        for k in range(3):                               # crina (chamas vermelhas para os lados)
            z0 = (0.110 - k * 0.060) * s
            fl = [(sd * 0.160 * s, z0 + 0.028 * s), (sd * 0.300 * s, z0 + 0.060 * s), (sd * 0.215 * s, z0 - 0.022 * s)]
            if sd < 0:
                fl = fl[::-1]
            o.append(M.plane_extrude(f"mane{sd}_{k}", fl, 0.016, (0, y - 0.008, 0), m["red"], plane="XZ", bevel=0.0))
    return Q.tag(o, "CEN")


def grille_ryu_daichi(m):
    o = [G._back(m)] + G._frame(m, m["gold"], bar=0.06, depth=0.06)
    n = 7
    for k in range(n):                                   # laminas de ouro sobre o fundo de laca
        z = -G.GH / 2 + 0.10 + k * (G.GH - 0.20) / (n - 1)
        o.append(M.box(f"slat_{k}", (G.GW - 0.14, 0.030, 0.024), (0, 0.030, z), m["gold"], bevel=0.005, seg=1, rot=(-25, 0, 0)))
    for k, z in enumerate((G.GH / 2 - 0.085, -G.GH / 2 + 0.085)):
        o.append(M.box(f"neon_{k}", (G.GW - 0.16, 0.010, 0.014), (0, 0.016, z), m["neon"], bevel=0.0, seg=1))
    o += _dragon_face(m, 1.40, y=0.066)
    o += G._led_ring(m)
    return o


# ----------------------------------------------------------------------------- para-choque da frente

def _claws(face: K.Face, mirror, m, name):
    """3 garras de ouro agarradas na quina de cima da asa (a garra passa por cima e desce pela frente)."""
    o = []
    a0, a1 = (0.40, 0.90) if not mirror else (0.10, 0.60)
    o.append(X.sweep(f"{name}_paw", [face.at(a0, 0.74, 0.016), face.at(a1, 0.74, 0.016)], lambda i, a: 0.032, 6, m["gold"]))
    for k, s in enumerate((0.46, 0.62, 0.78)):
        ss = 1.0 - s if mirror else s
        pts = [face.at(ss, 0.78, 0.040), face.at(ss, 0.52, 0.085), face.at(ss, 0.20, 0.075), face.at(ss, -0.10, 0.045),
               face.at(ss, -0.32, 0.012)]
        o.append(X.sweep(f"{name}_talon{k}", pts, lambda i, a: (0.030, 0.026, 0.019, 0.011, 0.003)[i], 6, m["gold"]))
    return o


def fb_ryu_daichi(m):
    f = F._fan(m, t=0.14, mm=0.22, b=0.10)
    f.signals(s0=0.03, s1=0.15)
    r, mid, l = f.band("top")
    f.top += _claws(r, False, m, "cr")
    f.top += _claws(l, True, m, "cl")
    f.top += Q.round_amber("amb_r", r, [(0.22, 0.5), (0.34, 0.5)], 0.026, m)
    f.top += Q.round_amber("amb_l", l, [(0.66, 0.5), (0.78, 0.5)], 0.026, m)
    rm, mm, lm = f.band("mid")
    f.mid.append(K.quad_panel("wave_r", rm, 0.08, 0.14, 0.92, 0.86, m["art"], off=0.004, uv_cell=ART_WAVES))
    f.mid.append(K.quad_panel("wave_l", lm, 0.08, 0.14, 0.92, 0.86, m["art"], off=0.004, uv_cell=ART_WAVES))
    for face, nm in ((rm, "r"), (lm, "l")):
        f.mid += K.frame_on(f"wfr_{nm}", face, 0.08, 0.14, 0.92, 0.86, 0.014 / face.u.length, 0.014 / 0.22, m["gold"],
                            off=0.004, depth=0.014)
    f.mid.append(K.bar_on("gold_mid_r", mm, 0.03, 0.04, 0.28, 0.10, m["gold"], depth=0.010))
    f.mid.append(K.bar_on("gold_mid_l", mm, 0.72, 0.04, 0.97, 0.10, m["gold"], depth=0.010))
    rb, mb, lb = f.band("bot")
    f.bot.append(K.bar_on("neon_low", mb, 0.03, 0.35, 0.97, 0.65, m["neon"], depth=0.008))
    f.bot.append(K.bar_on("neon_low_r", rb, 0.10, 0.35, 0.95, 0.65, m["neon"], depth=0.008))
    f.bot.append(K.bar_on("neon_low_l", lb, 0.05, 0.35, 0.90, 0.65, m["neon"], depth=0.008))
    f.plate(h=0.22, s0=0.33, s1=0.67)
    _, cm, _ = f.center_face(0.22)
    for sd, s in ((1, 0.18), (-1, 0.82)):
        c = cm.at(s, 0.5, 0.0)
        f.cen += X.kamon(f"kamon{sd}", (c.x, c.y, c.z), "+Y", 0.085, m)
    return f.objects()


# ----------------------------------------------------------------------------- para-choque traseiro

def rb_ryu_daichi(m):
    H = 0.58
    o, face = RB._body(m, H)
    for nm, z, h in (("lip_low", -H + 0.009, 0.022), ("lip_top", -0.007, 0.018)):
        o.append(M.box(nm, (RB.W + 0.02, RB.D + 0.02, h), (0, -RB.D / 2, z), m["gold"], bevel=0.006, seg=1))
    o += T.plate_box("plate", face, 0.41, 0.08, 0.59, 0.62, m)
    pts_r = T.grid_pts(0.06, 0.30, 0.20, 0.50, 4, 2)
    pts_l = T.grid_pts(0.70, 0.94, 0.20, 0.50, 4, 2)
    o += T.round_lamps("tail_r", face, pts_r, 0.052, m)
    o += T.round_lamps("tail_l", face, pts_l, 0.052, m)
    o.append(K.bar_on("neon_low", face, 0.02, 0.04, 0.98, 0.075, m["neon"], depth=0.010))
    for sd, s in ((1, 0.375), (-1, 0.625)):
        c = face.at(s, 0.36, 0.0)
        o += X.kamon(f"kamon{sd}", (c.x, c.y, c.z), "-Y", 0.055, m, depth=0.012)
    # dragao de ouro correndo de ponta a ponta na faixa de cima (cabeca na ponta direita de quem olha de tras)
    pts = []
    n = 30
    y = -RB.D - 0.050
    for k in range(n):
        t = k / (n - 1)
        x = 1.10 - 2.10 * t
        z = -0.120 + 0.045 * math.sin(t * math.pi * 3.0)
        pts.append((x, y, z))
    o += X.dragon("drg", pts, m, r_max=0.030, seg=6, spine="red", spine_every=2, head=True, head_s=0.62,
                  up=Vector((0, 0, 1)), eye="neon")
    for k, s in enumerate((0.10, 0.30, 0.50, 0.70, 0.90)):     # suportes do dragao (pinos de ouro ate a face)
        x = 1.10 - 2.10 * s
        z = -0.120 + 0.045 * math.sin(s * math.pi * 3.0)
        o.append(M.cylinder(f"pin{k}", 0.010, 0.05, (x, -RB.D - 0.024, z), m["gold"], axis="Y", seg=6))
    return o


# ----------------------------------------------------------------------------- viseira

def visor_ryu_daichi(m):
    o = [V.flap("flap", m["body"])]
    o.append(V.front_strip("gold_top", -V.W / 2 + 0.02, V.W / 2 - 0.02, V.FZ1 - 0.016, V.FZ1 + 0.004, m["gold"], off=0.006, depth=0.010))
    o.append(V.front_strip("gold_bot", -V.W / 2 + 0.02, V.W / 2 - 0.02, V.FZ0 - 0.004, V.FZ0 + 0.012, m["gold"], off=0.006, depth=0.010))
    o.append(V.front_strip("neon", -V.W / 2 + 0.04, V.W / 2 - 0.04, V.FZ0 + 0.020, V.FZ1 - 0.024, m["neon"], off=0.004, depth=0.008))
    n = 15
    for k in range(n):                                   # escamas de ouro sobre o neon (o neon aparece entre elas)
        x = -V.W / 2 + 0.11 + k * (V.W - 0.22) / (n - 1)
        sc = X.uroko(f"scale_{k}", 0.075, 0.072, 0.016, m["gold"])
        sc.rotation_euler = (0, 0, math.radians(90))
        sc.location = (x, V.D + 0.007, (V.FZ0 + V.FZ1) / 2 + 0.004)
        o.append(sc)
    for sd in (-1, 1):                                   # pontas: garras de ouro dobrando a quina
        x0 = sd * (V.W / 2 - 0.035)
        for k, dz in enumerate((0.030, 0.075, 0.120)):
            pts = [(x0 - sd * 0.06, V.D - 0.06, dz + 0.01), (x0, V.D - 0.02, dz + 0.01), (x0 + sd * 0.012, V.D + 0.02, dz - 0.004),
                   (x0 - sd * 0.01, V.D + 0.035, dz - 0.016)]
            o.append(X.sweep(f"claw{sd}_{k}", pts, lambda i, a: (0.012, 0.011, 0.008, 0.003)[i], 5, m["gold"]))
    return o


# ----------------------------------------------------------------------------- escapamento

def stack_ryu_daichi(m):
    r = 0.046
    h = STACK_H - 0.10
    o = [M.cylinder("pipe", r, h - 0.05, (0, 0, (h - 0.05) / 2 + 0.05), m["chrome"], axis="Z", seg=12)]
    o.append(X.lathe("tip", [(0, h - 0.02), (r, h - 0.02), (r + 0.010, h + 0.04), (r + 0.010, h + 0.08), (r - 0.006, h + 0.075),
                             (r - 0.006, h + 0.02), (0, h + 0.02)], 12, 0, 0, m["chrome"]))
    o.append(M.torus("neon_tip", r + 0.012, 0.012, (0, 0, h + 0.06), m["neon"], axis="Z", seg=14, tube_seg=5))
    o.append(M.cylinder("collar", 0.090, 0.016, (0, 0, h - 0.04), m["gold"], axis="Z", seg=12))   # aba de cima (encosta)
    for z, rr in ((0.62, 0.090), (1.40, r + 0.008), (2.20, 0.090)):   # (as de 9 cm encostam na cabine/carga, como as da loja)
        o.append(M.cylinder(f"band_{z}", rr, 0.035, (0, 0, z), m["gold"], axis="Z", seg=12))
    pts = []
    n = 46
    for k in range(n):                                   # dragao subindo em espiral (3 voltas), cabeca no alto para fora
        t = k / (n - 1)
        a = math.radians(-90) + t * math.radians(1080 + 90)
        rr = 0.064
        pts.append((math.cos(a) * rr, math.sin(a) * rr, 0.70 + t * 1.74))
    o += X.dragon("drg", pts, m, r_max=0.025, seg=6, spine="red", spine_every=3, spine_h=0.026, head=False, r_min_tail=0.35)
    hb = Vector(pts[-1])
    o += X.dragon_head("hd", hb, Vector((0.55, 0.0, 0.84)).normalized(), 0.50, m, up=Vector((-1, 0, 0.3)))
    o += [G_clamp(m, z) for z in (0.60, 1.50, 2.30)]
    o.append(M.box("stay_top", (0.05, 0.10, 0.20), (-0.10, 0, 2.70), m["body"], bevel=0.008, seg=1))   # presilha de cima (cabine)
    o.append(M.box("base", (0.24, 0.14, 0.05), (0.0, 0, 0.025), m["body"], bevel=0.01, seg=1))
    return o


def G_clamp(m, z):
    return M.box(f"clamp_{z:.2f}", (0.05, 0.12, 0.05), (-0.10, 0, z), m["body"], bevel=0.008, seg=1)


# ----------------------------------------------------------------------------- deque frontal (caixa; aceita peca em cima)

DECK_W, DECK_D, DECK_H = 2.10, 0.74, 0.44


def deck_oyabun_daichi(m):
    W, D, H = DECK_W, DECK_D, DECK_H
    o = [K.wedge_box("box", W - 0.04, D, H - 0.024, 0.0, m["body"], z0=0.004, bevel=0.012)]
    for k, (x0, x1, y0, y1) in enumerate(((-W / 2, W / 2, D - 0.03, D + 0.01), (-W / 2, W / 2, -0.01, 0.03),
                                          (-W / 2, -W / 2 + 0.04, 0.03, D - 0.03), (W / 2 - 0.04, W / 2, 0.03, D - 0.03))):
        o.append(X.box(f"rim{k}", x0, x1, y0, y1, H - 0.030, H, m["gold"]))
    o.append(X.box("foot", -W / 2 + 0.01, W / 2 - 0.01, -0.005, D + 0.006, 0.0, 0.035, m["gold"]))
    face = K.Face((W / 2 - 0.02, D, 0.0), (-(W - 0.04), 0, 0), (0, 0, H - 0.02))
    o.append(K.quad_panel("waves", face, 0.05, 0.20, 0.95, 0.86, m["art"], off=0.004, uv_cell=ART_WAVES))
    o += K.frame_on("wfr", face, 0.05, 0.20, 0.95, 0.86, 0.016 / 2.06, 0.016 / 0.42, m["gold"], off=0.004, depth=0.014)
    o.append(K.bar_on("neon", face, 0.03, 0.10, 0.97, 0.15, m["neon"], depth=0.010))
    pts = []
    n = 34
    for k in range(n):                                   # dragao na frente das ondas, de uma ponta a outra
        t = k / (n - 1)
        x = -0.92 + 1.70 * t
        z = 0.24 + 0.075 * math.sin(t * math.pi * 2.5 + 0.3)
        y = D + 0.050 + 0.012 * math.cos(t * math.pi * 2.5)
        pts.append((x, y, z))
    pts.append((0.84, D + 0.062, 0.29))
    o += X.dragon("drg", pts, m, r_max=0.034, seg=6, spine="red", spine_every=2, head=True, head_s=0.72, eye="neon")
    for k, t in enumerate((0.12, 0.38, 0.62, 0.86)):
        x = -0.92 + 1.70 * t
        z = 0.24 + 0.075 * math.sin(t * math.pi * 2.5 + 0.3)
        o.append(M.cylinder(f"pin{k}", 0.010, 0.05, (x, D + 0.025, z), m["gold"], axis="Y", seg=6))
    for sd in (-1, 1):
        o += X.kamon(f"kamon{sd}", (sd * (W / 2 - 0.02), D * 0.5, H * 0.5), "+X" if sd > 0 else "-X", 0.13, m)
    return o


# ----------------------------------------------------------------------------- segunda parte do teto (dragao)

ROOF_W, ROOF_D, ROOF_H = 1.92, 0.78, 0.26


def roofbox_ryu_daichi(m):
    W, D, H = ROOF_W, ROOF_D, ROOF_H
    o = [K.wedge_box("box", W, D, H, 0.04, m["body"], bevel=0.02)]
    o.append(X.box("trim_f", -W / 2 + 0.03, W / 2 - 0.03, D - 0.016, D + 0.006, 0.050, 0.070, m["gold"]))
    o.append(X.box("trim_b", -W / 2 + 0.03, W / 2 - 0.03, -0.008, 0.004, 0.050, 0.070, m["gold"]))
    o.append(X.phase(X.box("neon_f", -W / 2 + 0.05, W / 2 - 0.05, D - 0.010, D + 0.008, 0.020, 0.036, m["neon"]), 0.0))
    for sd in (-1, 1):
        o += X.kamon(f"kamon{sd}", (sd * W / 2, D * 0.5, H * 0.48), "+X" if sd > 0 else "-X", 0.09, m, depth=0.012)
    # dragao: rabo atras a esquerda, corpo em arcos que saem e entram na tampa, cabeca na frente a direita, empinada
    pts = []
    n = 44
    for k in range(n):
        t = k / (n - 1)
        x = -0.88 + 1.58 * t
        y = D * 0.52 + 0.20 * math.sin(t * math.pi * 2.0 + 0.6)
        z = H - 0.03 + 0.22 * max(0.0, math.sin(t * math.pi * 3.0)) + 0.03 * math.sin(t * math.pi * 6.0)
        pts.append((x, y, z))
    pts += [(0.74, D * 0.60, H + 0.12), (0.78, D * 0.70, H + 0.21), (0.80, D * 0.80, H + 0.27)]
    o += X.dragon("drg", pts, m, r_max=0.045, seg=6, spine="neon", spine_every=2, spine_h=0.050, spine_phases=True,
                  head=True, head_s=0.95, eye="neon", eye_ph=1.0)
    for sd in (-1, 1):                                   # patas (garras sobre a tampa)
        for k, t in enumerate((0.30, 0.62)):
            px = -0.88 + 1.58 * t
            py = D * 0.52 + 0.20 * math.sin(t * math.pi * 2.0 + 0.6) + sd * 0.07
            for j in range(3):
                a = math.radians(-35 + 35 * j)
                tip = (px + 0.07 * math.cos(a) * sd, py + 0.07 * math.sin(a) + sd * 0.03, H + 0.004)
                o.append(X.sweep(f"claw{sd}_{k}_{j}", [(px, py, H + 0.05), (px + 0.02 * sd, py + sd * 0.02, H + 0.03), tip],
                                 lambda i, a2: (0.016, 0.012, 0.003)[i], 5, m["gold"]))
    return o


# ----------------------------------------------------------------------------- saia (enfeites; o jogo monta a saia)

def scale_motif(m, n):
    return X.uroko(n, 0.15, 0.11, 0.016, m["gold"])


def _p(pid, kind, build, name, en, color="preto_vermelho", **kw):
    d = {"id": pid, "kind": kind, "build": build, "name": name, "en": en, "default_color": color, "owner": "boss_oyabun"}
    d.update(kw)
    return d


PARTS = [
    _p("hub_ryu_daichi", "wheel", hub_ryu_daichi, "Calota do dragão enrolado", "Coiled dragon hubcap"),
    _p("grille_ryu_daichi", "grille", grille_ryu_daichi, "Grade da cara de dragão", "Dragon face grille"),
    _p("fb_ryu_daichi", "front", fb_ryu_daichi, "Para-choque das garras de dragão", "Dragon claw front bumper",
       vfit={"top": 0.14, "mid": 0.22, "bot": 0.10}),
    _p("rb_ryu_daichi", "rear", rb_ryu_daichi, "Para-choque do dragão de ouro", "Golden dragon rear bumper"),
    _p("visor_ryu_daichi", "visor", visor_ryu_daichi, "Viseira de escamas de dragão", "Dragon scale visor"),
    _p("skirt_ryu_daichi", "skirt", None, "Saia de escamas de dragão", "Dragon scale skirts",
       motifs={"scale_gold": scale_motif},
       skirt={"rows": [{"k": "bar", "t": [0.80, 0.83], "m": "paint_gold", "d": 0.008},
                       {"k": "motif", "t": 0.64, "h": 0.11, "w": 0.15, "pitch": 0.18, "shrink": 0.5, "o": "scale_gold",
                        "m": "paint_gold"},
                       {"k": "bar", "t": [0.44, 0.49], "m": "deco_neon"},
                       {"k": "bar", "t": [0.38, 0.40], "m": "paint_gold", "d": 0.008}]}),
    _p("stack_ryu_daichi", "stack", stack_ryu_daichi, "Chaminé do dragão subindo", "Climbing dragon stack"),
    _p("underglow_ryu_daichi", "underglow", None, "Neon de chão de escamas", "Dragon scale underglow", ug_kind="uroko"),
    _p("deck_oyabun_daichi", "deck", deck_oyabun_daichi, "Deque do Oyabun", "Oyabun's roof deck",
       stack={"kind": "box", "base": True, "top_y": round(DECK_H, 3),
              "top_rect": [round(-DECK_W / 2 + 0.04, 3), round(DECK_W / 2 - 0.04, 3), round(-DECK_D + 0.03, 3), 0.0]}),
    _p("roofbox_ryu_daichi", "roofbox", roofbox_ryu_daichi, "Baú de teto do dragão", "Dragon roof box",
       stack={"kind": "roofbox", "base": False}, roofbox="box", deck_tail=False, light_anim="wave"),
]
