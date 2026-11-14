"""T-416: modelos da Meshy virando peças do jogo (usado por build_t416_daichi.py e build_t416_interior.py).

reduce_copy   cópia leve da malha: solda, colapso até o alvo de triângulos (com casca em voxels se travar), UV nova
bake_maps     cor / normal / emissão da malha ORIGINAL gravadas na leve (Cycles, lib/t390_meshy_mat.py); emissão só em
              números (vira máscara de luz por código, nunca textura)
face_hsv      cor média (HSV) de cada triângulo numa imagem pela UV
smooth_cls    tira ilhas de 1-2 triângulos de uma classe (vizinhos por aresta)
assign        materiais por classe (lista) e devolve os nomes usados
set_phase     fase da animação própria na UV.x dos triângulos de luz (o material de luz não tem textura)
split_by_mat  separa um objeto em um objeto por material (o .glb sai com uma superfície por objeto)
Determinístico: mesma entrada, mesma saída.
"""
from __future__ import annotations

import colorsys
import math
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector

from lib import t390_meshy_mat as MAT


def tri_count(me) -> int:
    me.calc_loop_triangles()
    return len(me.loop_triangles)


def coords(me) -> np.ndarray:
    co = np.empty(len(me.vertices) * 3, dtype=np.float64)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


def _collapse(ob, target: int) -> None:
    for _ in range(4):
        n = tri_count(ob.data)
        if n <= target:
            break
        md = ob.modifiers.new("dec", "DECIMATE")
        md.decimate_type = "COLLAPSE"
        md.use_collapse_triangulate = True
        md.ratio = max(1e-4, target / n * 0.97)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier=md.name)


def smart_uv(ob, margin: float = 0.004) -> None:
    me = ob.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    me.uv_layers.new(name="UVMap")
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=margin, area_weight=0.0,
                             correct_aspect=True, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def shade(me, angle_deg: float) -> None:
    for p in me.polygons:
        p.use_smooth = True
    if hasattr(me, "set_sharp_from_angle"):
        me.set_sharp_from_angle(angle=math.radians(angle_deg))


def drop_small_islands(ob, min_frac: float) -> int:
    """Apaga pedaços soltos com menos de `min_frac` dos triângulos (farelo da redução). Devolve quantos saíram."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.faces.ensure_lookup_table()
    seen = set()
    groups = []
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, grp = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            grp.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        groups.append(grp)
    total = len(bm.faces)
    kill = [f for g in groups if len(g) < total * min_frac for f in g]
    if kill:
        bmesh.ops.delete(bm, geom=kill, context="FACES")
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()
    return len(kill)


def reduce_copy(hi, name: str, target: int, sharp: float = 40.0, uv: bool = True, islands: float = 0.0):
    """Cópia leve de `hi` com `target` triângulos (UV nova)."""
    low = hi.copy()
    low.data = hi.data.copy()
    low.name = name
    bpy.context.scene.collection.objects.link(low)
    me = low.data
    while me.uv_layers:                         # as costuras da UV da Meshy travam o colapso
        me.uv_layers.remove(me.uv_layers[0])
    if me.has_custom_normals:
        bpy.context.view_layer.objects.active = low
        try:
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
        except RuntimeError as e:
            print("T416 aviso: normais próprias ficaram (%s)" % e)
    co = coords(me)
    span = float((co.max(0) - co.min(0)).max())
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=span * 2e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    _collapse(low, target)
    if tri_count(me) > target * 1.05:           # travou nas bordas abertas: casca em voxels (T-390) e reduz de novo
        rm = low.modifiers.new("vox", "REMESH")
        rm.mode = "VOXEL"
        rm.voxel_size = span / 300.0
        bpy.context.view_layer.objects.active = low
        bpy.ops.object.modifier_apply(modifier=rm.name)
        print("T416 colapso travou: voxels de %.1f mm" % (span / 300.0 * 1000), flush=True)
        _collapse(low, target)
    if islands > 0.0:
        print("T416 farelo apagado:", drop_small_islands(low, islands), "triângulos", flush=True)
    shade(me, sharp)
    if uv:
        smart_uv(low)
    return low


def maps_of(folder: str) -> dict:
    """Mapas soltos do refino da Meshy (base_color.png, normal.png, metallic.png, roughness.png, emission.png)."""
    out = {}
    for k, f in (("base", "base_color.png"), ("normal", "normal.png"), ("metallic", "metallic.png"),
                 ("roughness", "roughness.png"), ("emission", "emission.png")):
        p = os.path.join(folder, f)
        if os.path.exists(p):
            out[k] = p
    return out


def bake_maps(src, hi, low, sizes: dict, tmp: str, mid: str, cage: float, ray: float) -> dict:
    """Grava na `low` (UV pronta). sizes = {"base": px, "normal": px|0, "emit": px|0}. Devolve
    {"albedo": imagem, "normal": imagem|None, "alb_px": array sRGB, "emit_px": array sRGB|None}."""
    hi.data.materials.clear()
    hi.data.materials.append(src.mat)
    bmat = bpy.data.materials.new("__bake_target")
    bmat.use_nodes = True
    low.data.materials.clear()
    low.data.materials.append(bmat)
    out = {"normal": None, "emit_px": None}
    src.emit("base")
    col = MAT._bake("EMIT", hi, low, sizes["base"], cage, ray)
    col[..., :3] = MAT._to_srgb(col[..., :3])
    out["alb_px"] = col.copy()
    out["albedo"] = MAT._write(mid + "_albedo", col, os.path.join(tmp, mid + "_albedo.jpg"), "JPEG", False)
    if sizes.get("normal"):
        src.normal()
        nrm = MAT._bake("NORMAL", hi, low, sizes["normal"], cage, ray)
        out["normal"] = MAT._write(mid + "_nrm", nrm, os.path.join(tmp, mid + "_nrm.png"), "PNG", True)
    if sizes.get("emit") and "emission" in src.img:
        src.emit("emission")
        e = MAT._bake("EMIT", hi, low, sizes["emit"], cage, ray)
        e[..., :3] = MAT._to_srgb(e[..., :3])
        out["emit_px"] = e
    low.data.materials.clear()
    bpy.data.materials.remove(bmat)
    return out


def textured_material(name: str, albedo, normal, rough: float):
    """Material da parte com textura: cor gravada (+ normal), sem metal (no Compatibility o metal sem reflexo fica
    preto), rugosidade fixa."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = albedo
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Metallic"].default_value = 0.0
    b.inputs["Roughness"].default_value = rough
    if normal is not None:
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = normal
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    nt.nodes.active = t
    return m


