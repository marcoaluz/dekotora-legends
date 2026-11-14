#!/usr/bin/env python
"""T-409: the two "moment" sounds of a race, remade on top of the current ones (numpy only, fixed seeds).

    duel_bolt_t409    the lightning bolt of the duel opening, just before the start (DuelPlan.BOLT_AT). Base = the
                      current duel_thunder (ElevenLabs, T-206): same crack and rumble, plus a sharper electric crack,
                      a deeper body (boom with a pitch drop) and a SHORTER thunder tail (fades by ~2 s instead of 3 s).
    finish_slam_t409  the finish: three deep hits TAM! TAM! TAM! (0.82 / 0.90 / 1.00) while the truck crosses the
                      screen in the finish cut (RaceCinema). Base = the game's taiko (vs_taiko_hit, the DUEL title and
                      the result stamp) + a sub-bass kick with a pitch drop, a mid body, a short crack and, on the last
                      hit only, a short reverb (~0.6 s). Under 1.5 s.

Usage (project root, Git Bash):
    1) decode the current sounds (Blender reads mp3; audio_src/ is outside Git):
       /d/Blender/blender.exe -b --factory-startup -P tools/audio_decode.py -- audio_src/t409 \
           game/assets/audio/sfx/ui/duel_thunder.mp3 game/assets/audio/sfx/ui/vs_taiko_hit.mp3 \
           game/assets/audio/music/results_win.mp3
    2) python -P tools/synth_t409_sfx.py [--src audio_src/t409]
Writes game/assets/audio/sfx/ui/duel_bolt_t409.wav and finish_slam_t409.wav (16-bit stereo 44.1 kHz, peak -1 dBFS)
and the before/after previews in docs/audio_t409/. Then: godot --headless --path game --import.
The originals (duel_thunder.mp3, vs_taiko_hit.mp3) are only read, never changed.
"""
import argparse
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio", "sfx", "ui")
DOCS = os.path.join(ROOT, "docs", "audio_t409")
SR = 44100
PEAK = 10 ** (-1.0 / 20.0)            # -1 dBFS

# Finish cut timing, mirrors RaceCinema (FINISH_CUT_S = 1.9; the side camera goes from 4 m ahead of the truck centre
# to 2 m behind it, so it is abeam = the truck crosses the screen at 4/6 of the cut). The slam starts there (first hit)
# and its last hit lands when the cut ends: gap = (1.9 - 1.2667) / 2. tests/test_sfx_t409.gd checks both sides.
FINISH_CUT_S = 1.9
ABEAM_K = 4.0 / 6.0
HIT_GAP = (FINISH_CUT_S - FINISH_CUT_S * ABEAM_K) / 2.0      # 0.3167 s
HIT_GAINS = [0.82, 0.90, 1.0]
SLAM_LEN_S = 1.30                     # ends before the result screen (END_SCREEN_DELAY 2.6 s = abeam 1.27 + 1.30 + 0.03)


# ---------------------------------------------------------------- helpers
def read_wav(path):
    with wave.open(path, "rb") as w:
        sr, ch, n = w.getframerate(), w.getnchannels(), w.getnframes()
        d = np.frombuffer(w.readframes(n), dtype="<i2").astype(np.float64) / 32768.0
    if ch > 1:
        d = d.reshape(-1, ch).mean(axis=1)
    if sr != SR:                                     # linear resample (the sources are 44.1 kHz already)
        d = np.interp(np.arange(int(len(d) * SR / sr)) * sr / SR, np.arange(len(d)), d)
    return d


def write_wav(path, x):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if x.ndim == 1:
        x = np.stack([x, x], 1)
    pcm = (np.clip(x, -1.0, 1.0) * 32767.0).round().astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print("T409_SOM %s %.2f s pico %.2f dBFS" % (os.path.relpath(path, ROOT), len(x) / SR,
                                                  20 * np.log10(np.max(np.abs(x)) + 1e-12)))


