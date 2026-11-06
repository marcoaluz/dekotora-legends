"""T-323: o atendente da casinha de Fretes, a partir do "Homem" de docs/Modelos/Homem (personagem do Adobe Fuse exportado
pelo Mixamo, de sunga; licença Royalty Free (no AI) informada pelo Marco em 2026-10-24).

O que este módulo faz (tudo determinístico, só bpy + numpy):
  1. lê male.fbx (pose T, esqueleto Mixamo de 67 ossos), tira os cílios (malha "default": precisaria de transparência);
  2. VESTE o homem sem casca separada: os vértices do tronco/braços (jaqueta de trabalho), pernas (calça) e pés (sapato)
     são empurrados para fora pela normal (1,8 / 1,0 / 0,6 cm) e a roupa é PINTADA na própria textura do corpo, nas
     regiões que a pele deixou de usar (zíper, bolsos com lapela, crachá, emblema, punhos, cós, cinto, sapato);
  3. cabelo curto preto (o castanho raspado da textura escurecido), pele um pouco menos rosada;
  4. boné azul-marinho com aba, moldado à cabeça (raio medido nos vértices), preso ao osso da cabeça;
  5. reduz para ~9 mil triângulos e cria 3 clipes por código (pose de balcão: mãos apoiadas):
     idle (5 s, em loop: respira, olha para os lados, muda o peso), greet (1,8 s: levanta a mão e acena),
     bow (1,6 s: reverência japonesa).
Rotações escritas no espaço do ARMATURE em repouso: X = esquerda do homem, Y = cima, Z = frente (Mixamo).
"""
from __future__ import annotations

import math
import os

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

BONE = "mixamorig:"
TEX = 1024
TRIS = 9000
FPS = 30

JACKET = np.array([0.34, 0.40, 0.47], np.float32)      # cinza-azulado de uniforme de transportadora
JACKET_DARK = np.array([0.24, 0.29, 0.35], np.float32)
TROUSER = np.array([0.15, 0.17, 0.21], np.float32)
SHOE = np.array([0.07, 0.07, 0.075], np.float32)
CAP = np.array([0.10, 0.14, 0.25], np.float32)
HAIR = np.array([0.075, 0.062, 0.055], np.float32)
EMBLEM = np.array([0.95, 0.55, 0.12], np.float32)


# ---------------------------------------------------------------------------------------------- carregar
def load(src_dir: str):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=os.path.join(src_dir, "male.fbx"))
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    body = bpy.data.objects["Body"]
    eyes = bpy.data.objects["Eyes"]
    lashes = bpy.data.objects.get("default")
    lash_uv = None
    if lashes is not None:
        a = np.zeros(len(lashes.data.loops) * 2, np.float32)
        lashes.data.uv_layers[0].data.foreach_get("uv", a)
        a = a.reshape(-1, 2)
        lash_uv = (a.min(0), a.max(0))
        bpy.data.objects.remove(lashes, do_unlink=True)
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act)
    for o in (body, eyes):                       # expressões do Fuse (shape keys): o jogo não usa e o Decimate recusa
        if o.data.shape_keys is not None:
            o.shape_key_clear()
    arm.name = "ClerkRig"
    body.name = "ClerkBody"
    return arm, body, eyes, lash_uv


def _world(o) -> np.ndarray:
    n = len(o.data.vertices)
    co = np.zeros(n * 3, np.float32)
    o.data.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    m = np.array(o.matrix_world, np.float32)
    return co @ m[:3, :3].T + m[:3, 3]


def _weights(o, names) -> np.ndarray:
    idx = {g.index for g in o.vertex_groups if any(g.name == BONE + n or g.name.startswith(BONE + n) for n in names)}
    w = np.zeros(len(o.data.vertices), np.float32)
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in idx:
                w[v.index] += g.weight
    return w


# ---------------------------------------------------------------------------------------------- roupa
def bone_weights(body) -> np.ndarray:
    """(N, 4) pesos por vértice: mão, cabeça, pescoço, pé."""
    return np.stack([_weights(body, ["LeftHand", "RightHand"]), _weights(body, ["Head", "HeadTop_End", "LeftEye", "RightEye"]),
                     _weights(body, ["Neck"]), _weights(body, ["LeftFoot", "RightFoot", "LeftToe", "RightToe"])], 1)


