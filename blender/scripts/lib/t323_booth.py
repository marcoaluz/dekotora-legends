"""T-323: a casinha de Fretes (balcão de cargas 運送受付) do pátio do menu, em coordenadas Godot com a origem no meio da
frente, no chão; a frente olha para -z. Casinha pré-fabricada de 6 x 3,6 m sobre blocos, chapa creme com juntas,
janela de atendimento de alumínio (vidro do meio aberto), prateleira de inox por fora, toldo com luminária, porta com
vidro jateado e degrau, calha e condutor, letreiro luminoso no teto. Dentro (visto pela janela): balcão com papéis,
carimbo, telefone e monitor, estante de pastas, quadro branco, relógio, calendário, kamidana (神棚), arquivo de aço,
ventilador e a luminária de teto (o tubo pisca no jogo). Fora: ar-condicionado, quadro elétrico, caçamba, paletes,
sacos no palete, tambores, caixotes, caixas de papelão, caixas plásticas, carrinho de palete, cone e lâmpada da porta.
O atendente NÃO entra aqui (é o clerk.glb, posto pelo jogo em CLERK_AT).
"""
from __future__ import annotations

import math

from . import t323_kit as K

W, D = 6.0, 3.6                 # largura (x) e fundo (z)
FLOOR = 0.30                    # piso sobre blocos
WALL_TOP = FLOOR + 2.6
T = 0.08                        # parede
WIN = (-2.3, 0.9, 1.08, 2.28)   # janela x0, x1, y0, y1
DOOR = (1.3, 2.25, 2.32)        # porta x0, x1, topo
OPEN = (-1.23, -0.17)           # vão aberto do vidro do meio
CLERK_AT = (-0.7, FLOOR, 1.02)  # pés do atendente (o jogo lê do JSON)

ALU = (0.72, 0.74, 0.76)
TRIM = (0.29, 0.23, 0.19)
INWALL = (0.78, 0.81, 0.76)
FLOORC = (0.50, 0.53, 0.50)
ROOF = (0.36, 0.37, 0.40)
CONC = (0.52, 0.51, 0.48)
STEEL = (0.56, 0.58, 0.60)


def _walls(S):
    S.y_floor = FLOOR
    x0, x1 = -W / 2, W / 2
    wy = (FLOOR + WALL_TOP) / 2
    h = WALL_TOP - FLOOR

    def front(xa, xb, ya, yb):
        S.box("t323_siding", (xb - xa, yb - ya, T), ((xa + xb) / 2, (ya + yb) / 2, T / 2), mode="siding")
    wx0, wx1, wy0, wy1 = WIN
    dx0, dx1, dtop = DOOR
    front(x0, wx0, FLOOR, WALL_TOP)
    front(wx0, wx1, FLOOR, wy0)
    front(wx0, wx1, wy1, WALL_TOP)
    front(wx1, dx0, FLOOR, WALL_TOP)
    front(dx0, dx1, dtop, WALL_TOP)
    front(dx1, x1, FLOOR, WALL_TOP)
    S.box("t323_siding", (T, h, D), (x0 + T / 2, wy, D / 2), mode="siding")
    S.box("t323_siding", (T, h, D), (x1 - T / 2, wy, D / 2), mode="siding")
    S.box("t323_siding", (W, h, T), (0, wy, D - T / 2), mode="siding")
    # por dentro: pintura lisa (quads virados para dentro)
    i0, i1, iz0, iz1 = x0 + T + 0.005, x1 - T - 0.005, T + 0.005, D - T - 0.005
    S.poly("t323_plain", [(i0, FLOOR, iz1), (i1, FLOOR, iz1), (i1, WALL_TOP, iz1), (i0, WALL_TOP, iz1)], col=INWALL, out=("n", 0, 0, -1))
    S.poly("t323_plain", [(i0, FLOOR, iz0), (i0, FLOOR, iz1), (i0, WALL_TOP, iz1), (i0, WALL_TOP, iz0)], col=INWALL, out=("n", 1, 0, 0))
    S.poly("t323_plain", [(i1, FLOOR, iz0), (i1, FLOOR, iz1), (i1, WALL_TOP, iz1), (i1, WALL_TOP, iz0)], col=INWALL, out=("n", -1, 0, 0))
    for (xa, xb, ya, yb) in ((i0, wx0, FLOOR, WALL_TOP), (wx0, wx1, FLOOR, wy0), (wx0, wx1, wy1, WALL_TOP), (wx1, dx0, FLOOR, WALL_TOP),
                             (dx0, dx1, dtop, WALL_TOP), (dx1, i1, FLOOR, WALL_TOP)):
        S.poly("t323_plain", [(xa, ya, iz0), (xb, ya, iz0), (xb, yb, iz0), (xa, yb, iz0)], col=INWALL, out=("n", 0, 0, 1))
    S.poly("t323_plain", [(i0, WALL_TOP - 0.02, iz0), (i1, WALL_TOP - 0.02, iz0), (i1, WALL_TOP - 0.02, iz1), (i0, WALL_TOP - 0.02, iz1)],
           col=(0.86, 0.86, 0.83), out=("n", 0, -1, 0))
    S.poly("t323_plain", [(i0, FLOOR + 0.002, iz0), (i1, FLOOR + 0.002, iz0), (i1, FLOOR + 0.002, iz1), (i0, FLOOR + 0.002, iz1)],
           col=FLOORC, out=("n", 0, 1, 0))
    # piso, blocos, rodapé e cantoneiras
    S.box("t323_plain", (W + 0.04, 0.08, D + 0.04), (0, FLOOR - 0.04, D / 2), col=(0.30, 0.30, 0.31))
    for bx in (-2.7, -0.9, 0.9, 2.7):
        for bz in (0.25, D - 0.25):
            S.box("t323_plain", (0.38, FLOOR - 0.08, 0.38), (bx, (FLOOR - 0.08) / 2, bz), col=CONC)
    S.box("t323_plain", (W + 0.03, 0.12, 0.02), (0, FLOOR + 0.06, -0.008), col=TRIM)
    for sx in (-1, 1):
        S.box("t323_metal", (0.07, h + 0.04, 0.07), (sx * (W / 2 - 0.01), wy, 0.0), col=ALU)
        S.box("t323_metal", (0.07, h + 0.04, 0.07), (sx * (W / 2 - 0.01), wy, D), col=ALU)


