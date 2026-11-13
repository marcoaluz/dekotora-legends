#!/usr/bin/env python
"""T-380: sounds of the rain stages, synthesized locally (no ElevenLabs credits). Deterministic (fixed seeds).

Usage (project root; numpy in the system Python):  python -P tools/synth_t380_rain_audio.py [--only NAME,NAME]

Writes game/assets/audio/sfx/ambient/<name>.wav (16-bit, 44.1 kHz):
    amb_rain_loop         - steady rain on roof and asphalt (8 s, seamless: built in the frequency domain, so it is periodic)
    rain_tyre_water_loop  - tyres hissing on a wet road (4 s, seamless), its volume follows the speed
    wiper_swish           - one wiper stroke on the windshield (rubber swish + a soft thump at the end)
    storm_thunder_far     - a far thunder: low rumble that rolls and fades (6 s); the near one reuses duel_thunder
Names with _loop are looped by the AudioBus; the others must not contain _idle/_mid/_high/_whine/_loop.
"""
import os
import sys
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio", "sfx", "ambient")
SR = 44100


def _write(name, stereo):
    os.makedirs(OUT, exist_ok=True)
    x = np.clip(stereo, -1.0, 1.0)
    pcm = (x * 32767.0).astype("<i2")
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print("T380_SOM", os.path.relpath(path, ROOT), "%.2f s" % (len(x) / SR))


def _periodic_noise(n, shape, rng):
    """Noise of n samples with the magnitude spectrum shape(f) and random phase: periodic (loops with no seam)."""
    f = np.fft.rfftfreq(n, 1.0 / SR)
    mag = shape(f)
    ph = rng.uniform(0, 2 * np.pi, len(f))
    spec = mag * np.exp(1j * ph)
    spec[0] = 0.0
    y = np.fft.irfft(spec, n)
    return y / (np.max(np.abs(y)) + 1e-9)


def _norm(x, peak):
    return x * (peak / (np.max(np.abs(x)) + 1e-9))


def rain_loop():
    rng = np.random.default_rng(380)
    n = SR * 8
    shape = lambda f: (1.0 / np.sqrt(np.maximum(f, 40.0))) * (1.0 + 2.2 * np.exp(-((f - 3500.0) / 2600.0) ** 2)) * (f < 14000)
    chans = []
    for c in range(2):
        bed = _periodic_noise(n, shape, rng)
        drops = np.zeros(n)
        for _ in range(900):                          # single drops on the roof (wrap around: still periodic)
            at = rng.integers(0, n)
            ln = rng.integers(60, 260)
            t = np.arange(ln)
            freq = rng.uniform(1800, 5200)
            d = np.sin(2 * np.pi * freq * t / SR) * np.exp(-t / (ln * 0.25)) * rng.uniform(0.15, 0.6)
            idx = (at + t) % n
            drops[idx] += d
        chans.append(_norm(bed, 0.55) + _norm(drops, 0.25))
    _write("amb_rain_loop", _norm(np.stack(chans, 1), 0.6))


def tyre_water_loop():
    rng = np.random.default_rng(381)
    n = SR * 4
    shape = lambda f: np.exp(-((np.log(np.maximum(f, 1.0)) - np.log(1200.0)) / 0.7) ** 2)
    a = _periodic_noise(n, shape, rng)
    b = _periodic_noise(n, shape, rng)
    _write("rain_tyre_water_loop", _norm(np.stack([a, b], 1), 0.5))


def wiper():
    rng = np.random.default_rng(382)
    n = int(SR * 0.7)
    t = np.arange(n) / SR
    env = np.sin(np.pi * np.clip(t / 0.55, 0, 1)) ** 1.5
    noise = rng.normal(0, 1, n)
    # moving band: a crude resonator whose centre glides 900 -> 1600 -> 900 Hz (rubber on glass)
    centre = 900.0 + 700.0 * np.sin(np.pi * np.clip(t / 0.55, 0, 1))
    y = np.zeros(n)
    y1 = y2 = 0.0
    for i in range(n):
        w = 2 * np.pi * centre[i] / SR
        r = 0.985
        x = noise[i]
        v = x + 2 * r * np.cos(w) * y1 - r * r * y2
        y2, y1 = y1, v
        y[i] = v
    swish = _norm(y, 1.0) * env
    thump_t = np.arange(int(SR * 0.08)) / SR
    thump = np.sin(2 * np.pi * 95 * thump_t) * np.exp(-thump_t / 0.02)
    out = _norm(swish, 0.45)
    s = int(SR * 0.56)
    out[s:s + len(thump)] += 0.35 * thump[: n - s]
    _write("wiper_swish", np.stack([out, out * 0.92], 1))


def thunder_far():
    rng = np.random.default_rng(383)
    n = SR * 6
    t = np.arange(n) / SR
    brown = np.cumsum(rng.normal(0, 1, n))
    brown -= np.convolve(brown, np.ones(4410) / 4410, mode="same")     # remove the drift
    rumble = np.zeros(n)
    k = np.exp(-np.arange(2205) / 600.0)
    rumble = np.convolve(brown, k / k.sum(), mode="same")                 # low pass
    rolls = 0.6 + 0.4 * np.sin(2 * np.pi * 0.9 * t + 1.0) * np.sin(2 * np.pi * 0.37 * t)
    env = (1 - np.exp(-t / 0.25)) * np.exp(-t / 2.2) * rolls
    crackle = rng.normal(0, 1, n) * np.exp(-t / 0.35) * 0.15
    mono = _norm(rumble * env + crackle * env, 0.8)
    _write("storm_thunder_far", np.stack([mono, np.roll(mono, 300) * 0.95], 1))


ALL = {"amb_rain_loop": rain_loop, "rain_tyre_water_loop": tyre_water_loop, "wiper_swish": wiper, "storm_thunder_far": thunder_far}

if __name__ == "__main__":
    only = None
    for a in sys.argv[1:]:
        if a.startswith("--only"):
            only = a.split("=", 1)[1].split(",")
    for name, fn in ALL.items():
        if only is None or name in only:
            fn()
