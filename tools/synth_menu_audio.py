#!/usr/bin/env python
"""T-300: sons do menu principal, sintetizados (sem ElevenLabs, sem créditos).

Uso (na raiz do projeto; precisa de numpy no Python do sistema):
    python tools/synth_menu_audio.py          # grava game/assets/audio/sfx/ui/menu_relay.wav

menu_relay = estalo de relé ao focar uma faixa do menu: o "tac" da armadura puxando (ruído curto e agudo), o
contato batendo duas vezes (quiques) e um zumbido metálico de 2,1 kHz que some em ~40 ms. Determinístico.
A confirmação usa o taiko que já existe (vs_taiko_hit).
"""
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SR = 44100


def click(n, at, amp, rng, decay=0.0012):
    t = np.arange(n) / SR - at
    env = np.where(t >= 0.0, np.exp(-np.maximum(t, 0.0) / decay), 0.0)
    noise = np.diff(rng.standard_normal(n), prepend=0.0)        # bright noise (high-passed)
    return noise * env * amp


def relay(seed=300):
    rng = np.random.default_rng(seed)
    n = int(0.12 * SR)
    t = np.arange(n) / SR
    x = click(n, 0.000, 1.0, rng) + click(n, 0.006, 0.45, rng) + click(n, 0.014, 0.22, rng, 0.0008)
    ring = np.sin(2 * np.pi * 2100.0 * t) * np.exp(-t / 0.012) * 0.25
    ring += np.sin(2 * np.pi * 3470.0 * t + 1.3) * np.exp(-t / 0.007) * 0.12
    body = np.sin(2 * np.pi * 180.0 * t) * np.exp(-t / 0.018) * 0.35   # the coil housing thump
    y = x + ring + body
    y *= np.minimum(t / 0.0004, 1.0)
    y /= np.max(np.abs(y)) + 1e-9
    return y * 0.8


def write(path, y):
    data = (np.clip(y, -1.0, 1.0) * 32767.0).astype(np.int16)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("gravado", path, "%.3f s" % (len(y) / SR))


if __name__ == "__main__":
    write(os.path.join(ROOT, "game", "assets", "audio", "sfx", "ui", "menu_relay.wav"), relay())
