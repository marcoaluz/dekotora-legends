# -*- coding: utf-8 -*-
"""T-593 (PROMPT 31, Parte 1): RASCUNHO da aba OFICINA da garagem (PC e celular). NAO e codigo do jogo.

    python -I docs/progressao/gerar_mockups.py          # grava os .svg e, se achar o Chrome, os .png

Cores e materiais = docs/DIRECAO_UI.md e a garagem de hoje (docs/capturas_t592): aco escovado com rebites, papel de
etiqueta, madeira laqueada no topo, um neon por tela (o botao principal). Numeros dos rascunhos = medidos no Godot
(docs/progressao/fisica_niveis.csv) e precos da proposta (docs/PROGRESSAO.md, escala recomendada).
PC: base 960x540 (16:9). Celular: tela 1200x540 com UiScale 1,3 (T-586) = 923x415 unidades de interface; o rascunho e
desenhado nessas unidades e ampliado 1,3x. Alvo de toque >= 44 dp (~42 unidades no Xiaomi 2712x1220 com 1,3).
"""
import os
import shutil
import subprocess

AQUI = os.path.dirname(os.path.abspath(__file__))
C = {"noite": "#07080c", "marinho": "#0b1222", "marinho2": "#14234a", "vinho": "#5a0f22", "laca": "#2a120c",
     "aco_esc": "#1b2233", "aco": "#8a93a8", "cromo": "#e3e8f2", "ouro": "#f5cc5a", "ouro_esc": "#8a5a12",
     "neon": "#ff2e88", "neon_miolo": "#ffe1ef", "ciano": "#21e6ff", "ambar": "#ffb347", "verde": "#3fe07a",
     "verm": "#ff3b30", "papel": "#f1e8d2", "tinta": "#2b2a33", "texto": "#e9eef5", "apagado": "#9aa3c0"}
DISP = "Saira ExtraCondensed, Arial Narrow, sans-serif"
TXT = "Barlow Semi Condensed, Arial, sans-serif"
MONO = "Share Tech Mono, Consolas, monospace"

# 6 categorias: (id, nome, icone, nivel atual, preco do proximo, trava do proximo)
CATS = [("pneus", "PNEUS", "◎", 2, "66.000 ¥", ""),
        ("motor", "MOTOR", "⚙", 3, "", "máx. da demo"),
        ("turbo", "TURBO E ESCAPE", "≋", 1, "26.000 ¥", ""),
        ("freios", "FREIOS", "◉", 2, "66.000 ¥", ""),
        ("susp", "SUSPENSÃO", "⌇", 1, "26.000 ¥", ""),
        ("chassi", "CHASSI E PROTEÇÃO", "⛨", 1, "26.000 ¥", "")]
# barras da ficha (Pneus N2 -> N3): nome, antes 0..1, depois 0..1, texto antes, texto depois
BARS = [("ACELERAÇÃO", 0.42, 0.42, "0–100: 19,3 s", ""),
        ("RETOMADA", 0.40, 0.40, "60–120: 18,0 s", ""),
        ("ADERÊNCIA", 0.24, 0.48, "+6%", "+12%"),
        ("FRENAGEM", 0.25, 0.25, "100–0: 71 m", ""),
        ("ESTABILIDADE", 0.00, 0.00, "perde a faixa a 1,30×", ""),
        ("RESISTÊNCIA", 0.00, 0.00, "dano 100%", "")]


