# -*- coding: utf-8 -*-
"""T-593: graficos da proposta de progressao (docs/PROGRESSAO.md). SVG -> PNG pelo Chrome sem janela (como os mockups).

    python -I docs/progressao/graficos.py

Le: docs/progressao/fisica_niveis.csv, camp_proposta_*.csv, camp_atual_*.csv, docs/economia/saida/oficina_resumo.json.
"""
import csv
import glob
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from gerar_mockups import png      # noqa: E402

BG, GRID, TXT, MUTE = "#14121c", "#3a3648", "#e9eef5", "#9aa3c0"
CORES = ["#ff6b5a", "#ffb347", "#3fe07a", "#21e6ff", "#c58bff", "#f5cc5a"]
FONT = "Barlow Semi Condensed, Arial, sans-serif"


def svg(w, h, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<rect width="{w}" height="{h}" fill="{BG}"/>{body}</svg>')


def t(x, y, s, size=14, fill=TXT, anchor="start", weight="normal"):
    s = str(s).replace("&", "&amp;").replace("<", "&lt;")
    return f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{s}</text>'


def ln(x1, y1, x2, y2, c, w=1, dash=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{c}" stroke-width="{w}"{d}/>'


def save(name, w, h, body):
    p = os.path.join(AQUI, name)
    with open(p, "w", encoding="utf-8") as f:
        f.write(svg(w, h, body))
    png(p, w, h)


def fisica():
    rows = list(csv.DictReader(open(os.path.join(AQUI, "fisica_niveis.csv"), encoding="utf-8")))
    base = next(r for r in rows if r["cat"] == "base")

    def val(cat, n, k):
        if n == 1:
            return float(base[k])
        return float(next(r for r in rows if r["cat"] == cat and int(r["level"]) == n)[k])

    # categoria: (nome, metrica, menor e melhor?)
    series = [("Pneus: troca de faixa", "tires", "lane_empty_s", True),
              ("Motor: 0-100 km/h", "engine", "zero100", True),
              ("Turbo e escape: 60-120 km/h", "turbo", "r60_120", True),
              ("Freios: 100-0 km/h", "brakes", "brake100_m", True),
              ("Suspensão: deslize na curva", "suspension", "curve105_slide_m", True),
              ("Chassi: batidas até quebrar a saia", "chassis", "skirt_hits", False)]
    W, H, L, R, T, B = 1000, 560, 70, 300, 60, 60
    ymax = 60
    X = lambda n: L + (W - L - R) * (n - 1) / 4          # noqa: E731
    Y = lambda v: H - B - (H - T - B) * v / ymax         # noqa: E731
    body = t(L, 34, "Ganho no atributo principal de cada categoria (N1 = 0%), medido na simulação", 20, weight="bold")
    for k in range(0, ymax + 1, 10):
        body += ln(L, Y(k), W - R, Y(k), GRID) + t(L - 8, Y(k) + 5, f"{k}%", 13, MUTE, "end")
    body += ln(L, Y(20), W - R, Y(20), "#5a8a5a", 1, "6,4") + ln(L, Y(30), W - R, Y(30), "#5a8a5a", 1, "6,4")
    body += t(W - R - 4, Y(30) - 6, "alvo 20-30%", 12, "#7fbf7f", "end")
    for n in range(1, 6):
        body += t(X(n), H - B + 22, f"N{n}", 14, MUTE, "middle")
    for i, (nome, cat, k, menor) in enumerate(series):
        v1 = val(cat, 1, k)
        pts = []
        for n in range(1, 6):
            v = val(cat, n, k)
            g = (v1 - v) / v1 * 100 if menor else (v - v1) / v1 * 100
            pts.append((X(n), Y(max(0, min(ymax, g))), g))
        body += "".join(ln(a[0], a[1], b[0], b[1], CORES[i], 3) for a, b in zip(pts, pts[1:]))
        body += "".join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="4" fill="{CORES[i]}"/>' for x, y, _ in pts)
        body += t(W - R + 16, T + 30 + i * 34, f"{nome}", 14, CORES[i])
        body += t(W - R + 16, T + 47 + i * 34, f"N5: {pts[-1][2]:+.0f}%  (N1 {v1:.2f} → N5 {val(cat, 5, k):.2f})", 12, MUTE)
    save("grafico_ganhos_niveis.svg", W, H, body)


def campanha():
    def load(pat):
        out = {}
        for f in sorted(glob.glob(os.path.join(AQUI, pat))):
            for r in csv.DictReader(open(f, encoding="utf-8")):
                out[(r["stage"], r["player"].split("=")[0])] = r
        return out
    prop, atual = load("camp_proposta_*.csv"), load("camp_atual_*.csv")
    if not prop:
        return
    stages = sorted({k[0] for k in prop})
    W, H, L, T, B = 1100, 520, 60, 70, 90
    cw = (W - L - 20) / len(stages)
    Y = lambda v: H - B - (H - T - B) * v / 3            # noqa: E731
    body = t(L, 30, "Vitórias do bot-jogador contra o chefe (de 3 corridas) por fase", 20, weight="bold")
    body += t(L, 52, "cheio = regra proposta (chefe acompanha: nível do jogador − 1, dentro da faixa da fase) · contorno = regra de hoje (chefe copia o motor +10%)", 12, MUTE)
    for k in range(0, 4):
        body += ln(L, Y(k), W - 20, Y(k), GRID) + t(L - 8, Y(k) + 5, str(k), 13, MUTE, "end")
    cfg = [("1", "N1", CORES[0]), ("T", "típico", CORES[1]), ("5", "N5", CORES[2])]
    for i, s in enumerate(stages):
        x0 = L + i * cw + 8
        bw = (cw - 16) / 3
        for j, (key, _, c) in enumerate(cfg):
            x = x0 + j * bw
            r = prop.get((s, key))
            if r:
                v = int(r["wins"])
                body += f'<rect x="{x+2:.1f}" y="{Y(v):.1f}" width="{bw-4:.1f}" height="{Y(0)-Y(v)+0.01:.1f}" fill="{c}" opacity="0.85"/>'
            a = atual.get((s, key))
            if a:
                v = int(a["wins"])
                body += f'<rect x="{x+2:.1f}" y="{Y(v):.1f}" width="{bw-4:.1f}" height="{Y(0)-Y(v)+0.01:.1f}" fill="none" stroke="{TXT}" stroke-width="1.5" stroke-dasharray="3,2"/>'
        body += t(x0 + (cw - 16) / 2, H - B + 20, s, 14, TXT, "middle")
        r = prop.get((s, "T"))
        if r:
            body += t(x0 + (cw - 16) / 2, H - B + 38, f"T=N{r['player'].split('=')[1]}" if "=" in r["player"] else "", 11, MUTE, "middle")
    x = L
    for _, nome, c in cfg:
        body += f'<rect x="{x}" y="{H-30}" width="18" height="12" fill="{c}"/>' + t(x + 24, H - 19, nome, 13)
        x += 110
    save("grafico_campanha_bot.svg", W, H, body)


def economia():
    p = os.path.join(AQUI, "..", "economia", "saida", "oficina_resumo.json")
    if not os.path.exists(p):
        return
    rows = [r for r in json.load(open(p, encoding="utf-8"))["linhas"] if not r["demo"]]
    escalas = sorted({r["escala"] for r in rows}, reverse=True)
    W, H, L, T, B = 1000, 520, 70, 70, 80
    ymax = 140
    gw = (W - L - 20) / len(escalas)
    Y = lambda v: H - B - (H - T - B) * v / ymax         # noqa: E731
    body = t(L, 30, "Jogador casual (30 min/dia): dia em que chega a cada marco, por preço dos níveis", 20, weight="bold")
    body += t(L, 52, "escala 1,0 = preços do PROMPT 31 (N2 2, N3 5, N4 12, N5 25 vitórias); linha = alvo ~60 dias (caminhão completo)", 12, MUTE)
    for k in range(0, ymax + 1, 20):
        body += ln(L, Y(k), W - 20, Y(k), GRID) + t(L - 8, Y(k) + 5, str(k), 13, MUTE, "end")
    body += ln(L, Y(60), W - 20, Y(60), "#7fbf7f", 1.5, "6,4")
    marcos = [("of_todas_n3", "todas N3", CORES[1]), ("of_todas_n5", "todas N5", CORES[2]), ("caminhao_completo", "caminhão completo", CORES[3])]
    for i, e in enumerate(escalas):
        r = next(r for r in rows if r["escala"] == e and r["perfil"] == "casual")
        x0 = L + i * gw + 14
        bw = (gw - 28) / 3
        for j, (k, _, c) in enumerate(marcos):
            v = r.get(k) or 0
            body += f'<rect x="{x0 + j*bw + 2:.1f}" y="{Y(v):.1f}" width="{bw-4:.1f}" height="{Y(0)-Y(v):.1f}" fill="{c}"/>'
            body += t(x0 + j * bw + bw / 2, Y(v) - 4, f"{v:g}", 11, TXT, "middle")
        body += t(x0 + (gw - 28) / 2, H - B + 20, f"escala {e:g}".replace(".", ","), 14, TXT, "middle")
        body += t(x0 + (gw - 28) / 2, H - B + 37, "N5 = %s ¥" % f"{r['precos']['5']:,}".replace(",", "."), 11, MUTE, "middle")
    x = L
    for _, nome, c in marcos:
        body += f'<rect x="{x}" y="{H-24}" width="18" height="12" fill="{c}"/>' + t(x + 24, H - 13, nome, 13)
        x += 190
    save("grafico_economia_oficina.svg", W, H, body)


if __name__ == "__main__":
    fisica()
    campanha()
    economia()
