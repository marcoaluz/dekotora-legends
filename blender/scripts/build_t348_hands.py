"""T-348 / T-351: driver's hand for the first-person cab, made from Marco's hand model (declared free of licence by
Marco, 2026-11-08; docs/CREDITOS_INTERIOR_T348.md). Source: docs/Referencias/Cabine_interior_mao/Modelos de mão/hand.fbx
(forearm + hand, 109k triangles, 20 finger bones). The originals stay outside game/ (~97 MB); only the reduced mesh goes in.

    blender -b --factory-startup -P blender/scripts/build_t348_hands.py -- [--src ARQ.fbx] [--tris 1600]
            [--out ARQ.glb] [--preview PASTA_ABS]

Steps (deterministic):
1. Back to the REST pose (T-351: the FBX comes in with another pose stored on the bones; curling on top of it closed
   the fist inside the rim: fingertips through the wheel, hand floating above it).
2. Rim axis in the palm, parallel to the knuckle line, at the palm crease: tube radius of the game's wheel
   (wheel_t348.json "tube_r") + the glove thickness measured on the mesh (ray casts from the bones).
3. Fingers closer together (less splay) and each phalanx turned about the rim axis until it touches the tube (the
   finger follows the rim instead of a fixed angle); thumb pressed on the rim from the other side.
4. Apply the pose; cut the forearm 4.5 cm above the wrist (the jacket sleeve covers it in the game); reduce to ~1600
   triangles; scale to a real gloved hand (wrist to middle fingertip 0.19 m) and place it in the GRIP frame of
   CockpitDriver: x = along the rim (the right hand's thumb on -x, towards 12 o'clock), y = out from the wheel centre,
   z = towards the driver, origin on the rim centre line, knuckles at ~55 degrees.
5. Contact: any vertex still inside the tube is pushed out to its surface (glove pressed on the rim).
6. Ambient occlusion baked into the vertex colour WITH the rim in the scene (contact shadow under the fingers).
It is a RIGHT hand; the game mirrors it for the left and rolls it about the rim towards the arm (CockpitDriver).
Outputs game/assets/vehicles/dekotora/interior/hand_t348.glb (+ .json: triangles, wrist point, forearm direction, cuff
point and radius, rim tube radius).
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
from mathutils.bvhtree import BVHTree

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "docs", "Referencias", "Cabine_interior_mao", "Modelos de mão", "hand.fbx")
OUT = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior", "hand_t348.glb")
WHEEL_INFO = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "interior", "wheel_t348.json")
FINGERS = {"index": ["Bone.006", "Bone.007", "Bone.008", "Bone.008_end"],
           "middle": ["Bone.010", "Bone.011", "Bone.012", "Bone.012_end"],
           "ring": ["Bone.014", "Bone.015", "Bone.016", "Bone.016_end"],
           "pinky": ["Bone.018", "Bone.019", "Bone.020", "Bone.020_end"]}
THUMB = ["Bone.002", "Bone.003", "Bone.004", "Bone.004_end"]
HAND_LEN_M = 0.19                          # wrist root to the middle fingertip
KNUCKLE_DEG = 55.0
WHEEL_R = 0.235                            # rim centre line radius (CockpitLayout.WHEEL_R)
CLEAR_M = 0.0012                           # glove surface this far off the rim
CREASE_M = 0.012                           # rim this far behind the knuckles (towards the wrist), in the palm crease
SPLAY_KEEP = 0.45                          # how much of the source finger spread is kept
DIAG_DEG = 30.0                            # power grip: the rim runs across the palm from the index base towards the
                                           # heel of the hand (pinky side nearer the wrist), so the forearm comes in
                                           # at an angle to the rim like a real driver's (not square to it)
CUT_M = 0.045                              # forearm kept above the wrist root
THUMB_ALONG = 0.75                         # how far the thumb swings to lie along the rim


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"src": SRC, "tris": 1600, "preview": None, "out": OUT}
    i = 0
    while i < len(a):
        if a[i] in ("--src", "--preview", "--out"):
            o[a[i][2:]] = a[i + 1]
            i += 1
        elif a[i] == "--tris":
            o["tris"] = int(a[i + 1])
            i += 1
        i += 1
    return o


def tube_radius():
    try:
        with open(WHEEL_INFO, encoding="utf-8") as fh:
            return float(json.load(fh)["tube_r"])
    except (OSError, KeyError, ValueError):
        return 0.021


class Rig:
    def __init__(self, arm):
        self.arm = arm
        self.mw = arm.matrix_world.copy()
        self.inv3 = self.mw.inverted().to_3x3()

    def head(self, name):
        return self.mw @ self.arm.pose.bones[name].head

    def tail(self, name):
        return self.mw @ self.arm.pose.bones[name].tail

    def rotate(self, name, axis_world, deg):
        """Turns a bone (and its children) about its head, axis in world space."""
        pb = self.arm.pose.bones[name]
        ax = (self.inv3 @ axis_world).normalized()
        h = pb.head.copy()
        pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(deg), 4, ax) @ Matrix.Translation(-h) @ pb.matrix
        bpy.context.view_layer.update()


def rot_about(p, origin, axis, deg):
    return origin + Matrix.Rotation(math.radians(deg), 3, axis) @ (p - origin)


def wrap_bone(rig, name, tip_name, axis, dist_fn, target):
    """Smallest turn of `name` about `axis` (through its head) that brings the segment head->tip down to `target`
    distance from the rim axis (sampled along the segment). Returns the angle used."""
    h = rig.head(name)
    t = rig.tail(tip_name) if tip_name else rig.tail(name)
    best, best_d = 0.0, 1e9
    for step in range(0, 1501):
        deg = step * 0.1
        tt = rot_about(t, h, axis, deg)
        d = min(dist_fn(h.lerp(tt, f)) for f in (0.35, 0.6, 0.8, 1.0))
        if d <= target:
            best = deg
            break
        if d < best_d:
            best_d, best = d, deg
    rig.rotate(name, axis, best)
    return best


def wrap_bone2(rig, name, tip_name, axis, dist_fn, target):
    """Like wrap_bone, trying both turning directions (the thumb can reach the rim either way): the smaller turn that
    touches wins; if neither touches, the turn that gets closest."""
    h = rig.head(name)
    t = rig.tail(tip_name) if tip_name else rig.tail(name)
    found = []
    for sign in (1.0, -1.0):
        best, best_d, hit = 0.0, 1e9, False
        for step in range(0, 901):
            deg = step * 0.1 * sign
            tt = rot_about(t, h, axis, deg)
            d = min(dist_fn(h.lerp(tt, f)) for f in (0.35, 0.6, 0.8, 1.0))
            if d <= target:
                best, hit = deg, True
                break
            if d < best_d:
                best_d, best = d, deg
        found.append((0 if hit else 1, abs(best) if hit else best_d, best))
    found.sort()
    rig.rotate(name, axis, found[0][2])
    return found[0][2]


def main():
    o = args()
    tube = tube_radius()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=o["src"])
    arm = next(x for x in bpy.context.scene.objects if x.type == "ARMATURE")
    mesh = next(x for x in bpy.context.scene.objects if x.type == "MESH")
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    for pb in arm.pose.bones:                                        # 1. rest pose (the FBX carries another one)
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    rig = Rig(arm)
    w = rig.head("Bone.002")                                         # all chains start at the wrist root
    mcp = rig.head("Bone.010")
    f = (mcp - w).normalized()                                       # wrist -> middle knuckle
    k = rig.head("Bone.006") - rig.head("Bone.018")                  # pinky -> index knuckles
    kk = (k - f * k.dot(f)).normalized()
    n = kk.cross(f).normalized()
    tip = rig.tail("Bone.012_end")
    if (tip - mcp).dot(n) < 0.0:                                     # palm = the side the relaxed fingers curl to
        n = -n
    hand_len = (tip - w).length
    scale = HAND_LEN_M / hand_len                                    # source units -> metres
    # glove thickness on the palm side, from the rest mesh (ray casts from inside the hand)
    dg = bpy.context.evaluated_depsgraph_get()
    rest_me = bpy.data.meshes.new_from_object(mesh.evaluated_get(dg))
    rest_me.transform(mesh.matrix_world)
    bm = bmesh.new()
    bm.from_mesh(rest_me)
    bvh = BVHTree.FromBMesh(bm)

    def thick(p, d):
        hit = bvh.ray_cast(p, d)
        return hit[3] if hit[0] is not None else 0.1 / scale

    t_palm = thick(mcp - f * (CREASE_M / scale), n)
    t_fing = {nm: thick(rig.head(ch[0]).lerp(rig.tail(ch[0]), 0.5), n) for nm, ch in FINGERS.items()}
    t_thumb = thick(rig.head("Bone.003").lerp(rig.tail("Bone.003"), 0.5), n)
    bm.free()
    bpy.data.meshes.remove(rest_me)
    # 2. rim axis: parallel to the knuckle line, under the palm crease
    tube_s = tube / scale
    clear_s = CLEAR_M / scale
    centre = mcp - f * (CREASE_M / scale) + n * (t_palm + tube_s + clear_s)
    ra = (kk * math.cos(math.radians(DIAG_DEG)) + f * math.sin(math.radians(DIAG_DEG))).normalized()   # rim axis

    def dist(p):
        v = p - centre
        return (v - ra * v.dot(ra)).length

    curl_axis = kk.copy()                                            # turning about it moves the fingers to the palm
    if (rot_about(mcp + f, mcp, curl_axis, 10.0) - mcp).dot(n) < 0.0:
        curl_axis = -curl_axis
    # 3. fingers: less splay, then wrap each phalanx on the tube
    angles = {}
    for nm, ch in FINGERS.items():
        d = (rig.tail(ch[0]) - rig.head(ch[0])).normalized()
        d2 = (d - kk * (d.dot(kk) * (1.0 - SPLAY_KEEP))).normalized()
        q = d.rotation_difference(d2)
        if q.angle > 1e-4:
            rig.rotate(ch[0], q.axis, math.degrees(q.angle))
        target = tube_s + t_fing[nm] + clear_s
        angles[nm] = [round(wrap_bone(rig, ch[j], ch[j + 1] if j == 2 else None, curl_axis, dist, target), 1)
                      for j in range(3)]
    # thumb: lies along the rim towards the 12 o'clock side (swing of its first phalanx towards the rim direction),
    # brought down onto the rim by its metacarpal, the tip wrapped on it (either way, whichever touches first)
    th_target = tube_s + t_thumb + clear_s
    th_side = ra if (rig.tail("Bone.004_end") - mcp).dot(ra) > 0.0 else -ra
    d3 = (rig.tail("Bone.003") - rig.head("Bone.003")).normalized()
    along = (th_side - n * th_side.dot(n) * 0.35).normalized()       # along the rim, a little down onto it
    q = d3.rotation_difference(along)
    if q.angle > 1e-4:
        rig.rotate("Bone.003", q.axis, math.degrees(q.angle) * THUMB_ALONG)
    th = [round(wrap_bone2(rig, "Bone.002", "Bone.003", th_side, dist, th_target), 1),
          round(wrap_bone2(rig, "Bone.004", "Bone.004_end", th_side, dist, th_target), 1)]
    thumb_pt = rig.head("Bone.003")
    # T-351: right hand <=> the thumb is on the (finger x palm normal) side. Marco's hand.fbx is a LEFT hand: it is
    # mirrored into a right one when placed (the game mirrors it back for the left side).
    right_src = (rig.tail("Bone.004_end") - mcp).dot(f.cross(n)) > 0.0
    fore = (rig.tail("Bone.001") - rig.head("Bone.001")).normalized()   # wrist -> elbow
    bpy.ops.object.mode_set(mode="OBJECT")
    # 4. apply the pose
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(mesh.evaluated_get(dg))
    hand = bpy.data.objects.new("M_hand", me)
    bpy.context.scene.collection.objects.link(hand)
    me.transform(mesh.matrix_world)
    for x in list(bpy.context.scene.objects):
        if x is not hand:
            bpy.data.objects.remove(x, do_unlink=True)
    cut = CUT_M / scale
    bm = bmesh.new()
    bm.from_mesh(me)
    kill = [v for v in bm.verts if (v.co - w).dot(fore) > cut]
    bmesh.ops.delete(bm, geom=kill, context="VERTS")
    bm.to_mesh(me)
    bm.free()
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    dec = hand.modifiers.new("dec", "DECIMATE")
    dec.ratio = min(1.0, o["tris"] / max(tris, 1))
    dg = bpy.context.evaluated_depsgraph_get()
    me2 = bpy.data.meshes.new_from_object(hand.evaluated_get(dg))
    hand.modifiers.clear()
    hand.data = me2
    # into the grip frame: rim axis -> x (thumb on -x), axis->knuckle direction -> KNUCKLE_DEG in (y, z)
    xg = -ra if (thumb_pt - mcp).dot(ra) > 0 else ra
    on_axis = centre + ra * (mcp - centre).dot(ra)
    u = mcp - on_axis
    u = (u - xg * u.dot(xg)).normalized()
    v = xg.cross(u).normalized()
    if not right_src:
        v = -v                                                       # reflection: left hand -> right hand
    src_basis = Matrix((xg, u, v)).transposed()
    a = math.radians(KNUCKLE_DEG)
    gu = Vector((0.0, math.cos(a), math.sin(a)))
    gx = Vector((1.0, 0.0, 0.0))
    dst_basis = Matrix((gx, gu, gx.cross(gu))).transposed()
    rot = dst_basis @ src_basis.inverted()
    m = Matrix.Diagonal((scale, scale, scale, 1.0)) @ rot.to_4x4() @ Matrix.Translation(-on_axis)
    hand.data.transform(m)
    if not right_src:                                                # a reflection turns the faces inside out
        bm = bmesh.new()
        bm.from_mesh(hand.data)
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        bm.to_mesh(hand.data)
        bm.free()
    wrist = m @ w
    fore_g = (rot @ fore).normalized()
    # 5. contact: nothing inside the tube
    surf = tube + CLEAR_M
    pushed = 0
    for vt in hand.data.vertices:                                    # against the real (curved) rim: torus
        p = vt.co
        cx, cy = p.x, p.y + WHEEL_R                                  # from the wheel centre, in the wheel plane
        rxy = math.hypot(cx, cy)
        if rxy < 1e-6:
            continue
        ox, oy = cx / rxy * WHEEL_R, cy / rxy * WHEEL_R              # nearest point of the rim centre line
        dx, dy, dz = cx - ox, cy - oy, p.z
        r = math.sqrt(dx * dx + dy * dy + dz * dz)
        if r < surf:
            if r < 1e-6:
                dx, dy, dz, r = cx / rxy, cy / rxy, 0.0, 1.0
            p.x = ox + dx / r * surf
            p.y = oy + dy / r * surf - WHEEL_R
            p.z = dz / r * surf
            pushed += 1
    hand.data.update()
    # cuff (forearm cut) point and radius, for the sleeve in the game
    co = np.array([vt.co[:] for vt in hand.data.vertices])
    fg = np.array(fore_g[:])
    wr = np.array(wrist[:])
    along = (co - wr) @ fg
    ring = co[along > CUT_M - 0.006]
    radial = ring - wr - np.outer((ring - wr) @ fg, fg)
    cuff_r = float(np.linalg.norm(radial, axis=1).max()) if len(ring) else 0.035
    # 6. ambient occlusion between the fingers and under them (rim in the scene) -> vertex colour
    sc = bpy.context.scene
    bpy.ops.mesh.primitive_torus_add(major_radius=WHEEL_R, minor_radius=tube, major_segments=96, minor_segments=16,
                                     location=(0.0, -WHEEL_R, 0.0))   # wheel centre in the grip frame, axis = z
    rim = bpy.context.active_object
    rim.name = "rim"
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
    for x in sc.objects:
        x.select_set(False)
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
    rim.hide_set(True)
    # Godot -> Blender axes for the export (+Y up turns them back)
    hand.data.transform(Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    out = o["out"]
    os.makedirs(os.path.dirname(out), exist_ok=True)
    kw = dict(filepath=out, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
              export_cameras=False, export_lights=False, export_image_format="NONE", export_animations=False)
    try:
        bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE", **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(export_colors=True, **kw)
    rnd = lambda vv: [round(float(c), 4) for c in vv]
    info = {"tris": final_tris, "wrist": rnd(wrist), "fore_dir": rnd(fore_g), "cuff": rnd(wrist + fore_g * CUT_M),
            "cuff_r": round(cuff_r, 4), "tube_r": tube, "scale": round(scale, 5), "pushed_verts": pushed,
            "curl_deg": angles, "thumb_deg": th, "mirrored_src": not right_src, "hand": "right", "source": "hand.fbx (Marco, 2026-11-08)"}
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8") as fh:
        json.dump(info, fh, indent=2, sort_keys=True)
    print("T348_HAND", out, info, "bytes=%d" % os.path.getsize(out))
    if o["preview"]:
        hand.data.transform(Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))))   # back to Godot axes
        rim.hide_set(False)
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
        for i, d in enumerate([Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((0.5, 0.6, 0.6)), Vector((0, 1, 0.2))]):
            cam.location = d.normalized() * 0.6
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(o["preview"], "hand_view%d.png" % i)
            bpy.ops.render.render(write_still=True)


main()
