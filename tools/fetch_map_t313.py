#!/usr/bin/env python
"""T-313: baixa os DADOS PÚBLICOS do mapa da Campanha para blender/renders/t313_src/ (fora do Git):
  - Natural Earth 1:10m "land" (contorno da costa; domínio público): ne_10m_land.geojson
  - Terrain Tiles (AWS Open Data / Tilezen, formato "terrarium"): relevo de SRTM e GMTED2010 (USGS/NASA, domínio
    público) e ETOPO1 (NOAA, domínio público) no mar; só os ladrilhos das duas vistas do jogo.
Créditos em docs/CREDITOS_MAPA.md. Depois: blender -b --factory-startup -P blender/scripts/build_t313_map.py

Uso (raiz do projeto, Python do sistema, só biblioteca padrão):  python -I tools/fetch_map_t313.py [--force]
"""
import math
import os
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "blender", "renders", "t313_src")
NE_URL = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_land.geojson"
TILE_URL = "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png"
# vista: (lon0, lat0, dlon, dlat, zoom dos ladrilhos) -- os MESMOS números de RoadMap.JAPAN_RECT / KANTO_RECT
VIEWS = {"japan": (129.8, 32.6, 14.0, 8.0, 7), "kanto": (138.25, 34.85, 2.1, 1.2, 10)}


def tile_range(lon0, lat0, dlon, dlat, z):
    n = 2 ** z

    def tx(lon):
        return int(math.floor((lon + 180.0) / 360.0 * n))

    def ty(lat):
        return int(math.floor((1.0 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2.0 * n))
    return tx(lon0), tx(lon0 + dlon), ty(lat0 + dlat), ty(lat0)


def get(url, path, force):
    if os.path.exists(path) and os.path.getsize(path) > 0 and not force:
        return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "chrome-dynasty-t313-map/1.0"})
    with urllib.request.urlopen(req, timeout=120) as r, open(path + ".part", "wb") as f:
        f.write(r.read())
    os.replace(path + ".part", path)
    return True


def main():
    force = "--force" in sys.argv
    n = 0
    if get(NE_URL, os.path.join(OUT, "ne_10m_land.geojson"), force):
        n += 1
    for name, (lon0, lat0, dlon, dlat, z) in VIEWS.items():
        x0, x1, y0, y1 = tile_range(lon0, lat0, dlon, dlat, z)
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                if get(TILE_URL.format(z=z, x=x, y=y), os.path.join(OUT, "tiles", str(z), "%d_%d.png" % (x, y)), force):
                    n += 1
        print("T313_FETCH %s z=%d x=%d..%d y=%d..%d (%d ladrilhos)" % (name, z, x0, x1, y0, y1, (x1 - x0 + 1) * (y1 - y0 + 1)))
    print("T313_FETCH baixados agora:", n, "pasta:", OUT)


if __name__ == "__main__":
    main()
