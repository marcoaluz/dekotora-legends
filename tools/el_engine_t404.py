"""T-404: the NEW engine loops (el_<voz>_<on|off>_<rpm>.ogg) = ElevenLabs clips RETUNED to the exact firing rate.

ElevenLabs cannot hold a given RPM (docs/audio_t220/analise.txt: the old loops sat at 27-77 Hz at any RPM), but its clips
do have a stable low "line" (hum / knock rate) and a believable truck timbre. So, per loop:
  1. track that line every 10 ms inside a window around a hint measured per clip (t260_engine_lib.rpm_track);
  2. order-tracking resample (t260_engine_lib.warp_run): the line lands EXACTLY on M x firing frequency of the game's
     RPM point (firing = rpm x cylinders / 120; M = 1 when the stretch allows it, else 2 or 1/2: a harmonic or the
     half-order of the same engine cycle, so neighbouring points stay in tune while the game crossfades them);
  3. move the resonances back (formant_shift: the resample moved them by the same ratio);
  4. choose the loop window with the best head/tail match, crossfade, start at a zero crossing;
  5. tone: octave bands moved part of the way to the average of the sounds Marco picked (docs/audio_t298/analise.txt);
  6. loudness = the synthesized loop of the same voice/kind/point (the game's mix and the exhaust effects stay balanced);
  7. measure (line x expected, drift, seam, level) -> docs/audio_t404/loops_log.txt + game/data/audio/el_engine_t404.json.
The game keeps ALL its rules on top (DieselMix, EngineEvents, ExhaustFx): only the 10 ON/OFF loops per voice change.

    python -P tools/el_engine_t404.py --scan                    # decode + measure every source clip (choose the hints)
    python -P tools/el_engine_t404.py [--voices i6,i6t,v8,i4]   # build WAV loops + OGG + report
    python -P tools/el_engine_t404.py --measure                 # only re-measure the OGGs already in the game
Needs Blender for mp3 -> wav and wav -> ogg (env BLENDER, tools/env.sh). Sources: audio_backup/t404_fontes/*.mp3.
"""
import hashlib
import json
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402
import t260_engine_lib as L  # noqa: E402
from audio_t220_analyze import welch  # noqa: E402
from cut_loops import check_png  # noqa: E402

