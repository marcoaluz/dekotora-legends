"""Frente da T-272 etapa 4a (docx do Marco, imagens 4, 5 e 6): grades por família de cabine, extensões do para-choque,
faróis auxiliares, frisos frontais redesenhados e o LED opcional dos retrovisores.

- Grades (fit "grille", igual às da T-234: o jogo estica na caixa do encaixe `grille` de cada cabine, `Lot5Grille`):
  família PAINEL (cabines planas HAYATE: grade larga e baixa que cobre o painel da grade de fábrica, acima dos faróis)
  e família RADIADOR (americana: grade alta de radiador cromado com barras verticais). Origem = centro, costas em
  y = 0, frente para +Y (= -z no Godot). Grupo CEN_ = emblema (não deforma).
- Extensão do para-choque (fit "lip"), faróis auxiliares (fit "aux") e frisos (fit "trim"): o JOGO faz a forma pela
  medida do para-choque instalado / da chapa da cabine (`game/scripts/truck/front_fit.gd`); o .glb só traz uma amostra
  de cada material (MAT_<material>) e os enfeites (MOTIF_<nome>: farol, lanterna). O desenho do perfil vai no catálogo.
  Farol: costas em y = 0, frente para +Y, centro em x = z = 0.
- LED do retrovisor: só os LEDs (`deco_led`) no MESMO espaço da haste da T-233 (o desenho aprovado não muda).
Desenho nosso.
"""
from __future__ import annotations

import math

from lib import mesh3d as M

from . import mirror_t233 as MR
from . import t211_kit as K
from . import t231_kit as T
from . import t233_kit as Q
from . import t234_kit as Z


# ----------------------------------------------------------------------------- grades por família de cabine
def _frame(name, W, H, bar, depth, mat, y=0.0):
    o = []
    for k, (sx, sz, x, z) in enumerate(((W, bar, 0, H / 2 - bar / 2), (W, bar, 0, -H / 2 + bar / 2),
                                        (bar, H - 2 * bar, W / 2 - bar / 2, 0), (bar, H - 2 * bar, -W / 2 + bar / 2, 0))):
        o.append(M.box(f"{name}_{k}", (sx, depth, sz), (x, y + depth / 2, z), mat, bevel=0.008, seg=1))
    return o


def _led_rows(m, name, W, H, y, rows, h=0.03, step=0.05):
    out = []
    for k, z in enumerate(rows):
        cols = max(4, int((W - 0.1) / step))
        face = K.Face((W / 2 - 0.05, y, z - h / 2), (-(W - 0.1), 0, 0), (0, 0, h))
        out.append(K.led_grid(f"{name}_{k}", face, 0.0, 0.0, 1.0, 1.0, cols, 1, m["led"], fill=0.7, off=0.004, depth=0.010))
    return out


def _emblem(m, name, w, h, y):
    """Emblema do meio (losango cromado com miolo aceso): grupo CEN_ (não deforma)."""
    o = [M.plane_extrude(name + "_frame", [(0, h), (w, 0), (0, -h), (-w, 0)], 0.025, (0, y, 0), m["chrome"], bevel=0.005),
         M.plane_extrude(name + "_fill", [(0, h * 0.6), (w * 0.6, 0), (0, -h * 0.6), (-w * 0.6, 0)], 0.02, (0, y + 0.012, 0),
                         m["neon"], bevel=0.0)]
    return Q.tag(o, "CEN")


PW, PH = 1.90, 0.52                  # grade PAINEL (HAYATE), nominal
RW, RH = 1.20, 0.96                  # grade RADIADOR (americana), nominal