class Svg:
    def __init__(self, w, h, scale=1.0):
        self.w, self.h, self.scale, self.o = w, h, scale, []
        self.rect(0, 0, w, h, C["noite"])

    def rect(self, x, y, w, h, fill, stroke=None, sw=1, rx=0, op=1.0, dash=None):
        s = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ""
        if dash:
            s += f' stroke-dasharray="{dash}"'
        self.o.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" opacity="{op}"{s}/>')

    def text(self, x, y, t, size=14, fill=None, font=TXT, weight="normal", anchor="start", op=1.0):
        t = str(t).replace("&", "&amp;").replace("<", "&lt;")
        self.o.append(f'<text x="{x:.1f}" y="{y:.1f}" font-family="{font}" font-size="{size}" font-weight="{weight}" '
                      f'fill="{fill or C["texto"]}" text-anchor="{anchor}" opacity="{op}">{t}</text>')

    def line(self, x1, y1, x2, y2, c, w=1, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.o.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{c}" stroke-width="{w}"{d}/>')

    def plate(self, x, y, w, h):
        ch = 8
        pts = f"{x+ch},{y} {x+w-ch},{y} {x+w},{y+ch} {x+w},{y+h-ch} {x+w-ch},{y+h} {x+ch},{y+h} {x},{y+h-ch} {x},{y+ch}"
        self.o.append(f'<polygon points="{pts}" fill="{C["aco_esc"]}" stroke="#2c3550" stroke-width="2"/>')
        for i in range(int(y) + 6, int(y + h) - 4, 5):
            self.line(x + 4, i, x + w - 4, i, "#222a3e", 1)
        for rx, ry in ((x + 9, y + 9), (x + w - 9, y + 9), (x + 9, y + h - 9), (x + w - 9, y + h - 9)):
            self.o.append(f'<circle cx="{rx}" cy="{ry}" r="3" fill="{C["ouro_esc"]}"/><circle cx="{rx-1}" cy="{ry-1}" r="1.1" fill="{C["ouro"]}"/>')

    def key(self, x, y, w, h, t, on=False, icon="", size=12):
        self.rect(x, y + 3, w, h, "#05060a", rx=4)
        self.rect(x, y, w, h, "#3a4466" if on else "#2b3147", "#59627e", 1, rx=4)
        if icon:
            self.text(x + w / 2, y + h * 0.45, icon, size + 3, C["ouro"] if on else C["texto"], TXT, anchor="middle")
            self.text(x + w / 2, y + h * 0.82, t, size - 1, C["ouro"] if on else C["texto"], DISP, "bold", "middle")
        else:
            self.text(x + w / 2, y + h / 2 + size * 0.38, t, size, C["ouro"] if on else C["texto"], DISP, "bold", "middle")
        if on:
            self.o.append(f'<circle cx="{x+w-8}" cy="{y+8}" r="3" fill="{C["verde"]}"/>')

    def wood(self, x, y, w, h, label, value, color=None, size=15):
        self.rect(x, y, w, h, C["laca"], C["ouro"], 1.5, rx=3)
        self.text(x + 8, y + 12, label, 8.5, C["apagado"], DISP, "bold")
        self.text(x + w - 8, y + h - 7, value, size, color or C["ambar"], MONO, anchor="end")

    def neon(self, x, y, w, h, t, size=17, off=False):
        if not off:
            for k, op in ((7, 0.12), (3, 0.25)):
                self.rect(x - k, y - k, w + 2 * k, h + 2 * k, C["neon"], rx=8 + k, op=op)
        self.rect(x, y, w, h, "#3a0a22" if not off else "#2a2030", C["neon"] if not off else "#6a5a70", 3, rx=8)
        self.text(x + w / 2, y + h / 2 + size * 0.36, t, size, C["neon_miolo"] if not off else C["apagado"], DISP, "bold", "middle")

    def segs(self, x, y, w, h, level, maxlv=5, demo_cap=0, preview=0):
        """Nivel em segmentos: cheios ate `level`; `preview` = o proximo aceso em verde; acima de demo_cap = tracejado."""
        gap = 3
        sw = (w - gap * (maxlv - 1)) / maxlv
        for i in range(maxlv):
            sx = x + i * (sw + gap)
            n = i + 1
            if demo_cap and n > demo_cap:
                self.rect(sx, y, sw, h, "none", "#4a5068", 1, dash="2,2")
            elif n <= level:
                self.rect(sx, y, sw, h, C["ambar"], rx=1)
            elif n == preview:
                self.rect(sx, y, sw, h, C["verde"], rx=1, op=0.75)
            else:
                self.rect(sx, y, sw, h, "#1c2236", "#3b4462", 1, rx=1)

    def lock(self, x, y, s=10, c=None):
        c = c or C["apagado"]
        self.o.append(f'<path d="M{x+s*0.25},{y+s*0.45} v-{s*0.18} a{s*0.25},{s*0.25} 0 0 1 {s*0.5},0 v{s*0.18}" '
                      f'fill="none" stroke="{c}" stroke-width="{max(1.2, s*0.12):.1f}"/>')
        self.rect(x + s * 0.1, y + s * 0.42, s * 0.8, s * 0.55, c, rx=1.5)

    def truck(self, x, y, w, h):
        self.o.append(f'<ellipse cx="{x+w/2}" cy="{y+h-10}" rx="{w/2-10}" ry="12" fill="#141a2c"/>')
        self.rect(x + w * 0.08, y + h * 0.28, w * 0.58, h * 0.46, "#2a3044", "#4a5370", 2)
        for i in range(9):
            self.line(x + w * 0.10 + i * w * 0.06, y + h * 0.30, x + w * 0.10 + i * w * 0.06, y + h * 0.72, "#3a4258", 1)
        self.rect(x + w * 0.66, y + h * 0.38, w * 0.22, h * 0.36, "#d8dce6", "#8a93a8", 2)
        self.rect(x + w * 0.70, y + h * 0.42, w * 0.13, h * 0.12, "#21304f")
        self.rect(x + w * 0.65, y + h * 0.18, w * 0.18, h * 0.08, "#123", C["verde"], 1.5)
        for cx in (x + w * 0.20, x + w * 0.32, x + w * 0.78):
            self.o.append(f'<circle cx="{cx}" cy="{y+h*0.78}" r="{h*0.09}" fill="#0a0c12" stroke="{C["cromo"]}" stroke-width="2"/>')
        self.line(x + w * 0.08, y + h * 0.75, x + w * 0.62, y + h * 0.75, C["ciano"], 2)
        self.text(x + w / 2, y + h * 0.12, "caminhão 3D girando (como hoje)", 10, C["apagado"], TXT, anchor="middle")

    def note(self, x, y, t, anchor="start", size=10):
        self.text(x, y, t, size, C["ciano"], TXT, "bold", anchor)

    def save(self, name, px_w, px_h):
        p = os.path.join(AQUI, name)
        inner = "".join(self.o)
        with open(p, "w", encoding="utf-8") as f:
            f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w*self.scale:.0f} {self.h*self.scale:.0f}" '
                    f'width="{px_w}" height="{px_h}"><g transform="scale({self.scale})">{inner}</g></svg>')
        return p


