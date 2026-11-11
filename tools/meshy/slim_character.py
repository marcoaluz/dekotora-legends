"""Junta um personagem rigado da Meshy + clipes de animação em UM GLB leve.

Uso (Blender em background):
  blender -b -P tools/meshy/slim_character.py -- OUT.glb RIGGED.glb TEX_SIZE nome=arquivo.glb [nome=arquivo.glb ...]

- Reduz as texturas para TEX_SIZE x TEX_SIZE (a Meshy entrega 4K+ por imagem, ~50 MB).
- Cada arquivo de animação tem a mesma malha e o mesmo esqueleto do rigado: só a ação (clipe) é aproveitada.
- Um arquivo com vários clipes (action_ids) mantém os nomes de ação originais; com um clipe só, usa "nome".
- Determinístico: mesma entrada, mesma saída.
"""
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
out_path, rigged_path, tex_size = argv[0], argv[1], int(argv[2])
clips = [a.split("=", 1) for a in argv[3:]]


def clean() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def import_glb(path: str) -> set:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return set(bpy.data.objects) - before


clean()
import_glb(rigged_path)
armature = next(o for o in bpy.data.objects if o.type == "ARMATURE")
bone_names = sorted(b.name for b in armature.data.bones)
print("BONES", len(bone_names), bone_names)

# Ações que já vieram com o rigado (normalmente nenhuma)
for act in list(bpy.data.actions):
    bpy.data.actions.remove(act)

if armature.animation_data:
    armature.animation_data_clear()  # resto da pose de repouso (clip0) que a Meshy põe no arquivo do rig
armature.animation_data_create()
armature.animation_data.action = None
collected = []
for name, path in clips:
    new_objs = import_glb(path)
    arm2 = next((o for o in new_objs if o.type == "ARMATURE"), None)
    acts = []
    if arm2 and arm2.animation_data and arm2.animation_data.action:
        acts.append(arm2.animation_data.action)
    # arquivo com várias ações: o importador do Blender põe cada uma numa faixa NLA
    if arm2 and arm2.animation_data:
        for track in arm2.animation_data.nla_tracks:
            for strip in track.strips:
                if strip.action and strip.action not in acts:
                    acts.append(strip.action)
    for a in bpy.data.actions:
        if a not in acts and a.users == 0:
            acts.append(a)
    if len(acts) == 1:
        acts[0].name = name
    for a in acts:
        a.use_fake_user = True
        collected.append(a)
        print("CLIP", name, "->", a.name, "frames", tuple(a.frame_range))
    for o in new_objs:
        bpy.data.objects.remove(o, do_unlink=True)

# Cada clipe vira uma faixa NLA do esqueleto (o exportador só liga a ação ao esqueleto assim)
for a in collected:
    tr = armature.animation_data.nla_tracks.new()
    tr.name = a.name
    tr.strips.new(a.name, int(a.frame_range[0]), a)

# Texturas menores
for img in bpy.data.images:
    if img.size[0] > tex_size:
        img.scale(tex_size, tex_size)
        print("TEX", img.name, "->", tex_size)

bpy.ops.export_scene.gltf(
    filepath=out_path,
    export_format="GLB",
    export_animations=True,
    export_animation_mode="NLA_TRACKS",
    export_force_sampling=True,
    export_image_format="JPEG",
    export_jpeg_quality=85,
    export_apply=False,
)
print("OK", out_path)
