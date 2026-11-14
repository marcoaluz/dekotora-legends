"""T-416: 3 peças de INTERIOR da Meshy (lote T-415, sem textura) viram peças da loja (InteriorParts, T-391):
  seat_velvet_t416      banco capitonê: VELUDO ROXO profundo, base de metal, FRISOS DOURADOS nas bordas do encosto e do
                        assento e uma FITA DE LED rosa (neon discreto) ao lado de cada friso
  chandelier_t416       lustre com borlas: copa, telhado e borla de OURO, a lanterna ACESA (âmbar, ilumina a cabine à
                        noite: o jogo põe a luz da cabine no centro dela, chave "lamp" do .json) e os CRISTAIS pendurados
  shifter_dragon_t416   câmbio: o dragão de OURO sobre a rocha de laca preta, OLHOS VERMELHOS acesos (2 contas nossas
                        assentadas por raio na cara do dragão)

Os materiais são as CHAVES do CockpitLook (game/scripts/road3d/cockpit/cockpit_look.gd): o jogo troca cada superfície
pelo material da cabine (mesmo shader, sol, sombra, luz da noite); as luzes (neon, lantern, crystal, eye_red) acendem
com o farol como as outras luzes da cabine. Nada de textura (o modelo da Meshy veio cinza).

Uso (raiz do projeto):  blender -b --factory-startup -P blender/scripts/build_t416_interior.py -- [--only id,id]
Gera game/assets/vehicles/dekotora/interior/meshy_t416/<id>.glb, lod/<id>_lod1.glb, <id>.json e a folha
docs/capturas_t416/t416_blender_interior.png. Eixos do jogo: frente -Z (banco), +Z = virado para o motorista
(câmbio), pivô na base (banco, câmbio) ou no topo (lustre). Determinístico.
"""
from __future__ import annotations

import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t399_kit as X  # noqa: E402
from lib import mesh3d as M  # noqa: E402
from lib import t416_meshy as T  # noqa: E402
from lib import t407_wheel_geo as WG  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t415")
DIR = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior", "meshy_t416")
SHEETS = os.path.join(ROOT, "docs", "capturas_t416")
TMP = os.path.join(ROOT, "blender", "renders", "t416", "interior")
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; T-415 smart topology, peça T-416, 2026-11-14)"
# cor de cada chave só para a folha do Blender (no jogo quem pinta é o CockpitLook)
KEYS = {"velvet_purple": ("#3d1460", 0.0, 0.85, 0.0), "metal": ("#3b3d42", 0.6, 0.45, 0.0), "gold": ("#d9aa45", 1.0, 0.25, 0.0),
        "neon": ("#ff4fd8", 0.0, 0.4, 3.0), "lantern": ("#ffbe6a", 0.0, 0.4, 3.0), "crystal": ("#fff0d8", 0.2, 0.05, 0.6),
        "lacquer": ("#0e0e12", 0.3, 0.25, 0.0), "eye_red": ("#ff2a2a", 0.0, 0.4, 4.0)}

MODELS = {
    "seat_velvet_t416": {"src": "d2_banco_veludo.glb", "tris": 4300, "lod": 1100, "front": [0, 0, -1], "pivot": "base",
                         "height": 1.15, "meshy_task": "01a1dbba-dcec-70f8-b02c-c37222113ce4"},
    "chandelier_t416": {"src": "d1_lustre_borlas.glb", "tris": 4200, "lod": 1100, "front": [0, 0, -1], "pivot": "top",
                        "height": 0.36, "meshy_task": "01a1dbba-d1a9-7784-bc4a-79fcd3d5bd3f"},
    "shifter_dragon_t416": {"src": "d3_cambio_dragao.glb", "tris": 3000, "lod": 900, "front": [0, 0, 1], "pivot": "base",
                            "height": 0.11, "meshy_task": "01a1dbba-e695-776e-9ee6-76255f6a4ab1"},
}


def log(*a):
    print("[t416i]", *a, flush=True)


def mat(key: str):
    m = bpy.data.materials.get(key)
    if m is not None:
        return m
    hx, metal, rough, emit = KEYS[key]
    c = tuple(int(hx[i:i + 2], 16) / 255.0 for i in (1, 3, 5))
    lin = tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*lin, 1.0)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*lin, 1.0)
        b.inputs["Emission Strength"].default_value = emit
    m.diffuse_color = (*lin, 1.0)
    return m


