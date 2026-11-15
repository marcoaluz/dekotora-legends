"""T-419: 4 peças da Meshy (lote 2 da T-415) viram peças do jogo.

  fb_bullbar_led     para-choque BULL-BAR cromado com LEDs âmbar (LOJA, todas as cabines)
  fb_samurai_daichi  para-choque SAMURAI (laca preta e ouro, chifres dourados): exclusivo do Daichi (boss_oyabun),
                     alternativa do fb_ryu_daichi da T-399
  rb_uroko_daichi    para-choque TRASEIRO cromado das escamas com lanternas vermelhas (lamp_tail): exclusivo do Daichi,
                     alternativa do rb_ryu_daichi
  grille_neon_renji  grade DOURADA com fundo de NEON AZUL (deco_neon, cor azul_cromo) e medalhão: exclusiva do Renji
                     (boss_suit), alternativa da grille_deco_renji

Uso (raiz do projeto; um programa por vez):
    blender -b --factory-startup -P blender/scripts/build_t419_parts.py -- --only ID[,ID...] [--no-preview]

Fonte: docs/capturas/novos/pecas_t415/lote2/<src>.glb (11-12 mil faces, só cor na imagem; NÃO vão ao Git).
Diferente da T-416 não há bake: a malha da Meshy já é leve, a UV e a imagem dela ficam (imagem reduzida para 512/1024).
Cada triângulo vira um material do jogo pela cor da imagem: cinza claro = `chrome` (cromo de verdade, matcap no jogo),
dourado = `paint_gold`, luz = `lamp_amber` / `lamp_tail` / `deco_neon`, o resto = textura `t419_<id>` sem metal.
Encaixe (medidas dos encaixes do jogo, truck/sockets/*.json):
  - para-choque da frente: fit "bumper" do FrameFit: a peça é cortada em 3 faixas (TOP fica embaixo do farol, MID estica
    ou encolhe com a altura livre de cada cabine: 0,35 m nas chatas largas a 0,89 m na chata, BOT acompanha o fundo).
    O fundo é achatado para caber nos 0,62 m na frente do nariz (o bull-bar perde as abas laterais, que entrariam na
    porta; as asas do samurai ficam mais fechadas). Altura de cada faixa por um mapa linear por partes (sem degrau).
  - traseiro: "uniform" (RearFit), topo e costas no ponto do encaixe, fundo achatado para caber na caixa (0,55 m).
  - grade: como a T-416 (fit "grille", relevo de 9 cm, medalhão no grupo CEN_: não deforma).
LOD1 (<= 4.500 triângulos, troca a 15 m) = a mesma malha reduzida (colapso) por faixa, mesma textura.
Saída: game/assets/vehicles/dekotora/accessories/meshy_t419/<id>.glb, lod/<id>_lod1.glb, <id>.json, entrada no
catalog.json, prévia previews/t419_<id>_day.png e folha docs/capturas_t419/t419_blender_<id>.png.
Determinístico: mesma entrada, mesma saída.
"""
from __future__ import annotations

import json
import math
import os
import shutil
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from accessories import t211_kit as K  # noqa: E402
from lib import mesh3d as M  # noqa: E402
from lib import t407_wheel_geo as WG  # noqa: E402
from lib import t416_meshy as T  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = "game/assets/vehicles/dekotora"
FOLDER = "accessories/meshy_t419"
SRC = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t415", "lote2")
TMP = os.path.join(ROOT, "blender", "renders", "t419", "tmp")
SHEETS = os.path.join(ROOT, "docs", "capturas_t419")
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; T-415 lote 2, encaixe T-419, 2026-11-14)"
CAPS = "pedido do Marco (T-419, 2026-11-14): peças da Meshy do lote 2; cromo de verdade, ouro do jogo, luz e neon acesos"
LOD_M = 15.0
LOD_TEX = 256                                  # textura do LOD1 (o LOD0 usa 512/1024)
ROUGH = 0.34

# classes de material
TEX, CHROME, GOLD, LAMP, NEON = 0, 1, 2, 3, 4

