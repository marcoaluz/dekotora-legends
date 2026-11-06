"""T-329: garagem nova do menu = galpão "Warehouse" (docs/Referencias/Menu - Objetos/Warehouse, versão limpa) com as 2
portas de enrolar separadas (o jogo sobe as portas quando a faixa GARAGEM ganha o foco) e uma oficina por dentro.

Coordenadas Godot LOCAIS (t323_kit): frente das portas = -z, chão em y = 0. O FBX vem em centímetros (x 100) e com
a frente em -Y do Blender; aqui ele gira 180 graus para a frente ficar em -z.
Paredes de fora: x -10,0..8,9; z -7,9 (frente) .. 6,9 (fundo); beiral a 5,3 m, cumeeira a 6,6 m.
Portas: A (x -2,03..3,97) e B (x -9,07..-3,61), 4,27 m de altura, recuadas 0,19 m (z = -7,70).
Por dentro (só a casca virada para dentro; a parede da frente não precisa): piso de epóxi com faixas amarelas, paredes
de chapa (a mesma textura de fora), forro com vigas e calhas de luz, elevador de 2 colunas na baia A, estantes do
pacote Storage Solutions na lateral, bancada, armários de ferramenta, painel de ferramentas, pilha de pneus,
compressor, tambores, e na parede do fundo as peças cromadas à venda (para-choque em degraus, barra de luzes) e o
quadro aceso da oficina (o texto japonês, mundo, é do jogo).
"""
from __future__ import annotations

import math
import random

from . import t323_kit as K
from . import t323_store as STORE

MAT = "t329_wh"
DOORS = {"A": (-2.03, 3.97), "B": (-9.07, -3.61)}
DOOR_H = 4.27
DOOR_Z = -7.70
IN_X = (-9.7, 8.7)              # casca de dentro (na frente dos recuos de porta e janela das paredes de fora)
IN_Z = (-7.6, 6.6)
CEIL = 5.18


def xf(p):
    """Ponto do FBX (Godot, em cm/100 = m x 0,01) -> local da garagem (m, frente em -z)."""
    return (-p[0] * 100.0, p[1] * 100.0, -p[2] * 100.0)


def _remap(uvs, cell):
    u0, v0, u1, v1 = cell
    return [(u0 + (u1 - u0) * min(max(u, 0.0), 1.0), v0 + (v1 - v0) * min(max(v, 0.0), 1.0)) for u, v in uvs]


def shell(S, raw: dict, cells: dict) -> dict:
    """O galpão do pacote. Devolve {"A": [faces], "B": [faces]} das portas (vão para cenas próprias)."""
    doors = {"A": [], "B": []}
    for name in sorted(raw):
        for pts, uvs, m in raw[name]:
            if m not in cells:
                continue                                   # lambert2 (esfera vazia) e o que não tem textura
            q = [xf(p) for p in pts]
            if m == "flore":
                q = [(p[0], p[1] + 0.04, p[2]) for p in q]   # piso do pacote 4 cm acima do pátio (sem briga de profundidade no celular)
            n = K._normal(q)
            c = [sum(p[i] for p in q) / len(q) for i in range(3)]
            if m == "wearhouse" and n[2] < -0.9 and abs(c[2] - DOOR_Z) < 0.05 and c[1] < DOOR_H + 0.05:
                key = "A" if c[0] > -0.8 else "B"
                doors[key].append((q, _remap(uvs, cells[m])))
                continue
            S.poly(MAT, q, uvs=_remap(uvs, cells[m]))
    return doors


def door_scene(S, faces):
    for q, uv in faces:
        S.poly(MAT, q, uvs=uv)


def _wall_uv(length, height):
    """UV da chapa de dentro: um trecho liso da parede no atlas, girado (as nervuras da textura são horizontais)."""
    # trecho do mapa original (2048 px): x 1120..1380 = altura, y 200..1000 = comprimento; no atlas a parede tem metade
    u0, u1 = 1120 / 2 / 2048, (1120 + 50 * height) / 2 / 2048
    span = min(800.0, 49.0 * length)
    v1, v0 = 1 - 200 / 2 / 1024, 1 - (200 + span) / 2 / 1024
    return u0, u1, v0, v1


