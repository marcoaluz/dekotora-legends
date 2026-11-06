"""T-313: texturas do mapa da Campanha ("Escolha a rodovia") feitas de DADOS PÚBLICOS, processadas aqui (numpy):
  - costa: Natural Earth 1:10m land (domínio público), rasterizada com antisserrilhado;
  - relevo: Terrain Tiles "terrarium" (SRTM/GMTED2010 da USGS/NASA e ETOPO1 da NOAA, domínio público), sombreado
    (luz do noroeste, exagero vertical), terra verde-marrom por altitude, neve no alto, mar azul pela profundidade.
Nada copiado do jogo original: o estilo é nosso (cores, sombra, contorno dourado-claro da costa, leve granulado).

Uso (raiz do projeto, depois de `python -I tools/fetch_map_t313.py`):
  blender -b --factory-startup -P blender/scripts/build_t313_map.py -- [--only japan,kanto] [--w 1024]
Saídas: game/assets/ui/map/{japan,kanto}_relief.png + .json (limites lon/lat = RoadMap.JAPAN_RECT / KANTO_RECT).
Determinístico. Créditos: docs/CREDITOS_MAPA.md.
"""
import json
import math
import os
import sys

import bpy
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "blender", "renders", "t313_src")
OUT = os.path.join(ROOT, "game", "assets", "ui", "map")
LAT_REF = 36.0
# nome: (lon0, lat0, dlon, dlat, zoom dos ladrilhos, exagero do relevo, contorno px)
VIEWS = {"japan": (129.8, 32.6, 14.0, 8.0, 7, 9.0, 1.2), "kanto": (138.25, 34.85, 2.1, 1.2, 10, 3.2, 1.6)}

LAND = [(-50, "#4f7a3c"), (0, "#5b8640"), (150, "#7a9446"), (450, "#8f8b4c"), (900, "#8d6f45"), (1600, "#7d5c3e"),
        (2400, "#a3907a"), (3000, "#f2f2ee")]
SEA = [(-6000, "#0a2350"), (-2000, "#103a72"), (-400, "#1b5a98"), (-60, "#2f7bb8"), (0, "#4a95c8")]


def hexc(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)


def ramp(v, stops):
    xs = np.array([s[0] for s in stops], np.float32)
    cs = np.stack([hexc(s[1]) for s in stops])
    out = np.zeros(v.shape + (3,), np.float32)
    for c in range(3):
        out[..., c] = np.interp(v, xs, cs[:, c])
    return out


def load_png(path):
    img = bpy.data.images.load(path, check_existing=False)
    img.colorspace_settings.name = "Non-Color"
    w, h = img.size
    px = np.array(img.pixels[:], np.float32).reshape(h, w, 4)[::-1]   # top row first
    bpy.data.images.remove(img)
    return px


def mosaic(z, x0, x1, y0, y1):
    rows = []
    for y in range(y0, y1 + 1):
        row = []
        for x in range(x0, x1 + 1):
            px = load_png(os.path.join(SRC, "tiles", str(z), "%d_%d.png" % (x, y)))
            rgb = np.round(px[..., :3] * 255.0)
            row.append(rgb[..., 0] * 256.0 + rgb[..., 1] + rgb[..., 2] / 256.0 - 32768.0)   # terrarium -> metres
        rows.append(np.concatenate(row, 1))
    return np.concatenate(rows, 0)


def merc_px(lon, lat, z):
    n = 2 ** z * 256.0
    x = (lon + 180.0) / 360.0 * n
    y = (1.0 - np.arcsinh(np.tan(np.radians(lat))) / math.pi) / 2.0 * n
    return x, y


