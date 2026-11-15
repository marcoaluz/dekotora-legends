"""Peças do TETO e das LATERAIS da T-272 etapa 4b (docx do Marco, imagens 7, 8 e 9 + texto; decisões P10, P11, P13):
contorno de LED do baú com LEDs GRANDES (o refeito + 3 modelos, nos 3 lados), para-lamas por eixo (o refeito + 4
modelos; a forma é feita no jogo pela medida, fender_fit.gd) e degraus com LED (os aprovados + LED que acompanha cada
degrau). Escapamentos (LED maior) e escadas (caixa de LED 0,24 m) são regerados pelos scripts deles
(`build_t234_parts.py -- --only stack_...` e `build_t233_parts.py -- --only ladder_...`).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t272e4b_parts.py -- [--only id1,id2] [--no-preview]

Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/boxlight_t272/<estilo>.glb   módulo de 0,30 m do contorno (MID_: o jogo repete ao longo das faixas medidas)
  accessories/fender_t272/fender_mats.glb  amostras de material (MAT_*) dos para-lamas
  accessories/sides/<id>_led.glb           degraus aprovados + LED em cada degrau (cor da luz separada: deco_led)
  catalog.json                             entradas novas/refeitas
  previews/t272b_*.png                     módulos do contorno e degraus (dia e noite)
Determinístico.
"""
import argparse
import json
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import front_t272 as F, t211_kit as K, t234_kit as Z  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402
import t214_textures  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
ATLAS = OUT + "/textures/deck_signs.png"
LICENSE = "original (gerado por script; desenho nosso, T-272 etapa 4b)"
CAPS = "docx do Marco (T-272 etapa 4b)"
MOD = 0.30                          # m: módulo do contorno (= StripFit stretch.mid; os de lâmpada/bloco/neon: 0,45)
W = 0.06                            # m: largura do contorno grande (= truck_measure.LED_W)

# ----------------------------------------------------------------------------- contorno de LED (módulos)


def _rail(m, mat, w=W * 0.92, h=0.010, name="rail", ln=MOD):
    return M.box(name, (w, ln, h), (0.0, ln / 2, h / 2), mat, bevel=0.0, seg=1)


def _leds(m, name, cols, y0, y1, w, z, fill=0.86, depth=0.014, off=0.010, mat="led"):
    face = K.Face((-w / 2, y0, z), (w, 0, 0), (0, y1 - y0, 0))
    return K.led_grid(name, face, 0.0, 0.0, 1.0, 1.0, 1, cols, m[mat], fill=fill, off=off, depth=depth)


def cont_dash(m):
    """Traços de LED compridos e largos (o "Contorno de luz" refeito: 4 cm x 22 cm, antes 1,6 x 14 cm)."""
    return [_rail(m, m["trim"]), _leds(m, "dash", 1, 0.04, 0.26, 0.044, 0.010, fill=1.0)]


def cont_bulb(m):
    """Lâmpadas grandes em copo cromado (2 por módulo de 45 cm)."""
    o = [_rail(m, m["body"], ln=0.45)]
    for k, y in enumerate((0.1125, 0.3375)):
        o.append(M.box(f"cup_{k}", (0.054, 0.054, 0.018), (0.0, y, 0.019), m["chrome"], bevel=0.0, seg=1))
        face = K.Face((-0.021, y - 0.021, 0.026), (0.042, 0, 0), (0, 0.042, 0))
        o.append(K.led_grid(f"bulb_{k}", face, 0.0, 0.0, 1.0, 1.0, 1, 1, m["led"], fill=1.0, off=0.006, depth=0.010))
    return o


def cont_block(m):
    """Blocos quadrados de LED (2 por módulo de 45 cm) entre dois frisos cromados."""
    o = [_rail(m, m["body"], h=0.012, ln=0.45)]
    for k, x in enumerate((-W * 0.44, W * 0.44)):
        # T-408: frisos 4 mm mais curtos (2 mm em cada ponta) e 2 mm acima do fundo: as pontas e o fundo ficavam no
        # mesmo plano do trilho (z-fighting na ponta de cada faixa)
        o.append(M.box(f"edge_{k}", (0.006, 0.446, 0.020), (x, 0.225, 0.012), m["chrome"], bevel=0.0, seg=1))
    o.append(_leds(m, "blocks", 2, 0.03, 0.42, 0.048, 0.012, fill=0.62, depth=0.016))
    return o


def cont_neon(m):
    """Tubo de neon contínuo (2,4 cm) num canal cromado."""
    o = [_rail(m, m["trim"], h=0.008, ln=0.45)]
    for k, x in enumerate((-0.026, 0.026)):
        o.append(M.box(f"wall_{k}", (0.006, 0.45, 0.030), (x, 0.225, 0.015), m["chrome"], bevel=0.0, seg=1))
    o.append(M.cylinder("tube", 0.012, 0.45, (0.0, 0.225, 0.022), m["neon"], axis="Y", seg=8))
    return o


