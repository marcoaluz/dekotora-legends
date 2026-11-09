"""T-348: avaliacao dos modelos gerados por IA (Tripo) que o Marco mandou (painel e volante). So mede e faz prints.
    blender -b --factory-startup -P blender/scripts/t348_probe_tripo.py -- PASTA_DO_MODELO SAIDA_PREFIXO
Imprime triangulos, tamanho, eixos, materiais, UV, ilhas soltas, bordas abertas (buracos) e faces degeneradas; grava 4
prints (frente, cima, lado, 3/4) com a textura BaseColor e 1 em malha (wireframe por cima) para avaliar.
"""
import glob
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

a = sys.argv[sys.argv.index("--") + 1:]
folder, out = a[0], a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
fbx = glob.glob(os.path.join(folder, "*.fbx"))[0]
bpy.ops.import_scene.fbx(filepath=fbx)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
tot = 0
for o in meshes:
    me = o.data
    bm = bmesh.new()
    bm.from_mesh(me)
    open_edges = sum(1 for e in bm.edges if len(e.link_faces) == 1)
    nonman = sum(1 for e in bm.edges if len(e.link_faces) > 2)
    degen = sum(1 for f in bm.faces if f.calc_area() < 1e-10)
    islands = 0
    seen = set()
    for v in bm.verts:
        if v.index in seen:
            continue
        islands += 1
        stack = [v]
        while stack:
            x = stack.pop()
            if x.index in seen:
                continue
            seen.add(x.index)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y.index not in seen:
                    stack.append(y)
    bm.free()
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    tot += tris
    pts = [o.matrix_world @ v.co for v in me.vertices]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    print("TRIPO %s verts=%d tris=%d size=(%.3f %.3f %.3f) scale=%s rot=%s mats=%s uv=%d islands=%d open_edges=%d nonmanifold=%d degenerate=%d"
          % (o.name, len(me.vertices), tris, hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2], tuple(round(s, 3) for s in o.scale),
             tuple(round(math.degrees(r), 1) for r in o.rotation_euler), [m.name for m in me.materials if m],
             len(me.uv_layers), islands, open_edges, nonman, degen))
print("TRIPO total tris=%d" % tot)
# texture for the preview
base = glob.glob(os.path.join(folder, "*BaseColor*.png"))
if base:
    img = bpy.data.images.load(base[0])
    print("TRIPO texture %s %dx%d" % (os.path.basename(base[0]), img.size[0], img.size[1]))
    for o in meshes:
        for m in o.data.materials:
            if m is None:
                continue
            m.use_nodes = True
            nt = m.node_tree
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = img
            nt.nodes.active = t
pts = [o.matrix_world @ v.co for o in meshes for v in o.data.vertices]
lo = Vector([min(p[i] for p in pts) for i in range(3)])
hi = Vector([max(p[i] for p in pts) for i in range(3)])
c = (lo + hi) / 2
r = (hi - lo).length
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "TEXTURE"
sc.render.resolution_x = 640
sc.render.resolution_y = 480
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
sc.camera = cam
views = {"frente": Vector((0, -1, 0.15)), "cima": Vector((0, -0.2, 1)), "lado": Vector((1, 0, 0.1)),
         "34": Vector((0.6, -0.8, 0.45)), "tras": Vector((0, 1, 0.3))}
for name, d in views.items():
    d = d.normalized()
    cam.location = c + d * r * 1.25
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 40
    sc.render.filepath = "%s_%s.png" % (out, name)
    bpy.ops.render.render(write_still=True)
sc.display.shading.color_type = "MATERIAL"
sc.display.shading.show_xray = False
for o in meshes:
    o.show_wire = True
sc.display.shading.type = "SOLID" if hasattr(sc.display.shading, "type") else None
d = views["34"].normalized()
cam.location = c + d * r * 0.7
cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = "%s_malha.png" % out
bpy.ops.render.render(write_still=True)
print("TRIPO prints", out)
