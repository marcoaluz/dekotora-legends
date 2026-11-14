"""T-398: texturas de TECIDO da lona estampada (repetem sem emenda), em Python puro (sem numpy/Pillow).

Uso (raiz do projeto): python -I tools/gen_tarp_fabric_t398.py
Saida (game/assets/vehicles/dekotora/tarp_t398/):
  fabric_detail.png      RGBA 256x256: RGB = multiplicador da arte (0,9..1: trama e manchas leves do tecido), A = 255
                         (no StandardMaterial3D a alfa do "detail" diz quanto do detalhe vale: cheio)
  fabric_detail_nrm.png  RGB 256x256: mapa de normais (convencao OpenGL, Y para cima) das rugas e da trama
Um ladrilho = TILE_M metros na lona (TarpSkin.DETAIL_TILE). Deterministico (mesma saida sempre).
"""
import math
import os
import struct
import zlib

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
OUT = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "tarp_t398")
N = 256
# rugas: (frequencia em x, frequencia em y, amplitude, fase); inteiras = o ladrilho emenda sem costura. Mais rugas
# "em pe" (variam em x: a lona pendurada enruga de cima para baixo) e algumas deitadas/diagonais.
CREASES = [(3, 1, 1.0, 0.3), (5, 1, 0.7, 1.7), (2, 3, 0.55, 2.9), (7, 2, 0.45, 0.8), (4, -3, 0.4, 4.1),
           (9, 1, 0.3, 5.2), (1, 4, 0.35, 3.3), (11, -2, 0.22, 0.4)]
WEAVE = 64          # fios por ladrilho em cada direcao
NRM_K = 1.3         # forca do relevo


def height(x, y):
    """Altura 0..1 do tecido no ponto (x, y) do ladrilho (0..1). Rugas = 1 - |sen| (crista fina, vale largo)."""
    h = 0.0
    amp = 0.0
    for fx, fy, a, ph in CREASES:
        s = math.sin(2.0 * math.pi * (fx * x + fy * y) + ph)
        h += a * (1.0 - abs(s)) ** 2
        amp += a
    h /= amp
    w = 0.5 + 0.5 * math.sin(2.0 * math.pi * WEAVE * x) * math.sin(2.0 * math.pi * WEAVE * y)
    return 0.95 * h + 0.05 * w, h, w


def png(path, w, h, rows, channels):
    raw = b"".join(b"\x00" + bytes(r) for r in rows)
    ct = 6 if channels == 4 else 2

    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, ct, 0, 0, 0))
    data += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(data)


def main():
    os.makedirs(OUT, exist_ok=True)
    hm = [[height(i / N, j / N) for i in range(N)] for j in range(N)]
    alb, nrm = [], []
    for j in range(N):
        ra, rn = [], []
        for i in range(N):
            hh, crease, weave = hm[j][i]
            dx = hm[j][(i + 1) % N][0] - hm[j][(i - 1) % N][0]
            dy = hm[(j + 1) % N][i][0] - hm[(j - 1) % N][i][0]
            nx, ny, nz = -dx * NRM_K * N / 32.0, dy * NRM_K * N / 32.0, 1.0   # (v da imagem cresce para baixo)
            ln = math.sqrt(nx * nx + ny * ny + nz * nz)
            rn += [int(round((nx / ln * 0.5 + 0.5) * 255)), int(round((ny / ln * 0.5 + 0.5) * 255)),
                   int(round((nz / ln * 0.5 + 0.5) * 255))]
            m = 0.93 + 0.06 * crease + 0.025 * (weave - 0.5)
            g = max(0, min(255, int(round(m * 255))))
            ra += [g, g, g, 255]
        alb.append(ra)
        nrm.append(rn)
    png(os.path.join(OUT, "fabric_detail.png"), N, N, alb, 4)
    png(os.path.join(OUT, "fabric_detail_nrm.png"), N, N, nrm, 3)
    print("[t398] tecido: %s (fabric_detail.png, fabric_detail_nrm.png)" % OUT)


main()
