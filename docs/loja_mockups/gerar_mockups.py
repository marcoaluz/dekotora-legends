# -*- coding: utf-8 -*-
"""T-487: rascunhos (SVG) das telas da loja, para o Marco abrir no navegador. NAO e codigo do jogo.

    python -I docs/loja_mockups/gerar_mockups.py

Cores e fontes = docs/DIRECAO_UI.md (paleta, Saira/Barlow/Share Tech Mono; no navegador cai na fonte do sistema).
Base 960x540 (a base do jogo). Materiais: aco escovado com rebites, vidro escuro, papel de etiqueta, neon (1 por tela).
"""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
C = {"noite": "#07080c", "marinho": "#0b1222", "marinho2": "#14234a", "vinho": "#5a0f22", "laca": "#2a120c",
     "aco_esc": "#1b2233", "aco": "#8a93a8", "cromo": "#e3e8f2", "ouro": "#f5cc5a", "ouro_esc": "#8a5a12",
     "neon": "#ff2e88", "neon_miolo": "#ffe1ef", "ciano": "#21e6ff", "ambar": "#ffb347", "verde": "#3fe07a",
     "verm": "#ff3b30", "papel": "#f1e8d2", "tinta": "#2b2a33", "carimbo": "#c8202f", "texto": "#e9eef5",
     "apagado": "#9aa3c0"}
DISP = "Saira ExtraCondensed, Arial Narrow, sans-serif"
TXT = "Barlow Semi Condensed, Arial, sans-serif"
MONO = "Share Tech Mono, Consolas, monospace"


