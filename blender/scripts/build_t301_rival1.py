"""T-301: modelo 3D do rival (Meshy "Japanese Trucker Rival", animado no Mixamo, do Marco; licença confirmada por ele)
para o jogo: GLB leve para o celular + retrato 2D + folha de prévia.

Uso (na raiz do projeto):
    blender -b --factory-startup -P blender/scripts/build_t301_rival1.py -- [--src PASTA] [--only glb,portrait,preview]
      --src      pasta com o .fbx (padrão docs/Referencias/chefe_01/Rival1; fora do Git)
      saídas:    game/assets/people/rival1/rival1.glb  (malha ~10 mil triângulos, 66 ossos, textura 1024, animação "idle")
                 game/assets/ui/portraits/rival1.png   (retrato 512x640, fundo transparente; T-316: com o cigarro aceso;
                                                        T-324: luz de lib/t324_portrait_light.py, igual ao
                                                        build_t313_boss_portraits.py --only normal)
                 blender/renders/t301/preview.png      (4 quadros da animação, de frente)
Determinístico: mesma entrada, mesma saída. Sem Pillow (redução de imagem pelo próprio Blender).
"""
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t316_cigarette as CIG  # noqa: E402
from lib import t324_portrait_light as PL  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEX_BASE = 1024          # cor (era 4096)
TEX_ROUGH = 512          # rugosidade/metal (era 4096)


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"src": os.path.join(ROOT, "docs", "Referencias", "chefe_01", "Rival1"), "only": "glb,portrait,preview"}
    for i, v in enumerate(a):
        if v == "--src":
            out["src"] = a[i + 1]
        elif v == "--only":
            out["only"] = a[i + 1]
    return out


def load(src):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    fbx = [f for f in sorted(os.listdir(src)) if f.lower().endswith(".fbx")][0]
    bpy.ops.import_scene.fbx(filepath=os.path.join(src, fbx))
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    mesh.name = "Rival1Body"
    arm.name = "Rival1Rig"
    act = bpy.data.actions[0]
    act.name = "idle"
    if arm.animation_data is None:
        arm.animation_data_create()
    arm.animation_data.action = act
    for im in bpy.data.images:
        n = im.name.lower()
        size = TEX_BASE if "basecolor" in n else TEX_ROUGH
        if im.size[0] > size:
            im.scale(size, size)
        im.pack()
    return mesh, arm, act


def export_glb(mesh, arm):
    out_dir = os.path.join(ROOT, "game", "assets", "people", "rival1")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, "rival1.glb")
    bpy.ops.object.select_all(action="DESELECT")
    mesh.select_set(True)
    arm.select_set(True)
    kw = dict(filepath=path, export_format="GLB", use_selection=True, export_animations=True, export_apply=False,
              export_yup=True)
    try:
        bpy.ops.export_scene.gltf(export_image_format="JPEG", export_jpeg_quality=88, **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(**kw)
    tris = sum(len(p.vertices) - 2 for p in mesh.data.polygons)
    print("T301_GLB %s tris=%d bones=%d bytes=%d" % (path, tris, len(arm.data.bones), os.path.getsize(path)))


def set_engine(scene):
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "CYCLES"):
        try:
            scene.render.engine = eng
            break
        except TypeError:
            continue
    if scene.render.engine == "CYCLES":
        scene.cycles.samples = 48


def studio(scene, target, height):
    """Three-point light, warm key / cyan rim (the neon of the game), transparent film."""
    def light(name, kind, energy, color, loc):
        d = bpy.data.lights.new(name, kind)
        d.energy = energy
        d.color = color
        if kind == "AREA":
            d.size = 1.2
        o = bpy.data.objects.new(name, d)
        scene.collection.objects.link(o)
        o.location = loc
        direction = target - Vector(loc)
        o.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
        return o
    light("Key", "AREA", 260.0, (1.0, 0.86, 0.7), (1.6, -2.2, height + 0.4))
    light("Fill", "AREA", 70.0, (0.7, 0.75, 1.0), (-1.8, -1.6, height))
    light("Rim", "AREA", 300.0, (0.25, 0.9, 1.0), (-0.6, 1.8, height + 0.6))
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("W")
    world.color = (0.02, 0.02, 0.03)
    scene.world = world


def camera(scene, loc, target, lens):
    cd = bpy.data.cameras.new("Cam")
    cd.lens = lens
    cam = bpy.data.objects.new("Cam", cd)
    scene.collection.objects.link(cam)
    cam.location = loc
    cam.rotation_euler = (target - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    return cam


def bounds(mesh):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = mesh.evaluated_get(dg)
    pts = [ev.matrix_world @ v.co for v in ev.data.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def render_portrait(mesh, act, arm=None):
    scene = bpy.context.scene
    scene.frame_set(int(act.frame_range[0]))
    head_pb = next((pb for pb in arm.pose.bones if pb.name.lower().endswith("head")), None) if arm is not None else None
    cig = CIG.add(arm, head_pb.name, CIG.DIR_PORTRAIT) if head_pb is not None else None   # T-316: lit cigarette
    lo, hi = bounds(mesh)
    h = hi.z - lo.z
    head = Vector(((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, lo.z + h * 0.86))
    set_engine(scene)
    PL.studio(scene, head, "normal")          # T-324: low-key light (the old studio() blew the face out)
    if cig is not None:
        CIG.smoke(cig, PL.SMOKE_DRIFT, PL.SMOKE_ALPHA, PL.SMOKE_GLOW, PL.SMOKE_CURL)
        PL.ember_light(scene, CIG.tip_world(cig, ahead=0.004))
    # front is -Y in Blender after the FBX import (Mixamo characters face the viewer); slight 3/4 from the right
    camera(scene, (head.x + 0.55, head.y - 1.55, head.z + 0.02), head + Vector((0, 0, -0.08)), 70.0)
    scene.render.resolution_x = 512
    scene.render.resolution_y = 640
    out = os.path.join(ROOT, "game", "assets", "ui", "portraits")
    os.makedirs(out, exist_ok=True)
    scene.render.filepath = os.path.join(out, "rival1.png")
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    bpy.ops.render.render(write_still=True)
    print("T301_PORTRAIT", scene.render.filepath, "height_m=%.3f" % h)


def render_preview(mesh, act):
    scene = bpy.context.scene
    lo, hi = bounds(mesh)
    mid = (lo + hi) * 0.5
    set_engine(scene)
    if scene.camera is None:
        studio(scene, mid, mid.z)
    camera(scene, (mid.x, mid.y - 4.2, mid.z), mid, 50.0)
    scene.render.resolution_x = 360
    scene.render.resolution_y = 540
    out = os.path.join(ROOT, "blender", "renders", "t301")
    os.makedirs(out, exist_ok=True)
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    frames = [f0, f0 + (f1 - f0) // 3, f0 + 2 * (f1 - f0) // 3, f1]
    for i, f in enumerate(frames):
        scene.frame_set(f)
        scene.render.filepath = os.path.join(out, "frame_%d.png" % i)
        bpy.ops.render.render(write_still=True)
    print("T301_PREVIEW", out, frames)


def main():
    a = args()
    mesh, arm, act = load(a["src"])
    only = a["only"].split(",")
    if "glb" in only:
        export_glb(mesh, arm)
    if "portrait" in only:
        render_portrait(mesh, act, arm)
    if "preview" in only:
        render_preview(mesh, act)


main()
