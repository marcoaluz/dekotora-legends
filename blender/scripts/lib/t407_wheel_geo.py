"""T-407: geometria das rodas da Meshy (usada por build_t407_wheels.py). Eixo da roda em X do Blender, face para +X.

orient          acha o eixo (PCA), vira a face de ver para +X, centra e escala pelo raio de fora
cut_and_flatten corta o tambor de trás, achata no eixo e sobe o miolo por cima do cubo da roda de fábrica
low_copy        malha leve = aba de fora redonda (torno do perfil medido) + miolo da Meshy reduzido; LOD1 = aba + disco
"""
from __future__ import annotations

import math

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

R_OUT = 0.345           # raio de fora (m) das calotas da loja (hub_* 0,34-0,35) para a roda de raio nominal 0,52
NOMINAL_WHEEL_R = 0.52  # catalogo "wheel_r": o jogo escala pelo raio de cada roda (Canter 0,44; frente da JAC)
# Cubo/aro da roda de FÁBRICA no espaço da peça (x para fora a partir da face do pneu, raio na roda nominal), pior caso
# das 7 cabines medido no jogo (game/tools_dev/probe_t407_wheel_face.gd): entre 7 e 25 cm do eixo o cubo sobe até 4 cm
# para fora. Folga de 5 mm: a roda nova sobe (achata por cima) para nunca ficar dentro do cubo.
CLEAR_R = [0.0, 0.055, 0.074, 0.128, 0.132, 0.252, 0.270, 1.0]
CLEAR_X = [0.0, 0.0, 0.030, 0.030, 0.045, 0.045, 0.0, 0.0]


def clear_x(r: np.ndarray) -> np.ndarray:
    return np.interp(r, CLEAR_R, CLEAR_X)


def tri_count(me) -> int:
    me.calc_loop_triangles()
    return len(me.loop_triangles)


def coords(me) -> np.ndarray:
    co = np.empty(len(me.vertices) * 3, dtype=np.float64)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


def import_glb(path: str):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for o in meshes:
        o.data.transform(o.matrix_world)
        o.matrix_world = Matrix.Identity(4)
        o.parent = None
    for o in list(bpy.context.scene.objects):
        if o.type != "MESH":
            bpy.data.objects.remove(o, do_unlink=True)
    if len(meshes) > 1:
        with bpy.context.temp_override(active_object=meshes[0], selected_editable_objects=meshes):
            bpy.ops.object.join()
    return meshes[0]


