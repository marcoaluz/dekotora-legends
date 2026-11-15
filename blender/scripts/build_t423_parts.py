"""T-423: as peças externas da Meshy da T-390 (aro, escapamento, grade, para-choque) viram peças da LOJA.

Uso (raiz do projeto; um programa por vez; o aro pesa: 1 por processo):
    blender -b --factory-startup -P blender/scripts/build_t423_parts.py -- --only ID[,ID] [--no-preview] [--no-glb]

  wheel_spike_chrome   aro: pipeline da T-407 (build_t407_wheels.convert) sobre o FBX original (bake da malha alta),
                       raio 0,345 m, costas na face do pneu, LOD1 aba + disco
  stack_shield_chrome  escapamento (fit "stack"): sem o cotovelo em J nem as orelhas; o tubo liso de baixo estica até
                       2,85 m (a proteção furada e a ponta não deformam)
  grille_crest_chrome  grade (fit "grille"): sem a tampa de cima e a caixa de trás, relevo achatado para 9 cm
  fb_fog_chrome        para-choque (fit "bumper"): sem as asas que iam 1 m para trás (0,59 m de fundo), faixas
                       TOP/MID/BOT e pontos SIGNAL_L/R
As 3 últimas usam as funções da T-419 (build_t419_parts.py, carregado SEM rodar o main dele): malha e UV da T-390
ficam, cada triângulo vira chrome / lamp_amber / textura t423_<id> pela cor e pelo METAL gravados (detalhe pintado,
com muita variação dentro do triângulo, continua textura). LOD1 = colapso da mesma malha.
Saída: game/assets/vehicles/dekotora/accessories/meshy_t423/<id>.glb, lod/<id>_lod1.glb, <id>.json (medidas no eixo do
Godot) e previews/t423_<id>_day.png; folha docs/capturas/novos/pecas_t423/blender_<id>.png. Catálogo, .tres e textos:
tools/gen_t423_data.py. Determinístico.
"""
from __future__ import annotations

import colorsys
import json
import os
import shutil
import sys
import types

import bmesh
import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from accessories import t211_kit as K  # noqa: E402
from lib import mesh3d as M  # noqa: E402
from lib import t390_meshy_mat as MAT  # noqa: E402
from lib import t407_wheel_geo as WG  # noqa: E402
from lib import t416_meshy as T  # noqa: E402
from lib import t423_parts_table as TAB  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = "game/assets/vehicles/dekotora"
FOLDER = "accessories/meshy_t423"
SRC390 = os.path.join(ROOT, OUT, "accessories", "meshy")
TMP = os.path.join(ROOT, "blender", "renders", "t423", "tmp")
SHEETS = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t423")
ROUGH = 0.34
TEX, CHROME, GOLD, LAMP = 0, 1, 2, 3
_FIND_MAPS = MAT.find_maps                      # (o convert da T-407 troca MAT.find_maps)


def log(*a):
    print("[t423]", *a, flush=True)


def load_script(name: str):
    """Carrega um build_*.py sem rodar o main() do fim (ele roda tudo ao ser importado)."""
    path = os.path.join(HERE, name + ".py")
    with open(path, encoding="utf-8") as fh:
        src = fh.read().rstrip()
    if not src.endswith("\nmain()"):
        raise SystemExit("ERRO: %s não termina em main()" % name)
    mod = types.ModuleType(name)
    mod.__file__ = path
    exec(compile(src[:-len("main()")], path, "exec"), mod.__dict__)
    return mod


B19 = load_script("build_t419_parts")


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"only": "", "preview": True, "glb": True}
    i = 0
    while i < len(a):
        if a[i] == "--only":
            o["only"] = a[i + 1]
            i += 2
            continue
        o["preview"] = o["preview"] and a[i] != "--no-preview"
        o["glb"] = o["glb"] and a[i] != "--no-glb"
        i += 1
    return o


def r4(v) -> list:
    return [round(float(x), 4) for x in v]