# ---------------------------------------------------------------- orientação, escala e pivô

def place(me, p: dict, mid: str) -> float:
    """Banco: frente para +Y (Godot -Z). Câmbio: cara para -Y (Godot +Z, olha o motorista). Lustre: tanto faz.
    Escala pela altura `height`; pivô na base (centro do chão) ou no topo (gancho)."""
    if mid == "seat_velvet_t416":
        me.transform(Matrix.Rotation(math.pi, 4, "Z"))
    co = T.coords(me)
    lo, hi = co.min(0), co.max(0)
    s = p["height"] / (hi[2] - lo[2])
    cx, cy = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2
    if mid == "shifter_dragon_t416":           # pivô no meio da rocha (o corpo do dragão), não no meio do rabo
        cy = -0.13
    z = hi[2] if p["pivot"] == "top" else lo[2]
    me.transform(Matrix.Diagonal((s, s, s, 1.0)) @ Matrix.Translation((-cx, -cy, -z)))
    return s


# ---------------------------------------------------------------- materiais por triângulo (forma) + peças nossas

def classes(me, mid: str, s: float) -> list:
    """Chave do CockpitLook de cada triângulo (pela altura/raio medidos no modelo da Meshy, em unidades originais)."""
    out = []
    for p in me.polygons:
        c = p.center / s                        # volta às unidades da Meshy (altura 0,95)
        if mid == "seat_velvet_t416":
            out.append("metal" if c.z < 0.075 else "velvet_purple")      # base/trilhos (z < -0,40 no original)
        elif mid == "chandelier_t416":
            z = c.z + 0.476                     # (topo no pivô: volta ao centro do original)
            r = math.hypot(c.x, c.y)
            if z > 0.075:
                out.append("gold")              # gancho, florão e telhado
            elif z > -0.045:
                out.append("lantern")           # a lanterna (corpo aceso)
            elif z > -0.165:
                out.append("gold")              # anel e franja
            elif r > 0.05:
                out.append("crystal")           # cristais pendurados
            else:
                out.append("gold")              # borla
        else:
            base = c.z < 0.13 and c.y < 0.43    # rocha embaixo (z < -0,21 e antes do fim do rabo no original)
            out.append("lacquer" if base else "gold")
    return out


def _ray_line(bvh, pts_from, direction, off: float) -> list:
    out = []
    for q in pts_from:
        hit = bvh.ray_cast(Vector(q), Vector(direction))
        if hit[0] is not None:
            out.append(tuple(hit[0] + hit[1] * off))
    return out


def seat_trims(ob, s: float) -> list:
    """Frisos dourados + fita de LED rosa: encosto (2 linhas de pé, perto das abas) e assento (frente e 2 lados)."""
    bvh = BVHTree.FromObject(ob, bpy.context.evaluated_depsgraph_get())
    hw = 0.244 * s
    objs = []
    lines = []
    for sd in (-1, 1):                          # encosto: de baixo (assento) até a cabeça
        zs = np.linspace(0.31 * s, 0.74 * s, 12)
        for k, xf in (("gold", 0.80), ("neon", 0.70)):
            lines.append((k, _ray_line(bvh, [(sd * hw * xf, 2.0, z) for z in zs], (0, -1, 0), 0.004)))
        ys = np.linspace(0.02 * s, 0.33 * s, 10)  # assento: lados (de cima)
        for k, xf in (("gold", 0.80), ("neon", 0.70)):
            lines.append((k, _ray_line(bvh, [(sd * hw * xf, y, 2.0) for y in ys], (0, 0, -1), 0.004)))
    xs = np.linspace(-hw * 0.80, hw * 0.80, 12)      # assento: frente
    for k, z in (("gold", 0.235 * s), ("neon", 0.205 * s)):
        lines.append((k, _ray_line(bvh, [(x, 2.0, z) for x in xs], (0, -1, 0), 0.004)))
    for i, (k, pts) in enumerate(lines):
        if len(pts) < 3:
            log("aviso: friso", i, "com", len(pts), "pontos")
            continue
        r = 0.0065 if k == "gold" else 0.0035
        objs.append(X.sweep(f"trim_{i}", pts, lambda j, a, r=r: r, 5, mat(k)))
    return objs