def orient(me, w: dict) -> dict:
    """Eixo da roda em X do Blender, face para +X, centro no eixo, raio de fora = w['r']. Devolve medidas."""
    co = coords(me)
    mu = co.mean(0)
    _, _, vt = np.linalg.svd(co[::max(1, len(co) // 30000)] - mu, full_matrices=False)
    axle = Vector(vt[2].tolist()).normalized()
    if axle.dot(Vector((1, 0, 0))) < 0:            # sinal determinístico antes de decidir a face
        axle = -axle
    q = axle.rotation_difference(Vector((1.0, 0.0, 0.0)))
    me.transform(q.to_matrix().to_4x4() @ Matrix.Translation(-Vector(mu.tolist())))
    co = coords(me)
    c = (co.min(0) + co.max(0)) * 0.5               # centro da caixa no plano da roda (Y, Z)
    me.transform(Matrix.Translation(Vector((0.0, -c[1], -c[2]))))
    co = coords(me)
    r = np.hypot(co[:, 1], co[:, 2])
    rmax = float(np.percentile(r, 99.9))
    core = co[r < rmax * 0.45, 0]                  # miolo: disco, cubo, porcas (sem o tambor)
    med = float(np.median(core))
    fwd, back = float(core.max() - med), float(med - core.min())
    # o lado que sobressai MAIS do miolo é o cubo de TRÁS (rolamento/eixo): a face de ver é o outro (conferido nas
    # 6 rodas da Meshy na folha); a tabela pode forçar com `flip`
    sign = -1.0 if fwd >= back else 1.0
    if w.get("flip"):
        sign = float(w["flip"])
    if sign < 0:
        me.transform(Matrix.Rotation(math.pi, 4, "Z"))
    k = w["r"] / rmax
    me.transform(Matrix.Scale(k, 4))
    me.update()
    return {"scale": k, "face_auto": "-" if fwd >= back else "+", "face": "+" if sign > 0 else "-",
            "core_fwd": round(fwd * k, 4), "core_back": round(back * k, 4)}


def cut_and_flatten(ob, w: dict) -> dict:
    """Corta o tambor de trás (atrás do disco do miolo) e achata no eixo até `depth`; costas em x = x0."""
    me = ob.data
    co = coords(me)
    r = np.hypot(co[:, 1], co[:, 2])
    disc = co[(r > w["r"] * 0.22) & (r < w["r"] * 0.5), 0]   # anel do disco/raios (sem o cubo de trás e o tambor)
    x_front = float(co[:, 0].max())
    x_cut = float(np.percentile(disc, w.get("disc_pct", 3.0))) - w["keep_back"] * w["r"]
    # no máximo `spoke_m` atrás da frente dos raios (roda funda: o cubo de trás fica no anel do disco e o corte
    # pelo percentil guardaria o tambor inteiro, gastando o orçamento por dentro dele)
    x_cut = max(x_cut, disc_front(me, w) - w.get("spoke_m", 0.06))
    bm = bmesh.new()
    bm.from_mesh(me)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(x_cut, 0, 0), plane_no=(1, 0, 0), clear_inner=True)
    del res
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x < x_cut - 1e-6], context="VERTS")
    bm.to_mesh(me)
    bm.free()
    keep = x_front - x_cut
    sx = min(1.0, w["depth"] / max(keep, 1e-6))
    me.transform(Matrix.Translation(Vector((w["x0"], 0, 0))) @ Matrix.Diagonal((sx, 1, 1, 1)) @
                 Matrix.Translation(Vector((-x_cut, 0, 0))))
    # sobe o miolo por cima do cubo de fábrica: [x0, topo] -> [x0 + folga(r), topo] (mantém a ordem e a espessura relativa)
    co = coords(me)
    top = w["x0"] + w["depth"]
    c = clear_x(np.hypot(co[:, 1], co[:, 2]))
    co[:, 0] = w["x0"] + c + (co[:, 0] - w["x0"]) * (top - w["x0"] - c) / max(top - w["x0"], 1e-6)
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    return {"kept_m": round(keep, 4), "flatten": round(sx, 3)}


def _collapse(ob, target: int) -> None:
    for _ in range(4):
        n = tri_count(ob.data)
        if n <= target:
            break
        md = ob.modifiers.new("dec", "DECIMATE")
        md.decimate_type = "COLLAPSE"
        md.use_collapse_triangulate = True
        md.use_symmetry = False
        md.ratio = max(1e-4, target / n * 0.97)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier=md.name)


def shade(me, angle_deg: float) -> None:
    for p in me.polygons:
        p.use_smooth = True
    if hasattr(me, "set_sharp_from_angle"):
        me.set_sharp_from_angle(angle=math.radians(angle_deg))


def smart_uv(ob) -> None:
    me = ob.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    me.uv_layers.new(name="UVMap")
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=0.004, area_weight=0.0,
                             correct_aspect=True, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def _drop_small_parts(bm, min_size: float) -> int:
    """Apaga pedaços soltos menores que `min_size` (rebites, porcas soltas): o colapso não consegue reduzi-los e,
    para cumprir o orçamento, destrói as superfícies grandes. Eles continuam na textura gravada (cor e normal)."""
    bm.verts.ensure_lookup_table()
    seen = set()
    drop = []
    for v0 in bm.verts:
        if v0.index in seen:
            continue
        comp = [v0]
        seen.add(v0.index)
        k = 0
        while k < len(comp):
            for e in comp[k].link_edges:
                o = e.other_vert(comp[k])
                if o.index not in seen:
                    seen.add(o.index)
                    comp.append(o)
            k += 1
        pts = np.array([v.co[:] for v in comp])
        if float(np.linalg.norm(pts.max(0) - pts.min(0))) < min_size:
            drop += comp
    if drop:
        bmesh.ops.delete(bm, geom=drop, context="VERTS")
    return len(drop)