MODLEN = {"dash": MOD, "bulb": 0.45, "block": 0.45, "neon": 0.45}


def worst_modules(sock: str, mid: float) -> int:
    """Pior caso de módulos num caminhão jogável (soma dos trechos medidos / módulo), lido dos encaixes."""
    import glob
    best = 0
    for f in glob.glob(os.path.join(OUT, "truck/sockets/*.json")):
        if f.endswith(".surf.json") or "carreta" in f:
            continue
        s = json.load(open(f, encoding="utf-8"))["sockets"].get(sock, {})
        n = 0
        for g in s.get("strips", []):
            ln = sum((g["b"][i] - g["a"][i]) ** 2 for i in range(3)) ** 0.5
            n += max(1, round(ln / mid))
        best = max(best, n)
    return best


CONTOURS = [
    # (estilo, construtor, nome base, cor de fábrica, materiais de luz)
    ("dash", cont_dash, "Contorno de luz", "preto_verde"),
    ("bulb", cont_bulb, "Contorno de lâmpadas grandes", "cromo_ciano"),
    ("block", cont_block, "Contorno de blocos de LED", "preto_ciano"),
    ("neon", cont_neon, "Contorno de neon contínuo", "cromo_rosa"),
]
SIDES = [("r", "box_light_r", "direita", "right"), ("l", "box_light_l", "esquerda", "left"),
         ("top", "box_light_top", "teto", "roof")]

# ----------------------------------------------------------------------------- para-lamas (desenho; a forma é do jogo)
# t = espessura máxima (m); band = material da faixa de cima; face = face de fora (borda); stripes = frisos em cima
# (posição 0 = dentro .. 1 = fora); led = pontos na face de fora; neon = linha na face de fora.
FENDERS = [
    {"id": "fender_extension", "name": "Para-lama em arco com friso", "color": "rosa_branco",
     "spec": {"t": 0.055, "band": "deco_body", "face": "chrome", "inner": "deco_trim", "stripes": [0.82]}},
    {"id": "fender_chrome_ribs", "name": "Para-lama cromado com nervuras", "color": "cromo_ciano",
     "spec": {"t": 0.05, "band": "chrome", "face": "chrome", "inner": "deco_trim", "stripes": [0.2, 0.45, 0.7],
              "stripe_mat": "deco_trim"}},
    {"id": "fender_led_dots", "name": "Para-lama com pontos de LED", "color": "preto_ciano",
     "spec": {"t": 0.06, "band": "deco_body", "face": "deco_trim", "inner": "deco_trim", "stripes": [0.9],
              "led": {"step": 0.10, "size": 0.034}}},
    {"id": "fender_neon_line", "name": "Para-lama com linha de neon", "color": "preto_rosa",
     "spec": {"t": 0.055, "band": "deco_body", "face": "chrome", "inner": "deco_trim",
              "neon": {"w": 0.02}}},
    {"id": "fender_checker_led", "name": "Para-lama xadrez com LED", "color": "prata_marinho",
     "spec": {"t": 0.06, "band": "deco_checker", "face": "deco_body", "inner": "deco_trim", "stripes": [0.05, 0.95],
              "led": {"step": 0.16, "size": 0.04}}},
]
FENDER_MATS = ["chrome", "body", "trim", "led", "neon", "checker"]
# pior caso de um lado (3 eixos), medido no jogo: godot --headless --path game -s res://tools_dev/probe_side_t272.gd
FENDER_TRIS = {"fender_extension": 828, "fender_chrome_ribs": 1140, "fender_led_dots": 900, "fender_neon_line": 828,
               "fender_checker_led": 1032}

# ----------------------------------------------------------------------------- degraus com LED
STEPS = [
    {"id": "step_metal_led", "src": "step_metal", "name": "Degrau metálico com LED", "color": "cromo_ciano"},
    {"id": "kw_steps_led", "src": "kw_steps", "name": "Degraus cromados com LED", "color": "cromo_ciano"},
]


def log(*a):
    print("[t272e4b]", *a)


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


def _export(pid, objs, rel):
    root = bpy.data.objects.new(pid, None)
    bpy.context.scene.collection.objects.link(root)
    for o in objs:
        o.parent = root
    export_glb(os.path.join(OUT, rel), [root] + objs)
    return root


