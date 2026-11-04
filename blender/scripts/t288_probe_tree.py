"""T-288 (sonda, so leitura): materiais e alturas de uma Gleditsia do pacote, e as ilhas do tronco depois do corte
que o build_tree_kit.py faz. Uso: blender -b --factory-startup -P blender/scripts/t288_probe_tree.py -- --only d [--trunk]"""
from __future__ import annotations

import os
import sys

import bmesh
import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_roadside_kit as RK  # noqa: E402
from lib import tree_atlas as TA  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
SRC = os.path.join(ROOT, "docs", "Modelos", "Arvore", "Gledista_Triacanthos_FBX", "Gledista_Triacanthos_FBX")
FILES = {"a": ("Gledista_Triacanthos.fbx", 0.07), "d": ("Gledista_Triacanthos_4.fbx", 0.05),
         "e": ("Gledista_Triacanthos_5.fbx", 0.05), "f": ("Gledista_Triacanthos_6.fbx", 0.05)}

a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
only = a[a.index("--only") + 1].split(",") if "--only" in a else list(FILES)
for key in only:
    fname, scale = FILES[key]
    RK.clear_scene()
    bpy.ops.import_scene.fbx(filepath=os.path.join(SRC, fname), use_image_search=True)
    tree = [o for o in bpy.data.objects if o.type == "MESH"][0]
    bm = bmesh.new()
    bm.from_mesh(tree.data)
    bm.transform(tree.matrix_world)
    from mathutils import Matrix
    bm.transform(Matrix.Scale(scale, 4))
    z0 = min(v.co.z for v in bm.verts)
    for v in bm.verts:
        v.co.z -= z0
    bm.faces.ensure_lookup_table()
    print("=== %s %s objs=%d faces=%d" % (key, fname, len([o for o in bpy.data.objects if o.type == "MESH"]),
                                        len(bm.faces)))
    for i, m in enumerate(tree.data.materials):
        col, alp = TA.mat_images(m)
        zs = np.array([f.calc_center_median().z for f in bm.faces if f.material_index == i])
        ar = sum(f.calc_area() for f in bm.faces if f.material_index == i)
        print("MAT %d %s col=%s alpha=%s faces=%d area=%.1f z=%.2f..%.2f p10=%.2f" % (
            i, m.name if m else None, col.name if col else None, alp.name if alp else None, len(zs), ar,
            zs.min() if len(zs) else -1, zs.max() if len(zs) else -1, np.percentile(zs, 10) if len(zs) else -1))
    # low faces (z < 3 m) by material
    low = {}
    for f in bm.faces:
        if f.calc_center_median().z < 3.0:
            low[f.material_index] = low.get(f.material_index, 0) + 1
    print("LOW(<3m) by material:", low)
    bm.free()


if "--trunk" in a:
    for key in only:
        fname, scale = FILES[key]
        RK.clear_scene()
        bpy.ops.import_scene.fbx(filepath=os.path.join(SRC, fname), use_image_search=True)
        tree = [o for o in bpy.data.objects if o.type == "MESH"][0]
        bm = bmesh.new()
        bm.from_mesh(tree.data)
        bm.transform(tree.matrix_world)
        from mathutils import Matrix
        bm.transform(Matrix.Scale(scale, 4))
        z0 = min(v.co.z for v in bm.verts)
        for v in bm.verts:
            v.co.z -= z0
        bm.faces.ensure_lookup_table()
        bark_i = 0
        trunk = bm.copy()
        trunk.faces.ensure_lookup_table()
        bmesh.ops.delete(trunk, geom=[f for f in trunk.faces if f.material_index != bark_i], context="FACES")
        print("TRUNK %s faces=%d zmin=%.2f" % (key, len(trunk.faces), min(v.co.z for v in trunk.verts)))
        # islands
        trunk.faces.ensure_lookup_table()
        seen = set()
        isl = []
        for f in trunk.faces:
            if f.index in seen:
                continue
            st, cur = [f], []
            seen.add(f.index)
            while st:
                g = st.pop()
                cur.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if h.index not in seen:
                            seen.add(h.index)
                            st.append(h)
            zs = [v.co.z for g in cur for v in g.verts]
            isl.append((sum(g.calc_area() for g in cur), min(zs), max(zs), len(cur)))
        isl.sort(reverse=True)
        print("ISLANDS n=%d top:" % len(isl), [("%.2f" % x[0], "%.2f" % x[1], "%.2f" % x[2], x[3]) for x in isl[:6]])
        low = [x for x in isl if x[1] < 1.0]
        print("LOW islands:", [("%.3f" % x[0], "%.2f" % x[1], "%.2f" % x[2], x[3]) for x in low[:6]])
