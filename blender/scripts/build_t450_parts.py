"""Segunda parte do teto, leva 2 (T-450, pedido do Marco: "colocar também outros tetos ... tipo cilindros que têm no teto
normal"). Sete peças novas no lugar `roof_box` ("Segunda parte do teto", cabine), na linha dos canhões de luz, cornetas,
tanques e caixas de luz que o deque frontal e o teto da carga já têm:

  roofcyl_triple_chrome  Trio de cilindros cromados   3 tanques cromados deitados de lado a lado, em fileira
  roofcyl_stand_row      Fileira de cilindros em pé    8 cilindros cromados em pé com anel de neon e tampa abaulada
  roofcyl_pods_quad      Quatro canhões de luz         4 canhões sextavados para a frente, lente acesa (neon)
  roofcyl_horns          Cornetas de teto               4 cornetas cromadas deitadas para a frente + tanque de ar
  roofbox_bulb_bar       Caixa de lâmpadas              caixa baixa com fileira de lâmpadas redondas (LED) e aros cromados
  roofbox_rack_lamps     Bagageiro cromado com faróis   grade de tubo cromado com 4 faróis redondos acesos na frente
  roofbox_kanji_sign     Baú com letreiro aceso         baú com letreiro de acrílico (escolhível) e painéis de LED

Mesma convenção e mesmo encaixe da leva 1 (build_t282_parts.py): +Y frente, +X direita, +Z cima, metros; origem = encaixe
do deque (base, atrás, no centro). Largura nominal 2,00 m (o jogo escala pela largura do teto), fundo 0,90 m, altura
<= 0,40 m (cabe junto do deque mais alto abaixo do `stack_max_y`). T-408: peças encostadas 2 mm para dentro (nada no mesmo
plano de outro material).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t450_parts.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/roof_t450/<id>.glb, catalog.json (só as entradas destas peças; as outras ficam como estão),
  previews/t450_<id>_<day|night>.png e t450_sheet.png
Determinístico.
"""
import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t211_kit as K  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
SUB = "accessories/roof_t450"
ATLAS = OUT + "/textures/deck_signs.png"
LICENSE = "original (gerado por script; desenho nosso, T-450)"
CAPS = "pedido do Marco (T-450, 2026-11-17)"
W, D = 2.00, 0.90
BASE_H = 0.04
MAX_TRIS = 4500


def log(*a):
    print("[t450]", *a)


def _base(m, mat=None, h=BASE_H):
    """Chapa de apoio (assenta no teto como o deque)."""
    return K.wedge_box("base", W, D, h, 0.0, mat or m["trim"], bevel=0.008)


def _shell(m, H, name="box", bevel=0.02):
    """Caixa do baú de teto (= leva 1): frente levemente inclinada, rodapé e faces para pendurar frisos e LEDs."""
    inset = 0.06
    o = K.wedge_box(name, W, D, H - 0.002, inset, m["body"], z0=0.002, bevel=bevel)
    w = W / 2
    front = K.Face((w, D, 0), (-W, 0, 0), (0, -inset, H))
    right = K.Face((w, 0, 0), (0, D - inset, 0), (0, 0, H))
    left = K.Face((-w, D - inset, 0), (0, -(D - inset), 0), (0, 0, H))
    back = K.Face((-w, 0, 0), (W, 0, 0), (0, 0, H))
    base = K.wedge_box(name + "_base", W + 0.04, D + 0.03, 0.04, 0.0, m["trim"], y0=-0.015, bevel=0.008)
    return [o, base], front, right, left, back


def _tank(m, name, length, r, y, z, straps, body=None, ring_mat=None, seg=20):
    """Cilindro deitado ao longo de X com tampas abauladas cromadas e cintas."""
    o = [M.cylinder(name, r, length, (0.0, y, z), body or m["body"], axis="X", seg=seg, bevel=0.01)]
    for sx in (-1, 1):
        o.append(M.sphere(f"{name}_cap_{sx}", r * 0.98, (sx * length / 2, y, z), m["chrome"], seg=max(12, seg - 6), rings=6,
                          scale=(0.32, 1.0, 1.0)))
    for k, x in enumerate(straps):
        o.append(M.torus(f"{name}_strap_{k}", r + 0.006, 0.012, (x, y, z), ring_mat or m["chrome"], axis="X", seg=seg, tube_seg=4))
    return o


