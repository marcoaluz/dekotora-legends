"""Degraus da oficina (T-429, decisão 5 da T-408): os 5 degraus clássicos (kw_steps, kw_steps_led, step_lit_dx,
step_metal, step_metal_led) ganham modelos novos, montados no encaixe `steps_r/l` medido em cada caminhão
(`lib/t429_steps.py`, chamado pelo build_sockets): embaixo da porta, com o topo encostado embaixo da lataria, as costas
um pouco para dentro da lateral e os degraus saindo para fora, sem passar da roda da frente nem dos vizinhos.
Os ids, preços, pesos, durabilidade e destaque das peças NÃO mudam: só o `accessory_id` (modelo) do .tres.

Convenção da peça (Blender): +X para FORA (lado direito; o esquerdo é espelhado no jogo), +Y frente, +Z cima, metros.
Origem = topo, costas, meio do comprimento (= ponto do encaixe). Tamanho nominal NOM_LEN (comprimento, Y) x NOM_DROP
(altura, para baixo) x NOM_OUT (para fora); o jogo estica comprimento/altura e encolhe o fundo pelo encaixe
(`game/scripts/truck/step_fit.gd`).

Desenho nosso (nada copiado): escada de 2 degraus em "escadinha" (o de baixo sai mais), lateral inclinada.
  step_t429_metal       aço: laterais finas, pisos de aço com 3 frisos de borracha, chapa de fixação e parafusos
  step_t429_metal_led   o mesmo + fileira de LED no nariz de cada piso (cor do LED pela garagem: deco_led)
  step_t429_chrome      caixa cromada fechada, nariz redondo cromado, frisos de borracha
  step_t429_chrome_led  o mesmo + LED embaixo de cada nariz e na borda inclinada da lateral
  step_t429_lit_dx      deluxe: caixa cromada com lâmpadas ciano em cada nariz e faixa ciano na lateral (acompanha o
                        modo das luzes), aletas cromadas

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t429_steps.py -- [--only id1,id2] [--no-preview]
Gera (dentro de game/assets/vehicles/dekotora/):
  accessories/steps_t429/<id>.glb, catalog.json (entradas), previews/t429_<id>_<day|night>.png e t429_sheet.png
Determinístico.
"""
import argparse
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t211_kit as K  # noqa: E402
from lib import mesh3d as M, scene  # noqa: E402

OUT = "game/assets/vehicles/dekotora"
LICENSE = "original (gerado por script; desenho nosso, T-429)"
CAPS = "T-429 (decisão 5 da T-408): degraus da oficina no encaixe medido embaixo da porta"
MAX_TRIS = 4500
NOM_LEN = 0.50            # m: comprimento nominal (ao longo do caminhão)
NOM_DROP = 0.36           # m: do topo até embaixo do degrau de baixo
NOM_OUT = 0.26            # m: das costas até a frente do degrau de baixo (= t429_steps.STEP_OUT)
T_UP, T_LO = 0.165, 0.33  # m: topo do piso de cima e do de baixo (abaixo da origem)
X_UP, X_LO = 0.19, 0.26   # m: frente do piso de cima e do de baixo
TH = 0.03                 # m: espessura do piso
SIDE = [(0.0, 0.0), (0.12, 0.0), (X_LO, -NOM_DROP), (0.0, -NOM_DROP)]   # lateral (x, z): frente inclinada


def log(*a):
    print("[t429]", *a)


def materials():
    k = K.materials(None)
    return {"chrome": k["chrome"], "led": k["led"],
            "steel": K._mat("steel", "#aeb8c8", 1.0, 0.32), "rubber": K._mat("rubber", "#1a1a1d", 0.0, 0.88),
            "plastic": K._mat("plastic", "#121214", 0.0, 0.55), "cyan": K._mat("lamp_cyan", "#21e6ff", 0.0, 0.35, 2.5)}


# ----------------------------------------------------------------------------- partes comuns


def _sides(mat, t, name="side"):
    """As duas laterais (placas no plano XZ, espessura `t`), nas pontas do comprimento."""
    return [M.plane_extrude(f"{name}_{k}", SIDE, t, (0.0, sy * (NOM_LEN / 2 - t / 2), 0.0), mat, plane="XZ", bevel=0.003)
            for k, sy in enumerate((-1, 1))]


def _tread(mat, z_top, x1, inset, name, x0=0.006):
    """Piso: chapa de x0 a x1, topo em z_top, entre as laterais (`inset` = espessura das laterais)."""
    ln = NOM_LEN - 2 * inset - 0.002
    return M.box(name, (x1 - x0, ln, TH), ((x0 + x1) / 2, 0.0, z_top - TH / 2), mat, bevel=0.004, seg=1)


