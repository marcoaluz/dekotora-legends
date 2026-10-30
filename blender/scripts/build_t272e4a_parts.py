"""Peças da FRENTE da T-272 etapa 4a (docx do Marco, imagens 4, 5 e 6; decisões P13, P14 e P15):
grades por família de cabine, extensões do para-choque, faróis auxiliares, frisos frontais e o LED opcional dos
retrovisores (desenhos em `accessories/front_t272.py`).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t272e4a_parts.py -- [--only id1,id2] [--no-preview]
      [--tris ARQ.json]

Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/front_t272/<id>.glb        grades (fit "grille") e as amostras/enfeites da extensão, dos faróis e dos frisos
                                         (fit "lip"/"aux"/"trim": a forma é feita no jogo pela medida, front_fit.gd)
  accessories/mirror_t233/<id>_led.glb   LEDs de cada haste de retrovisor (a haste aprovada não muda)
  catalog.json                           entradas novas/refeitas + `led_option` nas 6 hastes
  previews/t272_<id>_{day,night}.png     grades e faróis
`--tris`: JSON {id: triângulos} medido no jogo (`tools_dev/probe_front_t272.gd -- --tris=ARQ`), pior caso de cada peça
montada (a forma depende do caminhão). Sem ele fica a estimativa do .glb.
Determinístico. Encaixes: `build_sockets.py` (grade HAYATE, frisos, frente do para-choque).
"""
import argparse
import json
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import front_t272 as F, t234_kit as Z  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
ATLAS = OUT + "/textures/deck_signs.png"
MAX_TRIS = 4500
LED_PRICE = 4000                     # ¥ (PROPOSTA): ligar o LED de uma haste de retrovisor já comprada
LICENSE = "original (gerado por script; desenho nosso, T-272 etapa 4a)"
SOCKET = {"grille": "grille", "lip": "front_lip", "aux": "aux_lights", "trim": "front_trim"}
# tamanho nominal (para o catálogo; a peça montada depende do caminhão)
NOMINAL_DIM = {"lip": (2.5, 0.2, 0.25), "aux": (1.7, 0.25, 0.25), "trim": (2.3, 0.25, 0.03)}


def log(*a):
    print("[t272e4a]", *a)


def export_glb(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_image_format="NONE")


def _finish(objs):
    M.apply_transforms(objs)
    for o in objs:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    M.smooth(objs, 35.0)


def build_grille(p, m):
    objs = [o for o in p["build"](m) if o.type == "MESH"]
    _finish(objs)
    cen = [o for o in objs if o.name.startswith("CEN_")]
    rest = [o for o in objs if not o.name.startswith("CEN_")]
    return M.join_by_material(rest, prefix=p["id"] + "_") + (M.join_by_material(cen, prefix=f"{p['id']}_CEN_") if cen else [])


def build_samples(p, m):
    """Amostras de material (MAT_*) + enfeites (MOTIF_<nome>, um objeto com um material por superfície)."""
    out = F._samples(m, p["samples"])
    for name, b in p.get("motif_builds", {}).items():
        parts = [o for o in b(m) if o.type == "MESH"]
        _finish(parts)
        out.append(F.join_motif(name, parts))
    return out


def export(pid, objs, rel):
    root = bpy.data.objects.new(pid, None)
    bpy.context.scene.collection.objects.link(root)
    for o in objs:
        o.parent = root
    export_glb(os.path.join(OUT, rel), [root] + objs)
    return root


def entry_for(p, rel, objs, tris_game):
    mn, mx = M.bounds(objs)
    size = mx - mn
    mats = sorted({s.material.name for o in objs for s in o.material_slots if s.material})
    tris = M.count_tris(objs)
    kind = p["kind"]
    e = {"id": p["id"], "name": p["name"], "category": "front", "model": "res://assets/vehicles/dekotora/" + rel,
         "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
         "materials_available": {}, "customizable": None, "license": LICENSE, "fit_warnings": [], "tier": "oficina",
         "style": "deco", "fit": p["fit"], "socket": SOCKET[kind], "mount_point": "SOCKET_" + SOCKET[kind],
         "mount_point_left": None, "mirror_for_left": False, "default_color": p["default_color"], "has_sign": False,
         "sign_cell": -1, "captures": "docx do Marco (T-272 etapa 4a)", "pods": 0, "stack": None,
         "broken_tilt": p.get("broken_tilt", [2.0, 5.0]), "preview": ""}
    if kind == "grille":
        e.update({"dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
                  "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
                  "triangles": tris, "nominal": [round(v, 3) for v in p["nominal"]], "nominal_w": round(p["nominal"][0], 3),
                  "family": p["family"], "fit_cabs": p["fit_cabs"],
                  "preview": f"res://assets/vehicles/dekotora/previews/t272_{p['id']}_day.png"})
    else:
        d = NOMINAL_DIM[kind]
        e.update({"dimensions_m": {"x": d[0], "y": d[1], "z": d[2]}, kind: p["spec"],
                  "triangles": int(tris_game.get(p["id"], tris * (2 if kind == "aux" else 6))), "nominal_w": d[0],
                  "fade_end": 90.0 if kind == "trim" else 120.0})
        if kind == "aux":
            e["preview"] = f"res://assets/vehicles/dekotora/previews/t272_{p['id']}_day.png"
    if tris > MAX_TRIS or e["triangles"] > MAX_TRIS:
        e["fit_warnings"] = [f"orçamento de triângulos excedido: {max(tris, e['triangles'])} > {MAX_TRIS}"]
    return e