def top_bar(s, x0, w, compact=False):
    s.text(x0 + 14, 36, "CD", 18, C["cromo"], DISP, "bold")
    s.rect(x0 + 52, 14, 150, 32, C["marinho2"], C["ouro"], 2, rx=3)
    s.text(x0 + 127, 37, "GARAGEM", 22, C["ouro"], DISP, "bold", "middle")
    items = [("DINHEIRO", "312.500 ¥", None), ("FAMA", "118", None), ("DESTAQUE", "186", None),
             ("NÍVEL DO CAMINHÃO", "4/6 · +18%", C["ouro"])]
    if not compact:
        items.append(("COMBUSTÍVEL", "5/6", None))
    bw = (w - 230) / len(items) - 6
    x = x0 + 218
    for lab, val, col in items:
        s.wood(x, 10, bw, 38, lab, val, col, 14 if compact else 15)
        x += bw + 6


BARS_CEL = [("ACELERAÇÃO", 0.25, 0.25, "0–100: 22,0 s", ""),
            ("RETOMADA", 0.20, 0.20, "60–120: 20,9 s", ""),
            ("ADERÊNCIA", 0.24, 0.48, "+6%", "+12%"),
            ("FRENAGEM", 0.25, 0.25, "100–0: 71 m", ""),
            ("ESTABILIDADE", 0.00, 0.00, "perde a faixa a 1,30×", ""),
            ("RESISTÊNCIA", 0.00, 0.00, "dano 100%", "")]
# celular: ANTES de vencer a fase 3 (o N3 ainda tem cadeado)
CATS_CEL = [("pneus", "PNEUS", "◎", 2, "", "Vença a fase 3"),
            ("motor", "MOTOR", "⚙", 2, "", "Vença a fase 3"),
            ("turbo", "TURBO E ESCAPE", "≋", 1, "26.000 ¥", ""),
            ("freios", "FREIOS", "◉", 2, "", "Vença a fase 3"),
            ("susp", "SUSPENSÃO", "⌇", 1, "26.000 ¥", ""),
            ("chassi", "CHASSI E PROTEÇÃO", "⛨", 1, "26.000 ¥", "")]