def grille_panel_louver(m):
    """Lâminas cromadas horizontais inclinadas sobre fundo preto, divididas em 3 vãos, LED em cima e embaixo."""
    o = [M.box("back", (PW - 0.02, 0.012, PH - 0.02), (0, 0.006, 0), m["trim"], bevel=0.004, seg=1)]
    o += _frame("frame", PW, PH, 0.055, 0.06, m["body"])
    n = 6
    for k in range(n):
        z = -PH / 2 + 0.1 + k * (PH - 0.2) / (n - 1)
        b = M.box(f"louver_{k}", (PW - 0.12, 0.05, 0.022), (0, 0.035, z), m["chrome"], bevel=0.006, seg=1)
        b.rotation_euler.x = math.radians(-22)
        o.append(b)
    for sx in (-1, 1):
        o.append(M.box(f"post_{sx}", (0.035, 0.05, PH - 0.11), (sx * PW / 6, 0.04, 0), m["chrome"], bevel=0.008, seg=1))
    o += _led_rows(m, "led", PW, PH, 0.062, (PH / 2 - 0.028, -PH / 2 + 0.028))
    o += _emblem(m, "emb", 0.13, 0.08, 0.07)
    return o


def grille_panel_neon(m):
    """Colmeia dourada no painel inteiro, 2 tubos de neon de ponta a ponta e moldura cromada com LED nos cantos."""
    o = [M.box("back", (PW - 0.02, 0.012, PH - 0.02), (0, 0.006, 0), m["trim"], bevel=0.004, seg=1)]
    hw, hh = PW / 2 - 0.06, PH / 2 - 0.06
    hon = M.box("honey", (2 * hw, 0.008, 2 * hh), (0, 0.03, 0), m["honey"], bevel=0.0, seg=1)
    me = hon.data
    if not me.uv_layers:
        me.uv_layers.new()
    uv = me.uv_layers.active.data
    for poly in me.polygons:
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co
            uv[li].uv = ((v.x + hw) / Z.HONEY_CELL, (v.z + hh) / Z.HONEY_CELL)
    o.append(hon)
    o += _frame("frame", PW, PH, 0.06, 0.065, m["chrome"])
    for k, z in enumerate((PH * 0.17, -PH * 0.17)):
        o.append(Q.tubes(f"neon_{k}", [((-PW / 2 + 0.1, 0.06, z), (PW / 2 - 0.1, 0.06, z))], 0.016, m["neon"], seg=8))
        for sx in (-1, 1):
            o.append(M.cylinder(f"clip_{k}_{sx}", 0.024, 0.03, (sx * (PW / 2 - 0.09), 0.055, z), m["chrome"], axis="X", seg=8))
    for sx in (-1, 1):                                # LEDs nas laterais da moldura (u = -x: frente para +Y)
        face = K.Face((sx * (PW / 2 - 0.005) + (0.0 if sx > 0 else 0.05), 0.066, -PH / 2 + 0.06), (-0.05, 0, 0), (0, 0, PH - 0.12))
        o.append(K.led_grid(f"side_led_{sx}", face, 0.15, 0.0, 0.85, 1.0, 1, 8, m["led"], fill=0.6, off=0.004, depth=0.008))
    o += _emblem(m, "emb", 0.12, 0.075, 0.075)
    return o


def _rad_outline(W, H, n=10):
    """Contorno do radiador: lados retos e topo em arco (planta no plano XZ, sentido anti-horário)."""
    pts = [(-W / 2, -H / 2), (W / 2, -H / 2), (W / 2, H / 2 - 0.12)]
    for k in range(1, n):
        a = math.pi * k / n
        pts.append((W / 2 * math.cos(a), H / 2 - 0.12 + 0.12 * math.sin(a)))
    pts.append((-W / 2, H / 2 - 0.12))
    return pts


