"""T-365/T-368: clipes feitos por script para o mecânico (rig meshyrig da Meshy): "comer" e "mapa" (olhando o mapa na mesa).

As poses-chave são resolvidas em Python (FK na coluna e cabeça, IK de 2 ossos nos braços) e gravadas por quadro; os ossos de
repouso NÃO são mexidos, então os clipes da biblioteca da Meshy continuam certos.

Uso: blender -b -P tools/meshy/make_character_clips.py -- RIGGED.glb OUT.glb [clipe ...]   (padrão: comer mapa)
Saída: um GLB com a malha, o esqueleto e os clipes pedidos (o slim_character.py junta com os outros).
Medidas em metros no mundo do Blender; o personagem olha para -Y, chão em Z = 0, 1,75 m.
"""
import math
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = argv[0], argv[1]
WANT = argv[2:] or ["comer", "mapa", "acenar"]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
ARM = next(o for o in bpy.data.objects if o.type == "ARMATURE")
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
if ARM.animation_data:
    ARM.animation_data_clear()
ARM.animation_data_create()
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.mode_set(mode="POSE")


class Poser:
    ARMS = ("Arm", "ForeArm", "Hand")

    def __init__(self, arm):
        self.arm = arm
        self.pb = arm.pose.bones
        for b in self.pb:
            b.rotation_mode = "QUATERNION"
        bones = arm.data.bones
        self.rest_head = {b.name: b.head_local.copy() for b in bones}
        self.rest_rot = {b.name: b.matrix_local.to_3x3().normalized() for b in bones}
        self.parent = {b.name: (b.parent.name if b.parent else None) for b in bones}
        depth = {}
        for b in bones:
            d, p = 0, b.parent
            while p:
                d += 1
                p = p.parent
            depth[b.name] = d
        self.order = sorted(self.parent, key=lambda n: depth[n])
        self.w2l = arm.matrix_world.inverted()
        self.ra = arm.matrix_world.to_3x3().normalized()
        self.delta = {}
        self.head = {}

    def to_local(self, p) -> Vector:
        return self.w2l @ Vector(p)

    def world_rot(self, axis, deg: float) -> Quaternion:
        """Rotação de `deg` graus em torno de um eixo do MUNDO, expressa no espaço da armadura."""
        q = Quaternion(axis, math.radians(deg))
        return (self.ra.inverted() @ q.to_matrix() @ self.ra).to_quaternion()

    def _apply(self, name: str) -> None:
        m = Matrix.Translation(self.head[name]) @ (self.delta[name].to_matrix() @ self.rest_rot[name]).to_4x4()
        self.pb[name].matrix = m
        bpy.context.view_layer.update()

    def _fk(self, name: str, extra: Quaternion | None) -> None:
        p = self.parent[name]
        d = self.delta[p].copy() if p else Quaternion()
        if extra is not None:
            d = extra @ d
        self.delta[name] = d
        self.head[name] = (self.head[p] + self.delta[p] @ (self.rest_head[name] - self.rest_head[p])) if p else self.rest_head[name].copy()
        self._apply(name)

    def pose(self, extra: dict, arms: dict) -> None:
        """extra = {osso: rotação do mundo composta sobre a do pai}; arms = {"Left"|"Right": (alvo_do_punho, polo_do_cotovelo)} em metros."""
        for b in self.pb:
            b.rotation_quaternion = (1, 0, 0, 0)
            b.location = (0, 0, 0)
        bpy.context.view_layer.update()
        self.delta.clear()
        self.head.clear()
        for name in self.order:
            if name in ("LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"):
                continue
            self._fk(name, extra.get(name))
        for side, (target, pole) in arms.items():
            self._solve_arm(side, target, pole)

    def _solve_arm(self, side: str, target_w, pole_w) -> None:
        a_n, f_n, h_n = side + "Arm", side + "ForeArm", side + "Hand"
        sh = self.parent[a_n]
        S = self.head[sh] + self.delta[sh] @ (self.rest_head[a_n] - self.rest_head[sh])
        E0, W0, S0 = self.rest_head[f_n], self.rest_head[h_n], self.rest_head[a_n]
        L1, L2 = (E0 - S0).length, (W0 - E0).length
        T, P = self.to_local(target_w), self.to_local(pole_w)
        v = T - S
        d = min(max(v.length, 1e-3), (L1 + L2) * 0.995)
        u = v.normalized()
        Tc = S + u * d
        a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        h = math.sqrt(max(L1 * L1 - a * a, 0.0))
        pv = P - S
        n = pv - u * pv.dot(u)
        n = n.normalized() if n.length > 1e-6 else Vector((0, 0, -1))
        E = S + u * a + n * h
        r1 = (E0 - S0).normalized().rotation_difference((E - S).normalized())
        r2 = ((r1 @ (W0 - E0)).normalized().rotation_difference((Tc - E).normalized())) @ r1
        for name, rot, hd in ((a_n, r1, S), (f_n, r2, E), (h_n, r2, Tc)):
            self.delta[name] = rot
            self.head[name] = hd
            self._apply(name)

    def key(self, frame: int) -> None:
        for name in self.order:
            self.pb[name].keyframe_insert("rotation_quaternion", frame=frame)
        self.pb["Hips"].keyframe_insert("location", frame=frame)


