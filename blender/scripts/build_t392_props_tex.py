"""T-392: two small textures for the workshop/office props (deterministic).

1. clock_dial_t392.png (512 px): a clean dial for the wall clock (the Meshy dial has hands painted in it and a "4"
   that came out as "A"). Cream face, 60 minute ticks, 12 hour bars and the numbers 1..12 in the game font,
   aged a little (stain, darker rim). The game puts its own hands on top (WallClock).
2. shelf_t392_albedo.jpg (192 px, tileable): a patch of the galvanised deck of the Meshy metal shelf that the
   decimation could not keep (T-390), made seamless; the game builds the shelf by code (PropShelf) and paints the
   uprights blue by vertex colour (the blue printed below is the mean of the shelf's painted uprights).

Use (root of the project, Git Bash):
  "$BLENDER" -b --factory-startup -P blender/scripts/build_t392_props_tex.py -- [--out game/assets/props/workshop]
"""
import argparse
import math
import os
import sys

import bpy
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FONT = os.path.join(ROOT, "game", "assets", "fonts", "Rajdhani-Bold.ttf")
SHELF_SRC = os.path.join(ROOT, "docs", "Referencias", "Novos Itens 3D", "Meshy_AI_assets_20261114_024940",
                         "Meshy_AI_Industrial_Metal_Shelf_3D_20261110_image-to-3d-texture_f8c42c82",
                         "Meshy_AI_Industrial_Metal_Shel_1114024934_image-to-3d-texture.png")
DIAL_PX = 512
CREAM = (0.86, 0.80, 0.66)
INK = (0.06, 0.055, 0.05)
# shelf atlas (top-left pixel coordinates of the 4096 image)
DECK_AT = (34, 2966)        # galvanised deck patch
BLUE_RECT = (700, 2940, 830, 3030)
TILE = 192
FADE = 24


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def _mat(name, col):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*col, 1.0)
    return m


def _box(name, size, loc, rot_z, mat):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    o = bpy.context.active_object
    o.name = name
    o.scale = size
    o.rotation_euler = (0.0, 0.0, rot_z)
    o.data.materials.append(mat)
    o.color = (*mat.diffuse_color[:3], 1.0)
    return o


def _text(body, loc, size, mat, font):
    bpy.ops.object.text_add(location=loc)
    o = bpy.context.active_object
    o.data.body = body
    o.data.font = font
    o.data.size = size
    o.data.align_x = "CENTER"
    o.data.align_y = "CENTER"
    o.data.materials.append(mat)
    o.color = (*mat.diffuse_color[:3], 1.0)
    return o