def _ribs(mat, z_top, x1, inset, name, n=3):
    """Frisos (borracha) em cima do piso, ao longo do comprimento."""
    ln = NOM_LEN - 2 * inset - 0.04
    out = []
    for i in range(n):
        x = 0.03 + (x1 - 0.06) * (i + 0.5) / n
        out.append(M.box(f"{name}_{i}", (0.022, ln, 0.008), (x, 0.0, z_top + 0.004), mat, bevel=0.002, seg=1))
    return out


def _mount(m, mat, name="mount"):
    """Chapa de fixação embaixo da lataria (topo em z = 0, encosta embaixo dela) e 4 parafusos por baixo."""
    o = [grid_box(name, (0.12, NOM_LEN - 0.01, 0.012), (0.06, 0.0, -0.006), mat)]
    for k, (x, y) in enumerate(((0.035, -0.17), (0.035, 0.17), (0.09, -0.17), (0.09, 0.17))):
        o.append(M.cylinder(f"{name}_bolt{k}", 0.009, 0.008, (x, y, -0.016), m["chrome"], seg=6))
    return o


def _nose(mat, z_top, x1, inset, name, r=TH / 2):
    """Nariz redondo na frente do piso (tubo ao longo do comprimento, rente ao topo do piso)."""
    ln = NOM_LEN - 2 * inset - 0.002
    return M.cylinder(name, r, ln, (x1, 0.0, z_top - r), mat, axis="Y", seg=10)


def _nose_leds(m, z_top, x1, inset, name, cols, down=False):
    """Fileira de LED na frente do nariz (ou embaixo dele, `down`)."""
    ln = NOM_LEN - 2 * inset - 0.05
    if down:                                  # (normal = -Z: u ao longo de +Y, v para fora)
        face = K.Face((x1 - 0.045, -ln / 2, z_top - TH - 0.001), (0, ln, 0), (0.03, 0, 0))
    else:
        face = K.Face((x1 + 0.001, -ln / 2, z_top - TH + 0.004), (0, ln, 0), (0, 0, TH - 0.008))
    return K.led_grid(name, face, 0.0, 0.0, 1.0, 1.0, cols, 1, m["led"], fill=0.72, off=0.006, depth=0.008)


def grid_box(name, size, loc, mat, cell=0.04):
    """Caixa sem chanfro com cada face dividida em quadrados de até `cell` m. As faces grandes que ENCOSTAM na lataria
    (costas, chapa de cima) precisam de vértices perto uns dos outros: a conferência do jogo (PartOverlap) mede a folga
    pelos vértices e centros dos triângulos, e uma chapa de 2 triângulos "fica no ar" mesmo encostada no meio."""
    bm = bmesh.new()
    h = [v / 2 for v in size]
    for ax in range(3):
        a, b = [i for i in range(3) if i != ax]
        na, nb = max(1, math.ceil(size[a] / cell)), max(1, math.ceil(size[b] / cell))
        for sgn in (-1, 1):
            vs = {}
            for i in range(na + 1):
                for j in range(nb + 1):
                    p = [0.0, 0.0, 0.0]
                    p[ax] = sgn * h[ax]
                    p[a] = -h[a] + size[a] * i / na
                    p[b] = -h[b] + size[b] * j / nb
                    vs[i, j] = bm.verts.new(Vector(p) + Vector(loc))
            for i in range(na):
                for j in range(nb):
                    q = [vs[i, j], vs[i + 1, j], vs[i + 1, j + 1], vs[i, j + 1]]
                    n = Vector((0, 0, 0))
                    n[ax] = sgn
                    if ((q[1].co - q[0].co).cross(q[3].co - q[0].co)).dot(n) < 0:
                        q.reverse()
                    bm.faces.new(q)
    return M._link(name, bm, mat)


def _back(mat, inset, t=0.004, name="back"):
    """Costas fechadas entre as laterais (`inset` = espessura delas): encostam na lataria (lado "side") ou ficam embaixo
    da cabine (lado "under")."""
    return grid_box(name, (t, NOM_LEN - 2 * inset - 0.002, NOM_DROP - 0.012), (t / 2, 0.0, -NOM_DROP / 2 - 0.006), mat)


# ----------------------------------------------------------------------------- os degraus