def build_contours(m, todo):
    entries, built = [], {}
    for style, fn, base, color in CONTOURS:
        ids = [f"boxlight_{style}_{s[0]}" for s in SIDES]
        if todo and not any(i in todo for i in ids):
            continue
        objs = [o for o in fn(m) if o.type == "MESH"]
        _finish(objs)
        objs = M.join_by_material(objs, prefix="MID_")
        rel = f"accessories/boxlight_t272/boxlight_{style}.glb"
        _export("boxlight_" + style, objs, rel)
        built[style] = objs
        mats = sorted({s.material.name for o in objs for s in o.material_slots if s.material})
        mn, mx = M.bounds(objs)
        tris = M.count_tris(objs)
        for suf, sock, lado, zone in SIDES:
            pid = f"boxlight_{style}_{suf}"
            e = {"id": pid, "name": f"{base} – {lado}", "category": "lighting", "model": "res://assets/vehicles/dekotora/" + rel,
                 "mount_point": "SOCKET_" + sock, "mount_point_left": None, "mirror_for_left": False,
                 "dimensions_m": {"x": round(mx.x - mn.x, 3), "y": round(mx.z - mn.z, 3), "z": round(mx.y - mn.y, 3)},
                 "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
                 "triangles": tris * worst_modules(sock, MODLEN[style]), "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
                 "materials_used": mats, "materials_available": {}, "customizable": None,
                 "preview": f"res://assets/vehicles/dekotora/previews/t272b_boxlight_{style}_day.png", "license": LICENSE,
                 "fit_warnings": [], "tier": "oficina", "style": "deco", "socket": sock, "fit": "strips", "nominal_w": W,
                 "default_color": color, "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0, "stack": None,
                 "stretch": {"mid": MODLEN[style]}, "module_tris": {"HEAD": 0, "MID": tris, "TAIL": 0}, "broken_tilt": [0.0, 0.0],
                 "fade_end": 110.0}
            entries.append(e)
        log(f"boxlight_{style:6s} módulo tris={tris} mats={mats}")
    return entries, built


def build_fenders(m, todo):
    todo_f = [f for f in FENDERS if not todo or f["id"] in todo]
    if not todo_f:
        return []
    objs = F._samples(m, FENDER_MATS)
    rel = "accessories/fender_t272/fender_mats.glb"
    _export("fender_mats", objs, rel)
    entries = []
    for f in todo_f:
        sp = f["spec"]
        mats = sorted({sp.get("band", "deco_body"), sp.get("face", "chrome"), sp.get("inner", "deco_trim"),
                       sp.get("stripe_mat", "chrome") if sp.get("stripes") else sp.get("band", "deco_body")}
                      | ({"deco_led"} if sp.get("led") else set()) | ({"deco_neon"} if sp.get("neon") else set()))
        e = {"id": f["id"], "name": f["name"], "category": "sides", "model": "res://assets/vehicles/dekotora/" + rel,
             "mount_point": "SOCKET_fenders_r", "mount_point_left": "SOCKET_fenders_l", "mirror_for_left": True,
             "socket": "fenders_r", "socket_left": "fenders_l", "fit": "fender", "fender": sp,
             "dimensions_m": {"x": 0.75, "y": 0.7, "z": 1.4}, "triangles": 2 * FENDER_TRIS[f["id"]],
             "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
             "materials_available": {}, "customizable": None, "preview": "", "license": LICENSE, "fit_warnings": [],
             "tier": "oficina", "style": "deco", "nominal_w": 0.7, "default_color": f["color"], "has_sign": False,
             "sign_cell": -1, "captures": CAPS, "pods": 0, "stack": None, "broken_tilt": [1.5, 3.0], "fade_end": 120.0}
        entries.append(e)
        log(f"{f['id']:20s} para-lama mats={mats}")
    return entries


def _treads(objs):
    """Degraus de um modelo: faces viradas para cima agrupadas pela altura -> [(z, x0, x1, y0, y1)] (Blender)."""
    groups = {}
    for o in objs:
        if any(sl.material and "plastic" in sl.material.name for sl in o.material_slots):
            continue                                              # (suportes pretos que sobem para o chassi: não é pisada)
        mw = o.matrix_world
        for p in o.data.polygons:
            n = (mw.to_3x3() @ p.normal).normalized()
            if n.z < 0.92 or p.area < 0.0015:
                continue
            vs = [mw @ o.data.vertices[i].co for i in p.vertices]
            z = round(max(v.z for v in vs) / 0.03) * 0.03
            g = groups.setdefault(z, [9, -9, 9, -9, -9])
            g[0], g[1] = min(g[0], *[v.x for v in vs]), max(g[1], *[v.x for v in vs])
            g[2], g[3] = min(g[2], *[v.y for v in vs]), max(g[3], *[v.y for v in vs])
            g[4] = max(g[4], *[v.z for v in vs])
    out = []
    for z, g in sorted(groups.items()):
        if g[3] - g[2] >= 0.15 and g[1] - g[0] >= 0.05:
            out.append((g[4], g[0], g[1], g[2], g[3]))
    return out


