# -*- coding: utf-8 -*-
"""T-601 (PROMPT 32, Parte 1): grafico ESPERADO da distancia jogador-rival (item 3a). NAO e codigo do jogo.

    python -I docs/corrida/esperado.py

Linha vermelha = MEDIDO hoje (jogador forte x Daigo N2, f06, semente 7001, docs/corrida/prototipo/forte_atual).
Linhas verde e cinza = ILUSTRACAO (desenhadas a mao, nao medidas): o alvo da proposta e o extremo a evitar ("grudada").
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import graficos as G      # noqa: E402


def medido():
    p = os.path.join(AQUI, "prototipo", "forte_atual")
    G.AQUI = p
    rows = G.ler("distancia_chefes_atual.csv")
    G.AQUI = AQUI
    return [(float(r["t"]), float(r["gap_m"])) for r in rows if r["fase"] == "f06" and r["estilo"] == "forte"]


def alvo(dur):
    """Ilustracao: o jogador abre vantagem em trechos bons, o rival volta (vacuo, transito, erro do jogador), troca de
    posicao 4 vezes, o jogador vence por ~40 m. Distancia sempre entre -60 e +140 m."""
    keys = [(0, 0), (12, 8), (25, -15), (38, 10), (55, 60), (70, 95), (82, 70), (95, 25), (105, 5), (112, -12), (125, -30),
            (138, -8), (150, 15), (165, 70), (180, 120), (192, 90), (205, 40), (215, 12), (228, 25), (240, 45), (dur, 40)]
    pts = []
    for i in range(len(keys) - 1):
        (t0, g0), (t1, g1) = keys[i], keys[i + 1]
        n = max(int(t1 - t0), 1)
        for k in range(n):
            u = k / n
            u = 0.5 - 0.5 * math.cos(math.pi * u)
            pts.append((t0 + (t1 - t0) * k / n, g0 + (g1 - g0) * u))
    pts.append(keys[-1])
    return pts


def grudada(dur):
    """Ilustracao do extremo a evitar: borracha, sempre dentro de +-15 m, nao importa o que o jogador faz."""
    return [(t, 12.0 * math.sin(t / 9.0) + 4.0 * math.sin(t / 2.7)) for t in range(0, int(dur) + 1)]


def main():
    m = medido()
    dur = m[-1][0] if m else 250.0
    series = [("MEDIDO hoje: corrida morta", "#ff6b5a", m),
              ("ilustração: proposta (alvo)", "#3fe07a", alvo(dur)),
              ("ilustração: grudada (a evitar)", "#9aa3c0", grudada(dur))]
    G.grafico_linhas("distancia_esperada", "Distância jogador − rival: hoje (medido, f06, jogador forte) × alvo da proposta "
                     "(ilustração)", series, "metros (acima de 0 = jogador na frente)",
                     faixas=[(-30, 30, "#3fe07a", "em contato (±30 m)"), (100, 2000, "#ff6b5a", "corrida morta (> 100 m)")])


if __name__ == "__main__":
    main()
