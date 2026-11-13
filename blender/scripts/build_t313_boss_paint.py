"""T-313: pinturas do caminhão do chefe 1 (Daigo Tanaka) (mural "Dragão de Naniwa" R/L e a traseira), arte NOSSA por código
(lib/t313_boss_art.py, kit da T-232; letreiro na fonte de pincel Yuji Syuku, OFL, conferido na tabela da fonte).

Uso (raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t313_boss_paint.py -- [--sheet PASTA_ABS]
Saídas: game/assets/vehicles/dekotora/paint_t313/{mural,rear}/*.png (cor + `_emit` para a noite).
Depois: `python -I tools/gen_t313_boss_parts.py` (peças .tres + catálogo) e `godot --headless --path game --import`.
Determinístico (mesmas entradas, mesmos bytes).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402

from lib import paint2d as p  # noqa: E402
from lib import t232_glyphs, t232_registry as REG, t232_text, t313_boss_art as ART  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
OUT = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "paint_t313")
GLYPHS = os.path.join(ROOT, "blender", "renders", "t313", "glyphs.npz")
SS = 2


def _save(col, emit, rel):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    p.save_png(col, path)
    p.save_png(emit, path[:-4] + "_emit.png")
    print("T313_PAINT", path)


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    sheet = a[a.index("--sheet") + 1] if "--sheet" in a else None
    os.makedirs(os.path.dirname(GLYPHS), exist_ok=True)
    t232_glyphs.build(ART.CHARS, GLYPHS)
    glyphs = t232_text.load(GLYPHS)
    arts = []
    for side in ("R", "L"):
        cv = p.Canvas(4.0, REG.MURAL_PX[1], SS)
        ART.naniwa(cv, side, glyphs)
        col, emit = cv.result(emit_scale=4)
        _save(col, emit, "mural/mural_ryu_naniwa_%s.png" % side.lower())
        arts.append(col)
    aspect = REG.REAR_PX[0] / REG.REAR_PX[1]
    cv = p.Canvas(aspect, REG.REAR_PX[1], SS)
    ART.naniwa_rear(cv, aspect, glyphs)
    col, emit = cv.result(emit_scale=2)
    _save(col, emit, "rear/rearpaint_ryu_naniwa.png")
    if sheet:
        os.makedirs(sheet, exist_ok=True)
        w = arts[0].shape[1]
        k = max(1, col.shape[0] // 1)
        rear = col
        pad = np.zeros((rear.shape[0], w - rear.shape[1], 3), np.float32) + 0.05 if rear.shape[1] < w else None
        rows = [arts[0], np.zeros((12, w, 3), np.float32), arts[1], np.zeros((12, w, 3), np.float32),
                np.concatenate([rear, pad], 1) if pad is not None else rear[:, :w]]
        p.save_png(np.concatenate(rows), os.path.join(sheet, "arte_chefe_ryu.png"))
        print("T313_SHEET", os.path.join(sheet, "arte_chefe_ryu.png"), k)


main()
