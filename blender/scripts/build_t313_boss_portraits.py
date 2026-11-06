"""T-313: os 3 retratos do chefe Ryū (Rival1 do Marco, Meshy + Mixamo, licença confirmada) para o diálogo da Campanha:
provocando (queixo alto, olhando de cima), furioso (cabeça baixa, luz vermelha por baixo, mais perto) e confiante
(virado para a câmera, luz dourada). Mesma pose dos braços cruzados do quadro 1 do idle; só a cabeça/pescoço mudam e a
luz. Cigarro aceso entre os lábios (T-316: `lib/t316_cigarette.py`, os mesmos números do cigarro 3D do jogo, preso ao
osso da cabeça; brasa laranja com halo e um fiapo de fumaça subindo) nos 3.

Uso (raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t313_boss_portraits.py -- [--src PASTA] [--only taunt,angry,confident]
Saídas: game/assets/ui/portraits/rival1_{taunt,angry,confident}.png (512x640, fundo transparente).
Determinístico. O retrato normal (rival1.png, T-301) não muda.
"""
import math
import os
import sys

import bpy
from mathutils import Euler, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t316_cigarette as CIG  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "assets", "ui", "portraits")

# expressão: (cabeça (x, y, z) graus, pescoço graus, luz principal, cor, contra-luz cor, câmera (dx, dz, lente), cigarro)
MOODS = {
    "taunt": ((-16.0, 0.0, 9.0), (-6.0, 0.0, 4.0), 240.0, (1.0, 0.86, 0.7), (0.25, 0.9, 1.0), (0.62, -0.06, 70.0)),
    "angry": ((14.0, 0.0, -4.0), (8.0, 0.0, 0.0), 420.0, (1.0, 0.18, 0.12), (1.0, 0.1, 0.05), (0.32, -0.1, 82.0)),
    "confident": ((-4.0, -12.0, 0.0), (-2.0, -6.0, 0.0), 300.0, (1.0, 0.8, 0.45), (0.25, 0.9, 1.0), (0.45, 0.02, 72.0)),
}


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"src": os.path.join(ROOT, "docs", "Referencias", "chefe_01", "Rival1"), "only": "taunt,angry,confident"}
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
    for im in bpy.data.images:
        if im.size[0] > 2048:
            im.scale(2048, 2048)
    act = bpy.data.actions[0]
    if arm.animation_data is None:
        arm.animation_data_create()
    arm.animation_data.action = act
    bpy.context.scene.frame_set(int(act.frame_range[0]))
    bpy.context.view_layer.update()
    arm.animation_data.action = None          # keeps the pose of frame 1; the head can be posed on top of it
    return mesh, arm


def bone(arm, part):
    for pb in arm.pose.bones:
        if pb.name.lower().endswith(part):
            return pb
    return None


def rotate(pb, deg):
    if pb is None:
        return
    pb.rotation_mode = "QUATERNION"
    q = Euler([math.radians(d) for d in deg], "XYZ").to_quaternion()
    pb.rotation_quaternion = pb.rotation_quaternion @ q


def set_engine(scene):
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "CYCLES"):
        try:
            scene.render.engine = eng
            break
        except TypeError:
            continue
    if scene.render.engine == "CYCLES":
        scene.cycles.samples = 48


def light(scene, name, energy, color, loc, target):
    d = bpy.data.lights.new(name, "AREA")
    d.energy = energy
    d.color = color
    d.size = 1.0
    o = bpy.data.objects.new(name, d)
    scene.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (target - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return o


def bounds(mesh):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = mesh.evaluated_get(dg)
    pts = [ev.matrix_world @ v.co for v in ev.data.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def render(mesh, arm, mood, cig):
    head_deg, neck_deg, key_e, key_c, rim_c, cam = MOODS[mood]
    scene = bpy.context.scene
    for o in list(scene.collection.objects):
        if o.type in ("LIGHT", "CAMERA"):
            bpy.data.objects.remove(o)
    for pb in arm.pose.bones:
        pb.rotation_quaternion = pb.get("_rest_q", pb.rotation_quaternion)
    hpb = bone(arm, "head")
    npb = bone(arm, "neck")
    for pb in (hpb, npb):
        if pb is not None:
            if "_rest_q" not in pb:
                pb["_rest_q"] = list(pb.rotation_quaternion)
            pb.rotation_quaternion = Quaternion(pb["_rest_q"])
    rotate(npb, neck_deg)
    rotate(hpb, head_deg)
    lo, hi = bounds(mesh)
    h = hi.z - lo.z
    head = Vector(((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, lo.z + h * 0.86))
    if cig is not None:
        CIG.smoke(cig)                        # the smoke rises from the tip of THIS head pose
    set_engine(scene)
    light(scene, "Key", key_e, key_c, (1.5, -2.2, head.z + (-0.9 if mood == "angry" else 0.4)), head)
    light(scene, "Fill", 50.0 if mood == "angry" else 70.0, (0.7, 0.75, 1.0), (-1.8, -1.6, head.z), head)
    light(scene, "Rim", 320.0, rim_c, (-0.6, 1.8, head.z + 0.6), head)
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    if scene.world is None:
        scene.world = bpy.data.worlds.new("W")
    scene.world.color = (0.02, 0.02, 0.03)
    cd = bpy.data.cameras.new("Cam")
    cd.lens = cam[2]
    c = bpy.data.objects.new("Cam", cd)
    scene.collection.objects.link(c)
    c.location = (head.x + cam[0], head.y - 1.55, head.z + cam[1])
    c.rotation_euler = (head + Vector((0, 0, -0.08)) - c.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = c
    scene.render.resolution_x = 512
    scene.render.resolution_y = 640
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    os.makedirs(OUT, exist_ok=True)
    scene.render.filepath = os.path.join(OUT, "rival1_%s.png" % mood)
    bpy.ops.render.render(write_still=True)
    print("T313_PORTRAIT", scene.render.filepath)


def main():
    a = args()
    mesh, arm = load(a["src"])
    hpb = bone(arm, "head")
    cig = CIG.add(arm, hpb.name, CIG.DIR_PORTRAIT) if hpb is not None else None
    for mood in a["only"].split(","):
        render(mesh, arm, mood, cig)


main()
