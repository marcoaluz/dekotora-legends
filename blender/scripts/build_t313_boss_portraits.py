"""T-313: os 3 retratos do chefe 1 (Daigo Tanaka) (Rival1 do Marco, Meshy + Mixamo, licença confirmada) para o diálogo da Campanha:
provocando (queixo alto, olhando de cima), furioso (cabeça baixa, luz vermelha por baixo, mais perto) e confiante
(virado para a câmera, luz dourada). Mesma pose dos braços cruzados do quadro 1 do idle; só a cabeça/pescoço mudam e a
luz. Cigarro aceso entre os lábios (T-316: `lib/t316_cigarette.py`, os mesmos números do cigarro 3D do jogo, preso ao
osso da cabeça; brasa laranja com halo e um fiapo de fumaça subindo) nos 3.
T-324: luz "low key" de `lib/t324_portrait_light.py` (o rosto estourava e o cigarro sumia) + luz da brasa nos lábios; o
retrato normal (rival1.png, mesma pose e câmera do T-301) sai daqui também (expressão "normal").

Uso (raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t313_boss_portraits.py -- [--src PASTA]
      [--only normal,taunt,angry,confident] [--out PASTA_ABS] [--variant curta|ampla|forte]
  --out      outra pasta (padrão: o jogo); --variant = variação de luz para comparar (padrão "curta" = a do jogo)
  --compare  pasta com retratos antigos de mesmo nome: imprime também a medida do rosto deles (linhas T324_FACE)
Saídas: game/assets/ui/portraits/rival1{,_taunt,_angry,_confident}.png (512x640, fundo transparente).
Determinístico.
"""
import math
import os
import sys

import bpy
from mathutils import Euler, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t316_cigarette as CIG  # noqa: E402
from lib import t324_portrait_light as PL  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "assets", "ui", "portraits")

# expressão: (cabeça (x, y, z) graus, pescoço graus, câmera (dx, dz, lente)); a luz de cada uma = PL.LIGHTS[expressão]
MOODS = {
    "normal": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.55, 0.02, 70.0)),
    "taunt": ((-16.0, 0.0, 9.0), (-6.0, 0.0, 4.0), (0.62, -0.06, 70.0)),
    "angry": ((14.0, 0.0, -4.0), (8.0, 0.0, 0.0), (0.32, -0.1, 82.0)),
    "confident": ((-4.0, -12.0, 0.0), (-2.0, -6.0, 0.0), (0.45, 0.02, 72.0)),
}
FILES = {"normal": "rival1.png"}            # the others: rival1_<mood>.png


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"src": os.path.join(ROOT, "docs", "Referencias", "chefe_01", "Rival1"), "only": "normal,taunt,angry,confident",
           "out": OUT, "variant": "curta", "compare": ""}
    for i, v in enumerate(a):
        if v in ("--src", "--only", "--out", "--variant", "--compare"):
            out[v[2:]] = a[i + 1]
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


def bounds(mesh):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = mesh.evaluated_get(dg)
    pts = [ev.matrix_world @ v.co for v in ev.data.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def render(mesh, arm, mood, cig, out_dir=OUT, variant="curta", compare=""):
    head_deg, neck_deg, cam = MOODS[mood]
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
    set_engine(scene)
    PL.studio(scene, head, mood, PL.VARIANTS[variant])
    if cig is not None:
        CIG.smoke(cig, PL.SMOKE_DRIFT, PL.SMOKE_ALPHA, PL.SMOKE_GLOW, PL.SMOKE_CURL)   # the smoke rises from the tip of THIS head pose
        PL.ember_light(scene, CIG.tip_world(cig, ahead=0.004))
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
    os.makedirs(out_dir, exist_ok=True)
    scene.render.filepath = os.path.join(out_dir, FILES.get(mood, "rival1_%s.png" % mood))
    bpy.ops.render.render(write_still=True)
    print("T313_PORTRAIT", scene.render.filepath)
    face = head + Vector((0.0, -0.08, -0.04))
    face_stats(scene, c, face, scene.render.filepath, mood)
    if compare:
        face_stats(scene, c, face, os.path.join(compare, os.path.basename(scene.render.filepath)), mood + "_antes")


def face_stats(scene, cam, face, path, mood):
    """T-324: mede a luz do rosto num PNG (quadrado de 90x110 px em volta do meio do rosto, pela câmera do retrato):
    % branco estourado (os 3 canais >= 235: some o detalhe), % vermelho no teto (R >= 254: a pele perde a forma) e
    brilho médio."""
    import numpy as np
    from bpy_extras.object_utils import world_to_camera_view
    uv = world_to_camera_view(scene, cam, face)
    w, h = scene.render.resolution_x, scene.render.resolution_y
    cx, cy = int(uv.x * w), int(uv.y * h)              # from the bottom (Blender pixel order)
    img = bpy.data.images.load(path, check_existing=False)
    img.colorspace_settings.name = "Non-Color"
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    box = px[max(cy - 55, 0):cy + 55, max(cx - 45, 0):cx + 45]
    op = box[box[..., 3] > 0.9][:, :3]
    if not len(op):
        return
    white = float((op.min(axis=1) >= 235.0 / 255.0).mean() * 100.0)
    red = float((op[:, 0] >= 254.0 / 255.0).mean() * 100.0)
    lum = float((op @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)).mean() * 255.0)
    print("T324_FACE %-15s branco=%5.1f%% vermelho_no_teto=%5.1f%% brilho_medio=%3.0f" % (mood, white, red, lum))


def main():
    a = args()
    mesh, arm = load(a["src"])
    hpb = bone(arm, "head")
    cig = CIG.add(arm, hpb.name, CIG.DIR_PORTRAIT) if hpb is not None else None
    for mood in a["only"].split(","):
        render(mesh, arm, mood, cig, a["out"], a["variant"], a["compare"])


main()