def step_metal(m, led=False):
    t = 0.008
    o = _sides(m["steel"], t) + _mount(m, m["steel"]) + [_back(m["plastic"], t)]
    for name, zt, x1 in (("up", -T_UP, X_UP), ("lo", -T_LO, X_LO)):
        o.append(_tread(m["steel"], zt, x1, t, f"tread_{name}"))
        o += _ribs(m["rubber"], zt, x1, t, f"rib_{name}")
        o.append(M.box(f"lip_{name}", (0.012, NOM_LEN - 2 * t - 0.002, TH + 0.012), (x1 - 0.006, 0.0, zt - TH / 2 - 0.006),
                       m["steel"], bevel=0.002, seg=1))
        if led:
            o.append(_nose_leds(m, zt, x1, t, f"led_{name}", 9))
    return o


def step_chrome(m, led=False):
    t = 0.014
    o = _sides(m["chrome"], t) + _mount(m, m["chrome"]) + [_back(m["plastic"], t)]
    for name, zt, x1 in (("up", -T_UP, X_UP), ("lo", -T_LO, X_LO)):
        o.append(_tread(m["chrome"], zt, x1 - 0.018, t, f"tread_{name}"))
        o += _ribs(m["rubber"], zt, x1 - 0.018, t, f"rib_{name}", n=4)
        o.append(_nose(m["chrome"], zt, x1 - 0.018, t, f"nose_{name}"))
        if led:
            o.append(_nose_leds(m, zt, x1 - 0.018, t, f"led_{name}", 10, down=True))
    if led:                                   # LED na borda inclinada de cada lateral
        a, b = Vector((0.12, 0, 0.0)), Vector((X_LO, 0, -NOM_DROP))
        for k, sy in enumerate((-1, 1)):
            o.append(_side_strip(m["led"], a, b, sy * (NOM_LEN / 2 + 0.001), sy, f"edge_led_{k}", cols=8))
    return o


def _side_strip(mat, a, b, y, sy, name, cols=8, w=0.022, inset=0.03):
    """Fileira de quadradinhos (LED/lâmpada) ao longo da borda inclinada da lateral, por fora (normal = ±Y)."""
    d = (b - a)
    ln = d.length
    u = d.normalized()
    nrm = Vector((u.z, 0, -u.x))                      # perpendicular à borda, para dentro da lateral (x menor)
    if nrm.x > 0:
        nrm = -nrm
    o0 = a + u * (ln * 0.08) + nrm * inset
    if sy > 0:
        face = K.Face((o0.x, y, o0.z), (u.x * ln * 0.84, 0, u.z * ln * 0.84), (nrm.x * w, 0, nrm.z * w))
    else:
        o1 = o0 + nrm * w
        face = K.Face((o1.x, y, o1.z), (u.x * ln * 0.84, 0, u.z * ln * 0.84), (-nrm.x * w, 0, -nrm.z * w))
    return K.led_grid(name, face, 0.0, 0.0, 1.0, 1.0, cols, 1, mat, fill=0.7, off=0.004, depth=0.006)


def step_lit_dx(m):
    t = 0.016
    o = _sides(m["chrome"], t) + _mount(m, m["chrome"]) + [_back(m["plastic"], t)]
    for name, zt, x1 in (("up", -T_UP, X_UP), ("lo", -T_LO, X_LO)):
        o.append(_tread(m["chrome"], zt, x1 - 0.02, t, f"tread_{name}"))
        o += _ribs(m["rubber"], zt, x1 - 0.02, t, f"rib_{name}", n=3)
        o.append(_nose(m["chrome"], zt, x1 - 0.02, t, f"nose_{name}"))
        n = 7                                  # lâmpadas redondas ciano na frente do nariz
        ln = NOM_LEN - 2 * t - 0.06
        for i in range(n):
            y = -ln / 2 + ln * (i + 0.5) / n
            o.append(M.cylinder(f"bulb_{name}_{i}", 0.011, 0.010, (x1 - 0.004, y, zt - TH / 2), m["cyan"], axis="X", seg=8))
    a, b = Vector((0.12, 0, 0.0)), Vector((X_LO, 0, -NOM_DROP))
    for k, sy in enumerate((-1, 1)):                 # faixa ciano na borda inclinada + aleta cromada
        y = sy * (NOM_LEN / 2 + 0.001)
        o.append(_side_strip(m["cyan"], a, b, y, sy, f"edge_lamp_{k}", cols=10, w=0.018, inset=0.028))
        fin = [(0.0, -0.06), (0.10, -0.05), (0.15, -0.12), (0.0, -0.20)]
        o.append(M.plane_extrude(f"fin_{k}", fin, 0.012, (0.02, sy * (NOM_LEN / 2 + 0.009), -0.08), m["chrome"],
                                 plane="XZ", bevel=0.003))
    return o


