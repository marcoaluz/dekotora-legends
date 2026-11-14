"""T-416: as 2 peças-herói da Meshy (T-413) viram peças EXCLUSIVAS do Daichi Shirogane (`boss_oyabun`), ao lado das
da T-399 (que continuam como alternativa):
  grille_ryujin_daichi   grade: a CABEÇA DE DRAGÃO dourada refinada (emblema no meio, grupo CEN_: não deforma) sobre
                         laca preta com lâminas e moldura de ouro, NEON de contorno (papel deco_neon, vermelho de fábrica),
                         contorno de LED por fora; os OLHOS (emissão da Meshy) viram luz própria (lamp_tail: acendem à
                         noite, sem piscar)
  roofbox_shrine_daichi  segunda parte do teto: o SANTUÁRIO-PAGODE com o dragão enrolado sobre um baú de laca; as
                         lanternas do santuário (emissão da Meshy) + 2 lanternas de pedra nas pontas + o contorno de neon
                         acendem EM ONDA da esquerda para a direita (light_anim "wave", fase na UV.x)

Uso (raiz do projeto; UMA peça por processo, um programa por vez: a malha original tem 1,4 milhão de faces):
    blender -b --factory-startup -P blender/scripts/build_t416_daichi.py -- --only ID [--no-preview]

Para cada peça: importa o refino (GLB + pasta _textures, nunca alterados), vira a frente para +Y (convenção das peças),
escala e encaixa nas medidas da peça da T-399 do mesmo encaixe; reduz (colapso) para o LOD0 e o LOD1; UV nova; grava a
cor e a normal da malha original na leve (bake, lib/t390_meshy_mat.py) e lê a emissão da Meshy só como máscara;
cada triângulo vira ouro do jogo (paint_gold, brilha de dia e de noite), textura (preto/vermelho/marfim) ou luz.
Gera game/assets/vehicles/dekotora/accessories/boss_t416/<id>.glb, lod/<id>_lod1.glb, <id>.json, a entrada do
catalog.json e as prévias (previews/t416_<id>_day.png no jogo; noite e folha em docs/capturas_t416/).
"""
from __future__ import annotations

import json
import math
import os
import shutil
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import grille_horn_t234 as G, roof_t382 as R, t211_kit as K, t399_kit as X  # noqa: E402
from lib import mesh3d as M  # noqa: E402
from lib import t390_meshy_mat as MAT  # noqa: E402
from lib import t407_wheel_geo as WG  # noqa: E402
from lib import t407_wheel_mat as WM  # noqa: E402
from lib import t416_meshy as T  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = "game/assets/vehicles/dekotora"
FOLDER = "accessories/boss_t416"
SRC = os.path.join(ROOT, "docs", "capturas", "novos", "chefes_t413")
TMP = os.path.join(ROOT, "blender", "renders", "t416", "tmp")
SHEETS = os.path.join(ROOT, "docs", "capturas_t416")
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; T-413 refino, encaixe T-416, 2026-11-14)"
CAPS = "pedido do Marco (T-416, 2026-11-14): peças da Meshy aprovadas; PRECISA TER NEON E LUZ"
LOD_M = 15.0
# tamanhos das texturas (ETC2 no APK): cor 1024, normal 512; LOD1 só cor 256; emissão = máscara (não vai para o jogo)
TEX = {"base": 1024, "normal": 512, "emit": 512}
LOD_TEX = 256
ROUGH = 0.34                                  # laca (preto/vermelho) e marfim: rugosidade fixa, sem metal
W_BOX, D_BOX, H_BOX = 1.92, 0.80, 0.10        # baú de laca debaixo do santuário (T-399: 1,92 x 0,78)
# altura total <= a do baú da T-399 (0,67 m): mais alto não cabe em cima do deque nas cabines altas (stack_max_y)

