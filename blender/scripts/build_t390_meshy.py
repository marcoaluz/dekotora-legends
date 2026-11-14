"""T-390: converte os modelos da Meshy (docs/Referencias/Novos Itens 3D, fora do Git) para GLB leve do jogo.

Uso (raiz do projeto):
    blender -b --factory-startup -P blender/scripts/build_t390_meshy.py -- [--src PASTA] [--only id1,id2]
        [--sheet PASTA_ABS] [--no-glb] [--list]
  --src    pasta com os lotes Meshy_AI_assets_* (padrão docs/Referencias/Novos Itens 3D)
  --only   só estes ids da tabela (lib/t390_meshy_table.py); sem ele, todos os aproveitados
  --sheet  grava a linha da folha de conferência de cada modelo (<id>.png) nesta pasta
  --no-glb não grava os .glb/.json (só mede e faz a folha)
  --list   só imprime a tabela e sai

Para cada modelo (sempre a versão "image-to-3d-texture", a que tem textura; a "generate" é a mesma malha sem textura):
  1. importa o .fbx (a Meshy normaliza tudo para ~1,9 unidade no maior lado, frente para -Y do Blender, Z para cima);
  2. gira (tabela `rot`), põe a frente em +Y do Blender (= -Z do Godot) ou, no interior, como fica instalado;
  3. escala para o tamanho real (`size`: eixo e metros) e põe o pivô (`pivot`: base, back, top, center, rim);
  4. solda vértices e reduz (DECIMATE collapse, que respeita as costuras de UV) até o orçamento `tris`;
  5. texturas: cor JPEG, ORM, normal e emissão reduzidas (lib/t390_meshy_mat.py);
  6. exporta <dir>/<id>.glb + <id>.json (medidas no eixo do Godot, pivô, encaixe sugerido, texturas, licença);
     interior com `lod` também grava <dir>/lod/<id>_lod1.glb (só cor 512).
Determinístico (mesma entrada, mesma geometria; nada de aleatório). Os originais nunca são alterados.
"""
from __future__ import annotations

import glob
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
from lib import export as EX  # noqa: E402
from lib import t390_meshy_mat as MAT  # noqa: E402
from lib import t390_meshy_table as TAB  # noqa: E402
from lib import t390_sheet as SH  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TMP = os.path.join(ROOT, "blender", "renders", "t390", "tmp")
BLENDER_TO_GODOT = "x_godot = x, y_godot = z, z_godot = -y"


def args() -> dict:
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = {"src": os.path.join(ROOT, "docs", "Referencias", "Novos Itens 3D"), "only": "", "sheet": "", "glb": True,
         "list": False}
    i = 0
    while i < len(a):
        k = a[i]
        if k in ("--src", "--only", "--sheet"):
            o[k[2:]] = a[i + 1]
            i += 2
            continue
        if k == "--no-glb":
            o["glb"] = False
        elif k == "--list":
            o["list"] = True
        i += 1
    return o


def source_folder(src: str, name: str) -> str:
    hits = sorted(glob.glob(os.path.join(src, "Meshy_AI_assets_*", "Meshy_AI_%s_3D_*image-to-3d-texture*" % name)))
    if not hits:
        raise SystemExit("ERRO: não achei a versão com textura de %s em %s" % (name, src))
    return hits[0]


def tri_count(me) -> int:
    me.calc_loop_triangles()
    return len(me.loop_triangles)


def coords(me) -> np.ndarray:
    co = np.empty(len(me.vertices) * 3, dtype=np.float64)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


def orient_and_scale(me, m: dict) -> float:
    """Gira (graus XYZ da tabela), vira a frente para +Y (salvo `keep_facing`) e escala para o tamanho real."""
    rx, ry, rz = m.get("rot", (0, 0, 0))
    rot = Matrix.Rotation(math.radians(rz), 4, "Z") @ Matrix.Rotation(math.radians(ry), 4, "Y") @ \
        Matrix.Rotation(math.radians(rx), 4, "X")
    if not m.get("keep_facing"):
        rot = Matrix.Rotation(math.pi, 4, "Z") @ rot      # frente da Meshy (-Y) -> +Y do Blender (-Z do Godot)
    me.transform(rot)
    co = coords(me)
    ext = co.max(0) - co.min(0)
    axis, metres = m["size"]
    cur = {"w": ext[0], "d": ext[1], "h": ext[2], "max": ext.max()}[axis]
    k = metres / max(float(cur), 1e-9)
    me.transform(Matrix.Scale(k, 4))
    return k


