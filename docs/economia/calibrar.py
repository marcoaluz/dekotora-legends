# -*- coding: utf-8 -*-
"""T-432: calibra a proposta mexendo em parametros sem editar o parametros.json.

    python -I docs/economia/calibrar.py '{"multiplicador_frete": 0.7, "combustivel.tanque": 5}' [sementes]

Imprime, para casual / regular / intenso, os dias (mediana) ate cada marco e a razao intenso / casual.
"""
import copy
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import simulador as S   # noqa: E402


def aplicar(cen, mud):
    cen = copy.deepcopy(cen)
    for k, v in mud.items():
        if "." in k:
            a, b = k.split(".", 1)
            cen[a][b] = v
        else:
            cen[k] = v
    return cen


def main():
    mud = json.loads(sys.argv[1]) if len(sys.argv) > 1 else {}
    sem = int(sys.argv[2]) if len(sys.argv) > 2 else 6
    params, dados, med = S.carregar()
    cen = aplicar(params["cenarios"]["proposta"], mud)
    out = {}
    for pf in ("casual", "regular", "intenso"):
        r = S.rodar(params, dados, med, "proposta", pf, sem, cen=cen)
        out[pf] = r
        print(f"{pf:8s} " + " | ".join(f"{S.NOME_MARCO[m]} {r[m]['dias']}d/{r[m]['horas']}h" for m in S.MARCOS)
              + f" | ganho/corrida {r['ganho_medio_corrida']} vitoria {r['ganho_medio_vitoria']} | treino {r['treinos_pct']}%")
    c = out["casual"]["caminhao_completo"]["dias"]
    i = out["intenso"]["caminhao_completo"]["dias"]
    if c and i:
        print(f"caminhao completo: intenso / casual = {i / c:.2f}")


if __name__ == "__main__":
    main()
