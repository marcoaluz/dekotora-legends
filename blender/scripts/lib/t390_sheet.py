"""T-390: folha de conferência dos modelos convertidos (Workbench, sem luz de cena; determinístico).

Uma linha por modelo, 6 quadros ampliados: ORIGINAL 3/4 | reduzido 3/4 | frente | lado | trás | 3/4 sem textura (só a
forma, para julgar a redução). Escrita em cima (nome, triângulos, medidas) por um objeto de texto preso à câmera.
A câmera é ortográfica e enquadra o modelo pelo maior lado, então os 6 quadros têm a mesma escala.
"""
from __future__ import annotations

import os

import bpy
import numpy as np
from mathutils import Vector

TILE = 320
# direções de onde a câmera olha (Blender: frente do modelo = +Y depois da conversão)
VIEWS = {"34": Vector((-0.75, 1.0, 0.55)), "front": Vector((0.0, 1.0, 0.12)), "side": Vector((1.0, 0.0, 0.12)),
         "back": Vector((0.0, -1.0, 0.12))}


def _setup(color_type: str):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = color_type
    sc.display.shading.show_cavity = False
    sc.render.resolution_x = TILE
    sc.render.resolution_y = TILE
    sc.render.film_transparent = False
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    if sc.world is None:
        sc.world = bpy.data.worlds.new("w")
    sc.world.color = (0.05, 0.05, 0.07)
    return sc


def _camera(sc):
    cam = sc.camera
    if cam is None:
        cam = bpy.data.objects.new("sheet_cam", bpy.data.cameras.new("sheet_cam"))
        sc.collection.objects.link(cam)
        sc.camera = cam
        cam.data.type = "ORTHO"
        cam.data.clip_start = 0.001
        cam.data.clip_end = 100.0
    return cam


def render_views(objs: list, names: list, tmp: str, color_type: str = "TEXTURE", label: str = "",
                 flip: bool = False) -> list:
    """Renderiza os objetos visíveis nas vistas pedidas; devolve arrays (h, w, 4) com a linha 0 no topo.
    flip = a face de ver aponta para -Y do Blender (interior virado para o motorista): as vistas giram 180°."""
    sc = _setup(color_type)
    cam = _camera(sc)
    for o in sc.objects:
        if o.type in ("MESH", "FONT"):
            o.hide_render = o not in objs
    los, his = [], []
    for o in objs:                               # pelos vértices (o bound_box fica velho depois de me.transform)
        co = np.empty(len(o.data.vertices) * 3, dtype=np.float64)
        o.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3) @ np.array(o.matrix_world)[:3, :3].T + np.array(o.matrix_world)[:3, 3]
        los.append(co.min(0))
        his.append(co.max(0))
    lo = Vector(np.min(los, axis=0).tolist())
    hi = Vector(np.max(his, axis=0).tolist())
    ctr = (lo + hi) * 0.5
    span = max((hi - lo).length, 1e-3)
    cam.data.ortho_scale = span * 1.08
    txt = None
    if label:
        cu = bpy.data.curves.new("lbl", "FONT")
        cu.body = label
        cu.size = span * 0.045
        txt = bpy.data.objects.new("lbl", cu)
        sc.collection.objects.link(txt)
        txt.parent = cam
        txt.location = (-span * 0.52, span * 0.47, -1.0)
    out = []
    for nm in names:
        d = VIEWS[nm].normalized()
        if flip:
            d = Vector((-d.x, -d.y, d.z))
        cam.location = ctr + d * span * 3.0
        cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        p = os.path.join(tmp, "_sheet_%s.png" % nm)
        sc.render.filepath = p
        if txt is not None:
            txt.hide_render = nm != names[0]
        bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(p)
        im.colorspace_settings.name = "Non-Color"
        a = np.empty(TILE * TILE * 4, dtype=np.float32)
        im.pixels.foreach_get(a)
        out.append(a.reshape(TILE, TILE, 4)[::-1].copy())
        bpy.data.images.remove(im)
    if txt is not None:
        bpy.data.objects.remove(txt, do_unlink=True)
    return out


def row(tiles: list) -> np.ndarray:
    pad = np.zeros((TILE, 4, 4), dtype=np.float32)
    pad[..., 3] = 1.0
    parts = []
    for t in tiles:
        parts += [t, pad]
    return np.concatenate(parts[:-1], axis=1)


def stack(rows: list) -> np.ndarray:
    w = max(r.shape[1] for r in rows)
    out = []
    for r in rows:
        if r.shape[1] < w:
            extra = np.zeros((r.shape[0], w - r.shape[1], 4), dtype=np.float32)
            extra[..., 3] = 1.0
            r = np.concatenate([r, extra], axis=1)
        out += [r, np.ones((6, w, 4), dtype=np.float32) * np.array([0.3, 0.3, 0.35, 1.0], dtype=np.float32)]
    return np.concatenate(out[:-1], axis=0)
