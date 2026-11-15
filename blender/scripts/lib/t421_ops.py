"""T-421: operações de malha das peças da Meshy (copiadas da T-419: build_t419_parts.py roda tudo ao ser importado).

Corte por plano, limpeza (sem triângulo < 2e-8 m2, MeshAudit do jogo), mapa linear por partes, imagem reduzida, classe
de material por triângulo pela cor da imagem (amostras na UV, luz só com fração mínima de amostras acesas), separação por
material/grupo, redução (colapso), caixas densas em x (o juiz de encosto do jogo mede pelos vértices) e exportação GLB.
"""
from __future__ import annotations

import colorsys
import json
import os

import bmesh
import bpy
import numpy as np

from lib import t416_meshy as T

# classes de material (índice = posição na lista de materiais do convert)
TEX, CHROME, GOLD, LAMP, NEON = 0, 1, 2, 3, 4

BARY = [(1 / 3, 1 / 3, 1 / 3)] + [(a, b, 1 - a - b) for a in (0.08, 0.3, 0.55, 0.8) for b in (0.08, 0.3, 0.55, 0.8)
                                  if a + b <= 0.92]


def bisect(ob, co, no, keep_pos: bool) -> None:
    """Corta no plano (co, no); `keep_pos` = fica o lado +no (apaga o outro). Sem tampa."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, clear_outer=not keep_pos, clear_inner=keep_pos,
                           dist=1e-6)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def split_plane(ob, co, no) -> None:
    """Corta no plano sem apagar nada (as faixas/módulos viram objetos depois)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, dist=1e-6)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def clean(ob, dist: float = 1e-6) -> None:
    """Sem triângulo degenerado. `dist` maior no LOD1 (colapso deixa lascas finas que o importador do Godot solta)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.dissolve_degenerate(bm, dist=dist, edges=bm.edges[:])
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bad = [f for f in bm.faces if f.calc_area() < 2e-8]          # (MeshAudit.AREA_EPS = 1e-8 m2 no jogo)
    if bad:
        bmesh.ops.delete(bm, geom=bad, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def weld(ob) -> None:
    """Solda (a Meshy separa os vértices pela UV: o loop guarda a UV)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    co = T.coords(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=float((co.max(0) - co.min(0)).max()) * 2e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()


def pwl(z: float, xs: list, ys: list) -> float:
    """Mapa linear por partes (xs crescente), extrapolado nas pontas."""
    if z <= xs[0]:
        return ys[0] + (z - xs[0]) * (ys[1] - ys[0]) / (xs[1] - xs[0])
    for i in range(len(xs) - 1):
        if z <= xs[i + 1]:
            return ys[i] + (z - xs[i]) * (ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i])
    return ys[-1] + (z - xs[-1]) * (ys[-1] - ys[-2]) / (xs[-1] - xs[-2])


def map_co(me, fn) -> None:
    """fn(co n x 3) -> n x 3 (vetorizado)."""
    co = T.coords(me)
    me.vertices.foreach_set("co", np.asarray(fn(co), dtype=np.float64).ravel())
    me.update()


def downsized(img, px: int, path: str):
    im = img.copy()
    im.scale(px, px)
    arr = np.array(im.pixels[:], dtype=np.float32)
    bpy.data.images.remove(im)
    new = bpy.data.images.new("__small", px, px, alpha=False)
    new.pixels.foreach_set(arr)
    new.filepath_raw = path
    new.file_format = "JPEG"
    new.save()
    bpy.data.images.remove(new)
    out = bpy.data.images.load(path)
    out.name = os.path.splitext(os.path.basename(path))[0]
    return out


def image_px(img) -> np.ndarray:
    w, h = img.size
    return np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)


def _sample_cls(hsv: np.ndarray, p: dict) -> np.ndarray:
    """Classe de cada amostra (HSV, n x 3). `neon`: "cyan" ou "red"; `lamp`: "red" (lanterna) ou ""."""
    h, s, v = hsv[:, 0], hsv[:, 1], hsv[:, 2]
    c = np.full(len(hsv), TEX, dtype=np.int32)
    want = p["classes"]
    red = ((h <= 0.045) | (h >= 0.94)) & (s >= 0.50) & (v >= 0.42)
    if CHROME in want:
        c[(s <= 0.14) & (v >= p.get("chrome_v", 0.55))] = CHROME
    if GOLD in want:
        c[(h >= 0.05) & (h <= 0.17) & (s >= 0.22) & (v >= 0.38)] = GOLD
    if NEON in want:
        if p.get("neon") == "red":
            c[red] = NEON
        else:
            c[(h >= 0.44) & (h <= 0.72) & (s >= 0.35) & (v >= p.get("neon_v", 0.40))] = NEON
    if LAMP in want and p.get("lamp") == "red":
        c[red] = LAMP
    return c


