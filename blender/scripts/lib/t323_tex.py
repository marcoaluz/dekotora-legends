"""T-323: texturas do menu (casinha de Fretes e loja da Campanha), só numpy, determinísticas.

  props.png    1024 = atlas 4x4 de células de 256 px com a cor dos objetos dos pacotes (palete, sacos no palete,
               tambores azuis, caixote, caçamba, ar-condicionado, quadro elétrico, caixa de papelão, caixas plásticas
               cinza/azul/amarela, saco plástico, tambor vermelho) + células nossas (embalagens das estantes)
  siding.png   512  = chapa pintada da casinha pré-fabricada (2 painéis de 0,9 m, 2,6 m de altura: sujeira embaixo,
               escorridos de ferrugem, juntas verticais), repete em u
  wood.png     512  = tábuas (tampo da mesa, prateleiras, balcão), repete nos dois sentidos
  decals.png   1024 = atlas de decalques: tela do computador, calendário, relógio, lombadas de pastas, quadro branco,
               papéis de aviso, cartazes, rótulo da lata de café, faces das embalagens, face do letreiro luminoso
Cada célula é devolvida como retângulo UV (u0, v0, u1, v1) com v para CIMA (convenção do Blender).
"""
from __future__ import annotations

import os

import bpy
import numpy as np

from . import paint2d as P2

PROPS = 1024
CELL = 256