def _roof(S):
    S.box("t323_plain", (W + 0.3, 0.14, D + 0.3), (0, WALL_TOP + 0.07, D / 2), col=ROOF)
    S.box("t323_plain", (W + 0.32, 0.22, 0.05), (0, WALL_TOP + 0.05, -0.16), col=(0.82, 0.80, 0.72))   # testeira
    # calha (meia-cana) e condutor até o chão, à esquerda
    S.cyl("t323_metal", 0.055, W + 0.3, (-(W + 0.3) / 2, WALL_TOP + 0.02, -0.24), col=(0.62, 0.62, 0.6), axis="x", seg=8)
    gx = -W / 2 - 0.05
    S.tube("t323_metal", (gx + 0.12, WALL_TOP, -0.24), (gx, WALL_TOP - 0.25, -0.05), 0.035, col=(0.62, 0.62, 0.6))
    S.tube("t323_metal", (gx, WALL_TOP - 0.25, -0.05), (gx, 0.18, -0.05), 0.035, col=(0.62, 0.62, 0.6))
    S.tube("t323_metal", (gx, 0.18, -0.05), (gx - 0.12, 0.05, -0.18), 0.035, col=(0.62, 0.62, 0.6))
    for y in (0.6, 1.5, 2.4):
        S.box("t323_metal", (0.09, 0.03, 0.09), (gx, y, -0.03), col=(0.5, 0.5, 0.5))
    # letreiro luminoso (o kanji vem no jogo): caixa escura com a face de acrílico e pés
    S.box("t323_plain", (4.7, 0.78, 0.26), (-0.6, WALL_TOP + 0.55, 0.05), col=(0.10, 0.10, 0.12))
    sign = S.cells["decals"]["sign"]
    S.poly("t323_decal_glow", [(-2.9, WALL_TOP + 0.2, -0.085), (1.7, WALL_TOP + 0.2, -0.085), (1.7, WALL_TOP + 0.9, -0.085),
                               (-2.9, WALL_TOP + 0.9, -0.085)], "cell", cell=sign, out=("n", 0, 0, -1))
    for lx in (-2.4, 1.2):
        S.box("t323_metal", (0.06, 0.25, 0.06), (lx, WALL_TOP + 0.12, 0.1), col=(0.3, 0.3, 0.32))
    # ar-condicionado no teto? não: unidade externa fica no chão (pacote). Exaustor redondo no alto da lateral
    S.cyl("t323_metal", 0.16, 0.08, (W / 2, 2.35, 2.6), col=(0.7, 0.7, 0.68), axis="x", seg=14)
    for k in range(5):
        S.box("t323_plain", (0.01, 0.02, 0.26), (W / 2 + 0.085, 2.27 + k * 0.04, 2.6), col=(0.25, 0.25, 0.25))