ROOT = os.path.dirname(HERE)
SRC_DIR = os.path.join(ROOT, "audio_backup", "t404_fontes")
WORK = os.path.join(ROOT, "audio_src", "engine_t404")
ENG = os.path.join(ROOT, "game", "assets", "audio", "engines")
DOC = os.path.join(ROOT, "docs", "audio_t404")
REPORT = os.path.join(ROOT, "game", "data", "audio", "el_engine_t404.json")
OUT_SR = 32000
POINTS = [700, 1000, 1400, 1900, 2500]
LOOP_S = 3.2
EDGE_S = 0.35
RATIO_MIN, RATIO_MAX = 0.42, 2.35   # slower / faster than generated (resonances moved back afterwards)
OGG_BITRATE = 72000
# M (line = M x firing) and its penalty in the choice: 1 = the line IS the firing frequency, used whenever the stretch
# is in range (neighbouring points with different M would cross an octave while the game crossfades them)
M_PEN = {1.0: 0.0, 0.5: 0.7, 2.0: 0.7}
# Average octave profile of Marco's 8 favourites (docs/audio_t298/analise.txt), dB per octave band, loud and idle.
BANDS = [(31, 62), (62, 125), (125, 250), (250, 500), (500, 1000), (1000, 2000), (2000, 4000), (4000, 8000), (8000, 12000)]
FAV_LOUD = [-14.2, -10.7, -7.8, -7.8, -8.0, -10.5, -15.2, -18.6, -26.1]
FAV_IDLE = [-14.8, -8.9, -8.2, -8.2, -7.2, -13.1, -19.9, -30.7, -45.0]
EQ_STRENGTH = 0.6
EQ_MAX_DB = 8.0
# per source clip: (strength, max dB) when the clip is far from the favourites' shape. v8_on_c is very dark (31-62 Hz
# band at -2 dB, 2 kHz at -31): with the default EQ its loops had a 160-235 Hz centroid (synthesized V8: 290-400)
EQ_CLIP = {"v8_on_c": (1.0, 12.0)}
# voice: cylinders and, per role (idle / on / off), the source clip: (clip id, line hint in Hz, M, resonance factor).
#   hint = the clip's steady low line, measured with --scan (the tracker only looks around it);
#   M    = what that line is in the engine: 1 = the firing frequency; 0.5 = half of it (the V8 clips carry their weight on
#          the half-firing line, like the game's synthesized V8); None = chosen per point (1 whenever the stretch allows);
#   resonance factor: 1 = as generated; > 1 = resonances moved up (smaller engine / pipe) when a clip of another engine
#          is reused.
VOICES = {
    "i6": {"cyl": 6, "idle": ("i6_idle_a", 24.5, 1.0, 1.0), "on": ("i6_high_b", 95.0, 1.0, 1.0), "off": ("i6_off_b", 65.5, 1.0, 1.0)},
    # tuned 6 cyl.: its own idle and load clips; lifted = the 6 cyl. burble with the resonances 12% up (the two "off" clips
    # generated for it, i6t_off_a / i6t_off_b, came out as a single-note hum at 120-140 Hz: measured, not used)
    "i6t": {"cyl": 6, "idle": ("i6t_idle_a", 41.0, 1.0, 1.0), "on": ("i6t_on_a", 113.7, 1.0, 1.0), "off": ("i6_off_b", 65.5, 1.0, 1.12)},
    # V8: the idle clip lopes at 14.1 Hz and its strongest line (70.4 Hz) is the 5th harmonic of that: it lands on 5 x the
    # crank rate (= 1.25 x firing); load and lifted clips have their line on HALF the firing rate at every point
    # T-418: load = v8_on_c (line 52.2 Hz with its harmonic 104.7 at -6 dB, knock rate 13 Hz = a quarter of the line);
    #   v8_on_a (T-404) had a strong line OUTSIDE the harmonic series (143.8 Hz, -1 dB) and broadband rasp: bass
    #   periodicity 0.23 -> 0.75 (tools/audio_t414_compare.py). v8_off_b (lote 5) was measured and NOT used (0.35 < 0.52).
    "v8": {"cyl": 8, "idle": ("v8_idle_a", 70.4, 1.25, 1.0), "on": ("v8_on_c", 52.2, 0.5, 1.0), "off": ("v8_off_a", 48.9, 0.5, 1.0)},
    # light truck (4 cyl.): lifted = the 6 cyl. burble with the resonances 15% up (i4_off_a / i4_off_b are all below
    # 250 Hz: measured, not used; i4_on_a has its line too low for the high points: replaced by i4_on_b)
    "i4": {"cyl": 4, "idle": ("i4_idle_a", 33.4, 1.0, 1.0), "on": ("i4_on_b", 57.5, 1.0, 1.0), "off": ("i6_off_b", 65.5, 1.0, 1.15)},
}


