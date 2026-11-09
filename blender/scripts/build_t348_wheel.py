"""T-348: steering wheel of the first-person cab, made from the AI-generated wheel Marco supplied (Tripo, generated from
the reference images; supplied and declared free to use by Marco on 2026-11-08; docs/CREDITOS_INTERIOR_T348.md).
Source: docs/Referencias/Cabine_interior_mao/Volante/tripo_pbr_model_*.fbx (1.44 M triangles, 4096 px PBR textures).
The originals stay outside game/; only the reduced wheel and a 512 px colour texture go in.

    blender -b --factory-startup -P blender/scripts/build_t348_wheel.py -- [--src PASTA] [--tris 3200] [--preview PASTA_ABS]

Steps (deterministic): measure the rim (outer radius, tube radius, plane), reduce to ~3200 triangles, turn it so the
button bar is horizontal (3 to 9 o'clock, like the reference cab) and the buttons face the driver, scale to the game's
rim (centre line radius 0.235 m, tube 0.021 m), split the RIM (material "wheel": painted by the game with the region
leather / velvet and stitching, so it can be customised) from the CENTRE (material "wheel_tex": hub, bar, buttons,
with the reduced colour texture), bake the ambient occlusion into the vertex colour and export in the frame of
CockpitDriver (x right, y = 12 o'clock, z = towards the driver; rim centre line at z = 0).
Outputs game/assets/vehicles/dekotora/interior/wheel_t348.glb (+ .json) and game/assets/textures/interior/wheel_t348.png.
"""
from __future__ import annotations

import glob
import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "docs", "Referencias", "Cabine_interior_mao", "Volante")
OUT = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior", "wheel_t348.glb")
TEX = os.path.join(ROOT, "game", "assets", "textures", "interior", "wheel_t348.png")
RIM_CENTRE_R = 0.235
TUBE_R = 0.021


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"src": SRC, "tris": 3200, "preview": None}
    i = 0
    while i < len(a):
        if a[i] in ("--src", "--preview"):
            o[a[i][2:]] = a[i + 1]
            i += 1
        elif a[i] == "--tris":
            o["tris"] = int(a[i + 1])
            i += 1
        i += 1
    return o