def render_dial(out_png):
    """Dial in the XY plane, radius 1 = edge of the dial texture; 12 o'clock = +Y (top of the image)."""
    reset()
    sc = bpy.context.scene
    ink = _mat("ink", INK)
    font = bpy.data.fonts.load(FONT)
    for k in range(60):
        th = k * math.tau / 60.0                          # clockwise from 12 (camera looks down -Z: x right, y up)
        big = k % 5 == 0
        ln, w, r = (0.13, 0.045, 0.86) if big else (0.05, 0.014, 0.895)
        _box(f"tick{k}", (w, ln, 0.01), (math.sin(th) * r, math.cos(th) * r, 0.0), -th, ink)
    for h in range(1, 13):
        th = h * math.tau / 12.0
        r = 0.66
        _text(str(h), (math.sin(th) * r, math.cos(th) * r, 0.0), 0.26, ink, font)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 2.0
    cam = bpy.data.objects.new("cam", cam_data)
    cam.location = (0.0, 0.0, 5.0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    try:
        sc.render.engine = "BLENDER_WORKBENCH"
    except TypeError as e:
        print("engine:", e)
    sh = sc.display.shading
    sh.light = "FLAT"
    sh.color_type = "OBJECT"
    sc.display_settings.display_device = sc.display_settings.display_device
    sc.view_settings.view_transform = "Standard"
    if sc.world is None:
        sc.world = bpy.data.worlds.new("w")
    sh.background_type = "VIEWPORT"
    sh.background_color = CREAM
    sc.render.resolution_x = DIAL_PX
    sc.render.resolution_y = DIAL_PX
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGB"
    raw = out_png + ".raw.png"
    sc.render.filepath = raw
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(raw)
    w, h = img.size
    px = np.empty(w * h * 4, np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    rgb = px[..., :3]
    # ageing: a soft stain, a darker rim and fine grain (seeded: same output every run)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    u = (xx + 0.5) / w * 2.0 - 1.0
    v = (yy + 0.5) / h * 2.0 - 1.0
    r = np.sqrt(u * u + v * v)
    rng = np.random.default_rng(392)
    grain = rng.normal(0.0, 0.012, (h, w)).astype(np.float32)
    stain = np.exp(-(((u - 0.35) ** 2) / 0.08 + ((v + 0.3) ** 2) / 0.05)) * 0.07
    rim = np.clip((r - 0.8) / 0.2, 0.0, 1.0) ** 2 * 0.22
    k = (1.0 - stain - rim + grain)[..., None]
    rgb = np.clip(rgb * k * np.array([1.0, 0.985, 0.95], np.float32), 0.0, 1.0)
    px[..., :3] = rgb
    px[..., 3] = 1.0
    out = bpy.data.images.new("dial", w, h)
    out.pixels.foreach_set(px.ravel())
    out.filepath_raw = out_png
    out.file_format = "PNG"
    out.save()
    os.remove(raw)
    print("OK dial ->", out_png)


def shelf_texture(out_jpg):
    img = bpy.data.images.load(SHELF_SRC)
    w, h = img.size
    px = np.empty(w * h * 4, np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)[::-1]                     # top-left origin
    x0, y0 = DECK_AT
    n = TILE + FADE
    p = px[y0:y0 + n, x0:x0 + n, :3].copy()
    t = p[:TILE, :TILE].copy()
    ramp = np.linspace(0.0, 1.0, FADE, dtype=np.float32)
    # seamless: the first FADE columns/rows fade from the patch that continues past the right/bottom edge
    t[:, :FADE] = p[:TILE, TILE:TILE + FADE] * (1.0 - ramp)[None, :, None] + t[:, :FADE] * ramp[None, :, None]
    t[:FADE, :] = p[TILE:TILE + FADE, :TILE] * (1.0 - ramp)[:, None, None] + t[:FADE, :] * ramp[:, None, None]
    bx0, by0, bx1, by1 = BLUE_RECT
    blue = px[by0:by1, bx0:bx1, :3].reshape(-1, 3)
    blue = blue[blue[:, 2] > blue[:, 0] + 0.12]          # only the painted pixels
    print("SHELF_BLUE_MEAN", [round(float(c), 3) for c in blue.mean(0)], "deck_mean", [round(float(c), 3) for c in t.reshape(-1, 3).mean(0)])
    out = np.ones((TILE, TILE, 4), np.float32)
    out[..., :3] = t
    o = bpy.data.images.new("shelf", TILE, TILE)
    o.pixels.foreach_set(out[::-1].ravel())
    o.filepath_raw = out_jpg
    o.file_format = "JPEG"
    bpy.context.scene.render.image_settings.quality = 90
    o.save()
    print("OK shelf ->", out_jpg)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(ROOT, "game", "assets", "props", "workshop"))
    ap.add_argument("--only", default="dial,shelf")
    a = ap.parse_args(argv)
    out = os.path.abspath(a.out)
    if "dial" in a.only:
        render_dial(os.path.join(out, "clock_dial_t392.png"))
    if "shelf" in a.only:
        if os.path.exists(SHELF_SRC):
            shelf_texture(os.path.join(out, "shelf_t392_albedo.jpg"))
        else:
            print("SKIP shelf: source not found (docs/Referencias is outside Git)")


if __name__ == "__main__":
    main()