def build_all(todo, tris_game):
    m = Z.materials(bpy.data.images.load(os.path.abspath(ATLAS)))
    built, entries = {}, []
    for p in F.GRILLES + F.LIPS + F.AUXES + F.TRIMS:
        if todo and p["id"] not in todo:
            continue
        rel = f"accessories/{p['folder']}/{p['id']}.glb"
        objs = build_grille(p, m) if p["kind"] == "grille" else build_samples(p, m)
        export(p["id"], objs, rel)
        e = entry_for(p, rel, objs, tris_game)
        built[p["id"]] = (objs, p)
        entries.append(e)
        log(f"{p['id']:22s} {p['kind']:6s} tris={e['triangles']:5d} mats={len(e['materials_used'])} {e['fit_warnings']}")
    leds = {}
    for pid in F.MIRROR_IDS:
        if todo and pid not in todo:
            continue
        objs = [o for o in F.mirror_led(pid)(m) if o.type == "MESH"]
        _finish(objs)
        objs = M.join_by_material(objs, prefix=pid + "_led_")
        rel = f"accessories/mirror_t233/{pid}_led.glb"
        export(pid + "_led", objs, rel)
        leds[pid] = {"model": "res://assets/vehicles/dekotora/" + rel, "price": LED_PRICE, "triangles": M.count_tris(objs)}
        log(f"{pid + '_led':22s} LED tris={leds[pid]['triangles']}")
    return built, entries, leds


def write_catalog(entries, leds):
    path = os.path.join(OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    by = {e["id"]: e for e in entries}
    out = []
    for e in data["accessories"]:
        if e["id"] in by:
            out.append(by.pop(e["id"]))              # (peça antiga refeita: mesmo lugar no catálogo)
            continue
        if e["id"] in leds:
            e["led_option"] = leds[e["id"]]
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
    for o in bpy.data.objects:                        # (LEDs dos retrovisores e amostras também ficam na cena)
        if o.type == "MESH":
            o.hide_render = True
    paths = []
    for pid, (objs, p) in built.items():
        if p["kind"] not in ("grille", "aux"):
            continue
        show = [o for o in objs if not o.name.startswith("MAT_")]
        for o in show:
            o.hide_render = False
        mn, mx = M.bounds(show)
        dist = 2.8 if p["kind"] == "grille" else 1.0
        for tag, night in (("day", False), ("night", True)):
            set_night(lights, night)
            path = os.path.abspath(os.path.join(OUT, "previews", f"t272_{pid}_{tag}.png"))
            shoot(co, (mn + mx) / 2, 335, 10, dist, path)
            paths.append(path)
        for o in show:
            o.hide_render = True
    set_night(lights, False)
    if paths:
        P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t272_sheet_front.png")), cols=4)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--no-preview", action="store_true")
    ap.add_argument("--tris", default="")
    args = ap.parse_args(argv)
    if not os.path.exists(t214_textures.ALB):
        t214_textures.make()
    scene.reset_scene()
    todo = [s for s in args.only.split(",") if s]
    tris_game = json.load(open(args.tris, encoding="utf-8")) if args.tris else {}
    built, entries, leds = build_all(todo, tris_game)
    write_catalog(entries, leds)
    if not args.no_preview and built:
        previews(built)
    bad = [e["id"] for e in entries if e.get("fit_warnings")]
    log("OK build_t272e4a_parts:", len(entries), "peças,", len(leds), "LEDs de retrovisor", ("; avisos: " + ", ".join(bad)) if bad else "")


main()
