"""Mede um GLB de prop: caixa (m), vértices, triângulos. Uso: blender -b -P inspect_prop.py -- ARQ.glb"""
import sys, bpy, numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index("--") + 1])
for o in bpy.data.objects:
    if o.type == "MESH":
        co = np.array([(o.matrix_world @ v.co)[:] for v in o.data.vertices])
        print("PROP", o.name, "verts", len(co), "tris", len(o.data.polygons), "min", co.min(0).round(3), "max", co.max(0).round(3), "size", (co.max(0) - co.min(0)).round(3))
