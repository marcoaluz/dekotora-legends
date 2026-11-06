"""T-329: texturas do prédio grande (IBuilding49) e da garagem nova (Warehouse), só numpy, determinísticas.

  building.png   1024       cor do IBuilding49 (8192 px no original) x oclusão (AO), reduzida; as UVs do original
                            ficam como estão (o mapa inteiro é o prédio)
  windows.png    256        4 células de 128 px para os vidros do prédio: luz quente, luz fria (fluorescente),
                            luz fraca com persiana e vidro apagado (noite)
  garage.png     2048x1024  atlas do galpão: parede (1024), telhado, piso de concreto e porta lateral (512),
                            frades, corrimão e pilares (256); cada mapa = cor x AO da versão "without durt"
Cada célula é devolvida como retângulo UV (u0, v0, u1, v1) com v para CIMA (convenção do Blender).
"""
from __future__ import annotations

import os

import bpy
import numpy as np

from . import paint2d as P2

WH_TEX = ("wearhouse", "shed", "flore", "gate", "danda", "grill", "wood")
# célula de cada material do galpão no atlas 2048 x 1024: (x, y, tamanho) em pixels, y a partir do topo
WH_CELLS = {"wearhouse": (0, 0, 1024), "shed": (1024, 0, 512), "flore": (1536, 0, 512), "gate": (1024, 512, 512),
            "danda": (1536, 512, 256), "grill": (1792, 512, 256), "wood": (1536, 768, 256)}
WH_W, WH_H = 2048, 1024


def load_scaled(path: str, size: int) -> np.ndarray:
    """Imagem (linha 0 = topo, sRGB 0..1, RGB) reduzida para size x size ANTES de ler os pixels (8K em float = 1 GB)."""
    im = bpy.data.images.load(path)
    im.colorspace_settings.name = "Non-Color"
    if tuple(im.size) != (size, size):
        im.scale(size, size)
    a = np.zeros(size * size * 4, np.float32)
    im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(size, size, 4)[::-1, :, :3].copy()


def _cell(x, y, s, w=WH_W, h=WH_H, pad=2):
    return ((x + pad) / w, 1.0 - (y + s - pad) / h, (x + s - pad) / w, 1.0 - (y + pad) / h)


def building(tex_dir: str, out_png: str) -> None:
    col = load_scaled(os.path.join(tex_dir, "IBuilding49_BaseColor.png"), 1024)
    ao = load_scaled(os.path.join(tex_dir, "IBuilding49_AO.png"), 1024).mean(2, keepdims=True)
    out = np.clip(col * (0.35 + 0.65 * ao), 0, 1)
    P2.save_png(out, out_png, filtered=True)


def windows(out_png: str) -> dict:
    """Vidros acesos à noite. Cada célula = um vidro inteiro (o caixilho é a geometria do prédio)."""
    n = 128
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / (n - 1)
    img = np.zeros((256, 256, 3), np.float32)

    def frame(a):
        e = np.minimum(np.minimum(x, 1 - x), np.minimum(y, 1 - y))
        return a * np.clip(e / 0.05, 0.25, 1.0)[..., None]
    rng = np.random.default_rng(3290)
    # quente: lâmpada no teto (topo mais claro), piso escuro embaixo
    warm = np.asarray((1.0, 0.72, 0.38), np.float32) * (0.55 + 0.45 * (1 - y))[..., None]
    # fria: tubos fluorescentes (2 faixas claras), azul-esverdeado
    cool = np.asarray((0.62, 0.86, 1.0), np.float32) * (0.45 + 0.35 * (np.exp(-((y - 0.18) / 0.05) ** 2) +
                                                               np.exp(-((y - 0.5) / 0.06) ** 2)))[..., None]
    # persiana: listras horizontais sobre luz quente fraca
    blind = np.asarray((0.8, 0.6, 0.38), np.float32) * (0.3 + 0.25 * (np.sin(y * np.pi * 26) > 0))[..., None]
    # apagado: vidro escuro com o reflexo do céu (diagonal fraca)
    dark = np.asarray((0.05, 0.06, 0.09), np.float32) + 0.05 * np.clip(1 - np.abs(x - y * 0.7 - 0.2) * 5, 0, 1)[..., None]
    for k, a in enumerate((warm, cool, blind, dark)):
        a = a * (0.95 + 0.05 * rng.random((n, n, 1), dtype=np.float32))
        r, c = divmod(k, 2)
        img[r * n:(r + 1) * n, c * n:(c + 1) * n] = frame(a)
    P2.save_png(np.clip(img, 0, 1), out_png, filtered=True)
    cells = {}
    for k, name in enumerate(("warm", "cool", "blind", "dark")):
        r, c = divmod(k, 2)
        cells[name] = _cell(c * n, r * n, n, 256, 256, pad=3)
    return cells


def garage(tex_dir: str, out_png: str) -> dict:
    img = np.zeros((WH_H, WH_W, 3), np.float32)
    cells = {}
    for name in WH_TEX:
        x, y, s = WH_CELLS[name]
        col = load_scaled(os.path.join(tex_dir, "Warehouse_%s_AlbedoTransparency.jpg" % name), s)
        ao = load_scaled(os.path.join(tex_dir, "Warehouse_%s_AO.jpg" % name), s).mean(2, keepdims=True)
        img[y:y + s, x:x + s] = np.clip(col * (0.3 + 0.7 * ao), 0, 1)
        cells[name] = _cell(x, y, s)
    # espaço livre (256 px no canto): cinza de concreto, nunca usado de propósito
    img[768:1024, 1792:2048] = 0.35
    P2.save_png(img, out_png, filtered=True)
    return cells
