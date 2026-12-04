# -*- coding: utf-8 -*-
"""T-604 (PROMPT 32 Parte 2): graficos antes x depois da corrida intensa. NAO e codigo do jogo.

    python -I docs/corrida/graficos_t604.py

Le docs/corrida/t604/antes/ e docs/corrida/t604/depois/ (race_intensity_t601.gd: intensidade_*.csv e distancia_*.csv,
mesmo piloto e mesmas sementes; "antes" = interruptores desligados, "depois" = --eco=p32).
Grava em docs/corrida/t604/: barras por fase (corrida morta e maior trecho sem evento) e a distancia ao longo da
corrida (semente 7001) nas fases 1, 6, 11 e 12.
"""
import glob
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import graficos as G      # noqa: E402

T604 = os.path.join(AQUI, "t604")


def ler(sub, prefixo):
    fs = sorted(glob.glob(os.path.join(T604, sub, prefixo + "_chefes_*.csv")))
    if not fs:
        return []
    G.AQUI = os.path.dirname(fs[0])
    rows = G.ler(os.path.basename(fs[0]))
    G.AQUI = AQUI
    return rows


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    a, b = ler("antes", "intensidade"), ler("depois", "intensidade")
    da, db = ler("antes", "distancia"), ler("depois", "distancia")
    if not (a and b):
        print("faltam CSV em", T604)
        return
    G.AQUI = T604
    fases = sorted({r["fase"] for r in a + b})
    grupos = []
    for f in fases:
        ra = G.resumo([r for r in a if r["fase"] == f])
        rb = G.resumo([r for r in b if r["fase"] == f])
        if ra and rb:
            grupos.append((f, {"a_morta": ra["morta"], "b_morta": rb["morta"], "a_sem": ra["sem_evento"], "b_sem": rb["sem_evento"]}))
    G.grafico_barras("t604_fases", "Jogador forte x chefe: antes x depois (interruptores ligados), média das sementes", grupos,
                     [("a_morta", "corrida morta s (antes)", "#ff6b5a"), ("b_morta", "corrida morta s (depois)", "#3fe07a"),
                      ("a_sem", "maior s sem evento (antes)", "#ffb347"), ("b_sem", "maior s sem evento (depois)", "#21e6ff")],
                     linha_meta=G.META_SEM_DISPUTA)
    for f in ("f01", "f06", "f11", "f12"):
        series = []
        for i, (rows, rot) in enumerate(((da, "antes"), (db, "depois"))):
            pts = [(float(r["t"]), float(r["gap_m"])) for r in rows if r["fase"] == f]
            if pts:
                series.append((rot, ("#ff6b5a", "#3fe07a")[i], pts))
        if len(series) == 2:
            G.grafico_linhas("t604_distancia_%s" % f, "Distância jogador forte − chefe, %s, semente 7001 (acima de 0 = jogador na "
                             "frente)" % f, series, "metros", faixas=[(-30, 30, "#3fe07a", "em contato (±30 m)")])
    G.AQUI = AQUI
    print("gravado em", T604)


if __name__ == "__main__":
    main()
