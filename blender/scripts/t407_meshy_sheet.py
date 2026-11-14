"""T-407: folha de conferência das prévias/refinos da Meshy (rodas do lote 1), ANTES de gastar com textura.

Uso (raiz do projeto):
    blender -b --factory-startup -P blender/scripts/t407_meshy_sheet.py -- SAIDA.png PASTA1 [PASTA2 ...]
Cada PASTA tem o model.glb baixado (tools/meshy/t407_meshy.py download). Uma linha por pasta, mesma escala:
3/4 da frente | frente (eixo) | lado | trás | 3/4 de trás, sem textura (só a forma) e, se houver textura, 3/4 com textura.
O eixo da roda é achado pelo menor lado da caixa alinhada pela PCA (vai para Y do Blender); frente/trás ainda
não decididas aqui (por isso as duas faces).
"""
from __future__ import annotations

import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import export as EX  # noqa: E402
from lib import t390_sheet as SH  # noqa: E402

SH.VIEWS["back34"] = Vector((0.75, -1.0, 0.55))


def load(folder: str):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(folder, "model.glb"))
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
    ob = meshes[0]
    me = ob.data
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    mu = co.mean(0)
    _, _, vt = np.linalg.svd(co[::max(1, len(co) // 20000)] - mu, full_matrices=False)
    axle = Vector(vt[2].tolist()).normalized()       # menor variação = eixo da roda
    q = axle.rotation_difference(Vector((0.0, 1.0, 0.0)))
    me.transform(q.to_matrix().to_4x4() @ Matrix.Translation(-Vector(mu.tolist())))
    me.update()
    me.calc_loop_triangles()
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    ext = co.max(0) - co.min(0)
    textured = any(n.type == "TEX_IMAGE" for m in me.materials if m and m.node_tree for n in m.node_tree.nodes)
    return ob, len(me.loop_triangles), ext, textured


def main() -> None:
    a = sys.argv[sys.argv.index("--") + 1:]
    out, folders = a[0], a[1:]
    tmp = os.path.join(os.path.dirname(out), "_tmp_sheet")
    os.makedirs(tmp, exist_ok=True)
    rows = []
    for f in folders:
        ob, tris, ext, textured = load(f)
        label = "%s  %d tri  eixo %.2f / diam %.2f" % (os.path.basename(f), tris, ext[1], max(ext[0], ext[2]))
        tiles = SH.render_views([ob], ["34", "front", "side", "back", "back34"], tmp, "SINGLE", label)
        if textured:
            tiles += SH.render_views([ob], ["34", "front"], tmp, "TEXTURE")
        rows.append(SH.row(tiles))
        print("T407 SHEET", os.path.basename(f), tris, [round(float(x), 3) for x in ext], textured, flush=True)
    EX.save_png(SH.stack(rows), out)
    print("OK", out)


main()
