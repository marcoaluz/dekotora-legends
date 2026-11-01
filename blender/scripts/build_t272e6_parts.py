"""Placas compráveis da T-272 etapa 6 (docx do Marco: "a placa também tem que vir sem... vamos ver algumas placas a colocar
e criar alguns modelos com led e luz" e "precisa ter algo para alterar a placa traseira"; P8 = caminhão de fábrica sem
placa). Quatro molduras, cada uma para a FRENTE (encaixe `plate_front`) e para TRÁS (`plate_rear`, o encaixe `plate` de
sempre; a "Placa personalizada" antiga é refeita como a moldura cromada, mesmo id e preço).

A placa (texto japonês fictício, atlas do PlateCatalog) é desenhada pelo jogo (LicensePlates) DENTRO da moldura; o lugar
é do jogo (TruckPlateSpots: caixa da placa do para-choque instalado ou raios na lataria; PlateFit).

Medidas (coordenadas do Godot da peça): placa nominal 0,40 x 0,20 m (= LicensePlates.SIZE_TRUCK) centrada na origem,
virada para +Z (traseira; a da frente o jogo gira 180°); costas da moldura em z = 0; a placa fica em z = PLATE_Z.

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t272e6_parts.py -- [--only estilo1,estilo2] [--no-preview]

Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/plate_t272/plate_<estilo>.glb
  catalog.json        entradas das placas (as do contorno da porta de trás: tools/gen_t272e6_data.py)
  previews/t272e6_plate_<estilo>_<day|night>.png e t272e6_sheet.png
Determinístico.
"""
import argparse
import json
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t211_kit as K, t234_kit as Z  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
ATLAS = OUT + "/textures/deck_signs.png"
LICENSE = "original (gerado por script; desenho nosso, T-272 etapa 6)"
CAPS = "docx do Marco (T-272 etapa 6)"
PW, PH = 0.40, 0.20                  # m: placa nominal (= LicensePlates.SIZE_TRUCK)
PLATE_Z = 0.010                      # m: a placa fica isto na frente das costas da moldura (= PlateFit.PLATE_Z)
OPEN_W, OPEN_H = PW + 0.004, PH + 0.004


# Blender: x = x do Godot, y = -z do Godot (a face da placa olha para -y), z = y do Godot.
def _bar(name, w, h, cx, cz, d0, d1, mat, bevel=0.003):
    """Barra da moldura de x-w/2..x+w/2, z-h/2..z+h/2, do fundo d0 até d1 (profundidades no Godot, >= 0)."""
    return M.box(name, (w, d1 - d0, h), (cx, -(d0 + d1) / 2, cz), mat, bevel=bevel, seg=1)


def _frame(m, mat, ow, oh, d1, name="frame", bevel=0.003):
    """Moldura retangular em volta da abertura da placa (4 barras) + chapa de fundo preta."""
    bw, bh = (ow - OPEN_W) / 2, (oh - OPEN_H) / 2
    o = [_bar(name + "_t", ow, bh, 0.0, OPEN_H / 2 + bh / 2, 0.0, d1, mat, bevel),
         _bar(name + "_b", ow, bh, 0.0, -(OPEN_H / 2 + bh / 2), 0.0, d1, mat, bevel),
         _bar(name + "_l", bw, OPEN_H, -(OPEN_W / 2 + bw / 2), 0.0, 0.0, d1, mat, bevel),
         _bar(name + "_r", bw, OPEN_H, OPEN_W / 2 + bw / 2, 0.0, 0.0, d1, mat, bevel),
         _bar("back", OPEN_W + 0.004, OPEN_H + 0.004, 0.0, 0.0, 0.0, PLATE_Z - 0.002, m["trim"], bevel=0.0)]
    return o


def _bolts(m, z=PLATE_Z + 0.004):
    return [M.cylinder(f"bolt_{k}", 0.0075, 0.006, (sx * 0.135, -z, 0.068), m["chrome"], axis="Y", seg=10)
            for k, sx in enumerate((-1, 1))]


def plate_chrome(m):
    """Moldura cromada fina com 2 parafusos cromados (a placa de sempre, bem acabada)."""
    return _frame(m, m["chrome"], 0.452, 0.252, 0.016) + _bolts(m)


