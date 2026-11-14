"""T-414: independent check of the T-404 engine loops (el_*) against the default (syn_*) and the real recordings (rec_*),
plus the antes_* / novo_* demos of docs/audio_t404/. Writes docs/audio_t404/comparacao.txt.

Why: tools/el_engine_t404.py measures the low line only inside +-12% of the target, so it confirms its own tuning.
Here, per loop, the normalized autocorrelation at the firing period (best of T and 2T, +-3%; 1 = periodic at the
firing rate, 0 = unrelated):
  grave  = signal low-passed 20-400 Hz (is the bass tied to the RPM?)
  batida = envelope of the 300 Hz-3 kHz band (do the combustion knocks pulse at the firing rate?)
Demos: level, brightness (spectral centroid) and octave-band shape per part of the 26 s script.

    python -P tools/audio_t414_compare.py
Needs audio_src/engine_t404/ogg_decoded/ (made by tools/el_engine_t404.py --measure).
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402

ROOT = os.path.dirname(HERE)
DEC = os.path.join(ROOT, "audio_src", "engine_t404", "ogg_decoded")
ENG = os.path.join(ROOT, "game", "assets", "audio", "engines")
DOC = os.path.join(ROOT, "docs", "audio_t404")
CYL = {"i6": 6, "i6t": 6, "v8": 8, "i4": 4}
POINTS = [700, 1000, 1400, 1900, 2500]
DEMOS = ["6cil_padrao", "6cil_reto", "6cil_chamines", "6cil_cromado", "6cil_cabine", "6cil_prep_reto",
         "v8_chamines_jake", "leve_canter"]
SEG = [("lenta", 0.3, 2.4), ("acelera", 3.0, 15.0), ("solta", 15.8, 19.0)]
BANDS = [(31, 125), (125, 500), (500, 2000), (2000, 8000)]


def band(x, sr, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / sr)
    X[(f < lo) | (f > hi)] = 0
    return np.fft.irfft(X, n=len(x))


def ac_at(y, sr, period):
    y = y - y.mean()
    n = len(y)
    best = -1.0
    for lag in range(int(period * 0.97 * sr), int(period * 1.03 * sr) + 1):
        a, b = y[:n - lag], y[lag:]
        best = max(best, float(np.dot(a, b) / np.sqrt(np.dot(a, a) * np.dot(b, b) + 1e-20)))
    return best


def periodicity(x, sr, fire):
    x = x - x.mean()
    if sr > 16000:
        k = int(sr // 16000)
        x = band(x, sr, 0, 7000)[::k]
        sr = sr / k
    low = band(x, sr, 20, 400)
    env = band(np.abs(band(x, sr, 300, 3000)), sr, 0, 400)
    t = 1.0 / fire
    return max(ac_at(low, sr, t), ac_at(low, sr, 2 * t)), max(ac_at(env, sr, t), ac_at(env, sr, 2 * t))


def rms_db(x):
    return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12)


def spectrum(x, sr):
    X = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2
    return np.fft.rfftfreq(len(x), 1 / sr), X


def centroid(x, sr):
    f, X = spectrum(x, sr)
    m = (f > 30) & (f < 10000)
    return float((f[m] * X[m]).sum() / X[m].sum())


def band_shape(x, sr):
    f, X = spectrum(x, sr)
    tot = X[(f > 31) & (f < 8000)].sum()
    return [10 * np.log10(X[(f >= a) & (f < b)].sum() / tot) for a, b in BANDS]


def main():
    out = ["T-414: comparacao independente dos loops novos (el) x padrao (syn) x gravacao real (rec)",
           "periodicidade no periodo das explosoes: 1 = preso ao giro, 0 = sem relacao", ""]
    rows = {}
    for v in CYL:
        for k in ["on", "off"]:
            for p in POINTS:
                fire = p * CYL[v] / 120.0
                cells = []
                for src, path in [("el", os.path.join(DEC, "el_%s_%s_%d.wav" % (v, k, p))),
                                  ("syn", os.path.join(ENG, "syn_%s_%s_%d.wav" % (v, k, p))),
                                  ("rec", os.path.join(ENG, "rec_%s_%s_%d.wav" % (v, k, p)))]:
                    if os.path.exists(path):
                        x, sr = ap.read_wav(path)
                        g = periodicity(x, sr, fire)
                    else:
                        g = (float("nan"), float("nan"))
                    rows.setdefault((v, k, src), []).append(g)
                    cells.append("%s grave %5.2f batida %5.2f" % (src, g[0], g[1]))
                out.append("%-4s %-3s %4d  %s" % (v, k, p, " | ".join(cells)))
    out.append("")
    out.append("MEDIA POR MOTOR (grave / batida)")
    for v in CYL:
        for k in ["on", "off"]:
            parts = []
            for src in ["el", "syn", "rec"]:
                a = np.array(rows[(v, k, src)])
                parts.append("%s %5.2f / %5.2f" % (src, np.nanmean(a[:, 0]), np.nanmean(a[:, 1])) if not np.all(np.isnan(a))
                             else "%s   (nao existe)" % src)
            out.append("%-4s %-3s  %s" % (v, k, "   ".join(parts)))
    out.append("")
    out.append("DEMOS antes (loops) x novo (el): RMS dB, brilho Hz, bandas 31-125/125-500/500-2k/2k-8k (novo - antes, dB)")
    for n in DEMOS:
        pa, pb = os.path.join(DOC, "antes_%s.wav" % n), os.path.join(DOC, "novo_%s.wav" % n)
        if not (os.path.exists(pa) and os.path.exists(pb)):
            out.append("%-18s (falta arquivo)" % n)
            continue
        a, sr = ap.read_wav(pa)
        b, _ = ap.read_wav(pb)
        for s, t0, t1 in SEG:
            xa, xb = a[int(t0 * sr):int(t1 * sr)], b[int(t0 * sr):int(t1 * sr)]
            out.append("%-18s %-8s RMS %6.1f / %6.1f   brilho %5.0f / %5.0f   bandas %s" % (
                n, s, rms_db(xa), rms_db(xb), centroid(xa, sr), centroid(xb, sr),
                " ".join("%+5.1f" % (q - p) for p, q in zip(band_shape(xa, sr), band_shape(xb, sr)))))
    with open(os.path.join(DOC, "comparacao.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()
