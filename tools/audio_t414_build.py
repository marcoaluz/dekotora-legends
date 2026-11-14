"""T-414: builds the pre-listening files (and the game files) from the ElevenLabs originals.
Everything is made of ElevenLabs sounds (docs/audio_t414/originais/*.mp3, decoded by tools/decode_npy_t414.py):
 - RACE START = a swell of diesel engines (base) + a metallic clang (and a low boom) laid on its peak.
 - RACE FINISH = a pass-by (base) + a low thump and the same chrome clang laid at FINISH_HIT_S (the truck abeam of the camera).
 - SIGNATURE = the generated piece itself, only normalised and faded.
Processing: 44.1 kHz -> 48 kHz (FFT resample), high-pass 22 Hz, layers mixed with fixed gains, 8 ms fade in, cosine fade out,
loudness of the SFX matched on the loudest 0.5 s, peak <= -1 dBFS (no limiter, no compressor: only gain), 24-bit stereo WAV.
    python -P tools/audio_t414_build.py [OUT_DIR]
"""
import json
import os
import sys
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEC = os.path.join(ROOT, "docs", "audio_t414", "_dec")
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "audio_t414", "wav")
SR = 48000
FINISH_HIT_S = 1.27            # RaceCinema.finish_abeam_s(): the truck crosses the screen (seconds after the line)
PEAK_DB = -1.0
TARGET_DB = -8.5            # loudest 0.5 s of every SFX (start and finish match)

# name -> (kind, base, [(layer, gain_dB, where)]) where = "peak" (peak of the smoothed base) or seconds
RECIPES = {
    "start_A": ("start", "start_9", [("clang_1", -4.0, "peak"), ("thump_1", -9.0, "peak")]),
    "start_B": ("start", "start_4", [("clang_2", -5.0, "peak"), ("clang_1", -11.0, "peak")]),
    "start_C": ("start", "start_10", [("clang_3", -7.0, "peak"), ("clang_1", -6.0, "peak")]),
    "finish_A": ("finish", "finish_5", [("thump_1", -5.0, FINISH_HIT_S), ("clang_1", -9.0, FINISH_HIT_S)]),
    "finish_B": ("finish", "finish_6", [("thump_2", -5.0, FINISH_HIT_S), ("clang_1", -9.0, FINISH_HIT_S)]),
    "finish_C": ("finish", "finish_1", [("thump_1", -6.0, FINISH_HIT_S), ("clang_1", -8.0, FINISH_HIT_S)]),
    "sig_A": ("sig", "sig_2", []),
    "sig_B": ("sig", "sig_4", []),
    "sig_C": ("sig", "sig_3", []),
}


def load(name):
    x = np.load(os.path.join(DEC, name + ".npy")).astype(np.float64)
    sr = int(open(os.path.join(DEC, name + ".sr.txt")).read())
    if x.shape[1] == 1:
        x = np.repeat(x, 2, axis=1)
    return x, sr