def band(x, lo, hi):
    """Zero-phase band filter in the frequency domain with soft (half-octave) edges. lo=0 / hi=None = open."""
    n = len(x)
    f = np.fft.rfftfreq(n, 1.0 / SR)
    g = np.ones_like(f)
    if lo > 0:
        g *= 1.0 / (1.0 + (lo / np.maximum(f, 1e-3)) ** 4)
    if hi:
        g *= 1.0 / (1.0 + (f / hi) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * g, n)


def env_ad(n, attack, tau):
    t = np.arange(n) / SR
    return np.minimum(t / max(attack, 1e-4), 1.0) * np.exp(-t / tau)


def norm(x, peak=PEAK):
    return x * (peak / (np.max(np.abs(x)) + 1e-12))


def place(dst, src, at):
    i = int(round(at * SR))
    m = min(len(src), len(dst) - i)
    if m > 0:
        dst[i:i + m] += src[:m]


def reverb_ir(seconds, tau, rng, lp=3200.0):
    """Short room: decorrelated L/R noise decaying exponentially, darker as it goes (two low-pass versions blended)."""
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = []
    for _ in range(2):
        nz = rng.standard_normal(n)
        bright = band(nz, 150.0, lp)
        dark = band(nz, 120.0, lp * 0.35)
        k = np.clip(t / seconds, 0.0, 1.0)
        ir = (bright * (1.0 - k) + dark * k) * np.exp(-t / tau)
        ir[: int(0.012 * SR)] = 0.0                  # 12 ms pre-delay
        out.append(ir / np.sqrt((ir ** 2).sum()))
    return out


def conv(x, ir):
    n = len(x) + len(ir) - 1
    m = 1 << (n - 1).bit_length()
    return np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m)[:n]


# ---------------------------------------------------------------- finish slam
def _hit(taiko, k, last, rng):
    """One hit (mono, SLAM_LEN_S buffer). k = 0..2 (small timbre change per hit); last = longer body."""
    n = int(SLAM_LEN_S * SR)
    t = np.arange(n) / SR
    # 1) sub-bass kick: 112 Hz -> 54 Hz in ~40 ms, a touch of saturation so phone speakers hear the harmonics
    f0 = [58.0, 56.0, 52.0][k]
    f = f0 + (112.0 - f0) * np.exp(-t / 0.038)
    ph = 2 * np.pi * np.cumsum(f) / SR
    sub = np.sin(ph) * env_ad(n, 0.0015, 0.26 if last else 0.13)
    sub = np.tanh(3.0 * sub) / np.tanh(3.0)
    # 2) the game's taiko (identity): a bit lower on each hit, gated on the first two so they do not smear
    rate = [1.0, 0.97, 0.93][k]
    tk = np.interp(np.arange(n) * rate, np.arange(len(taiko)), taiko, right=0.0)
    if not last:
        tk *= np.clip(1.0 - (t - 0.17) / 0.12, 0.0, 1.0)
    # 3) mid body (shell + skin, 120-450 Hz) - "encorpado", also what a phone speaker plays
    body = band(rng.standard_normal(n), 120.0, 450.0) * env_ad(n, 0.002, 0.07)
    body = body / (np.max(np.abs(body)) + 1e-9)
    shell = np.sin(2 * np.pi * [176.0, 168.0, 158.0][k] * t) * env_ad(n, 0.001, 0.09 if last else 0.06)
    # 4) the crack: a short bright snap (stick on the skin)
    snap = band(rng.standard_normal(n), 1800.0, 9000.0) * env_ad(n, 0.0004, 0.006)
    snap = snap / (np.max(np.abs(snap)) + 1e-9)
    click = np.sin(2 * np.pi * 2600.0 * t) * env_ad(n, 0.0002, 0.003)
    return 1.0 * sub + 0.6 * tk + 1.7 * body + 1.0 * shell + 1.0 * snap + 0.25 * click