def grille_rad_chrome(m):
    """Radiador cromado de barras verticais (como a grade de fábrica da americana, maior e com LED nos dois lados)."""
    o = [M.plane_extrude("back", _rad_outline(RW - 0.03, RH - 0.03), 0.012, (0, 0.006, 0), m["trim"], bevel=0.0)]
    outer, inner = _rad_outline(RW, RH), _rad_outline(RW - 0.12, RH - 0.12)
    # moldura = contorno de fora menos o de dentro (faixas retas por lado e o arco em gomos)
    for k in range(len(outer) - 1):
        a0, a1 = outer[k], outer[k + 1]
        b0, b1 = inner[k], inner[k + 1]
        o.append(M.plane_extrude(f"rim_{k}", [a0, a1, b1, b0], 0.07, (0, 0.035, 0), m["chrome"], bevel=0.0))
    o.append(M.plane_extrude("rim_last", [outer[-1], outer[0], inner[0], inner[-1]], 0.07, (0, 0.035, 0), m["chrome"], bevel=0.0))
    nb = 13
    for k in range(nb):
        x = -RW / 2 + 0.1 + k * (RW - 0.2) / (nb - 1)
        top = RH / 2 - 0.13 + 0.1 * math.sqrt(max(0.0, 1 - (x / (RW / 2 - 0.06)) ** 2))
        o.append(M.box(f"bar_{k}", (0.022, 0.045, top + RH / 2 - 0.08), (x, 0.04, (top - RH / 2 + 0.08) / 2), m["chrome"],
                       bevel=0.006, seg=1))
    for k, z in enumerate((-RH * 0.18, RH * 0.12)):
        o.append(M.box(f"hbar_{k}", (RW - 0.12, 0.03, 0.03), (0, 0.06, z), m["body"], bevel=0.006, seg=1))
    for sx in (-1, 1):
        face = K.Face((sx * (RW / 2 - 0.03) + 0.015, 0.072, -RH / 2 + 0.06), (-0.03, 0, 0), (0, 0, RH - 0.26))
        o.append(K.led_grid(f"side_led_{sx}", face, 0.0, 0.0, 1.0, 1.0, 1, 12, m["led"], fill=0.65, off=0.004, depth=0.008))
    o += _emblem(m, "emb", 0.11, 0.09, 0.08)
    return o


# ----------------------------------------------------------------------------- amostras e enfeites (forma feita no jogo)
def _samples(m, keys):
    """Um quadradinho de cada material (o jogo usa os materiais; a forma é feita pela medida)."""
    return [M.box(f"MAT_{m[k].name}", (0.01, 0.01, 0.01), (0, -0.5 - 0.02 * i, 0), m[k], bevel=0.0, seg=1)
            for i, k in enumerate(keys)]


def join_motif(name, objs):
    """Junta as partes de um enfeite num objeto só (um material por superfície): MOTIF_<nome>."""
    import bpy
    M.apply_transforms(objs)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = "MOTIF_" + name
    o.data.name = "MOTIF_" + name
    return o


def _round_lamp(m, name, r=0.09, depth=0.10, lens="led", rim_mat="chrome", body_mat="body"):
    """Farol redondo: caneca (cor da peça) com aro cromado e lente acesa; costas em y = 0, frente +Y."""
    o = [M.cylinder(name + "_can", r * 1.12, depth, (0, depth / 2, 0), m[body_mat], axis="Y", seg=20, bevel=0.01)]
    face = K.Face((r, depth, -r), (-2 * r, 0, 0), (0, 0, 2 * r))
    o += T.round_lamps(name + "_l", face, [(0.5, 0.5)], r * 0.86, m, seg=20, rim=True, depth=0.02, lens_mat=m[lens])
    return o


def lamp_round(m):
    return _round_lamp(m, "lamp", 0.09, 0.11)


def lamp_square(m):
    w, h, d = 0.17, 0.12, 0.09
    o = [M.box("can", (w + 0.03, d, h + 0.03), (0, d / 2, 0), m["body"], bevel=0.012, seg=1)]
    face = K.Face((w / 2, d, -h / 2), (-w, 0, 0), (0, 0, h))
    o += T.square_lamps("lens", face, 0.0, 0.0, 1.0, 1.0, 1, 1, m, fill=0.86, depth=0.015, frame=True, lens_mat=m["led"])
    top = K.Face((w / 2 - 0.01, d + 0.001, h / 2 + 0.004), (-(w - 0.02), 0, 0), (0, 0, 0.012))
    o.append(K.led_grid("dots", top, 0.0, 0.0, 1.0, 1.0, 6, 1, m["neon"], fill=0.6, off=0.004, depth=0.006))
    return o