def _window(S):
    wx0, wx1, wy0, wy1 = WIN
    f = 0.05
    S.box("t323_metal", (wx1 - wx0 + 2 * f, f, 0.1), ((wx0 + wx1) / 2, wy0 - f / 2, 0.02), col=ALU)
    S.box("t323_metal", (wx1 - wx0 + 2 * f, f, 0.1), ((wx0 + wx1) / 2, wy1 + f / 2, 0.02), col=ALU)
    for x in (wx0 - f / 2, wx1 + f / 2):
        S.box("t323_metal", (f, wy1 - wy0, 0.1), (x, (wy0 + wy1) / 2, 0.02), col=ALU)
    pw = (wx1 - wx0) / 3
    # 3 folhas: esquerda fixa, a do meio aberta (correu para trás da esquerda), direita fixa
    panes = [(wx0, wx0 + pw, -0.005), (wx0 + 0.12, wx0 + pw + 0.12, 0.035), (wx1 - pw, wx1, -0.005)]
    for i, (a, b, z) in enumerate(panes):
        S.box("t323_metal", (b - a, 0.035, 0.03), ((a + b) / 2, wy0 + 0.02, z), col=ALU)
        S.box("t323_metal", (b - a, 0.035, 0.03), ((a + b) / 2, wy1 - 0.02, z), col=ALU)
        for x in (a + 0.018, b - 0.018):
            S.box("t323_metal", (0.035, wy1 - wy0, 0.03), (x, (wy0 + wy1) / 2, z), col=ALU)
        S.poly("t323_glass", [(a + 0.03, wy0 + 0.035, z), (b - 0.03, wy0 + 0.035, z), (b - 0.03, wy1 - 0.035, z), (a + 0.03, wy1 - 0.035, z)],
               out=("n", 0, 0, -1))
    S.box("t323_metal", (0.02, 0.12, 0.02), (wx0 + pw + 0.08, (wy0 + wy1) / 2, 0.06), col=(0.2, 0.2, 0.2))   # puxador
    # adesivos no vidro da direita (horário de atendimento) e no da esquerda
    S.poly("t323_decal", [(wx1 - 0.36, wy0 + 0.06, -0.009), (wx1 - 0.08, wy0 + 0.06, -0.009), (wx1 - 0.08, wy0 + 0.44, -0.009),
                          (wx1 - 0.36, wy0 + 0.44, -0.009)], "cell", cell=S.cells["decals"]["notice_c"], out=("n", 0, 0, -1))
    # prateleira de inox por fora, mãos-francesas, campainha e prancheta
    S.box("t323_metal", (wx1 - wx0 + 0.1, 0.03, 0.34), ((wx0 + wx1) / 2, wy0 - 0.03, -0.17), col=(0.80, 0.81, 0.82))
    for x in (wx0 + 0.25, wx1 - 0.25):
        S.tube("t323_metal", (x, wy0 - 0.05, -0.3), (x, wy0 - 0.32, -0.01), 0.012, col=(0.6, 0.6, 0.6))
    S.cyl("t323_metal", 0.035, 0.02, (OPEN[0] + 0.25, wy0 - 0.015, -0.14), col=(0.85, 0.85, 0.82), seg=10)
    S.cyl("t323_metal", 0.028, 0.025, (OPEN[0] + 0.25, wy0 + 0.005, -0.14), col=(0.9, 0.85, 0.5), seg=10, r2=0.012)
    S.box("t323_plain", (0.24, 0.012, 0.32), (OPEN[1] - 0.2, wy0 - 0.008, -0.16), col=(0.45, 0.30, 0.18), ry=8)
    S.poly("t323_decal", [(OPEN[1] - 0.31, wy0 + 0.0, -0.29), (OPEN[1] - 0.09, wy0 + 0.0, -0.29), (OPEN[1] - 0.09, wy0 + 0.0, -0.04),
                          (OPEN[1] - 0.31, wy0 + 0.0, -0.04)], "cell", cell=S.cells["decals"]["paper"], out=("n", 0, 1, 0))
    # toldo e luminária sob o toldo
    S.box("t323_plain", (wx1 - wx0 + 1.9, 0.05, 0.8), ((wx0 + DOOR[1]) / 2 + 0.05, wy1 + 0.22, -0.38), col=(0.62, 0.64, 0.66))
    S.box("t323_plain", (wx1 - wx0 + 1.9, 0.12, 0.03), ((wx0 + DOOR[1]) / 2 + 0.05, wy1 + 0.18, -0.78), col=(0.55, 0.57, 0.6))
    for x in (wx0 - 0.1, DOOR[1] + 0.1):
        S.tube("t323_metal", (x, wy1 + 0.2, -0.76), (x, wy1 - 0.25, -0.01), 0.015, col=(0.55, 0.55, 0.57))
    S.box("t323_plain", (1.3, 0.06, 0.12), ((wx0 + wx1) / 2 - 0.3, wy1 + 0.16, -0.35), col=(0.85, 0.85, 0.85))
    S.box("t323_tube_out", (1.2, 0.03, 0.05), ((wx0 + wx1) / 2 - 0.3, wy1 + 0.12, -0.35), col=(1.0, 0.97, 0.9))