def _slam_mix(taiko, gains):
    rng = np.random.default_rng(409)
    n = int(SLAM_LEN_S * SR)
    dry = np.zeros(n)
    last_hit = np.zeros(n)
    for k in range(3):
        h = _hit(taiko, k, k == 2, rng) * gains[k]
        if k == 2:
            place(last_hit, h, 2 * HIT_GAP)
        else:
            place(dry, h, k * HIT_GAP)
    # speed: a short downward swish under the hits (the truck passing), very low
    t = np.arange(n) / SR
    sw = band(rng.standard_normal(n), 600.0, 5000.0) * np.clip(t / 0.05, 0, 1) * np.exp(-t / 0.22)
    swish = sw / (np.max(np.abs(sw)) + 1e-9) * 0.10
    # reverb only on the last hit (~0.6 s audible tail)
    irs = reverb_ir(0.9, 0.15, rng)
    out = []
    for c in range(2):
        wet = conv(last_hit, irs[c])[:n] * 0.45
        out.append(dry + last_hit + wet + swish * (0.8 if c == 0 else 1.0))
    st = np.stack(out, 1)
    st -= st.mean(axis=0)                           # no DC
    fade = np.clip((SLAM_LEN_S - t) / 0.25, 0.0, 1.0) ** 2
    st *= fade[:, None]
    for c in range(2):                              # nothing below 28 Hz (rumble that no speaker plays)
        st[:, c] = band(st[:, c], 28.0, None)
    st = norm(st, 1.0)                              # glue: soft knee, denser hits (louder on a phone, same peak)
    st = np.tanh(1.8 * st) / np.tanh(1.8)
    return norm(st)


def hit_peaks(st):
    """Peak of each hit (max |L|,|R| from the hit to 0.15 s after it) - the same measure as the Godot test."""
    a = np.max(np.abs(st), axis=1)
    return [float(np.max(a[int(k * HIT_GAP * SR): int((k * HIT_GAP + 0.15) * SR)])) for k in range(3)]


def finish_slam(src):
    taiko = norm(read_wav(os.path.join(src, "vs_taiko_hit.wav")), 1.0)
    gains = list(HIT_GAINS)
    for _ in range(4):                              # the tails add up: calibrate so the PEAKS are 0.82 / 0.90 / 1.00
        st = _slam_mix(taiko, gains)
        pk = hit_peaks(st)
        gains = [gains[k] * (HIT_GAINS[k] / (pk[k] / pk[2])) for k in range(3)]
    st = _slam_mix(taiko, gains)
    print("T409_BATIDAS picos %s (alvo %s)" % (" ".join("%.3f" % (p / hit_peaks(st)[2]) for p in hit_peaks(st)), HIT_GAINS))
    return st


# ---------------------------------------------------------------- duel bolt
def duel_bolt(src):
    rng = np.random.default_rng(4091)
    base = norm(read_wav(os.path.join(src, "duel_thunder.wav")), 1.0)
    length = 2.1
    n = int(length * SR)
    t = np.arange(n) / SR
    orig = np.zeros(n)
    orig[: min(n, len(base))] = base[:n]
    # shorter thunder tail: the original stays as it is up to 0.9 s, then fades out by 2.0 s
    orig *= np.clip(1.0 - (t - 0.9) / 1.1, 0.0, 1.0) ** 1.5
    # electric crack: 4 micro-bursts in the first 45 ms (the branches of the bolt) + a bright tear of ~0.12 s
    crack = np.zeros(n)
    for at, a in [(0.0, 1.0), (0.011, 0.7), (0.024, 0.85), (0.041, 0.55)]:
        ln = int(0.012 * SR)
        b = band(rng.standard_normal(ln + 2048), 1200.0, 12000.0)[:ln] * env_ad(ln, 0.0003, 0.004) * a
        place(crack, b, at)
    crack = crack / (np.max(np.abs(crack)) + 1e-9)
    tear = band(rng.standard_normal(n), 2200.0, 8000.0) * env_ad(n, 0.002, 0.045)
    tear = tear / (np.max(np.abs(tear)) + 1e-9)
    # body: a boom with a pitch drop (95 -> 42 Hz) and a dark low-mid thump (the air hit)
    f = 42.0 + (95.0 - 42.0) * np.exp(-t / 0.06)
    boom = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_ad(n, 0.004, 0.32)
    boom = np.tanh(1.8 * boom) / np.tanh(1.8)
    thump = band(rng.standard_normal(n), 60.0, 380.0) * env_ad(n, 0.003, 0.16)
    thump = thump / (np.max(np.abs(thump)) + 1e-9)
    # same signal on L and R (no L/R delay: a phone speaker sums to mono and a delay would comb-filter the crack)
    mono = 1.0 * orig + 1.5 * crack + 0.55 * tear + 0.35 * boom + 0.4 * thump
    st = np.stack([mono, mono], 1)
    st -= st.mean(axis=0)
    st *= (np.clip((length - t) / 0.15, 0.0, 1.0) ** 2)[:, None]
    for c in range(2):
        st[:, c] = band(st[:, c], 26.0, None)
    # gentle glue: soft knee so the crack does not poke out above the body, then -1 dBFS
    st = norm(st, 1.0)
    st = np.tanh(1.6 * st) / np.tanh(1.6)
    return norm(st)