PARTS = {
    "grille_ryujin_daichi": {
        "src": "refinado_p1_dragao_grade", "kind": "grille", "tris": 7000, "lod": 1500, "height": 0.76, "depth": 0.094,
        "y0": 0.018, "lamp": "lamp_tail", "alt_of": "grille_ryu_daichi",
        # a cabeça é quase toda ouro do jogo (matcap, sem textura): a textura só cobre preto/marfim/vermelho
        "tex": {"base": 512, "normal": 256},
        "name": "Grade da cabeça do dragão de ouro", "en": "Golden dragon head grille", "meshy_task": "01a1dbbb-27fb-74b0-9421-6b6e737fb8a8"},
    "roofbox_shrine_daichi": {
        "src": "refinado_p3_bau_dragao", "kind": "roofbox", "tris": 9000, "lod": 2000, "depth": 0.58,
        "lamp": "lamp_ruby", "alt_of": "roofbox_ryu_daichi",
        "name": "Baú do santuário do dragão", "en": "Dragon shrine roof box", "meshy_task": "01a1dbbb-32db-72bb-a4c4-9a1faa6fcafc"},
}


def log(*a):
    print("[t416]", *a, flush=True)


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"only": "", "preview": True}
    i = 0
    while i < len(a):
        if a[i] == "--only":
            o["only"] = a[i + 1]
            i += 2
            continue
        if a[i] == "--no-preview":
            o["preview"] = False
        i += 1
    return o


# ---------------------------------------------------------------- malha da Meshy no lugar da peça

def place_hi(me, p: dict) -> dict:
    """Frente para +Y (a Meshy olha para -Y), escala e posição da peça. Devolve as medidas."""
    me.transform(Matrix.Rotation(math.pi, 4, "Z"))
    co = T.coords(me)
    lo, hi = co.min(0), co.max(0)
    size = hi - lo
    if p["kind"] == "grille":                  # emblema: altura fixa, achatado em relevo até `depth` (costas em y0)
        s = p["height"] / size[2]
        f = p["depth"] / (size[1] * s)
        mat = Matrix.Translation((0.0, p["y0"], 0.0)) @ Matrix.Diagonal((s, s * f, s, 1.0)) @ \
            Matrix.Translation((-(lo[0] + hi[0]) / 2, -lo[1], -(lo[2] + hi[2]) / 2))
    else:                                       # santuário: fundo `depth`, centrado no baú, apoiado na tampa
        s = p["depth"] / size[1]
        f = 1.0
        mat = Matrix.Translation((0.0, D_BOX / 2, H_BOX)) @ Matrix.Diagonal((s, s, s, 1.0)) @ \
            Matrix.Translation((-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2]))
    me.transform(mat)
    co = T.coords(me)
    return {"scale": round(s, 5), "flatten_y": round(f, 4), "min": [round(float(x), 4) for x in co.min(0)],
            "max": [round(float(x), 4) for x in co.max(0)]}


def classify(me, alb: np.ndarray, emit: np.ndarray | None, p: dict) -> np.ndarray:
    """0 = textura, 1 = ouro (paint_gold), 2 = luz. Ouro pela cor gravada; luz pela EMISSÃO da Meshy."""
    hsv = T.face_hsv(me, alb)
    cls = np.zeros(len(me.polygons), dtype=np.int32)
    gold = (hsv[:, 0] >= 0.05) & (hsv[:, 0] <= 0.17) & (hsv[:, 1] >= 0.30) & (hsv[:, 2] >= 0.55)
    cls[gold] = 1
    if emit is not None:
        e = T.face_hsv(me, emit)
        if p["kind"] == "grille":               # olhos e brasas: vermelho forte na emissão OU na cor gravada (o resto
            lit = (e[:, 2] >= 0.45) & (e[:, 1] >= 0.55) & ((e[:, 0] <= 0.17) | (e[:, 0] >= 0.93))   # da emissão = cor apagada)
            lit |= (hsv[:, 1] >= 0.62) & (hsv[:, 2] >= 0.42) & ((hsv[:, 0] <= 0.035) | (hsv[:, 0] >= 0.95))
            log("luz: %d pela emissão/cor de %d triângulos" % (int(lit.sum()), len(lit)))
        else:                                   # lanternas: a única coisa acesa (o resto é preto)
            thr = 0.02                          # (a emissão das lanternas é fraca: p97 ~0,04; o resto é 0)
            lit = e[:, 2] >= thr
            log("emissão: p50 %.3f p90 %.3f p97 %.3f p99 %.3f limiar %.3f" % tuple(
                [float(np.percentile(e[:, 2], q)) for q in (50, 90, 97, 99)] + [thr]))
        cls[lit] = 2
    cls = T.smooth_cls(me, cls, 2, keep=(2,))
    if p["kind"] == "grille":
        pass                                    # (crescer o olho um anel virou mancha: sem crescer)
    return cls


