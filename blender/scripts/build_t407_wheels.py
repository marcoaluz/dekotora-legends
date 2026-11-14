"""T-407 (lote 1 da parte 4 do 23F): 6 rodas novas geradas na Meshy (texto -> 3D) convertidas para peças de roda do jogo.

Uso (raiz do projeto; NO MÁXIMO 3 rodas por processo, um programa por vez: o PC tem pouca memória):
    blender -b --factory-startup -P blender/scripts/build_t407_wheels.py -- [--only id1,id2,id3] [--sheet PASTA_ABS]
        [--no-glb] [--src PASTA]
  --src    pasta de trabalho com os downloads da Meshy (padrão docs/Referencias/Meshy lote1, fora do Git)
  --only   só estas rodas (ids da tabela WHEELS)
  --sheet  grava a linha de conferência de cada roda (<id>.png) nesta pasta
  --no-glb não grava .glb/.json (só mede e faz a folha)

Para cada roda (sempre a versão refinada, com textura):
  1. importa o model.glb, junta as malhas e acha o eixo da roda (PCA: a direção de menor variação);
  2. vira a face de ver para +X do Blender (= +X do Godot = para fora no lado direito; o jogo espelha na esquerda):
     a face é o lado em que o miolo (cubo, porcas) sobressai mais do disco; a tabela pode forçar (`flip`);
  3. escala pelo raio de fora (`r`, metros) e centra no eixo;
  4. corta o tambor de trás (o que fica dentro do pneu: atrás do disco do miolo) e achata o resto no eixo até `depth`
     (a roda do jogo é só a face; o pneu é do caminhão). Costas em x = `x0` (encosta na face do pneu);
  5. reduz (colapso) para o LOD0 (`tris`) e o LOD1 (`lod`), UV nova, grava cor/rugosidade-metal/normal da malha
     original na leve (bake, lib/t390_meshy_mat.py; a emissão da Meshy é descartada);
  6. divide os triângulos em materiais pela textura gravada (código, determinístico):
       chrome      metal alto e cor neutra clara -> o jogo troca pelo cromo de matcap (ChromeMatcap)
       paint_gold  metal alto e cor amarela       -> dourado de matcap
       lamp_<cor>  só a roda neon: a MÁSCARA DE LUZ é feita aqui (cor saturada da faixa `neon_hue` na textura gravada);
                   o jogo acende (LightPatterns: noite, modo das luzes); nada da emissão da Meshy
       t407_<id>   o resto, com as texturas gravadas
  7. exporta <dir>/<id>.glb, <dir>/lod/<id>_lod1.glb e <dir>/<id>.json (medidas no eixo do Godot, materiais, triângulos).
Determinístico (mesma entrada, mesma saída). Os downloads da Meshy nunca são alterados.
"""
from __future__ import annotations

import json
import math
import os
import shutil
import sys

import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import export as EX  # noqa: E402
from lib import t390_meshy_mat as MAT  # noqa: E402
from lib import t390_sheet as SH  # noqa: E402
from lib import t407_wheel_geo as G  # noqa: E402
from lib import t407_wheel_mat as WM  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TMP = os.path.join(ROOT, "blender", "renders", "t407", "tmp")
DIR = "game/assets/vehicles/dekotora/accessories/meshy/wheels_t407"
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; T-407 lote 1, 2026-11-14); guardar o comprovante do plano"
TEX = {"base": 1024, "orm": 512, "normal": 512, "emit_px": 0, "emit": False}
LOD_PX = 512
# Tabela das rodas. src = pasta do refino (download). Campos opcionais: flip (força o lado da face), depth (m),
# x0 (m, costas), keep_back (fração do raio que fica atrás do disco), neon_hue (faixa de matiz 0-1 da máscara de luz),
# lamp (material de luz), sharp (graus), chrome_all (tudo cromo: textura só no LOD), metal_min.
WHEELS: list = []
DEFAULTS = {"r": G.R_OUT, "depth": 0.11, "x0": 0.0, "tris": 2000, "lod": 400, "sharp": 38.0, "metal_min": 0.55,
            "keep_back": 0.02, "flip": 0, "lip": 0.88}


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"src": os.path.join(ROOT, "docs", "Referencias", "Meshy lote1"), "only": "", "sheet": "", "glb": True}
    i = 0
    while i < len(a):
        k = a[i]
        if k in ("--src", "--only", "--sheet"):
            o[k[2:]] = a[i + 1]
            i += 2
            continue
        if k == "--no-glb":
            o["glb"] = False
        i += 1
    return o