class Svg:
    def __init__(self, w=960, h=540):
        self.w, self.h, self.o = w, h, []
        self.rect(0, 0, w, h, C["noite"])

    def rect(self, x, y, w, h, fill, stroke=None, sw=1, rx=0, op=1.0):
        s = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ""
        self.o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" opacity="{op}"{s}/>')

    def text(self, x, y, t, size=14, fill=None, font=TXT, weight="normal", anchor="start"):
        t = t.replace("&", "&amp;").replace("<", "&lt;")
        self.o.append(f'<text x="{x}" y="{y}" font-family="{font}" font-size="{size}" font-weight="{weight}" '
                      f'fill="{fill or C["texto"]}" text-anchor="{anchor}">{t}</text>')

    def plate(self, x, y, w, h, title=None):
        """Placa de aco escovado com chanfro, bisel e rebites."""
        ch = 8
        pts = f"{x+ch},{y} {x+w-ch},{y} {x+w},{y+ch} {x+w},{y+h-ch} {x+w-ch},{y+h} {x+ch},{y+h} {x},{y+h-ch} {x},{y+ch}"
        self.o.append(f'<polygon points="{pts}" fill="{C["aco_esc"]}" stroke="#2c3550" stroke-width="2"/>')
        for i in range(y + 6, y + h - 4, 5):
            self.o.append(f'<line x1="{x+4}" y1="{i}" x2="{x+w-4}" y2="{i}" stroke="#222a3e" stroke-width="1"/>')
        self.o.append(f'<line x1="{x+ch}" y1="{y+1}" x2="{x+w-ch}" y2="{y+1}" stroke="#4a5574" stroke-width="2"/>')
        for rx, ry in ((x + 10, y + 10), (x + w - 10, y + 10), (x + 10, y + h - 10), (x + w - 10, y + h - 10)):
            self.o.append(f'<circle cx="{rx}" cy="{ry}" r="3.2" fill="{C["ouro_esc"]}"/>'
                          f'<circle cx="{rx-1}" cy="{ry-1}" r="1.2" fill="{C["ouro"]}"/>')
        if title:
            self.tag(x + 18, y + 10, title)

    def tag(self, x, y, t, w=None):
        w = w or (len(t) * 7 + 24)
        self.rect(x, y, w, 20, "#3a3424", "#8a7a4a", 1)
        self.text(x + w / 2, y + 14.5, t.upper(), 11, C["ouro"], DISP, "bold", "middle")

    def glass(self, x, y, w, h):
        self.rect(x, y, w, h, C["marinho"], "#26324f", 1)

    def key(self, x, y, w, h, t, on=False, lock=False):
        self.rect(x, y + 3, w, h, "#05060a")
        self.rect(x, y + (2 if on else 0), w, h, "#2b3147" if not on else "#3a4466", "#59627e", 1)
        self.text(x + w / 2, y + h / 2 + 5 + (2 if on else 0), t, 13, C["ouro"] if on else C["texto"], DISP, "bold", "middle")
        if on:
            self.o.append(f'<circle cx="{x+w-9}" cy="{y+9}" r="3" fill="{C["verde"]}"/>')
        if lock:
            self.o.append(f'<circle cx="{x+9}" cy="{y+9}" r="3" fill="{C["apagado"]}"/>')

    def neon(self, x, y, w, h, t):
        for k, op in ((8, 0.12), (4, 0.25)):
            self.rect(x - k, y - k, w + 2 * k, h + 2 * k, C["neon"], rx=h / 2 + k, op=op)
        self.rect(x, y, w, h, "#3a0a22", C["neon"], 3, rx=h / 2)
        self.text(x + w / 2, y + h / 2 + 6, t, 17, C["neon_miolo"], DISP, "bold", "middle")

    def wood(self, x, y, w, h, label, value, color=None):
        self.rect(x, y, w, h, C["laca"], C["ouro_esc"], 2)
        self.text(x + 8, y + 13, label, 9, C["apagado"], DISP, "bold")
        self.text(x + w - 8, y + h - 7, value, 16, color or C["ambar"], MONO, anchor="end")

    def band(self, x, y, t, icon="◎"):
        w = len(t) * 13 + 60
        self.rect(x, y, w, 30, C["vinho"], C["ouro"], 2)
        self.text(x + 16, y + 21, icon, 15, C["ouro"])
        self.text(x + 36, y + 22, t, 21, C["ouro"], DISP, "bold")

    def paper(self, x, y, w, h):
        self.rect(x + 2, y + 3, w, h, "#000", op=0.35)
        self.rect(x, y, w, h, C["papel"])
        for i in range(x + 4, x + w - 4, 8):
            self.o.append(f'<circle cx="{i}" cy="{y+3}" r="1.4" fill="{C["noite"]}"/>')

    def truck(self, x, y, w, h, label="caminhão 3D girando"):
        self.o.append(f'<ellipse cx="{x+w/2}" cy="{y+h-12}" rx="{w/2-10}" ry="14" fill="#141a2c"/>')
        self.rect(x + w * 0.12, y + h * 0.30, w * 0.55, h * 0.45, "#22283a", "#3e4766", 2)
        self.rect(x + w * 0.67, y + h * 0.42, w * 0.20, h * 0.33, "#2e1a26", "#6b2a48", 2)
        for cx in (x + w * 0.22, x + w * 0.50, x + w * 0.78):
            self.o.append(f'<circle cx="{cx}" cy="{y+h*0.78}" r="{h*0.08}" fill="#0a0c12" stroke="{C["aco"]}" stroke-width="2"/>')
        for i in range(7):
            self.o.append(f'<circle cx="{x+w*0.15+i*w*0.075}" cy="{y+h*0.33}" r="3" fill="{C["ambar"]}"/>')
        self.text(x + w / 2, y + h * 0.22, label, 11, C["apagado"], TXT, anchor="middle")
        self.text(x + w / 2, y + h + 6, "↻", 16, C["apagado"], TXT, anchor="middle")

    def save(self, name):
        p = os.path.join(AQUI, name)
        with open(p, "w", encoding="utf-8") as f:
            f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" width="{self.w*1.5:.0f}" '
                    f'height="{self.h*1.5:.0f}">' + "".join(self.o) + "</svg>")
        print("gravado", p)