def plate_led(m):
    """Moldura de LED: moldura na cor da peça com uma fileira de LED em volta (cor da luz pela garagem)."""
    ow, oh, d = 0.476, 0.276, 0.018
    o = _frame(m, m["body"], ow, oh, d)
    o.append(_bar("lip", ow + 0.008, 0.006, 0.0, oh / 2 + 0.003, 0.0, d + 0.004, m["chrome"], bevel=0.0))
    o.append(_bar("lip_b", ow + 0.008, 0.006, 0.0, -oh / 2 - 0.003, 0.0, d + 0.004, m["chrome"], bevel=0.0))
    bh = (oh - OPEN_H) / 2
    bw = (ow - OPEN_W) / 2
    for k, zc in enumerate((OPEN_H / 2 + bh / 2, -(OPEN_H / 2 + bh / 2))):
        face = K.Face((-ow / 2 + 0.01, -d, zc - bh / 2 + 0.006), (ow - 0.02, 0, 0), (0, 0, bh - 0.012))
        o.append(K.led_grid(f"led_h{k}", face, 0.0, 0.0, 1.0, 1.0, 14, 1, m["led"], fill=0.72, off=0.004, depth=0.006))
    for k, xc in enumerate((-(OPEN_W / 2 + bw / 2), OPEN_W / 2 + bw / 2)):
        face = K.Face((xc - bw / 2 + 0.006, -d, -OPEN_H / 2 + 0.01), (bw - 0.012, 0, 0), (0, 0, OPEN_H - 0.02))
        o.append(K.led_grid(f"led_v{k}", face, 0.0, 0.0, 1.0, 1.0, 1, 5, m["led"], fill=0.72, off=0.004, depth=0.006))
    o += _bolts(m)
    return o


def plate_bulbs(m):
    """Moldura cromada larga com lâmpadas redondas em copos cromados ("olho de peixe" dos dekotora)."""
    ow, oh, d = 0.540, 0.330, 0.018
    o = _frame(m, m["chrome"], ow, oh, d, bevel=0.004)
    bh, bw = (oh - OPEN_H) / 2, (ow - OPEN_W) / 2
    pts = [(-0.21 + 0.06 * i, OPEN_H / 2 + bh / 2) for i in range(8)] + [(-0.21 + 0.06 * i, -(OPEN_H / 2 + bh / 2)) for i in range(8)]
    pts += [(sx * (OPEN_W / 2 + bw / 2), zz) for sx in (-1, 1) for zz in (-0.05, 0.05)]
    for k, (x, zc) in enumerate(pts):
        o.append(M.cylinder(f"cup_{k}", 0.021, 0.008, (x, -(d + 0.004), zc), m["chrome"], axis="Y", seg=12))
        o.append(M.cylinder(f"bulb_{k}", 0.015, 0.010, (x, -(d + 0.011), zc), m["led"], axis="Y", seg=12))
    o += _bolts(m)
    return o


def plate_wing(m):
    """Moldura cromada com aba em cima (luz de placa por baixo da aba) e asinhas laterais na cor da peça."""
    o = _frame(m, m["chrome"], 0.452, 0.252, 0.016) + _bolts(m)
    hood_z = 0.252 / 2 + 0.016
    o.append(M.box("hood", (0.50, 0.075, 0.03), (0.0, -0.0375, hood_z), m["chrome"], bevel=0.006, seg=1))
    face = K.Face((-0.20, -0.015, hood_z - 0.0151), (0.40, 0, 0), (0, -0.055, 0))    # (face de baixo da aba: normal -z)
    o.append(K.led_grid("plate_lamp", face, 0.0, 0.0, 1.0, 1.0, 8, 1, m["led"], fill=0.7, off=0.003, depth=0.005))
    for k, sx in enumerate((-1, 1)):
        w = M.box(f"wing_{k}", (0.10, 0.012, 0.15), (sx * 0.268, -0.010, 0.012), m["body"], bevel=0.004, seg=1,
                  rot=(0, sx * -12, 0))
        o.append(w)
        o.append(M.box(f"wing_trim_{k}", (0.012, 0.016, 0.16), (sx * 0.318, -0.012, 0.022), m["chrome"], bevel=0.003, seg=1,
                       rot=(0, sx * -12, 0)))
    o.append(_bar("neon", 0.40, 0.012, 0.0, -0.252 / 2 - 0.010, 0.0, 0.020, m["neon"], bevel=0.0))
    return o