def main():
    o = args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=glob.glob(os.path.join(o["src"], "*.fbx"))[0])
    ob = next(x for x in bpy.context.scene.objects if x.type == "MESH")
    for x in list(bpy.context.scene.objects):
        if x is not ob:
            bpy.data.objects.remove(x, do_unlink=True)
    me = ob.data
    me.transform(ob.matrix_world)
    ob.matrix_world = Matrix.Identity(4)
    # reduce first (1.44 M triangles)
    tris0 = sum(len(p.vertices) - 2 for p in me.polygons)
    dec = ob.modifiers.new("dec", "DECIMATE")
    dec.ratio = min(1.0, o["tris"] / tris0)
    dg = bpy.context.evaluated_depsgraph_get()
    low = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    ob.modifiers.clear()
    ob.data = low
    bpy.data.meshes.remove(me)
    me = low
    co = np.array([v.co[:] for v in me.vertices])
    lo, hi = co.min(0), co.max(0)
    c = (lo + hi) * 0.5
    # the wheel plane is XY (thin axis Z) and the button bar runs along Y: measure the rim only where there is no bar
    # (a band along the X axis): inner / outer radius and thickness of the tube there
    band = (np.abs(co[:, 1] - c[1]) < (hi[0] - lo[0]) * 0.06) & (np.abs(co[:, 0] - c[0]) > (hi[0] - lo[0]) * 0.25)
    rad = np.hypot(co[band, 0] - c[0], co[band, 1] - c[1])
    r_out, r_in = float(rad.max()), float(rad.min())
    tube = (r_out - r_in) * 0.5
    zc = float(co[band, 2].mean())
    tube_z = float(co[band, 2].max() - co[band, 2].min()) * 0.5
    s = RIM_CENTRE_R / max((r_out + r_in) * 0.5, 1e-6)
    zs = TUBE_R / max(tube_z * s, 1e-6)                    # rim thickness matched to the game (hands grip it)
    print("T348_WHEEL_MEASURE r_out=%.3f r_in=%.3f tube=%.3f tube_z=%.3f scale=%.4f zs=%.3f" % (r_out, r_in, tube, tube_z, s, zs))
    # Godot frame: x = -Y (bar horizontal), y = X, z = Z (buttons towards the driver)
    m = Matrix(((0, -1, 0, 0), (1, 0, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))) @ \
        Matrix.Diagonal((s, s, s * zs, 1.0)) @ Matrix.Translation(Vector((-c[0], -c[1], -zc)))
    me.transform(m)
    # rim / centre split by distance from the centre (face centre)
    mat_rim = bpy.data.materials.new("wheel")
    mat_c = bpy.data.materials.new("wheel_tex")
    me.materials.clear()
    me.materials.append(mat_rim)
    me.materials.append(mat_c)
    rim_cut = RIM_CENTRE_R - tube * s * 1.5
    uvl = me.uv_layers[0].data
    for p in me.polygons:
        cen = p.center
        is_rim = math.hypot(cen.x, cen.y) > rim_cut and abs(cen.z) < TUBE_R * 2.0
        p.material_index = 0 if is_rim else 1
        p.use_smooth = True
        if is_rim:                                       # metres: u around the tube, v along the rim
            for li in p.loop_indices:
                v = me.vertices[me.loops[li].vertex_index].co
                ang = math.atan2(v.x, v.y)
                rr = math.hypot(v.x, v.y) - RIM_CENTRE_R
                uvl[li].uv = (math.atan2(v.z, rr) * TUBE_R + 0.1, ang * RIM_CENTRE_R)
    # reduced colour texture of the centre
    src_tex = glob.glob(os.path.join(o["src"], "*BaseColor*.png"))[0]
    img = bpy.data.images.load(src_tex)
    img.scale(512, 512)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(512, 512, 4)[::-1]
    from lib import export as EX                         # noqa: E402
    EX.save_png(px, TEX)
    # ambient occlusion -> vertex colour
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 64
    sc.cycles.seed = 348
    sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = 0.03
    attr = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    me.color_attributes.active_color = attr
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    ob.name = "M_steer"          # not "_wheel": Godot turns that suffix into a VehicleWheel3D
    bpy.ops.object.bake(type="AO", target="VERTEX_COLORS", use_clear=True)
    data = np.empty(len(attr.data) * 4, dtype=np.float32)
    attr.data.foreach_get("color", data)
    data = data.reshape(-1, 4)
    data[:, :3] = 0.35 + 0.65 * data[:, :3]
    data[:, 3] = 1.0
    attr.data.foreach_set("color", data.ravel())
    me.color_attributes.render_color_index = me.color_attributes.active_color_index
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    me.transform(Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))   # Godot -> Blender axes
    kw = dict(filepath=OUT, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
              export_cameras=False, export_lights=False, export_image_format="NONE", export_animations=False)
    try:
        bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE", **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(export_colors=True, **kw)
    info = {"tris": tris, "source_tris": tris0, "rim_centre_r": RIM_CENTRE_R, "tube_r": TUBE_R,
            "source": "Tripo (IA), fornecido pelo Marco em 2026-11-08"}
    with open(OUT.replace(".glb", ".json"), "w", encoding="utf-8") as fh:
        json.dump(info, fh, indent=2, sort_keys=True)
    print("T348_WHEEL", OUT, info, "bytes=%d" % os.path.getsize(OUT))
    if o["preview"]:
        me.transform(Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))))
        mat_c.use_nodes = True
        t = mat_c.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(TEX)
        mat_c.node_tree.nodes.active = t
        sc.render.engine = "BLENDER_WORKBENCH"
        sc.display.shading.color_type = "TEXTURE"
        sc.render.resolution_x = 400
        sc.render.resolution_y = 400
        cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
        sc.collection.objects.link(cam)
        sc.camera = cam
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = 0.6
        os.makedirs(o["preview"], exist_ok=True)
        for i, d in enumerate([Vector((0, 0, 1)), Vector((0.3, -0.5, 0.8))]):
            cam.location = d.normalized() * 1.0
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(o["preview"], "wheel_view%d.png" % i)
            bpy.ops.render.render(write_still=True)


sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
main()