def load_table(src: str) -> None:
    """A tabela fica em lib/t407_wheels_table.py (só dados)."""
    from lib import t407_wheels_table as T
    WHEELS.clear()
    for w in T.WHEELS:
        d = dict(DEFAULTS)
        d.update(w)
        WHEELS.append(d)


# ---------------------------------------------------------------- saída

def godot_box(me) -> tuple:
    co = G.coords(me)
    g = np.stack([co[:, 0], co[:, 2], -co[:, 1]], axis=1)
    return g.min(0), g.max(0)


def export(ob, path: str, tangents: bool) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True,
                              export_yup=True, export_cameras=False, export_lights=False, export_animations=False,
                              export_image_format="AUTO", export_tangents=tangents, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT")


def r3(v) -> list:
    return [round(float(x), 4) for x in v]


def _maps(folder: str) -> dict:
    out = {}
    for k, f in (("base", "tex0_base_color.png"), ("normal", "tex0_normal.png"), ("metallic", "tex0_metallic.png"),
                 ("roughness", "tex0_roughness.png")):
        p = os.path.join(folder, f)
        if os.path.exists(p):
            out[k] = p
    return out


def convert(w: dict, o: dict) -> dict:
    wid = w["id"]
    folder = os.path.join(o["src"], w["src"])
    hi = G.import_glb(os.path.join(folder, "model.glb"))
    me = hi.data
    n_src = G.tri_count(me)
    info_o = G.orient(me, w)
    info_c = G.cut_and_flatten(hi, w)
    hi.name = "__hi"
    tmp = os.path.join(TMP, wid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    rows = []
    if o["sheet"]:                                 # o original (girado, cortado e achatado), com a cor da Meshy
        for mt in me.materials:
            for nd in (mt.node_tree.nodes if mt and mt.node_tree else []):
                if nd.type == "TEX_IMAGE" and nd.outputs["Color"].links and \
                        nd.outputs["Color"].links[0].to_node.type == "BSDF_PRINCIPLED" and \
                        nd.outputs["Color"].links[0].to_socket.name == "Base Color":
                    mt.node_tree.nodes.active = nd
        rows.append(SH.render_views([hi], ["34w"], tmp, "TEXTURE")[0])
    MAT.find_maps = _maps                          # nomes dos arquivos do download da API (tex0_*.png)
    src = MAT.Source(folder, "__src")
    for m in list(bpy.data.materials):
        if m is not src.mat:
            bpy.data.materials.remove(m)
    MAT.setup_cycles()
    span = 2.0 * w["r"]
    low = G.low_copy(hi, "M_" + wid, w["tris"], w["sharp"], w)
    tex_mat, tinfo = MAT.bake_all(src, hi, low, "t407_" + wid, TEX, tmp, span, cage_ray=(0.012, 0.03))
    alb = WM.img_px(os.path.join(tmp, "t407_%s_albedo.jpg" % wid), False)
    orm_p = os.path.join(tmp, "t407_%s_orm.png" % wid)
    orm = WM.img_px(orm_p, True) if os.path.exists(orm_p) else None
    cls = WM.classify(low.data, alb, orm, w)
    tex_mat.diffuse_color = (*[float(x) for x in alb[..., :3].reshape(-1, 3).mean(0) ** 2.2], 1.0)
    mats = WM.assign(low.data, cls, tex_mat, w)
    low.data.name = wid
    lod = G.low_copy(hi, "M_" + wid + "_lod1", w["lod"], w["sharp"], w, lod=True)
    _bake_span = span                              # gaiola maior: o disco plano fica a ate ~6 cm do cubo e dos raios
    MAT.lod_material("t407_" + wid + "_lod1", src, hi, lod, LOD_PX, tmp, _bake_span * 4.0)
    lod_cls = WM.transfer(lod.data, low.data, cls)
    r_disc = w["lip"] * w["r"] - 0.013            # disco plano do LOD1: sempre a textura gravada (furos escuros)
    for p in lod.data.polygons:
        if math.hypot(p.center.y, p.center.z) < r_disc:
            lod_cls[p.index] = 0
    lod_mats = WM.assign(lod.data, lod_cls, lod.data.materials[0], w)
    lod.data.name = wid + "_lod1"
    for o_ in (low, lod):                         # (a marca das faixas da aba não vai para o .glb)
        if o_.data.attributes.get("t407_band") is not None:
            o_.data.attributes.remove(o_.data.attributes["t407_band"])
    src.free()
    n0, n1 = G.tri_count(low.data), G.tri_count(lod.data)
    lo, hi_box = godot_box(low.data)
    size = hi_box - lo
    mi = np.empty(len(low.data.polygons), dtype=np.int32)
    low.data.polygons.foreach_get("material_index", mi)
    counts = {mats[i]: int((mi == i).sum()) for i in range(len(mats))}
    bpy.data.objects.remove(hi, do_unlink=True)
    label = "%s  %d / %d tri  r %.3f  fundo %.3f m" % (wid, n0, n1, w["r"], size[0])
    if o["sheet"]:
        lod.hide_render = True
        rows += SH.render_views([low], ["34w", "frontw", "sidew"], tmp, "MATERIAL", label)
        rows += SH.render_views([low], ["34w"], tmp, "SINGLE")
        rows += SH.render_views([low], ["frontw"], tmp, "TEXTURE")
        lod.hide_render = False
        low.hide_render = True
        rows += SH.render_views([lod], ["34w"], tmp, "TEXTURE", "LOD1 %d tri" % n1)
        low.hide_render = False
    info = {
        "id": wid, "task": "T-407", "meshy_task": w.get("task", ""), "meshy_preview": w.get("preview_task", ""),
        "source_folder": w["src"], "class": "PEÇA EXTERNA (roda)", "license": LICENSE, "use": w.get("use", ""),
        "source_tris": n_src, "tris": n0, "lod1_tris": n1, "budget": [w["tris"], w["lod"]],
        "size_m": r3(size), "aabb_min": r3(lo), "aabb_max": r3(hi_box), "pivot": "center (eixo da roda; costas em x0)",
        "anchor": [0.0, 0.0, 0.0], "front": [1, 0, 0], "x0": w["x0"], "radius_m": w["r"],
        "axes": "Godot: +Y para cima, frente -Z, direita +X (face da roda para +X = lado direito); metros",
        "mount": "MOUNT_WHEEL_*_FACE_* (TruckWheels.attach_part: filha do pneu, gira e esterça; esquerda espelhada)",
        "orient": info_o, "cut": info_c, "materials": mats, "material_tris": counts, "lod1_materials": lod_mats,
        "textures": tinfo, "notes": w.get("notes", ""),
    }
    if o["glb"]:
        out = os.path.join(ROOT, DIR, wid + ".glb")
        export(low, out, tinfo["normal"] is not None)
        info["glb_bytes"] = os.path.getsize(out)
        lp = os.path.join(ROOT, DIR, "lod", wid + "_lod1.glb")
        export(lod, lp, False)
        info["lod1"] = {"path": "res://" + os.path.relpath(lp, os.path.join(ROOT, "game")).replace("\\", "/"),
                        "tris": n1, "albedo": [LOD_PX, LOD_PX], "glb_bytes": os.path.getsize(lp)}
        with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
            json.dump(info, fh, ensure_ascii=False, indent=2, sort_keys=True)
            fh.write("\n")
    if o["sheet"]:
        os.makedirs(o["sheet"], exist_ok=True)
        EX.save_png(SH.row(rows), os.path.join(o["sheet"], wid + ".png"))
    print("T407", wid, "tris %d -> %d / lod %d" % (n_src, n0, n1), "size", r3(size), "mats", json.dumps(counts),
          "orient", json.dumps(info_o), "cut", json.dumps(info_c), flush=True)
    return info


# vistas da roda (face para +X do Blender): 3/4 da frente, de frente, de lado
SH.VIEWS.update({"34w": Vector((1.0, -0.75, 0.45)), "frontw": Vector((1.0, 0.0, 0.0)),
                 "sidew": Vector((0.0, -1.0, 0.05))})


def main() -> None:
    o = args()
    load_table(o["src"])
    ids = [s for s in o["only"].split(",") if s]
    sel = [w for w in WHEELS if not ids or w["id"] in ids]
    if ids and len(sel) != len(ids):
        raise SystemExit("ERRO: id desconhecido em --only")
    if len(sel) > 3:
        raise SystemExit("ERRO: no máximo 3 rodas por processo (memória do PC); use --only")
    for w in sel:
        convert(w, o)
    print("OK T407", len(sel))


main()