def _saddles(m, xs, ys, r, z0=BASE_H):
    """Berços embaixo dos tanques (apoio na chapa)."""
    o = []
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            o.append(M.box(f"saddle_{i}_{j}", (0.09, r * 1.6, 0.05), (x, y, z0 + 0.025), m["trim"], bevel=0.006, seg=1))
    return o


def _base_neon(m, h=BASE_H):
    """Neon nas bordas da frente e de trás da chapa de apoio."""
    o = []
    for f, n in ((K.Face((W / 2, D, 0.0), (-W, 0, 0), (0, 0, h)), "f"), (K.Face((-W / 2, 0.0, 0.0), (W, 0, 0), (0, 0, h)), "b")):
        o.append(K.bar_on(f"neon_{n}", f, 0.02, 0.18, 0.98, 0.82, m["neon"], depth=0.012))
    return o


# ----------------------------------------------------------------------------- cilindros

def roofcyl_triple_chrome(m):
    """Trio de cilindros cromados: 3 tanques cromados deitados de lado a lado, um atrás do outro, cintas escuras."""
    r = 0.115
    z = BASE_H + 0.05 + r
    o = [_base(m)]
    for k, y in enumerate((0.16, 0.45, 0.74)):
        o += _tank(m, f"tank{k}", 1.80, r, y, z, (-0.62, 0.0, 0.62), body=m["chrome"], ring_mat=m["trim"], seg=18)
    o += _saddles(m, (-0.62, 0.62), (0.16, 0.45, 0.74), r)
    face = K.Face((W / 2, D, BASE_H), (-W, 0, 0), (0, 0, 0.07))     # chapa da frente com friso de neon
    o.append(K.bar_on("guard", face, 0.022, 0.0, 0.978, 0.96, m["body"], depth=0.02))
    o.append(K.bar_on("guard_neon", face, 0.04, 0.35, 0.96, 0.65, m["neon"], depth=0.026))
    return o


def roofcyl_stand_row(m):
    """Fileira de cilindros em pé: 8 cilindros cromados com anel de neon e tampa abaulada, presos por uma barra."""
    o = [_base(m, m["body"], 0.05)] + _base_neon(m, 0.05)
    r, h = 0.082, 0.28
    xs = [-0.84 + 0.24 * k for k in range(8)]
    y = D * 0.5
    for k, x in enumerate(xs):
        z0 = 0.05 - 0.002
        o.append(M.cylinder(f"cyl_{k}", r, h, (x, y, z0 + h / 2), m["chrome"], seg=12, bevel=0.006, bevel_seg=1))
        o.append(M.sphere(f"cap_{k}", r * 0.96, (x, y, z0 + h), m["chrome"], seg=12, rings=5, scale=(1.0, 1.0, 0.45)))
        o.append(M.torus(f"ring_{k}", r + 0.008, 0.014, (x, y, z0 + h * 0.80), m["neon"], axis="Z", seg=12, tube_seg=4))
        o.append(M.torus(f"foot_{k}", r + 0.012, 0.012, (x, y, z0 + 0.012), m["trim"], axis="Z", seg=12, tube_seg=4))
    for sy in (-1, 1):                                       # barras cromadas de frente e de trás, a meia altura
        yy = y + sy * (r + 0.012)
        o.append(M.tube(f"rail_{sy}", [(xs[0] - 0.02, yy, 0.05 + h * 0.45), (xs[-1] + 0.02, yy, 0.05 + h * 0.45)], 0.012,
                        m["chrome"], seg=8))
    return o


