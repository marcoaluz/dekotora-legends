"""T-277: post-process ElevenLabs voice takes inside Blender (audaspace has ffmpeg + numpy; no ffmpeg on the PC).
    blender -b --factory-startup -P tools/voice_post.py -- JOBS.json RESULT.json
JOBS.json = [{"src": "take.mp3", "dst": "take.ogg"}, ...]. Each take is decoded, mixed to mono, the silence at the
start/end is cut (10 ms RMS frames below -42 dB of the peak frame), 25 ms kept before / 70 ms after, short fades,
pauses inside the line over 0.22 s squeezed to 0.16 s (T-278), loudness evened out (voiced RMS to -17 dBFS, peak never above -1 dBFS) and written as OGG Vorbis mono 44.1 kHz.
RESULT.json = [{"src", "dst", "dur", "raw_dur", "peak_db", "rms_db", "rate"}, ...]. Deterministic.
"""
import json
import math
import os
import sys

import aud
import numpy as np

RATE = 44100
TARGET_RMS = 10 ** (-17 / 20)
PEAK = 10 ** (-1 / 20)
GATE_DB = -42.0
PRE_S, POST_S = 0.025, 0.070
FADE_IN_S, FADE_OUT_S = 0.004, 0.030
TAIL_PAD_S = 0.010  # Vorbis drops a few ms at the end


def load_mono(path):
    s = aud.Sound(path)
    if int(s.specs[0]) != RATE:
        s = s.resample(RATE, True)
    d = np.asarray(s.data(), dtype=np.float64)
    return d.mean(axis=1) if d.ndim == 2 else d


def trim(x):
    hop = int(RATE * 0.010)
    n = len(x) // hop
    if n < 3:
        return x
    rms = np.sqrt(np.mean(x[: n * hop].reshape(n, hop) ** 2, axis=1) + 1e-12)
    gate = rms.max() * 10 ** (GATE_DB / 20)
    act = rms > gate
    # runs of active frames; a run under 40 ms with 150 ms of silence on both sides is a click (MP3 edge), not speech
    runs, i = [], 0
    while i < n:
        if act[i]:
            j = i
            while j < n and act[j]:
                j += 1
            runs.append([i, j])
            i = j
        else:
            i += 1
    keep = []
    for k, (a0, b0) in enumerate(runs):
        gap_l = a0 - runs[k - 1][1] if k > 0 else 10 ** 6
        gap_r = runs[k + 1][0] - b0 if k + 1 < len(runs) else 10 ** 6
        if b0 - a0 < 4 and gap_l >= 15 and gap_r >= 15:  # isolated click
            continue
        if k == len(runs) - 1 and k > 0 and b0 >= n - 6 and b0 - a0 < 10 and gap_l >= 15:
            continue  # short burst glued to the end of the file (v3 breath / MP3 edge), after a pause
        keep.append((a0, b0))
    on = np.array([f for a0, b0 in keep for f in (a0, b0 - 1)], dtype=int)
    if on.size == 0:
        return x
    a = max(0, on[0] * hop - int(PRE_S * RATE))
    b = min(len(x), (on[-1] + 1) * hop + int(POST_S * RATE))
    return x[a:b]