def align_rim(me) -> None:
    """Volante: a Meshy entrega o aro inclinado (~13°). Acha o plano do anel de fora (PCA) e deixa o aro de pé,
    no plano XZ do Blender (XY do Godot); o jogo inclina pelo CockpitLayout.wheel_tilt_deg."""
    co = coords(me)
    c = (co.min(0) + co.max(0)) * 0.5
    r = np.hypot(co[:, 0] - c[0], co[:, 2] - c[2])
    ring = co[r > r.max() * 0.85]
    mu = ring.mean(0)
    _, _, vt = np.linalg.svd(ring - mu, full_matrices=False)
    n = Vector(vt[2].tolist()).normalized()
    if n.y > 0:
        n = -n
    q = n.rotation_difference(Vector((0.0, -1.0, 0.0)))
    me.transform(Matrix.Translation(Vector(mu.tolist())) @ q.to_matrix().to_4x4() @
                 Matrix.Translation(-Vector(mu.tolist())))
    print("T390 volante endireitado %.1f graus" % math.degrees(q.angle), flush=True)


def pivot_point(me, kind: str, facing_driver: bool = False) -> Vector:
    """Costas = o lado oposto à face de ver: -Y do Blender (+Z do Godot) nos props e peças, que olham para -Z;
    +Y do Blender (-Z do Godot) nas peças de interior que olham para o motorista (keep_facing)."""
    co = coords(me)
    lo, hi = co.min(0), co.max(0)
    c = (lo + hi) * 0.5
    back_y = hi[1] if facing_driver else lo[1]
    if kind == "base":
        return Vector((c[0], c[1], lo[2]))
    if kind == "back":            # costas, no meio da altura: encosta na parede/lataria/painel
        return Vector((c[0], back_y, c[2]))
    if kind == "back_base":       # costas, embaixo
        return Vector((c[0], back_y, lo[2]))
    if kind == "top":
        return Vector((c[0], c[1], hi[2]))
    if kind == "rim":             # volante: centro do aro, no plano do aro (vértices do anel de fora)
        r = np.hypot(co[:, 0] - c[0], co[:, 2] - c[2])
        ring = r > r.max() * 0.88
        return Vector((c[0], float(co[ring, 1].mean()), c[2]))
    return Vector(c)


def _collapse(ob, target: int) -> None:
    for _ in range(3):
        n = tri_count(ob.data)
        if n <= target:
            break
        md = ob.modifiers.new("dec", "DECIMATE")
        md.decimate_type = "COLLAPSE"
        md.use_collapse_triangulate = True
        md.ratio = max(1e-4, target / n * 0.97)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier=md.name)


def reduce(ob, target: int) -> tuple:
    me = ob.data
    n0 = tri_count(me)
    bm = bmesh.new()
    bm.from_mesh(me)
    co = coords(me)
    span = float((co.max(0) - co.min(0)).max())
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=span * 2e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    welded = me.copy()
    _collapse(ob, target)
    if tri_count(me) > target * 1.05:
        # travou: o colapso não fecha furos (bordas abertas), e uma chapa furada (proteção do escapamento) tem
        # milhares. Refaz a casca em voxels (fecha os furos; o desenho deles volta pela textura gravada) e reduz.
        ob.data = welded
        bpy.data.meshes.remove(me)
        me = ob.data
        rm = ob.modifiers.new("vox", "REMESH")
        rm.mode = "VOXEL"
        rm.voxel_size = span / 260.0
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier=rm.name)
        print("T390 colapso travou: casca em voxels de %.1f mm (%d tri)" % (span / 260.0 * 1000, tri_count(me)),
              flush=True)
        _collapse(ob, target)
    else:
        bpy.data.meshes.remove(welded)
    return n0, tri_count(me)


