# -*- coding: utf-8 -*-
"""T-380: copia as músicas das fases de docs/Personagens/ para game/assets/audio/music/, convertidas para .ogg (Vorbis).

Uso (raiz do projeto, Git Bash):  "$BLENDER" -b --factory-startup --python tools/converter_musicas_t380.py [-- --force]
Lê tools/musicas.csv (fase, pasta_origem, arquivo_original, arquivo_final, ...). T-513: linhas rNN = rotas de frete (origem
docs/<pasta_origem>/ = docs/Fretes/, final "frete/frete_NN.ogg" dentro de game/assets/audio/music/). Roda dentro do Blender só pelo módulo `aud`
(ffmpeg embutido: lê MP3 e grava OGG Vorbis, sem instalar nada). Pula o arquivo final que já existe e é mais novo que a origem
(`--force` converte tudo de novo). A duração NÃO é escrita aqui: o Godot lê do .ogg (AudioStream.get_length()) e o
tools_dev/calibrar_pista.gd grava a coluna duracao_s. Depois rode `bash tools/recalibrar_tudo.sh`.
"""
import csv
import os
import sys

import aud

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(ROOT, "tools", "musicas.csv")
SRC = os.path.join(ROOT, "docs", "Personagens")
DST = os.path.join(ROOT, "game", "assets", "audio", "music")
BITRATE = 128000          # 128 kbps Vorbis: ~3,7 MB por 4 min (o APK leva as 12)


def main():
    force = "--force" in sys.argv
    with open(CSV_PATH, encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    bad = 0
    for row in rows:
        sid = row["fase"].strip()
        src = os.path.join(SRC, row["pasta_origem"], row["arquivo_original"])
        if sid.startswith("r"):                       # T-513: rotas de frete (r01..): origem em docs/Fretes/, final em music/frete/
            src = os.path.join(ROOT, "docs", row["pasta_origem"], row["arquivo_original"])
        dst = os.path.join(DST, row["arquivo_final"])
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if not os.path.exists(src):
            print("MUSICA %s: FALTA a origem %s" % (sid, src))
            bad += 1
            continue
        if not force and os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src):
            print("MUSICA %s: já convertida (%s)" % (sid, row["arquivo_final"]))
            continue
        snd = aud.Sound(src)
        rate = int(snd.specs[0]) or 48000
        snd.write(dst, rate=rate, channels=aud.CHANNELS_STEREO, format=aud.FORMAT_FLOAT32, container=aud.CONTAINER_OGG,
                  codec=aud.CODEC_VORBIS, bitrate=BITRATE)
        out = aud.Sound(dst)
        print("MUSICA %s: %s -> %s (%.2f s origem, %.2f s final, %d Hz, %.1f MB)" % (
            sid, row["arquivo_original"], row["arquivo_final"], snd.length / rate, out.length / out.specs[0], rate,
            os.path.getsize(dst) / 1e6))
    print("MUSICA fim: %d linha(s), %d com problema" % (len(rows), bad))


main()
