# -*- coding: utf-8 -*-
"""T-432: simulador da economia do Chrome Dynasty (so biblioteca padrao; rodar com `python -I`).

    python -I docs/economia/simulador.py            # cenarios 'atual' e 'proposta', 3 perfis, graficos, planilha
    python -I docs/economia/simulador.py --rapido   # menos sementes (para calibrar)

Le os dados reais (ler_dados.py: game/data/*.tres + constantes do codigo), a medicao das corridas no Godot
(medicao.py) e os parametros (parametros.json). Grava em docs/economia/saida/.
"""
import copy
import csv
import json
import os
import statistics
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import ler_dados          # noqa: E402
import medicao            # noqa: E402
from modelo import Economia, Jogador, rarity_of   # noqa: E402

SAIDA = os.path.join(AQUI, "saida")
MARCOS = ["primeira_peca", "primeira_rara", "fase_5", "campanha_completa", "caminhao_cheio", "caminhao_completo", "colecao_100"]
NOME_MARCO = {"primeira_peca": "1a peca", "primeira_rara": "1a rara", "fase_5": "fase 5", "campanha_completa": "campanha 12/12",
              "caminhao_cheio": "todos os encaixes", "caminhao_completo": "caminhao completo", "colecao_100": "colecao 100%"}


def carregar():
    with open(os.path.join(AQUI, "parametros.json"), encoding="utf-8") as f:
        params = json.load(f)
    dados = ler_dados.load_all()
    med = medicao.resumo(dados["parts_all"])
    return params, dados, med


def rodar(params, dados, med, cen_nome, perfil_nome, sementes, cen=None, perfil=None, guardar=False):
    cen = cen or params["cenarios"][cen_nome]
    perfil = perfil or params["perfis"][perfil_nome]
    eco = Economia(dados, cen, med)
    out = []
    for s in range(sementes):
        j = Jogador(eco, perfil, params, 1000 + s)
        for day in range(params["horizonte_dias"]):
            j.play_day(day)
            if "colecao_100" in j.marcos and "campanha_completa" in j.marcos:
                break
        out.append(j)
    res = {"cenario": cen_nome, "perfil": perfil_nome}
    for m in MARCOS:
        dias = [j.marcos[m]["dia"] for j in out if m in j.marcos]
        horas = [j.marcos[m]["horas"] for j in out if m in j.marcos]
        corr = [j.marcos[m]["corridas"] for j in out if m in j.marcos]
        res[m] = {"dias": round(statistics.median(dias), 1) if len(dias) * 2 > len(out) else None,
                  "horas": round(statistics.median(horas), 1) if len(horas) * 2 > len(out) else None,
                  "corridas": int(statistics.median(corr)) if len(corr) * 2 > len(out) else None,
                  "alcancou": f"{len(dias)}/{len(out)}"}
    wins = [l for j in out for l in j.linhas if l["tipo"] != "treino"]
    res["ganho_medio_corrida"] = round(statistics.mean(l["ganho"] for l in wins)) if wins else 0
    res["ganho_medio_vitoria"] = round(statistics.mean(l["ganho"] for l in wins if l["venceu"])) if wins else 0
    res["reparo_por_corrida"] = round(statistics.mean(j.gasto_reparo / max(j.races, 1) for j in out))
    res["treinos_pct"] = round(100.0 * sum(1 for j in out for l in j.linhas if l["tipo"] == "treino") / max(1, sum(len(j.linhas) for j in out)), 1)
    if guardar:
        res["_jogadores"] = out
    return res


def serie_diaria(jogadores, dias):
    """Mediana por dia (fim do dia) de saldo, pecas, Fama, destaque entre as sementes."""
    out = []
    for d in range(1, dias + 1):
        row = {"dia": d}
        for k in ("saldo", "pecas", "fama", "destaque", "etapas", "horas", "reparo_total"):
            vals = []
            for j in jogadores:
                last = None
                for l in j.linhas:
                    if l["dia"] > d:
                        break
                    last = l
                if last is not None:
                    vals.append(last[k])
            row[k] = round(statistics.median(vals), 1) if vals else 0
        out.append(row)
    return out


def tabela_precos(dados, params):
    a = params["cenarios"]["atual"]["preco_mult_raridade"]
    p = params["cenarios"]["proposta"]["preco_mult_raridade"]
    rows = []
    for q in sorted(dados["shop"], key=lambda q: (q.get("slot", ""), q["price"])):
        r = rarity_of(q)
        rows.append({"id": q["id"], "encaixe": q.get("slot", ""), "raridade": r, "destaque": q.get("fame", 0),
                     "fama_min": q.get("fame_required", 0),
                     "preco_atual": int(round(q["price"] * a[r] / 500.0)) * 500,
                     "preco_proposto": int(round(q["price"] * p[r] / 500.0)) * 500})
    return rows