def shade(me, angle_deg: float) -> None:
    for p in me.polygons:
        p.use_smooth = True
    if hasattr(me, "set_sharp_from_angle"):
        me.set_sharp_from_angle(angle=math.radians(angle_deg))


def godot_box(me) -> tuple:
    co = coords(me)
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


def low_copy(hi, name: str, target: int, sharp: float):
    low = hi.copy()
    low.data = hi.data.copy()
    low.name = name
    bpy.context.scene.collection.objects.link(low)
    me = low.data                               # a UV da Meshy sai antes de reduzir: as costuras dela (centenas de
    while me.uv_layers:                         # ilhas) travam o colapso; a UV nova vem depois (smart_uv)
        me.uv_layers.remove(me.uv_layers[0])
    if me.has_custom_normals:
        bpy.context.view_layer.objects.active = low
        try:
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
        except RuntimeError as e:
            print("T390 aviso: normais próprias ficaram (%s)" % e)
    n0, n1 = reduce(low, target)
    shade(low.data, sharp)
    smart_uv(low)
    return low, n0, n1


def card_copy(hi, name: str, thick: float):
    """Placa fina no lugar da malha (painel de ferramentas): frente no fundo do volume + espessura `thick`,
    costas no pivô (parede). As ferramentas e os furos voltam pela textura gravada da frente original."""
    co = coords(hi.data)
    lo, hi_ = co.min(0), co.max(0)
    bm = bmesh.new()
    res = bmesh.ops.create_cube(bm, size=1.0)
    for v in res["verts"]:
        v.co.x = lo[0] if v.co.x < 0 else hi_[0]
        v.co.y = lo[1] if v.co.y < 0 else lo[1] + thick
        v.co.z = lo[2] if v.co.z < 0 else hi_[2]
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    low = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(low)
    shade(me, 30.0)
    smart_uv(low)
    return low, tri_count(hi.data), tri_count(me)