def _simplify(pts: list, tol: float) -> list:
    """Douglas-Peucker num perfil 2D [(r, x), ...]."""
    if len(pts) < 3:
        return pts
    a, b = np.array(pts[0]), np.array(pts[-1])
    ab = b - a
    n = np.linalg.norm(ab)
    best, idx = -1.0, 0
    for i in range(1, len(pts) - 1):
        p = np.array(pts[i])
        d = abs(ab[0] * (p - a)[1] - ab[1] * (p - a)[0]) / n if n > 1e-9 else float(np.linalg.norm(p - a))
        if d > best:
            best, idx = d, i
    if best <= tol:
        return [pts[0], pts[-1]]
    return _simplify(pts[:idx + 1], tol)[:-1] + _simplify(pts[idx:], tol)


def lip_profile(hi_me, w: dict, max_pts: int) -> list:
    """Perfil (r, x) da aba de fora: em cada faixa de raio, a frente da superfície em cada um de 72 setores e a mediana
    dos setores (ignora rebites e pontas de raio, que ocupam poucos setores). Termina na parede de fora até as costas."""
    co = coords(hi_me)
    r = np.hypot(co[:, 1], co[:, 2])
    th = np.arctan2(co[:, 2], co[:, 1])
    R = w["r"]
    r0 = w["lip"] * R
    edges = np.linspace(r0, R, 19)
    sec = np.floor((th + math.pi) / (2 * math.pi) * 72).astype(int) % 72
    prof = []
    for i in range(len(edges) - 1):
        m = (r >= edges[i]) & (r < edges[i + 1] if i < len(edges) - 2 else r <= R * 1.01)
        if not m.any():
            continue
        front = np.full(72, np.nan)
        np.fmax.at(front, sec[m], co[m, 0])
        ok = ~np.isnan(front)
        if ok.sum() < 36:
            continue
        prof.append(((edges[i] + edges[i + 1]) * 0.5, float(np.median(front[ok]))))
    prof[0] = (r0, prof[0][1])
    prof[-1] = (R, prof[-1][1])
    prof = _simplify(prof, w.get("lip_tol", 0.0015))
    while len(prof) > max_pts - 2:
        prof = _simplify(prof, w.get("lip_tol", 0.0015) * 1.6)
        w = dict(w, lip_tol=w.get("lip_tol", 0.0015) * 1.6)
    skirt = [(r0 - 0.012, max(prof[0][1] - 0.012, w["x0"]))]      # desce por baixo da borda do miolo (sem fresta)
    return skirt + prof + [(R, w["x0"])]                           # parede de fora até as costas