def meshy_part(hi, src, p: dict, pid: str, tmp: str, lod: bool, m: dict, gold_ref=None):
    """Malha leve da Meshy com os materiais por triângulo. Devolve (objetos, contagem por material, cls)."""
    target = p["lod"] if lod else p["tris"]
    low = T.reduce_copy(hi, pid + ("_lod1" if lod else ""), target, 40.0, True, islands=0.0004)
    span = float((T.coords(low.data).max(0) - T.coords(low.data).min(0)).max())
    cage, ray = span * 0.02, span * 0.05
    mid = "t416_" + pid + ("_lod1" if lod else "")
    sizes = {"base": LOD_TEX, "normal": 0, "emit": 0} if lod else dict(TEX, **p.get("tex", {}))
    b = T.bake_maps(src, hi, low, sizes, tmp, mid, cage, ray)
    tex = T.textured_material(mid, b["albedo"], b["normal"], ROUGH)
    tex.diffuse_color = (*[float(x) for x in b["alb_px"][..., :3].reshape(-1, 3).mean(0) ** 2.2], 1.0)
    if lod and gold_ref is not None:            # LOD1: a classe do triângulo do LOD0 mais perto
        cls = WM.transfer(low.data, gold_ref[0].data, gold_ref[1])
    else:
        cls = classify(low.data, b["alb_px"], b["emit_px"], p)
    names = T.assign(low.data, cls, [tex, m["gold"], m[p["lamp"]]])
    if p["kind"] == "roofbox":
        n = T.set_phase(low.data, (p["lamp"],), lambda c: phase_x(c.x))
        log("lanternas do santuário com fase:", n, "triângulos")
    counts = {nm: int((np.array([q.material_index for q in low.data.polygons]) == i).sum()) for i, nm in enumerate(names)}
    return low, counts, cls


def phase_x(x: float) -> float:
    return min(1.0, max(0.0, (x + W_BOX / 2) / W_BOX))


# ---------------------------------------------------------------- peças do jogo em volta (kit da T-399)

def kit_grille(m: dict) -> list:
    o = [G._back(m)] + G._frame(m, m["gold"], bar=0.06, depth=0.06)
    n = 7
    for k in range(n):                          # lâminas de ouro (aparecem dos lados da cabeça)
        z = -G.GH / 2 + 0.10 + k * (G.GH - 0.20) / (n - 1)
        o.append(M.box(f"slat_{k}", (G.GW - 0.14, 0.030, 0.024), (0, 0.030, z), m["gold"], bevel=0.005, seg=1, rot=(-25, 0, 0)))
    iw, ih, t = G.GW / 2 - 0.075, G.GH / 2 - 0.075, 0.014     # neon de contorno por dentro da moldura
    for k, (sx, sz, x, z) in enumerate(((2 * iw, t, 0, ih), (2 * iw, t, 0, -ih), (t, 2 * ih - t, iw, 0), (t, 2 * ih - t, -iw, 0))):
        o.append(M.box(f"neon_{k}", (sx, 0.012, sz), (x, 0.060, z), m["neon"], bevel=0.0, seg=1))
    o += G._led_ring(m)
    return o


def _torou(m, cx, cy, z0, name) -> list:
    """Lanterna de pedra (tōrō) em laca e ouro com a luz no meio (fase pela posição)."""
    o = [R.lathe(name + "_post", [(0.0, z0), (0.045, z0), (0.045, z0 + 0.02), (0.022, z0 + 0.03), (0.022, z0 + 0.20),
                                  (0.0, z0 + 0.20)], 8, cx, cy, m["body"])]
    o.append(R.lathe(name + "_seat", [(0.0, z0 + 0.19), (0.07, z0 + 0.19), (0.07, z0 + 0.21), (0.0, z0 + 0.21)], 8, cx, cy, m["gold"]))
    o.append(X.phase(R.lathe(name + "_lamp", [(0.0, z0 + 0.21), (0.05, z0 + 0.21), (0.06, z0 + 0.27), (0.05, z0 + 0.33),
                                              (0.0, z0 + 0.33)], 8, cx, cy, m["lamp_ruby"]), phase_x(cx)))
    o.append(R.lathe(name + "_roof", [(0.0, z0 + 0.32), (0.10, z0 + 0.32), (0.10, z0 + 0.335), (0.03, z0 + 0.38),
                                      (0.012, z0 + 0.42), (0.0, z0 + 0.42)], 8, cx, cy, m["gold"]))
    return o