P = Poser(ARM)
X = (1, 0, 0)
Z = (0, 0, 1)


def pose_frame(spine_deg: float = 0.0, head_pitch: float = 0.0, head_yaw: float = 0.0, left=None, right=None,
               l_pole=(0.55, 0.20, 0.95), r_pole=(-0.55, 0.20, 0.95)) -> None:
    """spine_deg = inclinação total para a frente (dividida nas 3 vértebras); head_pitch + = olha para baixo."""
    extra = {}
    if spine_deg:
        for n in ("Spine02", "Spine01", "Spine"):
            extra[n] = P.world_rot(X, spine_deg / 3.0)
    if head_pitch or head_yaw:
        extra["Head"] = P.world_rot(X, head_pitch) @ P.world_rot(Z, head_yaw)
    arms = {}
    if left is not None:
        arms["Left"] = (left, l_pole)
    if right is not None:
        arms["Right"] = (right, r_pole)
    P.pose(extra, arms)


def clip(name: str, keys: list, loop_frame: int) -> None:
    """keys = [(quadro, kwargs de pose_frame)]; o último quadro repete o primeiro (loop)."""
    for f, kw in keys:
        pose_frame(**kw)
        P.key(f)
    act = ARM.animation_data.action
    act.name = name
    act.use_fake_user = True
    tr = ARM.animation_data.nla_tracks.new()
    tr.name = name
    tr.strips.new(name, 0, act)
    ARM.animation_data.action = None
    print("CLIP", name, "frames", tuple(act.frame_range), "keys", len(keys))


# ------------------------------------------------------------------ comer: mão esquerda segura o pacote, a direita come
L_IDLE = (0.24, 0.02, 0.99)
R_IDLE = (-0.24, 0.02, 0.99)
L_HOLD = (0.12, -0.27, 1.22)       # punho esquerdo: segura o pacote na frente do peito
R_BAG = (0.07, -0.27, 1.34)        # punho direito entra pela boca do pacote (por cima)
R_BAG2 = (0.07, -0.28, 1.31)
R_MOUTH = (-0.02, -0.115, 1.455)   # punho logo abaixo da boca: os dedos sobem até ela (boca ~1,58 m; testa ~1,68 m)
R_REST = (-0.12, -0.14, 1.27)      # mastigando a mão desce um pouco
R_WIPE_A = (-0.04, -0.17, 1.04)
R_WIPE_B = (-0.21, -0.15, 1.00)


