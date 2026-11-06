"""T-329: prédio grande ao fundo do menu = "IBuilding49" (docs/Referencias/Menu - Objetos) como o centro de
distribuição da transportadora fictícia 丸八運輸 (a mesma da casinha de Fretes): galpão industrial de 37,7 x 17,7 m, 9,4 m
na fachada alta, faixa dupla de janelas em cima, 4 portas de enrolar nas pontas.

Coordenadas Godot LOCAIS (t323_kit): fachada alta (a das janelas) = -z, chão em y = 0, centro da planta na origem.
Redução: tira fios, alças, braçadeiras, parafusos, dobradiças, grelhas e luminárias de parede miúdas (~12 mil tri) e
os canos/calhas da fachada de trás (não aparecem); fica ~9 mil tri. A cor vem de building.png (8K -> 1024, x AO).
Os VIDROS (faces cuja UV cai no vidro do mapa de reflexo do original) viram o material t329_win com uma célula de
windows.png por vidro: cada janela (baia de 4,7 m x andar) sorteia acesa quente / fria / persiana / apagada (semente fixa).
Acréscimos nossos: luminárias de parede acesas e a moldura do letreiro luminoso no telhado (o texto é do jogo).
"""
from __future__ import annotations

import random

from . import t323_kit as K

DROP = r"Wire|Handle|Clamp|Bolt|Screw|Hinge|WalllLight|VentGrids|VentSystem|SystemPipe004|Rainsystem002"
MAT = "t329_b49"
WIN = "t329_win"
TOP = 9.40                      # beiral da fachada alta
SIGN = {"w": 9.0, "h": 1.7, "x": -3.0, "z": -7.2, "y": 9.55}   # letreiro no telhado (local)


def xf(p):
    """Godot do FBX -> local (gira 180 graus: a fachada das janelas fica em -z)."""
    return (-p[0], p[1], -p[2])


def _state(seed: int, high: bool) -> str:
    r = random.Random(seed).random()
    if high:                                         # faixa de cima: o turno da noite com os tubos acesos
        return "cool" if r < 0.5 else ("warm" if r < 0.72 else ("blind" if r < 0.82 else "dark"))
    return "warm" if r < 0.3 else ("cool" if r < 0.45 else ("blind" if r < 0.6 else "dark"))


def build(S, raw: dict, glass, win_cells: dict) -> dict:
    """raw = read_fbx(..., center=False); glass(u, v) -> True no vidro. Devolve a contagem por estado."""
    count = {}
    for name in sorted(raw):
        for pts, uvs, _m in raw[name]:
            q = [xf(p) for p in pts]
            uc = sum(u for u, _v in uvs) / len(uvs)
            vc = sum(v for _u, v in uvs) / len(uvs)
            n = K._normal(q)
            if name == "IBuilding49" and abs(n[1]) < 0.5 and glass(uc, vc):
                c = [sum(p[i] for p in q) / len(q) for i in range(3)]
                along = c[0] if abs(n[2]) > abs(n[0]) else c[2]
                face = (2 if abs(n[2]) > abs(n[0]) else 0) * (1 if (n[2] + n[0]) > 0 else -1)
                key = ((face + 3) * 73856093) ^ (int((along + 18.86) / 4.715) * 19349663) ^ (int(c[1] / 1.4) * 83492791)
                st = _state(key & 0xFFFFFFFF, c[1] > 4.5)
                count[st] = count.get(st, 0) + 1
                S.poly(WIN, q, "cell", cell=win_cells[st])
                continue
            S.poly(MAT, q, uvs=[(min(max(u, 0.0), 1.0), min(max(v, 0.0), 1.0)) for u, v in uvs])
    _lamps(S)
    _sign_frame(S)
    return count


def _lamps(S):
    """Luminárias de parede (caixa escura + lente acesa) na fachada das janelas e sobre as 4 portas das pontas."""
    for x in (-16.1, -7.0, 2.4, 11.8):
        S.box("t323_metal", (0.42, 0.14, 0.3), (x, 3.6, -8.5), col=(0.14, 0.14, 0.16))
        S.box("t323_glow", (0.34, 0.03, 0.22), (x, 3.525, -8.55), col=(1.0, 0.86, 0.62))
    for sx in (-1, 1):
        for zc in (-0.9, 4.69):
            x = sx * 18.95
            S.box("t323_metal", (0.3, 0.14, 0.5), (x, 4.3, zc), col=(0.14, 0.14, 0.16))
            S.box("t323_glow", (0.22, 0.03, 0.42), (x, 4.225, zc), col=(1.0, 0.86, 0.62))


def _sign_frame(S):
    """Moldura do letreiro luminoso no telhado: caixa de chapa, face de acrílico acesa (o jogo põe o texto) e 2 pés."""
    w, h, x, z, y = SIGN["w"], SIGN["h"], SIGN["x"], SIGN["z"], SIGN["y"]
    S.box("t323_metal", (w + 0.3, h + 0.3, 0.45), (x, y + h / 2 + 0.25, z), col=(0.12, 0.12, 0.14))
    S.box("t323_glow", (w, h, 0.02), (x, y + h / 2 + 0.25, z - 0.235), col=(0.95, 0.96, 1.0))
    for sx in (-1, 1):
        S.box("t323_metal", (0.16, 0.6, 0.16), (x + sx * (w / 2 - 0.6), y - 0.0, z + 0.1), col=(0.2, 0.2, 0.22))
        S.box("t323_metal", (0.12, 0.12, 1.6), (x + sx * (w / 2 - 0.6), y - 0.2, z + 0.8), col=(0.2, 0.2, 0.22))
