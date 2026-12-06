# -*- coding: utf-8 -*-
"""T-621 (PROMPT 32 Parte 2, etapa 3): resumo das medicoes (race_intensity_t601.gd) para o ajuste fino. NAO e codigo do jogo.

    python -I docs/corrida/resumo_t621.py ARQ.csv [ARQ2.csv ...] [--por=fase|chefe|estilo|nivel] [--md]

Colunas por grupo: corridas, vitoria do jogador, margem media de chegada (s; > 0 = o jogador chegou antes; corrida que
estourou o prazo conta pelo tempo da corrida), maior trecho sem evento (media / pior; meta <= 40 s), corridas com o maior
trecho <= 40 s, maior trecho sem contato (rival a mais de 30 m; media), corrida morta (s), tempo em contato (%), s entre
eventos, assistencia (sempre 0). Varios arquivos = uma linha por arquivo para cada grupo (antes -> depois).
Por "nivel": N1 (f01-f05), N2 (f06-f10), Renji (f11), Daichi (f12) = a curva de dificuldade pedida pelo Marco.
"""
import csv
import os
import sys
from collections import OrderedDict

sys.stdout.reconfigure(encoding="utf-8")
CHEFE = {"boss_kanto_02": "Daigo", "boss_punk": "Reika Nakamura", "boss_veteran": "Takeshi", "boss_drift": "Ren",
         "boss_geisha": "Miyuki", "boss_suit": "Renji", "boss_oyabun": "Daichi"}
NIVEL = {"f01": "N1", "f02": "N1", "f03": "N1", "f04": "N1", "f05": "N1", "f06": "N2", "f07": "N2", "f08": "N2",
         "f09": "N2", "f10": "N2", "f11": "Renji", "f12": "Daichi"}


def num(r, k, d=0.0):
    try:
        return float(r.get(k, d) or d)
    except ValueError:
        return d


def margem(r):
    tj = num(r, "t_jogador_s", -1.0)
    tr = num(r, "t_rival_s", -1.0)
    dur = num(r, "dur_s")
    tj = tj if tj > 0 else dur + 30.0
    tr = tr if tr > 0 else dur + 30.0
    return tr - tj


def grupo(r, por):
    if por == "estilo":
        return r["estilo"]
    if por == "nivel":
        return NIVEL.get(r["fase"], r["fase"])
    if por == "rota":
        return r["rota"]
    nome = CHEFE.get(r["rival"], r["rival"]) + (" N%s" % r["rival_nivel"] if r["rival"] in CHEFE else "")
    if por == "chefe":
        return nome
    return r["fase"] + " " + nome


def stats(rows):
    n = max(len(rows), 1)
    dur = sum(num(r, "dur_s") for r in rows) or 1e-6
    m2 = [num(r, "max_sem_evento_s") for r in rows]
    return {
        "n": len(rows),
        "win": 100.0 * sum(1 for r in rows if r["resultado"] == "vitoria") / n,
        "marg": sum(margem(r) for r in rows) / n,
        "max": sum(m2) / n, "pior": max(m2) if m2 else 0.0,
        "ok40": sum(1 for x in m2 if x <= 40.0),
        "nocont": sum(num(r, "max_sem_contato_s") for r in rows) / n,
        "morta": sum(num(r, "morta_s") for r in rows) / n,
        "cont": 100.0 * sum(num(r, "contato_s") for r in rows) / dur,
        "iv": sum(num(r, "intervalo_medio_s") for r in rows) / n,
        "ass": sum(num(r, "assist_s") for r in rows),
    }


def main():
    files = [a for a in sys.argv[1:] if not a.startswith("--")]
    por = "fase"
    for a in sys.argv[1:]:
        if a.startswith("--por="):
            por = a.split("=", 1)[1]
    sets = [list(csv.DictReader(open(f, encoding="utf-8"))) for f in files]
    order = OrderedDict()
    for rows in sets:
        for r in rows:
            order.setdefault(grupo(r, por), None)
    if por == "nivel":
        order = OrderedDict((k, None) for k in ["N1", "N2", "Renji", "Daichi"] if k in order)
    print("| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | "
          "Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for g in list(order) + ["**todas**"]:
        cells = []
        for rows in sets:
            sel = rows if g == "**todas**" else [r for r in rows if grupo(r, por) == g]
            cells.append(stats(sel))
        def j(fmt, k):
            return " → ".join(fmt % c[k] for c in cells)
        print("| %s | %s | %s | %s | %s / %s | %s | %s | %s | %s | %s | %s |" % (
            g, j("%d", "n"), j("%.0f%%", "win"), j("%+.1f", "marg"), j("%.0f", "max"), j("%.0f", "pior"),
            " → ".join("%d/%d" % (c["ok40"], c["n"]) for c in cells), j("%.0f", "nocont"), j("%.0f", "morta"),
            j("%.0f%%", "cont"), j("%.0f", "iv"), j("%.0f", "ass")))


if __name__ == "__main__":
    main()
