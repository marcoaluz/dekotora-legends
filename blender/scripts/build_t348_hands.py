"""T-348: driver's hand for the first-person cab, made from Marco's hand model (declared free of licence by Marco,
2026-11-08; docs/CREDITOS_INTERIOR_T348.md). Source: docs/Referencias/Cabine_interior_mao/Modelos de mão/hand.fbx (forearm +
hand, 109k triangles, 20 finger bones). The originals stay outside game/ (~97 MB); only the reduced mesh goes in.

    blender -b --factory-startup -P blender/scripts/build_t348_hands.py -- [--src ARQ.fbx] [--tris 1600]
            [--flip-palm] [--preview PASTA_ABS]

Steps (deterministic): curl the fingers around the steering-wheel rim (rotation of each finger bone about the axis
perpendicular to the finger and the palm), thumb along the rim; apply the pose; cut the forearm 4 cm above the wrist
(the jacket sleeve covers it in the game); reduce to ~1600 triangles; bake the ambient occlusion into the vertex colour
(between the fingers); scale to a real gloved hand (wrist to middle fingertip 0.19 m) and place it in the GRIP frame
of CockpitDriver: x = along the rim (the right hand's thumb on -x, towards 12 o'clock), y = out from the wheel centre, z = towards the
driver, origin on the rim centre line, knuckles at ~55 degrees. It is a RIGHT hand; the game mirrors it for the left.
Outputs game/assets/vehicles/dekotora/interior/hand_t348.glb (+ .json: triangles, wrist point, curl radius).
"""
from __future__ import annotations

import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "docs", "Referencias", "Cabine_interior_mao", "Modelos de mão", "hand.fbx")
OUT = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior", "hand_t348.glb")
FINGERS = {"index": ["Bone.006", "Bone.007", "Bone.008"], "middle": ["Bone.010", "Bone.011", "Bone.012"],
           "ring": ["Bone.014", "Bone.015", "Bone.016"], "pinky": ["Bone.018", "Bone.019", "Bone.020"]}
CURL = [62.0, 82.0, 52.0]                  # MCP, PIP, DIP (degrees) around a ~4.5 cm gloved rim
THUMB = ["Bone.003", "Bone.004"]
HAND_LEN_M = 0.19
KNUCKLE_DEG = 55.0
RIM_R = 0.019 + 0.0115                     # rim + glove thickness (CockpitDriver)


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"src": SRC, "tris": 1600, "flip": False, "preview": None}
    i = 0
    while i < len(a):
        if a[i] == "--src":
            o["src"] = a[i + 1]
            i += 1
        elif a[i] == "--tris":
            o["tris"] = int(a[i + 1])
            i += 1
        elif a[i] == "--flip-palm":
            o["flip"] = True
        elif a[i] == "--preview":
            o["preview"] = a[i + 1]
            i += 1
        i += 1
    return o


def bone_head(arm, name):
    return arm.matrix_world @ arm.pose.bones[name].head


def bone_tail(arm, name):
    return arm.matrix_world @ arm.pose.bones[name].tail


def rotate_bone(arm, name, axis, deg):
    pb = arm.pose.bones[name]
    h = pb.head.copy()
    r = Matrix.Translation(h) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-h)
    pb.matrix = r @ pb.matrix
    bpy.context.view_layer.update()


def circle_fit(pts2):
    """Least-squares circle through 2D points -> (centre, radius)."""
    A = np.array([[2 * p[0], 2 * p[1], 1.0] for p in pts2])
    b = np.array([p[0] ** 2 + p[1] ** 2 for p in pts2])
    sol = np.linalg.lstsq(A, b, rcond=None)[0]
    c = (sol[0], sol[1])
    return c, math.sqrt(max(sol[2] + c[0] ** 2 + c[1] ** 2, 1e-9))


