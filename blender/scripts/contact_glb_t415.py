"""T-415: folha de contato de GLBs soltos (prévias da Meshy, sem textura ou com).

Uso (raiz do projeto):
  blender -b --factory-startup -P blender/scripts/contact_glb_t415.py -- <pasta com .glb> <saida.png> [--cols 4] [--size 420]

Cada modelo é centralizado, escalado para caber, renderizado em Workbench (luz de estúdio, 3/4 frontal)
com o nome do arquivo embaixo; os quadros são juntados numa imagem só. Determinístico, sem Pillow (numpy do Blender).
"""
import glob
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector


def arg_after_dashes():
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def bounds(objs):
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def render_one(path, size, out_png):
    clear()
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    lo, hi = bounds(meshes)
    center = (lo + hi) / 2
    radius = max((hi - lo).length / 2, 1e-4)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    bpy.context.scene.collection.objects.link(cam)
    bpy.context.scene.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = radius * 2.3
    # glTF vem Y-up; o Blender converte para Z-up: a frente do modelo olha para -Y
    cam.location = center + Vector((radius * 1.3, -radius * 2.6, radius * 1.0))
    direction = center - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.render.resolution_x = sc.render.resolution_y = size
    sc.render.film_transparent = False
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE"
    sc.display.shading.show_cavity = True
    sc.world = bpy.data.worlds.new("w")
    sc.world.color = (0.12, 0.12, 0.14)
    sc.render.filepath = out_png
    bpy.ops.render.render(write_still=True)
    return len(sum([[p for p in o.data.polygons] for o in meshes], []))


def main():
    a = arg_after_dashes()
    folder, out = os.path.abspath(a[0]), os.path.abspath(a[1])   # caminho absoluto: img.save() ignora o relativo
    cols = int(a[a.index("--cols") + 1]) if "--cols" in a else 4
    size = int(a[a.index("--size") + 1]) if "--size" in a else 420
    files = sorted(glob.glob(os.path.join(folder, "*.glb")))
    tmp = os.path.join(os.path.dirname(os.path.abspath(out)), "_contact_tmp")
    os.makedirs(tmp, exist_ok=True)
    frames, names = [], []
    for f in files:
        png = os.path.join(tmp, os.path.splitext(os.path.basename(f))[0] + ".png")
        faces = render_one(f, size, png)
        img = bpy.data.images.load(png)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(size, size, 4)
        bpy.data.images.remove(img)
        frames.append(px)
        names.append("%s  (%d faces)" % (os.path.basename(f), faces))
        print("CONTACT", names[-1])
    rows = math.ceil(len(frames) / cols)
    sheet = np.zeros((rows * size, cols * size, 4), dtype=np.float32)
    sheet[..., 3] = 1.0
    for i, fr in enumerate(frames):
        r, c = divmod(i, cols)
        sheet[(rows - 1 - r) * size:(rows - r) * size, c * size:(c + 1) * size] = fr
    img = bpy.data.images.new("sheet", cols * size, rows * size, alpha=True)
    img.pixels = sheet.ravel().tolist()
    img.filepath_raw = out
    img.file_format = "PNG"
    img.save()
    with open(os.path.splitext(out)[0] + "_legenda.txt", "w", encoding="utf-8") as fh:
        for i, n in enumerate(names):
            fh.write("%d: %s\n" % (i + 1, n))
    for f in glob.glob(os.path.join(tmp, "*.png")):
        os.remove(f)
    os.rmdir(tmp)
    print("CONTACT folha:", out)


main()
