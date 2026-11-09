"""T-348: interior kit of the first-person cab (sober factory look, "Euro Truck" style; the game paints the regions).

    blender -b --factory-startup -P blender/scripts/build_t348_interior.py -- [--only cowl,seat] [--no-bake]
            [--no-detail] [--preview PASTA_ABS]

Outputs (deterministic: fixed seed, fixed order):
  game/assets/vehicles/dekotora/interior/interior_kit_t348.glb   one object per module (M_<name>), materials named by
                                                                  region/key, ambient occlusion in the vertex colour
  game/assets/vehicles/dekotora/interior/interior_kit_t348.json  modules: triangles, size, frame, meta
  game/assets/textures/interior/interior_detail_t348.png         512x512 tileable detail, R plastic grain, G leather,
                                                                  B fabric weave, A dirt / wear (large blotches)
  --preview: one render per module (vertex colour = the baked AO) + contact_sheet_t348.png in PASTA.
The label atlas (interior_atlas_t348.png) is drawn by Godot: tools_dev/make_interior_atlas_t348.gd.
"""
from __future__ import annotations

import math
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t348_geo as G  # noqa: E402
from lib import t348_modules as MOD  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT_DIR = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior")
TEX_DIR = os.path.join(ROOT, "game", "assets", "textures", "interior")
AO_DIST = {"seat": 0.14, "stack": 0.05, "cowl": 0.06, "door_hw": 0.07, "door_pocket": 0.08}


def _args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"only": None, "bake": True, "detail": True, "preview": None}
    i = 0
    while i < len(a):
        if a[i] == "--only":
            out["only"] = a[i + 1].split(",")
            i += 1
        elif a[i] == "--no-bake":
            out["bake"] = False
        elif a[i] == "--no-detail":
            out["detail"] = False
        elif a[i] == "--preview":
            out["preview"] = a[i + 1]
            i += 1
        i += 1
    return out


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


# ---------------------------------------------------------------- detail texture (numpy, tileable by construction)
def _band(rng, n, f0, f1, power=1.0):
    """White noise filtered to the band f0..f1 cycles per tile (FFT = seamless), normalised to 0..1."""
    w = rng.standard_normal((n, n))
    F = np.fft.fft2(w)
    fy = np.fft.fftfreq(n)[:, None] * n
    fx = np.fft.fftfreq(n)[None, :] * n
    f = np.sqrt(fx * fx + fy * fy)
    mask = np.exp(-((np.log(np.maximum(f, 0.5)) - np.log(math.sqrt(f0 * f1))) ** 2) / (2 * (math.log(f1 / f0) / 2.5) ** 2))
    mask[0, 0] = 0.0
    mask /= np.maximum(f, 1.0) ** (power - 1.0)
    out = np.real(np.fft.ifft2(F * mask))
    out = (out - out.mean()) / (out.std() + 1e-9)
    return out


def detail_texture(path, n=512):
    rng = np.random.RandomState(348)
    plastic = 0.5 + 0.17 * (0.7 * _band(rng, n, 60, 180) + 0.3 * _band(rng, n, 20, 50))
    cells = _band(rng, n, 24, 60)
    leather = 0.5 + 0.18 * (np.tanh(np.abs(cells) * 1.6) - 0.6) * -1.6 + 0.05 * _band(rng, n, 120, 240)
    yy, xx = np.mgrid[0:n, 0:n] / n
    k = 96
    wx = 0.5 + 0.5 * np.sin(xx * math.tau * k)
    wy = 0.5 + 0.5 * np.sin(yy * math.tau * k)
    checker = np.sign(np.sin(xx * math.tau * k * 0.5) * np.sin(yy * math.tau * k * 0.5))
    weave = np.where(checker > 0, wx * 0.8 + 0.2 * wy, wy * 0.8 + 0.2 * wx)
    fabric = 0.5 + 0.35 * (weave - 0.5) + 0.07 * _band(rng, n, 8, 30)
    dirt = 0.5 + 0.22 * (0.65 * _band(rng, n, 2, 7, 1.4) + 0.35 * _band(rng, n, 10, 30))
    img = np.stack([plastic, leather, fabric, dirt], axis=-1)
    img = np.clip(img, 0.0, 1.0).astype(np.float32)
    from lib import export as EX
    EX.save_png(img, path)
    print("T348_DETAIL %s" % path)