def top(s, title, icon):
    s.text(28, 40, "CD", 20, C["cromo"], DISP, "bold")
    s.band(70, 18, title, icon)
    s.wood(560, 14, 120, 38, "DINHEIRO", "182.500 ¥")
    s.wood(688, 14, 110, 38, "GEMAS", "640 ◆", C["ciano"])
    s.wood(806, 14, 130, 38, "PASSE T1", "NÍV 23", C["ouro"])


def tabs(s, on):
    names = ["PEÇAS", "KITS DOS CHEFES", "GEMAS", "PASSE", "VIP"]
    x = 28
    for n in names:
        w = len(n) * 9 + 30
        s.key(x, 62, w, 30, n, on=(n == on))
        x += w + 8


def loja_pecas():
    s = Svg()
    top(s, "LOJA", "◎")
    tabs(s, "PEÇAS")
    s.plate(20, 100, 560, 400, "Para-choque dianteiro (7)")
    s.text(40, 145, "Filtro:", 12, C["apagado"])
    for i, (t, on) in enumerate((("TODAS", True), ("¥", False), ("¥ OU ◆", False), ("SÓ ◆", False))):
        s.key(90 + i * 84, 130, 76, 24, t, on)
    rows = [("Cromado envolvente", "lendária", "572.000 ¥", "ou 450 ◆", "¥ OU ◆"),
            ("Caixa âmbar", "rara", "336.000 ¥", "ou 250 ◆", "¥ OU ◆"),
            ("Bull-bar de LED", "incomum", "144.000 ¥", "", "SÓ ¥"),
            ("Leque cromado", "rara", "304.000 ¥", "ou 250 ◆", "¥ OU ◆"),
            ("Básico", "comum", "16.000 ¥", "", "INSTALADA")]
    for i, (n, r, y, g, k) in enumerate(rows):
        yy = 166 + i * 62
        s.glass(36, yy, 528, 54)
        s.rect(44, yy + 7, 54, 40, "#1d2a44", "#33415f")
        s.text(71, yy + 32, "mini", 10, C["apagado"], anchor="middle")
        s.text(110, yy + 22, n, 15, C["texto"], TXT, "bold")
        s.text(110, yy + 41, r.upper(), 11, C["ouro"] if r in ("rara", "lendária") else C["apagado"], DISP, "bold")
        s.text(420, yy + 24, y, 16, C["ambar"], MONO, anchor="end")
        if g:
            s.text(420, yy + 44, g, 14, C["ciano"], MONO, anchor="end")
        s.tag(438, yy + 17, k, 112)
    s.plate(596, 100, 344, 400, "Ficha")
    s.truck(612, 140, 312, 150, "prévia no caminhão (grátis)")
    s.paper(616, 312, 304, 112)
    s.text(628, 336, "Cromado envolvente", 16, C["tinta"], TXT, "bold")
    s.text(628, 356, "Lendária · Destaque 26", 12, C["tinta"])
    s.text(628, 380, "572.000 ¥", 18, C["tinta"], MONO)
    s.text(628, 404, "ou 450 ◆ (atalho de tempo: mesma peça)", 12, C["tinta"])
    s.neon(700, 440, 220, 40, "COMPRAR")
    s.key(616, 444, 70, 34, "VOLTAR")
    s.save("loja_pecas.svg")


