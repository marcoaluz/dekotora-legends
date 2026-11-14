"""T-393: folhas de contato dos retratos sem fundo (tabuleiro claro e escuro + recortes da borda ampliados 4x)."""
from __future__ import annotations

import numpy as np


def checker(h: int, w: int, dark: bool, cell: int = 12) -> np.ndarray:
    yy, xx = np.mgrid[0:h, 0:w]
    odd = ((yy // cell) + (xx // cell)) % 2 == 1
    a, b = ((0.16, 0.17, 0.20), (0.24, 0.25, 0.29)) if dark else ((0.86, 0.87, 0.89), (0.97, 0.97, 0.98))
    out = np.empty((h, w, 3), np.float32)
    out[...] = a
    out[odd] = b
    return out


def over(rgba: np.ndarray, base: np.ndarray) -> np.ndarray:
    al = rgba[..., 3:4]
    return rgba[..., :3] * al + base * (1.0 - al)


def shrink(rgba: np.ndarray, k: int) -> np.ndarray:
    """Média em blocos k x k com alfa pré-multiplicado (sem franja)."""
    h, w = rgba.shape[0] // k * k, rgba.shape[1] // k * k
    a = rgba[:h, :w]
    pm = np.concatenate([a[..., :3] * a[..., 3:4], a[..., 3:4]], axis=2)
    pm = pm.reshape(h // k, k, w // k, k, 4).mean(axis=(1, 3))
    al = pm[..., 3:4]
    rgb = np.where(al > 1e-4, pm[..., :3] / np.maximum(al, 1e-4), 0.0)
    return np.concatenate([rgb, al], axis=2).astype(np.float32)


def edge_window(rgba: np.ndarray, wh: tuple[int, int], avoid: list | None = None) -> tuple[int, int]:
    """Canto (y, x) da janela com mais pixels de alfa parcial (onde o recorte é mais difícil)."""
    a = rgba[..., 3]
    part = ((a > 0.02) & (a < 0.98)).astype(np.float32)
    hh, ww = wh
    step = 16
    best, pos = -1.0, (0, 0)
    c = np.cumsum(np.cumsum(np.pad(part, ((1, 0), (1, 0))), axis=0), axis=1)
    for y in range(0, a.shape[0] - hh, step):
        for x in range(0, a.shape[1] - ww, step):
            if avoid and any(abs(y - ay) < hh and abs(x - ax) < ww for ay, ax in avoid):
                continue
            v = c[y + hh, x + ww] - c[y, x + ww] - c[y + hh, x] + c[y, x]
            if v > best:
                best, pos = v, (y, x)
    return pos


def sheet(rows: list[tuple[str, list[np.ndarray]]], dark: bool, k: int = 4, zoom: int = 4,
          crop: tuple[int, int] = (80, 110)) -> tuple[np.ndarray, list[str]]:
    """Cada linha: as imagens do personagem reduzidas k x + 2 recortes da borda da 1ª imagem ampliados zoom x."""
    gap = 8
    thumbs = [[shrink(im, k) for im in ims] for _, ims in rows]
    th = max(t.shape[0] for r in thumbs for t in r)
    zh, zw = crop[0] * zoom, crop[1] * zoom
    row_h = max(th, zh) + gap
    widths = [sum(t.shape[1] + gap for t in r) + 2 * (zw + gap) for r in thumbs]
    W = max(widths) + gap
    H = len(rows) * row_h + gap
    out = checker(H, W, dark)
    legend = []
    for i, ((name, ims), r) in enumerate(zip(rows, thumbs)):
        y = gap + i * row_h
        x = gap
        for t in r:
            reg = out[y:y + t.shape[0], x:x + t.shape[1]]
            out[y:y + t.shape[0], x:x + t.shape[1]] = over(t, reg)
            x += t.shape[1] + gap
        src = ims[0]
        taken: list = []
        for _ in range(2):
            cy, cx = edge_window(src, crop, taken)
            taken.append((cy, cx))
            c = src[cy:cy + crop[0], cx:cx + crop[1]]
            big = np.repeat(np.repeat(c, zoom, 0), zoom, 1)
            reg = out[y:y + big.shape[0], x:x + big.shape[1]]
            out[y:y + big.shape[0], x:x + big.shape[1]] = over(big, reg)
            x += zw + gap
        legend.append("linha %d: %s (%d imagens reduzidas %dx; os 2 quadros da direita = borda da 1a imagem ampliada %dx)"
                      % (i + 1, name, len(ims), k, zoom))
    rgba = np.concatenate([out, np.ones((H, W, 1), np.float32)], axis=2)
    return rgba, legend