def bilinear(a, x, y):
    x = np.clip(x, 0, a.shape[1] - 1.001)
    y = np.clip(y, 0, a.shape[0] - 1.001)
    x0 = np.floor(x).astype(np.int32)
    y0 = np.floor(y).astype(np.int32)
    fx = x - x0
    fy = y - y0
    return (a[y0, x0] * (1 - fx) * (1 - fy) + a[y0, x0 + 1] * fx * (1 - fy) + a[y0 + 1, x0] * (1 - fx) * fy
            + a[y0 + 1, x0 + 1] * fx * fy)


def rings_in(bbox):
    with open(os.path.join(SRC, "ne_10m_land.geojson"), encoding="utf-8") as f:
        gj = json.load(f)
    lon0, lat0, lon1, lat1 = bbox
    out = []
    for feat in gj["features"]:
        g = feat["geometry"]
        polys = g["coordinates"] if g["type"] == "MultiPolygon" else [g["coordinates"]]
        for poly in polys:
            for ring in poly:
                r = np.array(ring, np.float64)
                if r[:, 0].max() < lon0 or r[:, 0].min() > lon1 or r[:, 1].max() < lat0 or r[:, 1].min() > lat1:
                    continue
                out.append(r)
    return out


def rasterize(rings, W, H, lon0, lat1, dlon, dlat, ss=3):
    """Máscara de terra (even-odd, por linha de varredura) com `ss` x `ss` amostras por pixel."""
    w, h = W * ss, H * ss
    edges = []
    for r in rings:
        x = (r[:, 0] - lon0) / dlon * w
        y = (lat1 - r[:, 1]) / dlat * h
        edges.append(np.stack([x[:-1], y[:-1], x[1:], y[1:]], 1))
    e = np.concatenate(edges, 0)
    e = e[e[:, 1] != e[:, 3]]
    m = np.zeros((h, w), np.uint8)
    ylo = np.minimum(e[:, 1], e[:, 3])
    yhi = np.maximum(e[:, 1], e[:, 3])
    order = np.argsort(ylo)
    e, ylo, yhi = e[order], ylo[order], yhi[order]
    cols = np.arange(w) + 0.5
    for j in range(h):
        yc = j + 0.5
        k = np.searchsorted(ylo, yc, side="right")
        sel = yhi[:k] > yc
        if not sel.any():
            continue
        ee = e[:k][sel]
        xs = np.sort(ee[:, 0] + (yc - ee[:, 1]) * (ee[:, 2] - ee[:, 0]) / (ee[:, 3] - ee[:, 1]))
        cnt = np.searchsorted(xs, cols)
        m[j] = (cnt % 2 == 1)
    return m.reshape(H, ss, W, ss).mean(axis=(1, 3)).astype(np.float32)


def hillshade(elev, px_m_x, px_m_y, exag, az=315.0, alt=42.0):
    gy, gx = np.gradient(elev * exag)
    gx /= px_m_x
    gy /= px_m_y
    slope = np.arctan(np.hypot(gx, gy))
    aspect = np.arctan2(-gx, gy)
    zen = math.radians(90.0 - alt)
    azr = math.radians(360.0 - az + 90.0)
    s = np.cos(zen) * np.cos(slope) + np.sin(zen) * np.sin(slope) * np.cos(azr - aspect)
    return np.clip(s, 0.0, 1.0)


def blur(a, r):
    if r <= 0:
        return a
    hw = int(math.ceil(r * 2.0))
    k = np.exp(-0.5 * (np.arange(-hw, hw + 1) / r) ** 2)
    k /= k.sum()
    pad = len(k) // 2
    b = np.pad(a, ((0, 0), (pad, pad)), mode="edge")
    a = np.stack([np.convolve(row, k, mode="valid") for row in b])
    b = np.pad(a, ((pad, pad), (0, 0)), mode="edge")
    return np.stack([np.convolve(col, k, mode="valid") for col in b.T]).T


