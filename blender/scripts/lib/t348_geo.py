"""T-348: geometry helpers for the cab interior kit, written in GODOT coordinates (x right, y up, front = -z).

Every part is its own object with one material (the material NAME is the region/key the game uses: "dash_top",
"seat", "atlas", "chrome"...). `finish()` applies the modifiers, joins the parts of a module, writes UVs (metres by
box projection; the "atlas" faces keep the UV of their atlas cell) and the module goes to the build script, which
bakes the ambient occlusion into the vertex colour and exports one .glb. Godot -> Blender happens only at export
(`to_blender`), so all numbers here read like the game code (CockpitLayout).
"""
from __future__ import annotations

import json
import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

ATLAS: dict = {}
ATLAS_SIZE = (512, 512)

PREVIEW_COLORS = {
    "dash": (0.36, 0.35, 0.33, 1), "dash_top": (0.18, 0.18, 0.19, 1), "trim": (0.24, 0.25, 0.27, 1),
    "liner": (0.62, 0.60, 0.55, 1), "door": (0.30, 0.30, 0.29, 1), "door_insert": (0.42, 0.41, 0.38, 1),
    "seat": (0.23, 0.23, 0.24, 1), "seat_side": (0.13, 0.13, 0.14, 1), "floor": (0.11, 0.11, 0.11, 1),
    "wheel": (0.11, 0.11, 0.12, 1), "rubber": (0.06, 0.06, 0.07, 1), "metal": (0.24, 0.25, 0.27, 1),
    "chrome": (0.85, 0.86, 0.88, 1), "gold": (0.85, 0.66, 0.27, 1), "atlas": (0.9, 0.9, 0.9, 1),
    "mirror_in": (0.55, 0.62, 0.70, 1), "bulb": (1.0, 0.95, 0.8, 1), "ctx": (0.5, 0.5, 0.5, 1),
}


def load_atlas(path: str) -> None:
    with open(path, encoding="utf-8") as f:
        d = json.load(f)
    ATLAS.clear()
    ATLAS.update(d["cells"])
    global ATLAS_SIZE
    ATLAS_SIZE = tuple(d["size"])


def cell_uv(cell: str, u: float, v: float) -> tuple:
    """(u, v) in 0..1 inside the cell (v = 0 at the TOP of the cell) -> Blender UV (origin bottom-left; glTF flips)."""
    x, y, w, h = ATLAS[cell]
    W, H = ATLAS_SIZE
    px = x + 0.5 + u * (w - 1.0)
    py = y + 0.5 + v * (h - 1.0)
    return (px / W, 1.0 - py / H)


def material(name: str):
    m = bpy.data.materials.get(name)
    if m is None:
        m = bpy.data.materials.new(name)
        m.diffuse_color = PREVIEW_COLORS.get(name, (0.5, 0.5, 0.5, 1))
    return m


def _link(name: str, bm, key: str):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    me.materials.append(material(key))
    return o


def _place(o, loc, rot, scale=(1, 1, 1)):
    o.location = Vector(loc)
    o.rotation_euler = [math.radians(a) for a in rot]
    o.scale = Vector(scale)
    return o


def rbox(name, size, loc, key, bevel=0.004, seg=2, rot=(0, 0, 0), subsurf=0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    if bevel > 0.0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(bevel, min(size) * 0.49), segments=seg, profile=0.5,
                        affect="EDGES", clamp_overlap=True)
    o = _place(_link(name, bm, key), loc, rot)
    if subsurf:
        m = o.modifiers.new("ss", "SUBSURF")
        m.levels = subsurf
        m.render_levels = subsurf
    return o


def cyl(name, r, depth, loc, key, axis="z", seg=20, rot=None, r2=None, bevel=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=r if r2 is None else r2,
                          depth=depth)
    if bevel > 0.0:
        edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0.0) > 0.8]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=2, profile=0.5, affect="EDGES", clamp_overlap=True)
    base = {"z": (0, 0, 0), "x": (0, 90, 0), "y": (90, 0, 0)}[axis]
    return _place(_link(name, bm, key), loc, rot if rot is not None else base)