def _door(S):
    dx0, dx1, dtop = DOOR
    f = 0.05
    cx = (dx0 + dx1) / 2
    S.box("t323_metal", (dx1 - dx0 + 2 * f, f, 0.1), (cx, dtop + f / 2, 0.02), col=ALU)
    for x in (dx0 - f / 2, dx1 + f / 2):
        S.box("t323_metal", (f, dtop - FLOOR, 0.1), (x, (FLOOR + dtop) / 2, 0.02), col=ALU)
    S.box("t323_plain", (dx1 - dx0, 0.95, 0.04), (cx, FLOOR + 0.475, 0.03), col=(0.78, 0.79, 0.77))
    S.box("t323_metal", (dx1 - dx0, 0.06, 0.05), (cx, FLOOR + 0.98, 0.03), col=ALU)
    S.box("t323_metal", (dx1 - dx0, 0.06, 0.05), (cx, dtop - 0.03, 0.03), col=ALU)
    for x in (dx0 + 0.03, dx1 - 0.03):
        S.box("t323_metal", (0.06, dtop - FLOOR - 0.95, 0.05), (x, (FLOOR + 0.95 + dtop) / 2, 0.03), col=ALU)
    S.poly("t323_decal", [(dx0 + 0.06, FLOOR + 1.01, 0.012), (dx1 - 0.06, FLOOR + 1.01, 0.012), (dx1 - 0.06, dtop - 0.06, 0.012),
                          (dx0 + 0.06, dtop - 0.06, 0.012)], "cell", cell=S.cells["decals"]["frosted"], out=("n", 0, 0, -1))
    S.poly("t323_decal", [(cx - 0.17, FLOOR + 1.35, 0.009), (cx + 0.17, FLOOR + 1.35, 0.009), (cx + 0.17, FLOOR + 1.80, 0.009),
                          (cx - 0.17, FLOOR + 1.80, 0.009)], "cell", cell=S.cells["decals"]["notice_a"], out=("n", 0, 0, -1))
    S.box("t323_metal", (0.03, 0.03, 0.12), (dx1 - 0.12, FLOOR + 1.0, -0.04), col=(0.85, 0.85, 0.85))     # maçaneta
    S.box("t323_metal", (0.05, 0.14, 0.03), (dx1 - 0.12, FLOOR + 1.0, 0.0), col=(0.7, 0.7, 0.7))
    S.box("t323_plain", (dx1 - dx0 + 0.3, FLOOR - 0.04, 0.5), (cx, (FLOOR - 0.04) / 2, -0.25), col=CONC)    # degrau
    # lâmpada da porta (gaiola) acima do batente
    S.box("t323_metal", (0.12, 0.12, 0.08), (cx, dtop + 0.24, -0.04), col=(0.25, 0.25, 0.25))
    S.cyl("t323_glow", 0.05, 0.1, (cx, dtop + 0.12, -0.1), col=(1.0, 0.86, 0.6), seg=10)
    for k in range(4):
        a = math.tau * k / 4
        S.tube("t323_metal", (cx + 0.06 * math.cos(a), dtop + 0.1, -0.1 + 0.06 * math.sin(a)),
               (cx + 0.06 * math.cos(a), dtop + 0.24, -0.1 + 0.06 * math.sin(a)), 0.004, col=(0.2, 0.2, 0.2), seg=4)


