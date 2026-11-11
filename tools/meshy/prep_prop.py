"""Prepara um prop da Meshy para o jogo (T-365): decima, escala, centraliza, reduz a textura.
Uso: blender -b -P tools/meshy/prep_prop.py -- IN.glb OUT.glb ALTURA_M TRIANGULOS TEX_PX
Determinístico."""
import sys
import bmesh
import bpy
import numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
src, out, height, tris, tex = a[0], a[1], float(a[2]), int(a[3]), int(a[4])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
ob = next(o for o in bpy.data.objects if o.type == "MESH")
bpy.context.view_layer.objects.active = ob
bm = bmesh.new(); bm.from_mesh(ob.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
bmesh.ops.triangulate(bm, faces=bm.faces)
bm.to_mesh(ob.data); bm.free()
n0 = len(ob.data.polygons)
md = ob.modifiers.new("dec", "DECIMATE")
md.ratio = max(0.0005, min(1.0, tris / n0))
bpy.ops.object.modifier_apply(modifier="dec")
co = np.array([v.co[:] for v in ob.data.vertices])
lo, hi = co.min(0), co.max(0)
k = height / (hi[2] - lo[2])
c = (lo + hi) / 2
for v in ob.data.vertices:
    v.co = (np.array(v.co[:]) - c) * k
ob.data.update()
for img in bpy.data.images:
    if img.size[0] > tex:
        img.scale(tex, tex)
print("PROP triangulos", n0, "->", len(ob.data.polygons), "altura", height, "escala", round(k, 4))
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_image_format="JPEG", export_jpeg_quality=85)
print("OK", out)
