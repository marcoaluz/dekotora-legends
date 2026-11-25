"""T-505: the engine loops of EACH CAB (el_cab_<cab>_<on|off>_<rpm>.ogg) = ElevenLabs clips (tools/gen_engine_t505.py)
RETUNED to the exact firing rate, with the same pipeline as the standard sound (tools/el_engine_t404.py: track the low
line, order-tracking resample, resonances moved back, best loop window, loudness = the synthesized loop of the voice the
cab replaces). The flat cab ("chata", the default) keeps the T-404 loops (el_i6_*): nothing to build.

Differences from T-404, so the cabs stay apart:
  - the tone EQ goes to Marco's favourites PLUS a tilt per cab (TILT: the personality of docs/audio_t501/perfis.md,
    baked into the loops instead of added at run time): bright and thin, nasal, deep and hoarse, round, metallic, buzzy;
  - the americana is tuned as an 8-cylinder (its line on half the V8 firing rate, like the V8 loops: deeper);
    the Canter as a 4-cylinder (it replaces the light truck voice i4); the others as 6-cylinders (they replace i6).

    python -P tools/el_cab_t505.py --scan                      # decode + measure the source clips (choose the hints)
    python -P tools/el_cab_t505.py [--cabs americana,jac]      # build WAV loops + OGG + report
    python -P tools/el_cab_t505.py --measure                   # only re-measure the OGGs already in the game
Needs Blender (env BLENDER) for mp3 -> wav and wav -> ogg. Sources: audio_backup/t505_fontes/*.mp3.
Report: game/data/audio/el_cab_t505.json (read by game/tests/test_cab_loops_t505.gd) + docs/audio_t505/loops_log.txt.
"""
import hashlib
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402
import el_engine_t404 as E  # noqa: E402
from audio_t220_analyze import welch  # noqa: E402

ROOT = os.path.dirname(HERE)
E.SRC_DIR = os.path.join(ROOT, "audio_backup", "t505_fontes")
E.WORK = os.path.join(ROOT, "audio_src", "engine_t505")
DOC = os.path.join(ROOT, "docs", "audio_t505")
REPORT = os.path.join(ROOT, "game", "data", "audio", "el_cab_t505.json")
EQ_STRENGTH_CAB = 0.6
EQ_MAX_DB_CAB = 10.0
# dB per octave band (31/62/125/250/500/1k/2k/4k/8k) added to the favourites' shape for each cab (only the shape counts:
# the EQ removes the mean over 62 Hz-4 kHz and the loudness is set afterwards)
TILT = {
    "jac": [-6, -4, -2, -1, 0, 1, 2, 2, 1],           # thin, quick, clean: less bass, more top
    "curta": [-8, -6, -3, -1, 1, 3, 3, 0, -2],        # nasal: a honk at 1-2 kHz, little bass, no hiss
    "americana": [2, 3, 2, 0, 0, 0, 1, 0, -2],        # deep and hoarse: bass and a little 2 kHz rasp
    "flat_wide": [1, 3, 3, 1, 0, -1, -2, -3, -4],     # round and wide: full low end, soft top
    "flat_quad": [-6, -4, -2, 0, 1, 2, 3, 2, 0],      # metallic mids, ringing pipe
    "canter": [-9, -6, -3, -1, 0, 2, 2, 3, 3],        # light and buzzy, hiss on top: the brightest
}
_tilt = [0.0] * 9
_orig_eq = E.eq_to_profile


SUB_CUT_HZ = (24.0, 40.0)   # -30 dB below the first, flat above the second (log ramp in between)


def _eq_with_tilt(loop, sr, target, strength=E.EQ_STRENGTH, max_db=E.EQ_MAX_DB):
    """Favourites + cab tilt, then the rumble under ~30 Hz out: the Canter idle line sits at 23 Hz and carried 79% of the
    energy, so the loudness match (done right after, on the whole signal) left the audible part ~7 dB too quiet and
    almost nothing for a phone speaker. Circular FFT: the loop stays seamless."""
    y, gain = _orig_eq(loop, sr, [t + d for t, d in zip(target, _tilt)], strength, max_db)
    Y = np.fft.rfft(y)
    f = np.maximum(np.fft.rfftfreq(len(y), 1.0 / sr), 1.0)
    lo, hi = SUB_CUT_HZ
    g_db = np.interp(np.log(f), [np.log(lo), np.log(hi)], [-30.0, 0.0])
    return np.fft.irfft(Y * 10 ** (g_db / 20.0), n=len(y)), gain


