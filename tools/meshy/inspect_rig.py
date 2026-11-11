"""Inspeciona um personagem rigado da Meshy: ossos, caixa da malha e quem domina cada vértice.
Uso: blender -b -P tools/meshy/inspect_rig.py -- RIGGED.glb"""
import sys
import bpy
import numpy as np
path = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
print("MESHES", [(m.name, len(m.data.vertices), len(m.data.polygons)) for m in meshes])
for b in arm.data.bones:
    h = arm.matrix_world @ b.head_local
    t = arm.matrix_world @ b.tail_local
    print("BONE %-14s parent=%-12s head=(%.3f %.3f %.3f) tail=(%.3f %.3f %.3f)" % (b.name, b.parent.name if b.parent else "-", *h, *t))
m = meshes[0]
co = np.array([(m.matrix_world @ v.co)[:] for v in m.data.vertices])
print("BBOX min", co.min(0), "max", co.max(0))
names = [g.name for g in m.vertex_groups]
cnt = {}
for v in m.data.vertices:
    if not v.groups:
        cnt["<none>"] = cnt.get("<none>", 0) + 1
        continue
    g = max(v.groups, key=lambda x: x.weight)
    cnt[names[g.group]] = cnt.get(names[g.group], 0) + 1
print("DOMINANT", cnt)
print("MODIFIERS", [(mo.type, getattr(mo, 'object', None)) for mo in m.modifiers])
