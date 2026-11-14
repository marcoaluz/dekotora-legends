"""T-414: objective metrics of the candidates (numpy only; input = .npy decoded by tools/decode_npy_t414.py).
    python -P tools/audio_t414_metrics.py DIR_NPY [name ...]  -> prints a table and writes DIR_NPY/metrics.json
Per file: duration, sample rate, channels, peak/RMS (dBFS), clipping, leading/trailing silence, noise floor,
tail (s from the loudest point to -30 dB), time of the loudest 50 ms, loudness ramp (RMS last/first third),
octave-band shares, spectral centroid, stereo correlation, transient peak (crest of the 10 ms envelope),
number of onsets, ending abruptness (RMS of the last 50 ms vs peak)."""
import glob
import json
import os
import sys

import numpy as np

BANDS = [(20, 150), (150, 600), (600, 2500), (2500, 8000), (8000, 20000)]


def db(x):
    return 20.0 * np.log10(max(float(x), 1e-9))


def env(x, sr, win=0.05):
    n = int(sr * win)
    m = len(x) // n
    return np.sqrt((x[:m * n].reshape(m, n) ** 2).mean(axis=1)), win


def analyse(x, sr):
    mono = x.mean(axis=1)
    n = len(mono)
    out = {"dur": round(n / sr, 3), "sr": sr, "ch": x.shape[1]}
    peak = float(np.abs(x).max())
    out["peak_db"] = round(db(peak), 2)
    out["rms_db"] = round(db(np.sqrt((mono ** 2).mean())), 2)
    out["clip"] = int((np.abs(x) >= 0.999).sum())
    e, w = env(mono, sr)
    top = e.max()
    thr = top * 10 ** (-50 / 20)
    on = np.nonzero(e > thr)[0]
    out["lead_s"] = round(on[0] * w, 3) if len(on) else 0
    out["trail_s"] = round((len(e) - 1 - on[-1]) * w, 3) if len(on) else 0
    srt = np.sort(e)
    out["floor_db"] = round(db(srt[: max(1, len(srt) // 10)].mean()), 1)
    out["peak_at_s"] = round(float(np.argmax(e) * w + w / 2), 2)
    pk = int(np.argmax(e))
    after = np.nonzero(e[pk:] < top * 10 ** (-30 / 20))[0]
    out["tail_s"] = round(float(after[0] * w) if len(after) else (len(e) - pk) * w, 2)
    th = len(e) // 3
    out["ramp_db"] = round(db(e[-th:].mean()) - db(e[:th].mean()), 1)
    out["end_db"] = round(db(e[-1]) - db(top), 1)
    sp = np.abs(np.fft.rfft(mono * np.hanning(n))) ** 2
    f = np.fft.rfftfreq(n, 1 / sr)
    tot = sp.sum() + 1e-12
    out["bands"] = [round(float(sp[(f >= lo) & (f < hi)].sum() / tot) * 100, 1) for lo, hi in BANDS]
    out["centroid"] = int((sp * f).sum() / tot)
    if x.shape[1] == 2 and x[:, 0].std() > 1e-6 and x[:, 1].std() > 1e-6:
        out["lr_corr"] = round(float(np.corrcoef(x[:, 0], x[:, 1])[0, 1]), 2)
    e10, w10 = env(mono, sr, 0.01)
    out["crest10"] = round(db(e10.max()) - db(np.sqrt((e10 ** 2).mean())), 1)
    d = np.diff(e10)
    ons = np.nonzero((d[1:] > 0) & (d[:-1] <= 0) & (e10[2:] > e10.max() * 0.35))[0]
    out["strong_peaks"] = int(len(ons))
    # time of the sharpest transient in the 600 Hz-8 kHz band (the metallic hit) and its sharpness (dB jump in 20 ms)
    X = np.fft.rfft(mono)
    fr = np.fft.rfftfreq(n, 1 / sr)
    X[(fr < 600) | (fr > 8000)] = 0
    hb = np.fft.irfft(X, n=n)
    e5, w5 = env(hb, sr, 0.01)
    le = 20 * np.log10(e5 + 1e-7)
    jump = le[2:] - le[:-2]
    k = int(np.argmax(jump))
    out["hit_at"] = round((k + 2) * w5, 2)
    out["hit_jump_db"] = round(float(jump[k]), 1)
    out["mid_share"] = round(sum(out["bands"][1:4]), 1)
    # groove: strength of the periodicity of the onset envelope between 1.5 and 5 Hz
    on = np.maximum(np.diff(e10), 0)
    on = on - on.mean()
    ac = np.correlate(on, on, "full")[len(on) - 1:]
    ac = ac / (ac[0] + 1e-12)
    lo, hi = int(0.2 / 0.01), int(0.67 / 0.01)
    if hi < len(ac):
        j = lo + int(np.argmax(ac[lo:hi]))
        out["groove"] = round(float(ac[j]), 2)
        out["bpm"] = round(60.0 / (j * 0.01), 0)
    return out


def main():
    d = sys.argv[1]
    names = sys.argv[2:] or [os.path.splitext(os.path.basename(p))[0] for p in sorted(glob.glob(os.path.join(d, "*.npy")))]
    res = {}
    for n in names:
        x = np.load(os.path.join(d, n + ".npy")).astype(np.float64)
        sr = int(open(os.path.join(d, n + ".sr.txt")).read())
        res[n] = analyse(x, sr)
        r = res[n]
        print("%-12s %5.2fs %dHz ch%d pk%6.1f rms%6.1f clip%d lead%.2f trail%.2f floor%6.1f pkAt%.2f tail%.2f ramp%+5.1f end%+5.1f cent%5d crest%4.1f bands%s corr%s hit%.2f jump%.0f mid%.0f groove%s bpm%s" % (
            n, r["dur"], r["sr"], r["ch"], r["peak_db"], r["rms_db"], r["clip"], r["lead_s"], r["trail_s"], r["floor_db"],
            r["peak_at_s"], r["tail_s"], r["ramp_db"], r["end_db"], r["centroid"], r["crest10"], r["bands"], r.get("lr_corr", "-"), r["hit_at"], r["hit_jump_db"], r["mid_share"], r.get("groove", "-"), r.get("bpm", "-")))
    json.dump(res, open(os.path.join(d, "metrics.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
