# -*- coding: utf-8 -*-
"""T-601 (PROMPT 32, Parte 1): hoje x PROTOTIPO da IA de disputa (tools_dev/rival_proto_t601.gd), com o "jogador forte".
NAO e codigo do jogo.

    python -I docs/corrida/comparar.py

Le docs/corrida/prototipo/<conf>/intensidade_chefes_*.csv e distancia_*.csv (race_intensity_t601.gd --styles=forte),
grava docs/corrida/prototipo/comparacao.md e comparacao_*.png.
"""
import glob
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import graficos as G      # noqa: E402

PROTO = os.path.join(AQUI, "prototipo")
CONFS = [("forte_atual", "A. IA de hoje, Oficina desligada (chefe = seu motor +10%)"),
         ("forte_proto", "B. protótipo (risco +3%), Oficina desligada"),
         ("forte_flag", "C. IA de hoje, Oficina ligada (chefe no seu nível)"),
         ("forte_flag_proto", "D. protótipo (risco +3%), Oficina ligada"),
         ("forte_flag_leve", "E. IA de hoje, Oficina ligada, peças do chefe pesando como as suas"),
         ("forte_flag_leve_proto", "F. protótipo (risco +8%), Oficina ligada, peças pesando como as suas")]


def ler_conf(conf, prefixo):
    fs = glob.glob(os.path.join(PROTO, conf, prefixo + "_*.csv"))
    if not fs:
        return []
    G.AQUI = os.path.dirname(fs[0])
    rows = G.ler(os.path.basename(fs[0]))
    G.AQUI = AQUI
    return rows


def main():
    dados = {c: ler_conf(c, "intensidade") for c, _ in CONFS}
    dist = {c: ler_conf(c, "distancia") for c, _ in CONFS}
    out = ["# Hoje × protótipo da IA de disputa (gerado por docs/corrida/comparar.py)", "",
           "Jogador = estilo **forte** (referência de humano bom: curva +10%, desvia do trânsito na hora). Rival = chefe da fase.",
           "Mesmo caminhão, mesma física, mesmas sementes (7001-7003). O protótipo só muda DECISÕES (perseguir/vácuo/atacar/"
           "defender); `assistência s` = 0 em tudo.", ""]
    cols = [("n", "corridas", "%d"), ("vit", "vitória jogador %", "%.0f"), ("dadas", "ultrap. dadas", "%.1f"),
            ("sofridas", "ultrap. sofridas", "%.1f"), ("dmed", "dist. média m", "%.0f"), ("dmax", "dist. máx m", "%.0f"),
            ("morta", "corrida morta s", "%.0f"), ("morta_pct", "morta %", "%.0f"), ("contato_pct", "em contato %", "%.0f"),
            ("intervalo", "s entre eventos", "%.0f"), ("sem_evento", "maior s sem evento", "%.0f"), ("voltou_txt", "contato perdido → recuperado", "%s"),
            ("assist", "assistência s", "%.0f")]

    def linha(nome, rows):
        s = G.resumo(rows)
        s["voltou_txt"] = ("%d de %d" % (s["voltou"], s["caiu"])) if s["tem_caiu"] else "—"
        return "| " + nome + " | " + " | ".join(f % s[k] for k, _, f in cols) + " |"

    cab = ["| configuração | " + " | ".join(c[1] for c in cols) + " |", "|" + "---|" * (len(cols) + 1)]
    out += ["## Geral", ""] + cab
    for c, nome in CONFS:
        if dados[c]:
            out.append(linha(nome, dados[c]))
    out.append("")
    fases = sorted({r["fase"] for c, _ in CONFS for r in dados[c]})
    for c, nome in CONFS:
        if not dados[c]:
            continue
        out += ["## Por fase: " + nome, ""] + cab
        for f in fases:
            rows = [r for r in dados[c] if r["fase"] == f]
            if rows:
                out.append(linha("%s %s" % (f, G.CHEFE.get(rows[0]["rival"], "")), rows))
        out.append("")
    with open(os.path.join(PROTO, "comparacao.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(out))
    print("gravado", os.path.join(PROTO, "comparacao.md"))

    # barras por fase: corrida morta (s), hoje x prototipo
    G.AQUI = PROTO
    for par, titulo in ((("forte_atual", "forte_proto"), "Oficina desligada"), (("forte_flag", "forte_flag_proto"), "Oficina ligada"),
                        (("forte_flag_leve", "forte_flag_leve_proto"), "Oficina ligada e peso igual")):
        if not (dados[par[0]] and dados[par[1]]):
            continue
        grupos = []
        for f in fases:
            a = G.resumo([r for r in dados[par[0]] if r["fase"] == f])
            b = G.resumo([r for r in dados[par[1]] if r["fase"] == f])
            if a and b:
                grupos.append((f, {"hoje_morta": a["morta"], "proto_morta": b["morta"], "hoje_sem": a["sem_evento"],
                                   "proto_sem": b["sem_evento"]}))
        G.grafico_barras("comparacao_fases_%s" % par[0], "Jogador forte, %s: hoje × protótipo, média de 3 sementes" % titulo, grupos,
                         [("hoje_morta", "corrida morta s (hoje)", "#ff6b5a"), ("proto_morta", "corrida morta s (protótipo)", "#3fe07a"),
                          ("hoje_sem", "maior s sem evento (hoje)", "#ffb347"), ("proto_sem", "maior s sem evento (protótipo)", "#21e6ff")],
                         linha_meta=G.META_SEM_DISPUTA)
        # distancia ao longo da corrida, semente 7001, fases escolhidas
        for f in fases:
            series = []
            for i, (c, rot) in enumerate(((par[0], "IA de hoje"), (par[1], "protótipo"))):
                pts = [(float(r["t"]), float(r["gap_m"])) for r in dist[c] if r["fase"] == f]
                if pts:
                    series.append((rot, ("#ff6b5a", "#3fe07a")[i], pts))
            if len(series) == 2:
                G.grafico_linhas("comparacao_%s_%s" % (par[0], f), "Distância jogador forte − chefe, %s, %s, semente 7001 (acima de 0 = "
                                 "jogador na frente)" % (f, titulo), series, "metros", faixas=[(-30, 30, "#3fe07a", "em contato (±30 m)")])
    G.AQUI = AQUI


if __name__ == "__main__":
    main()
