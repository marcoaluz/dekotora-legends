"""T-463: the race mix before x after (numbers for docs/audio_t463/README.md and the spectrum chart).

Reads docs/audio_t463/medicoes.json (written by tools/music_loudness_t463.py --write) and the mix of
game/data/audio/audio_mix.tres, and estimates what reaches the ear at cruising speed with the stage music playing:
  loudness (LUFS) of each layer after its player, bus and EQ; and, per 1/3 octave, how much the engine + ambient
  stand above the music (masking). Run in Blender (numpy):
    D:/Blender/blender.exe -b --factory-startup -P tools/music_mix_t463.py
Prints the tables (markdown) and writes docs/audio_t463/espectro_antes.png / espectro_depois.png.
Approximations (stated in the README): EQ6 response = dB interpolated in log-frequency between the band centres;
K-weighting applied per 1/3-octave band; layers summed in power.
"""
import json
import math
import os
import re
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402
import music_loudness_t463 as ml  # noqa: E402

DOCS = os.path.join(ROOT, "docs", "audio_t463")
EQ_CENTRES = [32.0, 100.0, 320.0, 1000.0, 3200.0, 10000.0]
STAGE = [f"f{n:02d}" for n in range(1, 13)]


def read_mix():
    txt = open(os.path.join(ROOT, "game", "data", "audio", "audio_mix.tres"), encoding="utf-8").read()
    out = {}
    for k, v in re.findall(r"^(\w+) = (.+)$", txt, re.M):
        if v.startswith("PackedFloat32Array("):
            out[k] = [float(x) for x in v[len("PackedFloat32Array("):-1].split(",")]
        else:
            try:
                out[k] = float(v)
            except ValueError:
                pass
    return out


def db(lin):
    return 20.0 * math.log10(max(lin, 1e-6))


def eq_gain(f, gains):
    lf = math.log10(f)
    xs = [math.log10(c) for c in EQ_CENTRES]
    return float(np.interp(lf, xs, gains))


def k_weight_db(f, rate=48000):
    h = ml.k_weighting_fir(rate, 8192)
    H = np.fft.rfft(h, 1 << 16)
    freqs = np.fft.rfftfreq(1 << 16, 1.0 / rate)
    return float(np.interp(f, freqs, 20 * np.log10(np.abs(H) + 1e-12)))


KW = None


def eq_loudness_delta(thirds, gains):
    """Change of the K-weighted power of a layer when the EQ is applied (dB ~ LU)."""
    p0 = p1 = 0.0
    for fc, lv in zip(ml.THIRDS, thirds):
        if lv is None:
            continue
        p = 10 ** ((lv + KW[fc]) / 10.0)
        p0 += p
        p1 += p * 10 ** (eq_gain(fc, gains) / 10.0)
    return 10 * math.log10(p1 / p0) if p0 > 0 else 0.0


def psum(levels):
    return 10 * math.log10(sum(10 ** (v / 10.0) for v in levels))