def kit_roofbox(m: dict) -> list:
    W, D, H = W_BOX, D_BOX, H_BOX
    o = [K.wedge_box("box", W, D, H, 0.03, m["body"], bevel=0.015)]
    o.append(X.box("trim_f", -W / 2 + 0.03, W / 2 - 0.03, D - 0.024, D - 0.002, 0.060, 0.076, m["gold"]))
    o.append(X.box("trim_b", -W / 2 + 0.03, W / 2 - 0.03, -0.008, 0.004, 0.060, 0.076, m["gold"]))
    n = 18                                      # neon de contorno da frente e de trás, em pedaços (a onda anda)
    for side, (y0, y1) in (("f", (D - 0.010, D + 0.008)), ("b", (-0.010, 0.002))):
        for k in range(n):
            x0 = -W / 2 + 0.05 + k * (W - 0.10) / n
            x1 = x0 + (W - 0.10) / n - 0.012
            o.append(X.phase(X.box(f"neon_{side}{k}", x0, x1, y0, y1, 0.030, 0.050, m["neon"]), phase_x((x0 + x1) / 2)))
    for sd in (-1, 1):                          # lados: neon inteiro (fase da ponta)
        x0, x1 = (W / 2 - 0.002, W / 2 + 0.008) if sd > 0 else (-W / 2 - 0.008, -W / 2 + 0.002)
        o.append(X.phase(X.box(f"neon_s{sd}", x0, x1, 0.05, D - 0.06, 0.030, 0.050, m["neon"]), phase_x(sd * W / 2)))
        o += X.kamon(f"kamon{sd}", (sd * W / 2, D * 0.5, H * 0.55), "+X" if sd > 0 else "-X", 0.038, m, depth=0.010)
    hw, hd, cy = 0.33, 0.32, D / 2               # neon em volta do santuário (na tampa), 4 lados em pedaços
    k = 0
    for (xa, xb, ya, yb) in ((-hw, hw, cy + hd, cy + hd + 0.014), (-hw, hw, cy - hd - 0.014, cy - hd),
                             (-hw - 0.014, -hw, cy - hd, cy + hd), (hw, hw + 0.014, cy - hd, cy + hd)):
        segs = 6
        for j in range(segs):
            if xb - xa > yb - ya:
                a0 = xa + j * (xb - xa) / segs
                b = (a0, a0 + (xb - xa) / segs - 0.01, ya, yb)
            else:
                a0 = ya + j * (yb - ya) / segs
                b = (xa, xb, a0, a0 + (yb - ya) / segs - 0.01)
            o.append(X.phase(X.box(f"ring_{k}_{j}", b[0], b[1], b[2], b[3], H, H + 0.012, m["neon"]), phase_x((b[0] + b[1]) / 2)))
        k += 1
    for sd in (-1, 1):
        o += _torou(m, sd * 0.68, D * 0.5, H, f"torou{sd}")
    return o


# ---------------------------------------------------------------- montagem, saída e catálogo

def assemble(pid: str, meshy_objs: list, kit: list, cen: bool, tag: str) -> tuple:
    M.apply_transforms(kit)
    for o in kit:
        if not o.data.uv_layers:
            M.uv_world(o, tile=0.5)
    M.smooth(kit, 35.0)
    head = []
    for o in meshy_objs:
        o.name = ("CEN_" if cen else "") + o.name
        head.append(o)
    merged = M.join_by_material(kit, prefix=f"{pid}{tag}_")
    groups = {}
    for o in head:
        groups.setdefault(o.data.materials[0].name, []).append(o)
    for mat, lst in sorted(groups.items()):
        merged += M.join_by_material(lst, prefix=f"{pid}{tag}_{'CEN_' if cen else 'MSH_'}")
    for o in merged:                            # sem triângulo degenerado (o teste do jogo confere)
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bad = [f for f in bm.faces if f.calc_area() < 2e-8]          # (MeshAudit.AREA_EPS = 1e-8 m2 no jogo)
        if bad:
            bmesh.ops.delete(bm, geom=bad, context="FACES")
        bm.to_mesh(o.data)
        bm.free()
        o.data.update()
    root = bpy.data.objects.new(pid + tag, None)
    bpy.context.scene.collection.objects.link(root)
    for o in merged:
        o.parent = root
    return root, merged