def convert(m: dict, o: dict) -> dict:
    mid = m["id"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    folder = source_folder(o["src"], m["src"])
    fbx = os.path.join(folder, "Meshy_AI_model.fbx")
    bpy.ops.import_scene.fbx(filepath=fbx)
    hi = next(x for x in bpy.context.scene.objects if x.type == "MESH")
    for x in list(bpy.context.scene.objects):
        if x is not hi:
            bpy.data.objects.remove(x, do_unlink=True)
    me = hi.data
    me.transform(hi.matrix_world)
    hi.matrix_world = Matrix.Identity(4)
    src_dims = r3(coords(me).max(0) - coords(me).min(0))
    if m.get("half"):                           # par de peças separadas (escapamentos): fica só o lado +X
        bm = bmesh.new()
        bm.from_mesh(me)
        mid_x = float((coords(me)[:, 0].min() + coords(me)[:, 0].max()) * 0.5)
        sign = 1.0 if m["half"] == "+x" else -1.0
        # o giro de 180° (frente para +Y) troca os lados: decide no sistema da Meshy, depois do giro vira +X
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if (mid_x - v.co.x) * sign < 0.0], context="VERTS")
        bm.to_mesh(me)
        bm.free()
    k = orient_and_scale(me, m)
    if m["pivot"] == "rim":
        align_rim(me)
    pv = pivot_point(me, m["pivot"], bool(m.get("keep_facing")))
    me.transform(Matrix.Translation(-pv))
    me.update()
    hi.name = "__hi"
    tmp = os.path.join(TMP, mid)
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp, exist_ok=True)
    rows = []
    flip = bool(m.get("keep_facing"))
    if o["sheet"]:                              # o original (já girado e escalado) para comparar
        for mt in me.materials:
            for n in (mt.node_tree.nodes if mt and mt.node_tree else []):
                if n.type == "TEX_IMAGE" and n.outputs["Color"].links and \
                        n.outputs["Color"].links[0].to_socket.name == "Base Color":
                    mt.node_tree.nodes.active = n
        rows.append(SH.render_views([hi], ["34"], tmp, flip=flip)[0])
    span = float((coords(me).max(0) - coords(me).min(0)).max())
    src = MAT.Source(folder, "__src")
    for orig in list(bpy.data.materials):
        if orig is not src.mat:
            bpy.data.materials.remove(orig)
    sharp = m.get("sharp", 40.0)
    MAT.setup_cycles()
    if m.get("card"):
        low, n0, n1 = card_copy(hi, "M_" + mid, float(m["card"]))
        depth = float(coords(me)[:, 1].max() - coords(me)[:, 1].min())
        mat, tinfo = MAT.bake_all(src, hi, low, mid, TAB.tex_spec(m), tmp, span,
                                  cage_ray=(depth + 0.01, depth + 0.03))
    else:
        low, n0, n1 = low_copy(hi, "M_" + mid, m["tris"], sharp)
        mat, tinfo = MAT.bake_all(src, hi, low, mid, TAB.tex_spec(m), tmp, span)
    low.data.name = mid
    lo, hi_box = godot_box(low.data)
    size = hi_box - lo
    info = {
        "id": mid, "task": "T-390", "source_name": m["src"], "source_folder": os.path.basename(folder),
        "source_lot": os.path.basename(os.path.dirname(folder)), "class": m["cls"], "use": m.get("use", ""),
        "license": TAB.LICENSE, "source_tris": n0, "tris": n1, "budget": m["tris"],
        "source_size_units": src_dims, "scale_from_source": round(k, 5),
        "size_m": r3(size), "aabb_min": r3(lo), "aabb_max": r3(hi_box), "offset": r3(-(lo + hi_box) * 0.5),
        "pivot": m["pivot"], "anchor": [0.0, 0.0, 0.0], "front": m.get("front", [0, 0, -1]),
        "axes": "Godot: +Y para cima, frente -Z, direita +X; metros", "textures": tinfo,
        "mount": m.get("mount", ""), "notes": m.get("notes", ""), "problems": m.get("problems", []),
    }
    lod = None
    if m.get("lod"):
        lod, _, ln = low_copy(hi, "M_" + mid + "_lod1", int(m["lod"]), sharp)
        MAT.lod_material(mid + "_lod1", src, hi, lod, 512, tmp, span)
        lod.data.name = mid + "_lod1"
    src.free()
    bpy.data.objects.remove(hi, do_unlink=True)
    label = "%s  %d tri  %.2f x %.2f x %.2f m" % (mid, n1, size[0], size[1], size[2])
    if o["sheet"]:
        if lod is not None:
            lod.hide_render = True
        rows += SH.render_views([low], ["34", "front", "side", "back"], tmp, "TEXTURE", label, flip)
        rows.append(SH.render_views([low], ["34"], tmp, "SINGLE", flip=flip)[0])
    if o["glb"]:
        out = os.path.join(ROOT, m["dir"], mid + ".glb")
        export(low, out, tinfo["normal"] is not None)
        info["glb_bytes"] = os.path.getsize(out)
        if lod is not None:
            lpath = os.path.join(ROOT, m["dir"], "lod", mid + "_lod1.glb")
            export(lod, lpath, False)
            info["lod1"] = {"path": "res://" + os.path.relpath(lpath, os.path.join(ROOT, "game")).replace("\\", "/"),
                            "tris": tri_count(lod.data), "albedo": [512, 512], "glb_bytes": os.path.getsize(lpath)}
        with open(out.replace(".glb", ".json"), "w", encoding="utf-8", newline="\n") as fh:
            json.dump(info, fh, ensure_ascii=False, indent=2, sort_keys=True)
            fh.write("\n")
    if o["sheet"]:
        os.makedirs(o["sheet"], exist_ok=True)
        EX.save_png(SH.row(rows), os.path.join(o["sheet"], mid + ".png"))
    print("T390", mid, "tris %d -> %d" % (n0, n1), "size", r3(size), "tex", json.dumps(tinfo, sort_keys=True),
          flush=True)
    return info


def main() -> None:
    o = args()
    models = TAB.selected(o["only"])
    if o["list"]:
        for m in TAB.MODELS:
            print(m["id"], m["src"], m["cls"], m.get("skip", ""))
        return
    for m in models:
        convert(m, o)
    print("OK T390", len(models))


main()