E.eq_to_profile = _eq_with_tilt
# cab: base voice it replaces (loudness reference and the voice the game plays it as), cylinders it is tuned as, and per
# role (idle / on / off) the source clip: (clip id, line hint in Hz, M, resonance factor) as in el_engine_t404.VOICES.
CABS = {
    # --scan: idle lopes at 10.3 Hz (~ the crank rate) with a line at 41.5 Hz (= the firing rate); load: line 75.9 Hz and
    # knock 19.1 Hz = 4 x crank (half the V8 firing rate, like v8_on_c); lifted: harmonic series on 42.9 Hz, knock 11.5 Hz
    "americana": {"base": "i6", "cyl": 8,
                  "idle": ("americana_idle_a", 41.5, 1.0, 1.0), "on": ("americana_on_a", 75.9, 0.5, 1.0),
                  "off": ("americana_off_a", 42.0, 0.5, 1.0)},
    # idle: knock 18.2 Hz, lines 54 / 105 Hz (54 = firing); load: bright (centre 1.6 kHz), weak lines 147 / 165 Hz =
    # 2 x firing; lifted: lines 135-157 Hz
    "jac": {"base": "i6", "cyl": 6,
            "idle": ("jac_idle_a", 54.0, 1.0, 1.0), "on": ("jac_on_a", 165.5, 2.0, 1.0), "off": ("jac_off_a", 146.5, 2.0, 1.0)},
    # the 4 curta clips (a and b, lote 3) all came out dark; kept: idle a, load a (knock 97.5 Hz over a 25.6 Hz line,
    # tuned with that line on HALF the firing rate: sped up, nervous), lifted b (line 114.7 Hz = firing, knock 36.8 Hz =
    # crank). Resonances 30% up (short pipe: nasal). Not used: curta_off_a, curta_idle_b, curta_on_b (darker)
    "curta": {"base": "i6", "cyl": 6,
              "idle": ("curta_idle_a", 42.5, 1.0, 1.3), "on": ("curta_on_a", 25.6, 0.5, 1.28),
              "off": ("curta_off_b", 114.7, 1.0, 1.3)},
    # load = take b (lote 3): line 44.7 Hz = half firing (knock 29.9 Hz = crank). Not used: flat_wide_on_a (only bass)
    "flat_wide": {"base": "i6", "cyl": 6,
                  "idle": ("flat_wide_idle_a", 28.6, 1.0, 1.0), "on": ("flat_wide_on_b", 44.7, 0.5, 1.0),
                  "off": ("flat_wide_off_a", 39.8, 0.5, 1.0)},
    # idle: harmonic series on 30.5 Hz (= firing); load: knock 131 Hz over a line at a quarter of it (33 Hz), tuned with
    # the line on HALF the firing rate (the knock lands on 2 x firing; a quarter would slow the clip down to x0.38);
    # lifted: line 34.4 Hz, same rule. Resonances 15% up (metallic, ringing pipe)
    "flat_quad": {"base": "i6", "cyl": 6,
                  "idle": ("flat_quad_idle_a", 30.5, 1.0, 1.15), "on": ("flat_quad_on_a", 33.0, 0.5, 1.15),
                  "off": ("flat_quad_off_a", 34.4, 0.5, 1.15)},
    # light truck (4 cyl., replaces i4): idle cluster at 26 Hz; load line 30.5 Hz (knock 15.4 Hz = half): M = 1, so the
    # high points are sped up a lot (x2.7 at 2500 rpm: the buzzy, highest cab); lifted = take b (lote 4, line 84.5 Hz,
    # on 2 x firing). Resonances 20% up (small engine, tin cab). Not used: canter_off_a (only bass, as i4_off in T-404)
    "canter": {"base": "i4", "cyl": 4,
               "idle": ("canter_idle_a", 26.7, 1.0, 1.2), "on": ("canter_on_a", 30.5, 1.0, 1.2),
               "off": ("canter_off_b", 84.5, 2.0, 1.2)},
}
# per source clip (strength, max dB) when the clip is far from the favourites' shape (overrides EQ_STRENGTH_CAB)
EQ_CLIP_CAB = {"flat_wide_idle_a": (0.7, 12.0), "flat_wide_off_a": (0.7, 12.0)}
_orig_syn_rms = E.syn_rms_db