def gravar_csv(path, rows, campos=None):
    if not rows:
        return
    campos = campos or list(rows[0].keys())
    with open(path, "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=campos, delimiter=";", extrasaction="ignore")
        w.writeheader()
        for r in rows:
            w.writerow(r)


SENSIB = [("multiplicador_frete", "frete"), ("preco_mult_raridade", "precos das pecas"), ("reparo_fator", "custo de reparo"),
          ("combustivel.tanque", "tanque"), ("rendimento_decrescente.passo", "rendimento decrescente"),
          ("perfil.prob_vitoria", "chance de vitoria do jogador")]


def _mexe(cen, perfil, chave, f):
    cen = copy.deepcopy(cen)
    perfil = copy.deepcopy(perfil)
    if chave == "preco_mult_raridade":
        cen[chave] = {k: v * f for k, v in cen[chave].items()}
    elif chave.startswith("perfil."):
        k = chave.split(".", 1)[1]
        perfil[k] = perfil[k] * f
    elif "." in chave:
        a, b = chave.split(".")
        cen[a][b] = round(cen[a][b] * f) if isinstance(cen[a][b], int) else cen[a][b] * f
    else:
        cen[chave] = cen[chave] * f
    return cen, perfil


def sensibilidade(params, dados, med, sementes):
    rows = []
    base = params["cenarios"]["proposta"]
    for perfil_nome in ("casual", "intenso"):
        pf = params["perfis"][perfil_nome]
        ref = rodar(params, dados, med, "proposta", perfil_nome, sementes)["caminhao_completo"]["dias"]
        for chave, nome in SENSIB:
            row = {"perfil": perfil_nome, "parametro": nome, "base_dias": ref}
            for f, tag in ((0.8, "menos_20"), (1.2, "mais_20")):
                c2, p2 = _mexe(base, pf, chave, f)
                row[tag] = rodar(params, dados, med, "proposta", perfil_nome, sementes, cen=c2, perfil=p2)["caminhao_completo"]["dias"]
            rows.append(row)
    return rows


def main():
    rapido = "--rapido" in sys.argv
    params, dados, med = carregar()
    os.makedirs(SAIDA, exist_ok=True)
    sementes = 6 if rapido else params["sementes"]
    resumo = []
    series = {}
    for cen in ("atual", "proposta"):
        for perfil in ("casual", "regular", "intenso"):
            r = rodar(params, dados, med, cen, perfil, sementes, guardar=True)
            jogs = r.pop("_jogadores")
            resumo.append(r)
            dias = int(max(max(l["dia"] for l in j.linhas) for j in jogs))
            series[(cen, perfil)] = serie_diaria(jogs, min(dias, params["horizonte_dias"]))
            gravar_csv(os.path.join(SAIDA, f"corridas_{cen}_{perfil}.csv"), jogs[0].linhas)
            gravar_csv(os.path.join(SAIDA, f"diario_{cen}_{perfil}.csv"), series[(cen, perfil)])
            linha = " | ".join(f"{NOME_MARCO[m]}: {r[m]['dias']} d / {r[m]['horas']} h" for m in MARCOS)
            print(f"[{cen:8s} {perfil:7s}] {linha} | ganho/corrida {r['ganho_medio_corrida']} | reparo/corrida {r['reparo_por_corrida']} | treino {r['treinos_pct']}%")
    plano = []
    for r in resumo:
        for m in MARCOS:
            plano.append({"cenario": r["cenario"], "perfil": r["perfil"], "marco": NOME_MARCO[m], "dias": r[m]["dias"],
                          "horas_jogadas": r[m]["horas"], "corridas": r[m]["corridas"], "alcancou": r[m]["alcancou"]})
    gravar_csv(os.path.join(SAIDA, "resumo_marcos.csv"), plano)
    precos = tabela_precos(dados, params)
    gravar_csv(os.path.join(SAIDA, "precos_atual_x_proposta.csv"), precos)
    sens = [] if rapido else sensibilidade(params, dados, med, max(6, sementes // 2))
    if sens:
        gravar_csv(os.path.join(SAIDA, "sensibilidade_20pct.csv"), sens)
        for s in sens:
            print("sens", s)
    with open(os.path.join(SAIDA, "resumo.json"), "w", encoding="utf-8") as f:
        json.dump({"medicao": med, "resumo": resumo, "sensibilidade": sens}, f, ensure_ascii=False, indent=1)
    try:
        import graficos
        graficos.gerar(series, SAIDA, resumo)
        import planilha
        planilha.gerar(os.path.join(SAIDA, "economia.xlsx"), resumo, plano, precos, sens, series, params, med)
    except ImportError as e:
        print("graficos/planilha:", e)


if __name__ == "__main__":
    main()