def _inside(S):
    d = S.cells["decals"]
    wx0, wx1, wy0, wy1 = WIN
    # balcão de atendimento por dentro
    S.box("t323_plain", (wx1 - wx0 + 0.2, wy0 - FLOOR - 0.05, 0.42), ((wx0 + wx1) / 2, (FLOOR + wy0 - 0.05) / 2, 0.36),
          col=(0.66, 0.62, 0.55))
    S.box("t323_wood", (wx1 - wx0 + 0.24, 0.045, 0.62), ((wx0 + wx1) / 2, wy0 - 0.03, 0.39), mode="wood")
    top = wy0 - 0.0075
    # papéis, carimbo e almofada, telefone, porta-canetas, monitor (de costas) e teclado
    for i, (x, z, r) in enumerate(((-1.55, 0.32, 6), (-1.42, 0.36, -4), (0.15, 0.30, 12))):
        S.poly("t323_decal", [(x - 0.105, top + 0.002 * (i + 1), z - 0.15), (x + 0.105, top + 0.002 * (i + 1), z - 0.15),
                              (x + 0.105, top + 0.002 * (i + 1), z + 0.15), (x - 0.105, top + 0.002 * (i + 1), z + 0.15)],
               "cell", cell=d["paper"], out=("n", 0, 1, 0))
    S.box("t323_plain", (0.1, 0.012, 0.07), (-0.95, top + 0.006, 0.3), col=(0.12, 0.12, 0.14))
    S.cyl("t323_plain", 0.012, 0.06, (-0.82, top, 0.32), col=(0.55, 0.38, 0.2), seg=8)
    S.box("t323_plain", (0.2, 0.07, 0.22), (0.55, top + 0.035, 0.5), col=(0.16, 0.16, 0.17))
    S.box("t323_plain", (0.2, 0.04, 0.05), (0.55, top + 0.09, 0.44), col=(0.12, 0.12, 0.13))
    S.cyl("t323_plain", 0.04, 0.1, (0.3, top, 0.55), col=(0.2, 0.3, 0.55), seg=10)
    for k in range(4):
        S.tube("t323_plain", (0.29 + 0.01 * k, top + 0.08, 0.55), (0.27 + 0.02 * k, top + 0.18, 0.55 - 0.01 * k), 0.004,
               col=[(0.1, 0.1, 0.6), (0.7, 0.1, 0.1), (0.1, 0.1, 0.1), (0.9, 0.9, 0.2)][k], seg=4)
    mx, mz = -1.95, 0.42
    S.box("t323_plain", (0.5, 0.34, 0.05), (mx, top + 0.33, mz), col=(0.13, 0.13, 0.15), ry=-25)
    S.box("t323_plain", (0.06, 0.16, 0.06), (mx, top + 0.08, mz + 0.03), col=(0.13, 0.13, 0.15))
    S.box("t323_plain", (0.24, 0.015, 0.16), (mx, top + 0.008, mz + 0.03), col=(0.13, 0.13, 0.15))
    sc = d["screen"]
    q = [K.rot_y(p, -25) for p in ((0.23, -0.15, 0.03), (-0.23, -0.15, 0.03), (-0.23, 0.15, 0.03), (0.23, 0.15, 0.03))]
    S.poly("t323_decal_glow", [(mx + p[0], top + 0.33 + p[1], mz + p[2]) for p in q], "cell", cell=sc,
           uvs=[(sc[2], sc[1]), (sc[0], sc[1]), (sc[0], sc[3]), (sc[2], sc[3])], out=("n", *K.rot_y((0, 0, 1), -25)))
    S.box("t323_plain", (0.42, 0.02, 0.14), (-1.55, top + 0.012, 0.62), col=(0.85, 0.85, 0.82), ry=10)
    # parede do fundo: estante de pastas, quadro branco, relógio, calendário, kamidana
    bz = D - T - 0.02
    sx0, sx1 = -2.75, -0.75
    for k in range(5):
        S.box("t323_metal", (sx1 - sx0, 0.02, 0.36), ((sx0 + sx1) / 2, FLOOR + 0.05 + k * 0.42, bz - 0.18), col=STEEL)
    for x in (sx0, sx1):
        S.box("t323_metal", (0.025, 1.75, 0.36), (x, FLOOR + 0.875, bz - 0.18), col=STEEL)
    S.box("t323_metal", (sx1 - sx0, 1.75, 0.01), ((sx0 + sx1) / 2, FLOOR + 0.875, bz - 0.005), col=STEEL)
    b = d["binders"]
    for k in range(4):
        y0 = FLOOR + 0.07 + k * 0.42
        fill = [0.0, 0.15, 0.05, 0.3][k]
        S.poly("t323_decal", [(sx0 + 0.03 + fill, y0, bz - 0.33), (sx1 - 0.03, y0, bz - 0.33), (sx1 - 0.03, y0 + 0.31, bz - 0.33),
                              (sx0 + 0.03 + fill, y0 + 0.31, bz - 0.33)], "cell",
               cell=(b[0], b[1], b[0] + (b[2] - b[0]) * (1 - fill / 2), b[3]), out=("n", 0, 0, -1))
        S.box("t323_plain", (sx1 - sx0 - 0.06 - fill, 0.30, 0.25), ((sx0 + 0.03 + fill + sx1 - 0.03) / 2, y0 + 0.155, bz - 0.2),
              col=(0.15, 0.2, 0.35), faces="yYxX")
    S.box("t323_plain", (1.3, 0.92, 0.03), (0.3, 1.75, bz - 0.015), col=(0.6, 0.62, 0.64), front_cell=d["whiteboard"])
    S.box("t323_plain", (1.2, 0.03, 0.06), (0.3, 1.27, bz - 0.04), col=(0.6, 0.62, 0.64))
    S.cyl("t323_plain", 0.17, 0.04, (1.45, 2.42, bz - 0.04), col=(0.12, 0.12, 0.12), axis="z", seg=16)
    cl = d["clock"]
    S.poly("t323_decal", [(1.45 + 0.15 * math.cos(math.tau * i / 16), 2.42 + 0.15 * math.sin(math.tau * i / 16), bz - 0.045)
                          for i in range(16)],
           uvs=[((cl[0] + cl[2]) / 2 - (cl[2] - cl[0]) / 2 * math.cos(math.tau * i / 16) * 0.98,
                 (cl[1] + cl[3]) / 2 + (cl[3] - cl[1]) / 2 * math.sin(math.tau * i / 16) * 0.98) for i in range(16)],
           out=("n", 0, 0, -1))
    S.poly("t323_decal", [(1.9, 1.35, bz - 0.01), (2.45, 1.35, bz - 0.01), (2.45, 2.18, bz - 0.01), (1.9, 2.18, bz - 0.01)],
           "cell", cell=d["calendar"], out=("n", 0, 0, -1))
    S.poly("t323_decal", [(-0.55, 0.9, bz - 0.01), (-0.2, 0.9, bz - 0.01), (-0.2, 1.38, bz - 0.01), (-0.55, 1.38, bz - 0.01)],
           "cell", cell=d["notice_b"], out=("n", 0, 0, -1))
    # kamidana: prateleira alta com o santuário de madeira clara, oferendas e a corda shimenawa
    kx, ky = 1.0, 2.62
    S.box("t323_wood", (0.9, 0.03, 0.32), (kx, ky, bz - 0.16), mode="wood")
    S.box("t323_plain", (0.34, 0.24, 0.16), (kx, ky + 0.135, bz - 0.13), col=(0.86, 0.76, 0.58))
    S.box("t323_plain", (0.42, 0.04, 0.22), (kx, ky + 0.27, bz - 0.13), col=(0.42, 0.33, 0.22))
    S.box("t323_plain", (0.08, 0.12, 0.01), (kx, ky + 0.14, bz - 0.215), col=(0.75, 0.6, 0.25))
    for sx in (-1, 1):
        S.cyl("t323_plain", 0.02, 0.06, (kx + sx * 0.3, ky + 0.015, bz - 0.12), col=(0.95, 0.95, 0.92), seg=8)
        S.cyl("t323_plain", 0.035, 0.12, (kx + sx * 0.3, ky + 0.075, bz - 0.12), col=(0.15, 0.45, 0.2), seg=6, r2=0.01)
    S.tube("t323_plain", (kx - 0.45, ky - 0.02, bz - 0.33), (kx + 0.45, ky - 0.02, bz - 0.33), 0.015, col=(0.82, 0.74, 0.5), seg=6)
    for sx in (-0.25, 0.0, 0.25):
        S.box("t323_plain", (0.04, 0.12, 0.004), (kx + sx, ky - 0.1, bz - 0.335), col=(0.97, 0.97, 0.95))
    # arquivo de aço, ventilador em cima, cadeira
    S.box("t323_plain", (0.48, 1.32, 0.62), (2.55, FLOOR + 0.66, 2.7), col=(0.62, 0.64, 0.62))
    for k in range(4):
        S.box("t323_metal", (0.15, 0.02, 0.02), (2.55, FLOOR + 0.25 + k * 0.32, 2.38), col=(0.8, 0.8, 0.8))
    S.cyl("t323_plain", 0.1, 0.03, (2.55, FLOOR + 1.32, 2.7), col=(0.9, 0.9, 0.9), seg=12)
    S.box("t323_plain", (0.03, 0.2, 0.03), (2.55, FLOOR + 1.45, 2.7), col=(0.9, 0.9, 0.9))
    S.cyl("t323_plain", 0.16, 0.08, (2.55, FLOOR + 1.62, 2.62), col=(0.92, 0.92, 0.95), axis="z", seg=16)
    S.cyl("t323_plain", 0.03, 0.2, (-2.2, FLOOR, 1.85), col=(0.15, 0.15, 0.16), seg=8)
    S.box("t323_plain", (0.46, 0.08, 0.44), (-2.2, FLOOR + 0.5, 1.85), col=(0.15, 0.2, 0.35))
    S.box("t323_plain", (0.44, 0.5, 0.07), (-2.2, FLOOR + 0.82, 2.06), col=(0.15, 0.2, 0.35))
    # luminária de teto (o tubo, material próprio, pisca no jogo)
    S.box("t323_plain", (1.4, 0.06, 0.28), (-0.6, WALL_TOP - 0.06, 1.3), col=(0.9, 0.9, 0.88))
    for dz in (-0.07, 0.07):
        S.cyl("t323_tube", 0.016, 1.25, (-1.225, WALL_TOP - 0.11, 1.3 + dz), col=(1.0, 0.98, 0.94), axis="x", seg=8)