def left_panel(s, x, y, w, h, compact=False, cats=None):
    s.plate(x, y, w, h)
    tabs = [("MODELO", "▣"), ("DECORAÇÃO", "✦"), ("OFICINA", "⚙"), ("REPARO", "✚")]
    tw = (w - 24 - 3 * 5) / 4
    th = 44 if compact else 46
    for i, (t, ic) in enumerate(tabs):
        s.key(x + 12 + i * (tw + 5), y + 12, tw, th, t, on=(t == "OFICINA"), icon=ic, size=11 if compact else 12)
    ry = y + 12 + th + 10
    row_h = 42 if compact else 50
    gap = 4 if compact else 6
    for i, (cid, name, ic, lv, price, lock) in enumerate(cats or CATS):
        sel = cid == "pneus"
        yy = ry + i * (row_h + gap)
        s.rect(x + 12, yy, w - 24, row_h, "#232a40" if sel else "#161c2e", C["ouro"] if sel else "#323b58", 2 if sel else 1, rx=4)
        s.text(x + 30, yy + row_h / 2 + 6, ic, 17, C["ouro"] if sel else C["texto"], TXT, anchor="middle")
        s.text(x + 48, yy + (17 if compact else 19), name, 12 if compact else 13, C["ouro"] if sel else C["texto"], DISP, "bold")
        s.segs(x + 48, yy + row_h - (15 if compact else 17), (w - 24) * 0.42, 9, lv, 5, demo_cap=3, preview=lv + 1 if sel else 0)
        s.text(x + 48 + (w - 24) * 0.42 + 6, yy + row_h - 7, f"N{lv}", 11, C["ambar"], MONO)
        rx = x + w - 20
        if lock:
            if not lock.startswith("máx"):
                s.lock(rx - 14, yy + 7, 12)
            s.text(rx, yy + row_h - 8, lock, 10, C["apagado"], TXT, anchor="end")
        else:
            s.text(rx, yy + row_h - 8, price, 12, C["verde"] if sel else C["texto"], MONO, anchor="end")
    return ry + 6 * (row_h + gap)


def sheet(s, x, y, w, h, compact=False, locked=False, bars=None):
    """Ficha da categoria escolhida + barra de acao FIXA embaixo (T-592: GarageActionBar)."""
    s.plate(x, y, w, h)
    s.rect(x + 10, y + 10, w - 20, 52 if compact else 58, C["papel"], rx=2)
    s.text(x + 20, y + 32, "PNEUS", 19, C["tinta"], DISP, "bold")
    s.text(x + 20, y + (52 if compact else 54), "Nível 2 → 3  ·  pneu esportivo", 12, "#5a5866", TXT)
    s.segs(x + w - 130, y + 22, 110, 11, 2, 5, demo_cap=3, preview=3)
    s.text(x + w - 20, y + (52 if compact else 54), "DEMO: até N3", 10, "#8a5a12", DISP, "bold", "end")
    by = y + (72 if compact else 80)
    bh = 26 if compact else 30
    for i, (name, a, b, ta, tb) in enumerate(bars or BARS):
        yy = by + i * bh
        s.text(x + 16, yy + 12, name, 10.5, C["apagado"] if a == b else C["ouro"], DISP, "bold")
        bx, bw_ = x + 16, w - 32
        s.rect(bx, yy + 16, bw_, 6, "#141a2c", "#2c3550", 1, rx=2)
        if b > a:
            s.rect(bx, yy + 16, bw_ * b, 6, C["verde"], rx=2, op=0.8)
        s.rect(bx, yy + 16, bw_ * a, 6, C["ambar"], rx=2)
        txt = ta if not tb else f"{ta} → {tb}"
        s.text(x + w - 16, yy + 12, txt, 10.5, C["verde"] if tb else C["texto"], MONO, anchor="end")
    yy = by + 6 * bh + 2
    if not compact:
        s.text(x + 16, yy + 10, "troca de faixa 1,20→1,13 s · curva 106→109 km/h", 9.5, C["apagado"], TXT)
        yy += 16
    else:
        s.key(x + 16, yy + 2, 130, 30, "FICHA GERAL  ›", size=11)
        s.text(x + 154, yy + 21, "peso: 1.240 kg", 10, C["apagado"], TXT)
    # barra de acao fixa (sulco + neon + motivo)
    foot_h = 62 if compact else 70
    fy = y + h - foot_h - 10
    s.line(x + 12, fy - 4, x + w - 12, fy - 4, "#05060a", 2)
    s.line(x + 12, fy - 2, x + w - 12, fy - 2, "#39425e", 1)
    if locked:
        s.neon(x + 16, fy + 4, w - 32, 48 if compact else 50, "MELHORAR  ·  66.000 ¥", 17 if compact else 18, off=True)
        s.o.append(f'<circle cx="{x+24}" cy="{fy+60}" r="4" fill="{C["verm"]}"/>')
        s.text(x + 34, fy + 64, "Vença a fase 3 (Takeshi Mori) para liberar o nível 3", 10, C["verm"], TXT)
    else:
        s.neon(x + 16, fy + 4, w - 32, 48 if compact else 50, "MELHORAR  ·  66.000 ¥", 17 if compact else 18)
        s.text(x + w / 2, fy + (62 if compact else 68), "pronto na hora · vale a partir da próxima corrida", 9.5, C["apagado"], TXT, anchor="middle")
    return fy