def squeeze_pauses(x, max_s=0.22, keep_s=0.16, gate_db=-38.0):
    """Internal pauses longer than max_s (10 ms frames below gate_db of the loudest frame) shrink to keep_s,
    joined with a 10 ms crossfade (slow deliveries fit the 0.6-2.5 s window without touching the speech)."""
    hop = int(RATE * 0.010)
    n = len(x) // hop
    if n < 10:
        return x
    rms = np.sqrt(np.mean(x[: n * hop].reshape(n, hop) ** 2, axis=1) + 1e-12)
    quiet = rms < rms.max() * 10 ** (gate_db / 20)
    cuts, i = [], 0
    while i < n:
        if quiet[i]:
            j = i
            while j < n and quiet[j]:
                j += 1
            if i > 0 and j < n and (j - i) * hop > max_s * RATE:  # internal only
                mid = (i + j) // 2 * hop
                half = int(keep_s * RATE / 2)
                cuts.append((mid - ((j - i) * hop // 2) + half, mid + ((j - i) * hop // 2) - half))
            i = j
        else:
            i += 1
    if not cuts:
        return x
    xf = int(RATE * 0.010)
    out, pos = [], 0
    for a, b in cuts:
        seg = x[pos:a + xf].copy()
        nxt = x[b:b + xf]
        seg[-xf:] = seg[-xf:] * np.linspace(1, 0, xf) + nxt * np.linspace(0, 1, xf)
        out.append(seg)
        pos = b + xf
    out.append(x[pos:])
    return np.concatenate(out)


def level(x):
    hop = int(RATE * 0.010)
    n = max(1, len(x) // hop)
    fr = np.sqrt(np.mean(x[: n * hop].reshape(n, hop) ** 2, axis=1) + 1e-12)
    voiced = fr[fr > fr.max() * 10 ** (-30 / 20)]
    rms = float(np.sqrt(np.mean(voiced ** 2))) if voiced.size else float(fr.mean())
    gain = min(TARGET_RMS / max(rms, 1e-9), PEAK / max(float(np.abs(x).max()), 1e-9))
    return x * gain


def fades(x):
    fi, fo = int(FADE_IN_S * RATE), int(FADE_OUT_S * RATE)
    if len(x) > fi + fo:
        x[:fi] *= np.linspace(0.0, 1.0, fi)
        x[-fo:] *= np.linspace(1.0, 0.0, fo)
    return x


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
    with open(args[0], encoding="utf-8") as f:
        jobs = json.load(f)
    out = []
    for j in jobs:
        raw = load_mono(j["src"])
        if j.get("measure"):  # --check: just the length of a finished file
            out.append({"src": j["src"], "dur": round(len(raw) / RATE, 3),
                        "peak_db": round(20 * math.log10(max(float(np.abs(raw).max()), 1e-9)), 2)})
            continue
        if j.get("wav"):  # T-294: plain decode to 24 kHz mono 16-bit WAV for tools/voice_compare.py (no processing)
            s = aud.Sound(j["src"])
            if int(s.specs[0]) != 24000:
                s = s.resample(24000, True)
            d = np.asarray(s.data(), dtype=np.float64)
            d = d.mean(axis=1) if d.ndim == 2 else d
            os.makedirs(os.path.dirname(j["dst"]), exist_ok=True)
            import wave
            with wave.open(j["dst"], "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(24000)
                w.writeframes((np.clip(d, -1.0, 1.0) * 32767.0).astype("<i2").tobytes())
            out.append({"src": j["src"], "dst": j["dst"], "dur": round(len(d) / 24000, 3)})
            continue
        x = fades(level(squeeze_pauses(trim(raw.copy()))))
        x = np.concatenate([x, np.zeros(int(TAIL_PAD_S * RATE))])
        os.makedirs(os.path.dirname(j["dst"]), exist_ok=True)
        snd = aud.Sound.buffer(x.astype(np.float32).reshape(-1, 1), RATE)
        snd.write(j["dst"], rate=RATE, channels=aud.CHANNELS_MONO, format=aud.FORMAT_FLOAT32,
                  container=aud.CONTAINER_OGG, codec=aud.CODEC_VORBIS, bitrate=80000)
        peak = float(np.abs(x).max())
        out.append({"src": j["src"], "dst": j["dst"], "dur": round(len(x) / RATE, 3),
                    "raw_dur": round(len(raw) / RATE, 3), "rate": RATE,
                    "peak_db": round(20 * math.log10(max(peak, 1e-9)), 2),
                    "rms_db": round(20 * math.log10(max(float(np.sqrt(np.mean(x ** 2))), 1e-9)), 2)})
        print("VOICE_POST %s %.2f s (bruto %.2f s)" % (os.path.basename(j["dst"]), out[-1]["dur"], out[-1]["raw_dur"]))
    with open(args[1], "w", encoding="utf-8") as f:
        json.dump(out, f, indent=1)


main()