def _outside(S, P):
    """Objetos dos pacotes em volta da casinha (P = modelos lidos)."""
    c = S.cells["props"]
    S.mesh("t323_props", P["aircon"], at=(-W / 2 - 0.5, 0.0, 1.1), ry=90, cell=c["aircon"])
    S.tube("t323_metal", (-W / 2 - 0.2, 1.1, 1.35), (-W / 2 - 0.02, 1.1, 1.35), 0.03, col=(0.85, 0.85, 0.8))
    S.tube("t323_plain", (-W / 2 - 0.2, 1.05, 1.25), (-W / 2 - 0.02, 1.05, 1.25), 0.02, col=(0.85, 0.85, 0.8))
    S.mesh("t323_props", P["ebox"], at=(-W / 2 - 0.35, 0.0, 2.75), ry=90, cell=c["ebox"], scale=0.8)
    S.mesh("t323_props", P["dumpster"], at=(-W / 2 - 1.6, 0.0, 4.6), ry=8, cell=c["dumpster"])
    S.mesh("t323_props", P["pallets"], at=(W / 2 + 1.4, 0.0, -0.7), ry=-12, cell=c["pallet"])
    S.mesh("t323_props", P["bags"], at=(W / 2 + 1.7, 0.0, 1.7), ry=4, cell=c["bags"], scale=0.82)
    S.mesh("t323_props", P["drums"], at=(W / 2 + 0.55, 0.0, 3.25), ry=20, cell=c["drums"])
    S.mesh("t323_props", P["drum_red"], at=(-W / 2 - 0.55, 0.0, -0.45), ry=40, cell=c["barrel_red"])
    S.mesh("t323_props", P["crate_long"], at=(-W / 2 - 1.15, 0.0, -1.35), ry=-80, cell=c["crate"])
    S.mesh("t323_props", P["crate_sq"], at=(-W / 2 - 1.05, 0.67, -1.25), ry=-60, cell=c["crate"], scale=0.75)
    # caixas de papelão no palete simples, debaixo da janela à esquerda
    S.mesh("t323_props", P["pallet_single"], at=(-2.4, 0.0, -1.25), ry=3, cell=c["pallet"], scale=0.7)
    y = 0.155
    boxes = [("PaperBox01", -2.62, -1.05, 0, 1.0), ("PaperBox04", -2.15, -1.12, 10, 1.0), ("PaperBox02", -2.6, -1.5, -6, 1.2),
             ("PaperBox01", -2.18, -1.55, 90, 1.0), ("PaperBox03", -2.55, -1.25, 15, 1.0), ("PaperBox02", -2.2, -1.3, 30, 1.0)]
    for i, (name, x, z, r, s) in enumerate(boxes):
        h = K.size_of(P[name])[1] * s
        yy = y if i < 4 else y + 0.30
        S.mesh("t323_props", P[name], at=(x, yy, z), ry=r, cell=c["cardboard"], scale=s,
               col=(1.0, 0.96 - 0.04 * (i % 3), 0.92 - 0.05 * (i % 2)))
    # caixas plásticas empilhadas ao lado da porta
    stack = [("PlasticBox02_Blue", "plastic_blue", 0.0, 0), ("PlasticBox02_Blue", "plastic_blue", 0.3, 4),
             ("PlasticBox02_Yellow", "plastic_yellow", 0.6, -3), ("PlasticBox02_Grey", "plastic_green", 0.0, 0)]
    for i, (name, cell, yy, r) in enumerate(stack):
        bx = 2.75 if i < 3 else 3.25
        S.mesh("t323_props", P[name], at=(bx, yy, -0.75), ry=90 + r, cell=c[cell])
    # carrinho de palete (paleteira) estacionado
    _pallet_jack(S, (0.9, 0.0, -1.85), 28)
    # cone de trânsito
    cx, cz = -0.2, -2.6
    S.box("t323_plain", (0.36, 0.03, 0.36), (cx, 0.015, cz), col=(0.08, 0.08, 0.08))
    S.cyl("t323_plain", 0.15, 0.62, (cx, 0.03, cz), col=(0.95, 0.35, 0.08), seg=12, r2=0.025, caps=False)
    S.cyl("t323_plain", 0.112, 0.12, (cx, 0.2, cz + 0.0), col=(0.95, 0.95, 0.92), seg=12, r2=0.09, caps=False)