def classify(me, alb: np.ndarray, p: dict) -> np.ndarray:
    """Classe por triângulo pelas amostras da imagem (UV): a de mais votos; luz e neon só com `lit_frac` das amostras
    (triângulo grande da Meshy com a luz PINTADA num canto não acende inteiro: armadilha 3 da T-419)."""
    hh, ww = alb.shape[:2]
    uv = me.uv_layers.active.data
    n = len(me.polygons)
    rgb = np.zeros((n, len(BARY), 3), dtype=np.float32)
    for poly in me.polygons:
        ls = list(poly.loop_indices)[:3]
        a, b, c = (np.array(uv[i].uv[:]) for i in ls)
        for k, (u, v, t) in enumerate(BARY):
            q = a * u + b * v + c * t
            x = min(ww - 1, max(0, int(q[0] * ww)))
            y = min(hh - 1, max(0, int(q[1] * hh)))
            rgb[poly.index, k] = alb[y, x, :3]
    flat = rgb.reshape(-1, 3)
    hsv = np.array([colorsys.rgb_to_hsv(*map(float, x)) for x in flat], dtype=np.float32)
    sc = _sample_cls(hsv, p).reshape(n, len(BARY))
    cls = np.zeros(n, dtype=np.int32)
    frac = p.get("lit_frac", 0.6) * len(BARY)
    for i in range(n):
        cnt = np.bincount(sc[i], minlength=5)
        lit = [k for k in (LAMP, NEON) if cnt[k] >= frac]
        if lit:
            cls[i] = max(lit, key=lambda k: cnt[k])
            continue
        cnt[LAMP] = 0
        cnt[NEON] = 0
        cls[i] = int(np.argmax(cnt))
    return T.smooth_cls(me, cls, 2, keep=(LAMP, NEON))


def _drop_faces(ob, mask: np.ndarray) -> None:
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.faces.ensure_lookup_table()
    kill = [bm.faces[i] for i in np.nonzero(mask)[0]]
    if kill:
        bmesh.ops.delete(bm, geom=kill, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def separate_faces(ob, mask: np.ndarray, name: str):
    """Tira os triângulos marcados para um objeto novo (devolve o novo ou None)."""
    if not mask.any():
        return None
    new = ob.copy()
    new.data = ob.data.copy()
    new.name = name
    bpy.context.scene.collection.objects.link(new)
    _drop_faces(new, ~mask)
    _drop_faces(ob, mask)
    return new


def split_mat(ob, prefix: str) -> list:
    """Um objeto por material usado (só aquele material no objeto)."""
    idx = np.zeros(len(ob.data.polygons), dtype=np.int32)
    ob.data.polygons.foreach_get("material_index", idx)
    mats = list(ob.data.materials)
    out = []
    for k in sorted(set(int(i) for i in idx)):
        c = ob.copy()
        c.data = ob.data.copy()
        bpy.context.scene.collection.objects.link(c)
        _drop_faces(c, idx != k)
        c.data.materials.clear()
        c.data.materials.append(mats[k])
        c.data.polygons.foreach_set("material_index", np.zeros(len(c.data.polygons), dtype=np.int32))
        c.data.update()
        c.name = prefix + mats[k].name
        out.append(c)
    bpy.data.objects.remove(ob, do_unlink=True)
    return out


def decimate(ob, ratio: float) -> None:
    if ratio >= 0.999:
        return
    md = ob.modifiers.new("dec", "DECIMATE")
    md.decimate_type = "COLLAPSE"
    md.use_collapse_triangulate = True
    md.ratio = ratio
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.modifier_apply(modifier=md.name)


def by_material(groups: dict, pid: str) -> list:
    """Objetos finais <pid>_<GRUPO>_<material> (o jogo lê TOP_/MID_/BOT_/CEN_/TAIL_ no nome)."""
    out = []
    for g, ob in sorted(groups.items()):
        clean(ob, 6e-4 if pid.endswith("_lod1") else 1e-6)
        if len(ob.data.polygons) == 0:
            continue
        for o in split_mat(ob, "tmp_"):
            mat = o.data.materials[0].name
            o.name = f"{pid}_{g}_{mat}" if g else f"{pid}_{mat}"
            o.data.name = o.name
            T.shade(o.data, 40.0)
            out.append(o)
    return out


def dense_x(o, step: float = 0.05) -> None:
    """Corta ao longo de x a cada `step` m (o juiz de encosto do jogo mede pelos VÉRTICES: armadilha 1 da T-419)."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    xs = [v.co.x for v in bm.verts]
    x0, x1 = min(xs), max(xs)
    n = max(1, int((x1 - x0) / step))
    for k in range(1, n):
        x = x0 + (x1 - x0) * k / n
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(x, 0, 0), plane_no=(1, 0, 0), dist=1e-6)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(o.data)
    bm.free()
    o.data.update()


def join_same(objs: list, strip: str = "_plate") -> list:
    """Junta os objetos com o mesmo nome (tirando `strip`): um objeto por grupo e material."""
    groups = {}
    for ob in objs:
        groups.setdefault(ob.name.replace(strip, ""), []).append(ob)
    merged = []
    for key, lst in sorted(groups.items()):
        if len(lst) > 1:
            bpy.ops.object.select_all(action="DESELECT")
            for x in lst:
                x.select_set(True)
            bpy.context.view_layer.objects.active = lst[0]
            bpy.ops.object.join()
        j = bpy.context.view_layer.objects.active if len(lst) > 1 else lst[0]
        j.name = key
        j.data.name = key
        merged.append(j)
    return merged


def export(path: str, objs: list) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="AUTO", export_tangents=False, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT")


def write_catalog(root: str, out: str, e: dict) -> None:
    path = os.path.join(root, out, "catalog.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    acc = data["accessories"]
    for i, x in enumerate(acc):
        if x["id"] == e["id"]:
            acc[i] = e
            break
    else:
        acc.append(e)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