def lamp_twin(m):
    o = [M.box("bar", (0.23, 0.05, 0.05), (0, 0.025, 0), m["body"], bevel=0.01, seg=1)]
    for sx in (-1, 1):
        for p in _round_lamp(m, f"l{sx}", 0.05, 0.08):
            p.location.x += sx * 0.062
            p.location.y += 0.03
            o.append(p)
    return o


def lamp_bar(m):
    w, h, d = 0.21, 0.07, 0.07
    o = [M.box("can", (w + 0.03, d, h + 0.03), (0, d / 2, 0), m["trim"], bevel=0.01, seg=1)]
    face = K.Face((w / 2, d, -h / 2), (-w, 0, 0), (0, 0, h))
    o += K.led_panel("leds", face, 0.0, 0.0, 1.0, 1.0, 8, 2, m, fill=0.7, screws=False)
    for sx in (-1, 1):
        o.append(M.box(f"cap_{sx}", (0.012, d + 0.01, h + 0.04), (sx * (w / 2 + 0.017), d / 2, 0), m["chrome"], bevel=0.004, seg=1))
    return o


def lamp_cannon(m):
    r, d = 0.075, 0.20
    o = [M.cylinder("tube", r, d, (0, d / 2, 0), m["chrome"], axis="Y", seg=20, bevel=0.008)]
    o.append(M.torus("ring", r * 1.02, 0.012, (0, d - 0.01, 0), m["neon"], axis="Y", seg=20, tube_seg=6))
    face = K.Face((r, d + 0.004, -r), (-2 * r, 0, 0), (0, 0, 2 * r))
    o += T.round_lamps("l", face, [(0.5, 0.5)], r * 0.8, m, seg=20, rim=False, depth=0.02, lens_mat=m["led"])
    return o


def amber_marker(m):
    """Lanterna âmbar pequena (enfeite da extensão): costas em y = 0."""
    o = [M.box("body", (0.11, 0.03, 0.06), (0, 0.015, 0), m["chrome"], bevel=0.008, seg=1)]
    face = K.Face((0.045, 0.03, -0.022), (-0.09, 0, 0), (0, 0, 0.044))
    o.append(K.led_grid("lens", face, 0.0, 0.0, 1.0, 1.0, 1, 1, m["amber"], fill=0.9, off=0.004, depth=0.01))
    return o


# ----------------------------------------------------------------------------- LED dos retrovisores
def _led_ring(m, name, c, w, h, d):
    """LEDs em volta da costa da cabeça do espelho (lado que olha para a FRENTE do caminhão, +Y)."""
    cx, cy, cz = c
    face = K.Face((cx + w / 2, cy + d / 2, cz - h / 2), (-w, 0, 0), (0, 0, h))
    cols, rows = 5, max(6, int(h / 0.045))
    return K.led_grid(name, face, 0.06, 0.04, 0.94, 0.96, cols, rows, m["led"], fill=0.62, off=0.006, depth=0.008,
                      skip=lambda cc, rr: 0 < cc < cols - 1 and 0 < rr < rows - 1)


def _led_line(m, name, a, b, step=0.055, s=0.024, r=MR.R):
    """LEDs ao longo de um braço (na frente do tubo, +Y), um a cada `step`."""
    import numpy as np
    a, b = np.array(a, float), np.array(b, float)
    n = max(2, int(np.linalg.norm(b - a) / step))
    out = []
    for k in range(1, n):
        p = a + (b - a) * k / n
        face = K.Face((p[0] + s / 2, p[1] + r, p[2] - s / 2), (-s, 0, 0), (0, 0, s))
        out.append(K.led_grid(f"{name}_{k}", face, 0, 0, 1, 1, 1, 1, m["led"], fill=0.8, off=0.004, depth=0.006))
    return out