def _wall(S, a, b, h, inward):
    """Parede de dentro de a até b (x, z) no chão, altura h, partida em trechos de até 8 m."""
    ln = math.hypot(b[0] - a[0], b[1] - a[1])
    n = max(1, int(math.ceil(ln / 8.0)))
    for k in range(n):
        t0, t1 = k / n, (k + 1) / n
        p0 = (a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0)
        p1 = (a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1)
        u0, u1, v0, v1 = _wall_uv(ln / n, h)
        pts = [(p0[0], 0.0, p0[1]), (p1[0], 0.0, p1[1]), (p1[0], h, p1[1]), (p0[0], h, p0[1])]
        S.poly(MAT, pts, uvs=[(u0, v0), (u0, v1), (u1, v1), (u1, v0)], col=(0.92, 0.92, 0.9), out=("n",) + inward)


def interior(S, P, low=False):
    x0, x1 = IN_X
    z0, z1 = IN_Z
    F = 0.08                                                    # piso de dentro 8 cm acima do pátio
    S.poly("t323_plain", [(x0, F, z0), (x1, F, z0), (x1, F, z1), (x0, F, z1)], col=(0.46, 0.48, 0.47), out=("n", 0, 1, 0))
    for k in range(9):                                          # manchas de óleo e marcas de pneu (escuras)
        rng = random.Random(3291 + k)
        cx, cz, r = rng.uniform(x0 + 1, x1 - 1), rng.uniform(z0 + 1, z1 - 2), rng.uniform(0.3, 0.9)
        pts = [(cx + r * math.cos(a) * rng.uniform(0.7, 1.2), F + 0.003, cz + r * math.sin(a)) for a in
               [math.tau * i / 9 for i in range(9)]]
        S.poly("t323_plain", pts, col=(0.24, 0.25, 0.25), out=("n", 0, 1, 0))
    for (da, db) in DOORS.values():                             # faixas amarelas de cada baia
        for x in (da + 0.25, db - 0.25):
            S.box("t323_plain", (0.12, 0.006, 11.0), (x, F + 0.004, z0 + 6.0), col=(0.95, 0.72, 0.08))
    S.box("t323_plain", (5.0, 0.006, 0.6), (-6.34, F + 0.004, 4.6), col=(0.95, 0.72, 0.08))
    _wall(S, (x0, z1), (x1, z1), CEIL, (0, 0, -1))             # fundo
    _wall(S, (x0, z0), (x0, z1), CEIL, (1, 0, 0))              # laterais
    _wall(S, (x1, z1), (x1, z0), CEIL, (-1, 0, 0))
    S.box("t323_plain", (x1 - x0, 1.1, 0.04), ((x0 + x1) / 2, 0.55 + F, z1 - 0.03), col=(0.16, 0.24, 0.22))   # barrado
    S.poly("t323_plain", [(x0, CEIL, z0), (x0, CEIL, z1), (x1, CEIL, z1), (x1, CEIL, z0)], col=(0.16, 0.16, 0.17),
           out=("n", 0, -1, 0))
    for k in range(5):                                          # vigas de aço e calhas de luz
        z = z0 + 1.6 + k * 3.0
        S.box("t323_metal", (x1 - x0, 0.3, 0.16), ((x0 + x1) / 2, CEIL - 0.16, z), col=(0.3, 0.3, 0.32))
        for x in (-6.3, 1.0, 6.4):
            if low and x > 5:
                continue
            S.box("t323_plain", (0.3, 0.07, 1.5), (x, CEIL - 0.42, z + 1.5), col=(0.8, 0.8, 0.78))
            S.box("t323_glow", (0.2, 0.025, 1.4), (x, CEIL - 0.47, z + 1.5), col=(1.0, 0.98, 0.93))
    _lift(S, 0.97, 1.4)
    _back_wall(S, P, z1, low)
    _side(S, P, x0, low)
    _corner(S, P, x1, z0)