def face_hsv(me, img: np.ndarray) -> np.ndarray:
    """(faces, 3) HSV médio de cada triângulo (7 pontos pela UV)."""
    h, w = img.shape[:2]
    uv = me.uv_layers.active.data
    bary = [(1 / 3, 1 / 3, 1 / 3), (0.6, 0.2, 0.2), (0.2, 0.6, 0.2), (0.2, 0.2, 0.6), (0.45, 0.45, 0.1),
            (0.1, 0.45, 0.45), (0.45, 0.1, 0.45)]
    out = np.zeros((len(me.polygons), 3), dtype=np.float32)
    for p in me.polygons:
        ls = list(p.loop_indices)[:3]
        a, b, c = (Vector(uv[i].uv) for i in ls)
        acc = np.zeros(3, dtype=np.float32)
        for (u, v, t) in bary:
            q = a * u + b * v + c * t
            x = min(w - 1, max(0, int(q.x * w)))
            y = min(h - 1, max(0, int(q.y * h)))
            acc += img[y, x, :3]
        r, g, bb = (float(x) for x in acc / len(bary))
        out[p.index] = colorsys.rgb_to_hsv(r, g, bb)
    return out


def neighbors(me) -> list:
    edge_faces: dict = {}
    for p in me.polygons:
        for ek in p.edge_keys:
            edge_faces.setdefault(ek, []).append(p.index)
    nb = [[] for _ in me.polygons]
    for fs in edge_faces.values():
        for a in fs:
            for b in fs:
                if a != b:
                    nb[a].append(b)
    return nb


def smooth_cls(me, cls: np.ndarray, passes: int = 2, keep=()) -> np.ndarray:
    """Triângulo sem nenhum vizinho da mesma classe vira a classe da maioria dos vizinhos (classes em `keep` ficam)."""
    nb = neighbors(me)
    for _ in range(passes):
        new = cls.copy()
        for i, ns in enumerate(nb):
            if len(ns) < 2 or int(cls[i]) in keep:
                continue
            vals, cnt = np.unique(cls[ns], return_counts=True)
            k = int(vals[np.argmax(cnt)])
            if k != cls[i] and cnt.max() >= 2 and not np.any(cls[ns] == cls[i]):
                new[i] = k
        cls = new
    return cls


def grow_cls(me, cls: np.ndarray, k: int, rings: int) -> np.ndarray:
    """Aumenta a classe `k` em `rings` anéis de vizinhos (olho aceso pequeno demais depois da redução)."""
    nb = neighbors(me)
    for _ in range(rings):
        new = cls.copy()
        for i, ns in enumerate(nb):
            if cls[i] != k and any(cls[j] == k for j in ns):
                new[i] = k
        cls = new
    return cls


def assign(me, cls: np.ndarray, mats: list) -> list:
    """Material por classe (índice em `mats`); tira os materiais sem triângulo. Devolve os nomes usados."""
    used = sorted(set(int(c) for c in cls))
    remap = {u: i for i, u in enumerate(used)}
    me.materials.clear()
    for u in used:
        me.materials.append(mats[u])
    me.polygons.foreach_set("material_index", np.array([remap[int(c)] for c in cls], dtype=np.int32))
    me.update()
    return [mats[u].name for u in used]


def set_phase(me, mat_names: tuple, phase_of) -> int:
    """UV.x = fase (0..1) dos triângulos com material em `mat_names` (fase pelo centro: phase_of(Vector))."""
    uv = me.uv_layers.active.data
    names = [m.name if m else "" for m in me.materials]
    n = 0
    for p in me.polygons:
        if names[p.material_index] in mat_names:
            ph = float(phase_of(p.center))
            for li in p.loop_indices:
                uv[li].uv = (ph, 0.5)
            n += 1
    return n


def split_by_mat(ob, prefix: str) -> list:
    """Um objeto por material, nomeados prefix + nome do material."""
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    if len(ob.data.materials) > 1:
        bpy.ops.mesh.separate(type="MATERIAL")
    out = [o for o in bpy.context.selected_objects]
    for o in out:
        o.name = prefix + o.data.materials[0].name
        o.data.name = o.name
    return sorted(out, key=lambda o: o.name)