def _syn_rms(voice, kind, point):
    """Loudness reference: the synthesized loop of the voice the cab replaces (the game mix stays balanced)."""
    if voice.startswith("cab_"):
        voice = CABS[voice[4:]]["base"]
    return _orig_syn_rms(voice, kind, point)


E.syn_rms_db = _syn_rms


def register(cab):
    c = CABS[cab]
    E.VOICES["cab_" + cab] = {"cyl": c["cyl"], "idle": c["idle"], "on": c["on"], "off": c["off"]}
    for role in ("idle", "on", "off"):
        E.EQ_CLIP[c[role][0]] = EQ_CLIP_CAB.get(c[role][0], (EQ_STRENGTH_CAB, EQ_MAX_DB_CAB))
    _tilt[:] = [float(v) for v in TILT.get(cab, [0] * 9)]


def roll_to_zero(loop):
    """Rotate the (circular, seamless) loop so it starts at the gentlest upward zero crossing: the circular EQ and the
    limiter run after the loop window was chosen, so its start is no longer a zero crossing (curta_on_1400 had a step
    of 2.1 x the loop's own at the wrap). A rotation changes nothing else."""
    zc = np.where((loop[:-1] <= 0) & (loop[1:] > 0))[0]
    if not len(zc):
        return loop
    k = int(zc[np.argmin(loop[zc + 1] - loop[zc])]) + 1
    return np.roll(loop, -k)


def octave_profile(x, sr):
    return [round(float(v), 1) for v in E.octave_db(x, sr)]


def centroid(x, sr):
    freqs, P = welch(x, sr)
    m = (freqs >= 31) & (freqs < 12000)
    return float(np.sum(freqs[m] * P[m]) / (np.sum(P[m]) + 1e-20))


def md5(path):
    with open(path, "rb") as f:
        return hashlib.md5(f.read()).hexdigest()


def scan():
    E.decode_sources()
    wav = os.path.join(E.WORK, "wav")
    ref = os.path.join(ROOT, "audio_src", "engine_t404", "wav")
    print("clipe              RMS    linhas graves Hz(dB)                    ritmo 300-3k   centro  bandas 31/62/125/250/500/1k/2k/4k/8k")
    files = [(wav, f) for f in sorted(os.listdir(wav))]
    files += [(ref, f + ".wav") for f in ("i6_idle_a", "i6_high_b", "i6_off_b", "v8_on_c", "i4_on_b") if os.path.exists(os.path.join(ref, f + ".wav"))]
    for d, f in files:
        x, sr = ap.read_wav(os.path.join(d, f))
        x = x - np.mean(x)
        rate, clear = E.env_rate(x, sr)
        print("%-16s %6.1f   %-40s %5.1f Hz x%-4.0f %5.0f  %s" % (
            ("*" if d == ref else "") + f[:-4], 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12),
            "  ".join("%.1f(%.0f)" % q for q in E.low_lines(x, sr)), rate, clear, centroid(x, sr),
            " ".join("%5.1f" % v for v in E.octave_db(x, sr))))


