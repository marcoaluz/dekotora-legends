"""T-323: construtor das peças do menu, escrito em coordenadas do GODOT (x direita, y cima, frente da peça = -z).

Tudo vira faces num `MB` por material (uma malha por material no .glb = uma chamada de desenho). Cada face leva UV e
cor por vértice (`Col`): materiais lisos usam só a cor; os de textura usam a cor como tinta (branco = sem mudança).
Modos de UV:  "flat" (só cor), "siding" (u = metros na horizontal / 1,8; v = altura acima do piso / 2,6),
"wood" (metros, repete a cada 1 m), "cell" (a face inteira cobre a célula do atlas), "src" (UV do modelo original
remapeado para a célula do atlas).
Conversão para o Blender: (x, y, z) Godot -> (x, -z, y); a exportação glTF desfaz.
"""
from __future__ import annotations

import math
import re

import bmesh
import bpy
from mathutils import Matrix, Vector

SIDING_W, SIDING_H = 1.8, 2.6


def g2b(p):
    return (p[0], -p[2], p[1])


def b2g(p):
    return (p[0], p[2], -p[1])


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def _normal(pts):
    n = (0.0, 0.0, 0.0)
    for i in range(len(pts)):
        a, b = pts[i], pts[(i + 1) % len(pts)]
        n = (n[0] + (a[1] - b[1]) * (a[2] + b[2]), n[1] + (a[2] - b[2]) * (a[0] + b[0]), n[2] + (a[0] - b[0]) * (a[1] + b[1]))
    ln = math.sqrt(_dot(n, n)) or 1.0
    return (n[0] / ln, n[1] / ln, n[2] / ln)


