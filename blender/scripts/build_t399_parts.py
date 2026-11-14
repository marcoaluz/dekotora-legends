"""Pecas exclusivas dos dois ultimos chefes (T-399, lote 1): Daichi Shirogane (`boss_oyabun`, dragao) e Renji Kuroda
(`boss_suit`, art deco noir). Geometria em accessories/boss_daichi_t399.py e accessories/boss_renji_t399.py (kit comum
accessories/t399_kit.py). Cada peca segue a convencao e o encaixe medido da familia dela (calota, grade japonesa,
para-choque de 3 faixas, traseiro, viseira, saia montada pelo jogo, escapamento, deque, segunda parte do teto); o neon de
chao e feito pelo jogo (UnderglowFit, desenhos "uroko" e "deco"): aqui so a entrada do catalogo.
Todas: "style": "deco" (cor L/R, dano igual as da oficina), "rare": true (familia propria: fora das tabelas/lotes das
familias, como os tetos da T-382) e "boss_t399" = id do rival dono.

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t399_parts.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/boss_t399/<id>.glb, catalog.json (entradas), previews/t399_<id>_day.png (so a 3/4 de dia entra no jogo)
  e, fora do jogo: builds/previews_t399/ (noite e outros angulos) e docs/capturas_t399/t399_blender_<chefe>.png.
Deterministico. Orcamento: <= 4.500 triangulos no pior caso (6 calotas, 2 escapamentos; MAX_TRIS).
"""
import argparse
import json
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import boss_daichi_t399 as DA, boss_renji_t399 as RE, t211_kit as K, t399_kit as X  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
ATLAS = OUT + "/textures/deck_signs.png"
FOLDER = "accessories/boss_t399"
LICENSE = "original (gerado por script; desenho nosso, T-399)"
CAPS = "pedido do Marco (T-399, 2026-11-14): pecas exclusivas dos chefes Daichi Shirogane e Renji Kuroda"
MAX_TRIS = 4500
EXTRA = "builds/previews_t399"
SHEETS = "docs/capturas_t399"
PARTS = DA.PARTS + RE.PARTS
GROUPS = ("TOP", "MID", "BOT", "CEN")
MAT_KEY = {"deco_body": "body", "deco_trim": "trim", "deco_led": "led", "deco_neon": "neon", "chrome": "chrome",
           "paint_gold": "gold", "lamp_ice": "ice"}
SOCKETS = os.path.join(OUT, "truck", "sockets")
UG_TRIS = {"uroko": 1400, "deco": 1300}       # pior caso (2 lados, caminhao mais comprido); medido no jogo pelo teste


def log(*a):
    print("[t399]", *a)


def export_glb(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_image_format="NONE")


def _group(o):
    for g in GROUPS:
        if o.name.startswith(g + "_"):
            return g
    return ""


def _common(p, rel, tris, mats, size=None, mn=None, mx=None):
    e = {"id": p["id"], "name": p["name"], "category": "sides", "model": "res://assets/vehicles/dekotora/" + rel}
    if size is not None:
        e["dimensions_m"] = {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)}
        e["bounds_godot"] = [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]]
    e.update({"triangles": tris, "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
              "materials_used": mats, "materials_available": {}, "customizable": None,
              "preview": f"res://assets/vehicles/dekotora/previews/t399_{p['id']}_day.png", "license": LICENSE,
              "fit_warnings": [], "tier": "oficina", "style": "deco", "default_color": p["default_color"],
              "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0, "stack": None,
              "rare": True, "boss_t399": p["owner"]})
    return e


def entry_for(p, rel, size, mn, mx, tris, tris_g, mats):
    k = p["kind"]
    worst = tris * (6 if k == "wheel" else 2 if k == "stack" else 1)
    e = _common(p, rel, worst, mats, size, mn, mx)
    if worst > MAX_TRIS:
        e["fit_warnings"] = [f"orçamento de triângulos excedido: {worst} > {MAX_TRIS}"]
    sock = {"wheel": None, "grille": "grille", "front": "front_bumper", "rear": "rear_bumper", "visor": "visor",
            "stack": "exhaust_stacks_r", "deck": "andon", "crown": "andon", "roofbox": "andon"}[k]
    if k == "wheel":
        e.update({"mount_point": "MOUNT_WHEEL_FRONT_FACE_R", "mount_point_left": "MOUNT_WHEEL_FRONT_FACE_L",
                  "mirror_for_left": True, "socket": "hubcaps", "fit": "wheel", "nominal_w": 1.0, "wheel_r": 0.52,
                  "broken_tilt": [0.0, 0.0]})
    else:
        e.update({"mount_point": "SOCKET_" + sock, "mount_point_left": None, "mirror_for_left": False, "socket": sock})
    if k == "grille":
        e.update({"category": "front", "fit": "grille", "nominal": [1.3, 0.8, 0.09], "nominal_w": 1.3, "broken_tilt": [2.0, 5.0]})
    elif k == "front":
        e.update({"category": "front", "fit": "bumper", "nominal_w": 2.3, "vfit": dict(p["vfit"]), "broken_tilt": [2.0, 4.0],
                  "module_tris": {g: tris_g.get(g, 0) for g in GROUPS + ("HEAD", "TAIL")}})
    elif k == "rear":
        e.update({"category": "rear", "fit": "uniform", "nominal_w": 2.4})
    elif k == "visor":
        e.update({"category": "front", "fit": "uniform", "nominal_w": 2.1})
    elif k == "stack":
        e.update({"mount_point_left": "SOCKET_exhaust_stacks_l", "mirror_for_left": True, "socket_left": "exhaust_stacks_l",
                  "fit": "stack", "nominal": [0.3, 2.85, 0.18], "nominal_w": 0.3, "broken_tilt": [2.0, 5.0]})
    elif k in ("deck", "crown", "roofbox"):
        e.update({"category": "lighting", "fit": "uniform", "nominal_w": round(max(size.x, 2.10 if k != "roofbox" else size.x), 3)})
        if p.get("stack"):
            e["stack"] = dict(p["stack"])
        if k == "roofbox":
            e["roofbox"] = p["roofbox"]
            e["deck_tail"] = bool(p.get("deck_tail", False))
    if p.get("light_anim"):
        e["light_anim"] = p["light_anim"]
    return e