def _mirror_led(m, pid):
    HN, HX, HY, HZ, HW, HH, XA = MR.HN, MR.HX, MR.HY, MR.HZ, MR.HW, MR.HH, MR.XA
    if pid == "mirror_stay_l":
        return [_led_ring(m, "ring", (HX, HY, HZ), HW, HH, 0.07)] + _led_line(m, "arm", (XA, 0, HN * 0.82), (HX, HY, HN * 0.82))
    if pid == "mirror_stay_truss":
        return [_led_ring(m, "ring", (HX, HY, HZ), HW, HH, 0.07)] + _led_line(m, "arm", (XA, 0, HN * 0.82 + 0.03), (HX, HY, HN * 0.82 + 0.03))
    if pid in ("mirror_stay_frame", "mirror_stay_chain"):
        xo = HX + (0.10 if pid == "mirror_stay_frame" else 0.06)
        c = (HX - 0.02, HY - 0.06, HZ)
        return [_led_ring(m, "ring", c, HW, HH, 0.07)] + _led_line(m, "arm", (XA, 0, HN * 0.86), (xo, 0.42, HN * 0.86))
    if pid == "mirror_stay_box":
        c = (HX - 0.03, HY - 0.10, HZ)
        return [_led_ring(m, "ring", c, HW, HH, 0.07)] + _led_line(m, "arm", (XA, 0, HN * 0.86), (HX + 0.09, 0.40, HN * 0.86), r=0.026)
    if pid == "mirror_stay_grand":
        top = HN * 0.90
        return ([_led_ring(m, "ring", (HX - 0.04, HY - 0.02, HZ + 0.06), 0.21, 0.38, 0.07)]
                + _led_line(m, "arm", (XA, -0.02, top - 0.035), (HX + 0.11, 0.56, top - 0.035), r=0.016))
    return []


MIRROR_IDS = [p["id"] for p in MR.PARTS]


def mirror_led(pid):
    return lambda m: _mirror_led(m, pid)


# ----------------------------------------------------------------------------- catálogo
def _g(pid, name, build, family, nominal, color, fit_cabs):
    return {"id": pid, "name": name, "build": build, "kind": "grille", "fit": "grille", "socket": "grille",
            "nominal": nominal, "default_color": color, "family": family, "fit_cabs": fit_cabs, "folder": "front_t272"}


GRILLES = [
    _g("grille_panel_louver", "Grade larga de lâminas cromadas", grille_panel_louver, "painel", [PW, PH, 0.09],
       "prata_marinho", ["flat_wide", "flat_quad"]),
    _g("grille_panel_neon", "Grade larga de colmeia e neon", grille_panel_neon, "painel", [PW, PH, 0.09], "preto_ciano",
       ["flat_wide", "flat_quad"]),
    _g("grille_rad_chrome", "Radiador cromado com LED", grille_rad_chrome, "radiador", [RW, RH, 0.09], "cromo_ciano",
       ["americana"]),
]

_LIP_MATS = ["chrome", "trim", "body", "checker", "neon", "led", "gold", "amber"]


def _lip(pid, name, profile, color, up=0.07, drop=0.10, leds=(), motifs=(), tilt=(1.5, 3.0)):
    return {"id": pid, "name": name, "kind": "lip", "fit": "lip", "socket": "front_lip", "default_color": color,
            "spec": {"up": up, "drop": drop, "profile": profile, "leds": list(leds), "motifs": list(motifs)},
            "motif_builds": {"amber": amber_marker} if motifs else {}, "samples": _LIP_MATS, "folder": "front_t272",
            "broken_tilt": list(tilt)}


