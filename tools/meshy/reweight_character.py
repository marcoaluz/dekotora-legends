"""Refaz os pesos de pele de um personagem rigado da Meshy (T-364).

A Meshy dá a malha como uma peça só, com as mãos coladas ao quadril; os pesos dela ligam a barra da jaqueta e o
topo da calça à mão, e a roupa "rasga" quando o braço mexe. Aqui:
  1. apaga objetos soltos (a "Icosphere" que vem no arquivo);
  2. cria uma cópia soldada da malha (vértices de costura de UV juntos) só para calcular;
  3. limpa as influências e deixa só os ossos que deformam (sem head_end / headfront / toe fim);
  4. pesos automáticos por calor do Blender na cópia;
  5. copia para a malha original pelo vértice mais perto, suaviza, limita a 4 ossos e normaliza.

Uso: blender -b -P tools/meshy/reweight_character.py -- RIGGED.glb OUT.glb [smooth=2] [mode=auto|capsule]
Determinístico: mesma entrada, mesma saída.
"""
import sys

import bmesh
import bpy
import mathutils
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
src, out = argv[0], argv[1]
opts = dict(a.split("=", 1) for a in argv[2:])
SMOOTH = int(opts.get("smooth", "2"))
MODE = opts.get("mode", "auto")
NON_DEFORM = {"head_end", "headfront"}

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
body = max(meshes, key=lambda o: len(o.data.vertices))
for o in meshes:
    if o is not body:
        bpy.data.objects.remove(o, do_unlink=True)
for b in arm.data.bones:
    b.use_deform = b.name not in NON_DEFORM

# 1) cópia soldada só para calcular os pesos
bpy.ops.object.select_all(action="DESELECT")
work = body.copy()
work.data = body.data.copy()
work.name = "work"
bpy.context.scene.collection.objects.link(work)
for m in list(work.modifiers):
    work.modifiers.remove(m)
work.vertex_groups.clear()
bm = bmesh.new()
bm.from_mesh(work.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
bm.to_mesh(work.data)
bm.free()
print("VERTS original", len(body.data.vertices), "soldada", len(work.data.vertices))

# 2) pesos automáticos
bpy.context.view_layer.objects.active = work
work.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
gnames = [g.name for g in work.vertex_groups]
print("GRUPOS", len(gnames), gnames)

# 3) copia para a malha original pelo vértice soldado mais perto
kd = mathutils.kdtree.KDTree(len(work.data.vertices))
for i, v in enumerate(work.data.vertices):
    kd.insert(v.co, i)
kd.balance()
bone_order = [g.name for g in work.vertex_groups]
wmat = np.zeros((len(body.data.vertices), len(bone_order)))
wgroups = [{g.group: g.weight for g in v.groups} for v in work.data.vertices]
for vi, v in enumerate(body.data.vertices):
    _, j, _ = kd.find(v.co)
    for gi, w in wgroups[j].items():
        wmat[vi, gi] = w

# 4) suavização pela vizinhança (arestas da malha original, vértices de costura ligados pela posição)
pos = np.array([v.co[:] for v in body.data.vertices])
key = {}
for i, p in enumerate(pos):
    key.setdefault(tuple(np.round(p, 5)), []).append(i)
nbr = [set() for _ in pos]
for e in body.data.edges:
    a, b = e.vertices
    nbr[a].add(b)
    nbr[b].add(a)
for ids in key.values():
    for i in ids:
        nbr[i].update(x for x in ids if x != i)
for _ in range(SMOOTH):
    new = wmat.copy()
    for i, ns in enumerate(nbr):
        if ns:
            new[i] = 0.5 * wmat[i] + 0.5 * wmat[list(ns)].mean(0)
    wmat = new

# 5) no máximo 4 ossos por vértice, soma 1
for i in range(len(wmat)):
    row = wmat[i]
    if (row > 0).sum() > 4:
        keep = np.argsort(row)[-4:]
        mask = np.zeros_like(row, dtype=bool)
        mask[keep] = True
        row[~mask] = 0
    s = row.sum()
    wmat[i] = row / s if s > 0 else row

for g in list(body.vertex_groups):
    body.vertex_groups.remove(g)
vgs = [body.vertex_groups.new(name=n) for n in bone_order]
for vi in range(len(wmat)):
    for gi in np.nonzero(wmat[vi] > 1e-4)[0]:
        vgs[gi].add([vi], float(wmat[vi, gi]), "REPLACE")

bpy.data.objects.remove(work, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False,
                          export_image_format="AUTO")
print("OK", out)
