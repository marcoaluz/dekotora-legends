"""T-313: arte do caminhão do chefe 1 (Daigo Tanaka), o Homem de Naniwa (arte NOSSA por código, no mesmo kit da T-232):
mural "Dragão de Naniwa" (lado direito e esquerdo, o dragão vermelho olha para a frente do caminhão), sobre fundo preto
com chamas e o letreiro 浪速 / 龍 (escrita japonesa só no MUNDO do jogo, T-309), e a traseira com o dragão enrolado no
sol vermelho e 浪速の男. Paleta preto + vermelho + dourado (o neon vermelho do caminhão dele)."""
from __future__ import annotations

import numpy as np

from . import paint2d as p
from . import t232_dragon as D
from . import t232_kit as K
from . import t232_text as TX
from .paint2d import hexc

RED = {"back": "#4a0306", "side": "#d4121c", "light": "#ff8f80", "belly": "#f6d98a", "belly_line": "#9a3a1e",
       "line": "#140102", "spike": "#ffd25c", "mane": "#ffb347", "mane2": "#ffe27a", "horn": "#fff1c8", "glow": "#ff2a2a"}
CHARS = "浪速の男龍"


def _night(cv):
    K.sky(cv, [(0, "#040203"), (0.55, "#12030a"), (1, "#3d0610")])
    win, X, Y = cv.full()
    cv.fill((((np.sin(X * 90 + Y * 13) > 0.985) * 0.18).astype(np.float32), win), hexc("#ff6a5a"))   # brasas
    K.stars(cv, 40, 313, 0.35, "#ffd9c8")


def naniwa(cv, side, glyphs):
    """Mural 4:1. R: o dragão sobe da esquerda e a cabeça fica à DIREITA (frente do caminhão); L: o espelho da pose."""
    _night(cv)
    base = [(x * 0.2, 1.02) for x in range(21)]
    K.flames(cv, base, 0.26, colors=("#ffe066", "#ff4a1a", "#9a0612"), seed=313, n=14, lean=0.15 if side == "R" else -0.15)
    if side == "R":
        K.rays(cv, 3.3, 0.45, 16, "#ff3a2a", 0.16, 2.4)
        D.dragon(cv, [(0.15, 0.9), (0.6, 0.45), (1.15, 0.7), (1.7, 0.35), (2.3, 0.62), (2.8, 0.36), (3.15, 0.44)],
                 0.08, RED, -14, pearl_at=(3.72, 0.6))
        TX.draw(cv, glyphs, "浪速", 0.36, 0.2, 0.15, ink="#fff1c8", edge="#2a0204", edge_w=0.012, halo="#ff2a2a", halo_w=0.01, neon=0.8)
        TX.draw(cv, glyphs, "龍", 2.05, 0.22, 0.2, ink="#ffd25c", edge="#2a0204", edge_w=0.014, halo="#ff2a2a", halo_w=0.012, neon=0.9)
    else:
        K.rays(cv, 0.7, 0.45, 16, "#ff3a2a", 0.16, 2.4)
        D.dragon(cv, [(3.85, 0.9), (3.4, 0.45), (2.85, 0.7), (2.3, 0.35), (1.7, 0.62), (1.2, 0.36), (0.85, 0.44)],
                 0.08, RED, 194, pearl_at=(0.28, 0.6))
        TX.draw(cv, glyphs, "浪速", 3.64, 0.2, 0.15, ink="#fff1c8", edge="#2a0204", edge_w=0.012, halo="#ff2a2a", halo_w=0.01, neon=0.8)
        TX.draw(cv, glyphs, "龍", 1.95, 0.22, 0.2, ink="#ffd25c", edge="#2a0204", edge_w=0.014, halo="#ff2a2a", halo_w=0.012, neon=0.9)
    K.border(cv, "#ff2a2a", "#ffd25c")


def naniwa_rear(cv, aspect, glyphs):
    """Traseira (proporção da porta): o dragão vermelho enrolado diante do sol vermelho, 浪速の男 nas laterais."""
    _night(cv)
    K.rays(cv, aspect / 2, 0.52, 18, "#ff3a2a", 0.2, 1.4)
    K.sun(cv, aspect / 2, 0.5, 0.3, top="#ff6a3a", bottom="#a00812", ring_col="#ffd25c")
    D.dragon(cv, [(0.3, 0.95), (0.42, 0.62), (0.78, 0.8), (0.95, 0.42), (0.7, 0.24), (0.52, 0.3)],
             0.06, RED, 200, pearl_at=(0.9, 0.16))
    base = [(x * 0.1, 1.02) for x in range(int(aspect * 10) + 2)]
    K.flames(cv, base, 0.2, colors=("#ffe066", "#ff4a1a", "#9a0612"), seed=314, n=10)
    for txt, x in (("浪速", 0.14), ("の男", aspect - 0.14)):
        TX.draw(cv, glyphs, txt, x, 0.2, 0.15, ink="#fff1c8", edge="#2a0204", edge_w=0.012, halo="#ff2a2a", halo_w=0.008, neon=0.7)
    cv.fill(p.mul(p.S(cv, [(aspect / 2, 0.0), (aspect / 2, 1.0)], 0.0022), 0.85), hexc("#0a0606"))   # fresta das portas
    K.frame(cv, w=0.01)