PARTS = [
    {"id": "step_t429_metal", "part": "step_metal", "name": "Degrau metálico", "build": lambda m: step_metal(m)},
    {"id": "step_t429_metal_led", "part": "step_metal_led", "name": "Degrau metálico com LED",
     "build": lambda m: step_metal(m, True), "led_of": "step_t429_metal", "deco": "cromo_ciano"},
    {"id": "step_t429_chrome", "part": "kw_steps", "name": "Degraus cromados", "build": lambda m: step_chrome(m)},
    {"id": "step_t429_chrome_led", "part": "kw_steps_led", "name": "Degraus cromados com LED",
     "build": lambda m: step_chrome(m, True), "led_of": "step_t429_chrome", "deco": "cromo_ciano"},
    {"id": "step_t429_lit_dx", "part": "step_lit_dx", "name": "Estribo cromado iluminado deluxe", "build": step_lit_dx,
     "tier": "deluxe"},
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
        M.smooth(objs, 35.0)
        tris = M.count_tris(objs)
        merged = M.join_by_material(objs, prefix=p["id"] + "_")
        root = bpy.data.objects.new(p["id"], None)
        bpy.context.scene.collection.objects.link(root)
        for o in merged:
            o.parent = root
        mn, mx = M.bounds(merged)
        size = mx - mn
        rel = f"accessories/steps_t429/{p['id']}.glb"
        export_glb(os.path.join(OUT, rel), [root] + merged)
        mats = sorted({s.material.name for o in merged for s in o.material_slots if s.material})
        entry = {
            "id": p["id"], "name": p["name"], "category": "sides",
            "model": "res://assets/vehicles/dekotora/" + rel,
            "mount_point": "SOCKET_steps_r", "mount_point_left": "SOCKET_steps_l", "mirror_for_left": True,
            "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
            "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
            "triangles": tris,
            "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json steps_r/steps_l, embaixo da porta)"],
            "materials_used": mats, "materials_available": {}, "customizable": None,
            "preview": f"res://assets/vehicles/dekotora/previews/t429_{p['id']}_day.png",
            "license": LICENSE, "fit_warnings": [f"orçamento de triângulos excedido: {tris}"] if tris > MAX_TRIS else [],
            "tier": p.get("tier", "oficina"), "socket": "steps_r", "socket_left": "steps_l", "fit": "step",
            # tamanho real (origem = topo/costas/meio): o jogo estica pelo encaixe a partir dele (StepFit)
            "nominal_len": round(size.y, 3), "nominal_drop": round(-mn.z, 3), "nominal_out": round(mx.x, 3),
            "captures": CAPS, "broken_tilt": [0.0, 3.0], "replaces": p["part"],
        }
        if "deco" in p:
            entry.update({"style": "deco", "default_color": p["deco"], "has_sign": False, "sign_cell": -1,
                          "led_of": p["led_of"]})
        built[p["id"]] = (root, merged, entry)
        log(f"{p['id']:22s} tris={tris:5d} mats={mats} tam=({size.x:.3f} x {size.z:.3f} x {size.y:.3f})")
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
    sc.render.resolution_x, sc.render.resolution_y = 520, 420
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
        dist = max((mx - mn).length * 2.2, 1.2)
        for tag, night in (("day", False), ("night", True)):
            k = 0.10 if night else 1.0
            for ob, e in zip(lights, (4200, 3000, 1400)):
                ob.data.energy = e * k
            bg = sc.world.node_tree.nodes.get("Background")
            if bg:
                bg.inputs["Strength"].default_value = 0.2 if night else 2.0
            a, el = math.radians(58), math.radians(18)         # de fora (+X) e um pouco da frente (+Y)
            co.location = c + Vector((math.sin(a) * math.cos(el), math.cos(a) * math.cos(el), math.sin(el))) * dist
            co.rotation_euler = (c - co.location).to_track_quat("-Z", "Y").to_euler()
            path = os.path.abspath(os.path.join(OUT, "previews", f"t429_{pid}_{tag}.png"))
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            paths.append(path)
        for o in merged:
            o.hide_render = True
    P.contact_sheet(paths, os.path.abspath(os.path.join(OUT, "previews", "t429_sheet.png")), cols=4)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--no-preview", action="store_true")
    args = ap.parse_args(argv)
    scene.reset_scene()
    m = materials()
    todo = [p for p in PARTS if not args.only or p["id"] in args.only.split(",")]
    built = build_parts(todo, m)
    write_catalog([b[2] for b in built.values()])
    if not args.no_preview:
        previews(built)
    log("OK build_t429_steps:", len(built), "peças")


main()