def main():
    a = sys.argv[1:]

    def opt(k, d):
        return a[a.index(k) + 1] if k in a else d
    if "--scan" in a:
        scan()
        return
    cabs = opt("--cabs", ",".join(CABS)).split(",")
    loops_wav = os.path.join(E.WORK, "loops")
    back = os.path.join(E.WORK, "ogg_decoded")
    os.makedirs(loops_wav, exist_ok=True)
    os.makedirs(os.path.join(DOC, "loops"), exist_ok=True)
    info_path = os.path.join(E.WORK, "build_info.json")
    info = {}
    if os.path.exists(info_path):
        with open(info_path, encoding="utf-8") as f:
            info = json.load(f)
    names = []
    for cab in cabs:
        register(cab)
    if "--measure" not in a:
        E.decode_sources()
        for cab in cabs:
            register(cab)                                   # this cab's EQ tilt
            voice = "cab_" + cab
            v = E.VOICES[voice]
            srcs = {role: E.Source(*v[role][:2]) for role in ("idle", "on", "off")}
            for role, s in srcs.items():
                print("fonte %-10s %-4s %-18s linha %.1f Hz (pista %.1f), varia %.1f st" % (cab, role, s.clip, s.f0, s.hint, s.wander))
            for point in E.POINTS:
                for kind in ("off", "on"):
                    name = "el_cab_%s_%s_%d" % (cab, kind, point)
                    role = "idle" if point == E.POINTS[0] else kind
                    loop, inf = E.build(srcs[role], voice, kind, point, v[role][2], v[role][3])
                    loop = roll_to_zero(loop)
                    ap.write_wav(os.path.join(loops_wav, name + ".wav"), loop, E.OUT_SR)
                    E.check_png(os.path.join(DOC, "loops", name + "_check.png"), loop, E.OUT_SR, inf["f_fire"],
                                "%s  %s  X%.2f  LINHA = %g X IGNICAO" % (name.upper(), inf["clip"].upper(), inf["ratio"], inf["m"]))
                    inf["cab"], inf["voice"] = cab, voice
                    info[name] = inf
                    names.append(name)
        with open(info_path, "w", encoding="utf-8") as f:
            json.dump(info, f, indent=1)
        print(E.run_blender("wav_to_ogg_t404.py", [loops_wav, E.ENG, back, str(E.OGG_BITRATE)] + names).strip().splitlines()[-1])
    else:
        names = sorted(n for n in info if info[n]["cab"] in cabs)
        E.run_blender("wav_to_ogg_t404.py", [loops_wav, E.ENG, back, "0"] + names)
    old = {}
    if os.path.exists(REPORT):
        with open(REPORT, encoding="utf-8") as f:
            old = {q["name"]: q for q in json.load(f)["loops"]}
    bad = 0
    for name in sorted(names):
        inf = info[name]
        kind, point = name.split("_")[-2], int(name.split("_")[-1])
        x, sr = ap.read_wav(os.path.join(back, name + ".wav"))
        src_x, _ = ap.read_wav(os.path.join(loops_wav, name + ".wav"))
        r = E.measure(name, x, sr, inf["voice"], kind, point, inf["m"])
        r.update({"cab": inf["cab"], "base_voice": CABS[inf["cab"]]["base"], "samples": len(x), "samples_wav": len(src_x),
                  "source": inf["clip"], "stretch": round(inf["ratio"], 3), "centroid_hz": round(centroid(x, sr), 1),
                  "octaves_db": octave_profile(x, sr), "bytes": os.path.getsize(os.path.join(E.ENG, name + ".ogg")),
                  "md5": md5(os.path.join(E.ENG, name + ".ogg"))})
        r["ok"] = bool(r["ok"] and r["samples"] == r["samples_wav"])
        bad += 0 if r["ok"] else 1
        old[name] = r
        print("%-26s %-17s x%.2f  linha %6.1f Hz = %g x ign %5.1f (%+.2f%%)  deriva %.2f  emenda %.2f/%.2f  RMS %.1f (ref %.1f)  centro %4.0f  %4.1f KB  %s" % (
            name, r["source"], r["stretch"], r["line_hz"], r["m"], r["firing_hz"], r["line_err_pct"], r["drift_st"],
            r["seam_jump"], r["seam_flux"], r["rms_db"], r["syn_rms_db"], r["centroid_hz"], r["bytes"] / 1024.0,
            "CONFERE" if r["ok"] else "NAO CONFERE"))
    loops = [old[k] for k in sorted(old)]
    with open(REPORT, "w", encoding="utf-8") as f:
        json.dump({"task": "T-505", "tool": "tools/el_cab_t505.py", "sample_rate": E.OUT_SR, "loops": loops}, f, indent=1)
        f.write("\n")
    with open(os.path.join(DOC, "loops_log.txt"), "w", encoding="utf-8") as f:
        for q in loops:
            f.write("%-26s %-17s x%.2f  linha %6.1f Hz = %g x ignicao %5.1f (%+.2f%%)  deriva %.2f st  emenda %.2f / %.2f  RMS %.1f (ref %.1f)  centro %4.0f Hz  %5.1f KB  %s\n" % (
                q["name"], q["source"], q["stretch"], q["line_hz"], q["m"], q["firing_hz"], q["line_err_pct"], q["drift_st"],
                q["seam_jump"], q["seam_flux"], q["rms_db"], q["syn_rms_db"], q["centroid_hz"], q["bytes"] / 1024.0,
                "CONFERE" if q["ok"] else "NAO CONFERE"))
    print("NAO CONFERE: %d de %d; peso dos .ogg das cabines: %.2f MB" % (bad, len(names), sum(q["bytes"] for q in loops) / 1e6))


if __name__ == "__main__":
    main()
