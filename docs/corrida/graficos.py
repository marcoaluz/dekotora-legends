# -*- coding: utf-8 -*-
"""T-601 (PROMPT 32, Parte 1): tabelas e graficos da INTENSIDADE ATUAL da corrida. NAO e codigo do jogo.

    python -I docs/corrida/graficos.py

Le (gerados por game/tools_dev/race_intensity_t601.gd):
    docs/corrida/intensidade_<who>_<modo>.csv   uma linha por corrida (fase x estilo x semente)
    docs/corrida/distancia_<who>_<modo>.csv     distancia jogador-rival a cada 1 s (1a semente)
    docs/corrida/vozes_<who>_<modo>.csv         falas por gatilho e fase
Grava: docs/corrida/tabelas_<who>_<modo>.md e os graficos .svg/.png (SVG -> PNG pelo Chrome sem janela, como em
docs/progressao/graficos.py).
"""
import csv
import os
import sys
from collections import defaultdict

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "progressao"))
from gerar_mockups import png      # noqa: E402

BG, GRID, TXT, MUTE = "#14121c", "#3a3648", "#e9eef5", "#9aa3c0"
CORES = ["#ff6b5a", "#ffb347", "#3fe07a", "#21e6ff", "#c58bff", "#f8f8f8", "#ff2e88"]
FONT = "Barlow Semi Condensed, Arial, sans-serif"
ESTILOS_TODOS = ["limpo", "agressivo", "defensivo", "esquerda", "freia_tarde", "buzina_farol", "foge", "forte"]
ESTILOS = list(ESTILOS_TODOS)
SEM_TXT = ""
NOME_ESTILO = {"limpo": "limpo/ideal", "agressivo": "agressivo", "defensivo": "defensivo", "esquerda": "sempre pela esquerda",
               "freia_tarde": "freia tarde", "buzina_farol": "buzina e farol", "foge": "foge na frente",
               "forte": "forte (referência humana)"}
CHEFE = {"boss_kanto_02": "Daigo Tanaka", "boss_punk": "Reika Nakamura", "boss_veteran": "Takeshi Mori",
         "boss_drift": "Ren Kurogane", "boss_geisha": "Miyuki Kanzaki", "boss_suit": "Renji Kuroda",
         "boss_oyabun": "Daichi Shirogane", "rival_coast": "Trovão Rosa", "rival_urban": "Dragão de Aço",
         "rival_mountain": "Lua Cromada"}
# Metas da Parte 2 (PROMPT 32 item 2)
META_EVENTO = (15.0, 25.0)
META_SEM_DISPUTA = 40.0


