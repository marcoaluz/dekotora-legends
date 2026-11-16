# -*- coding: utf-8 -*-
"""T-432: graficos PNG do simulador SEM bibliotecas de fora (o PC nao tem numpy/matplotlib): um canvas RGB em memoria,
linhas, retangulos, uma fonte 5x7 propria (MAIUSCULAS sem acento) e o PNG gravado com zlib + struct."""
import struct
import zlib

_F = {
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"], "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"], "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"], "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
    "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"], "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"], "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"], "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "C": ["01110", "10001", "10000", "10000", "10000", "10001", "01110"], "D": ["11100", "10010", "10001", "10001", "10001", "10010", "11100"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"], "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "G": ["01110", "10001", "10000", "10111", "10001", "10001", "01111"], "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
    "I": ["01110", "00100", "00100", "00100", "00100", "00100", "01110"], "J": ["00111", "00010", "00010", "00010", "00010", "10010", "01100"],
    "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"], "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"], "N": ["10001", "10001", "11001", "10101", "10011", "10001", "10001"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"], "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "Q": ["01110", "10001", "10001", "10001", "10101", "10010", "01101"], "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"], "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"], "V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
    "W": ["10001", "10001", "10001", "10101", "10101", "10101", "01010"], "X": ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
    "Y": ["10001", "10001", "01010", "00100", "00100", "00100", "00100"], "Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
    " ": ["00000"] * 7, ".": ["00000", "00000", "00000", "00000", "00000", "01100", "01100"],
    ",": ["00000", "00000", "00000", "00000", "01100", "00100", "01000"], ":": ["00000", "01100", "01100", "00000", "01100", "01100", "00000"],
    "/": ["00001", "00010", "00010", "00100", "01000", "01000", "10000"], "%": ["11001", "11010", "00010", "00100", "01000", "01011", "10011"],
    "-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"], "(": ["00010", "00100", "01000", "01000", "01000", "00100", "00010"],
    ")": ["01000", "00100", "00010", "00010", "00010", "00100", "01000"], "+": ["00000", "00100", "00100", "11111", "00100", "00100", "00000"],
    "=": ["00000", "00000", "11111", "00000", "11111", "00000", "00000"],
}
CORES = {"casual": (231, 76, 60), "regular": (241, 196, 15), "intenso": (52, 152, 219)}
FUNDO = (24, 22, 32)
GRADE = (58, 54, 72)
TEXTO = (230, 230, 235)