def build_steps(m, todo):
    entries, built = [], {}
    cat = {e["id"]: e for e in json.load(open(os.path.join(OUT, "catalog.json"), encoding="utf-8"))["accessories"]}
    for s in STEPS:
        if todo and s["id"] not in todo:
            continue
        src = cat[s["src"]]
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=os.path.abspath(os.path.join(OUT, src["model"].replace("res://assets/vehicles/dekotora/", ""))))
        new = [o for o in bpy.data.objects if o not in before]
        meshes = [o for o in new if o.type == "MESH"]
        bpy.context.view_layer.update()
        treads = _treads(meshes)
        mn, mx = M.bounds(meshes)
        sgn = 1.0                                                 # peça do lado direito: o lado de fora é +X
        for o in meshes:                                          # (o .glb importado repete nomes: chrome.001 -> chrome)
            for sl in o.material_slots:
                if sl.material and "." in sl.material.name and sl.material.name.split(".")[0] in bpy.data.materials:
                    sl.material = bpy.data.materials[sl.material.name.split(".")[0]]
        leds = []
        for k, (z, x0, x1, y0, y1) in enumerate(treads):
            # face de fora: a borda mais saliente do degrau (friso cromado em volta da chapa), sem os suportes pretos
            outer = [M.bounds([o])[1].x for o in meshes if not any(sl.material and "plastic" in sl.material.name
                                                                     for sl in o.material_slots)]
            xe = max([x1] + outer)
            ln = (y1 - y0) - 0.04
            face = K.Face((xe, y0 + 0.02 if sgn > 0 else y1 - 0.02, z - 0.032), (0, sgn * ln, 0), (0, 0, 0.024))
            cols = max(2, int(ln / 0.055))
            leds.append(K.led_grid(f"step_led_{k}", face, 0.0, 0.0, 1.0, 1.0, cols, 1, m["led"], fill=0.78, off=0.006, depth=0.008))
        for o in leds:
            o.data.update()
        rel = f"accessories/sides/{s['id']}.glb"
        allm = meshes + leds
        roots = [o for o in new if o.parent is None]
        for o in leds:                                            # (mantém o lugar: o pai pode ter transformação)
            if roots:
                o.parent = roots[0]
                o.matrix_parent_inverse = roots[0].matrix_world.inverted()
        export_glb(os.path.join(OUT, rel), new + leds)
        built[s["id"]] = allm
        e = dict(src)
        mats = sorted({sl.material.name for o in allm for sl in o.material_slots if sl.material})
        e.update({"id": s["id"], "name": s["name"], "model": "res://assets/vehicles/dekotora/" + rel, "materials_used": mats,
                  "triangles": int(src.get("triangles", 0)) + sum(len(o.data.polygons) * 2 for o in leds),
                  "preview": f"res://assets/vehicles/dekotora/previews/t272b_{s['id']}_day.png", "license": src["license"]
                  + "; LED: " + LICENSE, "style": "deco", "default_color": s["color"], "has_sign": False, "sign_cell": -1,
                  "led_of": s["src"]})
        e.pop("tier", None)
        entries.append(e)
        log(f"{s['id']:16s} degraus={len(treads)} lado {'+' if sgn > 0 else '-'}x mats={mats}")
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


def previews(contours, steps):
    from lib.part_preview import setup_render, set_night, shoot
    from lib import preview as P
    co, lights = setup_render()
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.hide_render = True
    paths = []
    for name, objs in [("boxlight_" + k, v) for k, v in contours.items()] + list(steps.items()):
        for o in objs:
            o.hide_render = False
        mn, mx = M.bounds(objs)
        dist = 0.55 if name.startswith("boxlight") else 1.4
        for tag, night in (("day", False), ("night", True)):
            set_night(lights, night)
            path = os.path.abspath(os.path.join(OUT, "previews", f"t272b_{name}_{tag}.png"))
            shoot(co, (mn + mx) / 2, 330, 28, dist, path)
            paths.append(path)
        for o in objs:
            o.hide_render = True
    set_night(lights, False)
    if paths:
        P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t272b_sheet.png")), cols=4)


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
    log("materiais:", sorted(m))
    ce, contours = build_contours(m, todo)
    fe = build_fenders(m, todo)
    se, steps = build_steps(m, todo)
    write_catalog(ce + fe + se)
    if not args.no_preview:
        previews(contours, steps)
    log("OK build_t272e4b_parts:", len(ce + fe + se), "entradas")


main()
