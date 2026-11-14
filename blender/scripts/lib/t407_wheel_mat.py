"""T-407: materiais das rodas da Meshy por código (usado por build_t407_wheels.py): cada triângulo da malha leve vira
cromo, dourado, luz (máscara neon) ou textura pela textura gravada; a aba (torno) tem uma classe por faixa do perfil.
"""
from __future__ import annotations

import colorsys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree


def img_px(path: str, non_color: bool) -> np.ndarray:
    im = bpy.data.images.load(path)
    if non_color:
        im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    a = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(h, w, 4)


def face_samples(me, img: np.ndarray, n: int = 7) -> np.ndarray:
    """Média da imagem em n pontos de cada triângulo (UV), (faces, 4)."""
    h, w = img.shape[:2]
    uv = me.uv_layers.active.data
    out = np.zeros((len(me.polygons), 4), dtype=np.float32)
    bary = [(1 / 3, 1 / 3, 1 / 3), (0.6, 0.2, 0.2), (0.2, 0.6, 0.2), (0.2, 0.2, 0.6), (0.45, 0.45, 0.1),
            (0.1, 0.45, 0.45), (0.45, 0.1, 0.45)][:n]
    for p in me.polygons:
        ls = list(p.loop_indices)[:3]
        a, b, c = (Vector(uv[i].uv) for i in ls)
        acc = np.zeros(4, dtype=np.float32)
        for (u, v, t) in bary:
            q = a * u + b * v + c * t
            x = min(w - 1, max(0, int(q.x * w)))
            y = min(h - 1, max(0, int(q.y * h)))
            acc += img[y, x]
        out[p.index] = acc / len(bary)
    return out


def classify(me, alb: np.ndarray, orm: np.ndarray | None, w: dict) -> np.ndarray:
    """0 = textura, 1 = chrome, 2 = paint_gold, 3 = luz (máscara neon). Suavizado pelos vizinhos (2 passadas)."""
    col = face_samples(me, alb)
    met = face_samples(me, orm)[:, 2] if orm is not None else np.zeros(len(me.polygons))
    cls = np.zeros(len(me.polygons), dtype=np.int32)
    for i in range(len(cls)):
        r, g, b = (float(x) for x in col[i, :3])
        hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
        if w.get("neon_hue"):
            lo, hi_ = w["neon_hue"]
            if ss >= w.get("neon_sat", 0.45) and vv >= w.get("neon_val", 0.45) and lo <= hh <= hi_:
                cls[i] = 3
                continue
        if w.get("chrome_all"):
            cls[i] = 1
            continue
        if w.get("chrome_val") and vv >= w["chrome_val"] and ss <= 0.2:   # cromo que a Meshy pintou de branco
            cls[i] = 1
            continue
        if met[i] >= w["metal_min"] and vv >= 0.30:
            if 0.07 <= hh <= 0.17 and ss >= 0.30:
                cls[i] = 2 if w.get("gold", True) else 0
            elif ss <= 0.28:
                cls[i] = 1 if w.get("chrome", True) else 0
    # aba de fora (torno): uma classe por faixa do perfil (a de mais triângulos), sem dente de serra
    att = me.attributes.get("t407_band")
    if att is not None:
        bands = np.zeros(len(me.polygons), dtype=np.int32)
        att.data.foreach_get("value", bands)
        for b in sorted(set(int(x) for x in bands) - {0}):
            m = bands == b
            vals, cnt = np.unique(cls[m], return_counts=True)
            cls[m] = int(vals[np.argmax(cnt)])
        if w.get("wall_cls") is not None and bands.max() > 0:      # parede de fora (última faixa) forçada
            cls[bands == bands.max()] = int(w["wall_cls"])
    # vizinhos por aresta: tira ilhas de 1-2 triângulos (manchas)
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
    for _ in range(2):
        new = cls.copy()
        for i, ns in enumerate(nb):
            if len(ns) < 2:
                continue
            vals, cnt = np.unique(cls[ns], return_counts=True)
            k = int(vals[np.argmax(cnt)])
            if k != cls[i] and cnt.max() >= 2 and not np.any(cls[ns] == cls[i]):
                new[i] = k
        cls = new
    return cls


def plain_mat(name: str, color, metal: float, rough: float, emit=None):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    m.diffuse_color = (*color, 1.0)               # (só a folha de conferência: Workbench "MATERIAL")
    if emit is not None:
        b.inputs["Emission Color"].default_value = (*emit, 1.0)
        b.inputs["Emission Strength"].default_value = 1.0
    return m


LAMP_COLORS = {"lamp_cyan": (0.0, 0.85, 1.0), "lamp_pink": (1.0, 0.25, 0.75), "lamp_violet": (0.6, 0.3, 1.0)}


def assign(me, cls: np.ndarray, tex_mat, w: dict) -> list:
    lamp = w.get("lamp", "lamp_cyan")
    mats = [tex_mat, plain_mat("chrome", (0.9, 0.9, 0.92), 1.0, 0.12),
            plain_mat("paint_gold", (0.96, 0.77, 0.33), 1.0, 0.2),
            plain_mat(lamp, LAMP_COLORS[lamp], 0.0, 0.4, LAMP_COLORS[lamp])]
    me.materials.clear()
    for m in mats:
        me.materials.append(m)
    me.polygons.foreach_set("material_index", cls.astype(np.int32))
    used = sorted(set(int(c) for c in cls))
    # tira os materiais sem triângulo (índices refeitos)
    remap = {u: i for i, u in enumerate(used)}
    keep = [mats[u] for u in used]
    me.materials.clear()
    for m in keep:
        me.materials.append(m)
    me.polygons.foreach_set("material_index", np.array([remap[int(c)] for c in cls], dtype=np.int32))
    me.update()
    return [m.name for m in keep]


def transfer(lo_me, hi_me, hi_cls: np.ndarray) -> np.ndarray:
    """Classe de cada triângulo do LOD1 = a do triângulo do LOD0 mais perto (centro)."""
    kd = KDTree(len(hi_me.polygons))
    for p in hi_me.polygons:
        kd.insert(p.center, p.index)
    kd.balance()
    out = np.zeros(len(lo_me.polygons), dtype=np.int32)
    for p in lo_me.polygons:
        votes = [int(hi_cls[i]) for (_, i, _) in kd.find_n(p.center, 3)]
        out[p.index] = max(set(votes), key=votes.count)
    return out