def main():
    global KW
    KW = {fc: k_weight_db(fc) for fc in ml.THIRDS}
    m = json.load(open(os.path.join(DOCS, "medicoes.json"), encoding="utf-8"))
    mix = read_mix()
    stage = [r for r in m["music"] if os.path.basename(r["file"])[:3] in STAGE]
    refs = m["references"]
    eng = refs["engines/el_i6_on_1900.ogg"]
    wind = refs["sfx/ambient/wind_speed_loop.mp3"]
    tyre = refs["sfx/truck/tyre_road_loop.wav"]
    voice = refs["voices/yankii_m35/yankii_m35_01.ogg"]
    # players in RaceAudio at cruising speed (v01 = 1): wind weight 0.55 at -8 dB, road 0.75 at -9 dB, both -7 dB
    # under the stage music (AMBIENT_UNDER_DB); engine layers at 0 dB.
    wind_play = db(0.55) - 8.0 - 7.0
    tyre_play = db(0.75) - 9.0 - 7.0
    music_lufs = float(np.mean([r["lufs"] for r in stage]))
    music_after = float(np.mean([r["lufs_after"] for r in stage]))
    before = {
        "music": music_lufs - 4.0 + db(0.8),
        "engine": eng["lufs"] + db(1.0),
        "wind": wind["lufs"] + wind_play + db(1.0),
        "tyre": tyre["lufs"] + tyre_play + db(1.0),
        "voice": voice["lufs"] + db(0.9),
    }
    e_eq = eq_loudness_delta(eng["thirds_db"], mix["engine_eq_db"])
    w_eq = eq_loudness_delta(wind["thirds_db"], mix["ambient_eq_db"])
    t_eq = eq_loudness_delta(tyre["thirds_db"], mix["ambient_eq_db"])
    after = {
        "music": music_after + mix["music_player_db"] + db(mix["music_volume"]),
        "engine": eng["lufs"] + db(mix["engine_volume"]) + e_eq,
        "wind": wind["lufs"] + wind_play + db(mix["sfx_volume"]) + mix["ambient_trim_db"] + w_eq,
        "tyre": tyre["lufs"] + tyre_play + db(mix["sfx_volume"]) + mix["ambient_trim_db"] + t_eq,
        "voice": voice["lufs"] + db(mix["voice_volume"]) + mix.get("voice_trim_db", 0.0),
    }
    print("## Mistura na corrida (LUFS estimado no ouvido, velocidade de cruzeiro, musica da fase tocando)\n")
    print("| Camada | Antes | Depois | Diferenca |")
    print("| --- | ---: | ---: | ---: |")
    names = {"music": "Musica da fase (media f01-f12)", "engine": "Motor do jogador (el_i6, 1900 rpm)",
             "wind": "Vento", "tyre": "Pneu na estrada", "voice": "Voz do rival (sem ducking)"}
    for k in before:
        print("| %s | %.1f | %.1f | %+.1f |" % (names[k], before[k], after[k], after[k] - before[k]))
    print("\nEQ: motor %.2f LU, vento %.2f LU, pneu %.2f LU (perda de loudness so pelo EQ)" % (e_eq, w_eq, t_eq))
    print("Musica - motor: antes %+.1f LU, depois %+.1f LU" % (before["music"] - before["engine"], after["music"] - after["engine"]))
    print("Voz - musica abaixada: antes %+.1f LU (duck -7), depois %+.1f LU (duck %.0f)" % (
        before["voice"] - (before["music"] - 7.0), after["voice"] - (after["music"] + mix["duck_max_db"]), mix["duck_max_db"]))

    # spectra at the mix (absolute levels per third + the layer offsets used above)
    def layer(r, offset, gains=None):
        return [lv + offset + (eq_gain(fc, gains) if gains else 0.0) for fc, lv in zip(ml.THIRDS, r["thirds_db"])]
    mus_th = np.mean([r["thirds_db"] for r in stage], axis=0)
    gain_avg = float(np.mean([r["gain_db"] for r in stage]))
    mus_b = [v - 4.0 + db(0.8) for v in mus_th]
    mus_a = [v + gain_avg + mix["music_player_db"] + db(mix["music_volume"]) for v in mus_th]
    eng_b = layer(eng, 0.0)
    eng_a = layer(eng, db(mix["engine_volume"]), mix["engine_eq_db"])
    amb_b = [psum([a, b]) for a, b in zip(layer(wind, wind_play), layer(tyre, tyre_play))]
    sfx_a = db(mix["sfx_volume"]) + mix["ambient_trim_db"]
    amb_a = [psum([a, b]) for a, b in zip(layer(wind, wind_play + sfx_a, mix["ambient_eq_db"]),
                                          layer(tyre, tyre_play + sfx_a, mix["ambient_eq_db"]))]
    print("\n## Mascaramento por 1/3 de oitava (motor+ambiente acima da musica, dB; positivo = cobre a musica)\n")
    print("| Hz | Antes | Depois |")
    print("| ---: | ---: | ---: |")
    for i, fc in enumerate(ml.THIRDS):
        if 50 <= fc <= 4000:
            cb = psum([eng_b[i], amb_b[i]]) - mus_b[i]
            ca = psum([eng_a[i], amb_a[i]]) - mus_a[i]
            print("| %d | %+.1f | %+.1f |" % (fc, cb, ca))
    ml.chart_spectrum(mus_b, eng_b, amb_b, os.path.join(DOCS, "espectro_antes.png"))
    ml.chart_spectrum(mus_a, eng_a, amb_a, os.path.join(DOCS, "espectro_depois.png"))
    print("\nWROTE espectro_antes.png espectro_depois.png")


if __name__ == "__main__":
    main()