class Canvas:
    def __init__(self, w, h, bg=FUNDO):
        self.w, self.h = w, h
        self.px = bytearray(bytes(bg) * (w * h))

    def dot(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            i = (y * self.w + x) * 3
            self.px[i:i + 3] = bytes(c)

    def rect(self, x0, y0, x1, y1, c):
        for y in range(max(0, int(y0)), min(self.h, int(y1))):
            i = (y * self.w + max(0, int(x0))) * 3
            n = max(0, min(self.w, int(x1)) - max(0, int(x0)))
            self.px[i:i + 3 * n] = bytes(c) * n

    def line(self, x0, y0, x1, y1, c, t=2, dash=0):
        dx, dy = x1 - x0, y1 - y0
        n = int(max(abs(dx), abs(dy), 1))
        for k in range(n + 1):
            if dash and (k // dash) % 2 == 1:
                continue
            x = round(x0 + dx * k / n)
            y = round(y0 + dy * k / n)
            for a in range(-(t // 2), t - t // 2):
                for b in range(-(t // 2), t - t // 2):
                    self.dot(x + a, y + b, c)

    def text(self, x, y, s, c=TEXTO, k=2):
        for ch in str(s).upper():
            g = _F.get(ch, _F[" "])
            for r, row in enumerate(g):
                for q, bit in enumerate(row):
                    if bit == "1":
                        self.rect(x + q * k, y + r * k, x + q * k + k, y + r * k + k, c)
            x += 6 * k
        return x

    def save(self, path):
        raw = b"".join(b"\x00" + bytes(self.px[y * self.w * 3:(y + 1) * self.w * 3]) for y in range(self.h))

        def chunk(tag, data):
            return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)
        with open(path, "wb") as f:
            f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", self.w, self.h, 8, 2, 0, 0, 0))
                    + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def _nice(v):
    for s in (1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000, 1000000):
        if v / s <= 6:
            return s
    return 10 ** len(str(int(v)))


def linhas(path, titulo, series, campo, xmax, ylabel):
    """series: {(cenario, perfil): [ {dia, campo...} ]}. Atual = tracejado, proposta = cheio."""
    W, H, L, R, T, B = 1100, 620, 90, 30, 60, 90
    cv = Canvas(W, H)
    ymax = max(max((r[campo] for r in s if r["dia"] <= xmax), default=1) for s in series.values()) or 1
    ys = _nice(ymax)
    ymax = ys * (int(ymax / ys) + 1)
    xs = _nice(xmax)
    X = lambda d: L + (W - L - R) * d / xmax           # noqa: E731
    Y = lambda v: H - B - (H - T - B) * v / ymax       # noqa: E731
    for k in range(0, int(ymax) + 1, ys):
        cv.line(L, Y(k), W - R, Y(k), GRADE, 1)
        cv.text(4, Y(k) - 7, _fmt(k), k=2)
    for d in range(0, int(xmax) + 1, xs):
        cv.line(X(d), T, X(d), H - B, GRADE, 1)
        cv.text(X(d) - 10, H - B + 10, str(d), k=2)
    cv.text(L, 18, titulo, k=3)
    cv.text(W // 2 - 60, H - B + 36, "DIAS DE JOGO", k=2)
    cv.text(L + 6, T + 6, ylabel, k=2)
    for (cen, pf), s in series.items():
        pts = [(X(r["dia"]), Y(r[campo])) for r in s if r["dia"] <= xmax]
        for a, b in zip(pts, pts[1:]):
            cv.line(a[0], a[1], b[0], b[1], CORES[pf], 3, dash=6 if cen == "atual" else 0)
    x = L
    for pf in ("casual", "regular", "intenso"):
        cv.rect(x, H - 28, x + 26, H - 22, CORES[pf])
        x = cv.text(x + 32, H - 32, pf, k=2) + 24
    cv.text(x + 10, H - 32, "TRACEJADO = HOJE   CHEIO = PROPOSTA", k=2)
    cv.save(path)


def barras(path, titulo, resumo, marco):
    W, H = 1100, 520
    cv = Canvas(W, H)
    cv.text(30, 18, titulo, k=3)
    vals = [(r["cenario"], r["perfil"], r[marco]["dias"]) for r in resumo]
    vmax = max((v or 0) for _, _, v in vals) or 1
    y = 80
    for cen in ("atual", "proposta"):
        cv.text(30, y, "HOJE" if cen == "atual" else "PROPOSTA", k=2)
        y += 26
        for c2, pf, v in vals:
            if c2 != cen:
                continue
            cv.text(30, y + 4, pf, k=2)
            w = 0 if v is None else (W - 330) * v / vmax
            cv.rect(180, y, 180 + max(w, 2), y + 26, CORES[pf])
            cv.text(190 + w, y + 6, ("NAO CHEGA" if v is None else _fmt(v) + " DIAS"), k=2)
            y += 40
        y += 20
    cv.save(path)


def _fmt(v):
    v = float(v)
    if v >= 1e6:
        return ("%.1fM" % (v / 1e6)).replace(".", ",")
    if v >= 1e4:
        return "%dK" % round(v / 1e3)
    return str(int(v)) if v == int(v) else ("%.1f" % v).replace(".", ",")


def gerar(series, pasta, resumo=None):
    xmax = max(r["dia"] for s in series.values() for r in s)
    xmax = min(xmax, 240)
    linhas(pasta + "/grafico_pecas.png", "PECAS DA LOJA COMPRADAS (DE 259)", series, "pecas", xmax, "PECAS")
    linhas(pasta + "/grafico_destaque.png", "DESTAQUE DO CAMINHAO", series, "destaque", xmax, "DESTAQUE")
    linhas(pasta + "/grafico_saldo.png", "SALDO NO FIM DO DIA (IENES)", series, "saldo", xmax, "IENES")
    if resumo:
        barras(pasta + "/grafico_caminhao_completo.png", "DIAS ATE O CAMINHAO COMPLETO", resumo, "caminhao_completo")
        barras(pasta + "/grafico_colecao.png", "DIAS ATE A COLECAO 100%", resumo, "colecao_100")