# ---------------------------------------------------------------- bake + export
def _bake_ao(obj, occ, dist):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 96
    sc.cycles.seed = 348
    sc.cycles.use_denoising = False
    if sc.world is None:
        sc.world = bpy.data.worlds.new("bake_world")
    sc.world.light_settings.distance = dist
    me = obj.data
    while me.color_attributes:
        me.color_attributes.remove(me.color_attributes[0])
    attr = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    me.color_attributes.active_color = attr
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.bake(type="AO", target="VERTEX_COLORS", use_clear=True)
    # keep the AO soft: the game multiplies it with its own cab-wide AO
    data = np.empty(len(attr.data) * 4, dtype=np.float32)
    attr.data.foreach_get("color", data)
    data = data.reshape(-1, 4)
    print("T348_AO %s min=%.3f mean=%.3f" % (obj.name, float(data[:, 0].min()), float(data[:, 0].mean())))
    data[:, :3] = 0.25 + 0.75 * data[:, :3]
    data[:, 3] = 1.0
    attr.data.foreach_set("color", data.ravel())
    me.color_attributes.render_color_index = me.color_attributes.active_color_index


def _white(obj):
    me = obj.data
    attr = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    me.color_attributes.active_color = attr
    data = np.ones(len(attr.data) * 4, dtype=np.float32)
    attr.data.foreach_set("color", data)


def _tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def _size(o):
    vs = [v.co for v in o.data.vertices]
    return [round(max(v[i] for v in vs) - min(v[i] for v in vs), 4) for i in range(3)]


def export(path, objs):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    kw = dict(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
              export_cameras=False, export_lights=False, export_image_format="NONE", export_animations=False,
              export_materials="EXPORT")
    try:
        bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE", **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(export_colors=True, **kw)
    print("T348_GLB %s modules=%d tris=%d bytes=%d" % (path, len(objs), sum(_tris(o) for o in objs),
                                                        os.path.getsize(path)))


def preview(objs, folder):
    os.makedirs(folder, exist_ok=True)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "VERTEX"
    sc.display.shading.show_cavity = False
    sc.render.resolution_x = 256
    sc.render.resolution_y = 256
    sc.render.film_transparent = False
    cam_data = bpy.data.cameras.new("pcam")
    cam = bpy.data.objects.new("pcam", cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam
    items = []
    for o in objs:
        for other in objs:
            other.hide_render = other is not o
        vs = [o.matrix_world @ v.co for v in o.data.vertices]
        lo = [min(v[i] for v in vs) for i in range(3)]
        hi = [max(v[i] for v in vs) for i in range(3)]
        c = [(lo[i] + hi[i]) * 0.5 for i in range(3)]
        r = max(hi[i] - lo[i] for i in range(3))
        from mathutils import Vector
        eye = Vector(c) + Vector((0.55, -1.0, 0.6)).normalized() * r * 2.2     # Blender coords (after export turn)
        cam.location = eye
        cam.rotation_euler = (Vector(c) - eye).to_track_quat("-Z", "Y").to_euler()
        cam_data.lens = 50
        path = os.path.join(folder, o.name + ".png")
        sc.render.filepath = path
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(path)
        a = np.array(img.pixels[:], dtype=np.float32).reshape(img.size[1], img.size[0], 4)[::-1]
        items.append((o.name, a))
        bpy.data.images.remove(img)
    for o in objs:
        o.hide_render = False
    from lib import export as EX
    EX.contact_sheet(items, os.path.join(folder, "contact_sheet_t348.png"), cols=4, zoom=1)
    print("T348_PREVIEW %s" % folder)


def main():
    args = _args()
    clear_scene()
    G.load_atlas(os.path.join(TEX_DIR, "interior_atlas_t348.json"))
    if args["detail"]:
        detail_texture(os.path.join(TEX_DIR, "interior_detail_t348.png"))
    names = [n for n in MOD.MODULES if args["only"] is None or n in args["only"]]
    built = []
    info = {}
    for i, name in enumerate(names):
        parts, occ, meta = MOD.MODULES[name]()
        obj = G.finish(name, parts)
        off = (i * 3.0, 0.0, 0.0)
        obj.location = off
        for o in occ:
            o.location = (o.location[0] + off[0], o.location[1], o.location[2])
        if args["bake"]:
            _bake_ao(obj, occ, AO_DIST.get(name, 0.04))
        else:
            _white(obj)
        for o in occ:
            bpy.data.objects.remove(o, do_unlink=True)
        obj.location = (0, 0, 0)
        info[name] = dict(meta, tris=_tris(obj), size=_size(obj))
        built.append(obj)
        print("T348_MODULE %s tris=%d" % (name, _tris(obj)))
    # Godot -> Blender axes (the glTF export turns them back)
    m = G.to_blender_matrix()
    for o in built:
        o.data.transform(m)
    glb = os.path.join(OUT_DIR, "interior_kit_t348.glb")
    if args["only"] is None:
        export(glb, built)
        G.write_json(os.path.join(OUT_DIR, "interior_kit_t348.json"),
                     {"modules": info, "tris": sum(v["tris"] for v in info.values()), "atlas": "interior_atlas_t348.png",
                      "detail": "interior_detail_t348.png"})
    else:
        export(os.path.join(ROOT, "blender", "renders", "t348", "partial.glb"), built)
    if args["preview"]:
        preview(built, args["preview"])


main()
