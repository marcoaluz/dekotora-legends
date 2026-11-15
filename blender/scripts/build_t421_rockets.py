"""T-421: barras esticáveis do encaixe Foguete dos chefes (rocket_ryu_daichi, rocket_deco_renji), feitas à mão
(accessories/rocket_t421.py, kit da T-399), no formato das da T-231: HEAD_/MID_/TAIL_, o jogo repete o módulo do meio
pelo comprimento da carga (StripFit "stretch"). Exclusivas (catálogo "boss_t421" = dono, "rare": true).

Uso (raiz do projeto):
    blender -b --factory-startup -P blender/scripts/build_t421_rockets.py [-- --no-preview]
Gera accessories/rocket_t421/<id>.glb, entradas do catalog.json, previews/t421_<id>_day.png e a folha
docs/capturas_t421/t421_blender_barras.png. Determinístico.
"""
import json
import os
import sys

import bmesh
import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import rocket_t421 as R, t211_kit as K, t399_kit as X  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
FOLDER = "accessories/rocket_t421"
SHEETS = "docs/capturas_t421"
TMP = "blender/renders/t421/tmp"
LONGEST_BOX = 10.6                           # m (como a T-231): conta de triângulos no baú mais comprido, 2 lados
MAX_TRIS = 9000
LICENSE = "original (gerado por script; desenho nosso, T-421)"
CAPS = "pedido do Marco (T-421, 2026-11-15): barra do encaixe Foguete de cada chefe (tubo/calha que estica no teto)"
PARTS = [
    {"id": "rocket_ryu_daichi", "name": "Barra de foguete do dragão", "build": R.rocket_ryu_daichi,
     "owner": "boss_oyabun", "color": "preto_vermelho", "preview": ("#15171c", "#15171c", "#ff2d4a", "#ff2d4a")},
    {"id": "rocket_deco_renji", "name": "Barra de foguete art déco", "build": R.rocket_deco_renji,
     "owner": "boss_suit", "color": "preto_ciano", "preview": ("#15171c", "#15171c", "#3dff7a", "#21e6ff")},
]


def log(*a):
    print("[t421r]", *a, flush=True)


def _group(o):
    for g in ("HEAD", "MID", "TAIL"):
        if o.name.startswith(g + "_"):
            return g
    return ""


def _drop_module_ends(objs, y0, y1):
    """Tampas das peças contínuas do módulo do meio encostam na do módulo vizinho: apagadas (como a T-231)."""
    for o in objs:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        dead = [f for f in bm.faces if abs(f.normal.y) > 0.99 and (all(abs(v.co.y - y0) < 0.002 for v in f.verts) or
                                                                   all(abs(v.co.y - y1) < 0.002 for v in f.verts))]
        if dead:
            bmesh.ops.delete(bm, geom=dead, context="FACES")
        bm.to_mesh(o.data)
        bm.free()
        o.data.update()


def export_glb(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_image_format="NONE")


