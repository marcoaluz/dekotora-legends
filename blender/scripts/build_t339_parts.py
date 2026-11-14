"""Placas do teto da carga (T-339, pedido do Marco: "colocar as placas na carroceria em cima, como tinha antes, no início e
fim da carroceria ... criar algumas placas diferentes e com neon e cores e até luz"). Cinco placas/andons em pé no lugar
novo `cargo_sign` ("Placas do teto da carga"; vai com a CARGA): o jogo põe a placa na FRENTE, ATRÁS ou nas DUAS pontas do
teto do baú (estilo `pos`; `game/scripts/truck/cargo_sign.gd`), pelo encaixe medido de cada caminhão
(`blender/scripts/lib/t339_cargo_sign.py`; só baú fechado).

As placas têm as DUAS faces iguais (o letreiro lê certo de frente e de trás): a da frente aparece para quem vem de frente
e por cima da cabine; a de trás, para quem vem atrás (a câmera da corrida). Letreiro em japonês só como arte do mundo
(atlas `textures/deck_signs.png`, trocável na garagem como nos deques); cor L/R, LED e neon pelo DecoStyle (materiais por
papel, accessories/t211_kit.py).

Convenção (= deque): +Y frente, +X direita, +Z cima, metros; origem = centro da base (no teto da carga). Fundo dos pés
<= 0,36 m (`NOM_D` do encaixe), altura <= 0,62 m, largura 1,10-1,62 m (o jogo só encolhe, nos tetos estreitos).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t339_parts.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/cargo_sign_t339/<id>.glb, catalog.json (entradas), previews/t339_<id>_<day|night>.png e t339_sheet.png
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
LICENSE = "original (gerado por script; desenho nosso, T-339)"
CAPS = "pedido do Marco (T-339, 2026-11-08): placas no início e no fim do teto da carga, como os andons de fábrica antigos"
NOM_D = 0.36              # fundo dos pés (igual ao encaixe)
T = 0.10                  # espessura da caixa da placa
Z0 = 0.14                 # pé da caixa (acima do teto)
MAX_TRIS = 4500


def log(*a):
    print("[t339]", *a)


# ----------------------------------------------------------------------------- partes comuns

def _faces(W, z0, z1, t=T):
    """Faces da caixa da placa: frente (+Y) e trás (-Y) com o eixo u da esquerda para a direita de QUEM OLHA (o letreiro
    lê certo dos dois lados), topo, lado direito e esquerdo."""
    h = z1 - z0
    front = K.Face((W / 2, t / 2, z0), (-W, 0, 0), (0, 0, h))
    back = K.Face((-W / 2, -t / 2, z0), (W, 0, 0), (0, 0, h))
    top = K.Face((-W / 2, -t / 2, z1), (W, 0, 0), (0, t, 0))
    right = K.Face((W / 2, -t / 2, z0), (0, t, 0), (0, 0, h))
    left = K.Face((-W / 2, t / 2, z0), (0, -t, 0), (0, 0, h))
    return front, back, top, right, left


def _panel(m, W, z0, z1, mat=None, name="panel", t=T):
    return M.box(name, (W, t, z1 - z0), (0.0, 0.0, (z0 + z1) / 2), mat or m["body"], bevel=0.012, seg=1)


def _stand(m, xs, z_top, name="stand"):
    """Pés cromados: sapata ao longo do caminhão, coluna até a caixa e duas mãos-francesas (frente e trás)."""
    o = []
    for k, x in enumerate(xs):
        o.append(M.box(f"{name}_foot_{k}", (0.06, NOM_D - 0.02, 0.03), (x, 0.0, 0.015), m["chrome"], bevel=0.008, seg=1))
        h = z_top - 0.03
        o.append(M.cylinder(f"{name}_post_{k}", 0.022, h, (x, 0.0, 0.03 + h / 2), m["chrome"], seg=10))
        for sy in (-1, 1):
            o.append(M.tube(f"{name}_brace_{k}_{sy}", [(x, sy * 0.155, 0.03), (x, sy * 0.035, 0.03 + h * 0.72)], 0.011,
                            m["chrome"], seg=6))
        for sy in (-1, 1):
            o.append(M.cylinder(f"{name}_bolt_{k}_{sy}", 0.012, 0.012, (x, sy * 0.13, 0.036), m["chrome"], seg=6))
    return o


def _both(fn, front, back):
    """Mesma decoração nas duas faces."""
    return fn(front, "f") + fn(back, "b")


def _top_leds(m, top, cols, name="led_top"):
    return [K.led_grid(name, top, 0.03, 0.18, 0.97, 0.82, cols, 1, m["led"], fill=0.72, off=0.004, depth=0.014)]


def _end_caps(m, right, left, name="cap"):
    return [K.bar_on(f"{name}_r", right, 0.0, 0.0, 1.0, 1.0, m["chrome"], off=0.002, depth=0.012),
            K.bar_on(f"{name}_l", left, 0.0, 0.0, 1.0, 1.0, m["chrome"], off=0.002, depth=0.012)]


# ----------------------------------------------------------------------------- as placas

def csign_classic(m):
    """Andon clássico: caixa vermelha com letreiro e moldura cromada, fileira de lâmpadas no topo (como o 銀河丸 de
    fábrica antigo)."""
    W, z1 = 1.10, 0.54
    o = [_panel(m, W, Z0, z1)]
    f, b, top, r, l = _faces(W, Z0, z1)
    o += _both(lambda fc, n: K.sign(f"sign_{n}", fc, 0.05, 0.10, 0.95, 0.90, m, cell=0, frame_mat=m["chrome"], bar=0.03), f, b)
    o += _top_leds(m, top, 14)
    o.append(K.bar_on("rail_top", top, 0.0, 0.0, 1.0, 0.12, m["chrome"], off=0.002, depth=0.01))
    o.append(K.bar_on("rail_top2", top, 0.0, 0.88, 1.0, 1.0, m["chrome"], off=0.002, depth=0.01))
    o += _end_caps(m, r, l)
    o += _stand(m, (-0.40, 0.40), Z0)
    return o


def csign_neon(m):
    """Placa neon: caixa preta, letreiro no meio com moldura de neon, três barras de neon de cada lado e sublinhado."""
    W, z1 = 1.50, 0.54
    o = [_panel(m, W, Z0, z1)]
    f, b, top, r, l = _faces(W, Z0, z1)

    def deco(fc, n):
        out = K.sign(f"sign_{n}", fc, 0.22, 0.14, 0.78, 0.86, m, cell=2, frame_mat=None)
        out += K.frame_on(f"neon_fr_{n}", fc, 0.22, 0.14, 0.78, 0.86, 0.012, 0.04, m["neon"], depth=0.02)
        for k in range(3):
            s0 = 0.04 + k * 0.055
            out.append(K.bar_on(f"bar_l{k}_{n}", fc, s0, 0.18 + k * 0.06, s0 + 0.025, 0.82 - k * 0.06, m["neon"], depth=0.018))
            out.append(K.bar_on(f"bar_r{k}_{n}", fc, 0.935 - k * 0.055, 0.18 + k * 0.06, 0.96 - k * 0.055, 0.82 - k * 0.06,
                                m["neon"], depth=0.018))
        out.append(K.bar_on(f"rim_{n}", fc, 0.0, 0.94, 1.0, 1.0, m["chrome"], depth=0.01))
        out.append(K.bar_on(f"rim_low_{n}", fc, 0.0, 0.0, 1.0, 0.06, m["chrome"], depth=0.01))
        return out
    o += _both(deco, f, b)
    o += _end_caps(m, r, l)
    o += _stand(m, (-0.55, 0.55), Z0)
    return o


def csign_marquee(m):
    """Letreiro de lâmpadas: letreiro cercado por lâmpadas (moldura de cinema), caixa com friso cromado."""
    W, z1 = 1.40, 0.58
    o = [_panel(m, W, Z0, z1)]
    f, b, top, r, l = _faces(W, Z0, z1)

    def deco(fc, n):
        out = K.sign(f"sign_{n}", fc, 0.20, 0.20, 0.80, 0.80, m, cell=5, frame_mat=m["trim"], bar=0.02)
        out.append(K.led_grid(f"bulb_t_{n}", fc, 0.04, 0.86, 0.96, 0.96, 20, 1, m["led"], fill=0.7))
        out.append(K.led_grid(f"bulb_b_{n}", fc, 0.04, 0.04, 0.96, 0.14, 20, 1, m["led"], fill=0.7))
        out.append(K.led_grid(f"bulb_l_{n}", fc, 0.04, 0.18, 0.15, 0.82, 2, 5, m["led"], fill=0.66))
        out.append(K.led_grid(f"bulb_r_{n}", fc, 0.85, 0.18, 0.96, 0.82, 2, 5, m["led"], fill=0.66))
        out += K.frame_on(f"rim_{n}", fc, 0.01, 0.015, 0.99, 0.985, 0.008, 0.015, m["chrome"], depth=0.016)
        return out
    o += _both(deco, f, b)
    o += _end_caps(m, r, l)
    o += _stand(m, (-0.50, 0.50), Z0)
    return o


def csign_triple(m):
    """Placa tripla: letreiro no meio e duas janelas de arte (ondas e flores de cerejeira), fileira de LED em cima e neon
    embaixo."""
    W, z1 = 1.62, 0.52
    o = [_panel(m, W, Z0, z1)]
    f, b, top, r, l = _faces(W, Z0, z1)

    def deco(fc, n):
        out = K.sign(f"sign_{n}", fc, 0.27, 0.16, 0.73, 0.90, m, cell=3, frame_mat=m["chrome"], bar=0.025)
        out.append(K.art_panel(f"art_l_{n}", fc, 0.03, 0.16, 0.235, 0.90, m, 12))
        out.append(K.art_panel(f"art_r_{n}", fc, 0.765, 0.16, 0.97, 0.90, m, 13))
        out += K.frame_on(f"art_fr_l_{n}", fc, 0.03, 0.16, 0.235, 0.90, 0.006, 0.02, m["chrome"], depth=0.018)
        out += K.frame_on(f"art_fr_r_{n}", fc, 0.765, 0.16, 0.97, 0.90, 0.006, 0.02, m["chrome"], depth=0.018)
        out.append(K.bar_on(f"neon_low_{n}", fc, 0.03, 0.04, 0.97, 0.10, m["neon"], depth=0.02))
        return out
    o += _both(deco, f, b)
    o += _top_leds(m, top, 24)
    o += _end_caps(m, r, l)
    o += _stand(m, (-0.62, 0.0, 0.62), Z0)
    return o


def csign_arch(m):
    """Andon em arco: caixa com o topo em arco e tubo de neon acompanhando o arco, letreiro e asas cromadas nas pontas."""
    W, zr, za = 1.24, 0.50, 0.62            # largura, topo reto das pontas, topo do arco
    n_arc = 12
    pts = [(-W / 2, Z0), (W / 2, Z0), (W / 2, zr)]
    for i in range(1, n_arc):
        x = W / 2 - W * i / n_arc
        pts.append((x, zr + (za - zr) * math.sin(math.pi * i / n_arc)))
    pts.append((-W / 2, zr))
    o = [M.plane_extrude("panel", pts, T, (0.0, 0.0, 0.0), m["body"], plane="XZ", bevel=0.008)]
    f, b, top, r, l = _faces(W, Z0, zr)

    def deco(fc, n):
        out = K.sign(f"sign_{n}", fc, 0.16, 0.10, 0.84, 0.86, m, cell=9, frame_mat=m["chrome"], bar=0.025)
        out.append(K.bar_on(f"neon_low_{n}", fc, 0.04, 0.03, 0.96, 0.07, m["neon"], depth=0.018))
        return out
    o += _both(deco, f, b)
    for sy in (-1, 1):                     # neon acompanhando o arco, nas duas faces
        y = sy * (T / 2 + 0.018)
        arc = [(W / 2 - 0.05, y, zr - 0.02)]
        for i in range(1, n_arc):
            x = W / 2 - W * i / n_arc
            arc.append((x * 0.92, y, zr - 0.035 + (za - zr) * math.sin(math.pi * i / n_arc)))
        arc.append((-W / 2 + 0.05, y, zr - 0.02))
        o.append(M.tube(f"neon_arc_{sy}", arc, 0.016, m["neon"], seg=6))
    for sx in (-1, 1):                     # asas (aletas) cromadas nas pontas
        wing = [(0.0, 0.0), (0.18, 0.06), (0.18, 0.20), (0.0, 0.32)] if sx > 0 else [(0.0, 0.32), (-0.18, 0.20), (-0.18, 0.06), (0.0, 0.0)]
        o.append(M.plane_extrude(f"wing_{sx}", wing, 0.05, (sx * W / 2, 0.0, Z0 + 0.03), m["trim"], plane="XZ", bevel=0.006))
        o.append(M.box(f"wing_rim_{sx}", (0.02, 0.06, 0.34), (sx * (W / 2 + 0.005), 0.0, Z0 + 0.19), m["chrome"], bevel=0.005, seg=1))
    o += _stand(m, (-0.42, 0.42), Z0)
    return o


PARTS = [
    # T-386 (decisão 3 do Marco: aumentar): no jogo a placa clássica cresce na frente (largura e altura, CargoSign.scale_for)
    # até perto da família; a espessura fica (a caixa do encaixe tem 0,36 m de fundo e 0,70 m de altura)
    {"id": "csign_classic", "name": "Andon clássico", "build": csign_classic, "default_color": "vermelho_amarelo", "sign_cell": 0,
     "sign_grow": 1.25},
    {"id": "csign_neon", "name": "Placa neon", "build": csign_neon, "default_color": "preto_rosa", "sign_cell": 2},
    {"id": "csign_marquee", "name": "Letreiro de lâmpadas", "build": csign_marquee, "default_color": "dourado_ambar", "sign_cell": 5},
    {"id": "csign_triple", "name": "Placa tripla com artes", "build": csign_triple, "default_color": "azul_cromo", "sign_cell": 3},
    {"id": "csign_arch", "name": "Andon em arco", "build": csign_arch, "default_color": "roxo_rosa", "sign_cell": 9},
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
        rel = f"accessories/cargo_sign_t339/{p['id']}.glb"
        export_glb(os.path.join(OUT, rel), [root] + merged)
        mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
        entry = {
            "id": p["id"], "name": p["name"], "category": "lighting",
            "model": "res://assets/vehicles/dekotora/" + rel, "mount_point": "SOCKET_cargo_sign", "mount_point_left": None,
            "mirror_for_left": False,
            "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
            "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
            "triangles": tris, "compatibility": ["baú fechado (teto da carga, frente e trás: truck/sockets/*.json cargo_sign)"],
            "materials_used": mats, "materials_available": {}, "customizable": None,
            "preview": f"res://assets/vehicles/dekotora/previews/t339_{p['id']}_day.png",
            "license": LICENSE, "fit_warnings": [f"orçamento de triângulos excedido: {tris}"] if tris > MAX_TRIS else [],
            "tier": "oficina", "style": "deco", "socket": "cargo_sign", "fit": "cargo_sign",
            "nominal_w": round(size.x, 3), "default_color": p["default_color"], "has_sign": True, "sign_cell": p["sign_cell"],
            "captures": CAPS, "pods": 0, "stack": None, "broken_tilt": [0.0, 6.0],
        }
        if "sign_grow" in p:
            entry["sign_grow"] = p["sign_grow"]
        built[p["id"]] = (root, merged, entry)
        log(f"{p['id']:16s} tris={tris:5d} mats={len(mats)} tam=({size.x:.2f} x {size.z:.2f} x {size.y:.2f})")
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
            a, el = math.radians(-28), math.radians(14)
            co.location = c + Vector((math.sin(a) * math.cos(el), math.cos(a) * math.cos(el), math.sin(el))) * dist
            co.rotation_euler = (c - co.location).to_track_quat("-Z", "Y").to_euler()
            path = os.path.abspath(os.path.join(OUT, "previews", f"t339_{pid}_{tag}.png"))
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            paths.append(path)
        for o in merged:
            o.hide_render = True
    P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t339_sheet.png")), cols=4)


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
    log("OK build_t339_parts:", len(built), "peças")


main()
