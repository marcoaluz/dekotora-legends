# -*- coding: utf-8 -*-
"""T-604 (PROMPT 32 Parte 2): resumo das medicoes de intensidade (race_intensity_t601.gd), antes x depois.
NAO e codigo do jogo.

    python -I docs/corrida/resumo_t604.py ARQ.csv [ARQ2.csv ...] [--por=fase|estilo|chefe] [--md]

Cada linha da saida: vitoria do jogador, distancia maxima (media/pior), corrida morta (s e %), tempo em contato,
s entre eventos (definicao T-601 "v1" e com os movimentos novos da IA "v2"), maior trecho sem evento (media/pior, v1 e
v2), contato perdido -> recuperado (qualquer lado), defesas/ataques da IA por corrida, assistencia (sempre 0).
"""
import csv
import sys
from collections import OrderedDict

CHEFE = {"boss_kanto_02": "Daigo", "boss_punk": "Reika Nakamura", "boss_veteran": "Takeshi", "boss_drift": "Ren",
         "boss_geisha": "Miyuki", "boss_suit": "Renji", "boss_oyabun": "Daichi"}


def num(r, k, d=0.0):
    try:
        return float(r.get(k, d) or d)
    except ValueError:
        return d


def media(xs):
    return sum(xs) / len(xs) if xs else 0.0


def linha(nome, rows):
    n = len(rows)
    win = 100.0 * sum(1 for r in rows if r["resultado"] == "vitoria") / max(n, 1)
    dmax = [num(r, "dist_max_m") for r in rows]
    dur = [num(r, "dur_s") for r in rows]
    morta = [num(r, "morta_s") for r in rows]
    cont = [num(r, "contato_s") for r in rows]
    iv1 = [num(r, "intervalo_v1_s", num(r, "intervalo_medio_s")) for r in rows]
    iv2 = [num(r, "intervalo_medio_s") for r in rows]
    m1 = [num(r, "max_sem_evento_v1_s", num(r, "max_sem_evento_s")) for r in rows]
    m2 = [num(r, "max_sem_evento_s") for r in rows]
    lost = sum(num(r, "rival_caiu") + num(r, "jogador_caiu") for r in rows)
    back = sum(num(r, "rival_voltou") + num(r, "jogador_voltou") for r in rows)
    sep = sum(num(r, "rival_largado") for r in rows)
    rec = sum(num(r, "rival_retomou") for r in rows)
    ok40 = sum(1 for x in m2 if x <= 40.0)
    dfs = media([num(r, "rival_defesas") for r in rows])
    ats = media([num(r, "rival_ataques") for r in rows])
    ass = sum(num(r, "assist_s") for r in rows)
    pm = 100.0 * sum(morta) / max(sum(dur), 1e-6)
    pc = 100.0 * sum(cont) / max(sum(dur), 1e-6)
    return (f"| {nome} | {n} | {win:.0f}% | {media(dmax):.0f} / {max(dmax) if dmax else 0:.0f} m | {media(morta):.0f} s ({pm:.0f}%) | "
            f"{pc:.0f}% | {media(iv1):.0f} / {media(iv2):.0f} | {media(m1):.0f} / {media(m2):.0f} (pior {max(m2) if m2 else 0:.0f}) | "
            f"{ok40}/{n} | {back:.0f}/{lost:.0f} | {rec:.0f}/{sep:.0f} | {dfs:.1f} / {ats:.1f} | {ass:.0f} |")


CAB = ("| Grupo | Corridas | Vitória do jogador | Dist. máx (média / pior) | Corrida morta | Em contato | "
       "s entre eventos v1 / v2 [15–25] | Maior trecho sem evento v1 / v2 [≤ 40] | Corridas com trecho ≤ 40 s | "
       "Contato recuperado / perdido | Rival ultrapassado retomou / largado | Defesas / ataques da IA por corrida | Assistência (s) |\n"
       "|---|---|---|---|---|---|---|---|---|---|---|---|---|")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    por = "fase"
    for a in sys.argv[1:]:
        if a.startswith("--por="):
            por = a.split("=", 1)[1]
    for path in args:
        with open(path, encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
        print(f"\n### {path.replace(chr(92), '/').split('/')[-1]}\n")
        print(CAB)
        grupos = OrderedDict()
        for r in rows:
            if por == "estilo":
                k = r["estilo"]
            elif por == "chefe":
                k = CHEFE.get(r["rival"], r["rival"]) + (" N%s" % r["rival_nivel"] if r["rival"] in CHEFE else "")
            else:
                k = r["fase"] + " " + CHEFE.get(r["rival"], r["rival"])
            grupos.setdefault(k, []).append(r)
        for k, rs in grupos.items():
            print(linha(k, rs))
        print(linha("**todas**", rows))


if __name__ == "__main__":
    main()