def _lift(S, cx, cz):
    """Elevador de 2 colunas (amarelo) com os braços baixos e a caixa de comando."""
    yel = (0.95, 0.68, 0.06)
    for sx in (-1, 1):
        x = cx + sx * 2.15
        S.box("t323_metal", (0.34, 3.7, 0.42), (x, 1.85 + 0.03, cz), col=yel)
        S.box("t323_metal", (0.6, 0.06, 0.6), (x, 0.06, cz), col=(0.25, 0.25, 0.26))
        for dz in (-1, 1):
            S.box("t323_metal", (0.12, 0.08, 1.3), (x - sx * 0.5, 0.25, cz + dz * 0.7), col=(0.35, 0.35, 0.37), ry=sx * dz * 25)
    S.box("t323_metal", (4.6, 0.18, 0.2), (cx, 3.75, cz), col=yel)
    S.box("t323_plain", (0.22, 0.34, 0.16), (cx + 2.15 + 0.3, 1.4, cz - 0.3), col=(0.2, 0.2, 0.22))
    S.box("t323_glow", (0.05, 0.05, 0.02), (cx + 2.15 + 0.3, 1.48, cz - 0.39), col=(0.2, 1.0, 0.3))


def _back_wall(S, P, z1, low):
    """Parede do fundo: armários vermelhos, bancada, painel de ferramentas, peças cromadas e o quadro aceso."""
    zw = z1 - 0.05
    for k in range(4):                                          # armários de ferramenta (vermelhos, gavetas)
        x = -1.8 + k * 0.82
        S.box("t323_metal", (0.78, 1.05, 0.5), (x, 0.56, zw - 0.27), col=(0.72, 0.06, 0.06))
        for d in range(5):
            S.box("t323_metal", (0.66, 0.012, 0.02), (x, 0.25 + d * 0.18, zw - 0.53), col=(0.85, 0.85, 0.86))
    S.box("t323_wood", (3.0, 0.06, 0.8), (2.6, 0.92, zw - 0.42), mode="wood")      # bancada com morsa
    S.box("t323_metal", (2.9, 0.86, 0.06), (2.6, 0.46, zw - 0.78), col=(0.22, 0.24, 0.26))
    S.box("t323_metal", (0.22, 0.16, 0.18), (1.5, 1.03, zw - 0.6), col=(0.1, 0.25, 0.55))
    S.box("t323_plain", (3.4, 1.4, 0.03), (2.6, 1.95, zw - 0.02), col=(0.16, 0.2, 0.18))   # painel de ferramentas
    rng = random.Random(3292)
    for k in range(16):
        x = 1.1 + (k % 8) * 0.38
        y = 2.3 - (k // 8) * 0.62
        ln = rng.uniform(0.22, 0.42)
        S.box("t323_metal", (0.035, ln, 0.02), (x, y - ln / 2, zw - 0.045), col=(0.78, 0.8, 0.82), ry=0)
        S.box("t323_metal", (0.08, 0.05, 0.02), (x, y, zw - 0.045), col=(0.78, 0.8, 0.82))
    # peças cromadas à venda: para-choque em degraus e barra de luzes de marcação acesa
    for k in range(3):
        S.box("t323_metal", (2.6 - k * 0.3, 0.16, 0.12 + k * 0.05), (-6.3, 2.2 + k * 0.17, zw - 0.1), col=(0.92, 0.93, 0.95))
    S.box("t323_metal", (2.4, 0.06, 0.06), (-6.3, 3.0, zw - 0.06), col=(0.85, 0.86, 0.88))
    for k in range(12):
        S.box("t323_glow", (0.09, 0.09, 0.05), (-7.4 + k * 0.2, 3.0, zw - 0.1), col=(1.0, 0.62, 0.12) if k % 2 else (1.0, 0.35, 0.1))
    S.box("t323_plain", (2.4, 0.9, 0.1), (0.97, 4.25, zw - 0.06), col=(0.1, 0.1, 0.12))       # quadro aceso
    S.box("t323_glow", (2.25, 0.75, 0.02), (0.97, 4.25, zw - 0.12), col=(0.95, 0.95, 0.9))
    stack = [(4.8, 0), (4.8, 1), (4.8, 2), (4.8, 3), (5.75, 0), (5.75, 1)]
    for x, k in stack:                                          # pilha de pneus
        S.cyl("t323_plain", 0.52, 0.3, (x, F_(k), zw - 0.7), col=(0.05, 0.05, 0.06), seg=14)
        S.cyl("t323_metal", 0.3, 0.302, (x, F_(k), zw - 0.7), col=(0.55, 0.56, 0.58), seg=10, caps=False)
    c = S.cells["props"]
    if not low:
        S.mesh("t323_props", P["drums"], at=(7.4, 0.03, zw - 0.9), ry=10, cell=c["drums"])
        S.mesh("t323_props", P["drum_red"], at=(6.7, 0.03, zw - 2.2), ry=30, cell=c["barrel_red"])


def F_(k):
    return 0.03 + k * 0.3


def _side(S, P, x0, low):
    """Lateral (x0): estantes do Storage Solutions com caixas e o compressor de ar."""
    rng = random.Random(3293)
    names = [("Shelving04", 2.8), ("Shelving07", -0.4)] if not low else [("Shelving04", 2.8)]
    for name, z in names:
        polys = P[name]
        sz = K.size_of(polys)
        if sz[2] > sz[0]:
            polys = [([K.rot_y(q, 90) for q in pts], u, m) for pts, u, m in polys]
        at = (x0 + 0.45, 0.03, z)
        for pts, uvs, m in polys:
            q = [STORE._xf(at, 90.0, p) for p in pts]
            if "Wood" in m:
                S.poly("t323_wood", q, "wood")
            else:
                S.poly("t323_metal", q, col=(0.18, 0.2, 0.24))
        STORE._goods(S, P, polys, at, 90.0, rng, sparse=low)
    S.cyl("t323_metal", 0.3, 1.3, (x0 + 0.5, 0.42, -3.6), col=(0.75, 0.1, 0.08), axis="z", seg=12)   # compressor
    S.box("t323_metal", (0.5, 0.36, 0.6), (x0 + 0.5, 0.95, -3.0), col=(0.2, 0.2, 0.22))
    for dz in (-0.45, 0.45):
        S.box("t323_metal", (0.5, 0.12, 0.08), (x0 + 0.5, 0.06, -2.95 + dz), col=(0.2, 0.2, 0.22))


def _corner(S, P, x1, z0):
    """Canto da frente (x1): carrinho de ferramentas e macaco."""
    S.box("t323_metal", (0.6, 0.85, 0.45), (x1 - 0.6, 0.46, z0 + 1.2), col=(0.1, 0.22, 0.6))
    S.box("t323_metal", (0.62, 0.03, 0.47), (x1 - 0.6, 0.9, z0 + 1.2), col=(0.75, 0.76, 0.78))
    S.box("t323_metal", (0.35, 0.12, 1.1), (x1 - 1.4, 0.12, z0 + 2.4), col=(0.8, 0.1, 0.08), ry=20)


def outside(S, P):
    """Fora: luminárias sobre as portas, pilha de pneus velhos e tambores ao lado da porta B."""
    for (da, db) in DOORS.values():
        cx = (da + db) / 2
        S.box("t323_metal", (0.5, 0.12, 0.34), (cx, 4.72, -8.06), col=(0.16, 0.16, 0.18))
        S.box("t323_glow", (0.42, 0.03, 0.26), (cx, 4.655, -8.1), col=(1.0, 0.9, 0.7))
    for k, (x, z) in enumerate(((-10.6, -6.8), (-10.6, -6.2), (-11.3, -6.5))):
        for j in range(3 - k % 2):
            S.cyl("t323_plain", 0.5, 0.28, (x, 0.0 + j * 0.28, z), col=(0.05, 0.05, 0.06), seg=12)
    c = S.cells["props"]
    S.mesh("t323_props", P["drums"], at=(6.9 + 2.9, 0.0, -9.0), ry=-15, cell=c["drums"], scale=0.9)