def main():
    o = args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=o["src"])
    arm = next(x for x in bpy.context.scene.objects if x.type == "ARMATURE")
    mesh = next(x for x in bpy.context.scene.objects if x.type == "MESH")
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    w = bone_head(arm, "Bone.002")                                  # all chains start at the wrist root
    k = (bone_head(arm, "Bone.006") - bone_head(arm, "Bone.018")).normalized()     # pinky -> index knuckles
    f = (bone_head(arm, "Bone.010") - w).normalized()               # wrist -> middle knuckle
    n = k.cross(f).normalized()                                     # palm normal (sign checked on the preview)
    if o["flip"]:
        n = -n
    inv = arm.matrix_world.inverted().to_3x3()
    for name, chain in FINGERS.items():
        d = (bone_tail(arm, chain[0]) - bone_head(arm, chain[0])).normalized()
        axis = (inv @ d.cross(n)).normalized()
        for bn, deg in zip(chain, CURL):
            rotate_bone(arm, bn, axis, deg * (0.92 if name == "pinky" else 1.0))
    td = (bone_tail(arm, THUMB[0]) - bone_head(arm, THUMB[0])).normalized()
    t_axis = (inv @ td.cross(n)).normalized()
    rotate_bone(arm, "Bone.002", (inv @ f).normalized(), -12.0)     # thumb rolls towards the rim
    rotate_bone(arm, THUMB[0], t_axis, 34.0)
    rotate_bone(arm, THUMB[1], t_axis, 40.0)
    # grip circle from the middle finger joints (posed), in the plane across the knuckle line
    pts = [bone_head(arm, b) for b in FINGERS["middle"]] + [bone_tail(arm, FINGERS["middle"][-1])]
    e2 = n.copy()
    e1 = k.cross(e2).normalized()
    c2, rad = circle_fit([((p - w).dot(e1), (p - w).dot(e2)) for p in pts])
    centre = w + e1 * c2[0] + e2 * c2[1]
    mcp = bone_head(arm, FINGERS["middle"][0])
    thumb_pt = bone_head(arm, "Bone.003")
    bpy.ops.object.mode_set(mode="OBJECT")
    # apply the pose
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(mesh.evaluated_get(dg))
    hand = bpy.data.objects.new("M_hand", me)
    bpy.context.scene.collection.objects.link(hand)
    hand.matrix_world = mesh.matrix_world
    me.transform(hand.matrix_world)
    hand.matrix_world = Matrix.Identity(4)
    for x in list(bpy.context.scene.objects):
        if x is not hand:
            bpy.data.objects.remove(x, do_unlink=True)
    # cut the forearm 4 cm (in source units) above the wrist root
    fore = -f
    scale = HAND_LEN_M / 3.2
    cut = 0.045 / scale
    bm = bmesh.new()
    bm.from_mesh(me)
    kill = [v for v in bm.verts if (v.co - w).dot(fore) > cut]
    bmesh.ops.delete(bm, geom=kill, context="VERTS")
    bm.to_mesh(me)
    bm.free()
    # reduce
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    dec = hand.modifiers.new("dec", "DECIMATE")
    dec.ratio = min(1.0, o["tris"] / max(tris, 1))
    dg = bpy.context.evaluated_depsgraph_get()
    me2 = bpy.data.meshes.new_from_object(hand.evaluated_get(dg))
    hand.modifiers.clear()
    hand.data = me2
    # into the grip frame: centre -> origin, knuckle line -> +x (thumb side), MCP direction -> 55 deg (y, z)
    thumb_side = thumb_pt - mcp
    xg = -k if thumb_side.dot(k) > 0 else k     # right hand: the thumb goes to -x (towards 12 o'clock at 2 o'clock)
    u = (mcp - centre)
    u = (u - xg * u.dot(xg)).normalized()
    v = xg.cross(u).normalized()
    src_basis = Matrix((xg, u, v)).transposed()                    # columns: x, u, v in source space
    a = math.radians(KNUCKLE_DEG)
    gu = Vector((0.0, math.cos(a), math.sin(a)))
    gx = Vector((1.0, 0.0, 0.0))
    gv = gx.cross(gu)
    dst_basis = Matrix((gx, gu, gv)).transposed()
    rot = dst_basis @ src_basis.inverted()
    s = scale * (RIM_R / max(rad * scale, 1e-6)) ** 0.35             # nudge the size so the fist closes on the rim
    m = Matrix.Diagonal((s, s, s, 1.0)) @ rot.to_4x4() @ Matrix.Translation(-centre)
    hand.data.transform(m)
    wrist = m @ w
    # ambient occlusion between the fingers -> vertex colour
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 64
    sc.cycles.seed = 348
    sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = 0.02
    attr = hand.data.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    hand.data.color_attributes.active_color = attr
    for p in hand.data.polygons:
        p.use_smooth = True
    mat = bpy.data.materials.new("glove")
    hand.data.materials.clear()
    hand.data.materials.append(mat)
    bpy.context.view_layer.objects.active = hand
    hand.select_set(True)
    bpy.ops.object.bake(type="AO", target="VERTEX_COLORS", use_clear=True)
    data = np.empty(len(attr.data) * 4, dtype=np.float32)
    attr.data.foreach_get("color", data)
    data = data.reshape(-1, 4)
    data[:, :3] = 0.35 + 0.65 * data[:, :3]
    data[:, 3] = 1.0
    attr.data.foreach_set("color", data.ravel())
    hand.data.color_attributes.render_color_index = hand.data.color_attributes.active_color_index
    final_tris = sum(len(p.vertices) - 2 for p in hand.data.polygons)
    # Godot -> Blender axes for the export (+Y up turns them back)
    hand.data.transform(Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    kw = dict(filepath=OUT, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
              export_cameras=False, export_lights=False, export_image_format="NONE", export_animations=False)
    try:
        bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE", **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(export_colors=True, **kw)
    info = {"tris": final_tris, "wrist": [round(wrist.x, 4), round(wrist.y, 4), round(wrist.z, 4)],
            "curl_radius_m": round(rad * s, 4), "scale": round(s, 5), "source": "hand.fbx (Marco, 2026-11-08)"}
    with open(OUT.replace(".glb", ".json"), "w", encoding="utf-8") as fh:
        json.dump(info, fh, indent=2, sort_keys=True)
    print("T348_HAND", OUT, info, "bytes=%d" % os.path.getsize(OUT))
    if o["preview"]:
        hand.data.transform(Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))))   # back to Godot axes
        bm = bmesh.new()                                          # a rim piece for the preview (Godot axes)
        bmesh.ops.create_cone(bm, cap_ends=True, segments=24, radius1=0.019, radius2=0.019, depth=0.2,
                              matrix=Matrix.Rotation(math.radians(90), 4, "Y"))
        rme = bpy.data.meshes.new("rim")
        bm.to_mesh(rme)
        rim = bpy.data.objects.new("rim", rme)
        sc.collection.objects.link(rim)
        sc.render.engine = "BLENDER_WORKBENCH"
        sc.display.shading.color_type = "VERTEX"
        sc.render.resolution_x = 320
        sc.render.resolution_y = 320
        cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
        sc.collection.objects.link(cam)
        sc.camera = cam
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = 0.28
        os.makedirs(o["preview"], exist_ok=True)
        for i, d in enumerate([Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((0.5, 0.6, 0.6))]):
            cam.location = d.normalized() * 0.6
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(o["preview"], "hand_view%d.png" % i)
            bpy.ops.render.render(write_still=True)


main()
