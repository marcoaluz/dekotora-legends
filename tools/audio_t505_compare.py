"""T-505: how far apart the engine loops of the 7 cabs are (measured on the OGGs decoded back = what the game plays).
Chata (the default) = the T-404 loops el_i6_*; Canter compared also with el_i4_* (the light truck it replaces).
Per cab, from its 10 loops: brightness (spectral centroid) on load and lifted, the 4-band shape on load, the pitch of the
low line (Hz at 1400 rpm on load), and the periodicity at the firing rate (bass / knock, tools/audio_t414_compare.py).
Distance between two cabs (1 ~ clearly different, same scale as docs/audio_t501/perfis.md): a quarter octave of
brightness, 3 dB of band shape, 1 semitone of the low line.

    python -P tools/audio_t505_compare.py          (Blender's python has numpy)
Writes docs/audio_t505/comparacao.txt.
"""
import hashlib
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402
from audio_t414_compare import band_shape, centroid, periodicity  # noqa: E402

ROOT = os.path.dirname(HERE)
DEC404 = os.path.join(ROOT, "audio_src", "engine_t404", "ogg_decoded")
DEC505 = os.path.join(ROOT, "audio_src", "engine_t505", "ogg_decoded")
REP404 = os.path.join(ROOT, "game", "data", "audio", "el_engine_t404.json")
REP505 = os.path.join(ROOT, "game", "data", "audio", "el_cab_t505.json")
OUT = os.path.join(ROOT, "docs", "audio_t505", "comparacao.txt")
ENG = os.path.join(ROOT, "game", "assets", "audio", "engines")
POINTS = [700, 1000, 1400, 1900, 2500]
CABS = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter", "(leve i4 de antes)"]


def sets():
    with open(REP404, encoding="utf-8") as f:
        r404 = {q["name"]: q for q in json.load(f)["loops"]}
    r505 = {}
    if os.path.exists(REP505):
        with open(REP505, encoding="utf-8") as f:
            r505 = {q["name"]: q for q in json.load(f)["loops"]}
    out = {}
    for cab in CABS:
        if cab == "chata":
            pre, rep, dec = "el_i6", r404, DEC404
        elif cab.startswith("("):
            pre, rep, dec = "el_i4", r404, DEC404
        else:
            pre, rep, dec = "el_cab_" + cab, r505, DEC505
        names = ["%s_%s_%d" % (pre, k, p) for k in ("on", "off") for p in POINTS]
        if all(n in rep and os.path.exists(os.path.join(dec, n + ".wav")) for n in names):
            out[cab] = (pre, rep, dec)
    return out


def measure(pre, rep, dec):
    m = {"cent_on": [], "cent_off": [], "shape": [], "per": [], "idle_cent": 0.0}
    for k in ("on", "off"):
        for p in POINTS:
            n = "%s_%s_%d" % (pre, k, p)
            x, sr = ap.read_wav(os.path.join(dec, n + ".wav"))
            c = centroid(x, sr)
            if p == 700 and k == "off":
                m["idle_cent"] = c
            if p >= 1400:
                m["cent_" + k].append(c)
            if k == "on" and p >= 1400:
                m["shape"].append(band_shape(x, sr))
            if k == "on" and p > 700:
                m["per"].append(periodicity(x, sr, float(rep[n]["firing_hz"])))
    line = float(rep["%s_on_1400" % pre]["line_hz"])
    return {"cent_on": float(np.exp(np.mean(np.log(m["cent_on"])))), "cent_off": float(np.exp(np.mean(np.log(m["cent_off"])))),
            "idle_cent": m["idle_cent"], "shape": np.mean(np.array(m["shape"]), axis=0), "line": line,
            "bass": float(np.mean([q[0] for q in m["per"]])), "knock": float(np.mean([q[1] for q in m["per"]]))}


def distance(a, b):
    s = (np.log2(a["cent_on"] / b["cent_on"]) / 0.25) ** 2 + (np.log2(a["cent_off"] / b["cent_off"]) / 0.25) ** 2
    s += np.sum(((a["shape"] - b["shape"]) / 3.0) ** 2)
    s += (12 * np.log2(a["line"] / b["line"])) ** 2
    return float(np.sqrt(s))


def main():
    have = sets()
    res = {c: measure(*have[c]) for c in CABS if c in have}
    lines = ["T-505: loops do motor de cada cabine (medido nos OGG decodificados = o que o jogo toca)", "",
             "cabine               loops            centro acel. / solta / lenta   forma acel. 31-125/125-500/500-2k/2k-8k dB   linha 1400 acel.   grave / batida",
             ]
    for c, r in res.items():
        lines.append("%-20s %-16s %6.0f / %5.0f / %5.0f Hz          %6.1f %6.1f %6.1f %6.1f                  %6.1f Hz          %.2f / %.2f" % (
            c, have[c][0] + "_*", r["cent_on"], r["cent_off"], r["idle_cent"], *r["shape"], r["line"], r["bass"], r["knock"]))
    lines += ["", "Distancia (1 = claramente diferente: 1/4 de oitava de brilho, 3 dB de forma, 1 semitom de linha)", ""]
    keys = list(res)
    lines.append("%-20s " % "" + " ".join("%9s" % k[:9] for k in keys))
    worst = (99.0, "", "")
    for a in keys:
        row = []
        for b in keys:
            d = distance(res[a], res[b]) if a != b else 0.0
            row.append("%9s" % ("-" if a == b else "%.1f" % d))
            if a < b and not a.startswith("(") and not b.startswith("(") and d < worst[0]:
                worst = (d, a, b)
        lines.append("%-20s " % a + " ".join(row))
    lines += ["", "Par mais parecido entre as 7 cabines: %s x %s = %.1f" % (worst[1], worst[2], worst[0])]
    # summary in the game report (test_cab_loops_t505.gd), with the md5 of the files measured
    if os.path.exists(REP505):
        with open(REP505, encoding="utf-8") as f:
            data = json.load(f)
        md5 = {}
        for q in data["loops"]:
            with open(os.path.join(ENG, q["name"] + ".ogg"), "rb") as g:
                md5[q["name"]] = hashlib.md5(g.read()).hexdigest()
        data["compare"] = {"tool": "tools/audio_t505_compare.py", "min_pair": "%s x %s" % (worst[1], worst[2]),
                           "min_distance": round(worst[0], 2), "md5": md5,
                           "cabs": {c: {"cent_on": round(r["cent_on"], 1), "cent_off": round(r["cent_off"], 1),
                                        "idle_cent": round(r["idle_cent"], 1), "line": round(r["line"], 2),
                                        "shape": [round(float(v), 2) for v in r["shape"]], "bass": round(r["bass"], 2),
                                        "knock": round(r["knock"], 2)} for c, r in res.items() if not c.startswith("(")}}
        with open(REP505, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=1)
            f.write(chr(10))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
