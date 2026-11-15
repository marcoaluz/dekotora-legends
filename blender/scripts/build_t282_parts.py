"""Segunda parte do teto (T-282, pedido do Marco: "precisamos colocar a segunda parte do teto com baú ou cilindro ... podemos
escolher se vai por cima ou por baixo"). Quatro peças no lugar novo `roof_box` ("Segunda parte do teto", cabine):
2 baús de teto e 2 cilindros (tanques de ar) deitados de lado a lado.

A peça usa o encaixe do deque (`andon`, no teto, atrás, no centro) e o 2º nível do deque (T-215): POR CIMA = em cima do
deque instalado; POR BAIXO = no teto, e o deque vai em cima dela (`game/scripts/truck/roof_box.gd`). Sem deque, fica no
teto (assentada pelo jogo como um deque: SocketSeat, e nas planas HAYATE estica até o fim do teto, DeckTail, só os baús).

Convenção (= deque, accessories/deck_t211.py): +Y frente, +X direita, +Z cima, metros; origem = encaixe (base, atrás, no
centro). Largura nominal 2,00 m (o jogo escala pela largura do teto, como o deque), fundo 0,90 m, altura <= 0,42 m (cabe
com o deque mais alto, 0,88 m, abaixo do `stack_max_y` de todas as cabines).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t282_parts.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/roof_t282/<id>.glb, catalog.json (entradas), previews/t282_<id>_<day|night>.png e t282_sheet.png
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
ATLAS = OUT + "/textures/deck_signs.png"
LICENSE = "original (gerado por script; desenho nosso, T-282)"
CAPS = "pedido do Marco (T-282, 2026-11-03)"
W, D = 2.00, 0.90
MAX_TRIS = 4500


def log(*a):
    print("[t282]", *a)


def _shell(m, H, name="box", bevel=0.02):
    """Caixa do baú de teto (frente levemente inclinada) + faces para pendurar frisos e LEDs."""
    inset = 0.06
    # T-408: fundo da caixa 2 mm acima do fundo do rodapé (mesmo plano = z-fighting); o topo não muda
    o = K.wedge_box(name, W, D, H - 0.002, inset, m["body"], z0=0.002, bevel=bevel)
    w = W / 2
    front = K.Face((w, D, 0), (-W, 0, 0), (0, -inset, H))
    right = K.Face((w, 0, 0), (0, D - inset, 0), (0, 0, H))
    left = K.Face((-w, D - inset, 0), (0, -(D - inset), 0), (0, 0, H))
    back = K.Face((-w, 0, 0), (W, 0, 0), (0, 0, H))
    base = K.wedge_box(name + "_base", W + 0.04, D + 0.03, 0.04, 0.0, m["trim"], y0=-0.015, bevel=0.008)
    return [o, base], front, right, left, back


def roofbox_chrome(m):
    """Baú de teto cromado: caixa com cantoneiras e frisos cromados, rebites e tampa de cima com nervuras."""
    H = 0.38
    o, front, right, left, back = _shell(m, H)
    for f, n in ((front, "f"), (back, "b")):
        o.append(K.bar_on(f"rim_top_{n}", f, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
        o.append(K.bar_on(f"rim_low_{n}", f, 0.0, 0.10, 1.0, 0.17, m["chrome"], depth=0.012))
        for s0 in (0.0, 0.985):
            o.append(K.bar_on(f"corner_{n}_{s0}", f, s0, 0.10, s0 + 0.015, 1.0, m["chrome"], depth=0.014))
        o.append(K.bolts(f"rivets_{n}", f, [(0.03 + 0.94 * k / 13, 0.135) for k in range(14)], m["chrome"], r=0.008, h=0.005))
    for f, n in ((right, "r"), (left, "l")):
        o += K.grooves(f"groove_{n}", f, (0.35, 0.55, 0.75), m["trim"])
        o.append(K.bar_on(f"rim_{n}", f, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
    for k in range(5):                                       # nervuras da tampa
        x = -0.8 + 0.4 * k
        o.append(M.box(f"rib_{k}", (0.05, D - 0.16, 0.018), (x, D / 2 - 0.02, H + 0.004), m["chrome"], bevel=0.004, seg=1))
    return o


def roofbox_led(m):
    """Baú de teto com LED: painéis de LED na frente e nos lados, faixa de neon embaixo e friso cromado em cima."""
    H = 0.40
    o, front, right, left, back = _shell(m, H)
    o.extend(K.led_panel("led_front", front, 0.06, 0.28, 0.94, 0.82, 22, 4, m, screws=True))
    for f, n in ((right, "r"), (left, "l")):
        o.extend(K.led_panel(f"led_{n}", f, 0.08, 0.30, 0.92, 0.80, 12, 3, m, screws=False))
        o.append(K.bar_on(f"neon_{n}", f, 0.04, 0.12, 0.96, 0.18, m["neon"], depth=0.014))
        o.append(K.bar_on(f"rim_{n}", f, 0.0, 0.94, 1.0, 1.0, m["chrome"], depth=0.012))
    o.append(K.bar_on("neon_front", front, 0.03, 0.12, 0.97, 0.18, m["neon"], depth=0.014))
    o.append(K.bar_on("rim_front", front, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
    o.append(K.bar_on("rim_back", back, 0.0, 0.93, 1.0, 1.0, m["chrome"], depth=0.012))
    return o


def _saddles(m, xs, ys, r, name="saddle"):
    """Berços (selas) embaixo dos cilindros: chapa com recorte redondo aproximado por 3 caixas."""
    o = []
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            o.append(M.box(f"{name}_{i}_{j}", (0.10, r * 1.7, 0.06), (x, y, 0.07), m["trim"], bevel=0.008, seg=1))
            o.append(M.box(f"{name}_{i}_{j}_w", (0.10, 0.05, r * 0.7), (x, y - r * 0.72, 0.06 + r * 0.35), m["trim"], bevel=0.006, seg=1))
            o.append(M.box(f"{name}_{i}_{j}_e", (0.10, 0.05, r * 0.7), (x, y + r * 0.72, 0.06 + r * 0.35), m["trim"], bevel=0.006, seg=1))
    return o


def _tank(m, name, length, r, y, z, straps, ring_mat=None, seg=24):
    """Cilindro deitado ao longo de X (de lado a lado) com tampas abauladas cromadas e cintas."""
    o = [M.cylinder(name, r, length, (0.0, y, z), m["body"], axis="X", seg=seg, bevel=0.01)]
    for sx in (-1, 1):
        cap = M.sphere(f"{name}_cap_{sx}", r * 0.98, (sx * length / 2, y, z), m["chrome"], seg=max(12, seg - 6), rings=6,
                       scale=(0.32, 1.0, 1.0))
        o.append(cap)
    for k, x in enumerate(straps):
        o.append(M.torus(f"{name}_strap_{k}", r + 0.006, 0.012, (x, y, z), ring_mat or m["chrome"], axis="X", seg=seg, tube_seg=5))
    return o


def roofcyl_chrome(m):
    """Cilindro de teto cromado: um tanque de ar grande deitado de lado a lado, em 3 berços, com cintas cromadas."""
    r = 0.17
    z = 0.10 + r
    o = [K.wedge_box("base", W, D, 0.04, 0.0, m["trim"], bevel=0.008)]
    o += _tank(m, "tank", 1.80, r, D * 0.5, z, (-0.62, 0.0, 0.62))
    o += _saddles(m, (-0.62, 0.0, 0.62), (D * 0.5,), r)
    # chapa de proteção na frente (para o tanque não ficar "solto" visto de frente) com friso cromado
    face = K.Face((W / 2, D, 0.04), (-W, 0, 0), (0, 0, 0.10))
    # T-408: chapa um pouco mais estreita e 2 mm mais baixa que o friso (topo e pontas no mesmo plano = z-fighting)
    o.append(K.bar_on("guard", face, 0.022, 0.0, 0.978, 0.98, m["body"], depth=0.02))
    o.append(K.bar_on("guard_rim", face, 0.02, 0.8, 0.98, 1.0, m["chrome"], depth=0.026))
    return o


def roofcyl_twin_led(m):
    """Cilindros duplos com LED: dois tanques menores, um atrás do outro, com anéis de LED e neon na base."""
    r = 0.13
    z = 0.10 + r
    o = [K.wedge_box("base", W, D, 0.04, 0.0, m["trim"], bevel=0.008)]
    for k, y in enumerate((0.24, 0.64)):
        o += _tank(m, f"tank{k}", 1.76, r, y, z, (-0.55, 0.55), seg=18)
        for sx in (-1, 1):
            o.append(M.torus(f"ring{k}_{sx}", r + 0.004, 0.016, (sx * 0.78, y, z), m["led"], axis="X", seg=18, tube_seg=5))
    o += _saddles(m, (-0.55, 0.55), (0.24, 0.64), r)
    for f, n in ((K.Face((W / 2, D, 0.0), (-W, 0, 0), (0, 0, 0.04)), "f"), (K.Face((-W / 2, 0.0, 0.0), (W, 0, 0), (0, 0, 0.04)), "b")):
        o.append(K.bar_on(f"neon_{n}", f, 0.02, 0.15, 0.98, 0.85, m["neon"], depth=0.012))
    return o


PARTS = [
    {"id": "roofbox_chrome", "name": "Baú de teto cromado", "build": roofbox_chrome, "H": 0.38, "default_color": "prata_marinho",
     "tail": True, "kind": "box"},
    {"id": "roofbox_led", "name": "Baú de teto com LED", "build": roofbox_led, "H": 0.40, "default_color": "preto_ciano",
     "tail": True, "kind": "box"},
    {"id": "roofcyl_chrome", "name": "Cilindro de teto cromado", "build": roofcyl_chrome, "H": 0.44, "default_color": "cromo_ciano",
     "tail": False, "kind": "cylinder"},
    {"id": "roofcyl_twin_led", "name": "Cilindros duplos com LED", "build": roofcyl_twin_led, "H": 0.36, "default_color": "preto_ciano",
     "tail": False, "kind": "cylinder"},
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
        rel = f"accessories/roof_t282/{p['id']}.glb"
        export_glb(os.path.join(OUT, rel), [root] + merged)
        mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
        top = round(mx.z - 0.004, 3)
        entry = {
            "id": p["id"], "name": p["name"], "category": "lighting",
            "model": "res://assets/vehicles/dekotora/" + rel, "mount_point": "SOCKET_andon", "mount_point_left": None,
            "mirror_for_left": False,
            "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
            "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
            "triangles": tris, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
            "materials_used": mats, "materials_available": {}, "customizable": None,
            "preview": f"res://assets/vehicles/dekotora/previews/t282_{p['id']}_day.png",
            "license": LICENSE, "fit_warnings": [f"orçamento de triângulos excedido: {tris}"] if tris > MAX_TRIS else [],
            "tier": "oficina", "style": "deco", "socket": "andon", "fit": "uniform",
            "nominal_w": round(max(size.x, W), 3), "default_color": p["default_color"], "has_sign": False, "sign_cell": -1,
            "captures": CAPS, "pods": 0,
            # 2o nivel (T-215): base = aceita o deque em cima (POR BAIXO); "roofbox" = tipo proprio (combina com qualquer deque)
            "stack": {"kind": "roofbox", "base": True, "top_y": top,
                      "top_rect": [round(mn.x + 0.02, 3), round(mx.x - 0.02, 3), round(-mx.y + 0.04, 3), 0.0]},
            "roofbox": p["kind"], "deck_tail": p["tail"],
        }
        built[p["id"]] = (root, merged, entry)
        log(f"{p['id']:18s} tris={tris:5d} mats={len(mats)} tam=({size.x:.2f} x {size.z:.2f} x {size.y:.2f})")
        for o in merged:
            o.hide_render = True
    return built


def write_catalog(entries):
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    ids = [e["id"] for e in entries]
    by = {e["id"]: e for e in entries}
    out = []
    seen = set()
    for e in data["accessories"]:
        if e["id"] in by:
            out.append(by[e["id"]])
            seen.add(e["id"])
        else:
            out.append(e)
    out += [by[i] for i in ids if i not in seen]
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
            path = os.path.abspath(os.path.join(OUT, "previews", f"t282_{pid}_{tag}.png"))
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            paths.append(path)
        for o in merged:
            o.hide_render = True
    P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t282_sheet.png")), cols=4)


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
    log("OK build_t282_parts:", len(built), "peças")


main()