def roofcyl_pods_quad(m):
    """Quatro canhões de luz: tubos sextavados apontados para a frente, aro cromado e lente acesa (neon), faixa de LED."""
    o = [_base(m)]
    r, length = 0.13, 0.84
    fl = K.pod_flat(r)
    zc = BASE_H - 0.002 + fl
    y0 = (D - length) / 2
    for k, x in enumerate((-0.72, -0.24, 0.24, 0.72)):
        pre = f"POD{k}_"
        o.append(K.hex_pod(pre + "tube", length, r, (x, y0 + length / 2, zc), m["body"]))
        for j, yy in enumerate((y0 + 0.16 * length, y0 + 0.80 * length)):
            o.append(K.hex_pod(f"{pre}band_{j}", 0.035, r * 1.02, (x, yy, zc + r * 0.02), m["chrome"]))
        o.append(K.lens(pre + "cap", r * 0.9, (x, y0 - 0.008, zc), m["trim"], depth=0.02))
        o.append(K.lens(pre + "bezel", r * 0.94, (x, y0 + length + 0.004, zc), m["chrome"], depth=0.024))
        o.append(K.lens(pre + "lens", r * 0.80, (x, y0 + length + 0.016, zc), m["neon"], depth=0.03))
        for sx in (-1, 1):
            o.append(M.box(f"{pre}strip_{sx}", (0.026, 0.50 * length, r * 0.36),
                           (x + sx * r * 0.84, y0 + 0.55 * length, zc + r * 0.10), m["led"], bevel=0.004, seg=1))
    return o


def roofcyl_horns(m):
    """Cornetas de teto: 4 cornetas cromadas deitadas para a frente (2 longas, 2 curtas), em suportes, com o tanque de ar
    atrás ligando todas."""
    o = [_base(m)] + _base_neon(m)
    rt, rb = 0.035, 0.092
    zc = BASE_H + 0.108
    tank_r = 0.075
    o += _tank(m, "air", 1.70, tank_r, 0.12, BASE_H + 0.012 + tank_r, (-0.5, 0.5), body=m["body"], seg=16)
    for k, (x, ln) in enumerate(((-0.66, 0.58), (-0.22, 0.74), (0.22, 0.74), (0.66, 0.58))):
        bell = 0.20
        y_end = D - 0.012
        y_bell = y_end - bell
        y_start = y_bell - (ln - bell)
        o.append(M.cylinder(f"horn{k}_pipe", rt, ln - bell + 0.01, (x, (y_start + y_bell) / 2, zc), m["chrome"], axis="Y", seg=12))
        o.append(M.cylinder(f"horn{k}_bell", rb, bell, (x, y_bell + bell / 2, zc), m["chrome"], axis="Y", seg=16, radius2=rt))
        o.append(M.cylinder(f"horn{k}_mouth", rb * 0.82, 0.006, (x, y_end - 0.002, zc), m["neon"], axis="Y", seg=16))
        for j, yy in enumerate((y_start + 0.06, y_bell - 0.04)):     # suportes do chão até a corneta
            o.append(M.box(f"horn{k}_post{j}", (0.05, 0.035, zc - BASE_H), (x, yy, BASE_H + (zc - BASE_H) / 2 - 0.002),
                           m["trim"], bevel=0.004, seg=1))
            o.append(M.torus(f"horn{k}_clamp{j}", rt + 0.006, 0.008, (x, yy, zc), m["chrome"], axis="Y", seg=12, tube_seg=4))
        o.append(M.tube(f"horn{k}_hose", [(x, y_start - 0.01, zc), (x, 0.12 + tank_r * 0.6, BASE_H + 0.012 + tank_r)], 0.014,
                        m["trim"], seg=6))
    return o


# ----------------------------------------------------------------------------- caixas