def shifter_eyes(ob, s: float) -> list:
    """2 contas vermelhas acesas nos olhos (raio de frente, da cara do dragão para dentro)."""
    bvh = BVHTree.FromObject(ob, bpy.context.evaluated_depsgraph_get())
    out = []
    for sd in (-1, 1):
        q = Vector((sd * 0.040 * s, -2.0, (0.288 + 0.34) * s))
        hit = bvh.ray_cast(q, Vector((0, 1, 0)))
        if hit[0] is None:
            log("aviso: olho sem superfície", sd)
            continue
        c = hit[0] + hit[1] * 0.0015
        bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=5, radius=0.0042, location=c)
        e = bpy.context.active_object
        e.name = f"eye_{sd}"
        e.data.materials.append(mat("eye_red"))
        out.append(e)
    return out


# ---------------------------------------------------------------- saída

def godot_box(objs) -> tuple:
    pts = np.concatenate([T.coords(o.data) for o in objs])
    g = np.stack([pts[:, 0], pts[:, 2], -pts[:, 1]], axis=1)
    return g.min(0), g.max(0)


def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        o.data.transform(o.matrix_world)
        o.matrix_world = Matrix.Identity(4)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    ob.data.name = name
    return ob


def export(ob, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="NONE", export_texcoords=True, export_normals=True,
                              export_materials="EXPORT")


def build(mid: str, p: dict, lod: bool, src_ob):
    ob = T.reduce_copy(src_ob, mid + ("_lod1" if lod else ""), p["lod"] if lod else p["tris"], 35.0, False)
    s = ob["t416_scale"] = src_ob["t416_scale"]
    cls = classes(ob.data, mid, s)
    keys = sorted(set(cls))
    mats = [mat(k) for k in keys]
    idx = np.array([keys.index(k) for k in cls], dtype=np.int32)
    ob.data.materials.clear()
    for m in mats:
        ob.data.materials.append(m)
    ob.data.polygons.foreach_set("material_index", idx)
    ob.data.update()
    extra = []
    if mid == "seat_velvet_t416":
        extra = seat_trims(ob, s)
    elif mid == "shifter_dragon_t416":
        extra = shifter_eyes(ob, s)
    ob = join([ob] + extra, "M_" + mid + ("_lod1" if lod else ""))
    M.uv_world(ob, 1.0)                         # UV em metros: a trama do veludo / o veio do CockpitLook (escala da cabine)
    return ob