def resample(x, sr, new):
    if sr == new:
        return x
    n = x.shape[0]
    m = int(round(n * new / sr))
    out = np.zeros((m, x.shape[1]))
    for c in range(x.shape[1]):
        X = np.fft.rfft(x[:, c])
        Y = np.zeros(m // 2 + 1, dtype=complex)
        k = min(len(X), len(Y))
        Y[:k] = X[:k]
        out[:, c] = np.fft.irfft(Y, n=m) * (m / n)
    return out


def highpass(x, sr, fc=22.0):
    n = x.shape[0]
    f = np.fft.rfftfreq(n, 1 / sr)
    g = np.clip((f - fc * 0.5) / (fc * 0.5), 0, 1)
    g = 0.5 - 0.5 * np.cos(np.pi * g)
    out = np.zeros_like(x)
    for c in range(x.shape[1]):
        out[:, c] = np.fft.irfft(np.fft.rfft(x[:, c]) * g, n=n)
    return out


def peak_norm(x, db=-1.0):
    return x * (10 ** (db / 20) / np.abs(x).max())


def smooth_peak_time(x, sr, win=0.15):
    m = np.abs(x).mean(axis=1)
    k = int(sr * win)
    c = np.concatenate([[0.0], np.cumsum(m ** 2)])
    e = (c[k:] - c[:-k]) / k
    return (float(np.argmax(e)) + k / 2) / sr


def prep(name):
    x, sr = load(name)
    x = highpass(resample(x, sr, SR), SR)
    return peak_norm(x)


def fades(x, fin=0.008, fout=0.15):
    n = x.shape[0]
    a, b = int(fin * SR), int(fout * SR)
    x = x.copy()
    x[:a] *= (0.5 - 0.5 * np.cos(np.pi * np.arange(a) / a))[:, None]
    x[n - b:] *= (0.5 + 0.5 * np.cos(np.pi * np.arange(b) / b))[:, None]
    return x


def build(name):
    kind, base, layers = RECIPES[name]
    mix = prep(base)
    info = {"base": base, "layers": []}
    pk = smooth_peak_time(mix, SR)
    for lay, gain, where in layers:
        t = pk if where == "peak" else float(where)
        y = prep(lay) * 10 ** (gain / 20)
        a = int(round(t * SR))
        if a + y.shape[0] > mix.shape[0]:
            mix = np.vstack([mix, np.zeros((a + y.shape[0] - mix.shape[0], 2))])
        mix[a:a + y.shape[0]] += y
        info["layers"].append([lay, gain, round(t, 3)])
    info["base_peak_s"] = round(pk, 3)
    mix = fades(mix, 0.008, 0.6 if kind == "sig" else 0.12)
    return kind, mix, info


def loud_window(x, sec=0.5):
    m = (x ** 2).mean(axis=1)
    k = int(SR * sec)
    c = np.concatenate([[0.0], np.cumsum(m)])
    e = (c[k:] - c[:-k]) / k
    return 10 * np.log10(e.max() + 1e-12)


def limit(x, thr_db=PEAK_DB, look=0.003, rel=0.08):
    """Transparent look-ahead peak limiter (only acts on the clang spikes). Returns (y, max gain reduction dB)."""
    thr = 10 ** (thr_db / 20)
    n = x.shape[0]
    need = np.minimum(1.0, thr / (np.abs(x).max(axis=1) + 1e-12))
    k = max(2, int(look * SR))
    pad = np.concatenate([need, np.ones(k)])
    win = np.lib.stride_tricks.sliding_window_view(pad, k).min(axis=1)[:n]     # min over the next k samples
    g = np.ones(n)
    a = np.exp(-1.0 / (rel * SR))
    cur = 1.0
    for i in range(n):                  # instant attack (already looked ahead), exponential release
        t = win[i]
        cur = t if t < cur else a * cur + (1 - a) * t
        g[i] = cur
    c = np.concatenate([[0.0], np.cumsum(g)])
    h = k // 2 * 2 + 1
    gs = np.convolve(np.pad(g, (h // 2, h // 2), mode="edge"), np.ones(h) / h, mode="valid")
    gs = np.minimum(g, gs) if False else gs
    y = x * gs[:, None]
    over = np.abs(y).max()
    if over > thr:
        y *= thr / over
    return y, float(-20 * np.log10(gs.min()))


def write_wav24(path, x):
    pcm = np.clip(np.round(x * 8388607.0), -8388608, 8388607).astype(np.int32)
    raw = pcm.astype("<i4").view(np.uint8).reshape(-1, 4)[:, :3].tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(x.shape[1])
        w.setsampwidth(3)
        w.setframerate(SR)
        w.writeframes(raw)


def main():
    os.makedirs(OUT, exist_ok=True)
    built = {n: build(n) for n in RECIPES}
    sfx = [n for n, v in built.items() if v[0] != "sig"]
    target = TARGET_DB
    meta = {}
    for n, (kind, mix, info) in built.items():
        if kind == "sig":
            g = 10 ** (PEAK_DB / 20) / np.abs(mix).max()
        else:
            g = 10 ** ((target - loud_window(mix)) / 20)
        mix = mix * g
        if kind != "sig":
            mix, gr = limit(mix)
            info["limiter_max_reduction_db"] = round(gr, 2)
        info["gain_applied_db"] = round(20 * np.log10(g), 2)
        info["peak_db"] = round(20 * np.log10(np.abs(mix).max()), 2)
        info["loud500_db"] = round(loud_window(mix), 2)
        info["dur_s"] = round(mix.shape[0] / SR, 3)
        write_wav24(os.path.join(OUT, n + ".wav"), mix)
        meta[n] = info
        print(n, info)
    json.dump(meta, open(os.path.join(OUT, "build.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
