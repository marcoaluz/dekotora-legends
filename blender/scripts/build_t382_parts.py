"""Tetos raros (T-382): torii, leque (sensu) e pagode no encaixe do deque frontal ("andon").

Geometria em accessories/roof_t382.py (convencao do deque: +Y frente, origem = encaixe, base atras no centro). O jogo
assenta como um deque (SocketSeat: escala pela largura do teto, inclinacao, assento/saia; DeckTail nas HAYATE) e anima as
luzes pelo modo de assinatura da peca (catalogo "light_anim"; fase na UV.x: LightPatterns.signature_k).
Dano: igual as outras pecas da oficina ("style": "deco": amassada = cromo vira aco e inclina; quebrada = torta e apagada).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t382_parts.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/roof_t382/<id>.glb, catalog.json (entradas), previews/t382_<id>_<day|night>.png e
  previews/t382_sheet.png (4 angulos x dia/noite de cada peca, so a peca; os angulos extras ficam em
  builds/previews_t382/, fora do Git). Deterministico.
Orcamento: <= 4.500 triangulos por peca (MAX_TRIS; acima disso o script falha).
"""
import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import roof_t382, t211_kit as K  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
ATLAS = OUT + "/textures/deck_signs.png"
LICENSE = "original (gerado por script; desenho nosso, T-382)"
CAPS = "pedido do Marco (T-382, 2026-11-13): tetos raros torii, leque e pagode"
MAX_TRIS = 4500
EXTRA = "builds/previews_t382"            # angulos extras da folha (fora do jogo)
PARTS = roof_t382.PARTS


def log(*a):
    print("[t382]", *a)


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
        if tris > MAX_TRIS:
            raise SystemExit(f"[t382] {p['id']}: {tris} triangulos (orcamento {MAX_TRIS})")
        merged = M.join_by_material(objs, prefix=p["id"] + "_")
        root = bpy.data.objects.new(p["id"], None)
        bpy.context.scene.collection.objects.link(root)
        for o in merged:
            o.parent = root
        mn, mx = M.bounds(merged)
        size = mx - mn
        rel = f"accessories/roof_t382/{p['id']}.glb"
        export_glb(os.path.join(OUT, rel), [root] + merged)
        mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
        entry = {
            "id": p["id"], "name": p["name"], "category": "lighting",
            "model": "res://assets/vehicles/dekotora/" + rel, "mount_point": "SOCKET_andon", "mount_point_left": None,
            "mirror_for_left": False,
            "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
            "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
            "triangles": tris, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
            "materials_used": mats, "materials_available": {}, "customizable": None,
            "preview": f"res://assets/vehicles/dekotora/previews/t382_{p['id']}_day.png",
            "license": LICENSE, "fit_warnings": [],
            "tier": "oficina", "style": "deco", "socket": "andon", "fit": "uniform",
            "nominal_w": round(max(size.x, roof_t382.W), 3), "default_color": p["default_color"],
            "has_sign": p["has_sign"], "sign_cell": p["sign_cell"], "captures": CAPS, "pods": 0,
            "stack": None,                       # nada em cima nem embaixo (2o nivel do deque e segunda parte do teto: nao)
            "light_anim": p["light_anim"],       # T-382: animacao propria das luzes (LightPatterns.SIGNATURES)
            "rare": True,                        # T-382: familia propria (PartFit.socket_parts deixa fora das tabelas do deque)
        }
        built[p["id"]] = (root, merged, entry)
        log(f"{p['id']:14s} tris={tris:5d} mats={len(mats)} tam=({size.x:.2f} x {size.z:.2f} x {size.y:.2f}) {mats}")
        for o in merged:
            o.hide_render = True
    return built


def write_catalog(entries):
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    by = {e["id"]: e for e in entries}
    out, seen = [], set()
    for e in data["accessories"]:
        if e["id"] in by:
            out.append(by[e["id"]])
            seen.add(e["id"])
        else:
            out.append(e)
    out += [by[e["id"]] for e in entries if e["id"] not in seen]
    data["accessories"] = out
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    log("catálogo:", path, len(out), "peças")


VIEWS = [("q34", -36, 20), ("frente", 0, 8), ("lado", -90, 6), ("tras34", -150, 24)]


def previews(built):
    from lib import preview as P
    sc = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
    sc.render.film_transparent = False
    sc.render.resolution_x, sc.render.resolution_y = 480, 360
    sc.view_settings.view_transform = "Standard"
    P._setup_world()
    lights = [P._light("key", "AREA", (8, 10, 12), 4200, (1.0, 0.95, 0.9), 6),
              P._light("rim", "AREA", (-9, -14, 8), 3000, (0.55, 0.65, 1.0), 6),
              P._light("fill", "AREA", (-8, 18, 4), 1400, (0.8, 0.85, 1.0), 6)]
    cam = bpy.data.cameras.new("cam")
    cam.lens = 50
    co = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    sheet = []
    for pid, (root, merged, entry) in built.items():
        for o in merged:
            o.hide_render = False
        mn, mx = M.bounds(merged)
        c = (mn + mx) / 2
        dist = max((mx - mn).length * 1.55, 1.6)
        for tag, night in (("day", False), ("night", True)):
            k = 0.08 if night else 1.0
            for ob, e in zip(lights, (4200, 3000, 1400)):
                ob.data.energy = e * k
            bg = sc.world.node_tree.nodes.get("Background")
            if bg:
                bg.inputs["Strength"].default_value = 0.15 if night else 2.0
            for vname, az, el in VIEWS:
                a, e2 = math.radians(az), math.radians(el)
                # azimute 0 = olhando a frente da peca (a camera em +Y)
                co.location = c + Vector((math.sin(a) * math.cos(e2), math.cos(a) * math.cos(e2), math.sin(e2))) * dist
                co.rotation_euler = (c - co.location).to_track_quat("-Z", "Y").to_euler()
                name = f"t382_{pid}_{tag}.png" if vname == "q34" else f"t382_{pid}_{vname}_{tag}.png"
                # (so a 3/4 entra no jogo como previa; os outros angulos vao para builds/, fora do Git e do APK)
                path = os.path.abspath(os.path.join(OUT, "previews", name) if vname == "q34" else os.path.join(EXTRA, name))
                os.makedirs(os.path.dirname(path), exist_ok=True)
                sc.render.filepath = path
                bpy.ops.render.render(write_still=True)
                sheet.append(path)
        for o in merged:
            o.hide_render = True
    P.contact_sheet(sheet, os.path.abspath(os.path.join(OUT, "previews", "t382_sheet.png")), cols=4)
    log("folha:", os.path.join(OUT, "previews", "t382_sheet.png"))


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
    log("OK build_t382_parts:", len(built), "peças")


main()