def run_blender(script, args):
    blender = os.environ.get("BLENDER", "D:/Blender/blender.exe")
    r = subprocess.run([blender, "-b", "--factory-startup", "-P", os.path.join(HERE, script), "--"] + args,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
    return r.stdout


def decode_sources():
    """mp3 -> wav (once): audio_src/engine_t404/wav/<clip>.wav."""
    out = os.path.join(WORK, "wav")
    os.makedirs(out, exist_ok=True)
    todo = []
    for f in sorted(os.listdir(SRC_DIR)):
        if f.endswith(".mp3"):
            w = os.path.join(out, f[:-4] + ".wav")
            if not os.path.exists(w) or os.path.getmtime(w) < os.path.getmtime(os.path.join(SRC_DIR, f)):
                todo.append(os.path.join(SRC_DIR, f))
    if todo:
        run_blender("audio_decode.py", [out] + todo)
    return out


def octave_db(x, sr):
    """Octave band levels in dB relative to the 31 Hz-12 kHz total."""
    freqs, P = welch(x, sr)
    tot = P[(freqs >= 31) & (freqs < 12000)].sum() + 1e-20
    return [10 * np.log10(P[(freqs >= a) & (freqs < b)].sum() / tot + 1e-12) for a, b in BANDS]


def low_lines(x, sr, n=4):
    """Strongest spectral lines between 15 and 300 Hz: [(hz, dB relative to the strongest)]."""
    lo = ap.resample(ap.fft_lowpass(x, sr, 900.0), sr, 4000)
    nfft = 1 << 15
    while nfft > len(lo):
        nfft >>= 1
    acc = np.zeros(nfft // 2 + 1)
    for s in range(0, len(lo) - nfft + 1, nfft // 4):
        acc += np.abs(np.fft.rfft(lo[s:s + nfft] * np.hanning(nfft))) ** 2
    f = np.fft.rfftfreq(nfft, 1 / 4000.0)
    db = 10 * np.log10(acc / (acc.max() + 1e-20) + 1e-12)
    pk = [(db[i], f[i]) for i in range(2, len(db) - 2) if 15 <= f[i] <= 300 and db[i] > db[i - 1] and db[i] >= db[i + 1]
          and db[i] > db[i - 2] and db[i] >= db[i + 2]]
    pk.sort(reverse=True)
    out = []
    for d, hz in pk:                                           # one entry per line (skip the side lobes)
        if all(abs(hz / o[0] - 1.0) > 0.04 for o in out):
            out.append((hz, d))
        if len(out) >= n:
            break
    return out


def env_rate(x, sr):
    """Strongest rhythm of the 300 Hz-3 kHz envelope between 8 and 200 Hz (the knock / pulse rate)."""
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1.0 / sr)
    X[(f < 300) | (f > 3000)] = 0
    env = np.abs(np.fft.irfft(X, n=len(x)))
    env = ap.resample(ap.fft_lowpass(env, sr, 400.0), sr, 1000)
    env -= np.mean(env)
    E = np.abs(np.fft.rfft(env * np.hanning(len(env))))
    fe = np.fft.rfftfreq(len(env), 1 / 1000.0)
    m = (fe >= 8) & (fe <= 200)
    i = int(np.argmax(E[m]))
    return float(fe[m][i]), float(E[m][i] / (np.median(E[m]) + 1e-12))


class Source:
    def __init__(self, clip, hint):
        x, sr = ap.read_wav(os.path.join(WORK, "wav", clip + ".wav"))
        self.clip, self.sr, self.hint = clip, sr, hint
        self.x = x - np.mean(x)
        self._aa = {}
        L.F_LO, L.F_HI = hint / 1.18, hint * 1.18                              # track only around the measured line
        self.t, self.f, self.score = L.rpm_track(self.x, sr, 6)
        e = int(EDGE_S / L.HOP_S)
        self.f0 = float(np.median(self.f[e:-e]))
        self.wander = float(12 * np.log2(np.percentile(self.f[e:-e], 95) / np.percentile(self.f[e:-e], 5)))
        self.mask = np.abs(self.f / self.f0 - 1.0) < 0.12
        self.mask[:e] = False
        self.mask[-e:] = False

    def anti_alias(self, ratio):
        """Source low-passed for a speed-up by `ratio` (cached)."""
        k = round(max(ratio, 1.0), 2)
        if k not in self._aa:
            self._aa[k] = ap.fft_lowpass(self.x, self.sr, 0.45 * OUT_SR / k)
        return self._aa[k]


def choose_m(f0, f_fire, forced=None):
    if forced:
        return forced, forced * f_fire / f0
    best = None
    for m, pen in M_PEN.items():
        r = m * f_fire / f0
        if RATIO_MIN <= r <= RATIO_MAX:
            cost = abs(np.log(r)) + pen
            if best is None or cost < best[0]:
                best = (cost, m, r)
    if best is None:                                               # nothing in range: the closest, flagged in the log
        for m, pen in M_PEN.items():
            r = m * f_fire / f0
            cost = abs(np.log(r)) + pen
            if best is None or cost < best[0]:
                best = (cost, m, r)
    return best[1], best[2]


def best_loop(seq, sr, period, want_s, xfade_s=0.04):
    """Loop window (start, length) with the best head/tail match; tail crossfaded into the head; zero crossing."""
    p = max(int(period * sr), 8)
    ref = int(0.06 * sr)
    nx = int(xfade_s * sr)
    target = int(want_s * sr)
    best = (-2.0, 0, target)
    last = len(seq) - target - 3 * p - ref - nx
    if last <= 0:
        raise ValueError("material curto demais para o loop (%.2f s)" % (len(seq) / sr))
    for s0 in range(0, last, max(int(0.1 * sr), 1)):
        head = seq[s0:s0 + ref]
        hh = np.dot(head, head) + 1e-12
        for k in range(target - 2 * p, target + 2 * p, 2):
            seg = seq[s0 + k:s0 + k + ref]
            r = float(np.dot(head, seg) / np.sqrt(hh * (np.dot(seg, seg) + 1e-12)))
            if r > best[0]:
                best = (r, s0, k)
    r, s0, n = best
    loop = seq[s0:s0 + n].copy()
    fade = np.sin(np.linspace(0, np.pi / 2, nx)) ** 2
    loop[:nx] = seq[s0:s0 + nx] * fade + seq[s0 + n:s0 + n + nx] * (1.0 - fade)   # head = continuation of the tail
    zc = np.where((loop[nx:-1] <= 0) & (loop[nx + 1:] > 0))[0]
    if len(zc):
        loop = np.roll(loop, -(zc[0] + nx + 1))
    return loop, r


def eq_to_profile(loop, sr, target, strength=EQ_STRENGTH, max_db=EQ_MAX_DB):
    """Circular FFT EQ (a seamless loop stays seamless): octave bands moved `strength` of the way to `target`."""
    have = octave_db(loop, sr)
    # compare shapes: remove the mean difference over the bands that carry the engine (62 Hz-4 kHz)
    diff = np.array(target) - np.array(have)
    diff -= np.mean(diff[1:7])
    gain = np.clip(diff * strength, -max_db, max_db)
    centres = np.array([np.sqrt(a * b) for a, b in BANDS])
    Y = np.fft.rfft(loop)
    f = np.maximum(np.fft.rfftfreq(len(loop), 1.0 / sr), 1.0)
    g = np.interp(np.log(f), np.log(centres), gain)
    g[f < 25.0] = -40.0                                            # rumble below the firing range out
    return np.fft.irfft(Y * 10 ** (g / 20.0), n=len(loop)), gain


def seam_numbers(loop, sr):
    """(jump, flux): sample step at the wrap over the loop's own 99.9th percentile step (<= 1 = the wrap has no step
    bigger than the sound already has; same measure as game/tests/test_t404_engine_el.gd, there with the game's
    decoder); spectral change across the wrap over the loop's own median frame-to-frame change (1 = like any instant)."""
    jump = abs(loop[0] - loop[-1]) / (np.percentile(np.abs(np.diff(loop)), 99.9) + 1e-12)
    n, hop = 1024, 256
    ext = np.concatenate([loop, loop[:n * 2]])
    idx = np.arange(n)[None, :] + hop * np.arange((len(ext) - n) // hop)[:, None]
    S = np.log(np.abs(np.fft.rfft(ext[idx] * np.hanning(n), axis=1)) + 1e-6)
    step = n // hop                                                # compare frames that do not overlap
    d = np.mean(np.abs(S[step:] - S[:-step]), axis=1)
    wrap = (len(loop) - n) // hop                                   # frame whose successor is across the wrap
    lo, hi = max(wrap - step, 0), min(wrap + 1, len(d))
    return float(jump), float(np.max(d[lo:hi]) / (np.median(d) + 1e-12))


def line_check(loop, sr, f_fire, m):
    """Is the strongest low line where it must be (M x firing)? Returns (hz, error in %, drift in semitones)."""
    want = m * f_fire
    L.F_LO, L.F_HI = want / 1.12, want * 1.12
    _t, f, _s = L.rpm_track(np.tile(loop, 3), sr, 6)               # the loop is periodic: tiling it is what plays
    f = f[20:-20]
    hz = float(np.median(f))
    drift = float(1.4826 * np.median(np.abs(12 * np.log2(f / hz))))  # robust spread, like tools/audio_t220_analyze.py
    return hz, (hz / want - 1.0) * 100.0, drift


def syn_rms_db(voice, kind, point):
    x, _sr = ap.read_wav(os.path.join(ENG, "syn_%s_%s_%d.wav" % (voice, kind, point)))
    return float(20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12))


def build(src, voice, kind, point, forced_m=None, formant=1.0):
    v = VOICES[voice]
    f_fire = point * v["cyl"] / 120.0
    m, r0 = choose_m(src.f0, f_fire, forced_m)
    f_line = m * f_fire
    grains, ratios = [], []
    xa = src.anti_alias(r0 * 1.12)
    for a, b in L.runs(src.mask, 40):
        y, ratio = L.warp_run(xa, src.sr, src.t, src.f, a, b, f_line, OUT_SR)
        if y is None or len(y) < OUT_SR:
            continue
        # second pass: what is left of the wander (the first track is smoothed) is flattened on the result
        L.F_LO, L.F_HI = f_line / 1.1, f_line * 1.1
        t2, f2, _s2 = L.rpm_track(y, OUT_SR, 6)
        y2, r2 = L.warp_run(y, OUT_SR, t2, f2, 0, len(t2), f_line, OUT_SR)
        if y2 is not None and len(y2) > OUT_SR:
            y, ratio = y2, ratio * r2
        y = L.formant_shift(y, OUT_SR, formant / ratio, 18.0)
        grains.append(y / (np.sqrt(np.mean(y ** 2)) + 1e-12))
        ratios.append(ratio)
    if not grains:
        raise ValueError("sem trecho estavel em %s" % src.clip)
    grains.sort(key=len, reverse=True)
    seq = grains[0] if len(grains[0]) > (LOOP_S + 1.0) * OUT_SR else L.stitch(grains, OUT_SR, 1.0 / f_line, LOOP_S + 1.5, 0.04)
    # slow loudness rider: swells flattened (the game sets the loudness by load and rpm)
    w = int(0.25 * OUT_SR)
    env = np.sqrt(np.convolve(seq ** 2, np.ones(w) / w, mode="same")) + 1e-9
    seq = seq * np.clip((np.median(env) / env) ** 0.7, 0.5, 2.0)
    period = 1.0 / min(f_line, f_fire)
    loop, match = best_loop(seq, OUT_SR, period, LOOP_S)
    loop, gain = eq_to_profile(loop, OUT_SR, FAV_LOUD if kind == "on" and point > POINTS[0] else FAV_IDLE,
                               *EQ_CLIP.get(src.clip, (EQ_STRENGTH, EQ_MAX_DB)))
    loop -= np.mean(loop)
    loop *= 10 ** (syn_rms_db(voice, kind, point) / 20.0) / (np.sqrt(np.mean(loop ** 2)) + 1e-12)
    pk = float(np.max(np.abs(loop)))
    limited = pk > 0.89
    target = 10 ** (syn_rms_db(voice, kind, point) / 20.0)
    for _i in range(4 if limited else 0):                          # soft limit the few peaks, keep the loudness
        loop = 0.89 * np.tanh(loop / 0.89)
        loop *= target / (np.sqrt(np.mean(loop ** 2)) + 1e-12)
    if limited:
        loop = np.clip(loop, -0.95, 0.95)
    return loop, {"clip": src.clip, "m": m, "ratio": float(np.mean(ratios)), "f_fire": f_fire, "f_line": f_line,
                  "match": match, "eq": [round(float(g), 1) for g in gain], "limited": limited}


def measure(name, x, sr, voice, kind, point, m):
    v = VOICES[voice]
    f_fire = point * v["cyl"] / 120.0
    hz, err, drift = line_check(x, sr, f_fire, m)
    jump, flux = seam_numbers(x, sr)
    rms = float(20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12))
    ref = syn_rms_db(voice, kind, point)
    ok = abs(err) < 1.5 and drift < 0.35 and jump < 1.5 and flux < 2.5 and abs(rms - ref) < 1.5
    return {"name": name, "voice": voice, "kind": kind, "rpm": point, "m": m, "firing_hz": round(f_fire, 2),
            "line_hz": round(hz, 2), "line_err_pct": round(err, 2), "drift_st": round(drift, 2), "seam_jump": round(jump, 2),
            "seam_flux": round(flux, 2), "rms_db": round(rms, 2), "syn_rms_db": round(ref, 2), "seconds": round(len(x) / sr, 3),
            "ok": bool(ok)}


def scan():
    decode_sources()
    wav = os.path.join(WORK, "wav")
    print("clipe            RMS    linhas graves Hz(dB)                    ritmo 300-3k   bandas 31/62/125/250/500/1k/2k/4k/8k")
    for f in sorted(os.listdir(wav)):
        x, sr = ap.read_wav(os.path.join(wav, f))
        x = x - np.mean(x)
        rate, clear = env_rate(x, sr)
        print("%-14s %6.1f   %-40s %5.1f Hz x%-4.0f  %s" % (
            f[:-4], 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12),
            "  ".join("%.1f(%.0f)" % q for q in low_lines(x, sr)), rate, clear, " ".join("%5.1f" % d for d in octave_db(x, sr))))


