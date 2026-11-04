#!/usr/bin/env python
"""T-292/T-294: compares voices by pitch, melody and TIMBRE, to check each character is a different speaker and not
the same voice in another mood. No API call, no credits. Needs numpy (system Python, without -I).

    python tools/voice_compare.py                         # every chosen.wav, nearest neighbour of each voice (T-292)
    python tools/voice_compare.py --new boss_m50,cool_f30 # also the 3 Voice Design previews of these voices
    python tools/voice_compare.py --ref                   # T-294: reference stats from the library previews
    python tools/voice_compare.py --calibrate             # T-294: same person (2 halves) x different people
    python tools/voice_compare.py --matrix                # T-294: pairwise matrix of the voices in use, per gender
    python tools/voice_compare.py --matrix --v2           # ... of the candidates (_v2) and old x new
    python tools/voice_compare.py --library male --top 40 # T-294: library voices ranked by distance to the ones in use

Numbers: F0 = median pitch (Hz); melodia = IQR of the pitch in semitones (low = monotone); aspereza = YIN
aperiodicity (higher = rougher/breathier); timbre = cosine distance of the mean MFCCs 1..12. T-292 standardized the
MFCCs across the files being compared (relative, changes with the set). T-294 standardizes with a FIXED reference: the
mean/std of the library previews of the same gender (tools/voice_timbre_ref.json, `--ref`), so a number means the same
in every run: 0 = same colour, ~1 = unrelated voices. `--calibrate` shows where "the same person" falls (the two halves
of one recording) against two different people. Coarse check, not an ear: Marco decides.
"""
import argparse
import glob
import json
import os
import sys
import wave

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from gen_voices import OUT, RAW, f0_stats, run_post  # noqa: E402

REF_JSON = os.path.join(HERE, "voice_timbre_ref.json")
LIB = os.path.join(RAW, "library")
CACHE = os.path.join(RAW, "features_t294.json")
OUT_V2 = os.path.join(os.path.dirname(OUT), "voices_v2")
WAV_CACHE = os.path.join(RAW, "wav_t294")
MALE = ["yankii_m35", "oyaji_m60", "reigi_m30", "aniki_m40", "boss_m50", "leader_m35", "rookie_m18"]
FEMALE = ["anego_f30", "reigi_f32", "cool_f30", "fierce_f20", "gentle_f18"]


def read_wav(path):
    with wave.open(path, "rb") as w:
        rate = w.getframerate()
        pcm = w.readframes(w.getnframes())
    return pcm, rate


def mfcc_frames(x, rate, n_mels=40, n_coef=13):
    n, hop = 1024, 256
    win = np.hanning(n)
    if len(x) < n + hop:
        return np.zeros((0, n_coef - 1))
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
    return (logmel @ dct.T)[:, 1:]                           # drop c0 (loudness)


def mfcc_mean(pcm, rate):
    x = np.frombuffer(pcm, dtype="<i2").astype(np.float64) / 32768.0
    return mfcc_frames(x, rate).mean(axis=0)


def describe(path):
    pcm, rate = read_wav(path)
    f0, ap, spread = f0_stats(pcm, rate)
    return {"f0": f0, "ap": ap, "spread": spread, "mfcc": mfcc_mean(pcm, rate)}


# ---------- T-294: cached features of many files (several files of one voice are pooled) ----------

_cache = None


def features(path, pitch=True):
    """MFCC frame sum/count (pooled over files) + F0 stats of one WAV, cached by path + mtime."""
    global _cache
    if _cache is None:
        _cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}
    k = os.path.abspath(path)
    st = os.path.getmtime(path)
    c = _cache.get(k)
    if c and c["mtime"] == st and (c.get("f0") is not None or not pitch):
        return c
    pcm, rate = read_wav(path)
    x = np.frombuffer(pcm, dtype="<i2").astype(np.float64) / 32768.0
    fr = mfcc_frames(x, rate)
    half = len(x) // 2
    a, b = mfcc_frames(x[:half], rate), mfcc_frames(x[half:], rate)
    c = {"mtime": st, "sum": fr.sum(axis=0).tolist(), "n": int(len(fr)),
         "half_a": a.mean(axis=0).tolist() if len(a) else None, "half_b": b.mean(axis=0).tolist() if len(b) else None,
         "secs": round(len(x) / rate, 2), "f0": None}
    if pitch:  # pitch on the first 12 s only (YIN in numpy is slow; enough for a median and a spread)
        f0, ap, spread = f0_stats(pcm[:rate * 12 * 2], rate)
        c.update({"f0": f0, "ap": ap, "spread": spread})
    _cache[k] = c
    return c


def save_cache():
    if _cache is not None:
        with open(CACHE, "w", encoding="utf-8") as f:
            json.dump(_cache, f)


def pooled(paths):
    fs = [features(p) for p in paths]
    n = sum(f["n"] for f in fs)
    mf = np.sum([f["sum"] for f in fs], axis=0) / max(n, 1)
    w = [f["secs"] for f in fs]
    avg = lambda k: float(np.average([f[k] for f in fs], weights=w))  # noqa: E731
    return {"mfcc": mf, "f0": avg("f0"), "ap": avg("ap"), "spread": avg("spread"), "files": len(fs),
            "secs": round(sum(w), 1)}