LIPS = [
    _lip("bumper_extension_lip", "Lábio do para-choque",
         [[1.0, 0.0, "chrome"], [1.0, 0.03, "chrome"], [0.3, 0.13, "chrome"], [0.0, 0.15, "deco_trim"], [0.0, 0.0, "deco_trim"]],
         "cromo_ciano", motifs=[{"name": "amber", "u": [-0.86, 0.86], "v": 0.42, "d": 0.115}]),
    _lip("lip_checker_step", "Degrau de chapa xadrez",
         [[1.0, 0.0, "deco_body"], [1.0, 0.025, "deco_body"], [0.55, 0.045, "deco_checker"], [0.55, 0.22, "deco_body"],
          [0.0, 0.22, "deco_trim"], [0.0, 0.0, "deco_trim"]],
         "prata_marinho", up=0.08, drop=0.12, leds=[{"v": 0.27, "d": 0.22, "step": 0.09, "size": 0.035, "inset": 0.08}]),
    _lip("lip_neon_splitter", "Defletor com neon",
         [[1.0, 0.0, "deco_body"], [1.0, 0.02, "deco_body"], [0.35, 0.07, "deco_body"], [0.35, 0.15, "deco_neon"],
          [0.0, 0.15, "deco_trim"], [0.0, 0.0, "deco_trim"]],
         "preto_ciano", up=0.06, drop=0.10),
    _lip("lip_led_wing", "Aba de LED",
         [[1.0, 0.0, "chrome"], [1.0, 0.025, "deco_body"], [0.0, 0.11, "deco_trim"], [0.0, 0.0, "deco_trim"]],
         "preto_rosa", up=0.08, drop=0.08, leds=[{"v": 0.5, "d": 0.066, "step": 0.065, "size": 0.03, "inset": 0.05}]),
    _lip("lip_gold_bar", "Barra dourada com âmbar",
         [[1.0, 0.0, "paint_gold"], [1.0, 0.05, "paint_gold"], [0.7, 0.1, "paint_gold"], [0.3, 0.1, "paint_gold"],
          [0.0, 0.05, "paint_gold"], [0.0, 0.0, "deco_trim"]],
         "dourado_ambar", up=0.06, drop=0.09,
         motifs=[{"name": "amber", "u": [-0.8, -0.48, -0.16, 0.16, 0.48, 0.8], "v": 0.5, "d": 0.1}]),
]


def _aux(pid, name, build, r, color, bracket=0.04):
    return {"id": pid, "name": name, "kind": "aux", "fit": "aux", "socket": "aux_lights", "default_color": color,
            "spec": {"r": r, "bracket": bracket, "motif": "lamp", "bracket_w": 0.05},
            "motif_builds": {"lamp": build}, "samples": ["chrome", "trim", "body", "led", "neon"], "folder": "front_t272",
            "broken_tilt": [4.0, 6.0]}


AUXES = [
    _aux("aux_round_lamps_pair", "Par de faróis auxiliares", lamp_round, 0.10, "azul_cromo"),
    _aux("aux_square_pair", "Faróis quadrados de neblina", lamp_square, 0.10, "perola_dourado"),
    _aux("aux_twin_round", "Faróis duplos redondos", lamp_twin, 0.12, "cromo_ciano"),
    _aux("aux_led_bar", "Barras de LED", lamp_bar, 0.12, "preto_ciano"),
    _aux("aux_cannon", "Canhões cromados", lamp_cannon, 0.09, "cromo_rosa", bracket=0.03),
]


def _trim(pid, name, spec, color):
    return {"id": pid, "name": name, "kind": "trim", "fit": "trim", "socket": "front_trim", "default_color": color,
            "spec": spec, "motif_builds": {}, "samples": ["chrome", "trim", "body", "led", "neon"], "folder": "front_t272",
            "broken_tilt": [0.0, 1.5]}


TRIMS = [
    _trim("front_trim_set", "Frisos frontais", {"lines": [0, 1], "strips": [{"h": 0.04, "d": 0.016, "mat": "deco_body"}]},   # T-510: pintavel (fabrica cromo)
          "cromo_ciano"),
    _trim("trim_chrome_triple", "Frisos cromados triplos",
          {"lines": [0, 1, 2], "strips": [{"h": 0.024, "d": 0.013, "mat": "deco_body", "bevel": 0.3}]}, "cromo_ciano"),   # T-510
    _trim("trim_led_band", "Friso largo com LED",
          {"lines": [0], "strips": [{"h": 0.036, "d": 0.012, "mat": "deco_body", "bevel": 0.15},
                                    {"h": 0.008, "d": 0.018, "mat": "chrome", "dy": 0.021, "bevel": 0.3},
                                    {"h": 0.008, "d": 0.018, "mat": "chrome", "dy": -0.021, "bevel": 0.3}],
           "leds": [{"step": 0.06, "size": 0.024, "d": 0.012, "inset": 0.04}]}, "preto_ciano"),
]