# (estilo, construtor, nome, cor de fábrica, preço/peso/destaque: tools/gen_t272e6_data.py)
STYLES = [
    ("chrome", plate_chrome, "Placa com moldura cromada", "cromo_ciano"),
    ("led", plate_led, "Placa com moldura de LED", "preto_ciano"),
    ("bulbs", plate_bulbs, "Placa com moldura de lâmpadas", "cromo_ciano"),
    ("wing", plate_wing, "Placa com aba iluminada", "preto_rosa"),
]
# id por estilo e lado: a de trás cromada é a "Placa personalizada" antiga refeita (mesmo id, encaixe `plate`)
SIDES = [("front", "plate_front", "front", "dianteira"), ("rear", "plate_rear", "rear", "traseira")]


def part_id(style: str, side: str) -> str:
    if style == "chrome" and side == "rear":
        return "rear_plate_custom"
    return f"plate_{style}_{side}"


def log(*a):
    print("[t272e6]", *a)


def export_glb(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_image_format="NONE")


def build(m, todo):
    entries, built = [], {}
    for style, fn, name, color in STYLES:
        if todo and style not in todo:
            continue
        objs = [o for o in fn(m) if o.type == "MESH"]
        M.apply_transforms(objs)
        for o in objs:
            if not o.data.uv_layers:
                M.uv_world(o, tile=0.5)
        M.smooth(objs, 35.0)
        objs = M.join_by_material(objs, prefix="plate_")
        rel = f"accessories/plate_t272/plate_{style}.glb"
        root = bpy.data.objects.new("plate_" + style, None)
        bpy.context.scene.collection.objects.link(root)
        for o in objs:
            o.parent = root
        export_glb(os.path.join(OUT, rel), [root] + objs)
        built[style] = objs
        mats = sorted({s.material.name for o in objs for s in o.material_slots if s.material})
        mn, mx = M.bounds(objs)
        tris = M.count_tris(objs)
        for side, sock, cat, lado in SIDES:
            pid = part_id(style, side)
            e = {"id": pid, "name": f"{name} – {lado}", "category": cat, "model": "res://assets/vehicles/dekotora/" + rel,
                 "mount_point": "SOCKET_" + sock, "mount_point_left": None, "mirror_for_left": False,
                 "dimensions_m": {"x": round(mx.x - mn.x, 3), "y": round(mx.z - mn.z, 3), "z": round(mx.y - mn.y, 3)},
                 "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
                 "triangles": tris, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
                 "materials_used": mats, "materials_available": {}, "customizable": None,
                 "preview": f"res://assets/vehicles/dekotora/previews/t272e6_plate_{style}_day.png", "license": LICENSE,
                 "fit_warnings": [], "tier": "oficina", "style": "deco", "socket": sock, "fit": "plate", "nominal_w": PW,
                 "plate_z": PLATE_Z, "default_color": color, "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0,
                 "stack": None, "broken_tilt": [4.0, 0.0], "fade_end": 80.0}
            entries.append(e)
        log(f"plate_{style:7s} tris={tris} mats={mats} tamanho {mx.x - mn.x:.3f} x {mx.z - mn.z:.3f} x {mx.y - mn.y:.3f}")
    return entries, built


def write_catalog(entries):
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    by = {e["id"]: e for e in entries}
    out = []
    for e in data["accessories"]:
        if e["id"] in by:
            out.append(by.pop(e["id"]))              # (peça antiga refeita: mesmo lugar no catálogo)
            continue
        out.append(e)
    out += list(by.values())
    data["accessories"] = out
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    log("catálogo:", path, len(out), "peças")


def previews(built):
    from lib.part_preview import setup_render, set_night, shoot
    from lib import preview as P
    co, lights = setup_render()
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.hide_render = True
    paths = []
    for style, objs in built.items():
        for o in objs:
            o.hide_render = False
        mn, mx = M.bounds(objs)
        for tag, night in (("day", False), ("night", True)):
            set_night(lights, night)
            path = os.path.abspath(os.path.join(OUT, "previews", f"t272e6_plate_{style}_{tag}.png"))
            shoot(co, (mn + mx) / 2, 200, 18, 1.1, path)
            paths.append(path)
        for o in objs:
            o.hide_render = True
    set_night(lights, False)
    if paths:
        P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t272e6_sheet.png")), cols=4)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--no-preview", action="store_true")
    args = ap.parse_args(argv)
    if not os.path.exists(t214_textures.ALB):
        t214_textures.make()
    scene.reset_scene()
    todo = [s for s in args.only.split(",") if s]
    m = Z.materials(bpy.data.images.load(os.path.abspath(ATLAS)))
    entries, built = build(m, todo)
    write_catalog(entries)
    if not args.no_preview:
        previews(built)
    log("OK build_t272e6_parts:", len(entries), "entradas")


main()