def ler(nome):
    p = os.path.join(AQUI, nome)
    if not os.path.exists(p):
        return []
    with open(p, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def num(r, k):
    try:
        return float(r[k])
    except (KeyError, ValueError):
        return 0.0


def media(xs):
    return sum(xs) / len(xs) if xs else 0.0


def resumo(rows):
    """Numeros de um grupo de corridas."""
    n = len(rows)
    if n == 0:
        return {}
    passou = [r for r in rows if num(r, "passadas_no_rival") > 0]
    largou = sum(num(r, "rival_largado") for r in rows)
    retomou = sum(min(num(r, "rival_retomou"), num(r, "rival_largado")) for r in rows)
    return {
        "n": n,
        "vit": 100.0 * sum(1 for r in rows if r["resultado"] == "vitoria") / n,
        "dadas": media([num(r, "ultrap_dadas") for r in rows]),
        "sofridas": media([num(r, "ultrap_sofridas") for r in rows]),
        "trocas": media([num(r, "trocas_lideranca") for r in rows]),
        "quase": media([num(r, "quase_batidas_rival") for r in rows]),
        "batidas": media([num(r, "batidas_rival") for r in rows]),
        "vacuo": media([num(r, "vacuo_jogador_s") + num(r, "vacuo_rival_s") for r in rows]),
        "dmed": media([num(r, "dist_media_m") for r in rows]),
        "dmax": media([num(r, "dist_max_m") for r in rows]),
        "dmax_max": max(num(r, "dist_max_m") for r in rows),
        "morta": media([num(r, "morta_s") for r in rows]),
        "morta_pct": 100.0 * media([num(r, "morta_s") / max(num(r, "dur_s"), 1.0) for r in rows]),
        "contato_pct": 100.0 * media([num(r, "contato_s") / max(num(r, "dur_s"), 1.0) for r in rows]),
        "sem_contato": media([num(r, "max_sem_contato_s") for r in rows]),
        "intervalo": media([num(r, "intervalo_medio_s") for r in rows]),
        "sem_evento": media([num(r, "max_sem_evento_s") for r in rows]),
        "sem_evento_max": max(num(r, "max_sem_evento_s") for r in rows),
        "passou_pct": 100.0 * len(passou) / n,
        "largou": largou,
        "retomou": retomou,
        # o jogador passou o rival: o rival "voltou ao contato" se nunca ficou a mais de 50 m (separou = 0) ou se, depois de
        # largado, voltou a menos de 20 m / passou de volta (retomou > 0)
        "retomou_corridas": sum(1 for r in passou if num(r, "rival_largado") == 0 or num(r, "rival_retomou") > 0),
        "largado_corridas": sum(1 for r in passou if num(r, "rival_largado") > 0 and num(r, "rival_retomou") == 0),
        "corridas_passou": len(passou),
        "fechadas": media([num(r, "rival_fechadas") for r in rows]),
        "cortes": media([num(r, "rival_cortes") for r in rows]),
        "espelhou": media([num(r, "rival_espelhou") for r in rows]),
        "lado": media([num(r, "lado_a_lado") for r in rows]),
        "falas": media([num(r, "falas") for r in rows]),
        "dur": media([num(r, "dur_s") for r in rows]),
        "assist": sum(num(r, "assist_s") for r in rows),
        # sem depender de ultrapassagem (colunas novas; a largada conta): quem ficou > 50 m para trás voltou a < 20 m?
        "tem_caiu": any("rival_caiu" in r for r in rows),
        "caiu": sum(num(r, "rival_caiu") + num(r, "jogador_caiu") for r in rows),
        "voltou": sum(num(r, "rival_voltou") + num(r, "jogador_voltou") for r in rows),
    }


COLS = [("n", "corridas", "%d"), ("vit", "vitória %", "%.0f"), ("dadas", "ultrap. dadas", "%.1f"),
        ("sofridas", "ultrap. sofridas", "%.1f"), ("quase", "quase-batidas", "%.1f"), ("batidas", "batidas c/ rival", "%.1f"),
        ("vacuo", "vácuo s", "%.0f"), ("dmed", "dist. média m", "%.0f"), ("dmax", "dist. máx m (média)", "%.0f"),
        ("dmax_max", "dist. máx m (pior)", "%.0f"), ("morta", "corrida morta s", "%.0f"), ("morta_pct", "morta %", "%.0f"),
        ("contato_pct", "em contato %", "%.0f"), ("intervalo", "s entre eventos", "%.0f"), ("sem_evento", "maior s sem evento", "%.0f"),
        ("sem_evento_max", "pior s sem evento", "%.0f"), ("retomou_txt", "rival retomou", "%s"), ("voltou_txt", "contato perdido → recuperado", "%s"),
        ("assist", "assistência s", "%.0f")]


def linha_md(nome, s):
    s = dict(s)
    s["retomou_txt"] = ("%d de %d (largado sem volta: %d)" % (s["retomou_corridas"], s["corridas_passou"], s["largado_corridas"])
                        if s["corridas_passou"] else "—")
    s["voltou_txt"] = ("%d de %d" % (s["voltou"], s["caiu"])) if s["tem_caiu"] else "(sem coluna)"
    return "| " + nome + " | " + " | ".join(fmt % s[k] for k, _, fmt in COLS) + " |"


def tabela(titulo, grupos):
    out = ["### " + titulo, "", "| grupo | " + " | ".join(c[1] for c in COLS) + " |",
           "|" + "---|" * (len(COLS) + 1)]
    for nome, rows in grupos:
        if rows:
            out.append(linha_md(nome, resumo(rows)))
    out.append("")
    return out


def passo_de(faixa, alvo=8):
    for p in (1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, 2000):
        if faixa / p <= alvo:
            return p
    return 5000


def svg(w, h, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<rect width="{w}" height="{h}" fill="{BG}"/>{body}</svg>')


def txt(x, y, s, size=14, cor=TXT, anchor="start", peso="normal"):
    s = str(s).replace("&", "&amp;").replace("<", "&lt;")
    return f'<text x="{x}" y="{y}" fill="{cor}" font-size="{size}" font-family="{FONT}" text-anchor="{anchor}" font-weight="{peso}">{s}</text>'


def salvar(nome, w, h, body):
    p = os.path.join(AQUI, nome + ".svg")
    with open(p, "w", encoding="utf-8") as f:
        f.write(svg(w, h, body))
    png(p, w, h)


def grafico_linhas(nome, titulo, series, y_lab, faixas=None, w=1400, h=620, ymin=None, ymax=None):
    """series = [(rotulo, cor, [(x, y), ...])]."""
    L, R, T, B = 80, 220, 60, 60
    xs = [x for _, _, pts in series for x, _ in pts]
    ys = [y for _, _, pts in series for _, y in pts]
    if not xs:
        return
    x0, x1 = 0.0, max(xs)
    y0 = ymin if ymin is not None else min(ys + [0.0])
    y1 = ymax if ymax is not None else max(ys + [0.0])
    if y1 - y0 < 1:
        y1 = y0 + 1
    sx = lambda x: L + (x - x0) / (x1 - x0) * (w - L - R)
    sy = lambda y: h - B - (y - y0) / (y1 - y0) * (h - T - B)
    b = [txt(L, 32, titulo, 22, TXT, peso="bold")]
    for (ya, yb, cor, rot) in (faixas or []):
        ya, yb = max(ya, y0), min(yb, y1)
        if yb <= ya:
            continue
        b.append(f'<rect x="{L}" y="{sy(yb)}" width="{w - L - R}" height="{sy(ya) - sy(yb)}" fill="{cor}" opacity="0.13"/>')
        b.append(txt(w - R - 6, sy(yb) + 16, rot, 12, MUTE, "end"))
    passo = passo_de(y1 - y0)
    v = (int(y0 / passo) - 1) * passo
    while v <= y1:
        if v >= y0:
            b.append(f'<line x1="{L}" x2="{w - R}" y1="{sy(v)}" y2="{sy(v)}" stroke="{GRID}" stroke-width="1"/>')
            b.append(txt(L - 8, sy(v) + 4, int(v), 12, MUTE, "end"))
        v += passo
    b.append(f'<line x1="{L}" x2="{w - R}" y1="{sy(0)}" y2="{sy(0)}" stroke="{MUTE}" stroke-width="1.5"/>' if y0 < 0 < y1 else "")
    t = 0
    while t <= x1:
        b.append(txt(sx(t), h - B + 20, "%d s" % t, 12, MUTE, "middle"))
        t += 30
    b.append(txt(18, T + (h - T - B) / 2, y_lab, 13, MUTE, "middle").replace("<text ", f'<text transform="rotate(-90 18 {T + (h - T - B) / 2})" '))
    for i, (rot, cor, pts) in enumerate(series):
        d = " ".join(("M" if k == 0 else "L") + "%.1f %.1f" % (sx(x), sy(y)) for k, (x, y) in enumerate(pts))
        b.append(f'<path d="{d}" fill="none" stroke="{cor}" stroke-width="2.2"/>')
        b.append(f'<rect x="{w - R + 16}" y="{T + 8 + i * 24}" width="18" height="4" fill="{cor}"/>')
        b.append(txt(w - R + 40, T + 14 + i * 24, rot, 13))
    salvar(nome, w, h, "".join(b))


def grafico_barras(nome, titulo, grupos, metricas, w=1400, h=560, linha_meta=None):
    """grupos = [(rotulo, resumo)], metricas = [(chave, rotulo, cor)]."""
    L, R, T, B = 70, 30, 70, 90
    grupos = [(r, s) for r, s in grupos if s]
    vals = [s[k] for _, s in grupos for k, _, _ in metricas]
    vmax = max(vals + [linha_meta or 0, 1.0]) * 1.1
    gw = (w - L - R) / max(len(grupos), 1)
    bw = gw * 0.8 / len(metricas)
    sy = lambda v: h - B - v / vmax * (h - T - B)
    b = [txt(L, 32, titulo, 22, TXT, peso="bold")]
    for i, (_, rot, cor) in enumerate(metricas):
        b.append(f'<rect x="{L + i * 260}" y="44" width="14" height="14" fill="{cor}"/>')
        b.append(txt(L + 20 + i * 260, 56, rot, 13))
    passo = passo_de(vmax)
    v = 0
    while v <= vmax:
        b.append(f'<line x1="{L}" x2="{w - R}" y1="{sy(v)}" y2="{sy(v)}" stroke="{GRID}"/>')
        b.append(txt(L - 6, sy(v) + 4, int(v), 12, MUTE, "end"))
        v += passo
    if linha_meta:
        b.append(f'<line x1="{L}" x2="{w - R}" y1="{sy(linha_meta)}" y2="{sy(linha_meta)}" stroke="#3fe07a" stroke-dasharray="8 6" stroke-width="2"/>')
        b.append(txt(w - R - 4, 56, "- - - meta da Parte 2: no máximo %d s sem disputa" % linha_meta, 13, "#3fe07a", "end"))
    for g, (rot, s) in enumerate(grupos):
        for i, (k, _, cor) in enumerate(metricas):
            x = L + g * gw + gw * 0.1 + i * bw
            b.append(f'<rect x="{x:.1f}" y="{sy(s[k]):.1f}" width="{bw - 2:.1f}" height="{h - B - sy(s[k]):.1f}" fill="{cor}"/>')
            b.append(txt(x + bw / 2, sy(s[k]) - 4, "%.0f" % s[k], 11, TXT, "middle"))
        b.append(txt(L + g * gw + gw / 2, h - B + 22, rot, 13, TXT, "middle"))
    salvar(nome, w, h, "".join(b))


def main(tag):
    global ESTILOS
    rows = ler("intensidade_%s.csv" % tag)
    if not rows:
        print("sem dados para", tag)
        return
    ESTILOS = [e for e in ESTILOS_TODOS if any(r["estilo"] == e for r in rows)]
    global SEM_TXT
    sem = sorted({r["seed"] for r in rows})
    SEM_TXT = ("%d sementes fixas %s-%s" % (len(sem), sem[0], sem[-1])) if len(sem) > 1 else ("1 semente fixa %s" % sem[0])
    md = ["# Intensidade da corrida, medição %s (gerado por docs/corrida/graficos.py)" % tag, "",
          "Uma linha = média das corridas do grupo (%s)." % SEM_TXT + " Seed, versão, commit, caminhão do jogador,",
          "rival, fase/trecho, dificuldade, hora/clima/trânsito e eventos de cada corrida: `intensidade_%s.csv`." % tag,
          "Corrida morta = rival a mais de 100 m por 10 s ou mais. Em contato = até 30 m. Evento marcante: ver CORRIDA_ATUAL.md.", ""]
    fases = sorted(set(r["fase"] for r in rows))
    md += tabela("Por fase (todos os estilos)", [(f + " " + CHEFE.get(next(r["rival"] for r in rows if r["fase"] == f), ""),
                                                  [r for r in rows if r["fase"] == f]) for f in fases])
    md += tabela("Por estilo de pilotagem (todas as fases)", [(NOME_ESTILO.get(e, e), [r for r in rows if r["estilo"] == e]) for e in ESTILOS])
    rivais = []
    for r in rows:
        if r["rival"] not in rivais:
            rivais.append(r["rival"])
    md += tabela("Por chefe / rival", [(CHEFE.get(v, v), [r for r in rows if r["rival"] == v]) for v in rivais])
    md += tabela("Geral", [("todas", rows)])
    # fase x estilo: maior tempo sem evento (média) e corrida morta
    md += ["### Fase × estilo: corrida morta (s) / maior trecho sem evento (s), média (%s)" % SEM_TXT, "",
           "| fase | " + " | ".join(NOME_ESTILO[e] for e in ESTILOS) + " |", "|" + "---|" * (len(ESTILOS) + 1)]
    for f in fases:
        cel = []
        for e in ESTILOS:
            g = [r for r in rows if r["fase"] == f and r["estilo"] == e]
            cel.append("%.0f / %.0f" % (media([num(r, "morta_s") for r in g]), media([num(r, "max_sem_evento_s") for r in g])) if g else "—")
        md.append("| %s | %s |" % (f, " | ".join(cel)))
    md.append("")
    vz = ler("vozes_%s.csv" % tag)
    if vz:
        por = defaultdict(lambda: defaultdict(int))
        trig = []
        for r in vz:
            por[r["fase"]][r["gatilho"]] += int(r["falas"])
            if r["gatilho"] not in trig:
                trig.append(r["gatilho"])
        trig.sort()
        n_por_fase = defaultdict(int)
        for r in rows:
            n_por_fase[r["fase"]] += 1
        md += ["### Falas do rival por gatilho (total nas %s corridas de cada fase)" % (max(n_por_fase.values()) if n_por_fase else 0), "",
               "| fase | " + " | ".join(trig) + " |", "|" + "---|" * (len(trig) + 1)]
        for f in sorted(por):
            md.append("| %s | %s |" % (f, " | ".join(str(por[f].get(t, 0)) for t in trig)))
        md.append("")
    with open(os.path.join(AQUI, "tabelas_%s.md" % tag), "w", encoding="utf-8") as fo:
        fo.write("\n".join(md) + "\n")
    print("gravado tabelas_%s.md" % tag)
    # graficos
    met = [("dmax", "distância máxima média (m)", CORES[0]), ("morta", "corrida morta (s)", CORES[1]),
           ("sem_evento", "maior trecho sem evento (s)", CORES[3])]
    grafico_barras("grafico_por_fase_%s" % tag, "Intensidade por fase (%s): média dos %d estilos, %s" % (tag, len(ESTILOS), SEM_TXT),
                   [(f, resumo([r for r in rows if r["fase"] == f])) for f in fases], met, linha_meta=META_SEM_DISPUTA)
    grafico_barras("grafico_por_estilo_%s" % tag, "Intensidade por estilo de pilotagem (%s): média das fases, %s" % (tag, SEM_TXT),
                   [(NOME_ESTILO[e], resumo([r for r in rows if r["estilo"] == e])) for e in ESTILOS], met, linha_meta=META_SEM_DISPUTA)
    grafico_barras("grafico_por_chefe_%s" % tag, "Intensidade por chefe/rival (%s)" % tag,
                   [(CHEFE.get(v, v), resumo([r for r in rows if r["rival"] == v])) for v in rivais], met, linha_meta=META_SEM_DISPUTA)
    tr = ler("distancia_%s.csv" % tag)
    if tr:
        por = defaultdict(list)
        for r in tr:
            por[(r["fase"], r["estilo"])].append((float(r["t"]), float(r["gap_m"])))
        for f in fases:
            series = [(NOME_ESTILO[e], CORES[i % len(CORES)], por[(f, e)]) for i, e in enumerate(ESTILOS) if por[(f, e)]]
            grafico_linhas("distancia_%s_%s" % (tag, f), "Distância jogador − rival ao longo da corrida, %s (%s), semente 7001 "
                           "(acima de 0 = jogador na frente)" % (f, CHEFE.get(next(r["rival"] for r in rows if r["fase"] == f), "")),
                           series, "metros", faixas=[(-30, 30, "#3fe07a", "em contato (±30 m)")])


if __name__ == "__main__":
    BASE = AQUI
    for t in (sys.argv[1:] or ["chefes_atual", "rivais_atual", "chefes_flag"]):
        d, t = os.path.split(t)          # "prototipo/chefes_proto/chefes_atual_proto": tabelas e graficos naquela pasta
        AQUI = os.path.join(BASE, d)
        main(t)
        AQUI = BASE