def sphere(name, radius, loc, key, scale=(1, 1, 1), seg=14, rings=8):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=radius)
    return _place(_link(name, bm, key), loc, (0, 0, 0), scale)


def torus(name, R, r, loc, key, axis="z", seg=28, tseg=8, rot=None):
    """Ring around the local axis (default z = facing the occupants)."""
    bm = bmesh.new()
    rings = []
    for i in range(seg):
        a = math.tau * i / seg
        c = Vector((math.cos(a) * R, math.sin(a) * R, 0.0))
        out = Vector((math.cos(a), math.sin(a), 0.0))
        ring = []
        for k in range(tseg):
            b = math.tau * k / tseg
            ring.append(bm.verts.new(c + out * (math.cos(b) * r) + Vector((0, 0, math.sin(b) * r))))
        rings.append(ring)
    for i in range(seg):
        r0, r1 = rings[i], rings[(i + 1) % seg]
        for k in range(tseg):
            bm.faces.new((r0[k], r1[k], r1[(k + 1) % tseg], r0[(k + 1) % tseg]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    base = {"z": (0, 0, 0), "x": (0, 90, 0), "y": (90, 0, 0)}[axis]
    return _place(_link(name, bm, key), loc, rot if rot is not None else base)


def tube(name, pts, r, key, seg=8, closed=False):
    """Tube through `pts` (no twist; parallel transport) with round-ish caps."""
    pts = [Vector(p) for p in pts]
    bm = bmesh.new()
    n = len(pts)
    tans = []
    for i in range(n):
        a = pts[i - 1] if (closed or i > 0) else pts[i]
        b = pts[(i + 1) % n] if (closed or i < n - 1) else pts[i]
        t = b - a
        tans.append(t.normalized() if t.length > 1e-7 else Vector((0, 0, 1)))
    up = Vector((0, 1, 0)) if abs(tans[0].y) < 0.9 else Vector((1, 0, 0))
    nrm = (up - tans[0] * up.dot(tans[0])).normalized()
    rings = []
    for i in range(n):
        if i > 0:
            ax = tans[i - 1].cross(tans[i])
            if ax.length > 1e-7:
                nrm.rotate(Matrix.Rotation(tans[i - 1].angle(tans[i]), 3, ax.normalized()))
            nrm = (nrm - tans[i] * nrm.dot(tans[i])).normalized()
        bi = tans[i].cross(nrm)
        rings.append([bm.verts.new(pts[i] + (nrm * math.cos(math.tau * k / seg) + bi * math.sin(math.tau * k / seg)) * r)
                      for k in range(seg)])
    for i in range(n if closed else n - 1):
        r0, r1 = rings[i], rings[(i + 1) % n]
        for k in range(seg):
            bm.faces.new((r0[k], r0[(k + 1) % seg], r1[(k + 1) % seg], r1[k]))
    if not closed:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _link(name, bm, key)


def decal(name, corners, cell, key="atlas"):
    """Flat quad (bl, br, tr, tl seen from the front) showing an atlas cell."""
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(c)) for c in corners]
    f = bm.faces.new(vs)
    uv = bm.loops.layers.uv.new("UVMap")
    for loop, (u, v) in zip(f.loops, [(0, 1), (1, 1), (1, 0), (0, 0)]):
        loop[uv].uv = cell_uv(cell, u, v)
    o = _link(name, bm, key)
    o["atlas"] = True
    return o


def rect_decal(name, center, w, h, cell, normal="z", key="atlas"):
    c = Vector(center)
    hw, hh = w * 0.5, h * 0.5
    if normal == "z":
        pts = [c + Vector((-hw, -hh, 0)), c + Vector((hw, -hh, 0)), c + Vector((hw, hh, 0)), c + Vector((-hw, hh, 0))]
    elif normal == "y":            # lying flat, top of the cell towards -z (away from the viewer at +z)
        pts = [c + Vector((-hw, 0, hh)), c + Vector((hw, 0, hh)), c + Vector((hw, 0, -hh)), c + Vector((-hw, 0, -hh))]
    elif normal == "-x":           # on a wall facing -x (right door), cell top up, left = +z (rear)
        pts = [c + Vector((0, -hh, hw)), c + Vector((0, -hh, -hw)), c + Vector((0, hh, -hw)), c + Vector((0, hh, hw))]
    else:
        raise ValueError(normal)
    return decal(name, pts, cell, key)