def oyassan(s, x, y, w, h, text1, text2):
    s.rect(x, y, w, h, "#0b0f1c", "#3b4462", 1.5, rx=4)
    s.rect(x + 8, y + 8, h - 16, h - 16, "#3a2a26", "#6a4a3a", 1)
    s.text(x + 8 + (h - 16) / 2, y + h / 2 + 5, "retrato", 9, C["apagado"], TXT, anchor="middle")
    s.text(x + h + 2, y + 20, "Oyassan", 13, C["ambar"], DISP, "bold")
    s.text(x + h + 2, y + 38, text1, 12, C["texto"], TXT)
    s.text(x + h + 2, y + 54, text2, 12, C["texto"], TXT)


def weight_card(s, x, y, w):
    s.rect(x, y, w, 46, "#101626", "#2c3550", 1, rx=4)
    s.text(x + 10, y + 16, "FICHA GERAL · peso das decorações: 1.240 kg", 10.5, C["ouro"], DISP, "bold")
    s.text(x + 10, y + 33, "0–100 ~+14% · troca de faixa ~+6% · aderência −3% (o peso cobra a beleza)", 10, C["texto"], TXT)


def mock_pc():
    s = Svg(960, 540, 1.0)
    top_bar(s, 0, 960)
    left_panel(s, 12, 60, 300, 400)
    s.truck(340, 120, 330, 210)
    weight_card(s, 330, 340, 350)
    oyassan(s, 324, 396, 362, 64, "Pneu bom segura a curva. Mas com o baú cheio,", "quem segura o caminhão é a suspensão.")
    sheet(s, 696, 60, 252, 400)
    # rodape de camera (igual a hoje)
    s.key(12, 478, 110, 44, "‹  VOLTAR")
    for i, t in enumerate(["FRENTE", "LADO", "TRASEIRA", "TETO", "RODAS"]):
        s.key(170 + i * 78, 482, 72, 36, t, size=11)
    s.key(580, 482, 150, 36, "VER EM MOVIMENTO", size=11)
    s.note(16, 534, "PC 960×540 · DEMO depois de vencer a fase 3 · OFICINA no lugar de MECÂNICA · tracejado = N4/N5 (versão completa)", size=10)
    return s


def mock_cel():
    # 923x415 unidades (tela 1200x540 com UiScale 1,3)
    s = Svg(923, 415, 1.3)
    top_bar(s, 0, 923, compact=True)
    left_panel(s, 8, 54, 288, 352, compact=True, cats=CATS_CEL)
    s.truck(310, 92, 290, 168)
    oyassan(s, 304, 300, 306, 62, "Primeiro vence o Takeshi na chuva.", "Depois eu ponho o pneu esportivo.")
    sheet(s, 620, 54, 295, 352, compact=True, locked=True, bars=BARS_CEL)
    s.key(304, 368, 96, 42, "‹ VOLTAR", size=12)
    s.key(408, 368, 96, 42, "CÂMERA", size=12)
    s.key(512, 368, 98, 42, "GIRAR", size=12)
    # marcacao dos alvos de toque
    s.rect(633, 54 + 352 - 62 - 10 + 4, 269, 48, "none", C["ciano"], 1, dash="4,3")
    s.note(902, 54 + 352 - 62 - 10 - 2, "MELHORAR fixo: 48 un ≈ 50 dp", "end", 9)
    s.rect(20, 54 + 12 + 44 + 10, 264, 42, "none", C["ciano"], 1, dash="4,3")
    s.note(286, 54 + 12 + 44 + 8, "linha = 42 un ≈ 44 dp", "end", 9)
    s.note(304, 288, "CELULAR · 1200×540 com UiScale 1,3 · antes da fase 3", size=9)
    return s


def chrome():
    for p in (r"C:\Program Files\Google\Chrome\Application\chrome.exe", r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
              r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"):
        if os.path.exists(p):
            return p
    return shutil.which("chrome") or shutil.which("msedge")


def png(svg_path, w, h):
    exe = chrome()
    if not exe:
        print("sem Chrome/Edge: so o .svg")
        return
    out = svg_path[:-4] + ".png"
    url = "file:///" + svg_path.replace("\\", "/")
    subprocess.run([exe, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--window-size={w},{h}",
                    f"--screenshot={out}", "--default-background-color=00000000", url],
                   check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
    print("gravado", out if os.path.exists(out) else "(falhou) " + out)


def main():
    p = mock_pc().save("oficina_pc.svg", 1440, 810)
    png(p, 1440, 810)
    p = mock_cel().save("oficina_celular.svg", 2400, 1080)
    png(p, 2400, 1080)


if __name__ == "__main__":
    main()