def ogg_to_wav(oggs):
    """Game .ogg (44.1 kHz) -> 24 kHz WAV cache in audio_src/voices/wav_t294 (one Blender run)."""
    jobs, out = [], []
    for p in oggs:
        rel = os.path.relpath(p, os.path.dirname(OUT)).replace(os.sep, "__")
        w = os.path.join(WAV_CACHE, rel[:-4] + ".wav")
        out.append(w)
        if not os.path.exists(w) or os.path.getmtime(w) < os.path.getmtime(p):
            jobs.append({"src": p, "dst": w, "wav": True})
    for i in range(0, len(jobs), 80):
        run_post(jobs[i:i + 80])
    return out


def gender_of(vid):
    return "female" if "_f" in vid else "male"


def ref():
    if not os.path.exists(REF_JSON):
        sys.exit("sem %s: rode --ref (precisa das prévias: tools/voice_library.py --fetch)" % REF_JSON)
    with open(REF_JSON, encoding="utf-8") as f:
        r = json.load(f)
    return {g: (np.array(r[g]["mean"]), np.array(r[g]["std"])) for g in ("male", "female")}


def tdist(a, b, g, R):
    mu, sd = R[g]
    za, zb = (a - mu) / sd, (b - mu) / sd
    return float(1.0 - za @ zb / max(np.linalg.norm(za) * np.linalg.norm(zb), 1e-12))


def library_rows():
    with open(os.path.join(LIB, "listing.json"), encoding="utf-8") as f:
        rows = json.load(f)
    from voice_library import usable
    return [v for v in rows if usable(v) and os.path.exists(os.path.join(LIB, "wav", v["voice_id"] + ".wav"))]


def lib_wav(vid):
    return os.path.join(LIB, "wav", vid + ".wav")


def make_ref():
    out = {}
    for g in ("male", "female"):
        vs = [v for v in library_rows() if v["gender"] == g]
        m = np.array([np.array(features(lib_wav(v["voice_id"]), pitch=False)["sum"]) /
                      max(features(lib_wav(v["voice_id"]), pitch=False)["n"], 1) for v in vs])
        out[g] = {"n": len(vs), "mean": m.mean(axis=0).round(5).tolist(), "std": m.std(axis=0).round(5).tolist()}
        print("referência %s: %d prévias da biblioteca (ja-JP)" % (g, len(vs)))
    save_cache()
    out["_about"] = ("T-294: média e desvio das MFCC 1..12 (média por arquivo) das prévias da biblioteca do ElevenLabs "
                     "em japonês, por gênero. tools/voice_compare.py usa para a distância de timbre fixa.")
    with open(REF_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, indent=1)
        f.write("\n")


def calibrate():
    R = ref()
    for g in ("male", "female"):
        vs = [v for v in library_rows() if v["gender"] == g]
        same, diff = [], []
        hs = []
        for v in vs:
            f = features(lib_wav(v["voice_id"]), pitch=False)
            if f["half_a"] and f["half_b"] and f["secs"] >= 8:
                hs.append((np.array(f["half_a"]), np.array(f["half_b"])))
        for i, (a, b) in enumerate(hs):
            same.append(tdist(a, b, g, R))
            j = (i * 7 + 3) % len(hs)
            if j != i:
                diff.append(tdist(a, hs[j][1], g, R))
        q = lambda xs: " ".join("%.2f" % np.percentile(xs, p) for p in (10, 50, 90))  # noqa: E731
        print("%s: mesma pessoa (2 metades da prévia, %d) p10/p50/p90 = %s | pessoas diferentes (%d) = %s | "
              "diferentes abaixo de 0,8: %.0f%%" % (g, len(same), q(same), len(diff), q(diff),
                                                     100.0 * np.mean(np.array(diff) < 0.8)))
    save_cache()


def current_sources(use_lines):
    """voice -> list of WAVs: the calm Voice Design preview (chosen.wav) and, with use_lines, every game line."""
    src = {}
    for vid in MALE + FEMALE:
        p = os.path.join(RAW, "design", vid, "chosen.wav")
        files = [p] if os.path.exists(p) else []
        if use_lines:
            files += ogg_to_wav(sorted(glob.glob(os.path.join(OUT, vid, "*.ogg"))))
        if files:
            src[vid] = files
    return src


def v2_sources():
    src = {}
    for d in sorted(glob.glob(os.path.join(OUT_V2, "*"))):
        vid = os.path.basename(d)
        files = ogg_to_wav(sorted(glob.glob(os.path.join(d, "*.ogg"))))
        prev = os.path.join(RAW, "library", "chosen", vid + ".wav")
        if os.path.exists(prev):
            files = [prev] + files
        if files:
            src[vid + "_v2"] = files
    return src