def disc_decal(name, center, r, cell, seg=16, key="atlas"):
    """Round decal facing +z (knob tops, speaker grille) mapped to the circle inscribed in the cell."""
    c = Vector(center)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    mid = bm.verts.new(c)
    ring = [bm.verts.new(c + Vector((math.cos(math.tau * i / seg) * r, math.sin(math.tau * i / seg) * r, 0)))
            for i in range(seg)]
    for i in range(seg):
        f = bm.faces.new((mid, ring[i], ring[(i + 1) % seg]))
        for loop in f.loops:
            p = loop.vert.co - c
            loop[uv].uv = cell_uv(cell, 0.5 + p.x / (2 * r), 0.5 - p.y / (2 * r))
    o = _link(name, bm, key)
    o["atlas"] = True
    return o


def solid(o, cell):
    """Whole object painted with a flat colour cell of the atlas (fewer materials = fewer draw calls)."""
    o.data.materials.clear()
    o.data.materials.append(material("atlas"))
    me = o.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    u, v = cell_uv(cell, 0.5, 0.5)
    for d in me.uv_layers[0].data:
        d.uv = (u, v)
    o["atlas"] = True
    return o


def cut(o, cutter, solver="EXACT"):
    m = o.modifiers.new("cut", "BOOLEAN")
    m.operation = "DIFFERENCE"
    m.object = cutter
    try:
        m.solver = solver
    except TypeError:
        pass
    apply_mods(o)
    bpy.data.objects.remove(cutter, do_unlink=True)
    me = o.data                                      # the cut walls come with the cutter's material: back to ours
    names = [m.name if m else "" for m in me.materials]
    if "ctx" in names:
        keep = next(i for i, n in enumerate(names) if n != "ctx")
        for p in me.polygons:
            if names[p.material_index] == "ctx":
                p.material_index = keep
        me.materials.pop(index=names.index("ctx"))
    return o


def apply_mods(o):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    old = o.data
    o.modifiers.clear()
    o.data = me
    bpy.data.meshes.remove(old)


def _apply_xf(o):
    me = o.data
    me.transform(o.matrix_basis)
    o.matrix_basis = Matrix.Identity(4)


def _box_uv(o):
    """UV in metres by the dominant axis of each face (Godot axes); atlas parts keep theirs."""
    if o.get("atlas"):
        return
    me = o.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uvl = me.uv_layers[0].data
    for p in me.polygons:
        n = p.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if ax == 0:
                uvl[li].uv = (co.z, co.y)
            elif ax == 1:
                uvl[li].uv = (co.x, co.z)
            else:
                uvl[li].uv = (co.x, co.y)


def finish(name, parts, xf=None):
    """Applies modifiers/transforms, writes UVs, joins the parts into one object named M_<name>."""
    for o in parts:
        apply_mods(o)
        if xf is not None:
            o.matrix_basis = xf @ o.matrix_basis
        _apply_xf(o)
        _box_uv(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    if len(parts) > 1:
        bpy.ops.object.join()
    m = bpy.context.view_layer.objects.active
    m.name = "M_" + name
    m.data.name = "M_" + name
    bm = bmesh.new()
    bm.from_mesh(m.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(m.data)
    bm.free()
    for p in m.data.polygons:
        p.use_smooth = True
    try:
        m.data.set_sharp_from_angle(angle=math.radians(40.0))
    except AttributeError:
        pass
    return m


def to_blender_matrix() -> Matrix:
    """Godot (x, y, z) -> Blender (x, -z, y); the glTF export (+Y up) turns it back."""
    return Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def write_json(path: str, data: dict) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2, sort_keys=True)