def loja_kit():
    s = Svg()
    top(s, "KITS DOS CHEFES", "◎")
    tabs(s, "KITS DOS CHEFES")
    s.plate(20, 100, 180, 400, "Chefes")
    bosses = [("Daigo", "vencido"), ("Reika Nakamura", "vencido"), ("Takeshi", "vencido"), ("Ren", "trancado"),
              ("Miyuki", "trancado"), ("Renji", "trancado"), ("Daichi", "após a Campanha")]
    for i, (n, st) in enumerate(bosses):
        yy = 132 + i * 52
        s.glass(32, yy, 156, 44)
        s.o.append(f'<circle cx="54" cy="{yy+22}" r="16" fill="{C["laca"]}" stroke="{C["ouro"]}" stroke-width="2"/>')
        s.text(78, yy + 20, n, 14, C["ouro"] if i == 0 else C["texto"], TXT, "bold")
        s.text(78, yy + 36, st, 11, C["verde"] if st == "vencido" else C["apagado"])
    s.plate(212, 100, 400, 400, "Monte o caminhão igual ao do Daigo")
    s.truck(232, 150, 360, 220, "caminhão do Daigo girando (nível 2)")
    s.glass(232, 392, 360, 92)
    s.text(244, 412, "Estilo do chefe: preto e vermelho · LED vermelho · sequencial", 12, C["apagado"])
    s.text(244, 434, "[ PROVAR NO MEU CAMINHÃO ]  (prévia grátis, não grava)", 13, C["ciano"])
    s.text(244, 458, "Peças da loja comum no caminhão dele: 25 (compre com ¥)", 12, C["apagado"])
    s.text(244, 476, "Prêmio grátis já ganho: 3 pinturas (2ª vitória)", 12, C["verde"])
    s.plate(624, 100, 316, 400, "O kit (conteúdo fixo)")
    s.paper(638, 132, 288, 240)
    items = [("Para-choque Garras do dragão", "a criar", "200 ◆"), ("Viseira do dragão vermelho", "a criar", "200 ◆"),
             ("Deque do dragão", "a criar", "200 ◆"), ("Saia de escamas vermelhas", "a criar", "200 ◆"),
             ("Estilo do Daigo (1 toque)", "", "incluso"), ("Pinturas do Daigo (3)", "prêmio", "já sua")]
    for i, (n, a, p) in enumerate(items):
        yy = 156 + i * 33
        s.text(650, yy, n, 13, C["tinta"], TXT, "bold")
        if a:
            s.text(650, yy + 15, a, 10, C["carimbo"])
        s.text(914, yy, p, 13, C["tinta"], MONO, anchor="end")
    s.text(650, 360, "Kit inteiro: 600 ◆   (avulsas: 800 ◆)", 13, C["carimbo"], TXT, "bold")
    s.neon(660, 388, 260, 40, "COMPRAR KIT · 600 ◆")
    s.text(640, 448, "Sem desempenho: peso e durabilidade dentro", 11, C["apagado"])
    s.text(640, 463, "da loja; Destaque no máximo o teto do encaixe.", 11, C["apagado"])
    s.key(640, 470, 80, 22, "VOLTAR")
    s.save("loja_kit_chefe.svg")


