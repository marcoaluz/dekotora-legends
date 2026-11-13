# -*- coding: utf-8 -*-
"""T-380 etapa 0: INVENTÁRIO de docs/Personagens/ (músicas com duração lida do arquivo, vozes, imagens, o que falta).

Uso (raiz do projeto, Git Bash):  "$BLENDER" -b --factory-startup --python tools/inventario_personagens_t380.py
Roda dentro do Blender só para ler a duração dos MP3 (módulo `aud`, sem instalar nada). Grava
docs/INVENTARIO_PERSONAGENS_2026-11.md. Determinístico: mesma pasta, mesmo arquivo.
"""
import hashlib
import os

import aud

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "docs", "Personagens")
OUT = os.path.join(ROOT, "docs", "INVENTARIO_PERSONAGENS_2026-11.md")

# pasta -> (personagem, apelido esperado, músicas esperadas pela tabela da T-380)
EXPECTED = {
    "Daigo Tanaka - Primeiro Chefe": ["1 - 男の道 — Otoko no Michi.mp3", "2 - Lyrics — 鋼の魂.mp3"],
    "Reika Nakamura - Gotica": ["1 - 鬼火 — Onibi.mp3", "2 - 紅蓮の牙 — Guren no Kiba.mp3"],
    "Takeshi Mori - Gordinho": ["1 - 男の道 — Otoko no Michi.mp3", "2 - あの日のように.mp3"],
    "Ren Kurogane - Jovem": ["1 - 限界を超えてゆけ.mp3", "2 - 風を追い越して — Kaze o Oikoshite.mp3"],
    "Miyuki Kanzaki - Queixa": ["1 -「紅の恋路」(O caminho do amor carmesim).mp3", "2 -花よ、もう一度 — Hana yo, Mō Ichido.mp3"],
    "Renji Kuroda - Homem com terno": ["1 - 帰らぬ季節 — Kaeranu Kisetsu.mp3"],
    "Daichi Shirogane - Yakuza": ["1 - 黒い旅路 — Kuroi Tabiji.mp3"],
    "Mecanico": [],
}
EXPRESSIONS = ["", "_angry", "_lose", "_neutral", "_talk", "_win"]


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def duration(path):
    s = aud.Sound(path)
    rate = s.specs[0]
    return s.length / rate if rate else 0.0


def mmss(sec):
    s = int(round(sec))
    return "%d:%02d" % (s // 60, s % 60)


def main():
    lines = ["# Inventário de docs/Personagens (T-380, 2026-11)", "",
             "Gerado por `\"$BLENDER\" -b --factory-startup --python tools/inventario_personagens_t380.py` "
             "(duração lida de cada MP3 pelo módulo `aud` do Blender; não editar à mão).", "",
             "Música de VOZ = arquivo de voz de referência (não é música de fase). Retratos: base + 5 expressões "
             "(`_angry`, `_lose`, `_neutral`, `_talk`, `_win`).", ""]
    pend = []
    hashes = {}
    folders = sorted(d for d in os.listdir(SRC) if os.path.isdir(os.path.join(SRC, d)))
    for d in folders:
        p = os.path.join(SRC, d)
        files = sorted(os.listdir(p))
        mp3 = [f for f in files if f.lower().endswith(".mp3")]
        music = [f for f in mp3 if f[:1].isdigit()]
        voices = [f for f in mp3 if f not in music]
        pngs = [f for f in files if f.lower().endswith(".png")]
        lines.append("## %s" % d)
        lines.append("")
        lines.append("| Tipo | Arquivo | Duração (s) | m:ss | Bytes | md5 (8) |")
        lines.append("|---|---|---|---|---|---|")
        for f in music + voices:
            fp = os.path.join(p, f)
            dur = duration(fp)
            h = md5(fp)
            hashes.setdefault(h, []).append("%s/%s" % (d, f))
            lines.append("| %s | %s | %.2f | %s | %d | %s |" % ("música" if f in music else "voz", f, dur, mmss(dur),
                                                               os.path.getsize(fp), h[:8]))
        for f in pngs:
            lines.append("| imagem | %s | — | — | %d | — |" % (f, os.path.getsize(os.path.join(p, f))))
        lines.append("")
        miss = [m for m in EXPECTED.get(d, []) if m not in files]
        bases = sorted({f[:-4].rsplit("_", 1)[0] if any(f[:-4].endswith(e) for e in EXPRESSIONS if e) else f[:-4] for f in pngs})
        missing_expr = []
        for b in bases:
            for e in EXPRESSIONS:
                if (b + e + ".png") not in pngs:
                    missing_expr.append(b + e + ".png")
        falta = []
        if miss:
            falta.append("músicas da tabela: " + ", ".join(miss))
            pend.extend("%s/%s" % (d, m) for m in miss)
        if not voices:
            falta.append("arquivo de voz")
        if missing_expr:
            falta.append("expressões do retrato: " + ", ".join(missing_expr))
        lines.append("Falta: " + ("; ".join(falta) if falta else "nada") + ".")
        lines.append("")
    dup = [v for v in hashes.values() if len(v) > 1]
    lines.append("## Arquivos idênticos (mesmo md5)")
    lines.append("")
    if dup:
        for v in dup:
            lines.append("- " + " = ".join(v) + " (byte a byte iguais)")
    else:
        lines.append("- nenhum")
    lines.append("")
    lines.append("## Pendências")
    lines.append("")
    if pend:
        lines.extend("- falta o arquivo `%s`" % x for x in pend)
    else:
        lines.append("- Todos os arquivos de música da tabela da T-380 existem.")
    lines.append("- A música 1 do Daigo e a música 1 do Takeshi são o MESMO arquivo: a fase 3 usa esse arquivo como PROVISÓRIO "
                 "(decisão a confirmar pelo Marco).")
    lines.append("- Daigo Tanaka só tem o retrato base (`chefe1.png`); o jogo continua usando os retratos atuais dele "
                 "(`rival1*.png`, foto do 3D) até chegarem as expressões.")
    lines.append("")
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    print("INVENTARIO", OUT)


main()