def lathe(name: str, prof: list, segs: int, disc_x=None):
    """Superfície de revolução do perfil em torno do eixo X (face para +X e para fora). `disc_x` (LOD1) fecha o miolo
    com um disco plano nessa altura (os raios/furos ficam só na textura gravada)."""
    bm = bmesh.new()
    rings = []
    for (rr, xx) in prof:
        ring = []
        for k in range(segs):
            a = 2 * math.pi * k / segs
            ring.append(bm.verts.new((xx, rr * math.cos(a), rr * math.sin(a))))
        rings.append(ring)
    band = bm.faces.layers.int.new("t407_band")
    for i in range(len(rings) - 1):
        for k in range(segs):
            k2 = (k + 1) % segs
            f = bm.faces.new((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]))
            f[band] = i + 1
    if disc_x is not None:
        mid = []
        for k in range(segs):
            a = 2 * math.pi * k / segs
            mid.append(bm.verts.new((disc_x, prof[0][0] * 0.5 * math.cos(a), prof[0][0] * 0.5 * math.sin(a))))
        c = bm.verts.new((disc_x, 0.0, 0.0))
        for k in range(segs):
            k2 = (k + 1) % segs
            bm.faces.new((mid[k], mid[k2], rings[0][k2], rings[0][k]))
            bm.faces.new((c, mid[k2], mid[k]))
    bm.normal_update()
    for f in bm.faces:                              # cada face para a frente (+X) ou para fora (parede de fora)
        cm = f.calc_center_median()
        ref = Vector((1.0, 0.0, 0.0)) if math.hypot(cm.y, cm.z) < prof[-2][0] - 1e-4 else             Vector((0.0, cm.y, cm.z)).normalized()
        if f.normal.dot(ref) < 0:
            f.normal_flip()
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def disc_front(hi_me, w: dict) -> float:
    """Altura (x) da frente dos raios no meio do raio: mediana dos setores com superfície (os furos não contam)."""
    co = coords(hi_me)
    r = np.hypot(co[:, 1], co[:, 2])
    m = (r > w["r"] * 0.3) & (r < w["r"] * 0.7)
    sec = np.floor((np.arctan2(co[m, 2], co[m, 1]) + math.pi) / (2 * math.pi) * 72).astype(int) % 72
    front = np.full(72, np.nan)
    np.fmax.at(front, sec, co[m, 0])
    return float(np.nanpercentile(front, w.get("disc_q", 50.0)))   # raios finos (neon): percentil alto


def low_copy(hi, name: str, target: int, sharp: float, w: dict, lod: bool = False):
    """Malha leve = aba de fora redonda (torno do perfil medido) + miolo da Meshy reduzido (sem pedaços pequenos).
    LOD1 = aba + disco plano na altura dos raios (o desenho do miolo vem só da textura: longe, ninguém vê volume)."""
    if lod:
        prof = lip_profile(hi.data, w, 5)
        dx = max(disc_front(hi.data, w), w["x0"] + max(CLEAR_X) + 0.005)   # disco por cima do cubo de fábrica
        prof[0] = (prof[0][0], dx)
        low = lathe(name, prof, w.get("lod_segs", 28), disc_x=dx)
        me = low.data
        shade(me, sharp)
        smart_uv(low)
        return low
    segs, pts, small = w.get("segs", 48), 7, w.get("small", 0.010)
    prof = lip_profile(hi.data, w, pts)
    ring = lathe(name + "_lip", prof, segs)
    ring_tris = tri_count(ring.data)
    low = hi.copy()
    low.data = hi.data.copy()
    low.name = name
    bpy.context.scene.collection.objects.link(low)
    me = low.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    if me.has_custom_normals:
        bpy.context.view_layer.objects.active = low
        try:
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
        except RuntimeError:
            pass
    bm = bmesh.new()
    bm.from_mesh(me)
    rcut = w["lip"] * w["r"]
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if math.hypot(f.calc_center_median().y,
                                                                 f.calc_center_median().z) > rcut], context="FACES")
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=R_OUT * 2e-4)
    _drop_small_parts(bm, small)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges)
    bm.to_mesh(me)
    bm.free()
    _collapse(low, max(200, target - ring_tris))
    co = coords(me)                                # o colapso põe vértice novo fora da malha original (até 2 cm):
    r = np.hypot(co[:, 1], co[:, 2])               # prende de volta entre as costas e a frente, dentro do raio
    co[:, 0] = np.clip(co[:, 0], w["x0"] + clear_x(r), w["x0"] + w["depth"])
    k = np.minimum(1.0, w["r"] / np.maximum(r, 1e-9))
    co[:, 1] *= k
    co[:, 2] *= k
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    with bpy.context.temp_override(active_object=low, selected_editable_objects=[low, ring]):
        bpy.ops.object.join()
    bm = bmesh.new()                              # tira triângulo degenerado que o colapso deixa
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    # o importador do Godot joga fora triângulo de área ~0 (o .json e o catálogo têm de contar igual ao jogo)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.calc_area() < 2e-8], context="FACES")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.to_mesh(me)
    bm.free()
    shade(me, sharp)
    smart_uv(low)
    return low