def godot_box(objs) -> tuple:
    """(min, max) no eixo do Godot (Blender x, z, -y)."""
    mn, mx = M.bounds([o for o in objs if o.type == "MESH"])
    return [mn.x, mn.z, -mx.y], [mx.x, mx.z, -mn.y]


# ---------------------------------------------------------------- aro (T-407)

def _import_any(path: str):
    """O convert da T-407 abre <pasta>/model.glb; aqui a pasta tem o FBX original da Meshy."""
    fbx = os.path.join(os.path.dirname(path), "Meshy_AI_model.fbx")
    if os.path.exists(path) or not os.path.exists(fbx):
        return _ORIG_IMPORT(path)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=fbx)
    meshes = [x for x in bpy.context.scene.objects if x.type == "MESH"]
    for x in meshes:
        x.data.transform(x.matrix_world)
        x.matrix_world.identity()
        x.parent = None
    for x in list(bpy.context.scene.objects):
        if x.type != "MESH":
            bpy.data.objects.remove(x, do_unlink=True)
    if len(meshes) > 1:
        with bpy.context.temp_override(active_object=meshes[0], selected_editable_objects=meshes):
            bpy.ops.object.join()
    return meshes[0]


_ORIG_IMPORT = WG.import_glb


def convert_rim(pid: str, p: dict, o: dict) -> None:
    B7 = load_script("build_t407_wheels")
    B7.DIR = OUT + "/" + FOLDER
    B7.TMP = TMP
    B7.LICENSE = TAB.LICENSE
    B7._maps = _FIND_MAPS                        # nomes dos mapas do download da Meshy (FBX), não os da API
    WG.import_glb = _import_any
    w = dict(B7.DEFAULTS)
    w.update(p["rim"])
    w.update({"id": pid, "src": os.path.join(ROOT, p["src_dir"]), "use": p["desc_pt"], "notes": "T-423"})
    info = B7.convert(w, {"src": "", "sheet": SHEETS if o["preview"] else "", "glb": o["glb"]})
    WG.import_glb = _ORIG_IMPORT
    if o["glb"]:
        js = os.path.join(ROOT, OUT, FOLDER, pid + ".json")
        info.update({"task": "T-423", "source_folder": p["src_dir"], "source_name": p["src_name"],
                     "kind": "rim", "lod1_glb": "lod/%s_lod1.glb" % pid})
        with open(js, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(info, fh, ensure_ascii=False, indent=2, sort_keys=True)
            fh.write("\n")
    if o["preview"]:
        low = bpy.data.objects.get("M_" + pid)
        lod = bpy.data.objects.get("M_" + pid + "_lod1")
        if low is not None:
            if lod is not None:
                lod.hide_render = True
            preview(pid, [low], [(70, 12, 1.9)])


# ---------------------------------------------------------------- forma (T-390 -> lugar da peça)

def images_of(ob) -> tuple:
    alb = orm = None
    for mt in ob.data.materials:
        for n in mt.node_tree.nodes:
            if n.type != "TEX_IMAGE" or n.image is None:
                continue
            for lk in n.outputs["Color"].links:
                if lk.to_socket.name == "Base Color":
                    alb = n.image
                elif lk.to_node.type in ("SEPARATE_COLOR", "SEPARATE_RGB"):
                    orm = n.image
    return alb, orm


def drop_faces_where(ob, pred) -> int:
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    kill = [f for f in bm.faces if pred(f)]
    if kill:
        bmesh.ops.delete(bm, geom=kill, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()
    return len(kill)


def shape(ob, p: dict) -> dict:
    """Corta e põe na medida. Entrada no eixo da T-390 (Blender: frente +Y, cima +Z). Saída: frente +Y."""
    me = ob.data
    kind = p["kind"]
    info: dict = {}
    if kind == "stack":
        B19.bisect(ob, (0, 0, p["z_cut"]), (0, 0, 1), True)
        n = 0
        for z0, z1 in p["drop_brackets"]:
            # (por vértice: a face que liga a orelha à proteção também sai, senão sobra um espinho)
            n += drop_faces_where(ob, lambda f, a=z0, b=z1: a < f.calc_center_median().z < b and any(
                v.co.x > p["bracket_x"] or v.co.y < p["bracket_y"] for v in f.verts))
        co = T.coords(me)
        ring = co[co[:, 2] < p["z_cut"] + 0.02]
        cx, cy = (ring[:, 0].min() + ring[:, 0].max()) / 2, (ring[:, 1].min() + ring[:, 1].max()) / 2
        top = float(co[:, 2].max())
        ext = p["height"] - (top - p["z_ext"])
        xs, ys = [p["z_cut"], p["z_ext"], top], [0.0, ext, p["height"]]
        B19.map_verts(me, lambda x: x - cx, lambda y: y - cy, lambda z: B19.pwl(z, xs, ys))
        info.update({"axis_src": r4([cx, cy]), "brackets_faces": n, "stretch": [p["z_cut"], p["z_ext"], round(ext, 4)],
                     "tex_band_m": [round(B19.pwl(z, xs, ys), 4) for z in p["tex_band"]]})
        return info
    if kind == "grille":
        B19.bisect(ob, (0, 0, p["z_top"]), (0, 0, 1), False)
        B19.bisect(ob, (0, p["y_cut"], 0), (0, 1, 0), True)
        co = T.coords(me)
        lo, hi = co.min(0), co.max(0)
        s = min(p["fit_w"] / (hi[0] - lo[0]), p["fit_h"] / (hi[2] - lo[2]))
        cx, cz = (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2
        yx = [a for a, _ in p["y_map"]]
        yy = [p["y0"] + b for _, b in p["y_map"]]
        B19.map_verts(me, lambda x: (x - cx) * s, lambda y: np.interp(y, yx, yy), lambda z: (z - cz) * s)
        info.update({"scale": round(s, 4), "depth": p["y_map"][-1][1], "src_min": r4(lo), "src_max": r4(hi)})
        return info
    # para-choque da frente
    B19.bisect(ob, (0, p["y_cut"], 0), (0, 1, 0), True)
    co = T.coords(me)
    if p.get("plate_flat"):                     # nicho da placa no meio vira chapa lisa (a placa comprada encosta nela;
        xh, z0, z1 = p["plate_flat"]            # com o nicho, a moldura entrava 2 cm na borda dele na americana)
        mid = (co[:, 0].min() + co[:, 0].max()) / 2
        m = (np.abs(co[:, 0] - mid) < xh) & (co[:, 2] > z0) & (co[:, 2] < z1)
        yf = float(np.percentile(co[m, 1], 95))
        co[m, 1] = np.maximum(co[m, 1], yf)
        me.vertices.foreach_set("co", co.ravel())
        me.update()
        info["plate_flat_y"] = round(yf, 4)
    lo, hi = co.min(0), co.max(0)
    s = p["width"] / (hi[0] - lo[0])
    cx = (lo[0] + hi[0]) / 2
    t_b, b_b = p["bands"]
    ht, hm, hb = p["heights"]
    xs = [float(lo[2]), b_b, t_b, float(hi[2])]
    ys = [-(ht + hm + hb), -(ht + hm), -ht, 0.0]
    d = (hi[1] - lo[1]) * s
    B19.map_verts(me, lambda x: (x - cx) * s, lambda y: (y - lo[1]) * s, lambda z: B19.pwl(z, xs, ys))
    info.update({"scale_x": round(s, 4), "depth": round(float(d), 4), "bands_src": [round(v, 4) for v in xs],
                 "bands_m": ys, "src_min": r4(lo), "src_max": r4(hi)})
    return info


# ---------------------------------------------------------------- material por triângulo

def classify(me, alb: np.ndarray, orm, p: dict) -> np.ndarray:
    """Por amostra (UV): luz (âmbar/amarelo saturado), cromo (metal gravado alto e cor neutra) ou textura. Cromo só
    em triângulo liso (pouca variação de brilho entre as amostras: furos, telas e entalhes continuam textura)."""
    hh, ww = alb.shape[:2]
    uv = me.uv_layers.active.data
    n, k = len(me.polygons), len(B19.BARY)
    rgb = np.zeros((n, k, 3), dtype=np.float32)
    met = np.zeros((n, k), dtype=np.float32)
    for poly in me.polygons:
        ls = list(poly.loop_indices)[:3]
        a, b, c = (np.array(uv[i].uv[:]) for i in ls)
        for j, (u, v, t) in enumerate(B19.BARY):
            q = a * u + b * v + c * t
            x = min(ww - 1, max(0, int(q[0] * ww)))
            y = min(hh - 1, max(0, int(q[1] * hh)))
            rgb[poly.index, j] = alb[y, x, :3]
            if orm is not None:
                oh, ow = orm.shape[:2]
                met[poly.index, j] = orm[min(oh - 1, max(0, int(q[1] * oh))), min(ow - 1, max(0, int(q[0] * ow))), 2]
    hsv = np.array([colorsys.rgb_to_hsv(*map(float, x)) for x in rgb.reshape(-1, 3)], dtype=np.float32).reshape(n, k, 3)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    sc = np.full((n, k), TEX, dtype=np.int32)
    if "chrome" in p["classes"]:
        sc[(met >= p.get("metal_min", 0.45)) & (s <= 0.25) & (v >= 0.30)] = CHROME
    if "lamp" in p["classes"]:
        sc[(h >= 0.02) & (h <= 0.18) & (s >= 0.45) & (v >= 0.45)] = LAMP
    smooth = v.std(1) <= p.get("chrome_std", 0.09)
    cls = np.zeros(n, dtype=np.int32)
    for i in range(n):
        cnt = np.bincount(sc[i], minlength=4)
        if cnt[LAMP] >= p.get("lamp_frac", 0.7) * k:
            cls[i] = LAMP
            continue
        cnt[LAMP] = 0
        cls[i] = int(np.argmax(cnt))
        if cls[i] == CHROME and not smooth[i]:
            cls[i] = TEX
    cls = T.smooth_cls(me, cls, 2, keep=(LAMP,))
    if p["kind"] == "stack":                     # tubo esticado: a textura esticaria em riscos; vira cromo liso
        zc = np.array([pp.center.z for pp in me.polygons])
        cls[zc < p["_ext"]] = CHROME
        a, b = p["_tex_band"]
        cls[(zc > a) & (zc < b)] = TEX
    return cls


# ---------------------------------------------------------------- saída

def merge_into(objs: list, names: dict) -> list:
    """Junta cada objeto novo (`names`: objeto -> nome) ao objeto de mesmo grupo e material, se já existir."""
    by = {o.name: o for o in objs if o not in names}
    out = [o for o in objs if o not in names]
    for o, nm in names.items():
        tgt = by.get(nm)
        if tgt is None:
            o.name = nm
            o.data.name = nm
            out.append(o)
            by[nm] = o
            continue
        bpy.ops.object.select_all(action="DESELECT")
        o.select_set(True)
        tgt.select_set(True)
        bpy.context.view_layer.objects.active = tgt
        bpy.ops.object.join()
        tgt.name = nm
        tgt.data.name = nm
    return out


def preview(pid: str, objs: list, views: list) -> list:
    from lib.part_preview import setup_render, set_night, shoot
    co, lights = setup_render((480, 360))
    mn, mx = M.bounds(objs)
    c = (mn + mx) / 2
    paths = []
    for vi, (az, el, dist) in enumerate(views):
        for tag, night in (("dia", False), ("noite", True)):
            set_night(lights, night)
            if vi == 0 and not night:
                path = os.path.join(ROOT, OUT, "previews", "t423_%s_day.png" % pid)
            else:
                path = os.path.join(TMP, "prev_%s_%d_%s.png" % (pid, vi, tag))
            shoot(co, c, az, el, dist, os.path.abspath(path))
            paths.append(os.path.abspath(path))
    set_night(lights, False)
    return paths


VIEWS = {"front": [(330, 14, 4.4), (0, 4, 4.0), (90, 6, 3.2)], "grille": [(335, 10, 2.6), (0, 2, 2.4), (80, 8, 1.8)],
         "stack": [(60, 8, 6.0), (0, 4, 5.4), (90, 4, 5.4)]}


def convert_meshy(pid: str, p: dict, o: dict) -> None:
    tmp = os.path.join(TMP, pid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    ob = WG.import_glb(os.path.join(SRC390, p["src"] + ".glb"))
    ob.name = pid
    alb_img, orm_img = images_of(ob)
    n_src = T.tri_count(ob.data)
    bm = bmesh.new()                             # solda (a T-390 separa os vértices na costura da UV)
    bm.from_mesh(ob.data)
    co = T.coords(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=float((co.max(0) - co.min(0)).max()) * 2e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    info = shape(ob, p)
    if p["kind"] == "front":
        for z in (info["bands_m"][1], info["bands_m"][2]):
            B19.split_plane(ob, (0, 0, z), (0, 0, 1))
    if p["kind"] == "stack":
        p = dict(p, _ext=info["stretch"][2], _tex_band=info["tex_band_m"])
    B19.clean(ob)
    alb = B19.downsized(alb_img, p["tex"], os.path.join(tmp, "t423_%s_albedo.jpg" % pid))
    px = B19.image_px(alb_img)
    orm = B19.image_px(orm_img) if orm_img is not None else None
    m = {"chrome": K._mat("chrome", "#e6ebf2", 1.0, 0.07), "gold": K._mat("paint_gold", "#f0b83a", 1.0, 0.22),
         "lamp_amber": K._mat("lamp_amber", "#ffb347", 0.0, 0.35, 2.5)}
    tex = T.textured_material("t423_" + pid, alb, None, ROUGH)
    tex.diffuse_color = (*[float(x) for x in px[..., :3].reshape(-1, 3).mean(0) ** 2.2], 1.0)
    cls = classify(ob.data, px, orm, p)
    mats = [tex, m["chrome"], m["gold"], m.get(p.get("lamp", ""), m["chrome"])]
    me = ob.data
    me.materials.clear()
    for mt in mats:
        me.materials.append(mt)
    me.polygons.foreach_set("material_index", cls.astype(np.int32))
    me.update()
    counts = {mats[c].name: int((cls == c).sum()) for c in sorted(set(int(c) for c in cls))}
    log(pid, "classes:", json.dumps(counts), "info", json.dumps(info))
    n0 = T.tri_count(me)
    pb = dict(p) if p["kind"] != "stack" else dict(p, kind="other")
    groups0 = B19.bands_of(ob, pb, info)
    lod_groups = {}
    for g, gob in groups0.items():
        if p["lod"]:
            c = gob.copy()
            c.data = gob.data.copy()
            c.name = gob.name + "_l1"
            bpy.context.scene.collection.objects.link(c)
            lod_groups[g] = c
            B19.decimate(c, p["lod"] / n0)
        B19.decimate(gob, min(1.0, p["tris"] / n0))
    objs0 = B19.by_material(groups0, pid)
    objs1 = B19.by_material(lod_groups, pid + "_lod1") if lod_groups else []
    alb1 = B19.downsized(alb_img, p["lod_tex"], os.path.join(tmp, "t423_%s_lod1_albedo.jpg" % pid))
    tex1 = T.textured_material("t423_%s_lod1" % pid, alb1, None, ROUGH)
    tex1.diffuse_color = tex.diffuse_color
    for x in objs1:
        if x.data.materials[0] == tex:
            x.data.materials[0] = tex1
            x.name = x.name.replace(tex.name, tex1.name)
            x.data.name = x.name
    extra = []
    if p["kind"] == "front":
        # barra de fixação (TOP, cromo) e painel escuro (MID) nas costas, largura toda, com vértices ao longo de x: o
        # miolo da Meshy fica 7 a 25 cm à frente das pontas das asas e, nas cabines de nariz redondo (JAC, curta,
        # Canter), o PartSnap não achava onde encostar (ficava solto 4-5 cm). Igual ao bull-bar da T-419.
        mm = {"chrome": m["chrome"], "plastic": K._mat("plastic", "#121214", 0.0, 0.55)}
        for objs, pre, dense in ((objs0, pid, True), (objs1, pid + "_lod1", False)):
            if not objs:
                continue
            tb = B19.top_bar(mm, info, objs, dense)
            mp = B19.mid_panel(mm, info, objs, dense)
            objs[:] = merge_into(objs + [tb, mp], {tb: "%s_TOP_chrome" % pre, mp: "%s_MID_plastic" % pre})
        extra = B19.signal_points(objs0, p, info, pid)
    root0 = bpy.data.objects.new(pid, None)
    root1 = bpy.data.objects.new(pid + "_lod1", None)
    for r in (root0, root1):
        bpy.context.scene.collection.objects.link(r)
    for x in objs0 + extra:
        x.parent = root0
    for x in objs1:
        x.parent = root1
    tris0, tris1 = M.count_tris(objs0), (M.count_tris(objs1) if objs1 else 0)
    gmin, gmax = godot_box(objs0)
    used = sorted({s.material.name for x in objs0 for s in x.material_slots if s.material})
    used1 = sorted({s.material.name for x in objs1 for s in x.material_slots if s.material})
    meta = {"id": pid, "task": "T-423", "kind": p["kind"], "source": p["src"], "source_tris": n_src, "tris": tris0,
            "lod1_tris": tris1, "material_tris": counts, "place": info, "aabb_min": r4(gmin), "aabb_max": r4(gmax),
            "materials": used, "lod1_materials": used1, "textures": {"albedo": p["tex"], "lod1_albedo": p["lod_tex"]},
            "license": TAB.LICENSE, "axes": "Godot: +Y para cima, frente -Z, direita +X; metros"}
    if o["glb"]:
        out = os.path.join(ROOT, OUT, FOLDER, pid + ".glb")
        B19.export(out, [root0] + objs0 + extra)
        meta["glb_bytes"] = os.path.getsize(out)
        if objs1:
            lp = os.path.join(ROOT, OUT, FOLDER, "lod", pid + "_lod1.glb")
            B19.export(lp, [root1] + objs1)
            meta["lod1_glb_bytes"] = os.path.getsize(lp)
        with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
            json.dump(meta, fh, ensure_ascii=False, indent=2, sort_keys=True)
            fh.write("\n")
    log(pid, "LOD0 %d tri, LOD1 %d tri, caixa Godot %s .. %s" % (tris0, tris1, r4(gmin), r4(gmax)))
    if o["preview"]:
        for x in objs1:
            x.hide_render = True
        p0 = preview(pid, objs0, VIEWS[p["kind"]])
        for x in objs1:
            x.hide_render = False
        p1 = []
        if objs1:
            for x in objs0 + extra:
                x.hide_render = True
            p1 = preview(pid + "_lod1", objs1, VIEWS[p["kind"]][:1])
            os.remove(p1[0])                     # (a prévia do catálogo é só a do LOD0)
        from lib import preview as P
        os.makedirs(SHEETS, exist_ok=True)
        sheet = os.path.join(SHEETS, "blender_%s.png" % pid)
        P.contact_sheet(p0 + p1[1:], sheet, cols=2)
        log("folha:", sheet)
    log("OK", pid)


def main() -> None:
    o = args()
    ids = [s for s in o["only"].split(",") if s]
    if not ids or any(i not in TAB.PARTS for i in ids):
        raise SystemExit("ERRO: use --only com ids destes: " + ", ".join(TAB.ORDER))
    if len(ids) > 3 or ("wheel_spike_chrome" in ids and len(ids) > 1):
        raise SystemExit("ERRO: no máximo 3 peças por processo, e o aro sozinho (memória do PC)")
    for pid in ids:
        p = TAB.PARTS[pid]
        bpy.ops.wm.read_factory_settings(use_empty=True)
        (convert_rim if p["kind"] == "rim" else convert_meshy)(pid, p, o)


if __name__ == "__main__":
    main()