def rot_y(p, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return (p[0] * c + p[2] * s, p[1], -p[0] * s + p[2] * c)


class MB:
    def __init__(self):
        self.v, self.f = [], []

    def face(self, pts, uvs, col):
        base = len(self.v)
        self.v += [g2b(p) for p in pts]
        self.f.append((list(range(base, base + len(pts))), list(uvs), col))


class Scene:
    def __init__(self, cells: dict):
        self.mb: dict = {}
        self.cells = cells               # {"props": {...}, "decals": {...}}
        self.y_floor = 0.0

    # ------------------------------------------------------------------ faces
    def poly(self, mat, pts, mode="flat", col=(1, 1, 1, 1), cell=None, uvs=None, out=None):
        """Face plana. `out` = ponto de dentro da peça (a face é virada para longe dele) ou um vetor normal desejado."""
        pts = [tuple(p) for p in pts]
        n = _normal(pts)
        if out is not None:
            if len(out) == 4:          # ("n", nx, ny, nz)
                want = out[1:]
                if _dot(n, want) < 0:
                    pts, n = pts[::-1], (-n[0], -n[1], -n[2])
                    if uvs is not None:
                        uvs = uvs[::-1]
            else:
                c = tuple(sum(p[i] for p in pts) / len(pts) for i in range(3))
                if _dot(n, _sub(c, out)) < 0:
                    pts, n = pts[::-1], (-n[0], -n[1], -n[2])
                    if uvs is not None:
                        uvs = uvs[::-1]
        if uvs is None:
            uvs = self._uv(pts, n, mode, cell)
        if len(col) == 3:
            col = (col[0], col[1], col[2], 1.0)
        self.mb.setdefault(mat, MB()).face(pts, uvs, col)

    def _uv(self, pts, n, mode, cell):
        ax = max(range(3), key=lambda i: abs(n[i]))
        if ax == 1:
            a, b = 0, 2
        elif ax == 0:
            a, b = 2, 1
        else:
            a, b = 0, 1
        if mode == "flat":
            return [(0.0, 0.0)] * len(pts)
        if mode == "siding":
            if ax == 1:
                return [(0.5, 0.5)] * len(pts)
            return [(p[a] / SIDING_W, max(0.0, min(0.995, (p[1] - self.y_floor) / SIDING_H))) for p in pts]
        if mode == "wood":
            return [(p[a], p[b]) for p in pts]
        if mode == "cell":
            u0, v0, u1, v1 = cell
            sa = 1.0
            if ax == 2:                                  # quem olha a face vê u crescer para a direita dele
                sa = 1.0 if n[2] > 0 else -1.0
            elif ax == 0:
                sa = -1.0 if n[0] > 0 else 1.0
            xs = [p[a] * sa for p in pts]
            ys = [p[b] for p in pts]
            if ax == 1:
                ys = [p[2] for p in pts]
            lo_a, hi_a, lo_b, hi_b = min(xs), max(xs), min(ys), max(ys)
            return [(u0 + (u1 - u0) * (x - lo_a) / max(hi_a - lo_a, 1e-6), v0 + (v1 - v0) * (y - lo_b) / max(hi_b - lo_b, 1e-6))
                    for x, y in zip(xs, ys)]
        raise ValueError(mode)

    # ------------------------------------------------------------------ primitivas
    def box(self, mat, size, center, col=(1, 1, 1), mode="flat", cell=None, ry=0.0, faces="xXyYzZ", front_cell=None,
            front_mat=None):
        """Caixa (centro, tamanho). `faces` escolhe as faces (x = -x, X = +x...). `front_cell` + `front_mat` = a face -z
        com um decalque (o resto com `mat`)."""
        sx, sy, sz = (s * 0.5 for s in size)
        cx, cy, cz = center
        corners = {}
        for i in (-1, 1):
            for j in (-1, 1):
                for k in (-1, 1):
                    q = rot_y((i * sx, j * sy, k * sz), ry)
                    corners[(i, j, k)] = (cx + q[0], cy + q[1], cz + q[2])
        quads = {"x": [(-1, -1, -1), (-1, -1, 1), (-1, 1, 1), (-1, 1, -1)], "X": [(1, -1, 1), (1, -1, -1), (1, 1, -1), (1, 1, 1)],
                 "y": [(-1, -1, -1), (1, -1, -1), (1, -1, 1), (-1, -1, 1)], "Y": [(-1, 1, 1), (1, 1, 1), (1, 1, -1), (-1, 1, -1)],
                 "z": [(1, -1, -1), (-1, -1, -1), (-1, 1, -1), (1, 1, -1)], "Z": [(-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)]}
        for key in faces:
            pts = [corners[c] for c in quads[key]]
            if key == "z" and front_cell is not None:
                self.poly(front_mat or "t323_decal", pts, "cell", col=(1, 1, 1), cell=front_cell, out=center)
            else:
                self.poly(mat, pts, mode, col, cell, out=center)

    def cyl(self, mat, r, h, base, col=(1, 1, 1), axis="y", seg=12, mode="flat", cell=None, caps=True, r2=None, wrap=False):
        """Cilindro/cone a partir da BASE (`base` = centro da base). axis: y (em pé), x ou z (deitado)."""
        r2 = r if r2 is None else r2

        def P(rad, ang, t):
            a, b = rad * math.cos(ang), rad * math.sin(ang)
            if axis == "y":
                return (base[0] + a, base[1] + t, base[2] + b)
            if axis == "x":
                return (base[0] + t, base[1] + a, base[2] + b)
            return (base[0] + a, base[1] + b, base[2] + t)
        ctr = P(0, 0, h * 0.5)
        for i in range(seg):
            a0, a1 = math.tau * i / seg, math.tau * (i + 1) / seg
            pts = [P(r, a0, 0), P(r, a1, 0), P(r2, a1, h), P(r2, a0, h)]
            uvs = None
            if wrap and cell is not None:
                u0, v0, u1, v1 = cell
                uvs = [(u0 + (u1 - u0) * i / seg, v0), (u0 + (u1 - u0) * (i + 1) / seg, v0), (u0 + (u1 - u0) * (i + 1) / seg, v1),
                       (u0 + (u1 - u0) * i / seg, v1)]
            self.poly(mat, pts, mode if uvs is None else "flat", col, cell, uvs=uvs, out=ctr)
        if caps:
            for t, rad in ((0, r), (h, r2)):
                if rad <= 0:
                    continue
                pts = [P(rad, math.tau * i / seg, t) for i in range(seg)]
                self.poly(mat, pts, "flat" if wrap else mode, col, cell, uvs=[(cell[0], cell[1])] * seg if wrap else None, out=ctr)

    def tube(self, mat, a, b, r, col=(1, 1, 1), seg=8):
        """Tubo reto de a até b."""
        va, vb = Vector(a), Vector(b)
        d = vb - va
        q = d.to_track_quat("Y", "Z")
        m = q.to_matrix()
        pts0, pts1 = [], []
        for i in range(seg):
            ang = math.tau * i / seg
            off = m @ Vector((r * math.cos(ang), 0, r * math.sin(ang)))
            pts0.append(tuple(va + off))
            pts1.append(tuple(vb + off))
        ctr = tuple((va + vb) * 0.5)
        for i in range(seg):
            j = (i + 1) % seg
            self.poly(mat, [pts0[i], pts0[j], pts1[j], pts1[i]], "flat", col, out=ctr)

    def mesh(self, mat, polys, at=(0, 0, 0), ry=0.0, scale=1.0, col=(1, 1, 1), cell=None, mode="src", sy=None):
        """Cópia de um modelo lido por `read_fbx` (lista de (pontos, uvs, material)) no lugar dado."""
        sy = scale if sy is None else sy
        for pts, uvs, _m in polys:
            q = [rot_y((p[0] * scale, p[1] * sy, p[2] * scale), ry) for p in pts]
            q = [(at[0] + p[0], at[1] + p[1], at[2] + p[2]) for p in q]
            if mode == "src" and cell is not None:
                u0, v0, u1, v1 = cell
                uv = [(u0 + (u1 - u0) * min(max(u, 0.0), 1.0), v0 + (v1 - v0) * min(max(v, 0.0), 1.0)) for u, v in uvs]
                self.poly(mat, q, uvs=uv, col=col)
            else:
                self.poly(mat, q, mode, col, cell)

    # ------------------------------------------------------------------ saída
    def build(self, prefix: str) -> list:
        objs = []
        for mat_name in sorted(self.mb):
            mb = self.mb[mat_name]
            bm = bmesh.new()
            vs = [bm.verts.new(v) for v in mb.v]
            uvl = bm.loops.layers.uv.new("UVMap")
            col = bm.loops.layers.color.new("Col")
            for idx, uvs, c in mb.f:
                try:
                    f = bm.faces.new([vs[i] for i in idx])
                except ValueError:
                    continue
                for lp, uv in zip(f.loops, uvs):
                    lp[uvl].uv = uv
                    lp[col] = c
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
            me = bpy.data.meshes.new(prefix + "_" + mat_name)
            bm.to_mesh(me)
            bm.free()
            if me.color_attributes:                               # o glTF só exporta a cor ativa/de render
                me.color_attributes.active_color_index = 0
                me.color_attributes.render_color_index = 0
            mat = bpy.data.materials.get(mat_name) or bpy.data.materials.new(mat_name)
            me.materials.append(mat)
            ob = bpy.data.objects.new(prefix + "_" + mat_name, me)
            bpy.context.scene.collection.objects.link(ob)
            objs.append(ob)
        return objs


def _yaw_of(polys) -> float:
    """Ângulo (graus, 0..90) das arestas horizontais mais compridas: peças giradas na cena original voltam ao eixo."""
    hist = {}
    for pts, _u, _m in polys:
        for i in range(len(pts)):
            a, b = pts[i], pts[(i + 1) % len(pts)]
            dx, dz = b[0] - a[0], b[2] - a[2]
            ln = math.hypot(dx, dz)
            if ln < 1e-4 or abs(b[1] - a[1]) > 0.2 * ln:
                continue
            ang = round(math.degrees(math.atan2(dz, dx)) % 90.0)
            hist[ang % 90] = hist.get(ang % 90, 0.0) + ln
    return max(hist, key=hist.get) if hist else 0.0


def read_fbx(path: str, keep: str | None = None, drop: str | None = None, lod: str | None = None, center=True,
             align=False) -> dict:
    """Lê um FBX e devolve {nome: [(pontos Godot, uvs, material), ...]} com a origem no centro da base de CADA peça.
    `lod` = sufixo da malha a manter (ex. "_LD2"). Os objetos importados são apagados no fim."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    out = {}
    for o in new:
        if o.type != "MESH":
            continue
        if keep and not re.search(keep, o.name):
            continue
        if drop and re.search(drop, o.name):
            continue
        if lod and lod not in o.name:
            continue
        me = o.data
        mw = o.matrix_world
        uvl = me.uv_layers.active
        polys = []
        for p in me.polygons:
            pts = [b2g(tuple(mw @ me.vertices[me.loops[li].vertex_index].co)) for li in p.loop_indices]
            uvs = [tuple(uvl.data[li].uv) for li in p.loop_indices] if uvl else [(0, 0)] * len(pts)
            m = me.materials[p.material_index].name if me.materials and me.materials[p.material_index] else ""
            polys.append((pts, uvs, m))
        if align and polys:
            yaw = _yaw_of(polys)
            if yaw > 45:
                yaw -= 90
            if abs(yaw) > 0.5:
                polys = [([rot_y(q, yaw) for q in pts], u, m) for pts, u, m in polys]
        if center and polys:
            allp = [q for pts, _u, _m in polys for q in pts]
            cx = (min(q[0] for q in allp) + max(q[0] for q in allp)) * 0.5
            cz = (min(q[2] for q in allp) + max(q[2] for q in allp)) * 0.5
            y0 = min(q[1] for q in allp)
            polys = [([(q[0] - cx, q[1] - y0, q[2] - cz) for q in pts], u, m) for pts, u, m in polys]
        out[o.name] = polys
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    return out


def size_of(polys):
    allp = [q for pts, _u, _m in polys for q in pts]
    return tuple(max(q[i] for q in allp) - min(q[i] for q in allp) for i in range(3))


def export(path: str, objs) -> None:
    import os
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    kw = dict(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
              export_cameras=False, export_lights=False, export_image_format="NONE", export_animations=False)
    try:
        bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE", **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(export_colors=True, **kw)
    tris = sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons)
    print("T323_GLB %s meshes=%d tris=%d bytes=%d" % (path, len(objs), tris, os.path.getsize(path)))
