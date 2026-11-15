"""T-420: modelos da Meshy (smart topology + textura PBR) dos lotes 2, 3 e 4 viram GLB leves do jogo.

A malha da Meshy já vem no orçamento (smart topology, 2.500 a 6.000 triângulos): NÃO há redução nem bake no LOD0; a UV
e a textura da Meshy ficam. O script só gira (frente do objeto para -Z do Godot), escala pela medida real da tabela
(lib/t420_props_table.py), põe o pivô na base (centro do chão), limpa a malha (solda, tira triângulo degenerado, confere
normais viradas e faces duplicadas = z-fighting) e grava:
  game/assets/props/meshy_t420/<classe>/<id>.glb + <id>.json
  game/assets/props/meshy_t420/<classe>/lod/<id>_lod1.glb (colapso, cor 256 sem normal)
Texturas: cor JPEG e normal PNG (tamanho da tabela); sem metal (no Compatibility o metal sem reflexo fica preto),
rugosidade fixa; emissão da Meshy descartada. Folha: uma tira por modelo (4 ângulos com textura + 1 só forma) em
blender/renders/t420/strips/; `--sheet LOTE` junta as tiras em docs/capturas/novos/meshy_t420/lote<N>_final.png.

Uso (raiz do projeto; no máximo 3 ids por processo, memória do PC):
  blender -b --factory-startup -P blender/scripts/build_t420_props.py -- --only id1,id2,id3
  blender -b --factory-startup -P blender/scripts/build_t420_props.py -- --sheet 2
  blender -b --factory-startup -P blender/scripts/build_t420_props.py -- --list
Determinístico: mesma entrada, mesma saída.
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

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t420_props_table as TB  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "docs", "Referencias", "Meshy t420")
OUT = os.path.join(ROOT, "game", "assets", "props", "meshy_t420")
STRIPS = os.path.join(ROOT, "blender", "renders", "t420", "strips")
SHEETS = os.path.join(ROOT, "docs", "capturas", "novos", "meshy_t420")
TMP = os.path.join(ROOT, "blender", "renders", "t420", "tmp")
CELL = 300


def log(*a):
    print("[t420]", *a, flush=True)


def tri_count(me) -> int:
    me.calc_loop_triangles()
    return len(me.loop_triangles)


def coords(me) -> np.ndarray:
    co = np.empty(len(me.vertices) * 3, dtype=np.float64)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


# ---------------------------------------------------------------- entrada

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


def _upstream_image(sock):
    """Primeira imagem ligada (direta ou por nós intermediários) a uma entrada de shader."""
    seen = set()
    stack = [l.from_node for l in sock.links]
    while stack:
        n = stack.pop()
        if n.name in seen:
            continue
        seen.add(n.name)
        if n.type == "TEX_IMAGE" and n.image is not None:
            return n.image
        for i in n.inputs:
            stack.extend(l.from_node for l in i.links)
    return None


def meshy_maps(ob) -> dict:
    m = ob.data.materials[0]
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    out = {"base": _upstream_image(b.inputs["Base Color"]), "normal": _upstream_image(b.inputs["Normal"]),
           "rough": _upstream_image(b.inputs["Roughness"]), "metal": _upstream_image(b.inputs["Metallic"])}
    return out


def _save(img, size: int, path: str, fmt: str, non_color: bool):
    """Cópia redimensionada gravada em disco (o exportador mantém JPEG como JPEG e PNG como PNG)."""
    c = img.copy()
    c.colorspace_settings.name = "Non-Color" if non_color else "sRGB"
    if c.size[0] != size:
        c.scale(size, size)
    c.filepath_raw = path
    c.file_format = fmt
    sc = bpy.context.scene
    sc.render.image_settings.quality = 88
    c.save()
    bpy.data.images.remove(c)
    im = bpy.data.images.load(path)
    im.colorspace_settings.name = "Non-Color" if non_color else "sRGB"
    return im


def rough_mean(img) -> float:
    if img is None:
        return 0.6
    px = np.array(img.pixels[:], dtype=np.float32).reshape(-1, 4)
    return float(np.clip(px[::7, 1].mean(), 0.25, 0.95))   # glTF: rugosidade no canal G


def chrome_faces(me, metal_img, thr: float = 0.5) -> np.ndarray:
    """Máscara (faces,) dos triângulos de METAL na Meshy (glTF: metal no canal B do mapa metal/rugosidade), pela fração
    de amostras acima de `thr` (70 %, armadilha 3 da T-419). No jogo viram o material `chrome` (matcap da oficina)."""
    w, h = metal_img.size
    px = np.array(metal_img.pixels[:], dtype=np.float32).reshape(h, w, 4)[..., 2]
    uv = me.uv_layers.active.data
    bary = [(1 / 3, 1 / 3, 1 / 3)] + [(a, b, 1 - a - b) for a in (0.1, 0.4, 0.7) for b in (0.1, 0.4) if a + b < 0.95]
    out = np.zeros(len(me.polygons), dtype=bool)
    for p in me.polygons:
        ls = list(p.loop_indices)[:3]
        a, b, c = (Vector(uv[i].uv) for i in ls)
        hits = 0
        for (u, v, t) in bary:
            q = a * u + b * v + c * t
            hits += px[min(h - 1, max(0, int(q.y * h))), min(w - 1, max(0, int(q.x * w)))] > thr
        out[p.index] = hits >= 0.7 * len(bary)
    return out


def chrome_material():
    m = bpy.data.materials.get("chrome")
    if m is None:
        m = bpy.data.materials.new("chrome")
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (0.79, 0.83, 0.89, 1.0)
        b.inputs["Metallic"].default_value = 1.0
        b.inputs["Roughness"].default_value = 0.07
        m.diffuse_color = (0.79, 0.83, 0.89, 1.0)
    return m


def material(name: str, albedo, normal, rough: float):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = albedo
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Metallic"].default_value = 0.0
    b.inputs["Roughness"].default_value = rough
    if normal is not None:
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = normal
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    nt.nodes.active = t
    return m


# ---------------------------------------------------------------- forma

def place(me, p: dict) -> float:
    if p.get("rotx"):                           # objeto deitado pela Meshy: de pé antes de tudo
        me.transform(Matrix.Rotation(math.radians(p["rotx"]), 4, "X"))
    me.transform(Matrix.Rotation(math.radians(p.get("rot", 0)), 4, "Z"))
    co = coords(me)
    lo, hi = co.min(0), co.max(0)
    ax, real = p["measure"]
    size = hi - lo
    cx, cy = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2
    if ax == "box":                             # proporção da Meshy errada (contêiner, barreira): medida por eixo
        sv = (real[0] / size[0], real[2] / size[1], real[1] / size[2])   # (largura, altura, fundo) -> eixos do Blender
        me.transform(Matrix.Diagonal((*sv, 1.0)) @ Matrix.Translation((-cx, -cy, -lo[2])))
        return float(sum(sv) / 3)
    cur = {"w": size[0], "d": size[1], "h": size[2], "max": float(size.max())}[ax]
    s = real / cur
    me.transform(Matrix.Diagonal((s, s, s, 1.0)) @ Matrix.Translation((-cx, -cy, -lo[2])))
    return s


def flip_plate(me, f: dict) -> int:
    """Placa de cabeça para baixo: gira 180° em torno do eixo da frente (Y) no centro da placa. A placa da Meshy é
    ligada ao poste; vale o vértice acima de `z0` (fração da altura) que está na FRENTE do poste (y > y0) ou fora dele
    (|x| > y0): o poste atrás da placa não gira."""
    co = coords(me)
    h = co[:, 2].max()
    z0, y0 = f["z0"] * h, f["y0"] * h
    sel = (co[:, 2] >= z0) & ((co[:, 1] > y0) | (np.abs(co[:, 0]) > y0))
    cz = (co[sel, 2].min() + co[sel, 2].max()) / 2
    co[sel, 0] = -co[sel, 0]
    co[sel, 2] = 2 * cz - co[sel, 2]
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    log("placa virada: %d vértices (centro z %.3f m)" % (int(sel.sum()), cz))
    return int(sel.sum())


# ---------------------------------------------------------------- face da placa repintada (lisa, sem texto)

PLATE_COLORS = {"white": (0.95, 0.95, 0.94), "red": (0.78, 0.06, 0.13), "yellow": (0.96, 0.77, 0.0),
                "black": (0.07, 0.07, 0.07), "blue": (0.11, 0.31, 0.63), "green": (0.11, 0.42, 0.23)}


def _hull(pts: np.ndarray) -> np.ndarray:
    """Casco convexo 2D (cadeia monótona), anti-horário."""
    p = sorted(set(map(tuple, np.round(pts, 5))))
    if len(p) < 3:
        return np.array(p)

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, up = [], []
    for q in p:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], q) <= 0:
            lo.pop()
        lo.append(q)
    for q in reversed(p):
        while len(up) >= 2 and cross(up[-2], up[-1], q) <= 0:
            up.pop()
        up.append(q)
    return np.array(lo[:-1] + up[:-1])


def _edge_dist(q: np.ndarray, hull: np.ndarray) -> np.ndarray:
    """Distância de cada ponto (n, 2) até a borda do casco."""
    d = np.full(len(q), np.inf)
    for i in range(len(hull)):
        a, b = hull[i], hull[(i + 1) % len(hull)]
        ab = b - a
        t = np.clip(((q - a) @ ab) / max(float(ab @ ab), 1e-12), 0.0, 1.0)
        d = np.minimum(d, np.linalg.norm(q - (a + t[:, None] * ab), axis=1))
    return d


def _dominant_y(cand: list):
    area = {}
    for p in cand:
        k = round(p.center.y / 0.01)
        area[k] = area.get(k, 0.0) + p.area
    return max(area, key=area.get) * 0.01 if area else None


def plate_faces(me, z0: float, tol: float = 0.006) -> tuple:
    """(frente, costas): triângulos de |normal.y| > 0,8 acima de z0 no plano dominante (por área) da frente (+Y) e das
    costas (-Y). Triângulo virado nesses planos (a Meshy deixa alguns) é desvirado: frente para +Y, costas para -Y."""
    cand = [p for p in me.polygons if abs(p.normal.y) > 0.8 and p.center.z >= z0]
    yf = _dominant_y([p for p in cand if p.normal.y > 0])
    yb = _dominant_y([p for p in cand if p.normal.y < 0])
    front = [p.index for p in cand if yf is not None and abs(p.center.y - yf) <= tol]
    fs = set(front)
    back = [p.index for p in cand if yb is not None and abs(p.center.y - yb) <= tol and p.index not in fs]
    rev = [i for i in front if me.polygons[i].normal.y < 0] + [i for i in back if me.polygons[i].normal.y > 0]
    if rev:
        bm = bmesh.new()
        bm.from_mesh(me)
        bm.faces.ensure_lookup_table()
        bmesh.ops.reverse_faces(bm, faces=[bm.faces[i] for i in rev], flip_multires=False)
        bm.to_mesh(me)
        bm.free()
        me.update()
    log("placa: %d triângulos na frente, %d nas costas, %d desvirados" % (len(front), len(back), len(rev)))
    return [me.polygons[i] for i in front], [me.polygons[i] for i in back], len(rev)


def _paint(me, faces: list, imgs: list, color_of) -> None:
    """Rasteriza cada triângulo na UV (1-2 texels além da borda, para o filtro) e pinta: cor = color_of(xz) (array
    (n, 2) -> (n, 3)); na normal, plano."""
    uv = me.uv_layers.active.data
    for p in faces:
        ls = list(p.loop_indices)[:3]
        tuv = np.array([uv[i].uv[:] for i in ls], dtype=np.float64)
        tco = np.array([me.vertices[me.loops[i].vertex_index].co[:] for i in ls], dtype=np.float64)[:, (0, 2)]
        for img, px, is_n in imgs:
            hh, ww = px.shape[:2]
            t = tuv * [ww, hh]
            x0, y0 = np.floor(t.min(0) - 2).astype(int)
            x1, y1 = np.ceil(t.max(0) + 2).astype(int)
            xs, ys = np.meshgrid(np.arange(max(0, x0), min(ww, x1)), np.arange(max(0, y0), min(hh, y1)))
            q = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
            a, b, c = t
            den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
            if abs(den) < 1e-9:
                continue
            l1 = ((b[1] - c[1]) * (q[:, 0] - c[0]) + (c[0] - b[0]) * (q[:, 1] - c[1])) / den
            l2 = ((c[1] - a[1]) * (q[:, 0] - c[0]) + (a[0] - c[0]) * (q[:, 1] - c[1])) / den
            l3 = 1 - l1 - l2
            tol = -1.6 / max(1.0, float(np.abs(t - t.mean(0)).max()))
            ok = (l1 >= tol) & (l2 >= tol) & (l3 >= tol)
            if not ok.any():
                continue
            gx, gy = xs.ravel()[ok], ys.ravel()[ok]
            if is_n:
                px[gy, gx, :3] = (0.5, 0.5, 1.0)
                continue
            p3 = l1[ok, None] * tco[0] + l2[ok, None] * tco[1] + l3[ok, None] * tco[2]
            px[gy, gx, :3] = color_of(p3)


def repaint_plate(me, alb, nrm, spec: dict) -> int:
    """Pinta de novo, na textura, a placa: FRENTE (plano dominante virado para +Y acima de z0 e o que está na frente
    dele) com fundo liso `fill` e faixas da borda para dentro (`bands`: [(largura relativa ao meio-lado, cor)...]);
    COSTAS (plano dominante virado para -Y) em chapa cinza lisa; normal plana nas duas. Tira texto e sujeira da Meshy
    (a placa fica pronta para o texto do Godot). Devolve os triângulos repintados."""
    h = coords(me)[:, 2].max()
    z0 = spec["z0"] * h
    front, back, _ = plate_faces(me, z0)
    if not front:
        return 0
    pts = np.array([me.vertices[i].co[:] for p in front for i in p.vertices])[:, (0, 2)]
    hull = _hull(pts)
    half = 0.5 * min(float(np.ptp(pts[:, 0])), float(np.ptp(pts[:, 1])))
    fill = np.array(PLATE_COLORS[spec["fill"]], dtype=np.float32)
    bands = []
    acc = 0.0
    for wrel, cname in spec.get("bands", []):
        acc += wrel * half
        bands.append((acc, np.array(PLATE_COLORS[cname], dtype=np.float32)))

    def front_col(p3):
        d = _edge_dist(p3, hull)
        col = np.repeat(fill[None, :], len(d), 0)
        for lim, cc in reversed(bands):
            col[d < lim] = cc
        return col

    grey = np.array((0.58, 0.59, 0.6), dtype=np.float32)
    imgs = [(alb, np.array(alb.pixels[:], dtype=np.float32).reshape(alb.size[1], alb.size[0], 4), False)]
    if nrm is not None:
        imgs.append((nrm, np.array(nrm.pixels[:], dtype=np.float32).reshape(nrm.size[1], nrm.size[0], 4), True))
    _paint(me, back, imgs, lambda p3: np.repeat(grey[None, :], len(p3), 0))
    _paint(me, front, imgs, front_col)
    for img, px, _ in imgs:
        img.pixels = px.ravel().tolist()
        img.save()
    return len(front) + len(back)


# ---------------------------------------------------------------- T-425: correções de forma e textura

def shrink_plate(me, sp: dict) -> None:
    """Placa grande demais para o poste: tudo acima de zb (placa + haste) encolhe por igual (x, y, z) até a placa ter
    `diam` m de diâmetro, com a ponta de cima da placa na mesma altura (altura total igual); o poste entre za e zb
    estica para fechar o vão. Abaixo de za (base) nada muda. Pivô na base e LOD1 (feito depois, por colapso) seguem."""
    co = coords(me)
    h = co[:, 2].max()
    za, zb = sp["za"] * h, sp["zb"] * h
    plate = co[co[:, 2] >= zb]
    k = sp["diam"] / float(np.ptp(plate[:, 0]))
    yc = float((plate[:, 1].min() + plate[:, 1].max()) / 2)
    zb2 = h - k * (h - zb)
    z = co[:, 2].copy()
    top = z >= zb
    mid = (z > za) & ~top
    co[top, 0] *= k
    co[top, 1] = yc + (co[top, 1] - yc) * k
    co[top, 2] = zb2 + (z[top] - zb) * k
    co[mid, 2] = za + (z[mid] - za) * (zb2 - za) / (zb - za)
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    log("placa encolhida: k=%.3f, diâmetro %.2f m, poste esticado x%.2f" % (k, k * float(np.ptp(plate[:, 0])),
                                                                          (zb2 - za) / (zb - za)))


def add_lamp_arm(me, a: dict) -> None:
    """Poste de luz sem braço curvo: corta o topo (faces acima de `ztop`), fecha com um braço em curva (bézier no plano
    do poste, sobe e volta a descer em direção à pista, +Y) de seção circular que afina, mais uma luminária achatada
    na ponta. O novo material é o do próprio poste: toda a malha nova usa a UV de uma face do tubo do poste."""
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.faces.ensure_lookup_table()
    pole = [f for f in bm.faces if 3.0 < f.calc_center_median().z < 6.0]
    uvl = bm.loops.layers.uv.active
    uv = Vector((0.0, 0.0))
    for lp in pole[0].loops:
        uv += lp[uvl].uv / len(pole[0].loops)
    cut = [f for f in bm.faces if min(v.co.z for v in f.verts) >= a["ztop"]]
    bmesh.ops.delete(bm, geom=cut, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context="VERTS")
    ax, ay = a["axis"]
    z0 = a["ztop"] - 0.15
    p0, p1 = Vector((0, ay, z0)), Vector((0, ay, a["apex"]))
    p2, p3 = Vector((0, ay + a["reach"] * 0.45, a["apex"] + 0.02)), Vector((0, ay + a["reach"], a["end_z"]))

    def bez(t):
        u = 1 - t
        return u ** 3 * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t ** 3 * p3

    n, sides = 28, 12
    rings = []
    prev_side = Vector((1, 0, 0))
    for i in range(n + 1):
        t = i / n
        c = bez(t)
        tan = (bez(min(1.0, t + 0.01)) - bez(max(0.0, t - 0.01))).normalized()
        side = prev_side
        nor = tan.cross(side).normalized()
        r = 0.105 + (0.07 - 0.105) * t
        ring = []
        for j in range(sides):
            ang = 2 * math.pi * j / sides
            ring.append(bm.verts.new(c + side * (math.cos(ang) * r) + nor * (math.sin(ang) * r)))
        rings.append(ring)
    faces = []
    for i in range(n):
        for j in range(sides):
            faces.append(bm.faces.new((rings[i][j], rings[i][(j + 1) % sides], rings[i + 1][(j + 1) % sides],
                                       rings[i + 1][j])))
    # luminária: elipsoide achatado (longo no sentido do braço) inclinado levemente para baixo na ponta
    geo = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=8, radius=1.0)["verts"]
    rot = Matrix.Rotation(math.radians(-6), 4, "X")
    ctr = p3 + Vector((0, 0.28, -0.06))
    for v in geo:
        v.co = ctr + (rot @ Vector((v.co.x * 0.36, v.co.y * 0.80, v.co.z * 0.12)))
    for f in set(f for v in geo for f in v.link_faces) | set(faces):
        for lp in f.loops:
            lp[uvl].uv = uv
    bmesh.ops.translate(bm, verts=list(bm.verts), vec=(-ax, -ay, 0.0))   # pivô no eixo do poste (base)
    bm.to_mesh(me)
    bm.free()
    me.update()
    log("braço curvo: alcance %.1f m, %d triângulos novos" % (a["reach"], 2 * n * sides + 2 * 16 * 8 - 32))


def fix_texture(alb, fixes: list) -> None:
    """Retângulos da textura repintados lisos com a média de uma amostra (pixels, origem no canto superior esquerdo)."""
    w, h = alb.size
    px = np.array(alb.pixels[:], dtype=np.float32).reshape(h, w, 4)
    sc = w / 1024.0
    for f in fixes:
        x0, y0, x1, y1 = [int(v * sc) for v in f["rect"]]
        sx0, sy0, sx1, sy1 = [int(v * sc) for v in f["sample"]]
        col = px[h - sy1:h - sy0, sx0:sx1, :3].reshape(-1, 3).mean(0)
        px[h - y1:h - y0, x0:x1, :3] = col
        log("textura: retângulo %s repintado com cor %s" % (f["rect"], np.round(col, 3).tolist()))
    alb.pixels = px.ravel().tolist()
    alb.save()


def clean(ob) -> dict:
    """Solda, tira triângulo degenerado (< 1e-8 m², MeshAudit da T-416), conta normais viradas (relativas ao vizinho
    pela orientação consistente) e faces duplicadas (mesmo centro e mesma área = z-fighting)."""
    me = ob.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bad = [f for f in bm.faces if f.calc_area() < 1e-8]
    if bad:
        bmesh.ops.delete(bm, geom=bad, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    before = [f.normal.copy() for f in bm.faces]
    probe = bm.copy()
    bmesh.ops.recalc_face_normals(probe, faces=probe.faces)
    probe.faces.ensure_lookup_table()
    flipped = sum(1 for i, f in enumerate(probe.faces) if f.normal.dot(before[i]) < 0)
    probe.free()
    keys = {}
    dup = 0
    for f in bm.faces:
        c = f.calc_center_median()
        k = (round(c.x, 4), round(c.y, 4), round(c.z, 4), round(f.calc_area(), 7))
        dup += 1 if k in keys else 0
        keys[k] = 1
    nonman = sum(1 for e in bm.edges if not e.is_manifold)
    bm.to_mesh(me)
    bm.free()
    me.update()
    if me.has_custom_normals:                   # normais próprias da Meshy fazem degradê nas placas lisas
        bpy.context.view_layer.objects.active = ob
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    for p in me.polygons:
        p.use_smooth = True
    if hasattr(me, "set_sharp_from_angle"):
        me.set_sharp_from_angle(angle=math.radians(40.0))
    return {"degenerate_removed": len(bad), "flipped_vs_consistent": flipped, "duplicate_faces": dup,
            "open_edges": nonman}


def lod_copy(ob, name: str, target: int):
    low = ob.copy()
    low.data = ob.data.copy()
    low.name = name
    low.data.name = name
    bpy.context.scene.collection.objects.link(low)
    for _ in range(4):
        n = tri_count(low.data)
        if n <= target:
            break
        md = low.modifiers.new("dec", "DECIMATE")
        md.decimate_type = "COLLAPSE"
        md.use_collapse_triangulate = True
        md.ratio = max(1e-3, target / n * 0.97)
        bpy.context.view_layer.objects.active = low
        bpy.ops.object.modifier_apply(modifier=md.name)
    return low


def export(ob, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="AUTO", export_texcoords=True, export_normals=True,
                              export_materials="EXPORT")


def godot_box(me) -> tuple:
    pts = coords(me)
    g = np.stack([pts[:, 0], pts[:, 2], -pts[:, 1]], axis=1)
    return g.min(0), g.max(0)


def convert(mid: str, p: dict) -> None:
    folder = os.path.join(SRC, "lote%d" % p["lot"], p["src"] + "_refine")
    ob = import_glb(os.path.join(folder, "model.glb"))
    task = json.load(open(os.path.join(folder, "task.json"), encoding="utf-8"))
    pre = os.path.join(SRC, "lote%d" % p["lot"], p["src"] + "_preview", "task.json")
    pre_id = json.load(open(pre, encoding="utf-8")).get("id", "") if os.path.exists(pre) else ""
    n_src = tri_count(ob.data)
    maps = meshy_maps(ob)
    rough = rough_mean(maps["rough"])
    s = place(ob.data, p)
    if p.get("sx"):                             # T-425: afina em X (para-barro largo demais)
        ob.data.transform(Matrix.Diagonal((p["sx"], 1.0, 1.0, 1.0)))
    if p.get("arm"):
        add_lamp_arm(ob.data, p["arm"])
    if p.get("flip"):
        flip_plate(ob.data, p["flip"])
    chk = clean(ob)
    os.makedirs(TMP, exist_ok=True)
    tex = p.get("tex", 512)
    alb = _save(maps["base"], tex, os.path.join(TMP, mid + "_albedo.jpg"), "JPEG", False)
    nrm = _save(maps["normal"], p.get("ntex", tex), os.path.join(TMP, mid + "_nrm.png"), "PNG", True) \
        if maps["normal"] else None
    if p.get("plate"):
        chk["plate_tris_repainted"] = repaint_plate(ob.data, alb, nrm, p["plate"])
    if p.get("shrink"):
        shrink_plate(ob.data, p["shrink"])
    if p.get("tex_fix"):
        fix_texture(alb, p["tex_fix"])
    alb_l = _save(alb, 256, os.path.join(TMP, mid + "_lod1_albedo.jpg"), "JPEG", False)
    chrome = chrome_faces(ob.data, maps["metal"]) if p.get("chrome") and maps["metal"] else None
    for img in list(bpy.data.images):
        if img not in (alb, nrm, alb_l):
            bpy.data.images.remove(img)
    ob.data.materials.clear()
    ob.data.materials.append(material("t420_" + mid, alb, nrm, rough))
    if chrome is not None and chrome.any():
        ob.data.materials.append(chrome_material())
        ob.data.polygons.foreach_set("material_index", chrome.astype(np.int32))
        ob.data.update()
        chk["chrome_tris"] = int(chrome.sum())
    ob.name = ob.data.name = "M_" + mid
    n0 = tri_count(ob.data)
    if n0 > p["tris"] * 1.05:                   # a Meshy passou do pedido: colapso leve (a UV da Meshy aguenta 5-15 %)
        red = lod_copy(ob, "tmp", p["tris"])
        bpy.data.objects.remove(ob, do_unlink=True)
        ob = red
        ob.name = ob.data.name = "M_" + mid
        n0 = tri_count(ob.data)
    lod = lod_copy(ob, "M_" + mid + "_lod1", p["lod"])
    lod.data.materials[0] = material("t420_" + mid + "_lod1", alb_l, None, rough)
    n1 = tri_count(lod.data)
    sub = TB.CLASS_DIR[p["cls"]]
    out = os.path.join(OUT, sub, mid + ".glb")
    export(ob, out)
    lp = os.path.join(OUT, sub, "lod", mid + "_lod1.glb")
    export(lod, lp)
    lo, hi = godot_box(ob.data)
    info = {"id": mid, "task": "T-420", "lot": p["lot"], "class": p["cls"], "use": p["use"], "license": TB.LICENSE,
            "meshy_preview_task": pre_id, "meshy_refine_task": task.get("id", ""), "source": p["src"],
            "source_tris": n_src, "tris": n0, "budget": p["tris"], "scale_from_source": round(s, 5),
            "size_m": [round(float(x), 4) for x in hi - lo], "aabb_min": [round(float(x), 4) for x in lo],
            "aabb_max": [round(float(x), 4) for x in hi], "pivot": p.get("pivot", "base"), "front": [0, 0, -1],
            "axes": "Godot: +Y para cima, frente -Z, direita +X; metros",
            "textures": {"albedo": tex, "normal": tex if nrm else None, "rough_const": round(rough, 3), "metal": 0,
                         "emission": None},
            "checks": chk, "glb_bytes": os.path.getsize(out),
            "lod1": {"path": "res://assets/props/meshy_t420/%s/lod/%s_lod1.glb" % (sub, mid), "tris": n1,
                     "albedo": 256, "glb_bytes": os.path.getsize(lp)}}
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(info, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    log(mid, "%d -> %d / LOD1 %d tri; tam %s; checks %s; %d KB" % (n_src, n0, n1, info["size_m"], json.dumps(chk),
                                                                   info["glb_bytes"] // 1024))
    strip(mid, ob)


# ---------------------------------------------------------------- folha

def _render(ob, az: float, el: float, path: str, textured: bool) -> None:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.render.resolution_x = sc.render.resolution_y = CELL
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE" if textured else "SINGLE"
    sc.display.shading.show_cavity = not textured
    sc.display.shading.show_backface_culling = not textured   # só forma: triângulo virado vira buraco
    if sc.world is None:
        sc.world = bpy.data.worlds.new("w")
    sc.world.color = (0.16, 0.16, 0.18)
    sc.view_settings.view_transform = "Standard"
    lo = Vector(coords(ob.data).min(0).tolist())
    hi = Vector(coords(ob.data).max(0).tolist())
    c = (lo + hi) / 2
    r = max((hi - lo).length / 2, 1e-3)
    cam = sc.camera
    if cam is None:
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
        sc.collection.objects.link(cam)
        sc.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = r * 2.1
    a, e = math.radians(az), math.radians(el)
    # frente do objeto = +Y do Blender (-Z do Godot): azimute 0 olha de frente
    d = Vector((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e)))
    cam.location = c + d * r * 4
    cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.clip_end = r * 10
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


def strip(mid: str, ob) -> None:
    os.makedirs(STRIPS, exist_ok=True)
    views = [(0, 8, True), (35, 18, True), (90, 8, True), (180, 8, True), (35, 18, False)]
    tiles = []
    for i, (az, el, tx) in enumerate(views):
        pth = os.path.join(TMP, "%s_v%d.png" % (mid, i))
        _render(ob, az, el, pth, tx)
        im = bpy.data.images.load(pth)
        tiles.append(np.array(im.pixels[:], dtype=np.float32).reshape(CELL, CELL, 4))
        bpy.data.images.remove(im)
        os.remove(pth)
    row = np.concatenate(tiles, axis=1)
    row[:, ::CELL, :3] = 0.35                   # linha separando os quadros
    np.save(os.path.join(STRIPS, mid + ".npy"), row)
    log("tira:", mid)


def sheet(lot: int) -> None:
    ids = sorted(k for k, v in TB.MODELS.items() if v["lot"] == lot)
    rows = [np.load(os.path.join(STRIPS, i + ".npy")) for i in ids if os.path.exists(os.path.join(STRIPS, i + ".npy"))]
    if not rows:
        raise SystemExit("sem tiras do lote %d" % lot)
    img = np.concatenate(rows[::-1], axis=0)     # o Blender grava de baixo para cima: a 1ª tira fica em cima
    img[::CELL, :, :3] = 0.35
    h, w = img.shape[:2]
    os.makedirs(SHEETS, exist_ok=True)
    out = os.path.join(SHEETS, "lote%d_final.png" % lot)
    im = bpy.data.images.new("sheet", w, h, alpha=True)
    im.pixels = img.ravel().tolist()
    im.filepath_raw = out
    im.file_format = "PNG"
    im.save()
    with open(out.replace(".png", "_legenda.txt"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write("Linhas (de cima para baixo); colunas: frente, 3/4, lado, trás, 3/4 só forma\n")
        for i, k in enumerate(ids):
            js = os.path.join(OUT, TB.CLASS_DIR[TB.MODELS[k]["cls"]], k + ".json")
            inf = json.load(open(js, encoding="utf-8")) if os.path.exists(js) else {}
            fh.write("%d: %s  %s tri (LOD1 %s)  %s m\n" % (i + 1, k, inf.get("tris"), (inf.get("lod1") or {}).get("tris"),
                                                          inf.get("size_m")))
    log("folha:", out)


def main() -> None:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if "--list" in a:
        for k, v in TB.MODELS.items():
            print(k, v["lot"], v["src"])
        return
    if "--sheet" in a:
        sheet(int(a[a.index("--sheet") + 1]))
        return
    only = a[a.index("--only") + 1].split(",") if "--only" in a else []
    if not only or len(only) > 3:
        raise SystemExit("use --only com 1 a 3 ids (memória do PC)")
    for mid in only:
        convert(mid, TB.MODELS[mid])
    log("OK", only)


main()