def roofbox_bulb_bar(m):
    """Caixa de lâmpadas: caixa baixa com fileira de lâmpadas redondas (LED) e aro cromado em cada uma, frisos cromados."""
    H = 0.30
    o, front, right, left, back = _shell(m, H)
    for f, n, cnt in ((front, "f", 10), (right, "r", 4), (left, "l", 4)):
        wlen = f.u.length
        for k in range(cnt):
            s = (k + 0.5) / cnt
            c = f.at(s, 0.55, 0.0)
            ax = "Y" if n == "f" else "X"
            rr = min(0.065, wlen / cnt * 0.36)
            lamp = M.cylinder(f"lamp_{n}_{k}", rr, 0.03, tuple(c + f.n * 0.014), m["led"], axis=ax, seg=12)
            ring = M.torus(f"ring_{n}_{k}", rr + 0.008, 0.009, tuple(c + f.n * 0.018), m["chrome"], axis=ax, seg=12, tube_seg=4)
            o += [lamp, ring]
        o.append(K.bar_on(f"rim_top_{n}", f, 0.0, 0.92, 1.0, 1.0, m["chrome"], depth=0.012))
        o.append(K.bar_on(f"rim_low_{n}", f, 0.0, 0.12, 1.0, 0.20, m["chrome"], depth=0.012))
    o.append(K.bar_on("rim_back", back, 0.0, 0.92, 1.0, 1.0, m["chrome"], depth=0.012))
    for k in range(4):                                       # nervuras da tampa
        x = -0.75 + 0.5 * k
        o.append(M.box(f"rib_{k}", (0.04, D - 0.18, 0.016), (x, D / 2 - 0.03, H + 0.004), m["chrome"], bevel=0.004, seg=1))
    return o


def roofbox_rack_lamps(m):
    """Bagageiro cromado com faróis: grade de tubo cromado (borda, travessas e pés) sobre a chapa, 4 faróis redondos acesos
    na barra da frente."""
    o = [_base(m)] + _base_neon(m)
    zr = 0.17
    x0, x1, y0, y1 = -0.95, 0.95, 0.06, D - 0.06
    rt = 0.016
    o.append(M.tube("rail", [(x0, y0, zr), (x1, y0, zr), (x1, y1, zr), (x0, y1, zr), (x0, y0, zr)], rt, m["chrome"], seg=8))
    for k, x in enumerate((-0.57, -0.19, 0.19, 0.57)):     # travessas
        o.append(M.tube(f"slat_{k}", [(x, y0, zr), (x, y1, zr)], rt * 0.8, m["chrome"], seg=8))
    for k, (x, y) in enumerate(((x0, y0), (x1, y0), (x1, y1), (x0, y1), (0.0, y0), (0.0, y1))):   # pés
        o.append(M.tube(f"leg_{k}", [(x, y, BASE_H - 0.002), (x, y, zr)], rt, m["chrome"], seg=8))
        o.append(M.box(f"foot_{k}", (0.07, 0.07, 0.012), (x, y, BASE_H + 0.004), m["trim"], bevel=0.003, seg=1))
    for k in range(5):                                       # chapas do assoalho do bagageiro (cor da peça)
        x = -0.76 + 0.38 * k
        o.append(M.box(f"deck_{k}", (0.30, y1 - y0 - 0.08, 0.016), (x, D / 2, zr - 0.026), m["body"], bevel=0.003, seg=1))
    lr = 0.072
    for k, x in enumerate((-0.66, -0.22, 0.22, 0.66)):     # faróis na barra da frente
        zc = zr + rt + lr + 0.004
        o.append(M.box(f"lamp_bracket_{k}", (0.03, 0.03, lr + 0.01), (x, y1, zr + rt + (lr + 0.01) / 2 - 0.004), m["chrome"],
                       bevel=0.003, seg=1))
        o.append(M.cylinder(f"lamp_body_{k}", lr, 0.08, (x, y1 - 0.01, zc), m["chrome"], axis="Y", seg=14, bevel=0.01, bevel_seg=1))
        o.append(M.cylinder(f"lamp_lens_{k}", lr * 0.84, 0.012, (x, y1 + 0.032, zc), m["led"], axis="Y", seg=14))
        o.append(M.torus(f"lamp_ring_{k}", lr * 0.9, 0.008, (x, y1 + 0.034, zc), m["chrome"], axis="Y", seg=14, tube_seg=4))
    return o


