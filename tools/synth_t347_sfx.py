"""T-347: one-shots of the exhaust sound per part, synthesized by code (no recordings, no licence issue).

    python -P tools/synth_t347_sfx.py            # writes game/assets/audio/engines/syn_exh_crack_*.wav and syn_exh_bwap_*.wav
    python -P tools/synth_t347_sfx.py --out DIR  # writes into DIR/engines (previews)

  * syn_exh_crack_1..3: short sharp "tak" of a straight / cut pipe on the overrun or on the torque cut of an upshift
    (unburnt fuel lighting in a short, free-flowing pipe: a very fast pressure spike, bright, almost no boom);
  * syn_exh_bwap_1..2: low "bwap / blub" of a tall stack or a bent (J) pipe when lifting (the same spike, but the long
    pipe rings low: boom near 75 Hz, pipe echo, top end filtered by the bend).
The names avoid the loop hints of the AudioBus ("_low", "_mid", "_idle"...): they play once.
Reuses the filters of tools/synth_truck_audio.py (T-197). Deterministic (fixed seeds).
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import synth_truck_audio as st  # noqa: E402

SR = st.SR


def exh_crack(seed, bright):
    rng = np.random.default_rng(100 + seed)
    n = int(0.07 * SR)
    x = np.zeros(n)
    x[:48] += 2.4 * st.alpha_pulse(0.00018, 0.0, 48)
    x += st.burst(rng, 0.0045, 0.0, n) * 0.9
    k = int(0.012 * SR)                                   # second, smaller spark right after (the "t-tak")
    x[k:k + 48] += 0.9 * st.alpha_pulse(0.00015, 0.0, 48)
    x[k:] += st.burst(rng, 0.003, 0.0, n - k) * 0.4
    y = st.one_shot(x, [("hp", 220.0, 0.7), ("peak", 180.0, 1.0, 3.0), ("peak", bright, 1.2, 7.0),
                        ("lp", 7800.0, 0.7), ("comb", 0.0042, 0.25)], 0.12)
    return st.soft(y / np.max(np.abs(y)), 3.2)


def exh_bwap(seed, boom):
    rng = np.random.default_rng(200 + seed)
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    x[:96] += 2.0 * st.alpha_pulse(0.0011, 0.0, 96)
    x += st.burst(rng, 0.028, 0.0, n) * 0.55 * np.minimum(t / 0.004, 1.0)
    y = st.one_shot(x, [("hp", 45.0, 0.7), ("peak", boom, 1.3, 9.0), ("peak", boom * 4.2, 1.0, 4.0),
                        ("lp", 1100.0, 0.8), ("comb", 0.0115, 0.5)], 0.3)
    return st.soft(y / np.max(np.abs(y)), 2.2)


JOBS = [
    ("syn_exh_crack_1", lambda: exh_crack(1, 2600.0)),
    ("syn_exh_crack_2", lambda: exh_crack(2, 3100.0)),
    ("syn_exh_crack_3", lambda: exh_crack(3, 2200.0)),
    ("syn_exh_bwap_1", lambda: exh_bwap(1, 72.0)),
    ("syn_exh_bwap_2", lambda: exh_bwap(2, 84.0)),
]


def main():
    args = sys.argv[1:]
    root = args[args.index("--out") + 1] if "--out" in args else os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio")
    d = os.path.join(root, "engines")
    os.makedirs(d, exist_ok=True)
    for name, fn in JOBS:
        x = fn()
        x = x * (0.89 / max(float(np.max(np.abs(x))), 1e-9))
        st.write_wav(os.path.join(d, name + ".wav"), x, False)
        print("%-18s %5.3f s  rms %6.1f dBFS" % (name, len(x) / SR, 20 * np.log10(max(1e-9, np.sqrt(np.mean(x ** 2))))))


if __name__ == "__main__":
    main()
