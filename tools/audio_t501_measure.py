"""T-501: medidas dos WAVs de amostra de cada cabine (docs/audio_t501/*.wav, tools/render_t501_audio.sh).

Uso (raiz do projeto):  "$BLENDER" -b -P tools/audio_t501_measure.py   (numpy do Python do Blender)
Grava docs/audio_t501/medidas.txt. Para cada arquivo, nos trechos do roteiro (lenta 0,5-2,4 s; acelerando 3-15 s;
soltando 15,6-19 s): volume (RMS dBFS), "centro" do som (centroide, Hz), parte grave (< 200 Hz) e parte brilhante
(> 2 kHz) da energia, e a diferença para o som de antes do mesmo caminhão (antes_6cil / antes_leve).
"""
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, "docs", "audio_t501")
FILES = ["antes_6cil", "cab_chata", "cab_jac", "cab_curta", "cab_americana", "cab_flat_wide", "cab_flat_quad",
         "antes_leve", "cab_canter"]
SEGS = [("lenta", 0.5, 2.4), ("acelerando", 3.0, 15.0), ("soltando", 15.6, 19.0)]


def load(path):
    with wave.open(path, "rb") as w:
        sr = w.getframerate()
        x = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0
    return x, sr


def stats(x, sr):
    rms = 10 * np.log10(np.mean(x * x) + 1e-12)
    n = 4096
    hops = range(0, max(len(x) - n, 1), n // 2)
    win = np.hanning(n)
    acc = np.zeros(n // 2 + 1)
    for h in hops:
        seg = x[h:h + n]
        if len(seg) < n:
            break
        acc += np.abs(np.fft.rfft(seg * win)) ** 2
    f = np.fft.rfftfreq(n, 1.0 / sr)
    tot = acc.sum() + 1e-12
    cen = float((f * acc).sum() / tot)
    low = float(acc[f < 200].sum() / tot)
    high = float(acc[f > 2000].sum() / tot)
    return rms, cen, low, high


def main():
    lines = ["T-501: medidas das amostras por cabine (som real do jogo, modo el, 6 cil. turbina simples escape padrao;",
             "Canter = motor leve sem turbo). Refazer: \"$BLENDER\" -b -P tools/audio_t501_measure.py", "",
             "%-14s %-11s %8s %8s %8s %8s   %s" % ("arquivo", "trecho", "RMS dB", "centro", "grave%", "brilho%", "dif. p/ antes")]
    res = {}
    for name in FILES:
        p = os.path.join(DIR, name + ".wav")
        if not os.path.exists(p):
            lines.append("%-14s (falta o arquivo)" % name)
            continue
        x, sr = load(p)
        for seg, a, b in SEGS:
            res[(name, seg)] = stats(x[int(a * sr):int(b * sr)], sr)
    for name in FILES:
        ref = "antes_leve" if name in ("antes_leve", "cab_canter") else "antes_6cil"
        for seg, _a, _b in SEGS:
            if (name, seg) not in res:
                continue
            r, c, lo, hi = res[(name, seg)]
            diff = ""
            if name != ref and (ref, seg) in res:
                r0, c0, lo0, hi0 = res[(ref, seg)]
                diff = "%+5.1f dB  centro %+5d Hz  grave %+5.1f  brilho %+5.1f" % (r - r0, c - c0, 100 * (lo - lo0), 100 * (hi - hi0))
            lines.append("%-14s %-11s %8.1f %8d %8.1f %8.1f   %s" % (name, seg, r, c, 100 * lo, 100 * hi, diff))
        lines.append("")
    out = os.path.join(DIR, "medidas.txt")
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


main()
