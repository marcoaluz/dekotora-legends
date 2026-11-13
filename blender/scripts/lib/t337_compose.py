"""T-337: laterais compostas das pinturas do Chefe 1 (Daigo Tanaka). As imagens do Marco sao 3:2 e o bau e 3,5-4:1; um recorte
simples cortaria o kanji ao meio. Geometria em `t299_murais.COMPOSE`; aqui so os pixels (numpy, deterministico).

  compose(img, spec) -> imagem composta (h, w, 3) float32 0..1, linha 0 = topo; tamanho = t299_murais.compose_size.
"""
from __future__ import annotations

import numpy as np

from . import paint2d as p
from . import t242_photo as PH
from . import t299_murais as T


def _crop(img, x0, y0, x1, y1, w, h):
    H, W = img.shape[:2]
    return PH.resample(img, (x0 * W, y0 * H, x1 * W, y1 * H), w, h)


def gold(img, loose=False):
    """Quanto cada pixel parece o dourado do kanji (0..1): vermelho e verde altos, azul bem abaixo do verde.
    `loose` pega tambem o dourado apagado (sombra do traco), para apagar o pedaco do kanji original."""
    r, g, b = img[..., 0], img[..., 1], img[..., 2]
    if loose:
        return PH.smooth(0.22, 0.42, r) * PH.smooth(0.12, 0.28, g) * PH.smooth(0.04, 0.16, g - b)
    return PH.smooth(0.45, 0.68, r) * PH.smooth(0.28, 0.5, g) * PH.smooth(0.12, 0.32, g - b)


def _box_falloff(h, w, edge=0.14):
    """1 no meio, 0 nas bordas da caixa (some o retangulo do recorte)."""
    ty = np.linspace(0, 1, h, dtype=np.float32)
    tx = np.linspace(0, 1, w, dtype=np.float32)
    fy = PH.smooth(0.0, edge, np.minimum(ty, 1 - ty))
    fx = PH.smooth(0.0, edge, np.minimum(tx, 1 - tx))
    return fy[:, None] * fx[None, :]


def _erase_gold(band, region_px):
    """Apaga o dourado (pedaco do kanji original que entra na faixa) com o escuro em volta (pincel preto do kanji)."""
    x0, y0, x1, y1 = region_px
    sub = band[y0:y1, x0:x1]
    m = np.clip(p.blur(gold(sub, loose=True), 4) * 3.0, 0, 1)[..., None]
    dark = np.array([0.05, 0.015, 0.012], np.float32)
    band[y0:y1, x0:x1] = sub * (1 - m) + dark * m


def _left(img, c, out_w, out_h):
    H, W = img.shape[:2]
    bx0, by0, bx1, by1 = c["band"]
    band = _crop(img, bx0, by0, bx1, by1, out_w, out_h)
    ex0, ey0, ex1, ey1 = c["erase"]
    sx, sy = out_w / (bx1 - bx0), out_h / (by1 - by0)
    _erase_gold(band, (int((ex0 - bx0) * sx), int((ey0 - by0) * sy), int(np.ceil((ex1 - bx0) * sx)), out_h))
    if c.get("mirror"):
        band = np.ascontiguousarray(band[:, ::-1])      # dragao olhando para a frente (lado esquerdo: frente = esquerda)
    ps = c["paste"]
    kx0, ky0, kx1, ky1 = ps["box"]
    kh = int(round(out_h * ps["h"]))
    kw = int(round(kh * (kx1 - kx0) * W / ((ky1 - ky0) * H)))
    kimg = _crop(img, kx0, ky0, kx1, ky1, kw, kh)       # kanji SEM espelho (legivel)
    g = gold(kimg) * _box_falloff(kh, kw, 0.06)
    m = np.clip(p.blur(g, 1) * 2.2, 0, 1)               # so o traco do kanji (o fundo e o da faixa)
    shadow = np.clip(p.blur(g, max(3, kh // 16)) * 2.2, 0, 1)        # pincel escuro para ler sobre a lua vermelha
    glow = np.clip(p.blur(g, max(3, kh // 24)) * 1.2, 0, 1)          # brilho dourado em volta, como na original
    px = int(round(out_w * ps["x"]))
    py = int(round(out_h * ps["cy"] - kh / 2.0))
    reg = band[py:py + kh, px:px + kw] * (1.0 - 0.72 * shadow[..., None])
    reg = reg + np.array(T.KGOLD, np.float32) * (0.22 * glow[..., None])
    band[py:py + kh, px:px + kw] = np.clip(kimg * m[..., None] + reg * (1.0 - m[..., None]), 0, 1)
    return band


def _widen_map(n_out, keep, center, total):
    """Coordenada da original (0..1) de cada coluna da saida: dentro de `keep` estica `center` vezes; fora, o que
    sobra, crescendo devagar ate a borda (sem emenda visivel)."""
    n = 2048
    u = (np.arange(n, dtype=np.float64) + 0.5) / n
    k0, k1 = keep
    d = np.maximum(k0 - u, u - k1).clip(0, None)        # distancia ate o trecho guardado
    dmax = max(k0, 1 - k1)
    ramp = (d / dmax) ** 1.5
    # densidade: center dentro; fora center + a * ramp, com `a` tal que a soma = total
    base = np.full(n, center)
    extra = ramp.sum() / n
    a = (total - center) / extra if extra > 0 else 0.0
    dens = base + a * ramp
    cum = np.concatenate([[0.0], np.cumsum(dens) / n])
    cum /= cum[-1]
    ux = np.concatenate([[0.0], (np.arange(n) + 1.0) / n])
    t = (np.arange(n_out, dtype=np.float64) + 0.5) / n_out
    return np.interp(t, cum, ux)


def _right(img, c, out_w, out_h):
    H, W = img.shape[:2]
    bx0, by0, bx1, by1 = c["band"]
    bw = int(round(W * (bx1 - bx0)))
    band = _crop(img, bx0, by0, bx1, by1, bw, out_h)
    total = out_w / bw
    src_u = _widen_map(out_w, c["keep"], c["center"], total)
    xs = src_u * bw - 0.5
    return PH._lerp_axis(band, xs, 1).astype(np.float32)


def compose(img, spec):
    c = T.COMPOSE[spec["compose"]]
    out_w, out_h = T.compose_size(spec, img.shape[1], img.shape[0])
    if "widen" in c:
        return _right(img, c, out_w, out_h)
    return _left(img, c, out_w, out_h)