def load_rgb(path: str, size: int) -> np.ndarray:
    """Imagem (linha 0 = topo, sRGB 0..1) reduzida para size x size por média de blocos."""
    im = bpy.data.images.load(path)
    im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    a = np.zeros(w * h * 4, np.float32)
    im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    a = a.reshape(h, w, 4)[::-1, :, :3]
    if w != h:
        s = max(w, h)
        b = np.zeros((s, s, 3), np.float32)
        b[:h, :w] = a
        a, w, h = b, s, s
    k = max(1, w // size)
    a = a[: (h // k) * k, : (w // k) * k].reshape(h // k, k, w // k, k, 3).mean((1, 3))
    if a.shape[0] != size:                                    # menor que a célula: repete o pixel
        r = size // a.shape[0]
        a = np.kron(a, np.ones((r, r, 1), np.float32))
    return a


def _noise(shape, seed, scale):
    rng = np.random.default_rng(seed)
    n = rng.random((shape[0] // scale + 2, shape[1] // scale + 2)).astype(np.float32)
    n = np.kron(n, np.ones((scale, scale), np.float32))[:shape[0], :shape[1]]
    for _ in range(3):
        n = (n + np.roll(n, 1, 0) + np.roll(n, -1, 0) + np.roll(n, 1, 1) + np.roll(n, -1, 1)) / 5.0
    return n


class Atlas:
    """Atlas quadrado de células de tamanho livre (alocação em linhas)."""

    def __init__(self, size: int):
        self.size = size
        self.img = np.zeros((size, size, 3), np.float32)
        self.cells: dict = {}
        self._x = self._y = self._row = 0

    def put(self, name: str, arr: np.ndarray, pad: int = 4):
        h, w = arr.shape[:2]
        if self._x + w > self.size:
            self._x, self._y, self._row = 0, self._y + self._row, 0
        x, y = self._x, self._y
        assert y + h <= self.size, "atlas cheio: " + name
        self.img[y:y + h, x:x + w] = arr
        self._x += w
        self._row = max(self._row, h)
        s = float(self.size)
        self.cells[name] = ((x + pad) / s, 1.0 - (y + h - pad) / s, (x + w - pad) / s, 1.0 - (y + pad) / s)
        return self.cells[name]

    def save(self, path: str):
        P2.save_png(self.img, path, filtered=True)


# ------------------------------------------------------------------------------------------------ objetos
def tint(a: np.ndarray, col) -> np.ndarray:
    lum = a.mean(2, keepdims=True)
    return np.clip(lum / max(float(lum.mean()), 1e-3) * np.asarray(col, np.float32) * 1.0, 0, 1)


def props_atlas(src: str, out_png: str) -> dict:
    """Atlas dos objetos dos pacotes (cor só; normal/rugosidade não vão para o celular)."""
    U = os.path.join(src, "Industrial+Map", "Industrial Map")
    S = os.path.join(src, "Storage_Solutions_FBX", "Storage_Solutions_Textures")
    at = Atlas(PROPS)
    tex = {
        "pallet": os.path.join(U, "Other_props", "Palets", "Palet_v1", "Source", "Palet_v1.tga"),
        "bags": os.path.join(U, "Other_props", "Palets", "Bags_on_pallet_v1", "Source", "Bags_on_pallet_v1.tga"),
        "drums": os.path.join(U, "Barrels", "Barrel_v2", "Source", "Barrel_v2.tga"),
        "crate": os.path.join(U, "Boxes", "Wooden_box_v1", "Source", "Wooden_box_v1.tga"),
        "dumpster": os.path.join(U, "Dumpsters", "Dumpsters_v1", "Source", "Dumpsters_v1.tga"),
        "aircon": os.path.join(U, "Other_props", "Conditioners", "Conditioner_v1", "Source", "Conditioner_v1.tga"),
        "ebox": os.path.join(U, "Other_props", "Electric_box", "Electric_box_v1", "Source", "Electric_box_v1.tga"),
        "barrel_red": os.path.join(U, "Barrels", "Barrel_v1", "Source", "Barrel_v1.tga"),
        "cardboard": os.path.join(S, "CardboardBox01_AL.png"),
        "plastic_grey": os.path.join(S, "PlasticBox_AL.png"),
        "bag": os.path.join(S, "PlasticBag_AL.png"),
    }
    for name, path in tex.items():
        at.put(name, load_rgb(path, CELL))
    grey = load_rgb(tex["plastic_grey"], CELL)
    at.put("plastic_blue", tint(grey, (0.16, 0.36, 0.72)))
    at.put("plastic_yellow", tint(grey, (0.92, 0.72, 0.12)))
    at.put("plastic_green", tint(grey, (0.18, 0.55, 0.32)))
    at.put("packs", packs_cell(CELL))
    at.save(out_png)
    return at.cells


def packs_cell(n: int) -> np.ndarray:
    """4x4 faces de embalagens (salgadinho, bebida, peças de caminhão, lâmpadas...): só formas e cores, sem marca."""
    out = np.zeros((n, n, 3), np.float32)
    k = n // 4
    rng = np.random.default_rng(323)
    pal = [P2.hexc(h) for h in ("#d8262e", "#f2b705", "#1f6fd1", "#11a35a", "#f06a1d", "#ffffff", "#7a2bbf", "#0f2b5c",
                                "#e83f8c", "#00a3b4", "#222222", "#c9b28a")]
    Y, X = np.mgrid[0:k, 0:k] / float(k)
    for i in range(16):
        r, c = divmod(i, 4)
        a, b, d = pal[rng.integers(len(pal))], pal[rng.integers(len(pal))], pal[rng.integers(len(pal))]
        cell = np.ones((k, k, 3), np.float32) * a
        kind = i % 4
        if kind == 0:
            cell[(Y > 0.55) & (Y < 0.75)] = b
            cell[np.hypot(X - 0.5, Y - 0.35) < 0.18] = d
        elif kind == 1:
            cell[np.abs(X - Y) < 0.12] = b
            cell[(Y > 0.8)] = d
        elif kind == 2:
            cell[(X > 0.12) & (X < 0.88) & (Y > 0.2) & (Y < 0.5)] = np.array([0.97, 0.97, 0.95])
            cell[(X > 0.18) & (X < 0.82) & (Y > 0.28) & (Y < 0.42)] = b
            cell[Y > 0.7] = d
        else:
            cell[(np.abs(X - 0.5) < 0.08) | (np.abs(Y - 0.5) < 0.08)] = b
            cell[np.hypot(X - 0.5, Y - 0.5) < 0.12] = d
        cell *= (0.92 + 0.08 * (1 - Y))[..., None]
        out[r * k:(r + 1) * k, c * k:(c + 1) * k] = cell
    return out


# ------------------------------------------------------------------------------------------------ chapa e madeira
def siding(n: int = 512) -> np.ndarray:
    """2 painéis de 0,9 m (u 0..1 = 1,8 m) x 2,6 m (v 0..1): creme, juntas, sujeira embaixo, escorridos de ferrugem."""
    Y, X = np.mgrid[0:n, 0:n] / float(n)                     # Y = 0 topo
    base = P2.hexc("#d6cfb9")
    col = np.ones((n, n, 3), np.float32) * base
    col *= (0.93 + 0.08 * _noise((n, n), 11, 40))[..., None]
    col *= (0.97 + 0.03 * _noise((n, n), 12, 4))[..., None]
    rib = 0.5 + 0.5 * np.cos(Y * 2.6 / 0.12 * 2 * np.pi)          # nervuras rasas a cada 12 cm
    col *= (0.975 + 0.025 * rib)[..., None]
    for sx in (0.0, 0.5, 1.0):                                    # juntas (cobre-junta) a cada 0,9 m
        d = np.abs(X - sx)
        col[d < 0.010] *= 0.80
        col[(d >= 0.010) & (d < 0.016)] *= 1.06
    dirt = np.clip((Y - 0.72) / 0.28, 0, 1) ** 1.6                # respingo de chuva perto do chão
    col *= (1 - 0.42 * dirt[..., None] * (0.7 + 0.6 * _noise((n, n), 13, 8))[..., None])
    rng = np.random.default_rng(7)
    for _ in range(9):                                            # escorridos de ferrugem
        cx = rng.uniform(0.04, 0.96)
        y0 = rng.uniform(0.0, 0.5)
        ln = rng.uniform(0.15, 0.45)
        wdt = rng.uniform(0.002, 0.006)
        m = (np.abs(X - cx - 0.004 * np.sin(Y * 40)) < wdt) & (Y > y0) & (Y < y0 + ln)
        fade = np.clip(1 - (Y - y0) / ln, 0, 1)
        col[m] = col[m] * (1 - 0.45 * fade[m, None]) + P2.hexc("#7a4a24") * 0.45 * fade[m, None]
    col[Y > 0.965] = P2.hexc("#4a3b30") * 0.9                       # rodapé
    return np.clip(col, 0, 1)


def wood(n: int = 512) -> np.ndarray:
    """Tábuas de 12 cm (u 0..1 = 1 m), veio ao longo de u."""
    Y, X = np.mgrid[0:n, 0:n] / float(n)
    plank = np.floor(Y * 8.333)
    rng = np.random.default_rng(5)
    shade = rng.uniform(0.82, 1.08, 16)[plank.astype(int) % 16]
    grain = 0.5 + 0.5 * np.sin((Y * 220.0 + 6.0 * _noise((n, n), 21, 30)) * 2 * np.pi * 0.25)
    col = P2.hexc("#9a6a3c") * (0.85 + 0.15 * grain)[..., None] * shade[..., None]
    col *= (0.92 + 0.1 * _noise((n, n), 22, 6))[..., None]
    gap = (Y * 8.333) % 1.0
    col[(gap < 0.03) | (gap > 0.97)] *= 0.45
    return np.clip(col, 0, 1)


# ------------------------------------------------------------------------------------------------ decalques
def _paper(w, h, seed, col="#f4f1e8"):
    a = np.ones((h, w, 3), np.float32) * P2.hexc(col)
    return a * (0.95 + 0.05 * _noise((h, w), seed, 6))[..., None]


def _lines(a, x0, x1, y0, y1, step, th, col, seed=0, ragged=True):
    h, w = a.shape[:2]
    rng = np.random.default_rng(seed)
    y = y0
    while y < y1:
        xe = x1 - (rng.uniform(0, 0.35) * (x1 - x0) if ragged else 0)
        a[int(y * h):int(y * h) + th, int(x0 * w):int(xe * w)] = P2.hexc(col)
        y += step
    return a


def screen(w=256, h=192):
    """Planilha de fretes: barra de título azul, grade, linhas coloridas (só formas)."""
    a = np.ones((h, w, 3), np.float32) * P2.hexc("#e9eef5")
    a[:16] = P2.hexc("#2a5db0")
    a[16:28] = P2.hexc("#cfd8e6")
    for r in range(30, h, 11):
        a[r] = P2.hexc("#b6c2d4")
        rng = np.random.default_rng(r)
        for c0 in range(6, w - 30, 48):
            ln = int(rng.integers(12, 40))
            a[r + 4:r + 7, c0:c0 + ln] = P2.hexc("#3b4656")
        if r % 3 == 0:
            a[r + 1:r + 10, w - 40:w - 8] = P2.hexc(["#4caf50", "#ffb300", "#e53935"][r % 3 - 0])
    for c in range(0, w, 48):
        a[16:, c] = P2.hexc("#b6c2d4")
    return a


def calendar(w=128, h=192):
    a = _paper(w, h, 3, "#fbfaf6")
    a[:44] = P2.hexc("#c8202f")                                     # cabeçalho vermelho (mês)
    a[10:34, 44:84] = P2.hexc("#ffffff")
    for r in range(6):
        for c in range(7):
            x0, y0 = 6 + c * 17, 54 + r * 22
            col = "#c8202f" if c == 0 else ("#1f4fb0" if c == 6 else "#333333")
            a[y0 + 4:y0 + 14, x0 + 4:x0 + 10] = P2.hexc(col)
    a[54 + 2 * 22 + 1:54 + 3 * 22 - 1, 6 + 3 * 17:6 + 4 * 17] = P2.hexc("#ff4d4d") * 0.4 + a[54 + 2 * 22 + 1, 60] * 0.6
    return a


def clock(n=128):
    Y, X = (np.mgrid[0:n, 0:n] + 0.5) / n - 0.5
    r = np.hypot(X, Y)
    a = np.ones((n, n, 3), np.float32) * P2.hexc("#f7f7f2")
    a[r > 0.46] = P2.hexc("#202020")
    ang = np.arctan2(X, -Y)
    for k in range(12):
        t = k / 12 * 2 * np.pi
        d = np.abs(((ang - t + np.pi) % (2 * np.pi)) - np.pi)
        a[(d < 0.06) & (r > 0.36) & (r < 0.43)] = P2.hexc("#202020")
    def hand(t, ln, wd):
        dx, dy = np.sin(t), -np.cos(t)
        proj = X * dx + Y * dy
        perp = np.abs(-X * dy + Y * dx)
        return (proj > -0.04) & (proj < ln) & (perp < wd)
    a[hand(np.radians(305), 0.26, 0.022)] = P2.hexc("#111111")      # 10:10
    a[hand(np.radians(60), 0.36, 0.014)] = P2.hexc("#111111")
    a[hand(np.radians(200), 0.38, 0.005)] = P2.hexc("#d02020")
    return a


def binders(w=256, h=128):
    a = np.zeros((h, w, 3), np.float32)
    rng = np.random.default_rng(9)
    cols = ["#1d3f8a", "#1d3f8a", "#2e7d32", "#b71c1c", "#424242", "#f9a825", "#1565c0", "#6d4c41"]
    x = 0
    while x < w:
        bw = int(rng.integers(12, 20))
        c = P2.hexc(cols[int(rng.integers(len(cols)))]) * rng.uniform(0.8, 1.05)
        a[:, x:x + bw] = c
        a[20:52, x + 3:x + bw - 3] = P2.hexc("#f2f0e6")            # etiqueta
        for yy in range(26, 50, 6):
            a[yy:yy + 2, x + 4:x + bw - 5] = P2.hexc("#555555")
        a[h - 24:h - 14, x + bw // 2 - 3:x + bw // 2 + 3] = P2.hexc("#111111")   # furo do dedo
        a[:, x] *= 0.5
        x += bw
    return a


def whiteboard(w=256, h=192):
    a = np.ones((h, w, 3), np.float32) * P2.hexc("#f3f5f6")
    a[:6] = a[-6:] = P2.hexc("#9aa0a6")
    a[:, :6] = a[:, -6:] = P2.hexc("#9aa0a6")
    for r in range(28, h - 10, 22):
        a[r:r + 1, 10:w - 10] = P2.hexc("#9db2c9")
    for c in (70, 150):
        a[14:h - 10, c:c + 1] = P2.hexc("#9db2c9")
    _lines(a, 0.06, 0.26, 0.10, 0.92, 22 / h, 3, "#1a237e", 1)
    _lines(a, 0.30, 0.56, 0.10, 0.92, 22 / h, 3, "#1a237e", 2)
    _lines(a, 0.62, 0.92, 0.10, 0.92, 22 / h, 3, "#c62828", 3)
    rng = np.random.default_rng(4)
    for _ in range(7):                                              # ímãs
        x, y = int(rng.integers(20, w - 20)), int(rng.integers(20, h - 20))
        a[y - 4:y + 4, x - 4:x + 4] = P2.hexc(["#e53935", "#1e88e5", "#fdd835", "#43a047"][int(rng.integers(4))])
    return a


def notice(w=128, h=176, seed=0):
    a = _paper(w, h, seed)
    a[10:22, 14:w - 14] = P2.hexc("#222222")
    _lines(a, 0.1, 0.9, 0.2, 0.8, 0.045, 2, "#555555", seed)
    Y, X = np.mgrid[0:h, 0:w]
    a[np.hypot(X - w * 0.78, Y - h * 0.86) < 11] = P2.hexc("#d32f2f")
    a[np.hypot(X - w * 0.78, Y - h * 0.86) < 8] = _paper(w, h, seed)[np.hypot(X - w * 0.78, Y - h * 0.86) < 8]
    return a


def poster(w=192, h=256, kind=0):
    """Cartaz sem texto (o texto japonês vem por Label3D no jogo): sol nascente com caminhão / faixa de oferta."""
    Y, X = np.mgrid[0:h, 0:w] / float(h)
    if kind == 0:
        a = np.ones((h, w, 3), np.float32) * P2.hexc("#0f2b5c")
        r = np.hypot(X - w / h * 0.5, Y - 0.62)
        for k in range(14):
            t = k / 14 * 2 * np.pi
            ang = np.arctan2(X - w / h * 0.5, Y - 0.62)
            m = (np.abs(((ang - t + np.pi) % (2 * np.pi)) - np.pi) < 0.11)
            a[m] = P2.hexc("#173d80")
        a[r < 0.2] = P2.hexc("#e8312a")
        truck = (Y > 0.68) & (Y < 0.80) & (X > 0.12) & (X < 0.62)
        a[truck] = P2.hexc("#111111")
        a[(Y > 0.63) & (Y < 0.80) & (X > 0.10) & (X < 0.24)] = P2.hexc("#111111")
        a[(Y > 0.66) & (Y < 0.70) & (X > 0.26) & (X < 0.6)] = P2.hexc("#f5cc5a")
        for wx in (0.18, 0.34, 0.52):
            a[np.hypot(X - wx, Y - 0.81) < 0.035] = P2.hexc("#2a2a2a")
        a[:int(h * 0.22)] = P2.hexc("#f5cc5a")
        a[int(h * 0.88):] = P2.hexc("#e8312a")
    else:
        a = np.ones((h, w, 3), np.float32) * P2.hexc("#ffe14d")
        a[int(h * 0.18):int(h * 0.42)] = P2.hexc("#e8312a")
        a[np.hypot(X - w / h * 0.72, Y - 0.66) < 0.16] = P2.hexc("#e8312a")
        a[np.hypot(X - w / h * 0.72, Y - 0.66) < 0.12] = P2.hexc("#ffffff")
        a[(Y > 0.55) & (Y < 0.85) & (X > 0.08) & (X < 0.38)] = P2.hexc("#1f6fd1")
    return a * (0.96 + 0.04 * _noise((h, w), kind + 30, 5))[..., None]


def can_label(w=128, h=64):
    Y, X = np.mgrid[0:h, 0:w] / float(h)
    a = np.ones((h, w, 3), np.float32) * P2.hexc("#162a55")
    a[(Y > 0.3) & (Y < 0.55)] = P2.hexc("#c9a24a")
    a[np.hypot((X % 1.0) - 0.5, Y - 0.72) < 0.14] = P2.hexc("#e8e2d0")
    a[:4] = a[-4:] = P2.hexc("#9ea3a8")
    return a


def sign_face(w=512, h=96):
    """Face do letreiro luminoso (acrílico branco com faixa azul embaixo; o kanji vem por Label3D)."""
    a = np.ones((h, w, 3), np.float32) * P2.hexc("#fbf7ea")
    a[int(h * 0.80):] = P2.hexc("#1d3f8a")
    a[:, :4] = a[:, -4:] = a[:4] = P2.hexc("#d9d2bd")
    return a


def decals_atlas(out_png: str) -> dict:
    at = Atlas(1024)
    at.put("sign", sign_face())
    at.put("screen", screen())
    at.put("binders", binders())
    at.put("whiteboard", whiteboard())
    at.put("calendar", calendar())
    at.put("clock", clock())
    at.put("notice_a", notice(seed=1))
    at.put("notice_b", notice(seed=2))
    at.put("notice_c", notice(seed=3))
    at.put("poster_a", poster(kind=0))
    at.put("poster_b", poster(kind=1))
    at.put("can", can_label())
    at.put("paper", _paper(128, 96, 8))
    at.put("frosted", np.ones((64, 64, 3), np.float32) * P2.hexc("#dfe6ea"))
    at.save(out_png)
    return at.cells


def build_all(src: str, out_dir: str) -> dict:
    os.makedirs(out_dir, exist_ok=True)
    cells = {"props": props_atlas(src, os.path.join(out_dir, "props.png")),
             "decals": decals_atlas(os.path.join(out_dir, "decals.png"))}
    P2.save_png(siding(), os.path.join(out_dir, "siding.png"), filtered=True)
    P2.save_png(wood(), os.path.join(out_dir, "wood.png"), filtered=True)
    return cells