def loja_passe():
    s = Svg()
    top(s, "PASSE · TEMPORADA 1", "◎")
    tabs(s, "PASSE")
    s.plate(20, 100, 920, 400, "Festival das Lanternas · nível 23 de 50 · 13.800 / 30.000 XP · hoje 420 / 700 XP")
    s.glass(36, 136, 888, 22)
    s.rect(38, 138, 884 * 0.46, 18, C["ambar"])
    s.text(46, 152, "▶ faltam 33 dias · o Passe não vence: dá para terminar depois", 12, C["noite"], TXT, "bold")
    s.text(36, 190, "GRÁTIS", 15, C["texto"], DISP, "bold")
    s.text(36, 300, "PREMIUM", 15, C["ouro"], DISP, "bold")
    for i in range(9):
        lv = 20 + i
        x = 110 + i * 92
        cur = lv == 23
        s.text(x + 40, 178, str(lv), 13, C["ouro"] if cur else C["apagado"], MONO, anchor="middle")
        got = lv <= 23
        s.glass(x, 186, 82, 90)
        s.glass(x, 290, 82, 90)
        dim = not got
        free = {20: "10 ◆", 21: "5.000 ¥", 22: "adesivo", 23: "pular oficina", 24: "5.000 ¥", 25: "15 ◆",
                26: "adesivo", 27: "tanque", 28: "roda estrela"}[lv]
        prem = {20: "deque leque", 21: "adesivo", 22: "luz fogos", 23: "20 ◆", 24: "avatar", 25: "perolado",
                26: "adesivo", 27: "roda turbina", 28: "30 ◆"}[lv]
        s.text(x + 41, 236, free, 12, C["apagado"] if dim else C["texto"], TXT, "bold", "middle")
        s.text(x + 41, 340, prem, 12, C["ouro_esc"] if dim else C["ouro"], TXT, "bold", "middle")
        if dim:
            s.text(x + 41, 266, "nível " + str(lv), 10, C["apagado"], TXT, anchor="middle")
        if got:
            s.text(x + 41, 266, "✓", 14, C["verde"], anchor="middle")
            s.text(x + 41, 370, "🔒" if True else "", 12, C["apagado"], anchor="middle")
        if cur:
            s.rect(x - 3, 183, 88, 200, "none", C["ciano"], 2)
    s.text(36, 410, "Premium: tudo da faixa dourada (só visual + 350 ◆). Comprou tarde? Recebe na hora os níveis já feitos.", 13, C["apagado"])
    s.text(36, 430, "XP: vitória 100 · derrota 50 · corrida rápida 20 · 1ª vitória do dia +100 · teto 700/dia (dobro na última semana)", 12, C["apagado"])
    s.key(36, 452, 80, 34, "VOLTAR")
    s.key(560, 452, 120, 34, "LISTA COMPLETA")
    s.neon(700, 448, 220, 40, "PREMIUM · R$ ??")
    s.save("loja_passe.svg")


def loja_confirmacao():
    s = Svg()
    top(s, "LOJA", "◎")
    tabs(s, "GEMAS")
    s.rect(0, 0, 960, 540, "#000", op=0.55)
    s.plate(200, 80, 560, 400, "Confirmar compra (dinheiro de verdade)")
    s.paper(224, 118, 300, 230)
    s.text(238, 144, "VOCÊ RECEBE", 13, C["tinta"], DISP, "bold")
    for i, t in enumerate(("1.000 gemas", "+ 100 gemas de bônus", "= 1.100 ◆ (saldo vai para 1.740 ◆)",
                           "Conteúdo fixo. Nada sorteado.", "Gema não vira ¥ nem compra motor/turbo.")):
        s.text(238, 172 + i * 24, t, 13, C["tinta"], TXT, "bold" if i < 3 else "normal")
    s.text(238, 316, "PREÇO", 13, C["tinta"], DISP, "bold")
    s.text(510, 316, "R$ 49,90", 20, C["tinta"], MONO, anchor="end")
    s.text(238, 338, "(preço do Google Play, já com impostos)", 11, C["tinta"])
    s.glass(540, 118, 200, 230)
    s.text(552, 142, "1º TOQUE", 12, C["ouro"], DISP, "bold")
    s.text(552, 162, "Confirmar aqui no jogo", 12)
    s.text(552, 192, "2º TOQUE", 12, C["ouro"], DISP, "bold")
    s.text(552, 212, "Janela do Google Play", 12)
    s.text(552, 228, "(senha/biometria do Google)", 11, C["apagado"])
    s.text(552, 262, "Gasto este mês: R$ 0,00", 12, C["apagado"])
    s.text(552, 280, "Limite (menor de idade):", 12, C["apagado"])
    s.text(552, 298, "R$ 100,00 por mês", 12, C["ambar"], MONO)
    s.text(552, 330, "Histórico de compras", 12, C["ciano"])
    s.key(224, 400, 150, 44, "CANCELAR", on=True)
    s.neon(520, 402, 216, 40, "PAGAR R$ 49,90")
    s.text(380, 470, "O foco começa em CANCELAR. Sem contagem regressiva.", 11, C["apagado"])
    s.save("loja_confirmacao.svg")


if __name__ == "__main__":
    loja_pecas()
    loja_kit()
    loja_passe()
    loja_confirmacao()