def convert(mid: str, p: dict) -> dict:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    src = WG.import_glb(os.path.join(SRC, p["src"]))
    for m in list(src.data.materials):
        src.data.materials.clear()
    n_src = T.tri_count(src.data)
    s = place(src.data, p, mid)
    src["t416_scale"] = s
    full = build(mid, p, False, src)
    lod = build(mid, p, True, src)
    bpy.data.objects.remove(src, do_unlink=True)
    lo, hi = godot_box([full])
    n0, n1 = T.tri_count(full.data), T.tri_count(lod.data)
    mats = {}
    for i, m in enumerate(full.data.materials):
        mats[m.name] = int(sum(1 for q in full.data.polygons if q.material_index == i))
    out = os.path.join(DIR, mid + ".glb")
    export(full, out)
    lp = os.path.join(DIR, "lod", mid + "_lod1.glb")
    export(lod, lp)
    info = {"id": mid, "task": "T-416", "class": "INTERIOR DA CABINE (loja)", "license": LICENSE, "meshy_task": p["meshy_task"],
            "source": p["src"], "source_tris": n_src, "tris": n0, "budget": 6000, "scale_from_source": round(s, 5),
            "size_m": [round(float(x), 4) for x in hi - lo], "aabb_min": [round(float(x), 4) for x in lo],
            "aabb_max": [round(float(x), 4) for x in hi], "pivot": p["pivot"], "front": p["front"],
            "axes": "Godot: +Y para cima, frente -Z, direita +X; metros", "look_keys": True, "materials": mats,
            "textures": {"rough_mean": 0.6}, "glb_bytes": os.path.getsize(out),
            "lod1": {"path": "res://assets/vehicles/dekotora/interior/meshy_t416/lod/%s_lod1.glb" % mid, "tris": n1,
                     "glb_bytes": os.path.getsize(lp)}}
    if mid == "chandelier_t416":                # luz da cabine no meio da lanterna (Godot, a partir do gancho)
        info["lamp"] = [0.0, round((0.015 - 0.476) * s, 4), 0.0]
    if mid == "shifter_dragon_t416":
        info["height"] = round(float(hi[1] - lo[1]), 4)
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(info, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    log(mid, "%d -> %d / LOD1 %d tri; %s; tam %s" % (n_src, n0, n1, json.dumps(mats), info["size_m"]))
    return {"full": full, "lod": lod}


def sheet(objs: list) -> None:
    from lib.part_preview import setup_render, set_night, shoot
    from lib import preview as P
    co, lights = setup_render((420, 420))
    paths = []
    views = {"seat_velvet_t416": [(20, 12, 3.4), (330, 25, 3.4)], "chandelier_t416": [(20, 5, 1.3), (60, 30, 1.3)],
             "shifter_dragon_t416": [(200, 8, 0.45), (240, 15, 0.45)]}
    for mid, ob in objs:
        for o in bpy.context.scene.objects:
            if o.type == "MESH":
                o.hide_render = o is not ob
        lo = Vector(T.coords(ob.data).min(0).tolist())
        hi = Vector(T.coords(ob.data).max(0).tolist())
        for vi, (az, el, dist) in enumerate(views[mid]):
            for tag, night in (("dia", False), ("noite", True)):
                set_night(lights, night)
                path = os.path.abspath(os.path.join(TMP, f"{mid}_{vi}_{tag}.png"))
                shoot(co, (lo + hi) / 2, az, el, dist, path)
                paths.append(path)
    os.makedirs(SHEETS, exist_ok=True)
    P.contact_sheet(paths, os.path.join(SHEETS, "t416_blender_interior.png"), cols=4)
    log("folha:", os.path.join(SHEETS, "t416_blender_interior.png"))


PART_OF = {"seat_velvet_t416": "int_seat_velvet_t416", "chandelier_t416": "int_chandelier_t416",
           "shifter_dragon_t416": "int_shift_dragon_t416"}
THUMBS = os.path.join(ROOT, "game", "assets", "ui", "thumbs", "parts")


def thumb(mid: str, ob) -> None:
    """Miniatura da garagem (320x200, fundo transparente, como as da T-271): a peça de interior não monta por fora do
    caminhão, então a miniatura sai daqui (mesmas cores da folha; no jogo o CockpitLook pinta igual)."""
    from lib.part_preview import setup_render, set_night, shoot
    co, lights = setup_render((320, 200))
    set_night(lights, False)
    sc = bpy.context.scene
    sc.render.film_transparent = True
    for o in sc.objects:
        if o.type == "MESH":
            o.hide_render = o is not ob
    lo = Vector(T.coords(ob.data).min(0).tolist())
    hi = Vector(T.coords(ob.data).max(0).tolist())
    az = {"seat_velvet_t416": 25, "chandelier_t416": 20, "shifter_dragon_t416": 205}[mid]
    dist = (hi - lo).length * 2.6
    os.makedirs(THUMBS, exist_ok=True)
    shoot(co, (lo + hi) / 2, az, 14, dist, os.path.join(THUMBS, PART_OF[mid] + ".png"), lens=60)
    sc.render.film_transparent = False
    log("miniatura:", PART_OF[mid])


def main() -> None:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    only = a[a.index("--only") + 1].split(",") if "--only" in a else list(MODELS)
    os.makedirs(TMP, exist_ok=True)
    built = []
    for mid in only:
        r = convert(mid, MODELS[mid])
        # (a próxima importação limpa a cena: grava a folha deste modelo antes)
        sheet([(mid, r["full"])])
        thumb(mid, r["full"])
        os.replace(os.path.join(SHEETS, "t416_blender_interior.png"), os.path.join(SHEETS, f"t416_blender_{mid}.png"))
        built.append(mid)
    log("OK", built)


main()
