"""T-348: sonda dos modelos de mao do Marco (docs/Referencias/Cabine_interior_mao/Modelos de mao). So imprime.
    blender -b --factory-startup -P blender/scripts/t348_probe_hands.py -- ARQUIVO [ARQUIVO...]
"""
import os
import sys

import bpy

files = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
for f in files:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ext = os.path.splitext(f)[1].lower()
    if ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=f)
    else:
        bpy.ops.wm.obj_import(filepath=f)
    print("PROBE file", os.path.basename(f))
    for o in bpy.context.scene.objects:
        line = "PROBE  %s type=%s" % (o.name, o.type)
        if o.type == "MESH":
            me = o.data
            tris = sum(len(p.vertices) - 2 for p in me.polygons)
            bb = [o.matrix_world @ v.co for v in me.vertices]
            lo = [min(v[i] for v in bb) for i in range(3)]
            hi = [max(v[i] for v in bb) for i in range(3)]
            line += " verts=%d tris=%d size=(%.3f %.3f %.3f) lo=(%.3f %.3f %.3f) mats=%s uv=%d groups=%d" % (
                len(me.vertices), tris, hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2], lo[0], lo[1], lo[2],
                [m.name for m in me.materials if m], len(me.uv_layers), len(o.vertex_groups))
        if o.type == "ARMATURE":
            line += " bones=%d %s" % (len(o.data.bones), [b.name for b in o.data.bones][:40])
        print(line)