def export(path: str, objs: list) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="AUTO", export_tangents=True, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT")


def entry(pid: str, p: dict, mn, mx, tris: int, tris_lod: int, mats: list, info: dict) -> dict:
    size = mx - mn
    e = {"id": pid, "name": p["name"], "category": "front" if p["kind"] == "grille" else "lighting",
         "model": f"res://assets/vehicles/dekotora/{FOLDER}/{pid}.glb",
         "model_lod": f"res://assets/vehicles/dekotora/{FOLDER}/lod/{pid}_lod1.glb", "lod_m": LOD_M,
         "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
         "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
         "triangles": tris, "triangles_lod": tris_lod,
         "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
         "materials_available": {}, "customizable": None,
         "preview": f"res://assets/vehicles/dekotora/previews/t416_{pid}_day.png", "license": LICENSE, "fit_warnings": [],
         "tier": "oficina", "style": "deco", "default_color": "preto_vermelho", "has_sign": False, "sign_cell": -1,
         "captures": CAPS, "pods": 0, "stack": None, "rare": True, "boss_t416": "boss_oyabun", "alt_of": p["alt_of"],
         "meshy": {"task": p["meshy_task"], "source": p["src"], "scale": info["scale"], "flatten_y": info["flatten_y"]}}
    if p["kind"] == "grille":
        e.update({"mount_point": "SOCKET_grille", "mount_point_left": None, "mirror_for_left": False, "socket": "grille",
                  "fit": "grille", "nominal": [1.3, 0.8, 0.09], "nominal_w": 1.3, "broken_tilt": [2.0, 5.0]})
    else:
        e.update({"mount_point": "SOCKET_andon", "mount_point_left": None, "mirror_for_left": False, "socket": "andon",
                  "fit": "uniform", "nominal_w": round(size.x, 3), "stack": {"kind": "roofbox", "base": False},
                  "roofbox": "box", "deck_tail": False, "light_anim": "wave"})
    return e


