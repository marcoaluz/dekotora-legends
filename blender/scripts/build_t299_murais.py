"""T-299: imagens do Marco em docs/Murais/Pinturas -> UMA textura (+ emissao) por imagem em
game/assets/vehicles/dekotora/paint_t299/ (cor .jpg, emissao _emit.png); as pecas (mural, traseira, teto) usam recortes dela (tabela e contas em
`lib/t299_murais.py`). Folhas de revisao por grupo (Animal/Demon/Dragon/Mascara): imagem com os recortes marcados
(mural = ciano, traseira = magenta, teto = amarelo) e a mesma a noite.

Uso (raiz do projeto; normalmente chamado por `python -I tools/import_murais_t299.py`):
  blender -b --factory-startup -P blender/scripts/build_t299_murais.py -- [--only stem1,stem2] [--sheet PASTA_ABS]
      [--grid PASTA_ABS]
  --grid: cada imagem com regua de 10% (para marcar rosto e pontos de brilho). Deterministico (mesma imagem = mesmos bytes).
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402

from lib import paint2d as p  # noqa: E402
from lib import t242_photo as PH  # noqa: E402
from lib import t299_murais as T  # noqa: E402
from lib import t337_compose as K  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
TONE = {"paper": 0.0, "sat": 1.0, "gamma": 1.03, "lo": 0.05, "hi": 99.95, "gain": 0.97}   # ja vem saturada e contrastada


def _args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    get = lambda k, d="": a[a.index(k) + 1] if k in a else d   # noqa: E731
    only = [s for s in get("--only").split(",") if s]
    return {"only": only, "sheet": get("--sheet"), "grid": get("--grid")}


def png_size(path):
    with open(path, "rb") as f:
        b = f.read()
    if b[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack(">II", b[16:24])
    i = 2
    while i < len(b) - 9:                                   # T-303: JPEG (quadro SOF)
        if b[i] != 0xFF:
            i += 1
            continue
        if b[i + 1] in (0xC0, 0xC1, 0xC2):
            h, w = struct.unpack(">HH", b[i + 5:i + 9])
            return w, h
        i += 2 + struct.unpack(">H", b[i + 2:i + 4])[0]
    raise ValueError("tamanho desconhecido: %s" % path)


def color_glow(col, spots):
    """Acende so as cores escolhidas dentro de cada elipse (mesma conta da T-266)."""
    h, w = col.shape[:2]
    ys = (np.arange(h, dtype=np.float32) + 0.5) / h
    xs = (np.arange(w, dtype=np.float32) + 0.5) / h
    X, Y = np.meshgrid(xs, ys)
    out = np.zeros_like(col)
    for fx, fy, rx, ry, target, tol, k in spots:
        u, v = (X - fx * w / h) / rx, (Y - fy) / ry
        inside = PH.smooth(1.0, 0.7, np.sqrt(u * u + v * v))
        if target is None:                                  # lua/sol: a elipse inteira (sem escolher cor)
            m = inside
        else:
            d = np.linalg.norm(col - np.array(target, np.float32), axis=-1)
            m = PH.smooth(tol, tol * 0.45, d) * inside
        out += col * m[..., None] * k
    return out


def _gutters(lum, n, axis_len):
    """Posicoes das separacoes claras perto de k/n (k = 1..n-1): devolve [(ini, fim)] em pixels."""
    out = []
    for k in range(1, n):
        c = int(round(axis_len * k / n))
        lo, hi = c, c
        while lo > c - 40 and lum[lo - 1] > 0.85:
            lo -= 1
        while hi < c + 40 and lum[hi] > 0.85:
            hi += 1
        if hi - lo < 2:                                    # sem separacao clara: corta no meio
            lo, hi = c, c
        out.append((lo, hi))
    return out


def gallery(img, spec):
    """Paineis da galeria (3 x 2 na original) rearrumados em `layout`, cada um com o tamanho de 1/3 x 1/2 da original."""
    H, W = img.shape[:2]
    L = img @ PH.LUMA
    cg = _gutters(L.mean(0), 3, W)
    rg = _gutters(L.mean(1), 2, H)
    xs = [0] + [v for g in cg for v in g] + [W]
    ys = [0] + [v for g in rg for v in g] + [H]
    pw, ph = W / 3.0, H / 2.0
    gw, gh = T.gallery_size(W, H, spec)
    out = np.full((gh, gw, 3), 0.04, np.float32)
    g = spec["gutter"]
    panels = []
    for r in range(2):
        for c in range(3):
            panels.append((xs[2 * c] + 3, ys[2 * r] + 3, xs[2 * c + 1] - 3, ys[2 * r + 1] - 3))   # sem a borda clara
    for rr, row in enumerate(spec["layout"]):
        for cc, idx in enumerate(row):
            x0 = int(round(cc * (pw + g)))
            y0 = int(round(rr * (ph + g)))
            tw, th = int(round(pw)), int(round(ph))
            tw, th = min(tw, gw - x0), min(th, gh - y0)
            out[y0:y0 + th, x0:x0 + tw] = PH.resample(img, panels[idx], tw, th)
    return out, panels


def build_source(stem):
    spec = T.SOURCES[stem]
    path = os.path.join(ROOT, T.src_rel(stem))
    img = PH.load(path)
    if "compose" in spec:                                   # T-337: lateral composta (geometria em T.COMPOSE)
        spots = T.local_glow(spec)
        base = K.compose(img, spec)
    elif "layout" in spec:
        lay, panels = gallery(img, spec)
        # brilho por painel na imagem rearrumada (fracoes do painel)
        gw, gh = lay.shape[1], lay.shape[0]
        pw, ph = img.shape[1] / 3.0, img.shape[0] / 2.0
        spots = []
        for rr, row in enumerate(spec["layout"]):
            for cc, idx in enumerate(row):
                x0, y0 = cc * (pw + spec["gutter"]), rr * (ph + spec["gutter"])
                for fx, fy, rx, ry, col, tol, k in spec["glow_panels"].get(idx, []):
                    spots.append(((x0 + fx * pw) / gw, (y0 + fy * ph) / gh, rx * ph / gh, ry * ph / gh, col, tol, k))
        base = lay
    else:
        spots = T.local_glow(spec)
        base = img
        if "box" in spec:                                   # T-303: so o pedaco sem a tarja preta
            b = spec["box"]
            H, W = img.shape[:2]
            base = PH.resample(img, (b[0] * W, b[1] * H, b[2] * W, b[3] * H),
                               int(round(W * (b[2] - b[0]))), int(round(H * (b[3] - b[1]))))
    tw, th = T.tex_size(base.shape[1], base.shape[0], spec.get("max"))
    col = PH.tone(PH.resample(base, (0, 0, base.shape[1], base.shape[0]), tw, th), **TONE)
    glow = color_glow(col, spots)
    em = np.clip(p.downsample(col * T.DIM + glow, T.EMIT_SCALE), 0, 1)
    stem_path = os.path.join(ROOT, T.out_dir(stem), stem)
    os.makedirs(os.path.dirname(stem_path), exist_ok=True)
    save_jpg(col, stem_path + ".jpg", quality=T.JPG_QUALITY)   # cor em JPG: Git 5x menor; o APK leva o ETC2 (mesmo peso)
    p.save_png(em, stem_path + "_emit.png", filtered=True)
    print(f"[t299] {stem}: {tw}x{th} <- {spec['src']}")
    return col, em


# ------------------------------------------------------------------------------------------------ folhas
def _frame(a, x, y, w, h, color, t=4):
    H, W = a.shape[:2]
    x0, y0, x1, y1 = int(x * W), int(y * H), int((x + w) * W) - 1, int((y + h) * H) - 1
    c = np.array(color, np.float32)
    a[y0:y0 + t, x0:x1 + 1] = c
    a[y1 - t + 1:y1 + 1, x0:x1 + 1] = c
    a[y0:y1 + 1, x0:x0 + t] = c
    a[y0:y1 + 1, x1 - t + 1:x1 + 1] = c


KIND_COLOR = {"mural": (0.1, 0.95, 1.0), "rear": (1.0, 0.2, 0.85), "roof": (1.0, 0.9, 0.1)}


def _fit_w(a, w):
    return PH.resample(a, (0, 0, a.shape[1], a.shape[0]), w, max(1, int(round(w * a.shape[0] / a.shape[1]))))


def sheet_rows(stem, col, em, src_wh):
    """Uma linha por imagem: dia com os recortes principais marcados | noite."""
    day = col.copy()
    for pc in T.PIECES:
        for side, (s, flip, cell) in T.sides(pc).items():
            if s != stem:
                continue
            a = T.arts(pc["kind"], s, flip, src_wh[0], src_wh[1], cell)[0]
            x, y, w, h = a["crop"]
            _frame(day, x, y, w, h, KIND_COLOR[pc["kind"]], t=5 if pc["kind"] == "mural" else 3)
    nite = PH.night(col, em)
    a, b = _fit_w(day, 760), _fit_w(nite, 760)
    return np.concatenate([a, np.full((a.shape[0], 10, 3), 0.08, np.float32), b], 1)


def save_jpg(arr, path, quality=86):
    import bpy
    a = np.clip(np.asarray(arr, np.float32), 0, 1)
    h, w = a.shape[:2]
    rgba = np.concatenate([a[::-1], np.ones((h, w, 1), np.float32)], -1)
    img = bpy.data.images.new("t299_sheet", w, h, alpha=False)
    try:
        img.colorspace_settings.name = "sRGB"
        img.pixels.foreach_set(rgba.ravel())
        img.filepath_raw = path
        img.file_format = "JPEG"
        try:
            img.save(quality=quality)
        except TypeError:
            img.save()
    finally:
        bpy.data.images.remove(img)


def grid_img(col):
    out = col.copy()
    H, W = out.shape[:2]
    for k in range(1, 10):
        x, y = int(W * k / 10), int(H * k / 10)
        out[:, x:x + 2] = (1, 1, 0) if k == 5 else (1, 1, 1)
        out[y:y + 2, :] = (1, 1, 0) if k == 5 else (1, 1, 1)
    return out


def main():
    a = _args()
    stems = a["only"] or list(T.SOURCES)
    rows = {}
    for stem in stems:
        col, em = build_source(stem)
        src = os.path.join(ROOT, T.src_rel(stem))
        wh = png_size(src)
        g = T.SOURCES[stem]["group"]
        rows.setdefault(g, []).append(sheet_rows(stem, col, em, wh))
        if a["grid"]:
            os.makedirs(a["grid"], exist_ok=True)
            save_jpg(grid_img(col), os.path.join(a["grid"], stem + "_grade.jpg"))
    if a["sheet"]:
        os.makedirs(a["sheet"], exist_ok=True)
        for g, items in rows.items():
            wmax = max(r.shape[1] for r in items)
            items = [np.pad(r, ((0, 12), (0, wmax - r.shape[1]), (0, 0)), constant_values=0.08) for r in items]
            save_jpg(np.concatenate(items, 0), os.path.join(a["sheet"], "recortes_%s.jpg" % g.lower()))
    print(f"[t299] OK: {len(stems)} imagem(ns)")


main()
