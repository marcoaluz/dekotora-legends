#!/usr/bin/env python
"""T-308 (dopamine): short UI sounds, synthesized locally (no ElevenLabs credits). Deterministic.

Usage (project root; numpy in the system Python, run with -P):
    python -P tools/synth_t308_audio.py [--only NAME,NAME]

Writes game/assets/audio/sfx/ui/<name>.wav:
    coin_tick      - one coin "chink" (two inharmonic metal partials + a tiny click), played while the yen counts up
    record_sparkle - rising run of 5 bell notes with shimmer, for NEW RECORD / highlight
    combo_tick     - soft wooden "hyoshigi" clack for each combo point (etapa 2)
    combo_milestone- bright gong-bell + clack for the x5, x10... milestones (etapa 2)
    reveal_shine   - curtain swoosh + crystal bell, for a new part reveal (etapa 3)
    album_complete - three-note gold chime (etapa 3)
    camera_shutter - mechanical shutter click (etapa 4, photo mode)
    chest_open     - wooden lid creak + coin shower (etapa 4)
Names must not contain _idle/_mid/_high/_whine/_loop (AudioBus would loop them).
The taiko hit (vs_taiko_hit), fame_up and win_fanfare already exist and are reused.
"""
import os
import sys
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio", "sfx", "ui")
SR = 44100


def _t(sec):
    return np.arange(int(sec * SR)) / SR


def bell(freq, sec, decay, partials=((1.0, 1.0), (2.76, 0.45), (5.40, 0.22), (8.93, 0.10)), phase=0.0):
    t = _t(sec)
    y = np.zeros_like(t)
    for mul, amp in partials:
        y += amp * np.sin(2 * np.pi * freq * mul * t + phase * mul) * np.exp(-t / (decay / (0.6 + mul * 0.4)))
    return y * np.minimum(t / 0.0015, 1.0)


def noise_burst(sec, decay, rng, bright=True):
    t = _t(sec)
    n = rng.standard_normal(len(t))
    if bright:
        n = np.diff(n, prepend=0.0)
    return n * np.exp(-t / decay)


def place(dst, src, at):
    i = int(at * SR)
    j = min(len(dst), i + len(src))
    dst[i:j] += src[: j - i]


def norm(y, peak=0.8):
    return y / (np.max(np.abs(y)) + 1e-9) * peak


def coin_tick():
    rng = np.random.default_rng(3081)
    y = np.zeros(int(0.16 * SR))
    place(y, bell(4150.0, 0.16, 0.05, ((1.0, 1.0), (1.48, 0.6), (2.31, 0.3))), 0.0)
    place(y, bell(5230.0, 0.12, 0.03, ((1.0, 0.5), (1.33, 0.3))), 0.004)
    place(y, noise_burst(0.01, 0.0015, rng) * 0.6, 0.0)
    return norm(y, 0.6)


def record_sparkle():
    rng = np.random.default_rng(3082)
    y = np.zeros(int(1.2 * SR))
    notes = [1046.5, 1318.5, 1568.0, 2093.0, 2637.0]          # C6 E6 G6 C7 E7
    for k, f in enumerate(notes):
        place(y, bell(f, 0.9, 0.35) * (0.7 + 0.08 * k), 0.06 * k)
    t = _t(1.2)
    shimmer = rng.standard_normal(len(t))
    shimmer = np.diff(np.diff(shimmer, prepend=0.0), prepend=0.0) * 0.05
    shimmer *= np.exp(-((t - 0.35) / 0.25) ** 2)
    y += shimmer
    return norm(y, 0.75)


def combo_tick():
    rng = np.random.default_rng(3083)
    y = np.zeros(int(0.12 * SR))
    t = _t(0.12)
    wood = np.sin(2 * np.pi * 1850.0 * t) * np.exp(-t / 0.012) + 0.5 * np.sin(2 * np.pi * 2930.0 * t) * np.exp(-t / 0.007)
    y += wood
    place(y, noise_burst(0.02, 0.002, rng) * 0.5, 0.0)
    return norm(y, 0.55)


def combo_milestone():
    y = np.zeros(int(1.0 * SR))
    place(y, bell(880.0, 1.0, 0.5, ((1.0, 1.0), (2.0, 0.5), (3.01, 0.35), (4.2, 0.2))), 0.0)
    place(y, bell(1318.5, 0.8, 0.3), 0.05)
    place(y, combo_tick() * 1.2, 0.0)
    return norm(y, 0.8)


def reveal_shine():
    rng = np.random.default_rng(3085)
    sec = 1.1
    t = _t(sec)
    swoosh = rng.standard_normal(len(t))
    # band-limited swoosh: moving one-pole low-pass
    out = np.zeros_like(swoosh)
    acc = 0.0
    for i in range(len(t)):
        a = 0.02 + 0.25 * min(t[i] / 0.35, 1.0)
        acc += a * (swoosh[i] - acc)
        out[i] = acc
    out *= np.sin(np.clip(t / 0.45, 0, 1) * np.pi) * 0.6
    y = out
    place(y, bell(2349.0, 0.7, 0.3) * 0.8, 0.38)
    place(y, bell(3136.0, 0.6, 0.25) * 0.6, 0.45)
    return norm(y, 0.75)


def album_complete():
    y = np.zeros(int(1.4 * SR))
    for k, f in enumerate([784.0, 1046.5, 1568.0]):
        place(y, bell(f, 1.2, 0.5), 0.14 * k)
    return norm(y, 0.8)


def camera_shutter():
    rng = np.random.default_rng(3087)
    y = np.zeros(int(0.18 * SR))
    place(y, noise_burst(0.03, 0.004, rng) * 1.0, 0.0)
    place(y, noise_burst(0.04, 0.006, rng) * 0.8, 0.07)
    t = _t(0.05)
    place(y, np.sin(2 * np.pi * 320.0 * t) * np.exp(-t / 0.01) * 0.6, 0.0)
    return norm(y, 0.7)


def chest_open():
    rng = np.random.default_rng(3088)
    y = np.zeros(int(1.4 * SR))
    t = _t(0.35)
    creak = np.sin(2 * np.pi * (180.0 + 140.0 * t / 0.35) * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 38.0 * t))
    creak *= np.sin(np.clip(t / 0.35, 0, 1) * np.pi) * 0.5
    place(y, creak, 0.0)
    place(y, noise_burst(0.05, 0.01, rng, bright=False) * 0.6, 0.33)      # lid thump
    for k in range(9):
        place(y, coin_tick() * (0.9 - 0.06 * k), 0.4 + 0.06 * k + 0.013 * ((k * 7) % 3))
    place(y, record_sparkle()[: int(0.8 * SR)] * 0.5, 0.5)
    return norm(y, 0.8)


SOUNDS = {
    "coin_tick": coin_tick,
    "record_sparkle": record_sparkle,
    "combo_tick": combo_tick,
    "combo_milestone": combo_milestone,
    "reveal_shine": reveal_shine,
    "album_complete": album_complete,
    "camera_shutter": camera_shutter,
    "chest_open": chest_open,
}


def write(path, y):
    data = (np.clip(y, -1.0, 1.0) * 32767.0).astype(np.int16)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("gravado", os.path.relpath(path, ROOT), "%.3f s" % (len(y) / SR))


if __name__ == "__main__":
    only = None
    if "--only" in sys.argv:
        only = sys.argv[sys.argv.index("--only") + 1].split(",")
    for name, fn in SOUNDS.items():
        if only is None or name in only:
            write(os.path.join(OUT, name + ".wav"), fn())