def classify(p: np.ndarray, bw: np.ndarray) -> np.ndarray:
    """Jaqueta, calça, sapato (0/1) a partir da posição na pose T (metros, frente = -Y) e dos pesos dos ossos.
    Vale por vértice (para inflar) e por pixel (pesos interpolados: a divisa da roupa vira uma curva lisa)."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    hand, head, neck, foot = bw[..., 0], bw[..., 1], bw[..., 2], bw[..., 3]
    collar = 1.478 + 0.04 * np.clip((y + 0.03) / 0.08, 0.0, 1.0)
    jacket = (z >= 1.0) & (np.abs(x) < 0.705) & (hand < 0.35) & (head < 0.3) & ~((neck > 0.5) & (z >= collar))
    shoes = (z < 0.118) | (foot > 0.5)
    trousers = (z < 1.0) & ~shoes & ~jacket
    return np.stack([jacket, trousers, shoes], -1).astype(np.float32)


def classes(body) -> np.ndarray:
    """(N, 3) por vértice: jaqueta, calça, sapato (o resto é pele)."""
    return classify(_world(body), bone_weights(body))


def inflate(body, cls: np.ndarray) -> None:
    """Empurra a roupa para fora (unidades locais do corpo = cm), com 1 passada de suavização nas bordas."""
    me = body.data
    amount = cls @ np.array([1.8, 1.0, 0.6], np.float32)
    x = _world(body)[:, 0]
    amount = np.where(cls[:, 0] > 0, np.where(np.abs(x) > 0.25, 1.2, amount), amount)   # mangas mais justas
    nb = [[] for _ in me.vertices]
    for e in me.edges:
        a, b = e.vertices
        nb[a].append(b)
        nb[b].append(a)
    sm = np.array([(amount[i] + sum(amount[j] for j in n)) / (1 + len(n)) for i, n in enumerate(nb)], np.float32)
    amount = np.maximum(amount * 0.6, sm)
    nor = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("normal", nor)
    co = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3) + nor.reshape(-1, 3) * amount[:, None]
    me.vertices.foreach_set("co", co.ravel())
    me.update()


# ---------------------------------------------------------------------------------------------- textura
def _load_rgb(path: str, size: int) -> np.ndarray:
    im = bpy.data.images.load(path)
    im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    a = np.zeros(w * h * 4, np.float32)
    im.pixels.foreach_get(a)
    a = a.reshape(h, w, 4)[::-1, :, :3]
    k = w // size
    a = a.reshape(size, k, size, k, 3).mean((1, 3))
    bpy.data.images.remove(im)
    return a


def _raster(uv: np.ndarray, attr: np.ndarray, size: int):
    """Triângulos em UV (T, 3, 2) com atributos por canto (T, 3, K) -> imagem (size, size, K) e cobertura."""
    K = attr.shape[2]
    img = np.zeros((size, size, K), np.float32)
    cov = np.zeros((size, size), bool)
    P = np.stack([uv[..., 0] * size, (1.0 - uv[..., 1]) * size], -1)
    for t in range(len(P)):
        a, b, c = P[t]
        x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int)
        x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int)
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1 + 1, size), min(y1 + 1, size)
        if x1 <= x0 or y1 <= y0:
            continue
        X, Y = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
        d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(d) < 1e-9:
            continue
        l0 = ((b[1] - c[1]) * (X - c[0]) + (c[0] - b[0]) * (Y - c[1])) / d
        l1 = ((c[1] - a[1]) * (X - c[0]) + (a[0] - c[0]) * (Y - c[1])) / d
        l2 = 1.0 - l0 - l1
        ins = (l0 >= -0.02) & (l1 >= -0.02) & (l2 >= -0.02)
        if not ins.any():
            continue
        val = l0[..., None] * attr[t, 0] + l1[..., None] * attr[t, 1] + l2[..., None] * attr[t, 2]
        sub = img[y0:y1, x0:x1]
        sub[ins] = val[ins]
        cov[y0:y1, x0:x1] |= ins
    return img, cov


def _noise(shape, seed, scale):
    rng = np.random.default_rng(seed)
    n = rng.random((shape[0] // scale + 2, shape[1] // scale + 2)).astype(np.float32)
    n = np.kron(n, np.ones((scale, scale), np.float32))[:shape[0], :shape[1]]
    for _ in range(2):
        n = (n + np.roll(n, 1, 0) + np.roll(n, -1, 0) + np.roll(n, 1, 1) + np.roll(n, -1, 1)) / 5.0
    return n


def paint(body, cls: np.ndarray, rest: np.ndarray, diffuse_path: str, cap_rect) -> np.ndarray:
    """Textura do corpo (TEX x TEX, sRGB 0..1, linha 0 = topo) com a roupa pintada por posição 3D (pose T)."""
    me = body.data
    me.calc_loop_triangles()
    tri = np.array([lt.vertices[:] for lt in me.loop_triangles], np.int64)
    loops = np.array([lt.loops[:] for lt in me.loop_triangles], np.int64)
    uvl = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers[0].data.foreach_get("uv", uvl)
    uvl = uvl.reshape(-1, 2)
    attr = np.concatenate([rest, bone_weights(body)], 1)[tri]        # (T, 3, 7)
    img, cov = _raster(uvl[loops], attr, TEX)
    base = _load_rgb(diffuse_path, TEX)
    # pele: um pouco menos rosada e mais quente; cabelo/sobrancelha castanhos -> quase pretos
    lum = base.mean(2, keepdims=True)
    skin = np.clip(base * np.array([0.97, 0.93, 0.86]) * 0.95 + (lum - base) * 0.12, 0, 1)
    x, y, z = img[..., 0], img[..., 1], img[..., 2]
    skin_ref = np.median(lum[cov & (img[..., 2] > 1.55) & (img[..., 1] < -0.09)])
    dark = np.clip((skin_ref * 0.92 - lum[..., 0]) / (skin_ref * 0.35), 0, 1)
    scalp = (z > 1.585) & ~((y < -0.06) & (z < 1.70))
    hair = np.where(scalp, dark * 0.95 + 0.25 * (z > 1.63), dark * 0.28) * cov
    hair = np.clip(hair, 0, 1)[..., None]
    skin = skin * (1 - hair) + HAIR * hair
    out = skin.copy()
    n_fine = _noise((TEX, TEX), 3, 2)
    n_big = _noise((TEX, TEX), 5, 24)
    fab = (0.9 + 0.12 * n_fine + 0.10 * n_big)[..., None]
    front = y < -0.03
    ax = np.abs(x)
    # jaqueta
    jk = np.where((z < 1.035) | ((ax > 0.655) & (ax < 0.705)), 0.0, 1.0)[..., None]   # barra e punhos mais escuros
    jcol = (JACKET * jk + JACKET_DARK * (1 - jk)) * fab
    zip_ = front & (ax < 0.0045) & (z > 1.0) & (z < 1.48)
    jcol[zip_] = np.array([0.55, 0.57, 0.6]) * (0.8 + 0.4 * n_fine[zip_][:, None])
    edge = front & (ax >= 0.0045) & (ax < 0.009) & (z > 1.0) & (z < 1.48)
    jcol[edge] *= 0.6
    for sx in (-1.0, 1.0):                                            # bolsos do peito com lapela e botão
        px = x * sx
        pocket = front & (px > 0.055) & (px < 0.150) & (z > 1.245) & (z < 1.36)
        rim = pocket & ~((px > 0.062) & (px < 0.143) & (z > 1.252) & (z < 1.353))
        flap = pocket & (z > 1.325)
        jcol[rim] *= 0.62
        jcol[flap] *= 0.85
        btn = front & ((px - 0.1025) ** 2 + (z - 1.333) ** 2 < 0.006 ** 2)
        jcol[btn] = np.array([0.12, 0.13, 0.15])
    tag = front & (x > -0.150) & (x < -0.065) & (z > 1.37) & (z < 1.405)  # crachá (lado direito do homem)
    jcol[tag] = np.array([0.92, 0.92, 0.88])
    lines = tag & (((z - 1.380) % 0.010) < 0.003) & (x > -0.140) & (x < -0.075)
    jcol[lines] = np.array([0.25, 0.27, 0.32])
    emb = front & ((x - 0.102) ** 2 + (z - 1.385) ** 2 < 0.013 ** 2)      # emblema laranja da transportadora
    jcol[emb] = EMBLEM
    emb_in = front & ((x - 0.102) ** 2 + (z - 1.385) ** 2 < 0.0075 ** 2)
    jcol[emb_in] = np.array([0.98, 0.93, 0.85])
    collar_z = 1.478 + 0.04 * np.clip((y + 0.03) / 0.08, 0.0, 1.0)      # gola: faixa escura de 2 cm na borda
    gola = (ax < 0.13) & (z > collar_z - 0.022) & (z > 1.40)
    jcol[gola] = JACKET_DARK * fab[gola]
    seam = (np.abs(ax - 0.185) < 0.003) & (z > 1.36)                     # costura do ombro
    jcol[seam] *= 0.75
    # calça, cinto e sapato
    tcol = TROUSER * fab
    belt = (z > 0.965) & (z < 1.0)
    tcol[belt] = np.array([0.05, 0.045, 0.04])
    buckle = belt & front & (ax < 0.022)
    tcol[buckle] = np.array([0.62, 0.6, 0.55])
    crease = front & (np.abs(ax - 0.095) < 0.002) & (z < 0.9) & (z > 0.15)
    tcol[crease] *= 1.18
    scol = SHOE * (0.85 + 0.3 * n_fine)[..., None]
    scol[z < 0.018] = np.array([0.18, 0.17, 0.16])
    w = classify(img[..., 0:3], img[..., 3:7])                           # por pixel: divisa lisa
    tot = np.clip(w.sum(2, keepdims=True), 0, 1)
    cloth = (jcol * w[..., 0:1] + tcol * w[..., 1:2] + scol * w[..., 2:3]) / np.maximum(w.sum(2, keepdims=True), 1)
    out = np.where((tot > 0) & cov[..., None], cloth, out)
    # dilata a roupa 3 pixels para fora das ilhas (os mipmaps não vazam pele pela costura)
    filled = cov.copy()
    for _ in range(3):
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            src = np.roll(np.roll(out, dy, 0), dx, 1)
            sf = np.roll(np.roll(filled, dy, 0), dx, 1)
            take = ~filled & sf
            out[take] = src[take]
            filled |= take
    # boné: retângulo livre (onde ficavam os cílios), azul-marinho com o emblema no meio
    if cap_rect is not None:
        (u0, v0), (u1, v1) = cap_rect
        r0, r1 = int((1 - v1) * TEX) + 1, int((1 - v0) * TEX) - 1
        c0, c1 = int(u0 * TEX) + 1, int(u1 * TEX) - 1
        sub = out[r0:r1, c0:c1]
        sub[...] = CAP * (0.92 + 0.1 * n_fine[r0:r1, c0:c1, None])
        hh, ww = sub.shape[:2]
        Y, X = np.mgrid[0:hh, 0:ww]
        d = np.hypot((X - ww * 0.75) / (ww * 0.2), (Y - hh * 0.5) / (hh * 0.2))
        sub[d < 1.0] = EMBLEM
        sub[d < 0.55] = np.array([0.98, 0.93, 0.85])
    return np.clip(out, 0, 1)


def save_jpg(arr: np.ndarray, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    h, w = arr.shape[:2]
    im = bpy.data.images.new("clerk_tex", w, h, alpha=False)
    im.colorspace_settings.name = "Non-Color"
    px = np.ones((h, w, 4), np.float32)
    px[..., :3] = arr[::-1]
    im.pixels.foreach_set(px.ravel())
    sc = bpy.context.scene
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 90
    im.save_render(path, scene=sc)
    bpy.data.images.remove(im)


# ---------------------------------------------------------------------------------------------- boné
def cap(body, arm, rest: np.ndarray, cap_rect):
    """Boné por anéis: em cada altura e ângulo, o raio = o vértice da cabeça mais longe do eixo + 7 mm."""
    head_w = _weights(body, ["Head"])
    hp = rest[head_w > 0.5]
    cx, cy = 0.0, float(np.median(hp[hp[:, 2] > 1.70][:, 1]))
    z0, ztop = 1.668, float(hp[:, 2].max()) + 0.012
    lift = 0.036                                                    # a frente do boné fica acima das sobrancelhas
    seg, rings = 32, 7
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new("UVMap")
    rows = []
    for k in range(rings):
        t = k / (rings - 1)
        row = []
        for i in range(seg):
            ang = math.tau * i / seg
            dx, dy = math.sin(ang), -math.cos(ang)                 # i = 0 -> frente (-Y)
            zb = z0 + lift * max(0.0, -dy) ** 1.5
            z = zb + (ztop - zb) * math.sin(t * math.pi / 2) * 0.96
            band = hp[np.abs(hp[:, 2] - z) < 0.012]
            if len(band):
                rel = band[:, :2] - np.array([cx, cy])
                proj = rel @ np.array([dx, dy])
                perp = np.abs(rel @ np.array([-dy, dx]))
                sel = proj[perp < 0.03]
                r = float(sel.max()) if len(sel) else 0.05
            else:
                r = 0.03
            r = max(r, 0.02) + 0.007
            row.append(bm.verts.new((cx + dx * r, cy + dy * r, z)))
        rows.append(row)
    top = bm.verts.new((cx, cy, ztop + 0.004))
    faces = []
    for k in range(rings - 1):
        for i in range(seg):
            j = (i + 1) % seg
            faces.append(bm.faces.new((rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i])))
    for i in range(seg):
        faces.append(bm.faces.new((rows[-1][i], rows[-1][(i + 1) % seg], top)))
    # aba: meia-elipse na frente do anel de baixo, 7 cm para a frente, caída 12 graus
    front = [rows[0][i % seg] for i in range(-8, 9)]
    outer = []
    for v in front:
        d = Vector((v.co.x - cx, v.co.y - cy, 0)).normalized()
        f = max(0.0, -d.y)
        outer.append(bm.verts.new((v.co.x + d.x * 0.075 * f, v.co.y + d.y * 0.075 * f, v.co.z - 0.016 * f)))
    for i in range(len(front) - 1):
        faces.append(bm.faces.new((front[i], outer[i], outer[i + 1], front[i + 1])))
    bot = [bm.verts.new((v.co.x, v.co.y, v.co.z - 0.006)) for v in outer]
    for i in range(len(front) - 1):
        faces.append(bm.faces.new((outer[i + 1], outer[i], bot[i], bot[i + 1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for f in bm.faces:
        f.smooth = True
    (u0, v0), (u1, v1) = cap_rect
    for f in bm.faces:
        c = f.calc_center_median()
        is_front = c.y < cy - 0.06 and c.z > z0 + lift + 0.01 and abs(c.x) < 0.035
        for lp in f.loops:
            if is_front:                                            # emblema no painel da frente
                s = 0.75 + (lp.vert.co.x / 0.035) * 0.55
                t = 0.5 + ((lp.vert.co.z - (z0 + lift + 0.035)) / 0.035) * 0.55
            else:
                s, t = 0.3, 0.5
            s, t = min(max(s, 0.04), 0.96), min(max(t, 0.04), 0.96)
            lp[uvl].uv = (u0 + (u1 - u0) * s, v0 + (v1 - v0) * t)
    me = bpy.data.meshes.new("ClerkCap")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("ClerkCap", me)
    bpy.context.scene.collection.objects.link(ob)
    inv = body.matrix_world.inverted()
    ob.data.transform(inv)
    ob.parent = arm
    ob.matrix_world = body.matrix_world.copy()
    g = ob.vertex_groups.new(name=BONE + "Head")
    g.add(list(range(len(me.vertices))), 1.0, "REPLACE")
    md = ob.modifiers.new("Armature", "ARMATURE")
    md.object = arm
    return ob


# ---------------------------------------------------------------------------------------------- malha final
def finish_mesh(body, eyes, cap_ob, mat):
    """Reduz, junta corpo + olhos + boné num objeto só (1 material) e troca o material pelo `mat` do jogo."""
    from . import traffic_kit as K
    uvname = body.data.uv_layers[0].name
    for o in (eyes, cap_ob):
        o.data.uv_layers[0].name = uvname
    K.decimate(body, TRIS - 700)
    K.decimate(eyes, 400)
    for o in (body, eyes, cap_ob):
        o.data.materials.clear()
        o.data.materials.append(mat)
    for o in list(body.modifiers):
        if o.type == "DATA_TRANSFER":
            body.modifiers.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in (body, eyes, cap_ob):
        o.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    for o in [o for o in bpy.data.objects if o.name.startswith(body.name + ".") or (o.type == "MESH" and o is not body)]:
        if o.type == "MESH" and o is not body:
            bpy.data.objects.remove(o, do_unlink=True)
    return body


# ---------------------------------------------------------------------------------------------- poses e clipes
def _q(axis, deg) -> Quaternion:
    return Quaternion(Vector(axis).normalized(), math.radians(deg))


RX, RY, RZ = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def _counter_pose(t: float, side: float) -> dict:
    """Pose de balcão: rotações (no espaço de repouso do armature) por osso, para o lado `side` (+1 = esquerdo)."""
    p = {}
    s = "Left" if side > 0 else "Right"
    p[s + "Shoulder"] = _q(RZ, -6 * side)
    p[s + "Arm"] = _q(RX, -30) @ _q(RZ, -79 * side) @ _q(RY, 10 * side)
    p[s + "ForeArm"] = _q(RY, -64 * side) @ _q(RZ, -4 * side)
    p[s + "Hand"] = _q(RZ, 12 * side) @ _q(RX, 8)
    for f in ("Index", "Middle", "Ring", "Pinky"):
        for k in (1, 2, 3):
            p[s + "Hand" + f + str(k)] = _q(RZ, -(14 + 8 * k) * side)
    p[s + "HandThumb1"] = _q(RY, -10 * side)
    return p


def _merge(*ds) -> dict:
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = (out[k] @ v) if k in out else v
    return out


def pose_idle(t: float) -> dict:
    """5 s em loop: respira (2 vezes), olha para a esquerda e volta, muda o peso de perna."""
    br = math.sin(t / 2.5 * math.tau)
    look = 0.5 - 0.5 * math.cos(t / 5.0 * math.tau)                       # 0 -> 1 -> 0
    look = look * look * (3 - 2 * look)
    d = _merge(_counter_pose(t, 1.0), _counter_pose(t, -1.0))
    d["Hips"] = _q(RY, 2.0 * math.sin(t / 5.0 * math.tau)) @ _q(RZ, 1.2 * math.sin(t / 5.0 * math.tau))
    d["Spine"] = _q(RX, 7.0 + 0.8 * br)
    d["Spine1"] = _q(RX, 4.0 + 0.8 * br)
    d["Spine2"] = _q(RX, 2.0 - 1.2 * br)
    d["Neck"] = _q(RX, -6.0 + 1.5 * look) @ _q(RY, 10.0 * look)
    d["Head"] = _q(RX, -4.0 + 5.0 * look) @ _q(RY, 14.0 * look) @ _q(RZ, -2.0 * look)
    d["LeftUpLeg"] = _q(RZ, 1.5)
    d["RightUpLeg"] = _q(RZ, -1.5)
    return d


def pose_greet(t: float) -> dict:
    """1,8 s: endireita, levanta a mão direita aberta e acena 2 vezes, volta ao balcão."""
    u = min(1.0, t / 0.45) if t < 1.35 else max(0.0, 1.0 - (t - 1.35) / 0.45)
    u = u * u * (3 - 2 * u)
    base = pose_idle(0.0)
    wave = math.sin(max(0.0, t - 0.4) / 0.42 * math.tau) * (1.0 if 0.4 < t < 1.35 else 0.0)
    up = {"RightArm": _q(RX, -20) @ _q(RZ, 35) @ _q(RY, -10),
          "RightForeArm": _q(RZ, -120) @ _q(RY, 18 * wave),
          "RightHand": _q(RX, -5) @ _q(RZ, -10)}
    for f in ("Index", "Middle", "Ring", "Pinky"):
        for k in (1, 2, 3):
            up["RightHand" + f + str(k)] = _q(RZ, 4)
    out = dict(base)
    for k, q in up.items():
        out[k] = base.get(k, Quaternion()).slerp(q, u)
    out["Spine"] = _q(RX, 7.0 * (1 - u) + 2.0 * u)
    out["Spine2"] = _q(RX, 2.0 * (1 - u)) @ _q(RY, -6.0 * u)
    out["Head"] = _q(RX, -4.0 * (1 - u) - 3 * u) @ _q(RZ, 4.0 * u * math.sin(t * 3.0))
    return out


def pose_bow(t: float) -> dict:
    """1,6 s: reverência (お辞儀) de ~30 graus, segura 0,4 s e volta."""
    if t < 0.5:
        u = t / 0.5
    elif t < 0.9:
        u = 1.0
    else:
        u = max(0.0, 1.0 - (t - 0.9) / 0.7)
    u = u * u * (3 - 2 * u)
    out = pose_idle(0.0)
    out["Hips"] = _q(RX, 10.0 * u)
    out["Spine"] = _q(RX, 7.0 + 9.0 * u)
    out["Spine1"] = _q(RX, 4.0 + 7.0 * u)
    out["Spine2"] = _q(RX, 2.0 + 4.0 * u)
    out["Neck"] = _q(RX, -6.0 + 6.0 * u)
    out["Head"] = _q(RX, -4.0 + 8.0 * u)
    return out


CLIPS = (("idle", 5.0, pose_idle), ("greet", 1.8, pose_greet), ("bow", 1.6, pose_bow))


def make_clips(arm) -> list:
    """Grava os 3 clipes (uma Action por clipe, guardada numa faixa do NLA para o glTF exportar todos)."""
    if arm.animation_data is None:
        arm.animation_data_create()
    rest = {b.name: b.matrix_local.to_3x3().to_quaternion() for b in arm.data.bones}
    acts = []
    for name, dur, fn in CLIPS:
        act = bpy.data.actions.new(name)
        arm.animation_data.action = act
        frames = int(round(dur * FPS))
        step = 2
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"
        for f in list(range(0, frames, step)) + [frames]:
            t = f / FPS
            pose = fn(t % dur if name == "idle" else min(t, dur))
            for pb in arm.pose.bones:
                key = pb.name[len(BONE):] if pb.name.startswith(BONE) else pb.name
                q = pose.get(key, Quaternion())
                r = rest[pb.name]
                pb.rotation_quaternion = r.inverted() @ q @ r
                pb.location = (0, 0, 0)
                pb.keyframe_insert("rotation_quaternion", frame=f + 1)
        acts.append(act)
        tr = arm.animation_data.nla_tracks.new()
        tr.name = name
        tr.strips.new(name, 1, act)
    arm.animation_data.action = None
    return acts


def pose_at(arm, clip: str, t: float) -> None:
    """Põe o esqueleto na pose do clipe no instante t (prévia)."""
    fn = {n: f for n, _d, f in CLIPS}[clip]
    if arm.animation_data is not None:              # o NLA (os clipes gravados) mandaria na pose
        arm.animation_data.use_nla = False
        arm.animation_data.action = None
    rest = {b.name: b.matrix_local.to_3x3().to_quaternion() for b in arm.data.bones}
    pose = fn(t)
    for pb in arm.pose.bones:
        key = pb.name[len(BONE):] if pb.name.startswith(BONE) else pb.name
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = rest[pb.name].inverted() @ pose.get(key, Quaternion()) @ rest[pb.name]
    bpy.context.view_layer.update()


def build(src_dir: str, out_dir: str):
    """Tudo: devolve (armature, malha). Grava a textura `clerk_body.jpg` em `out_dir`."""
    arm, body, eyes, lash_uv = load(src_dir)
    rest = _world(body)
    cls = classes(body)
    cap_rect = None
    if lash_uv is not None:
        lo, hi = lash_uv
        pad = 0.004
        cap_rect = ((float(lo[0]) + pad, float(lo[1]) + pad), (float(hi[0]) - pad, float(hi[1]) - pad))
    tex = paint(body, cls, rest, os.path.join(src_dir, "textures", "textures", "FuseModel_Body_Diffuse.png"), cap_rect)
    save_jpg(tex, os.path.join(out_dir, "clerk_body.jpg"))
    inflate(body, cls)
    cap_ob = cap(body, arm, rest, cap_rect or ((0.5, 0.3), (0.6, 0.4)))
    mat = bpy.data.materials.new("clerk_body")
    body = finish_mesh(body, eyes, cap_ob, mat)
    make_clips(arm)
    return arm, body