def eat_keys() -> list:
    def k(right, pitch=0.0):
        return dict(left=L_HOLD, right=right, head_pitch=pitch)
    return [
        (0, k(R_IDLE)), (14, k(R_BAG, 6)), (26, k(R_BAG2, 8)), (46, k(R_MOUTH, -4)), (56, k(R_MOUTH, -3)),
        (64, k(R_REST, 4)), (70, k(R_REST, -1)), (76, k(R_REST, 4)), (82, k(R_REST, -1)), (88, k(R_REST, 4)),
        (98, k(R_BAG, 6)), (108, k(R_BAG2, 8)), (126, k(R_MOUTH, -4)), (134, k(R_MOUTH, -3)),
        (142, k(R_REST, 4)), (148, k(R_REST, -1)), (154, k(R_REST, 4)), (160, k(R_REST, -1)), (166, k(R_REST, 4)),
        (178, k(R_WIPE_A, 8)), (186, k(R_WIPE_B, 8)), (194, k(R_WIPE_A, 8)), (202, k(R_WIPE_B, 8)),
        (218, dict(left=L_HOLD, right=R_IDLE, head_pitch=2)), (240, k(R_IDLE)),
    ]


# ------------------------------------------------------------------ mapa: inclinado sobre a mesa (tampo a 0,79 m), olhando o mapa
MAP_LEAN = 33.0
L_ON = (0.19, -0.34, 0.86)
R_ON = (-0.19, -0.34, 0.86)
R_SLIDE = (-0.10, -0.50, 0.85)     # a mão direita desliza pelo mapa (aponta uma cidade)
R_SLIDE2 = (-0.30, -0.44, 0.85)
L_TAP = (0.27, -0.46, 0.85)
R_CHIN = (-0.06, -0.15, 1.34)      # pensativo: mão perto do queixo
LP = (0.62, 0.05, 1.00)
RP = (-0.62, 0.05, 1.00)


def map_keys() -> list:
    def k(left=L_ON, right=R_ON, lean=MAP_LEAN, pitch=18.0, yaw=0.0):
        return dict(spine_deg=lean, head_pitch=pitch, head_yaw=yaw, left=left, right=right, l_pole=LP, r_pole=RP)
    return [
        (0, k()),
        (30, k(pitch=22.0, yaw=6.0)),
        (60, k(right=R_SLIDE, pitch=26.0, yaw=-8.0)),
        (84, k(right=R_SLIDE2, pitch=26.0, yaw=-14.0)),
        (108, k(pitch=20.0, yaw=0.0)),
        (130, k(right=R_CHIN, lean=14.0, pitch=8.0, yaw=0.0)),
        (160, k(right=R_CHIN, lean=14.0, pitch=10.0, yaw=10.0)),
        (184, k(left=L_TAP, pitch=24.0, yaw=8.0)),
        (206, k(left=L_TAP, pitch=24.0, yaw=8.0)),
        (226, k(pitch=18.0, yaw=0.0)),
        (240, k()),
    ]


# ------------------------------------------------------------------ acenar: a mão direita na altura do ombro, balança de um lado a outro
R_WAVE_A = (-0.27, -0.16, 1.60)
R_WAVE_B = (-0.45, -0.16, 1.62)


def wave_keys() -> list:
    def k(x, pitch=-2.0, yaw=0.0):
        return dict(left=L_IDLE, right=(x[0], x[1], x[2]), head_pitch=pitch, head_yaw=yaw, r_pole=(-0.62, 0.30, 1.05))
    seq = [(0, k(R_IDLE)), (10, k((-0.30, -0.18, 1.45), -2.0, -6.0)), (18, k(R_WAVE_A, -2.0, -6.0))]
    f = 18
    for i in range(5):
        f += 7
        seq.append((f, k(R_WAVE_B if i % 2 == 0 else R_WAVE_A, -2.0, -6.0)))
    seq.append((f + 10, k((-0.30, -0.18, 1.45), 0.0, 0.0)))
    seq.append((f + 22, k(R_IDLE)))
    return seq


if "comer" in WANT:
    clip("comer", eat_keys(), 240)
if "mapa" in WANT:
    clip("mapa", map_keys(), 240)
if "acenar" in WANT:
    clip("acenar", wave_keys(), 0)

bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animations=True,
                          export_animation_mode="NLA_TRACKS", export_force_sampling=True,
                          export_image_format="JPEG", export_jpeg_quality=70)
print("OK", OUT)
