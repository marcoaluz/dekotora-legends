"""T-272 etapa 5: "rastro" de uma sequência de quadros com a roda girando (média dos quadros, Blender + numpy).
Roda redonda e centrada: o contorno do aro fica nítido (só os raios borram). Roda em órbita, oval ou torta: o
contorno vira um borrão largo/duplo, fácil de ver numa imagem só.
Uso: blender -b --factory-startup -P tools/frames_t272e5.py -- SAIDA.png quadro1.png quadro2.png ...
"""
import os
import sys

import bpy
import numpy as np

args = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(args[0])
acc = None
n = 0
size = None
for f in args[1:]:
    if not os.path.exists(f):
        continue
    im = bpy.data.images.load(os.path.abspath(f))
    im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(im)
    if acc is None:
        acc, size = np.zeros_like(a), (w, h)
    if (w, h) != size:
        continue
    acc += a
    n += 1
if n == 0:
    raise SystemExit("ERRO frames_t272e5: nenhum quadro")
acc /= n
acc[..., 3] = 1.0
img = bpy.data.images.new("rastro", size[0], size[1])
img.colorspace_settings.name = "Non-Color"
img.pixels.foreach_set(acc.ravel())
img.filepath_raw = OUT
img.file_format = "PNG"
img.save()
print("RASTRO", OUT, n, "quadros")
