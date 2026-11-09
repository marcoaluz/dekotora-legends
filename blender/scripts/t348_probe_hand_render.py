"""T-348: render rapido de um modelo de mao (sonda) + posicao dos ossos.
    blender -b --factory-startup -P blender/scripts/t348_probe_hand_render.py -- ARQUIVO SAIDA.png
"""
import math
import os
import sys

import bpy
from mathutils import Vector

a = sys.argv[sys.argv.index("--") + 1:]
src, out = a[0], a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
if src.lower().endswith(".fbx"):
    bpy.ops.import_scene.fbx(filepath=src)
else:
    bpy.ops.wm.obj_import(filepath=src)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
for o in bpy.context.scene.objects:
    if o.type == "ARMATURE":
        for b in o.data.bones:
            h = o.matrix_world @ b.head_local
            t = o.matrix_world @ b.tail_local
            print("BONE %s parent=%s head=(%.2f %.2f %.2f) tail=(%.2f %.2f %.2f)" % (
                b.name, b.parent.name if b.parent else "-", h.x, h.y, h.z, t.x, t.y, t.z))
    if o.type == "MESH":
        print("GROUPS", [g.name for g in o.vertex_groups])
pts = [o.matrix_world @ v.co for o in meshes for v in o.data.vertices]
lo = Vector([min(p[i] for p in pts) for i in range(3)])
hi = Vector([max(p[i] for p in pts) for i in range(3)])
c = (lo + hi) / 2
r = (hi - lo).length
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.render.resolution_x = 900
sc.render.resolution_y = 300
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = r * 1.05
imgs = []
for k, d in enumerate([Vector((0, -1, 0)), Vector((1, 0, 0)), Vector((0, 0, 1))]):
    cam.location = c + d * r * 2
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y" if abs(d.z) < 0.9 else "X").to_euler()
    sc.render.resolution_x = 300
    p = out.replace(".png", "_%d.png" % k)
    sc.render.filepath = p
    bpy.ops.render.render(write_still=True)
print("RENDERED", out)