def write_catalog(e: dict) -> None:
    path = os.path.join(ROOT, OUT, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    acc = data["accessories"]
    for i, x in enumerate(acc):
        if x["id"] == e["id"]:
            acc[i] = e
            break
    else:
        acc.append(e)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    log("catálogo:", e["id"], len(acc), "peças")


VIEW = {"grille": [(335, 10, 2.6), (300, 30, 2.2)], "roofbox": [(325, 22, 3.6), (40, 18, 3.4)]}


def previews(pid: str, kind: str, show: list, hide: list, m: dict) -> list:
    from lib.part_preview import setup_render, set_night, shoot
    co, lights = setup_render((480, 360))
    K.recolor(m, "#15171c", "#15171c", "#ff2d4a", "#ff2d4a")       # preto_vermelho (a cor de fábrica)
    paths = []
    for o in hide:
        o.hide_render = True
    for o in show:
        o.hide_render = False
    mn, mx = M.bounds(show)
    for vi, (az, el, dist) in enumerate(VIEW[kind]):
        for tag, night in (("dia", False), ("noite", True)):
            set_night(lights, night)
            if vi == 0 and not night:
                path = os.path.join(ROOT, OUT, "previews", f"t416_{pid}_day.png")
            else:
                path = os.path.join(TMP, f"prev_{pid}_{vi}_{tag}.png")
            shoot(co, (mn + mx) / 2, az, el, dist, os.path.abspath(path))
            paths.append(os.path.abspath(path))
    set_night(lights, False)
    return paths


def convert(pid: str, p: dict, o: dict) -> None:
    folder = os.path.join(SRC, p["src"] + "_textures")
    hi = WG.import_glb(os.path.join(SRC, p["src"] + ".glb"))
    n_src = T.tri_count(hi.data)
    info = place_hi(hi.data, p)
    hi.name = "__hi"
    log(pid, "original", n_src, "triângulos; medidas", json.dumps(info))
    tmp = os.path.join(TMP, pid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    MAT.find_maps = T.maps_of
    src = MAT.Source(folder, "__src")
    for mt in list(bpy.data.materials):
        if mt is not src.mat:
            bpy.data.materials.remove(mt)
    MAT.setup_cycles()
    m = X.materials(None)
    m["lamp_tail"] = K._mat("lamp_tail", "#ff2a2a", 0.0, 0.4, 2.5)
    m["lamp_ruby"] = K._mat("lamp_ruby", "#ff2d4a", 0.0, 0.4, 2.5)
    low, counts0, cls0 = meshy_part(hi, src, p, pid, tmp, False, m)
    lod, counts1, _ = meshy_part(hi, src, p, pid, tmp, True, m, gold_ref=(low, cls0))
    src.free()
    bpy.data.objects.remove(hi, do_unlink=True)
    cen = p["kind"] == "grille"
    kit0 = kit_grille(m) if cen else kit_roofbox(m)
    kit1 = kit_grille(m) if cen else kit_roofbox(m)
    root0, objs0 = assemble(pid, T.split_by_mat(low, "msh_"), kit0, cen, "")
    root1, objs1 = assemble(pid, T.split_by_mat(lod, "msh_"), kit1, cen, "_lod1")
    mn, mx = M.bounds(objs0)
    tris0, tris1 = M.count_tris(objs0), M.count_tris(objs1)
    mats = sorted({s.material.name for ob in objs0 for s in ob.material_slots if s.material})
    out = os.path.join(ROOT, OUT, FOLDER, pid + ".glb")
    export(out, [root0] + objs0)
    lp = os.path.join(ROOT, OUT, FOLDER, "lod", pid + "_lod1.glb")
    export(lp, [root1] + objs1)
    e = entry(pid, p, mn, mx, tris0, tris1, mats, info)
    write_catalog(e)
    meta = {"id": pid, "task": "T-416", "meshy_task": p["meshy_task"], "source": p["src"], "source_tris": n_src,
            "tris": tris0, "lod1_tris": tris1, "meshy_tris": [sum(counts0.values()), sum(counts1.values())],
            "material_tris": counts0, "lod1_material_tris": counts1, "place": info, "lod_m": LOD_M,
            "textures": {"albedo": dict(TEX, **p.get("tex", {}))["base"], "normal": dict(TEX, **p.get("tex", {}))["normal"], "lod1_albedo": LOD_TEX,
                         "emission": "só máscara de luz (classes), não vai para o jogo"},
            "glb_bytes": os.path.getsize(out), "lod1_glb_bytes": os.path.getsize(lp), "license": LICENSE}
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    log(pid, "LOD0 %d tri (Meshy %s), LOD1 %d tri (Meshy %s), tam %.2f x %.2f x %.2f m" % (
        tris0, json.dumps(counts0), tris1, json.dumps(counts1), (mx - mn).x, (mx - mn).y, (mx - mn).z))
    if o["preview"]:
        p0 = previews(pid, p["kind"], objs0, objs1, m)
        mn1, mx1 = M.bounds(objs1)
        for ob in objs1:                        # LOD1 no mesmo lugar, uma vista de dia/noite
            ob.hide_render = False
        for ob in objs0:
            ob.hide_render = True
        from lib.part_preview import setup_render, set_night, shoot
        co, lights = setup_render((480, 360))
        p1 = []
        for tag, night in (("dia", False), ("noite", True)):
            set_night(lights, night)
            path = os.path.abspath(os.path.join(TMP, f"prev_{pid}_lod1_{tag}.png"))
            az, el, dist = VIEW[p["kind"]][0]
            shoot(co, (mn1 + mx1) / 2, az, el, dist, path)
            p1.append(path)
        from lib import preview as P
        os.makedirs(SHEETS, exist_ok=True)
        sheet = os.path.join(SHEETS, f"t416_blender_{pid}.png")
        P.contact_sheet(p0 + p1, sheet, cols=2)
        log("folha:", sheet)
    log("OK", pid)


def main() -> None:
    o = args()
    ids = [s for s in o["only"].split(",") if s]
    if len(ids) != 1 or ids[0] not in PARTS:
        raise SystemExit("ERRO: use --only com UM destes ids: " + ", ".join(PARTS))
    convert(ids[0], PARTS[ids[0]], o)


main()
