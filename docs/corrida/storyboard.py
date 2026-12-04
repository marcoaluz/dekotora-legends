# -*- coding: utf-8 -*-
"""T-601 (PROMPT 32, Parte 1): STORYBOARD de 3 momentos cinematograficos da proposta (docs/CORRIDA_E_CHEFES.md, 3g).
Desenho de intencao (rascunho), NAO e captura do jogo. Cada momento = 3 quadros (antes, no auge, depois) com o que a
camera, o som e o HUD fazem, quanto dura, o limite de frequencia e o que acontece com "Reduzir efeitos".

    python -I docs/corrida/storyboard.py      # grava docs/corrida/storyboard_t601.svg e .png
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "progressao"))
from gerar_mockups import png      # noqa: E402

FONT = "Barlow Semi Condensed, Arial, sans-serif"
W, H = 1920, 1640
PW, PH = 560, 315          # quadro 16:9
COLS_X = [70, 680, 1290]


def esc(s):
    return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def t(x, y, s, size=16, cor="#e9eef5", anchor="start", peso="normal", estilo=""):
    return (f'<text x="{x}" y="{y}" fill="{cor}" font-size="{size}" font-family="{FONT}" text-anchor="{anchor}" '
            f'font-weight="{peso}" {estilo}>{esc(s)}</text>')


def ceu(x, y, w, h, topo, baixo, uid):
    return (f'<defs><linearGradient id="c{uid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{topo}"/>'
            f'<stop offset="1" stop-color="{baixo}"/></linearGradient></defs>'
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#c{uid})"/>')


def estrada(x, y, w, h, hz=0.42, curva=0.0, cor="#24242c"):
    """Estrada em perspectiva: horizonte em hz*h; curva desloca o ponto de fuga."""
    vx = x + w / 2 + curva * w * 0.25
    vy = y + h * hz
    base_l, base_r = x - w * 0.15, x + w * 1.15
    s = f'<polygon points="{vx - 6},{vy} {vx + 6},{vy} {base_r},{y + h} {base_l},{y + h}" fill="{cor}"/>'
    for f in (-0.5, 0.0, 0.5):        # 2 linhas tracejadas + bordas
        pass
    for k in (1, 2):
        fx = base_l + (base_r - base_l) * k / 3
        s += f'<line x1="{vx - 6 + 12 * k / 3}" y1="{vy}" x2="{fx}" y2="{y + h}" stroke="#d8d2b8" stroke-width="2" stroke-dasharray="14 18" opacity="0.7"/>'
    s += f'<line x1="{vx - 6}" y1="{vy}" x2="{base_l + 18}" y2="{y + h}" stroke="#f0e6c0" stroke-width="2.5"/>'
    s += f'<line x1="{vx + 6}" y1="{vy}" x2="{base_r - 18}" y2="{y + h}" stroke="#f0e6c0" stroke-width="2.5"/>'
    return s, vx, vy


def caminhao_tras(cx, by, esc_, cor_bau="#c8ccd8", luz="#ff3b30", neon="#ff2e88", rotulo=""):
    """Caminhao visto de tras (bau + lanternas + luzes de marcacao). cx = centro, by = base."""
    w, h = 120 * esc_, 120 * esc_
    s = f'<rect x="{cx - w / 2}" y="{by - h}" width="{w}" height="{h * 0.86}" rx="{3 * esc_}" fill="{cor_bau}" stroke="#1a1a20" stroke-width="{1.5 * esc_}"/>'
    s += f'<rect x="{cx - w / 2 + 6 * esc_}" y="{by - h + 6 * esc_}" width="{w - 12 * esc_}" height="{h * 0.62}" fill="none" stroke="#7a7f8f" stroke-width="{1.2 * esc_}"/>'
    for i in range(7):       # luzes de marcacao em cima
        s += f'<circle cx="{cx - w / 2 + (i + 0.5) * w / 7}" cy="{by - h + 3 * esc_}" r="{3 * esc_}" fill="#ffb347"/>'
    s += f'<rect x="{cx - w / 2}" y="{by - h * 0.18}" width="{w}" height="{h * 0.1}" fill="#3a3a44"/>'
    for sx in (-1, 1):
        s += (f'<circle cx="{cx + sx * w * 0.36}" cy="{by - h * 0.13}" r="{7 * esc_}" fill="{luz}"/>'
              f'<circle cx="{cx + sx * w * 0.36}" cy="{by - h * 0.13}" r="{16 * esc_}" fill="{luz}" opacity="0.25"/>')
    s += f'<rect x="{cx - w / 2 - 4 * esc_}" y="{by - 3 * esc_}" width="{w + 8 * esc_}" height="{4 * esc_}" fill="{neon}" opacity="0.8"/>'
    for sx in (-0.32, 0.32):
        s += f'<rect x="{cx + sx * w - 9 * esc_}" y="{by - 8 * esc_}" width="{18 * esc_}" height="{12 * esc_}" fill="#0c0c10"/>'
    if rotulo:
        s += t(cx, by - h - 8 * esc_, rotulo, max(11, 13 * esc_), "#ffffff", "middle", "bold")
    return s


def caminhao_lado(x, by, esc_, cor_bau="#d1303f", cab="#2b2f3a", rotulo="", farol=True):
    """Caminhao de lado (camera lateral baixa)."""
    w, h = 260 * esc_, 95 * esc_
    s = f'<rect x="{x}" y="{by - h}" width="{w * 0.72}" height="{h * 0.8}" fill="{cor_bau}" stroke="#111" stroke-width="2"/>'
    s += f'<rect x="{x + w * 0.74}" y="{by - h * 0.85}" width="{w * 0.24}" height="{h * 0.65}" rx="6" fill="{cab}" stroke="#111" stroke-width="2"/>'
    s += f'<rect x="{x + w * 0.82}" y="{by - h * 0.78}" width="{w * 0.12}" height="{h * 0.25}" fill="#8fb8d8" opacity="0.7"/>'
    for wx in (0.12, 0.3, 0.86):
        s += f'<circle cx="{x + w * wx}" cy="{by - 4}" r="{14 * esc_}" fill="#0c0c10" stroke="#c0c4d0" stroke-width="3"/>'
    for i in range(9):
        s += f'<circle cx="{x + 8 + i * w * 0.08}" cy="{by - h * 0.18}" r="3" fill="#ffb347"/>'
    if farol:
        s += (f'<polygon points="{x + w * 0.98},{by - h * 0.3} {x + w * 1.6},{by - h * 0.55} {x + w * 1.6},{by + h * 0.1}" '
              f'fill="#fff4c0" opacity="0.18"/>')
    if rotulo:
        s += t(x + w * 0.36, by - h - 8, rotulo, 14, "#ffffff", "middle", "bold")
    return s


def linhas_velocidade(x, y, w, h, n=18, op=0.35):
    s = ""
    for i in range(n):
        a = i / n * math.tau
        r0, r1 = 0.36, 0.62
        cx, cy = x + w / 2, y + h * 0.45
        s += (f'<line x1="{cx + math.cos(a) * w * r0}" y1="{cy + math.sin(a) * h * r0}" x2="{cx + math.cos(a) * w * r1}" '
              f'y2="{cy + math.sin(a) * h * r1}" stroke="#ffffff" stroke-width="2" opacity="{op}"/>')
    return s


def hud(x, y, kmh, pos="1º", extra=""):
    s = f'<rect x="{x + 8}" y="{y + PH - 46}" width="120" height="38" rx="6" fill="#000" opacity="0.55"/>'
    s += t(x + 18, y + PH - 20, f"{kmh} km/h", 18, "#21e6ff", peso="bold")
    s += f'<rect x="{x + PW - 70}" y="{y + 8}" width="62" height="34" rx="6" fill="#000" opacity="0.55"/>'
    s += t(x + PW - 39, y + 32, pos, 20, "#f5cc5a", "middle", "bold")
    if extra:
        s += t(x + PW / 2, y + 30, extra, 18, "#ffffff", "middle", "bold")
    return s


def quadro(x, y, conteudo, numero, titulo):
    s = f'<g><clipPath id="q{numero}"><rect x="{x}" y="{y}" width="{PW}" height="{PH}" rx="8"/></clipPath>'
    s += f'<g clip-path="url(#q{numero})">{conteudo}</g>'
    s += f'<rect x="{x}" y="{y}" width="{PW}" height="{PH}" rx="8" fill="none" stroke="#8a93a8" stroke-width="2"/></g>'
    s += f'<rect x="{x}" y="{y - 30}" width="34" height="24" rx="4" fill="#f5cc5a"/>' + t(x + 17, y - 12, numero, 16, "#14121c", "middle", "bold")
    s += t(x + 44, y - 11, titulo, 17, "#e9eef5", peso="bold")
    return s


def notas(x, y, linhas, cor="#c9d0e0"):
    s = ""
    for i, l in enumerate(linhas):
        s += t(x, y + i * 21, l, 15, cor)
    return s


def momento1(y):
    """Ultrapassagem por centimetros na serra de noite."""
    out = t(70, y - 52, "MOMENTO 1 · Ultrapassagem por centímetros na serra, de noite (whoosh + \"câmera lenta\" só no som)", 24, "#ff6b5a", peso="bold")
    # q1: colado atras do rival, vacuo
    c = ceu(COLS_X[0], y, PW, PH, "#05060c", "#1a1430", "a1")
    r, vx, vy = estrada(COLS_X[0], y, PW, PH, 0.42, -0.3)
    c += r + caminhao_tras(COLS_X[0] + PW * 0.47, y + PH - 20, 1.55, "#2b2f3a", rotulo="DAIGO (chefe)")
    c += f'<rect x="{COLS_X[0] + PW * 0.32}" y="{y + PH - 34}" width="{PW * 0.3}" height="10" fill="#21e6ff" opacity="0.35"/>'
    c += t(COLS_X[0] + PW * 0.47, y + PH - 6, "VÁCUO", 14, "#21e6ff", "middle", "bold") + hud(COLS_X[0], y, 118, "2º")
    out += quadro(COLS_X[0], y, c, "1", "Colado no vácuo (2 s)")
    # q2: lado a lado vistos de tras (a camera do jogador NAO corta: controle primeiro)
    c = ceu(COLS_X[1], y, PW, PH, "#05060c", "#1a1430", "a2")
    r, vx, vy = estrada(COLS_X[1], y, PW, PH, 0.40, 0.0)
    c += r + caminhao_tras(COLS_X[1] + PW * 0.30, y + PH - 40, 1.2, "#2b2f3a", rotulo="DAIGO")
    c += caminhao_tras(COLS_X[1] + PW * 0.64, y + PH - 4, 1.45, "#e9eef5", rotulo="VOCÊ")
    c += f'<line x1="{COLS_X[1] + PW * 0.30 + 72}" y1="{y + PH - 120}" x2="{COLS_X[1] + PW * 0.64 - 87}" y2="{y + PH - 120}" stroke="#f5cc5a" stroke-width="3"/>'
    c += t(COLS_X[1] + PW * 0.47, y + PH - 128, "0,32 m", 18, "#f5cc5a", "middle", "bold")
    c += linhas_velocidade(COLS_X[1], y, PW, PH, 22, 0.32)
    c += f'<rect x="{COLS_X[1]}" y="{y}" width="{PW}" height="{PH}" fill="none" stroke="#ffffff" stroke-width="10" opacity="0.10"/>'
    c += t(COLS_X[1] + PW / 2, y + 34, "WHOOSH", 22, "#ffffff", "middle", "bold") + hud(COLS_X[1], y, 121, "1º")
    out += quadro(COLS_X[1], y, c, "2", "Lado a lado, por centímetros (0,6 s de \"câmera lenta\" só no som)")
    # q3: volta a camera normal, rival no retrovisor
    c = ceu(COLS_X[2], y, PW, PH, "#05060c", "#1a1430", "a3")
    r, vx, vy = estrada(COLS_X[2], y, PW, PH, 0.42, 0.2)
    c += r + linhas_velocidade(COLS_X[2], y, PW, PH, 18, 0.3)
    c += f'<rect x="{COLS_X[2] + PW * 0.33}" y="{y + 12}" width="{PW * 0.34}" height="56" rx="6" fill="#0c0c14" stroke="#8a93a8"/>'
    c += f'<circle cx="{COLS_X[2] + PW * 0.45}" cy="{y + 46}" r="7" fill="#fff4c0"/><circle cx="{COLS_X[2] + PW * 0.55}" cy="{y + 46}" r="7" fill="#fff4c0"/>'
    c += t(COLS_X[2] + PW * 0.5, y + 84, "farol alto do Daigo no retrovisor", 14, "#ffb347", "middle")
    c += hud(COLS_X[2], y, 124, "1º", "")
    out += quadro(COLS_X[2], y, c, "3", "Câmera volta; ele já vem atrás (recuperar)")
    out += notas(COLS_X[0], y + PH + 30, ["Câmera: atrás normal; FOV +4° no vácuo.", "Som: motor do rival mais alto e abafado (vácuo).",
                                          "HUD inteiro; nada cobre a estrada."])
    out += notas(COLS_X[1], y + PH + 30, ["A câmera do jogador NÃO corta e a corrida NÃO desacelera (T-594).",
                                          "\"Câmera lenta\" = som esticado/grave 0,6 s + whoosh + Doppler + soco de FOV.",
                                          "Câmera lenta de verdade só no replay do resultado. Limite: 1 a cada 20 s.",
                                          "Reduzir efeitos: só o whoosh."])
    out += notas(COLS_X[2], y + PH + 30, ["Volta em 0,3 s para a câmera do jogador.", "O rival entra no modo RECUPERAR: farol alto,",
                                          "fala curta (\"Ainda não acabou!\"), procura o vácuo."])
    return out


def momento2(y):
    """Encostada e revanche."""
    out = t(70, y - 52, "MOMENTO 2 · Encostada e revanche (o rival cola, encosta de leve e tenta passar de volta)", 24, "#ffb347", peso="bold")
    c = ceu(COLS_X[0], y, PW, PH, "#2a2440", "#d88a5a", "b1")
    r, vx, vy = estrada(COLS_X[0], y, PW, PH, 0.45, 0.0, "#3a3640")
    c += r
    c += f'<rect x="{COLS_X[0] + PW * 0.30}" y="{y + 10}" width="{PW * 0.4}" height="70" rx="6" fill="#0c0c14" stroke="#8a93a8"/>'
    c += caminhao_tras(COLS_X[0] + PW * 0.5, y + 76, 0.45, "#ff2e88", "#fff4c0", "#ff2e88")
    c += t(COLS_X[0] + PW * 0.5, y + 98, "retrovisor: Reika Nakamura a 6 m, pisca à esquerda", 14, "#ff2e88", "middle", "bold")
    c += f'<rect x="{COLS_X[0] + PW / 2 - 70}" y="{y + PH - 52}" width="140" height="10" rx="5" fill="#ff2e88" opacity="0.7"/>'
    c += t(COLS_X[0] + PW / 2, y + PH - 58, "PRESSÃO", 13, "#ff2e88", "middle", "bold") + hud(COLS_X[0], y, 109, "1º")
    out += quadro(COLS_X[0], y, c, "4", "Ela cola atrás e liga o pisca (aviso legível)")
    c = ceu(COLS_X[1], y, PW, PH, "#2a2440", "#d88a5a", "b2")
    r, vx, vy = estrada(COLS_X[1], y, PW, PH, 0.45, 0.0, "#3a3640")
    c += r + caminhao_tras(COLS_X[1] + PW * 0.30, y + PH - 30, 1.15, "#ff2e88", rotulo="REIKA")
    for i in range(9):
        a = -0.9 + i * 0.22
        c += f'<line x1="{COLS_X[1] + PW * 0.47}" y1="{y + PH * 0.62}" x2="{COLS_X[1] + PW * 0.47 + math.cos(a) * 46}" y2="{y + PH * 0.62 + math.sin(a) * 46}" stroke="#ffd36a" stroke-width="3"/>'
    c += t(COLS_X[1] + PW * 0.62, y + PH * 0.5, "encostão leve", 18, "#ffd36a", peso="bold")
    c += t(COLS_X[1] + PW * 0.62, y + PH * 0.5 + 22, "(física normal: 0,9 m/s de lado)", 14, "#ffd36a")
    c += hud(COLS_X[1], y, 104, "1º")
    out += quadro(COLS_X[1], y, c, "5", "Encostada de lado: faísca, sacudida pequena")
    c = ceu(COLS_X[2], y, PW, PH, "#2a2440", "#d88a5a", "b3")
    r, vx, vy = estrada(COLS_X[2], y, PW, PH, 0.45, 0.0, "#3a3640")
    c += r + caminhao_tras(COLS_X[2] + PW * 0.36, y + PH * 0.86, 0.95, "#ff2e88", rotulo="REIKA passou")
    c += t(COLS_X[2] + PW / 2, y + 36, "ULTRAPASSADO · ela não some: 14 m", 15, "#ffffff", "middle", "bold")
    c += hud(COLS_X[2], y, 111, "2º")
    out += quadro(COLS_X[2], y, c, "6", "Ela passa; você tem a janela de vácuo para revidar")
    out += notas(COLS_X[0], y + PH + 30, ["Estado DEFENDER/ATACAR visível: pisca, farol, buzina.", "Indicador de pressão discreto (borda), some sozinho.",
                                          "Som: motor dela mais alto quando colada."])
    out += notas(COLS_X[1], y + PH + 30, ["Contato vem da colisão de hoje (sem colisão fabricada).", "Tremor de câmera proporcional ao impacto (teto 0,32 m;",
                                          "Reduzir tremor = x0,25). Vibração curta no celular.", "Carga sofre um pouco (regra atual de encostar)."])
    out += notas(COLS_X[2], y + PH + 30, ["Sem câmera lenta aqui (só no 'por centímetros').", "Fala de troca de posição (retake), legenda embaixo.",
                                          "O jogador pode revidar já: o vácuo aparece no HUD."])
    return out


def momento3(y):
    """Duelo de chefe na chuva com relampago e photo-finish."""
    out = t(70, y - 52, "MOMENTO 3 · Duelo de chefe na chuva: relâmpago ilumina o rival e chegada no photo-finish", 24, "#21e6ff", peso="bold")
    def chuva(x0, y0, n=60):
        s = ""
        for i in range(n):
            px = x0 + (i * 97) % PW
            py = y0 + (i * 53) % PH
            s += f'<line x1="{px}" y1="{py}" x2="{px - 6}" y2="{py + 18}" stroke="#9fc4ff" stroke-width="1.2" opacity="0.5"/>'
        return s
    c = ceu(COLS_X[0], y, PW, PH, "#cfe0ff", "#5a6a8a", "c1")
    c += f'<polyline points="{COLS_X[0] + 400},{y} {COLS_X[0] + 380},{y + 50} {COLS_X[0] + 410},{y + 60} {COLS_X[0] + 370},{y + 130}" fill="none" stroke="#ffffff" stroke-width="4"/>'
    r, vx, vy = estrada(COLS_X[0], y, PW, PH, 0.45, 0.1, "#2c3442")
    c += r + caminhao_tras(COLS_X[0] + PW * 0.58, y + PH * 0.86, 0.95, "#1d1d22", "#ff3b30", "#ff3030", "DAICHI (chefe)") + chuva(COLS_X[0], y)
    c += hud(COLS_X[0], y, 116, "2º")
    out += quadro(COLS_X[0], y, c, "7", "Relâmpago: o caminhão dele aparece inteiro (0,2 s)")
    c = ceu(COLS_X[1], y, PW, PH, "#0c1018", "#26324a", "c2")
    r, vx, vy = estrada(COLS_X[1], y, PW, PH, 0.45, -0.1, "#1e2430")
    c += r + caminhao_tras(COLS_X[1] + PW * 0.33, y + PH * 0.95, 1.05, "#1d1d22", "#ff3b30", "#ff3030", "DAICHI muda de postura")
    c += chuva(COLS_X[1], y, 80)
    c += t(COLS_X[1] + PW - 16, y + 60, "60% da corrida", 16, "#f5cc5a", "end", "bold")
    c += t(COLS_X[1] + PW - 16, y + 82, "\"Agora é sério.\"", 16, "#ffffff", "end")
    c += hud(COLS_X[1], y, 121, "2º")
    out += quadro(COLS_X[1], y, c, "8", "Segunda fase do chefe (regra em dados, aos ~60%)")
    c = f'<rect x="{COLS_X[2]}" y="{y}" width="{PW}" height="{PH}" fill="#0a0a10"/>'
    c += f'<rect x="{COLS_X[2] + PW * 0.55}" y="{y}" width="6" height="{PH}" fill="#ffffff"/>'
    c += caminhao_lado(COLS_X[2] + 30, y + PH * 0.55, 0.9, "#1d1d22", "#c8202f", "DAICHI", False)
    c += caminhao_lado(COLS_X[2] + 38, y + PH * 0.95, 0.9, "#e9eef5", "#d1303f", "VOCÊ", False)
    c += t(COLS_X[2] + PW * 0.55 + 12, y + 30, "FOTO DE CHEGADA", 18, "#f5cc5a", peso="bold")
    c += t(COLS_X[2] + PW * 0.55 + 12, y + 52, "+0,08 s", 18, "#ffffff", peso="bold")
    out += quadro(COLS_X[2], y, c, "9", "Photo-finish depois da linha (a corrida já acabou)")
    out += notas(COLS_X[0], y + PH + 30, ["Relâmpago de hoje (RainStorm) + luz breve no caminhão do chefe.", "Reduzir clarões: brilho suave, sem estrobo.",
                                          "Nada de tela branca: a estrada continua visível."])
    out += notas(COLS_X[1], y + PH + 30, ["A mudança de postura é REGRA EM DADOS (aprovada pelo Marco),", "registrada na telemetria. Mesma física.",
                                          "Som: música sobe um degrau (mix de tensão)."])
    out += notas(COLS_X[2], y + PH + 30, ["Só quando a diferença na linha é < 0,3 s.", "Imagem parada de 1,2 s DEPOIS do resultado fixado:",
                                          "não muda tempo nem posição (online: local)."])
    return out


def main():
    corpo = f'<rect width="{W}" height="{H}" fill="#14121c"/>'
    corpo += t(70, 50, "Storyboard T-601 · 3 momentos cinematográficos (proposta, só visual e local, desligáveis)", 30, "#f5cc5a", peso="bold")
    corpo += t(70, 80, "Rascunho de intenção, não é captura do jogo. Regras: nunca muda a simulação, o tempo nem o resultado; não esconde "
                       "rival, obstáculo nem HUD; respeita Reduzir efeitos/clarões/tremor.", 16, "#9aa3c0")
    corpo += momento1(190) + momento2(190 + 500) + momento3(190 + 1000)
    p = os.path.join(AQUI, "storyboard_t601.svg")
    with open(p, "w", encoding="utf-8") as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{corpo}</svg>')
    png(p, W, H)


if __name__ == "__main__":
    main()