def roofbox_kanji_sign(m):
    """Baú com letreiro aceso: baú com letreiro de acrílico na frente (moldura cromada, nome escolhível), painéis de LED
    ao lado do letreiro e nos lados, neon embaixo."""
    H = 0.40
    o, front, right, left, back = _shell(m, H)
    o.extend(K.sign("sign", front, 0.27, 0.22, 0.73, 0.84, m, cell=3, frame_mat=m["chrome"]))
    o.extend(K.led_panel("led_fl", front, 0.04, 0.26, 0.21, 0.82, 4, 4, m, screws=False))
    o.extend(K.led_panel("led_fr", front, 0.79, 0.26, 0.96, 0.82, 4, 4, m, screws=False))
    for f, n in ((right, "r"), (left, "l")):
        o.extend(K.led_panel(f"led_{n}", f, 0.08, 0.32, 0.92, 0.80, 12, 3, m, screws=False))
        o.append(K.bar_on(f"neon_{n}", f, 0.04, 0.12, 0.96, 0.19, m["neon"], depth=0.014))
        o.append(K.bar_on(f"rim_{n}", f, 0.0, 0.94, 1.0, 1.0, m["chrome"], depth=0.012))
    o.append(K.bar_on("neon_front", front, 0.03, 0.10, 0.97, 0.16, m["neon"], depth=0.014))
    o.append(K.bar_on("rim_front", front, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
    o.append(K.bar_on("rim_back", back, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
    return o


PARTS = [
    {"id": "roofcyl_triple_chrome", "name": "Trio de cilindros cromados", "build": roofcyl_triple_chrome,
     "default_color": "cromo_ciano", "tail": False, "kind": "cylinder"},
    {"id": "roofcyl_stand_row", "name": "Fileira de cilindros em pé", "build": roofcyl_stand_row,
     "default_color": "azul_cromo", "tail": False, "kind": "cylinder"},
    {"id": "roofcyl_pods_quad", "name": "Quatro canhões de luz", "build": roofcyl_pods_quad,
     "default_color": "preto_rosa", "tail": False, "kind": "cylinder"},
    {"id": "roofcyl_horns", "name": "Cornetas de teto", "build": roofcyl_horns,
     "default_color": "cromo_rosa", "tail": False, "kind": "cylinder"},
    {"id": "roofbox_bulb_bar", "name": "Caixa de lâmpadas", "build": roofbox_bulb_bar,
     "default_color": "dourado_ambar", "tail": True, "kind": "box"},
    {"id": "roofbox_rack_lamps", "name": "Bagageiro cromado com faróis", "build": roofbox_rack_lamps,
     "default_color": "grafite_laranja", "tail": False, "kind": "box"},
    {"id": "roofbox_kanji_sign", "name": "Baú com letreiro aceso", "build": roofbox_kanji_sign,
     "default_color": "preto_vermelho", "tail": True, "kind": "box", "sign_cell": 3},
]


def export_glb(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_image_format="NONE")


def build_parts(todo, m):
    built = {}
    for p in todo:
        objs = p["build"](m)
        M.apply_transforms(objs)
        for o in objs:
            if o.type == "MESH" and not o.data.uv_layers:
                M.uv_world(o, tile=0.5)
        M.smooth(objs, 35.0)
        tris = M.count_tris(objs)
        merged = M.join_by_material(objs, prefix=p["id"] + "_")
        root = bpy.data.objects.new(p["id"], None)
        bpy.context.scene.collection.objects.link(root)
        for o in merged:
            o.parent = root
        mn, mx = M.bounds(merged)
        size = mx - mn
        rel = f"{SUB}/{p['id']}.glb"
        export_glb(os.path.join(OUT, rel), [root] + merged)
        mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
        top = round(mx.z - 0.004, 3)
        cell = p.get("sign_cell", -1)
        entry = {
            "id": p["id"], "name": p["name"], "category": "lighting",
            "model": "res://assets/vehicles/dekotora/" + rel, "mount_point": "SOCKET_andon", "mount_point_left": None,
            "mirror_for_left": False,
            "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
            "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
            "triangles": tris, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
            "materials_used": mats, "materials_available": {}, "customizable": None,
            "preview": f"res://assets/vehicles/dekotora/previews/t450_{p['id']}_day.png",
            "license": LICENSE, "fit_warnings": [f"orçamento de triângulos excedido: {tris}"] if tris > MAX_TRIS else [],
            "tier": "oficina", "style": "deco", "socket": "andon", "fit": "uniform",
            "nominal_w": round(max(size.x, W), 3), "default_color": p["default_color"], "has_sign": cell >= 0,
            "sign_cell": cell, "captures": CAPS, "pods": 0,
            # 2o nivel (T-215/T-282): base = aceita o deque em cima (POR BAIXO); "roofbox" = tipo proprio
            "stack": {"kind": "roofbox", "base": True, "top_y": top,
                      "top_rect": [round(mn.x + 0.02, 3), round(mx.x - 0.02, 3), round(-mx.y + 0.04, 3), 0.0]},
            "roofbox": p["kind"], "deck_tail": p["tail"],
        }
        built[p["id"]] = (root, merged, entry)
        log(f"{p['id']:22s} tris={tris:5d} mats={len(mats)} tam=({size.x:.2f} x {size.z:.2f} x {size.y:.2f})")
        if tris > MAX_TRIS:
            log(f"AVISO {p['id']}: {tris} triângulos (orçamento {MAX_TRIS})")
        for o in merged:
            o.hide_render = True
    return built


def write_catalog(entries):
    """Troca/acrescenta SÓ as entradas destas peças (as outras ficam como estão, na mesma ordem)."""
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    by = {e["id"]: e for e in entries}
    out = []
    seen = set()
    for e in data["accessories"]:
        if e["id"] in by:
            if e["id"] not in seen:
                out.append(by[e["id"]])
                seen.add(e["id"])
        else:
            out.append(e)
    out += [e for e in entries if e["id"] not in seen]
    data["accessories"] = out
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    log("catálogo:", path, len(out), "peças")


def previews(built):
    from lib import preview as P
    sc = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 640, 420
    sc.view_settings.view_transform = "Standard"
    P._setup_world()
    lights = [P._light("key", "AREA", (8, -10, 12), 4200, (1.0, 0.95, 0.9), 6),
              P._light("rim", "AREA", (-9, 14, 8), 3000, (0.55, 0.65, 1.0), 6),
              P._light("fill", "AREA", (-8, 18, 4), 1400, (0.8, 0.85, 1.0), 6)]
    cam = bpy.data.cameras.new("cam")
    co = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    paths = []
    for pid, (root, merged, entry) in built.items():
        for o in merged:
            o.hide_render = False
        mn, mx = M.bounds(merged)
        c = (mn + mx) / 2
        dist = max((mx - mn).length * 1.5, 1.6)
        for tag, night in (("day", False), ("night", True)):
            k = 0.10 if night else 1.0
            for ob, e in zip(lights, (4200, 3000, 1400)):
                ob.data.energy = e * k
            bg = sc.world.node_tree.nodes.get("Background")
            if bg:
                bg.inputs["Strength"].default_value = 0.2 if night else 2.0
            a, el = math.radians(-36), math.radians(22)
            co.location = c + Vector((math.sin(a) * math.cos(el), math.cos(a) * math.cos(el), math.sin(el))) * dist
            co.rotation_euler = (c - co.location).to_track_quat("-Z", "Y").to_euler()
            path = os.path.abspath(os.path.join(OUT, "previews", f"t450_{pid}_{tag}.png"))
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            paths.append(path)
        for o in merged:
            o.hide_render = True
    P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t450_sheet.png")), cols=4)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--no-preview", action="store_true")
    args = ap.parse_args(argv)
    if not os.path.exists(t214_textures.ALB):
        t214_textures.make()
    scene.reset_scene()
    atlas = bpy.data.images.load(os.path.abspath(ATLAS)) if os.path.exists(ATLAS) else None
    m = K.materials(atlas)
    todo = [p for p in PARTS if not args.only or p["id"] in args.only.split(",")]
    built = build_parts(todo, m)
    write_catalog([b[2] for b in built.values()])
    if not args.no_preview:
        previews(built)
    log("OK build_t450_parts:", len(built), "peças")


main()