def print_matrix(names, items, g, R, title):
    print("\n== %s (%s) ==" % (title, "masculinas" if g == "male" else "femininas"))
    print("%-14s %6s %8s %9s %6s" % ("voz", "F0 Hz", "melodia", "aspereza", "s"))
    for k in names:
        it = items[k]
        print("%-14s %6.0f %6.1f st %9.3f %6.1f" % (k, it["f0"], it["spread"], it["ap"], it["secs"]))
    w = max(len(k) for k in names)
    print(" " * (w + 1) + " ".join("%6s" % k[:6] for k in names))
    pairs = []
    for i, a in enumerate(names):
        row = []
        for j, b in enumerate(names):
            d = tdist(items[a]["mfcc"], items[b]["mfcc"], g, R)
            row.append("   -  " if i == j else "%6.2f" % d)
            if j > i:
                pairs.append((d, a, b))
        print("%-*s %s" % (w, a, " ".join(row)))
    pairs.sort()
    low = [p for p in pairs if p[0] < 0.8]
    print("pares abaixo de 0,80 (%d de %d): %s" % (len(low), len(pairs),
                                                  ", ".join("%s~%s %.2f" % (a, b, d) for d, a, b in low) or "nenhum"))
    return pairs


def matrix(use_lines, with_v2):
    R = ref()
    src = current_sources(use_lines)
    if with_v2:
        v2 = v2_sources()
        src.update(v2)
    items = {k: pooled(v) for k, v in src.items()}
    for g in ("male", "female"):
        cur = [k for k in items if gender_of(k) == g and not k.endswith("_v2")]
        new = [k for k in items if gender_of(k) == g and k.endswith("_v2")]
        if not with_v2:
            print_matrix(cur, items, g, R, "vozes em uso" + (" (prévia calma + falas do jogo)" if use_lines else
                                                              " (prévia calma do Voice Design)"))
            continue
        if new:
            stay = [k for k in cur if k + "_v2" not in items]   # voices with no candidate stay in the game
            print_matrix(new + stay, items, g, R, "candidatas _v2 + as que ficam (%s)" % (", ".join(stay) or "nenhuma"))
            print("antiga x nova do mesmo personagem: " + ", ".join(
                "%s %.2f" % (k[:-3], tdist(items[k]["mfcc"], items[k[:-3]]["mfcc"], g, R)) for k in new if k[:-3] in items))
            print("nova x vozes antigas que ficam (mais perto): " + ", ".join(
                "%s->%s %.2f" % ((k,) + min(((o, tdist(items[k]["mfcc"], items[o]["mfcc"], g, R)) for o in cur if o != k[:-3]),
                                           key=lambda t: t[1])) for k in new))
    save_cache()


def rank_library(g, top, exclude):
    R = ref()
    cur = {k: pooled(v) for k, v in current_sources(False).items() if gender_of(k) == g}
    rows = [v for v in library_rows() if v["gender"] == g and v["voice_id"] not in exclude]
    out = []
    for v in rows:
        f = pooled([lib_wav(v["voice_id"])])
        near = min((tdist(f["mfcc"], c["mfcc"], g, R), k) for k, c in cur.items())
        out.append((near[0], near[1], v, f))
    save_cache()
    out.sort(key=lambda t: -t[0])
    print("%-22s %5s %5s %5s %5s  %-12s %-8s %-10s %-14s %-20s %s" % ("library voice_id", "dist", "F0", "mel", "asp", "mais perto",
                                                               "idade", "sotaque", "estilo", "uso", "clonada"))
    for d, k, v, f in out[:top]:
        print("%-22s %5.2f %5.0f %5.1f %5.3f  %-12s %-8s %-10s %-14s %-20s %d" % (
            v["voice_id"], d, f["f0"], f["spread"], f["ap"], k, v["age"], v["accent"], v["descriptive"], v["use_case"],
            v.get("cloned_by_count") or 0))


def legacy(new):
    ddir = os.path.join(RAW, "design")
    items = {}
    for vid in sorted(os.listdir(ddir)):
        p = os.path.join(ddir, vid, "chosen.wav")
        if os.path.exists(p):
            items[vid] = describe(p)
    for vid in [v for v in new.split(",") if v]:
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


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--new", default="", help="vozes cujas 3 prévias entram na comparação")
    ap.add_argument("--ref", action="store_true", help="refaz a referência fixa a partir das prévias da biblioteca")
    ap.add_argument("--calibrate", action="store_true")
    ap.add_argument("--matrix", action="store_true")
    ap.add_argument("--lines", action="store_true", help="com --matrix: soma as falas do jogo à prévia calma")
    ap.add_argument("--v2", action="store_true", help="com --matrix: candidatas em game/assets/audio/voices_v2")
    ap.add_argument("--library", default="", help="male|female: biblioteca ordenada pela distância às vozes em uso")
    ap.add_argument("--top", type=int, default=40)
    ap.add_argument("--exclude", default="")
    args = ap.parse_args()
    if args.ref:
        make_ref()
    elif args.calibrate:
        calibrate()
    elif args.matrix:
        matrix(args.lines, args.v2)
    elif args.library:
        rank_library(args.library, args.top, set(args.exclude.split(",")))
    else:
        legacy(args.new)


if __name__ == "__main__":
    main()
