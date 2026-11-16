# -*- coding: utf-8 -*-
"""T-432: escreve a tabela de TODAS as pecas da loja (preco atual x proposto, em ienes e em corridas) em Markdown,
entre os marcadores <!-- PECAS --> e <!-- /PECAS --> de docs/ECONOMIA.md.  Uso: python -I docs/economia/tabela_md.py"""
import csv
import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
DOC = os.path.normpath(os.path.join(AQUI, "..", "ECONOMIA.md"))


def fmt(v):
    return f"{int(v):,}".replace(",", ".")


def dec(v):
    return f"{v:.1f}".replace(".", ",")


def main():
    with open(os.path.join(AQUI, "saida", "resumo.json"), encoding="utf-8") as f:
        res = json.load(f)["resumo"]
    ref = {r["cenario"]: r["ganho_medio_vitoria"] for r in res if r["perfil"] == "casual"}
    with open(os.path.join(AQUI, "saida", "precos_atual_x_proposta.csv"), encoding="utf-8-sig") as f:
        rows = list(csv.DictReader(f, delimiter=";"))
    out = [f"Referência de \"corridas\": uma vitória média do jogador casual = {fmt(ref['atual'])} ¥ hoje e "
           f"{fmt(ref['proposta'])} ¥ na proposta (simulador).", "",
           "| Peça | Encaixe | Raridade | Destaque | Fama mín. | Hoje ¥ | Hoje (corridas) | Proposta ¥ | Proposta (corridas) |",
           "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for r in rows:
        a, p = int(r["preco_atual"]), int(r["preco_proposto"])
        out.append(f"| `{r['id']}` | {r['encaixe']} | {r['raridade']} | {r['destaque']} | {r['fama_min']} | {fmt(a)} | "
                   f"{dec(a / ref['atual'])} | {fmt(p)} | {dec(p / ref['proposta'])} |")
    with open(DOC, encoding="utf-8") as f:
        doc = f.read()
    a, b = doc.index("<!-- PECAS -->") + len("<!-- PECAS -->"), doc.index("<!-- /PECAS -->")
    doc = doc[:a] + "\n" + "\n".join(out) + "\n" + doc[b:]
    with open(DOC, "w", encoding="utf-8", newline="\n") as f:
        f.write(doc)
    print("tabela com", len(rows), "pecas em", DOC)


if __name__ == "__main__":
    main()