def _pallet_jack(S, at, ry):
    def B(size, c, col, mat="t323_plain"):
        p = K.rot_y(c, ry)
        S.box(mat, size, (at[0] + p[0], at[1] + p[1], at[2] + p[2]), col=col, ry=ry)
    red, dark = (0.78, 0.12, 0.1), (0.1, 0.1, 0.11)
    for sx in (-0.2, 0.2):
        B((0.16, 0.06, 1.15), (sx, 0.06, 0.0), red)
        S.cyl("t323_plain", 0.04, 0.07, tuple(a + b for a, b in zip(at, K.rot_y((sx, 0.0, 0.52), ry))), col=dark, seg=8)
    B((0.56, 0.16, 0.22), (0.0, 0.1, -0.62), red)
    B((0.16, 0.34, 0.16), (0.0, 0.33, -0.66), red)
    p0 = K.rot_y((0.0, 0.48, -0.66), ry)
    p1 = K.rot_y((0.0, 1.18, -0.95), ry)
    S.tube("t323_metal", tuple(a + b for a, b in zip(at, p0)), tuple(a + b for a, b in zip(at, p1)), 0.02, col=red)
    q0 = K.rot_y((-0.14, 1.18, -0.95), ry)
    q1 = K.rot_y((0.14, 1.18, -0.95), ry)
    S.tube("t323_plain", tuple(a + b for a, b in zip(at, q0)), tuple(a + b for a, b in zip(at, q1)), 0.022, col=dark)


def build(S, P):
    _walls(S)
    _roof(S)
    _window(S)
    _door(S)
    _inside(S)
    _outside(S, P)
