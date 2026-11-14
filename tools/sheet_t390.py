"""T-390: junta as linhas da folha (uma por modelo, de build_t390_meshy.py --sheet) em folhas por classe, em JPEG.

Uso (raiz do projeto):
    blender -b --factory-startup -P tools/sheet_t390.py -- PASTA_LINHAS PASTA_SAIDA
Cada linha: ORIGINAL 3/4 | reduzido 3/4 (com nome, triângulos e medidas) | frente | lado | trás | 3/4 sem textura.
Saída: folha_interior.jpg, folha_pecas_externas.jpg, folha_oficina_1/2.jpg (no máx. 9 linhas por folha) e
folha_deixados_de_fora.jpg (modelos com `skip` na tabela).
"""
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "blender", "scripts"))
from lib import t390_meshy_table as TAB  # noqa: E402

a = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = os.path.abspath(a[0]), os.path.abspath(a[1])
os.makedirs(OUT, exist_ok=True)
GROUPS = [("folha_interior", TAB.INT), ("folha_pecas_externas", TAB.EXT), ("folha_oficina", TAB.GAR),
          ("folha_cenario", TAB.SCN), ("folha_deixados_de_fora", "FORA")]
PER_SHEET = 9


def load(path):
    im = bpy.data.images.load(path)
    im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    px = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(px)
    bpy.data.images.remove(im)
    return px.reshape(h, w, 4)


def save_jpg(arr, path):
    h, w = arr.shape[:2]
    im = bpy.data.images.new(os.path.basename(path), w, h, alpha=False)
    im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(np.ascontiguousarray(arr, dtype=np.float32).ravel())
    im.filepath_raw = path
    im.file_format = "JPEG"
    im.save(filepath=path, quality=86)
    bpy.data.images.remove(im)


for name, cls in GROUPS:
    ids = [m["id"] for m in TAB.MODELS if (cls == "FORA" and m.get("skip") or cls == m["cls"] and not m.get("skip"))
           and os.path.exists(os.path.join(SRC, m["id"] + ".png"))]
    chunks = [ids[i:i + PER_SHEET] for i in range(0, len(ids), PER_SHEET)]
    for k, chunk in enumerate(chunks):
        rows = [load(os.path.join(SRC, i + ".png")) for i in chunk]     # linha 0 embaixo (ordem do Blender)
        w = max(r.shape[1] for r in rows)
        sep = np.ones((6, w, 4), dtype=np.float32) * np.array([0.3, 0.3, 0.35, 1.0], dtype=np.float32)
        parts = []
        for r in reversed(rows):                 # o 1º modelo fica em cima
            if r.shape[1] < w:
                r = np.concatenate([r, np.zeros((r.shape[0], w - r.shape[1], 4), np.float32)], axis=1)
            parts += [r, sep]
        sheet = np.concatenate(parts[:-1], axis=0)
        fn = name + ("_%d" % (k + 1) if len(chunks) > 1 else "") + ".jpg"
        save_jpg(sheet, os.path.join(OUT, fn))
        print("SHEET", fn, ",".join(chunk))
print("OK")