# ---------------------------------------------------------------- previews
def previews(src, slam, bolt):
    orig = read_wav(os.path.join(src, "duel_thunder.wav"))
    write_wav(os.path.join(DOCS, "antes_raio_largada.wav"), orig)
    write_wav(os.path.join(DOCS, "depois_raio_largada.wav"), bolt)
    write_wav(os.path.join(DOCS, "depois_chegada_tam_tam_tam.wav"), slam)
    # the finish as the game plays it (no engine): line at 0.5 s, the cut, the result screen 2.6 s later with the
    # jingle (-2 dB) and the taiko stamp 0.45 s into it (-2 dB). "antes" = today; "depois" = + the slam (-1 dB) at the
    # moment the truck crosses the screen (abeam, 4/6 of the cut).
    win = read_wav(os.path.join(src, "results_win.wav"))
    taiko = read_wav(os.path.join(src, "vs_taiko_hit.wav"))
    total = 6.0
    n = int(total * SR)
    line = 0.5
    seq = np.zeros(n)
    jingle_at = line + 2.6
    g = lambda db: 10 ** (db / 20.0)
    place(seq, win * g(-2.0), jingle_at)
    place(seq, taiko * g(-2.0), jingle_at + 0.45)
    t = np.arange(n) / SR
    seq *= np.clip((total - t) / 0.8, 0.0, 1.0)
    antes = np.stack([seq, seq], 1)
    depois = antes.copy()
    at = line + FINISH_CUT_S * ABEAM_K
    i = int(round(at * SR))
    m = min(len(slam), n - i)
    depois[i:i + m] += slam[:m] * g(-1.0)
    peak = max(np.max(np.abs(antes)), np.max(np.abs(depois)))
    k = PEAK / peak if peak > PEAK else 1.0          # same gain on both: the comparison stays fair
    write_wav(os.path.join(DOCS, "antes_chegada_sequencia.wav"), antes * k)
    write_wav(os.path.join(DOCS, "depois_chegada_sequencia.wav"), depois * k)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=os.path.join(ROOT, "audio_src", "t409"))
    ap.add_argument("--no-preview", action="store_true")
    a = ap.parse_args()
    slam = finish_slam(a.src)
    bolt = duel_bolt(a.src)
    write_wav(os.path.join(OUT, "finish_slam_t409.wav"), slam)
    write_wav(os.path.join(OUT, "duel_bolt_t409.wav"), bolt)
    print("T409_TEMPO primeira batida = abeam %.4f s do corte, intervalo %.4f s" % (FINISH_CUT_S * ABEAM_K, HIT_GAP))
    if not a.no_preview:
        previews(a.src, slam, bolt)


if __name__ == "__main__":
    main()
