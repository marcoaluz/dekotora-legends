"""T-347: measures the before x after recordings of docs/audio_t347 (same 26 s DRIVE script for every exhaust).

    python -P tools/audio_t347_compare.py [PASTA]      -> prints the table and writes PASTA/analise.txt

Phases of the script (tools/render_t347_audio.sh / AudioDriveDemo): idle 0-2.5 s, full throttle with upshifts
2.5-15.5 s, lifted (overrun) 15.5-19.5 s, braking to a stop and idle 19.5-26 s.
Per file: loudness (RMS dBFS) per phase, energy per band while accelerating (62-125 Hz hum, 125-500 Hz body,
500 Hz-2 kHz growl, 2-8 kHz rasp/air), brightness (spectral centroid), how much the sound opens from idle to full
throttle (centroid accel / idle), and the overrun crackle (sharp transients per second after lifting).
Then: how different the exhausts are FROM EACH OTHER (mean distance between their band profiles, dB) before and after.
numpy only.
"""
import itertools
import os
import sys
import wave

import numpy as np

PHASES = {"lenta": (0.3, 2.4), "acelera": (3.0, 15.4), "solta": (15.6, 19.4), "chegada": (19.6, 26.0)}
BANDS = [(62, 125), (125, 500), (500, 2000), (2000, 8000)]
BAND_NAMES = ["62-125", "125-500", "0.5-2k", "2-8k"]


def read(path):
    with wave.open(path, "rb") as w:
        sr = w.getframerate()
        x = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0
    return x, sr


def seg(x, sr, a, b):
    return x[int(a * sr):int(b * sr)]


def rms_db(x):
    return 20 * np.log10(max(1e-9, float(np.sqrt(np.mean(x ** 2)))))


def spectrum(x, sr, n=4096):
    hop = n // 2
    win = np.hanning(n)
    acc = np.zeros(n // 2 + 1)
    k = 0
    for i in range(0, max(1, len(x) - n), hop):
        acc += np.abs(np.fft.rfft(x[i:i + n] * win)) ** 2
        k += 1
    return np.fft.rfftfreq(n, 1.0 / sr), acc / max(k, 1)


def bands_db(f, p):
    tot = float(np.sum(p[(f >= 40) & (f <= 10000)])) + 1e-12
    return [10 * np.log10(float(np.sum(p[(f >= a) & (f < b)])) / tot + 1e-12) for a, b in BANDS]


def centroid(f, p):
    m = (f >= 40) & (f <= 10000)
    return float(np.sum(f[m] * p[m]) / (np.sum(p[m]) + 1e-12))


def crackle(x, sr):
    """Sharp transients per second: high-passed envelope jumps well above its running median."""
    d = np.diff(x, prepend=x[0])
    e = np.abs(d)
    w = int(0.004 * sr)
    env = np.convolve(e, np.ones(w) / w, mode="same")
    med = np.median(env) + 1e-9
    hits = env > 6.0 * med
    starts = np.flatnonzero(hits[1:] & ~hits[:-1])
    if len(starts) == 0:
        return 0.0
    keep = [starts[0]]
    for s in starts[1:]:
        if s - keep[-1] > int(0.05 * sr):
            keep.append(s)
    return len(keep) / (len(x) / sr)


def measure(path):
    x, sr = read(path)
    out = {}
    for k, (a, b) in PHASES.items():
        out["rms_" + k] = rms_db(seg(x, sr, a, b))
    f, p = spectrum(seg(x, sr, *PHASES["acelera"]), sr)
    fi, pi = spectrum(seg(x, sr, *PHASES["lenta"]), sr)
    out["bands"] = bands_db(f, p)
    out["brilho"] = centroid(f, p)
    out["abre"] = centroid(f, p) / max(centroid(fi, pi), 1.0)
    out["estalos_s"] = crackle(seg(x, sr, *PHASES["solta"]), sr)
    return out


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else "docs/audio_t347"
    files = sorted(f for f in os.listdir(folder) if f.endswith(".wav"))
    res = {f[:-4]: measure(os.path.join(folder, f)) for f in files}
    lines = ["T-347 - medidas (python -P tools/audio_t347_compare.py %s)" % folder, "",
             "%-28s %6s %6s %6s %6s | %7s %7s %7s %7s | %6s %5s %6s" % (
                 "arquivo", "lenta", "acel.", "solta", "cheg.", *BAND_NAMES, "brilho", "abre", "estal/s")]
    for name, m in res.items():
        lines.append("%-28s %6.1f %6.1f %6.1f %6.1f | %7.1f %7.1f %7.1f %7.1f | %6.0f %5.2f %6.1f" % (
            name, m["rms_lenta"], m["rms_acelera"], m["rms_solta"], m["rms_chegada"], *m["bands"], m["brilho"],
            m["abre"], m["estalos_s"]))
    lines += ["", "RMS em dBFS por fase; bandas = parte da energia acelerando (dB, 0 = toda); brilho = centroide (Hz)",
              "acelerando; abre = brilho acelerando / brilho na lenta; estal/s = transientes secos por segundo depois de soltar.", ""]

    def spread(names):
        names = [n for n in names if n in res]
        if len(names) < 2:
            return None
        d = []
        for a, b in itertools.combinations(names, 2):
            va = np.array(res[a]["bands"] + [10 * np.log10(res[a]["brilho"])])
            vb = np.array(res[b]["bands"] + [10 * np.log10(res[b]["brilho"])])
            d.append(float(np.mean(np.abs(va - vb))))
        return float(np.mean(d)), len(names)

    mech = ["padrao", "reto", "chamines", "cromado"]
    before = spread(["antes_" + n for n in mech])
    after = spread(["depois_" + n for n in mech])
    tall = spread(["depois_padrao"] + ["depois_alto_" + n for n in ["cromados", "j_ambar", "neon_duplo", "lateral_tripla"]])
    tall_before = spread(["antes_padrao"])
    lines.append("Diferenca media entre os escapes (bandas + brilho, dB; maior = soam mais diferentes um do outro):")
    if before:
        lines.append("  4 escapes mecanicos ANTES : %.2f dB" % before[0])
    if after:
        lines.append("  4 escapes mecanicos DEPOIS: %.2f dB" % after[0])
    if tall:
        lines.append("  padrao + 4 escapamentos altos DEPOIS: %.2f dB (ANTES os altos eram so visuais: 0 dB, todos = antes_padrao)" % tall[0])
    del tall_before
    txt = "\n".join(lines) + "\n"
    print(txt)
    with open(os.path.join(folder, "analise.txt"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(txt)


if __name__ == "__main__":
    main()
