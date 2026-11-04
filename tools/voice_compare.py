#!/usr/bin/env python
"""T-292: compares the Voice Design previews (audio_src/voices/design/<voz>/*.wav, 24 kHz mono) by pitch, melody and
timbre, to check a new voice is distinct from the ones the game already has. No API call, no credits.

    python tools/voice_compare.py                         # every chosen.wav, nearest neighbour of each voice
    python tools/voice_compare.py --new boss_m50,cool_f30 # also the 3 previews of these voices vs the chosen ones

Numbers: F0 = median pitch (Hz); melodia = IQR of the pitch in semitones (low = monotone); aspereza = YIN
aperiodicity (higher = rougher/breathier); timbre = cosine distance of the mean MFCCs 1..12 after standardizing
across all files (0 = same colour, > ~0.5 = clearly different). It is a coarse check, not an ear: Marco decides.
Needs numpy (system Python, without -I).
"""
import argparse
import os
import sys
import wave

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from gen_voices import RAW, f0_stats  # noqa: E402


def read_wav(path):
    with wave.open(path, "rb") as w:
        rate = w.getframerate()
        pcm = w.readframes(w.getnframes())
    return pcm, rate


def mfcc_mean(pcm, rate, n_mels=40, n_coef=13):
    x = np.frombuffer(pcm, dtype="<i2").astype(np.float64) / 32768.0
    n, hop = 1024, 256
    win = np.hanning(n)
    frames = np.array([x[i:i + n] * win for i in range(0, len(x) - n, hop)])
    energy = np.sqrt(np.mean(frames ** 2, axis=1))
    frames = frames[energy > energy.max() * 0.1]             # voiced/loud frames only
    spec = np.abs(np.fft.rfft(frames, axis=1)) ** 2
    mel = lambda f: 2595.0 * np.log10(1.0 + f / 700.0)      # noqa: E731
    imel = lambda m: 700.0 * (10 ** (m / 2595.0) - 1.0)     # noqa: E731
    pts = imel(np.linspace(mel(60.0), mel(rate / 2 * 0.95), n_mels + 2))
    bins = np.floor((n + 1) * pts / rate).astype(int)
    fb = np.zeros((n_mels, spec.shape[1]))
    for m in range(1, n_mels + 1):
        a, b, c = bins[m - 1], bins[m], bins[m + 1]
        fb[m - 1, a:b] = (np.arange(a, b) - a) / max(b - a, 1)
        fb[m - 1, b:c] = (c - np.arange(b, c)) / max(c - b, 1)
    logmel = np.log(np.maximum(spec @ fb.T, 1e-10))
    k = np.arange(n_mels)
    dct = np.cos(np.pi / n_mels * (k[None, :] + 0.5) * np.arange(n_coef)[:, None])
    return (logmel @ dct.T).mean(axis=0)[1:]                 # drop c0 (loudness)


def describe(path):
    pcm, rate = read_wav(path)
    f0, ap, spread = f0_stats(pcm, rate)
    return {"f0": f0, "ap": ap, "spread": spread, "mfcc": mfcc_mean(pcm, rate)}


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--new", default="", help="vozes cujas 3 prévias entram na comparação")
    args = ap.parse_args()
    ddir = os.path.join(RAW, "design")
    items = {}
    for vid in sorted(os.listdir(ddir)):
        p = os.path.join(ddir, vid, "chosen.wav")
        if os.path.exists(p):
            items[vid] = describe(p)
    for vid in [v for v in args.new.split(",") if v]:
        for n in (1, 2, 3):
            p = os.path.join(ddir, vid, "preview_%d.wav" % n)
            if os.path.exists(p):
                items["%s#%d" % (vid, n)] = describe(p)
    names = list(items)
    m = np.array([items[k]["mfcc"] for k in names])
    z = (m - m.mean(axis=0)) / np.maximum(m.std(axis=0), 1e-9)
    zn = z / np.maximum(np.linalg.norm(z, axis=1, keepdims=True), 1e-9)
    dist = 1.0 - zn @ zn.T
    print("%-14s %6s %8s %9s   timbre mais parecido (distância)" % ("voz", "F0 Hz", "melodia", "aspereza"))
    for i, k in enumerate(names):
        others = [(dist[i, j], names[j]) for j in range(len(names))
                  if j != i and names[j].split("#")[0] != k.split("#")[0]]
        near = sorted(others)[:2]
        it = items[k]
        print("%-14s %6.0f %6.1f st %9.3f   %s" % (k, it["f0"], it["spread"], it["ap"],
                                                  ", ".join("%s %.2f" % (n, d) for d, n in near)))


if __name__ == "__main__":
    main()