def build_model(p, m):
    objs = [o for o in p["build"](m)]
    empties = [o for o in objs if o.type == "EMPTY"]
    meshes = [o for o in objs if o.type == "MESH"]
    M.apply_transforms(meshes)
    for o in meshes:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    M.smooth(meshes, 35.0)
    groups = {}
    for o in meshes:
        groups.setdefault(_group(o), []).append(o)
    merged = []
    for g in sorted(groups):
        merged += M.join_by_material(groups[g], prefix=f"{p['id']}_{g}_" if g else p["id"] + "_")
    root = bpy.data.objects.new(p["id"], None)
    bpy.context.scene.collection.objects.link(root)
    for o in merged + empties:
        o.parent = root
    mn, mx = M.bounds(merged)
    rel = f"{FOLDER}/{p['id']}.glb"
    export_glb(os.path.join(OUT, rel), [root] + merged + empties)
    tris_g = {g: M.count_tris([o for o in merged if f"_{g}_" in o.name]) for g in GROUPS}
    mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
    return root, merged, rel, mn, mx, M.count_tris(merged), tris_g, mats


def mounted_skirt_size():
    """Maior saia montada (um lado) nos caminhoes jogaveis (como build_t265_parts.mounted_size)."""
    x = y = z = 0.0
    for f in sorted(os.listdir(SOCKETS)) if os.path.isdir(SOCKETS) else []:
        if not f.endswith(".json") or f.endswith(".surf.json"):
            continue
        with open(os.path.join(SOCKETS, f), encoding="utf-8") as fh:
            d = json.load(fh)
        s = d.get("sockets", {}).get("side_skirts_r")
        if d.get("body") == "carreta" or not s or s.get("fit") != "skirt" or not s.get("runs"):
            continue
        x = max(x, float(s.get("depth", 0.0)))
        y = max(y, float(s.get("height", 0.0)))
        z = max(z, max(r[1] for r in s["runs"]) - min(r[0] for r in s["runs"]))
    return (round(x, 3), round(y, 3), round(z, 3)) if z > 0 else (0.10, 1.08, 10.95)


def build_skirt(p, m):
    """Enfeites MOTIF_<forma> + amostras MAT_<material> (o jogo monta a saia: SkirtFit), como build_t265_parts."""
    sk = p["skirt"]
    mats = {sk.get("trim", "chrome")}
    if sk.get("panel", True):
        mats.add(sk.get("body", "deco_body"))
    for r in sk.get("rows", []):
        mats.add(r.get("m", "deco_neon"))
    mats = sorted(mats)
    objs = [fn(m, "MOTIF_" + key) for key, fn in sorted(p["motifs"].items())]
    for mat in mats:
        objs.append(K.mesh_from("MAT_" + mat, [(0.0, 0.0, 0.0), (0.0, 0.01, 0.0), (0.0, 0.0, 0.01)], [(0, 1, 2)], m[MAT_KEY[mat]]))
    M.apply_transforms(objs)
    for o in objs:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    root = bpy.data.objects.new(p["id"], None)
    bpy.context.scene.collection.objects.link(root)
    for o in objs:
        o.parent = root
    rel = f"{FOLDER}/{p['id']}.glb"
    export_glb(os.path.join(OUT, rel), [root] + objs)
    motif_tris = {o.name[6:]: M.count_tris([o]) for o in objs if o.name.startswith("MOTIF_")}
    for o in [root] + objs:
        bpy.data.objects.remove(o)
    sx, sy, sz = mounted_skirt_size()
    e = _common(p, rel, 0, mats)
    e.update({"mount_point": "SOCKET_side_skirts_r", "mount_point_left": "SOCKET_side_skirts_l", "mirror_for_left": True,
              "dimensions_m": {"x": sx, "y": sy, "z": sz}, "bounds_godot": [[-sx, -sy, -sz], [0.0, 0.0, 0.0]],
              "triangles_lod": 0, "lod_m": 35.0, "preview": "",
              "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json; montada no jogo, SkirtFit)"],
              "socket": "side_skirts_r", "socket_left": "side_skirts_l", "fit": "skirt", "motif_tris": motif_tris,
              "skirt": p["skirt"], "broken_tilt": [0.0, 2.0]})
    return e