def build(p, m):
    objs = p["build"](m)
    M.apply_transforms(objs)
    for o in objs:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    _drop_module_ends([o for o in objs if _group(o) == "MID"], R.HEAD, R.HEAD + R.MOD)
    M.smooth(objs, 35.0)
    merged = []
    groups = {g: [o for o in objs if _group(o) == g] for g in ("HEAD", "MID", "TAIL")}   # (antes de juntar)
    for g, grp in groups.items():
        if grp:
            merged += M.join_by_material(grp, prefix=f"{p['id']}_{g}_")
    for o in merged:                             # sem triângulo degenerado (MeshAudit do jogo)
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bad = [f for f in bm.faces if f.calc_area() < 2e-8]
        if bad:
            bmesh.ops.delete(bm, geom=bad, context="FACES")
        bm.to_mesh(o.data)
        bm.free()
        o.data.update()
    root = bpy.data.objects.new(p["id"], None)
    bpy.context.scene.collection.objects.link(root)
    for o in merged:
        o.parent = root
    rel = f"{FOLDER}/{p['id']}.glb"
    export_glb(os.path.join(OUT, rel), [root] + merged)
    mn, mx = M.bounds(merged)
    tg = {g: M.count_tris([o for o in merged if f"_{g}_" in o.name]) for g in ("HEAD", "MID", "TAIL")}
    mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
    n_long = max(1, round((LONGEST_BOX - R.HEAD - R.TAIL) / R.MOD))
    worst = 2 * (tg["HEAD"] + tg["TAIL"] + n_long * tg["MID"])
    size = mx - mn
    e = {"id": p["id"], "name": p["name"], "category": "lighting", "model": "res://assets/vehicles/dekotora/" + rel,
         "mount_point": "SOCKET_rocket_r", "mount_point_left": "SOCKET_rocket_l", "mirror_for_left": True,
         "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
         "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
         "triangles": worst, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
         "materials_used": mats, "materials_available": {}, "customizable": None,
         "preview": f"res://assets/vehicles/dekotora/previews/t421_{p['id']}_day.png", "license": LICENSE,
         "fit_warnings": [f"orçamento de triângulos excedido: {worst}"] if worst > MAX_TRIS else [],
         "tier": "oficina", "style": "deco", "socket": "rocket_r", "socket_left": "rocket_l", "fit": "stretch",
         "nominal_w": R.BAND, "default_color": p["color"], "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0,
         "stack": None, "stretch": {"head": R.HEAD, "mid": R.MOD, "tail": R.TAIL}, "module_tris": tg, "min_scale": 0.7,
         "max_scale": 1.65, "wide_k": 1.1, "broken_tilt": [0.0, 5.0], "rare": True, "boss_t421": p["owner"], "alt_of": ""}
    log(f"{p['id']:20s} cabeça/meio/ponta={tg['HEAD']}/{tg['MID']}/{tg['TAIL']} pior (2 lados, {LONGEST_BOX} m)={worst} "
        f"tam=({size.x:.3f} x {size.z:.3f} x {size.y:.3f}) {mats}")
    return root, merged, e


def write_catalog(entries):
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    by = {e["id"]: e for e in entries}
    acc = data["accessories"]
    for i, x in enumerate(acc):
        if x["id"] in by:
            acc[i] = by.pop(x["id"])
    acc += list(by.values())
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)


def previews(built, m):
    from lib.part_preview import setup_render, set_night, shoot
    from lib import preview as P
    co, lights = setup_render((480, 360))
    for b in built:
        for o in b[1]:
            o.hide_render = True
    paths = []
    for root, objs, e, p in built:
        K.recolor(m, *p["preview"])
        for o in objs:
            o.hide_render = False
        mn, mx = M.bounds(objs)
        for vi, (az, el, dist, ctr) in enumerate(((300, 22, 1.3, (R.CX, 1.1, 0.08)), (60, 18, 1.0, (R.CX, 0.05, 0.08)),
                                                  (90, 8, 3.2, None))):
            for tag, night in (("dia", False), ("noite", True)):
                set_night(lights, night)
                c = ctr if ctr else (mn + mx) / 2
                if vi == 0 and not night:
                    path = os.path.join(OUT, "previews", f"t421_{p['id']}_day.png")
                else:
                    path = os.path.join(TMP, f"prev_{p['id']}_{vi}_{tag}.png")
                path = os.path.abspath(path)
                os.makedirs(os.path.dirname(path), exist_ok=True)
                shoot(co, c, az, el, dist, path)
                paths.append(path)
        for o in objs:
            o.hide_render = True
    set_night(lights, False)
    os.makedirs(SHEETS, exist_ok=True)
    out = os.path.abspath(os.path.join(SHEETS, "t421_blender_barras.png"))
    P.contact_sheet(paths, out, cols=2)
    log("folha:", out)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    scene.reset_scene()
    m = X.materials(None)
    m["lamp_tail"] = K._mat("lamp_tail", "#ff2a2a", 0.0, 0.4, 2.5)
    built = []
    for p in PARTS:
        root, objs, e = build(p, m)
        built.append((root, objs, e, p))
    write_catalog([b[2] for b in built])
    if "--no-preview" not in argv:
        previews(built, m)
    log("OK build_t421_rockets:", len(built), "barras")


main()