PARTS = {
    "fb_bullbar_led": {
        "src": "a1_para_choque_bullbar", "kind": "front", "lamp": "lamp_amber", "tex": 256, "lod_tex": 128, "tris": 8000, "lod": 3600,
        "classes": (CHROME, LAMP), "lamp_frac": 0.45, "keep_y": (-1.0, -0.08), "keep_z": (-0.235, 1.0), "depth": None,
        # faixas na altura ORIGINAL (unidades da Meshy) -> altura no jogo (m): TOP / MID / BOT
        "bands": (0.215, 0.025), "heights": (0.07, 0.25, 0.21), "target": 0.62, "back_plate": True,
        "signal": (0.40, 0.225), "width": 2.53, "boss": "", "alt_of": "",
        "name": "Para-choque bull-bar de LED", "en": "LED bull bar bumper"},
    "fb_samurai_daichi": {
        "src": "a2_para_choque_samurai", "kind": "front", "lamp": "", "tex": 512, "lod_tex": 256, "tris": 8500, "lod": 3600,
        "classes": (CHROME, GOLD), "keep_y": None, "keep_z": None, "depth": 0.50,
        # fundo por partes (y ORIGINAL -> m): o peito da armadura encosta no nariz, a parte das asas atrás dele fica rasa (4 mm)
        "ymap": [(0.021, 0.004), (0.243, 0.0)],
        "bands": (0.04, -0.12), "heights": (0.17, 0.25, 0.12), "target": 0.55, "back_plate": False,
        "signal": (0.43, 0.02), "boss": "boss_oyabun", "alt_of": "fb_ryu_daichi",
        "name": "Para-choque do samurai de ouro", "en": "Golden samurai bumper"},
    "rb_uroko_daichi": {
        "src": "b1_traseiro_escamas", "kind": "rear", "lamp": "lamp_tail", "tex": 256, "lod_tex": 128, "tris": 8000, "lod": 3600,
        "classes": (CHROME, LAMP), "keep_y": (-0.214, 1.0), "keep_z": None, "depth": 0.45, "height": 0.70,
        "width": 2.42, "back_plate": True, "boss": "boss_oyabun", "alt_of": "rb_ryu_daichi",
        "name": "Para-choque traseiro das escamas de dragão", "en": "Dragon scale rear bumper"},
    "grille_neon_renji": {
        "src": "c2_grade_neon", "kind": "grille", "lamp": "", "tex": 256, "lod_tex": 128, "tris": 8000, "lod": 3600,
        "classes": (CHROME, GOLD, NEON), "keep_y": None, "keep_z": None, "fit_w": 1.36, "fit_h": 0.86,
        "depth": 0.08, "y0": 0.03, "cen": 0.12, "boss": "boss_suit", "alt_of": "grille_deco_renji",
        "name": "Grade dourada de neon azul", "en": "Golden blue neon grille"},
}
W_NOM = 2.3                                    # largura nominal do para-choque da frente (= os da oficina)


def log(*a):
    print("[t419]", *a, flush=True)


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"only": "", "preview": True}
    i = 0
    while i < len(a):
        if a[i] == "--only":
            o["only"] = a[i + 1]
            i += 2
            continue
        if a[i] == "--no-preview":
            o["preview"] = False
        i += 1
    return o