def underglow_entry(p):
    e = _common(p, "accessories/fender_t272/fender_mats.glb", UG_TRIS[p["ug_kind"]], [])
    e.update({"mount_point": "SOCKET_side_skirts_r", "mount_point_left": "SOCKET_side_skirts_l", "mirror_for_left": True,
              "socket": "side_skirts_r", "socket_left": "side_skirts_l", "fit": "underglow", "underglow": {"kind": p["ug_kind"]},
              "dimensions_m": {"x": 1.3, "y": 0.43, "z": 11.23}, "preview": "",
              "materials_used": ["chrome", "deco_neon", "glow_floor_ug"] if p["ug_kind"] == "deco" else
              ["deco_neon", "glow_floor_ug", "paint_gold"],
              "compatibility": ["todos (entre as rodas, pela medida de cada caminhão: side_skirts_r/l; UnderglowFit)"],
              "broken_tilt": [0.0, 0.0], "fade_end": 120.0})
    return e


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


VIEW = {"wheel": (60, 8, 1.7), "grille": (335, 10, 2.8), "front": (330, 18, 4.2), "rear": (160, 16, 4.2), "visor": (330, 25, 3.4),
        "stack": (60, 12, 4.6), "deck": (325, 22, 4.0), "crown": (325, 16, 4.9), "roofbox": (325, 28, 3.6)}


PREVIEW_COLORS = {  # cor de fabrica de cada chefe na previa do Blender (no jogo quem troca e o DecoStyle)
    "boss_oyabun": ("#15171c", "#15171c", "#ff2d4a", "#ff2d4a"),      # preto_vermelho
    "boss_suit": ("#15171c", "#15171c", "#3dff7a", "#21e6ff"),        # preto_ciano
}


def previews(built, m):
    from lib.part_preview import setup_render, set_night, shoot
    from lib import preview as P
    co, lights = setup_render((480, 360))
    for b in built.values():
        for o in b[1]:
            o.hide_render = True
    sheets = {}
    for pid, (root, objs, e, p) in built.items():
        K.recolor(m, *PREVIEW_COLORS[p["owner"]])
        for o in objs:
            o.hide_render = False
        mn, mx = M.bounds(objs)
        az, el, dist = VIEW[p["kind"]]
        for tag, night in (("day", False), ("night", True)):
            set_night(lights, night)
            path = os.path.abspath(os.path.join(OUT, "previews", f"t399_{pid}_{tag}.png") if tag == "day"
                                   else os.path.join(EXTRA, f"t399_{pid}_{tag}.png"))
            os.makedirs(os.path.dirname(path), exist_ok=True)
            shoot(co, (mn + mx) / 2, az, el, dist, path)
            sheets.setdefault(p["owner"], []).append(path)
        for o in objs:
            o.hide_render = True
    set_night(lights, False)
    os.makedirs(SHEETS, exist_ok=True)
    for owner, paths in sheets.items():
        nm = {"boss_oyabun": "daichi", "boss_suit": "renji"}[owner]
        P.contact_sheet(paths, os.path.abspath(os.path.join(SHEETS, f"t399_blender_{nm}.png")), cols=4)
        log("folha:", os.path.join(SHEETS, f"t399_blender_{nm}.png"))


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
    m = X.materials(atlas)
    todo = [p for p in PARTS if not args.only or p["id"] in args.only.split(",")]
    built, entries = {}, []
    for p in todo:
        if p["kind"] == "skirt":
            e = build_skirt(p, m)
            log(f"{p['id']:22s} saia: enfeites {e['motif_tris']} mats {e['materials_used']}")
        elif p["kind"] == "underglow":
            e = underglow_entry(p)
            log(f"{p['id']:22s} neon de chão (jogo): desenho {p['ug_kind']}")
        else:
            root, objs, rel, mn, mx, tris, tg, mats = build_model(p, m)
            e = entry_for(p, rel, mx - mn, mn, mx, tris, tg, mats)
            built[p["id"]] = (root, objs, e, p)
            s = mx - mn
            log(f"{p['id']:22s} tris={tris:5d} pior={e['triangles']:5d} tam=({s.x:.2f} x {s.z:.2f} x {s.y:.2f}) {mats} "
                + "; ".join(e["fit_warnings"]))
        entries.append(e)
    write_catalog(entries)
    if not args.no_preview and built:
        previews(built, m)
    bad = [e["id"] for e in entries if e.get("fit_warnings")]
    log("OK build_t399_parts:", len(entries), "peças", ("; AVISOS: " + ", ".join(bad)) if bad else "")


main()
