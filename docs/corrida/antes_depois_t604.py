# -*- coding: utf-8 -*-
"""T-604 (PROMPT 32 Parte 2): tabela compacta ANTES -> DEPOIS (mesmo piloto, mesmas sementes). NAO e codigo do jogo.

    python -I docs/corrida/antes_depois_t604.py ANTES.csv DEPOIS.csv [--por=fase|estilo|chefe|rota]

Colunas: vitoria do jogador, corrida morta (s), tempo em contato, s entre eventos (v1 antes; v2 depois, que soma os
movimentos novos do rival), maior trecho sem evento, contato perdido -> recuperado (so no depois: a T-601 nao media),
assistencia (s).
"""
import csv
import os
import sys
from collections import OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import resumo_t604 as R      # noqa: E402


def grupo(r, por):
    if por == "estilo":
        return r["estilo"]
    if por == "rota":
        return r["rota"]
    if por == "chefe":
        return R.CHEFE.get(r["rival"], r["rival"]) + (" N%s" % r["rival_nivel"] if r["rival"] in R.CHEFE else "")
    return r["fase"] + " " + R.CHEFE.get(r["rival"], r["rival"]) + (" N%s" % r["rival_nivel"] if r["rival"] in R.CHEFE else "")


def stats(rows):
    n = max(len(rows), 1)
    dur = sum(R.num(r, "dur_s") for r in rows) or 1e-6
    return {
        "win": 100.0 * sum(1 for r in rows if r["resultado"] == "vitoria") / n,
        "morta": R.media([R.num(r, "morta_s") for r in rows]),
        "cont": 100.0 * sum(R.num(r, "contato_s") for r in rows) / dur,
        "iv": R.media([R.num(r, "intervalo_medio_s") for r in rows]),
        "max": R.media([R.num(r, "max_sem_evento_s") for r in rows]),
        "lost": sum(R.num(r, "rival_caiu") + R.num(r, "jogador_caiu") for r in rows),
        "back": sum(R.num(r, "rival_voltou") + R.num(r, "jogador_voltou") for r in rows),
        "ass": sum(R.num(r, "assist_s") for r in rows),
        "n": len(rows),
    }


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    por = "fase"
    for a in sys.argv[1:]:
        if a.startswith("--por="):
            por = a.split("=", 1)[1]
    with open(args[0], encoding="utf-8") as f:
        a_rows = list(csv.DictReader(f))
    with open(args[1], encoding="utf-8") as f:
        b_rows = list(csv.DictReader(f))
    ga, gb = OrderedDict(), OrderedDict()
    for r in a_rows:
        ga.setdefault(grupo(r, por), []).append(r)
    for r in b_rows:
        gb.setdefault(grupo(r, por), []).append(r)
    print("| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | "
          "Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |")
    print("|---|---|---|---|---|---|---|---|---|")
    keys = list(gb.keys()) + [k for k in ga if k not in gb]
    for k in keys + ["**todas**"]:
        ra = a_rows if k == "**todas**" else ga.get(k, [])
        rb = b_rows if k == "**todas**" else gb.get(k, [])
        if not ra or not rb:
            continue
        x, y = stats(ra), stats(rb)
        print(f"| {k} | {y['n']} | {x['win']:.0f}% → {y['win']:.0f}% | {x['morta']:.0f} → {y['morta']:.0f} | "
              f"{x['cont']:.0f}% → {y['cont']:.0f}% | {x['iv']:.0f} → {y['iv']:.0f} | {x['max']:.0f} → {y['max']:.0f} | "
              f"{y['back']:.0f} de {y['lost']:.0f} | {y['ass']:.0f} |")


if __name__ == "__main__":
    main()