def save_png(rgb, path):
    h, w, _ = rgb.shape
    img = bpy.data.images.new("t313_map", w, h, alpha=False)
    rgba = np.concatenate([np.clip(rgb, 0, 1), np.ones((h, w, 1), np.float32)], 2)[::-1]
    img.pixels.foreach_set(rgba.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def build(name, W):
    lon0, lat0, dlon, dlat, z, exag, coast_px = VIEWS[name]
    lat1 = lat0 + dlat
    H = int(round(W * dlat / (dlon * math.cos(math.radians(LAT_REF)))))
    n = 2 ** z
    x0 = int(math.floor((lon0 + 180.0) / 360.0 * n))
    x1 = int(math.floor((lon0 + dlon + 180.0) / 360.0 * n))
    y0 = int(math.floor((1.0 - math.asinh(math.tan(math.radians(lat1))) / math.pi) / 2.0 * n))
    y1 = int(math.floor((1.0 - math.asinh(math.tan(math.radians(lat0))) / math.pi) / 2.0 * n))
    big = mosaic(z, x0, x1, y0, y1)
    lon = lon0 + (np.arange(W) + 0.5) / W * dlon
    lat = lat1 - (np.arange(H) + 0.5) / H * dlat
    LON, LAT = np.meshgrid(lon, lat)
    mx, my = merc_px(LON, LAT, z)
    elev = bilinear(big, mx - x0 * 256.0, my - y0 * 256.0)
    land = rasterize(rings_in((lon0, lat0, lon0 + dlon, lat1)), W, H, lon0, lat1, dlon, dlat)
    px_m_x = dlon / W * 111320.0 * math.cos(math.radians(LAT_REF))
    px_m_y = dlat / H * 110540.0
    shade = hillshade(np.maximum(elev, 0.0), px_m_x, px_m_y, exag)
    sea_shade = hillshade(np.minimum(elev, 0.0), px_m_x, px_m_y, exag * 0.35)
    flat = math.cos(math.radians(90.0 - 42.0))                     # shade of flat ground
    land_rgb = ramp(np.maximum(elev, 0.0), LAND) * (0.62 + 0.62 * (shade - flat) / max(1.0 - flat, 1e-3) + 0.38)[..., None]
    sea_rgb = ramp(np.minimum(elev, -1.0), SEA) * (0.85 + 0.3 * (sea_shade - flat))[..., None]
    near = blur(land, 2.5)                                           # light shallow water along the coast
    sea_rgb = sea_rgb * (1.0 - 0.35 * near[..., None]) + hexc("#6fb5de") * (0.35 * near[..., None])
    rgb = sea_rgb * (1.0 - land[..., None]) + land_rgb * land[..., None]
    edge = np.clip(np.abs(blur(land, coast_px) - 0.5) * -4.0 + 1.0, 0.0, 1.0) * (1.0 - land * 0.6)
    rgb = rgb * (1.0 - 0.55 * edge[..., None]) + hexc("#f4e6b8") * (0.55 * edge[..., None])   # light coast line
    rng = np.random.default_rng(313)
    rgb *= (1.0 + (rng.random((H, W)) - 0.5) * 0.035)[..., None]      # paper grain (stylised, hides banding)
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + "_relief.png")
    save_png(rgb.astype(np.float32), path)
    meta = {"rect": [lon0, lat0, dlon, dlat], "size": [W, H], "lat_ref": LAT_REF, "projection": "equirectangular",
            "sources": ["Natural Earth 1:10m land (public domain)",
                        "Terrain Tiles terrarium z%d: SRTM/GMTED2010 (USGS/NASA, public domain), ETOPO1 (NOAA, public domain)" % z]}
    with open(os.path.join(OUT, name + "_relief.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
    print("T313_MAP %s %dx%d elev %.0f..%.0f m land %.1f%% -> %s" % (name, W, H, elev.min(), elev.max(), land.mean() * 100, path))


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    only = a[a.index("--only") + 1].split(",") if "--only" in a else list(VIEWS)
    W = int(a[a.index("--w") + 1]) if "--w" in a else 1024
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name in only:
        build(name, W)


main()