def md5(path):
    with open(path, "rb") as f:
        return hashlib.md5(f.read()).hexdigest()


def main():
    a = sys.argv[1:]

    def opt(k, d):
        return a[a.index(k) + 1] if k in a else d
    if "--scan" in a:
        scan()
        return
    voices = opt("--voices", ",".join(VOICES)).split(",")
    loops_wav = os.path.join(WORK, "loops")
    back = os.path.join(WORK, "ogg_decoded")
    os.makedirs(loops_wav, exist_ok=True)
    os.makedirs(os.path.join(DOC, "loops"), exist_ok=True)
    info = {}
    if "--measure" not in a:
        decode_sources()
        for voice in voices:
            srcs = {role: Source(*VOICES[voice][role][:2]) for role in ("idle", "on", "off")}
            for role, s in srcs.items():
                print("fonte %-4s %-6s %-12s linha %.1f Hz (pista %.1f), varia %.1f st" % (voice, role, s.clip, s.f0, s.hint, s.wander))
            for point in POINTS:
                for kind in ("off", "on"):
                    name = "el_%s_%s_%d" % (voice, kind, point)
                    role = "idle" if point == POINTS[0] else kind
                    loop, inf = build(srcs[role], voice, kind, point, VOICES[voice][role][2], VOICES[voice][role][3])
                    ap.write_wav(os.path.join(loops_wav, name + ".wav"), loop, OUT_SR)
                    check_png(os.path.join(DOC, "loops", name + "_check.png"), loop, OUT_SR, inf["f_fire"],
                              "%s  %s  X%.2f  LINHA = %g X IGNICAO" % (name.upper(), inf["clip"].upper(), inf["ratio"], inf["m"]))
                    info[name] = inf
        with open(os.path.join(WORK, "build_info.json"), "w", encoding="utf-8") as f:
            json.dump(info, f, indent=1)
        names = sorted(info)
        print(run_blender("wav_to_ogg_t404.py", [loops_wav, ENG, back, str(OGG_BITRATE)] + names).strip().splitlines()[-1])
    else:
        with open(os.path.join(WORK, "build_info.json"), encoding="utf-8") as f:
            info = json.load(f)
        names = sorted(n for n in info if n.split("_")[1] in voices)
        run_blender("wav_to_ogg_t404.py", [loops_wav, ENG, back, "0"] + names)      # 0 = only decode the OGGs back
    # measure what the game will play: the OGG decoded back
    old = {}
    if os.path.exists(REPORT):
        with open(REPORT, encoding="utf-8") as f:
            old = {q["name"]: q for q in json.load(f)["loops"]}
    lines, bad = [], 0
    for name in names:
        _el, voice, kind, point = name.split("_")
        x, sr = ap.read_wav(os.path.join(back, name + ".wav"))
        src_x, _ = ap.read_wav(os.path.join(loops_wav, name + ".wav"))
        r = measure(name, x, sr, voice, kind, int(point), info[name]["m"])
        r["samples"] = len(x)
        r["samples_wav"] = len(src_x)
        r["source"] = info[name]["clip"]
        r["stretch"] = round(info[name]["ratio"], 3)
        r["bytes"] = os.path.getsize(os.path.join(ENG, name + ".ogg"))
        r["md5"] = md5(os.path.join(ENG, name + ".ogg"))
        r["ok"] = bool(r["ok"] and r["samples"] == r["samples_wav"])
        bad += 0 if r["ok"] else 1
        old[name] = r
        line = "%-16s %-11s x%.2f  linha %6.1f Hz = %g x ignicao %5.1f (%+.2f%%)  deriva %.2f st  emenda %.2f / %.2f  RMS %.1f (syn %.1f)  %5.1f KB  %s" % (
            name, r["source"], r["stretch"], r["line_hz"], r["m"], r["firing_hz"], r["line_err_pct"], r["drift_st"],
            r["seam_jump"], r["seam_flux"], r["rms_db"], r["syn_rms_db"], r["bytes"] / 1024.0, "CONFERE" if r["ok"] else "NAO CONFERE")
        print(line)
        lines.append(line)
    loops = [old[k] for k in sorted(old)]
    with open(REPORT, "w", encoding="utf-8") as f:
        json.dump({"task": "T-404", "tool": "tools/el_engine_t404.py", "sample_rate": OUT_SR, "loops": loops}, f, indent=1)
        f.write("\n")
    with open(os.path.join(DOC, "loops_log.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join("%-16s %-11s x%.2f  linha %6.1f Hz = %g x ignicao %5.1f (%+.2f%%)  deriva %.2f st  emenda %.2f / %.2f  RMS %.1f (syn %.1f)  %5.1f KB  %s" % (
            q["name"], q["source"], q["stretch"], q["line_hz"], q["m"], q["firing_hz"], q["line_err_pct"], q["drift_st"],
            q["seam_jump"], q["seam_flux"], q["rms_db"], q["syn_rms_db"], q["bytes"] / 1024.0, "CONFERE" if q["ok"] else "NAO CONFERE") for q in loops) + "\n")
    print("NAO CONFERE: %d de %d; peso dos .ogg: %.2f MB" % (bad, len(names), sum(q["bytes"] for q in loops) / 1e6))


if __name__ == "__main__":
    main()
