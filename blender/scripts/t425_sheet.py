"""T-425: folha de contato de GLB prontos (frente, 3/4, lado, trás, 3/4 só forma), uma linha por modelo.
Uso: blender -b --factory-startup -P blender/scripts/t425_sheet.py -- SAIDA.png a.glb b.glb ... (até 3)"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector

CELL = 300


def coords(me):
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


def render(ob, az, el, path, textured):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.render.resolution_x = sc.render.resolution_y = CELL
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE" if textured else "SINGLE"
    sc.display.shading.show_backface_culling = not textured
    sc.world = sc.world or bpy.data.worlds.new("w")
    sc.world.color = (0.16, 0.16, 0.18)
    sc.view_settings.view_transform = "Standard"
    co = coords(ob.data)
    lo, hi = Vector(co.min(0).tolist()), Vector(co.max(0).tolist())
    c = (lo + hi) / 2
    r = max((hi - lo).length / 2, 1e-3)
    cam = sc.camera
    if cam is None:
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
        sc.collection.objects.link(cam)
        sc.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = r * 2.1
    a, e = math.radians(az), math.radians(el)
    d = Vector((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e)))
    cam.location = c + d * r * 4
    cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.clip_end = r * 10
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


a = sys.argv[sys.argv.index("--") + 1:]
out, glbs = a[0], a[1:]
rows = []
for g in glbs:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=g)
    obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for o in obs:
        o.data.transform(o.matrix_world)
        o.matrix_world = o.matrix_world.Identity(4)
        o.parent = None
    if len(obs) > 1:
        with bpy.context.temp_override(active_object=obs[0], selected_editable_objects=obs):
            bpy.ops.object.join()
    ob = obs[0]
    tiles = []
    tmp = out + ".tmp.png"
    for az, el, tx in [(0, 8, True), (35, 18, True), (90, 8, True), (180, 8, True), (35, 18, False)]:
        render(ob, az, el, tmp, tx)
        im = bpy.data.images.load(tmp)
        tiles.append(np.array(im.pixels[:], dtype=np.float32).reshape(CELL, CELL, 4))
        bpy.data.images.remove(im)
    os.remove(tmp)
    row = np.concatenate(tiles, axis=1)
    row[:, ::CELL, :3] = 0.35
    rows.append(row)
img = np.concatenate(rows[::-1], axis=0)
img[::CELL, :, :3] = 0.35
h, w = img.shape[:2]
im = bpy.data.images.new("sheet", w, h, alpha=True)
im.pixels = img.ravel().tolist()
im.filepath_raw = out
im.file_format = "PNG"
im.save()
print("folha:", out)
