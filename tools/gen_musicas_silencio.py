#!/usr/bin/env python
"""T-370: arquivos de SILÊNCIO provisórios para as músicas das fases (game/assets/audio/music/fase_prov_<N>min.wav).

Uso (raiz do projeto, só biblioteca padrão):  python -I tools/gen_musicas_silencio.py
Quando o Marco tiver a música de uma fase, ele salva o arquivo dela em game/assets/audio/music/ (nome livre), troca o nome na linha da
fase em tools/musicas.csv e roda tools/recalibrar_tudo.sh: a duração é lida do arquivo e a pista é calibrada de novo.
WAV mono de 8 bits a 2.000 Hz (silêncio): 3:00, 4:00 e 5:00 exatos, ~1,4 MB no total.
"""
import os
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio", "music")
RATE = 2000


def main():
    os.makedirs(OUT, exist_ok=True)
    for minutes in (3, 4, 5):
        path = os.path.join(OUT, "fase_prov_%dmin.wav" % minutes)
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(1)
            w.setframerate(RATE)
            w.writeframes(bytes([128]) * (RATE * 60 * minutes))
        print("T370_MUSICA", os.path.relpath(path, ROOT), "%d s" % (minutes * 60))


if __name__ == "__main__":
    main()