# ---------------------------------------------------------------- geometria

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
    """Corta no plano sem apagar nada (as faixas viram objetos depois)."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, dist=1e-6)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def clean(ob) -> None:
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges[:])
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


def pwl(z: float, xs: list, ys: list) -> float:
    """Mapa linear por partes (xs crescente)."""
    if z <= xs[0]:
        return ys[0] + (z - xs[0]) * (ys[1] - ys[0]) / (xs[1] - xs[0])
    for i in range(len(xs) - 1):
        if z <= xs[i + 1]:
            return ys[i] + (z - xs[i]) * (ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i])
    return ys[-1] + (z - xs[-1]) * (ys[-1] - ys[-2]) / (xs[-1] - xs[-2])


def map_verts(me, fx, fy, fz) -> None:
    co = T.coords(me)
    out = np.column_stack([fx(co[:, 0]), fy(co[:, 1]), np.array([fz(float(z)) for z in co[:, 2]])])
    me.vertices.foreach_set("co", out.ravel())
    me.update()


def place(ob, p: dict) -> dict:
    """Gira (frente da Meshy -Y -> +Y do jogo), corta e põe no lugar/medida da peça. Devolve informações."""
    me = ob.data
    if p["keep_y"]:                              # (na altura original, antes de girar)
        a, b = p["keep_y"]
        if a > -1.0:
            bisect(ob, (0, a, 0), (0, 1, 0), True)
        if b < 1.0:
            bisect(ob, (0, b, 0), (0, 1, 0), False)
    if p["keep_z"]:
        a, b = p["keep_z"]
        if a > -1.0:
            bisect(ob, (0, 0, a), (0, 0, 1), True)
        if b < 1.0:
            bisect(ob, (0, 0, b), (0, 0, 1), False)
    co = T.coords(me)
    lo, hi = co.min(0), co.max(0)
    info = {"src_min": [round(float(x), 4) for x in lo], "src_max": [round(float(x), 4) for x in hi]}
    cx = (lo[0] + hi[0]) / 2
    kind = p["kind"]
    if kind == "front":
        # largura da malha: 2,3 m (nominal); o bull-bar 2,53 m como os da oficina (as pontas encostam nas quinas da cabine)
        s = p.get("width", W_NOM) / (hi[0] - lo[0])
        t_b, b_b = p["bands"]
        ht, hm, hb = p["heights"]
        xs = [lo[2], b_b, t_b, hi[2]]
        ys = [-(ht + hm + hb), -(ht + hm), -ht, 0.0]
        d = p["depth"] if p["depth"] else (hi[1] - lo[1]) * s
        # frente da Meshy = -Y: depois de girar, costas (hi[1]) em y = 0 e a frente (lo[1]) em +d
        fy = (lambda y: (hi[1] - y) / (hi[1] - lo[1]) * d)
        if p.get("ymap"):                        # (mapa por partes, y original crescente -> fundo)
            pts = sorted([(float(lo[1]), d)] + [(a, b) for a, b in p["ymap"]])
            yx, yy = [q[0] for q in pts], [q[1] for q in pts]
            fy = (lambda y: np.interp(y, yx, yy))
        map_verts(me, lambda x: -(x - cx) * s, fy, lambda z: pwl(z, xs, ys))
        info.update({"scale_x": round(s, 4), "depth": round(d, 4), "bands_src": [round(float(v), 4) for v in xs],
                     "bands_m": ys})
    elif kind == "rear":
        s = p["width"] / (hi[0] - lo[0])
        d, h = p["depth"], p["height"]
        # lanternas da Meshy viradas para +Y = para trás do caminhão (-Y do jogo): giro de 180 graus, costas em y = 0
        map_verts(me, lambda x: -(x - cx) * s, lambda y: -(y - lo[1]) / (hi[1] - lo[1]) * d,
                  lambda z: (z - hi[2]) / (hi[2] - lo[2]) * h)
        info.update({"scale_x": round(s, 4), "depth": d, "height": h})
    else:                                        # grade
        s = min(p["fit_w"] / (hi[0] - lo[0]), p["fit_h"] / (hi[2] - lo[2]))
        cz = (lo[2] + hi[2]) / 2
        d, y0 = p["depth"], p["y0"]
        map_verts(me, lambda x: -(x - cx) * s, lambda y: y0 + (hi[1] - y) / (hi[1] - lo[1]) * d,
                  lambda z: (z - cz) * s)
        info.update({"scale": round(s, 4), "depth": d})
    # (os 3 mapas trocam o sinal de x E de y = giro de 180 graus: a orientação das faces não muda)
    return info


# ---------------------------------------------------------------- materiais por triângulo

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
    a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    return a


BARY = [(1 / 3, 1 / 3, 1 / 3)] + [(a, b, 1 - a - b) for a in (0.08, 0.3, 0.55, 0.8) for b in (0.08, 0.3, 0.55, 0.8)
                                  if a + b <= 0.92]


def _sample_cls(hsv: np.ndarray, p: dict) -> np.ndarray:
    """Classe de cada amostra (HSV, n x 3)."""
    h, s, v = hsv[:, 0], hsv[:, 1], hsv[:, 2]
    c = np.full(len(hsv), TEX, dtype=np.int32)
    want = p["classes"]
    if CHROME in want:
        c[(s <= 0.14) & (v >= 0.55)] = CHROME
    if GOLD in want:
        c[(h >= 0.05) & (h <= 0.17) & (s >= 0.22) & (v >= 0.38)] = GOLD
    if NEON in want:
        c[(h >= 0.53) & (h <= 0.72) & (s >= 0.40) & (v >= 0.40)] = NEON
    if LAMP in want:
        if p["lamp"] == "lamp_amber":
            lit = (h >= 0.02) & (h <= 0.16) & (s >= 0.45) & (v >= 0.45)
        else:
            lit = ((h <= 0.045) | (h >= 0.94)) & (s >= 0.50) & (v >= 0.30)
        c[lit] = LAMP
    return c


def classify(me, alb: np.ndarray, p: dict) -> np.ndarray:
    """Classe por triângulo pelas amostras da imagem (UV): a de mais votos; luz só com 70% das amostras acesas (os
    triângulos grandes da Meshy têm a lanterna PINTADA num canto: sem isso a face inteira acenderia)."""
    import colorsys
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
    for i in range(n):
        cnt = np.bincount(sc[i], minlength=5)
        if cnt[LAMP] >= p.get("lamp_frac", 0.7) * len(BARY):
            cls[i] = LAMP
            continue
        cnt[LAMP] = 0
        cls[i] = int(np.argmax(cnt))
    cls = T.smooth_cls(me, cls, 2, keep=(LAMP,))
    return cls


def cen_mask(me, half: float) -> np.ndarray:
    """Triângulos das ilhas inteiras dentro de |x|,|z| <= half (medalhão da grade)."""
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.faces.ensure_lookup_table()
    seen = set()
    mask = np.zeros(len(bm.faces), dtype=bool)
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, grp = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            grp.append(g)
            for e in g.edges:
                for k in e.link_faces:
                    if k.index not in seen:
                        seen.add(k.index)
                        stack.append(k)
        pts = np.array([v.co[:] for g in grp for v in g.verts])
        if np.abs(pts[:, 0]).max() <= half and np.abs(pts[:, 2]).max() <= half:
            for g in grp:
                mask[g.index] = True
    bm.free()
    return mask


# ---------------------------------------------------------------- faixas, LOD e saída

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


def bands_of(ob, p: dict, info: dict) -> dict:
    """{grupo: objeto}. Frente: TOP/MID/BOT pelo centro do triângulo (as faixas já foram cortadas nos planos)."""
    if p["kind"] != "front":
        if p["kind"] == "grille":
            m = cen_mask(ob.data, p["cen"] * info["scale"])
            cen = separate_faces(ob, m, ob.name + "_cen")
            return {"": ob, "CEN": cen} if cen else {"": ob}
        return {"": ob}
    ys = info["bands_m"]
    mid_top, bot_top = ys[2], ys[1]
    zc = np.array([pp.center.z for pp in ob.data.polygons])
    top = separate_faces(ob, zc > mid_top, ob.name + "_top")
    zc = np.array([pp.center.z for pp in ob.data.polygons])
    bot = separate_faces(ob, zc < bot_top, ob.name + "_bot")
    out = {"MID": ob}
    if top:
        out["TOP"] = top
    if bot:
        out["BOT"] = bot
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
    """Objetos finais <pid>_<GRUPO>_<material> (o FrameFit lê TOP_/MID_/BOT_/CEN_ no nome)."""
    out = []
    for g, ob in sorted(groups.items()):
        clean(ob)
        if len(ob.data.polygons) == 0:
            continue
        for o in split_mat(ob, "tmp_"):
            mat = o.data.materials[0].name
            o.name = f"{pid}_{g}_{mat}" if g else f"{pid}_{mat}"
            o.data.name = o.name
            T.shade(o.data, 40.0)
            out.append(o)
    return out


def back_plate(m: dict, info: dict, ob_list: list):
    """Bull-bar: chapa cromada nas costas da caixa de baixo (fecha o corte das abas)."""
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()), float(co[:, 0].max())    # largura toda: as pontas encostam nas quinas da cabine
    z0, z1 = float(co[:, 2].min()) + 0.01, ys[1] - 0.004
    # (4,5 cm à frente das costas: fora da faixa que o PartSnap usa, ele mede pelo painel e pela barra de cima; embaixo
    # ficam os ganchos de reboque de fábrica, que o jogo esconde depois e deixariam a peça solta)
    o = M.box("plate", (x1 - x0, 0.012, z1 - z0), ((x0 + x1) / 2, 0.051, (z0 + z1) / 2), m["chrome"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    M.uv_world(o, tile=0.5)
    return o


def dense_x(o, step: float = 0.05) -> None:
    """Corta a caixa ao longo de x a cada `step` m (o juiz de encosto do jogo mede pelos VÉRTICES: uma caixa de 8
    vértices só "encosta" nas pontas)."""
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


def top_bar(m: dict, info: dict, ob_list: list, dense: bool = True):
    """Bull-bar: barra cromada nas costas da faixa de cima, largura toda (o nariz da cabine fica logo atrás dela)."""
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()), float(co[:, 0].max())
    z0, z1 = ys[2] + 0.006, -0.0005             # (até o topo: o nariz só encosta logo embaixo do farol)
    o = M.box("bar", (x1 - x0, 0.03, z1 - z0), ((x0 + x1) / 2, 0.015, (z0 + z1) / 2), m["chrome"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:                                    # (só o LOD0: o LOD1 não é medido)
        dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def mid_panel(m: dict, info: dict, ob_list: list, dense: bool = True):
    """Bull-bar: painel escuro (cor do chassi) nas costas da faixa do meio, entre a barra de cima e a caixa de baixo."""
    ys = info["bands_m"]
    co = np.concatenate([T.coords(o.data) for o in ob_list if "_BOT_" in o.name])
    x0, x1 = float(co[:, 0].min()) + 0.04, float(co[:, 0].max()) - 0.04
    z0, z1 = ys[1] + 0.002, ys[2] - 0.002
    o = M.box("panel", (x1 - x0, 0.010, z1 - z0), ((x0 + x1) / 2, 0.005, (z0 + z1) / 2), m["plastic"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:                                    # (só o LOD0: o LOD1 não é medido)
        dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def rear_plate(m: dict, ob_list: list, dense: bool = True):
    """Traseiro: chapa cromada nas costas (a casca da Meshy é aberta para o caminhão): encosta no fim da carga/longarinas
    (~1 cm atrás do ponto do encaixe, como o rb_ryu_daichi)."""
    co = np.concatenate([T.coords(o.data) for o in ob_list])
    x0, x1 = float(co[:, 0].min()) + 0.03, float(co[:, 0].max()) - 0.03
    o = M.box("plate", (x1 - x0, 0.010, 0.30), ((x0 + x1) / 2, -0.017, -0.155), m["chrome"], bevel=0.0, seg=1)
    M.apply_transforms([o])
    if dense:                                    # (só o LOD0: o LOD1 não é medido)
        dense_x(o)
    M.uv_world(o, tile=0.5)
    return o


def signal_points(objs: list, p: dict, info: dict, pid: str) -> list:
    """Pontos SIGNAL_L/R (a seta da frente do caminhão pisca ali) na faixa de cima, na frente da peça."""
    sx, sz_src = p["signal"]
    co = np.concatenate([T.coords(o.data) for o in objs])
    half = info["scale_x"] * sx
    xs, ys = info["bands_src"], info["bands_m"]
    z = pwl(sz_src, xs, ys)
    out = []
    for nm, x in (("SIGNAL_R", half), ("SIGNAL_L", -half)):
        sel = co[(np.abs(co[:, 0] - x) < 0.12) & (np.abs(co[:, 2] - z) < 0.06)]
        y = float(sel[:, 1].max()) + 0.012 if len(sel) else 0.2
        e = M.empty(nm, (x, y, z), size=0.1)
        e.scale = (0.11, 0.03, 0.035)
        out.append(e)
    return out


def export(path: str, objs: list) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="AUTO", export_tangents=False, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT")


def entry(pid: str, p: dict, mn, mx, tris: int, tris_lod: int, mats: list, info: dict) -> dict:
    size = mx - mn
    kind = p["kind"]
    e = {"id": pid, "name": p["name"], "category": {"front": "front", "rear": "rear", "grille": "front"}[kind],
         "model": f"res://assets/vehicles/dekotora/{FOLDER}/{pid}.glb",
         "model_lod": f"res://assets/vehicles/dekotora/{FOLDER}/lod/{pid}_lod1.glb", "lod_m": LOD_M,
         "dimensions_m": {"x": round(size.x, 3), "y": round(size.z, 3), "z": round(size.y, 3)},
         "bounds_godot": [[round(mn.x, 3), round(mn.z, 3), round(-mx.y, 3)], [round(mx.x, 3), round(mx.z, 3), round(-mn.y, 3)]],
         "triangles": tris, "triangles_lod": tris_lod,
         "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
         "materials_available": {}, "customizable": None,
         "preview": f"res://assets/vehicles/dekotora/previews/t419_{pid}_day.png", "license": LICENSE, "fit_warnings": [],
         "tier": "oficina", "style": "deco", "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0,
         "stack": None, "rare": bool(p["boss"]), "meshy": {"source": p["src"], "place": info}}
    e["default_color"] = {"fb_bullbar_led": "cromo_ciano", "fb_samurai_daichi": "preto_vermelho",
                          "rb_uroko_daichi": "preto_vermelho", "grille_neon_renji": "azul_cromo"}[pid]
    if p["boss"]:
        e["boss_t419"] = p["boss"]
        e["alt_of"] = p["alt_of"]
    if kind == "front":
        ht, hm, hb = p["heights"]
        e.update({"mount_point": "SOCKET_front_bumper", "mount_point_left": None, "mirror_for_left": False,
                  "socket": "front_bumper", "fit": "bumper", "nominal_w": W_NOM,
                  "vfit": {"top": ht, "mid": hm, "bot": hb, "target": p["target"]}, "broken_tilt": [2.0, 4.0]})
    elif kind == "rear":
        e.update({"mount_point": "SOCKET_rear_bumper", "mount_point_left": None, "mirror_for_left": False,
                  "socket": "rear_bumper", "fit": "uniform", "nominal_w": p["width"]})
    else:
        e.update({"mount_point": "SOCKET_grille", "mount_point_left": None, "mirror_for_left": False, "socket": "grille",
                  "fit": "grille", "nominal": [1.3, 0.8, 0.09], "nominal_w": 1.3, "broken_tilt": [2.0, 5.0]})
    return e


def write_catalog(e: dict) -> None:
    path = os.path.join(ROOT, OUT, "catalog.json")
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
    log("catálogo:", e["id"], len(acc), "peças")


VIEW = {"front": [(330, 14, 4.6), (0, 4, 4.2)], "rear": [(150, 14, 4.6), (180, 4, 4.2)],
        "grille": [(335, 10, 2.6), (0, 2, 2.4)]}


def previews(pid: str, kind: str, show: list, hide: list, m: dict, tag_lod: bool = False) -> list:
    from lib.part_preview import setup_render, set_night, shoot
    co, lights = setup_render((480, 360))
    for o in hide:
        o.hide_render = True
    for o in show:
        o.hide_render = False
    mn, mx = M.bounds([o for o in show if o.type == "MESH"])
    paths = []
    views = VIEW[kind][:1] if tag_lod else VIEW[kind]
    for vi, (az, el, dist) in enumerate(views):
        for tag, night in (("dia", False), ("noite", True)):
            set_night(lights, night)
            if vi == 0 and not night and not tag_lod:
                path = os.path.join(ROOT, OUT, "previews", f"t419_{pid}_day.png")
            else:
                path = os.path.join(TMP, f"prev_{pid}_{'lod1_' if tag_lod else ''}{vi}_{tag}.png")
            shoot(co, (mn + mx) / 2, az, el, dist, os.path.abspath(path))
            paths.append(os.path.abspath(path))
    set_night(lights, False)
    return paths


def convert(pid: str, p: dict, o: dict) -> None:
    tmp = os.path.join(TMP, pid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    ob = WG.import_glb(os.path.join(SRC, p["src"] + ".glb"))
    ob.name = pid
    src_img = None
    for mt in ob.data.materials:
        for n in mt.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image is not None:
                src_img = n.image
    n_src = T.tri_count(ob.data)
    bm = bmesh.new()                             # solda (a Meshy separa os vértices pela UV: o loop guarda a UV)
    bm.from_mesh(ob.data)
    co = T.coords(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=float((co.max(0) - co.min(0)).max()) * 2e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    info = place(ob, p)
    if p["kind"] == "front":                     # cortes das faixas (sem degrau quando o MID estica)
        ys = info["bands_m"]
        for z in (ys[1], ys[2]):
            split_plane(ob, (0, 0, z), (0, 0, 1))
    clean(ob)
    alb = downsized(src_img, p["tex"], os.path.join(tmp, f"t419_{pid}_albedo.jpg"))
    m = {"chrome": K._mat("chrome", "#e6ebf2", 1.0, 0.07), "gold": K._mat("paint_gold", "#f0b83a", 1.0, 0.22),
         "lamp_amber": K._mat("lamp_amber", "#ffb347", 0.0, 0.35, 2.5),
         "lamp_tail": K._mat("lamp_tail", "#ff2a2a", 0.0, 0.4, 2.5),
         "neon": K._mat("deco_neon", "#2f7bff", 0.0, 0.5, 2.0), "plastic": K._mat("plastic", "#121214", 0.0, 0.55)}
    tex = T.textured_material(f"t419_{pid}", alb, None, ROUGH)
    px = image_px(src_img)
    tex.diffuse_color = (*[float(x) for x in px[..., :3].reshape(-1, 3).mean(0) ** 2.2], 1.0)
    cls = classify(ob.data, px, p)
    lamp_mat = m[p["lamp"]] if p["lamp"] else m["chrome"]
    mats = [tex, m["chrome"], m["gold"], lamp_mat, m["neon"]]
    me = ob.data
    me.materials.clear()
    for mt in mats:
        me.materials.append(mt)
    me.polygons.foreach_set("material_index", cls.astype(np.int32))
    me.update()
    counts = {mats[k].name: int((cls == k).sum()) for k in sorted(set(int(c) for c in cls))}
    log(pid, "classes:", json.dumps(counts))
    # LOD0 (reduz um pouco se passar do teto) e LOD1, por faixa (o colapso não sai do plano do corte)
    n0 = T.tri_count(me)
    groups0 = bands_of(ob, p, info)
    lod_groups = {}
    for g, gob in groups0.items():
        c = gob.copy()
        c.data = gob.data.copy()
        c.name = gob.name + "_l1"
        bpy.context.scene.collection.objects.link(c)
        lod_groups[g] = c
        decimate(gob, min(1.0, p["tris"] / n0))
        decimate(c, p["lod"] / n0)
    objs0 = by_material(groups0, pid)
    objs1 = by_material(lod_groups, pid + "_lod1")
    alb1 = downsized(src_img, p.get("lod_tex", LOD_TEX), os.path.join(tmp, f"t419_{pid}_lod1_albedo.jpg"))   # LOD1: textura própria pequena
    tex1 = T.textured_material(f"t419_{pid}_lod1", alb1, None, ROUGH)
    tex1.diffuse_color = tex.diffuse_color
    for x in objs1:
        if x.data.materials[0] == tex:
            x.data.materials[0] = tex1
            x.name = x.name.replace(tex.name, tex1.name)
            x.data.name = x.name
    extra = []
    if p.get("back_plate"):
        for objs, pre in ((objs0, pid), (objs1, pid + "_lod1")):
            lod0 = objs is objs0
            bp = back_plate(m, info, objs) if p["kind"] == "front" else rear_plate(m, objs, lod0)
            bp.name = f"{pre}_BOT_chrome_plate" if p["kind"] == "front" else f"{pre}_chrome_plate"
            if p["kind"] == "front":             # barra de fixação na faixa de cima + painel escuro no meio (a peça
                tb = top_bar(m, info, objs, lod0)  # encosta no nariz em qualquer altura, como os da oficina)
                tb.name = f"{pre}_TOP_chrome_plate"
                objs.append(tb)
                mp = mid_panel(m, info, objs, lod0)
                mp.name = f"{pre}_MID_plastic"
                objs.append(mp)
            objs.append(bp)
    if p["kind"] == "front":
        extra = signal_points(objs0, p, info, pid)
    for objs, pre in ((objs0, pid), (objs1, pid + "_lod1")):   # juntar o que ficou com o mesmo grupo e material
        groups = {}
        for ob2 in objs:
            key = ob2.name.replace("_plate", "")
            groups.setdefault(key, []).append(ob2)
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
        objs[:] = merged
    root0 = bpy.data.objects.new(pid, None)
    bpy.context.scene.collection.objects.link(root0)
    root1 = bpy.data.objects.new(pid + "_lod1", None)
    bpy.context.scene.collection.objects.link(root1)
    for x in objs0 + extra:
        x.parent = root0
    for x in objs1:
        x.parent = root1
    mn, mx = M.bounds(objs0)
    tris0, tris1 = M.count_tris(objs0), M.count_tris(objs1)
    used = sorted({s.material.name for ob2 in objs0 for s in ob2.material_slots if s.material})
    out = os.path.join(ROOT, OUT, FOLDER, pid + ".glb")
    export(out, [root0] + objs0 + extra)
    lp = os.path.join(ROOT, OUT, FOLDER, "lod", pid + "_lod1.glb")
    export(lp, [root1] + objs1)
    write_catalog(entry(pid, p, mn, mx, tris0, tris1, used, info))
    meta = {"id": pid, "task": "T-419", "source": p["src"], "source_tris": n_src, "tris": tris0, "lod1_tris": tris1,
            "material_tris": counts, "place": info, "lod_m": LOD_M, "textures": {"albedo": p["tex"], "lod1_albedo": p.get("lod_tex", LOD_TEX)},
            "glb_bytes": os.path.getsize(out), "lod1_glb_bytes": os.path.getsize(lp), "license": LICENSE}
    with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=2, sort_keys=True)
        fh.write("\n")
    log(pid, "LOD0 %d tri, LOD1 %d tri, tam %.3f x %.3f x %.3f m (x, fundo, altura)" % (
        tris0, tris1, (mx - mn).x, (mx - mn).y, (mx - mn).z))
    if o["preview"]:
        p0 = previews(pid, p["kind"], objs0, objs1, m)
        p1 = previews(pid, p["kind"], objs1, objs0, m, tag_lod=True)
        from lib import preview as P
        os.makedirs(SHEETS, exist_ok=True)
        sheet = os.path.join(SHEETS, f"t419_blender_{pid}.png")
        P.contact_sheet(p0 + p1, sheet, cols=2)
        log("folha:", sheet)
    log("OK", pid)


def main() -> None:
    o = args()
    ids = [s for s in o["only"].split(",") if s]
    if not ids or any(i not in PARTS for i in ids):
        raise SystemExit("ERRO: use --only com ids destes: " + ", ".join(PARTS))
    for pid in ids:
        convert(pid, PARTS[pid], o)


main()
