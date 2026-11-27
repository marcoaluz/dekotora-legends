"""T-463: music loudness (EBU R128 / ITU-R BS.1770-4) and the per-track gain the game applies.

Run inside Blender (it has numpy + `aud`, which decodes mp3/ogg/wav; the PATH Python has no numpy):
    D:/Blender/blender.exe -b --factory-startup -P tools/music_loudness_t463.py -- [--write] [--self-test]

What it does (the original files of Marco are NEVER changed; it only reads them):
  1. Measures every file in game/assets/audio/music/: integrated loudness (LUFS, gated as in BS.1770-4),
     true peak (dBTP, 4x oversampling) and RMS (dBFS, the number of docs/DIAG_CELULAR_2026-11.md).
  2. Gain per track = TARGET_LUFS - LUFS, limited so the true peak stays <= PEAK_DBTP and to +-MAX_GAIN_DB.
     Silent files (the provisional `fase_prov_*`) get no entry (= 0 dB in the game).
  3. Measures the references heard together with the music (player's engine loops, wind/tyre loops, voices) and
     the 1/3-octave spectrum of music x engine x ambient: the bands where the engine/ambient cover the music are
     the ones the EQ of the Engine/Ambient buses cuts (docs/audio_t463/README.md).
  4. With --write: game/data/audio/music_gain.tres (MusicGainDef) + docs/audio_t463/medicoes.json + charts (PNG).

--self-test checks the meter on synthetic signals (1 kHz sine 0 dBFS stereo = -3.01 LUFS; pink-ish noise peak).
"""
import glob
import json
import math
import os
import sys

import aud
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import audio_plot as ap  # noqa: E402  (numpy-only PNG writer + 5x7 font)

MUSIC_DIR = os.path.join(ROOT, "game", "assets", "audio", "music")
AUDIO_DIR = os.path.join(ROOT, "game", "assets", "audio")
OUT_TRES = os.path.join(ROOT, "game", "data", "audio", "music_gain.tres")
OUT_DOCS = os.path.join(ROOT, "docs", "audio_t463")

TARGET_LUFS = -14.0
PEAK_DBTP = -1.0
MAX_GAIN_DB = 12.0
SILENT_LUFS = -60.0          # below this a file is "silent" (provisional placeholders)

# Heard together with the music in a race (all at 0 dB in their players; see the mix table in the README).
REFERENCES = {
    "engine": ["engines/el_i6_on_1900.ogg", "engines/el_i6t_on_1900.ogg", "engines/el_v8_on_1900.ogg",
               "engines/el_i4_on_1900.ogg"],
    "ambient": ["sfx/ambient/wind_speed_loop.mp3", "sfx/truck/tyre_road_loop.wav"],
    "voice": ["voices/yankii_m35/yankii_m35_01.ogg", "voices/cool_f30/cool_f30_01.ogg"],
}
# 1/3-octave centres used for the masking analysis.
THIRDS = [50, 63, 80, 100, 125, 160, 200, 250, 315, 400, 500, 630, 800, 1000, 1250, 1600, 2000, 2500, 3150, 4000,
          5000, 6300, 8000]


# ----------------------------------------------------------------------------------------------- decoding

def load(path):
    """(samples float64 [n, ch], rate)."""
    s = aud.Sound(path)
    rate = int(s.specs[0])
    d = np.asarray(s.data(), dtype=np.float64)
    if d.ndim == 1:
        d = d[:, None]
    return d, rate


# ------------------------------------------------------------------------------------------- BS.1770-4

def _biquad_impulse(b, a, n):
    """Impulse response of a biquad (direct form I), n samples (pure python: n is small)."""
    h = np.zeros(n)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(n):
        x0 = 1.0 if i == 0 else 0.0
        y0 = b[0] * x0 + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        h[i] = y0
        x2, x1 = x1, x0
        y2, y1 = y1, y0
    return h


def k_weighting_fir(rate, n=8192):
    """K-weighting (pre-filter high shelf + RLB high pass) for any rate, as an FIR of its impulse response.
    The coefficients are the BS.1770 analog prototypes re-derived for `rate` (same as libebur128/pyloudnorm)."""
    f0, g, q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    k = math.tan(math.pi * f0 / rate)
    vh = 10.0 ** (g / 20.0)
    vb = vh ** 0.4996667741545416
    a0 = 1.0 + k / q + k * k
    b1 = [(vh + vb * k / q + k * k) / a0, 2.0 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0]
    a1 = [1.0, 2.0 * (k * k - 1.0) / a0, (1.0 - k / q + k * k) / a0]
    f0, q = 38.13547087602444, 0.5003270373238773
    k = math.tan(math.pi * f0 / rate)
    a0 = 1.0 + k / q + k * k
    b2 = [1.0, -2.0, 1.0]
    a2 = [1.0, 2.0 * (k * k - 1.0) / a0, (1.0 - k / q + k * k) / a0]
    h1 = _biquad_impulse(b1, a1, n)
    h2 = _biquad_impulse(b2, a2, n)
    return np.convolve(h1, h2)[:n]


def fft_convolve(x, h):
    """Linear convolution (overlap-add with numpy FFT), output length = len(x)."""
    nh = len(h)
    block = 1 << 18
    nfft = 1 << int(math.ceil(math.log2(block + nh - 1)))
    H = np.fft.rfft(h, nfft)
    y = np.zeros(len(x) + nh - 1)
    for i in range(0, len(x), block):
        seg = x[i:i + block]
        ys = np.fft.irfft(np.fft.rfft(seg, nfft) * H, nfft)[:len(seg) + nh - 1]
        y[i:i + len(ys)] += ys
    return y[:len(x)]


def integrated_lufs(d, rate):
    """Gated integrated loudness (400 ms blocks, 75% overlap, -70 LUFS absolute and -10 LU relative gates).
    Channel weights: 1.0 for L/R (mono counts once, as in BS.1770)."""
    h = k_weighting_fir(rate)
    z = None
    blk = int(round(0.4 * rate))
    hop = int(round(0.1 * rate))
    for c in range(d.shape[1]):
        y = fft_convolve(d[:, c], h)
        sq = y * y
        cs = np.concatenate([[0.0], np.cumsum(sq)])
        starts = np.arange(0, len(y) - blk + 1, hop)
        if len(starts) == 0:
            return -math.inf
        ms = (cs[starts + blk] - cs[starts]) / blk
        z = ms if z is None else z + ms
    lk = -0.691 + 10.0 * np.log10(np.maximum(z, 1e-20))
    keep = lk > -70.0
    if not np.any(keep):
        return -math.inf
    rel = -0.691 + 10.0 * math.log10(np.mean(z[keep])) - 10.0
    keep2 = keep & (lk > rel)
    return -0.691 + 10.0 * math.log10(np.mean(z[keep2]))


def true_peak_db(d):
    """True peak (dBTP) by 4x oversampling with a windowed-sinc polyphase interpolator (49 taps per phase)."""
    taps = 12
    t = np.arange(-taps, taps + 1)
    best = float(np.max(np.abs(d)))
    for ph in (0.25, 0.5, 0.75):
        k = np.sinc(t - ph) * np.kaiser(len(t), 8.0)
        k /= k.sum()
        for c in range(d.shape[1]):
            y = np.convolve(d[:, c], k[::-1], mode="same")
            best = max(best, float(np.max(np.abs(y))))
    return 20.0 * math.log10(max(best, 1e-12))


def rms_dbfs(d):
    mono = d.mean(axis=1)
    return 20.0 * math.log10(math.sqrt(float(np.mean(mono * mono))) + 1e-12)


def third_octave_db(d, rate):
    """Average power per 1/3-octave band (dB, relative to full scale; Welch with 8192-point Hann frames)."""
    mono = d.mean(axis=1)
    win = 8192
    hann = np.hanning(win)
    acc = None
    n = 0
    for i in range(0, max(1, len(mono) - win), win // 2):
        seg = mono[i:i + win]
        if len(seg) < win:
            break
        p = np.abs(np.fft.rfft(seg * hann)) ** 2
        acc = p if acc is None else acc + p
        n += 1
    if acc is None:
        return [None] * len(THIRDS)
    acc /= n * (hann * hann).sum() * win / 2.0
    f = np.fft.rfftfreq(win, 1.0 / rate)
    out = []
    for fc in THIRDS:
        sel = (f >= fc / 2 ** (1 / 6)) & (f < fc * 2 ** (1 / 6))
        out.append(10.0 * math.log10(float(acc[sel].sum()) + 1e-20))
    return out


# ------------------------------------------------------------------------------------------------ policy

def gain_for(lufs, peak):
    """dB the game adds to a track: towards TARGET_LUFS, true peak kept <= PEAK_DBTP, within +-MAX_GAIN_DB."""
    if lufs is None or lufs < SILENT_LUFS:
        return None
    g = TARGET_LUFS - lufs
    g = min(g, PEAK_DBTP - peak)
    g = max(-MAX_GAIN_DB, min(MAX_GAIN_DB, g))
    # 0.1 dB steps rounded DOWN (towards less gain): the true peak never goes over PEAK_DBTP by rounding.
    return math.floor(g * 10.0 + 1e-9) / 10.0


def measure(path):
    d, rate = load(path)
    lufs = integrated_lufs(d, rate)
    return {
        "file": os.path.relpath(path, AUDIO_DIR).replace("\\", "/"),
        "rate": rate,
        "channels": int(d.shape[1]),
        "seconds": round(len(d) / rate, 2),
        "lufs": None if not math.isfinite(lufs) else round(lufs, 2),
        "true_peak_dbtp": round(true_peak_db(d), 2),
        "rms_dbfs": round(rms_dbfs(d), 2),
        "thirds_db": [None if v is None else round(v, 2) for v in third_octave_db(d, rate)],
        "_data": (d, rate),
    }


# ------------------------------------------------------------------------------------------------ output

def write_tres(gains):
    lines = ['[gd_resource type="Resource" script_class="MusicGainDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/music_gain_def.gd" id="1_mg"]', "",
             "[resource]", 'script = ExtResource("1_mg")',
             "target_lufs = %.1f" % TARGET_LUFS, "peak_dbtp = %.1f" % PEAK_DBTP]
    body = ", ".join('"%s": %.1f' % (k, gains[k]) for k in sorted(gains))
    lines.append("gains_db = {%s}" % body)
    lines.append("")
    os.makedirs(os.path.dirname(OUT_TRES), exist_ok=True)
    with open(OUT_TRES, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))


def chart_tracks(rows, path):
    """Bars per track: LUFS before (grey) and after the game's gain (green); dashed line = target."""
    w, h = 1100, 520
    img = np.full((h, w, 3), 18, np.uint8)
    lo, hi = -26.0, -8.0
    x0, y0, y1 = 70, 40, h - 110

    def y_of(v):
        return y1 - (v - lo) / (hi - lo) * (y1 - y0)
    for v in range(int(lo), int(hi) + 1, 2):
        yy = int(y_of(v))
        ap.rect(img, x0, yy, w - 20, yy + 1, (45, 45, 45))
        ap.text(img, 8, yy - 3, "%d" % v, (160, 160, 160))
    ty = int(y_of(TARGET_LUFS))
    for xx in range(x0, w - 20, 8):
        ap.rect(img, xx, ty, xx + 4, ty + 2, (255, 200, 60))
    ap.text(img, x0, 12, "T-463 LUFS POR FAIXA: CINZA = ARQUIVO, VERDE = COM O GANHO DO JOGO, AMARELO = ALVO -14", (230, 230, 230))
    n = len(rows)
    slot = (w - 20 - x0) / max(n, 1)
    for i, r in enumerate(rows):
        bx = int(x0 + i * slot + slot * 0.15)
        bw = max(4, int(slot * 0.32))
        for j, (v, col) in enumerate([(r["lufs"], (130, 130, 130)), (r["lufs_after"], (80, 200, 110))]):
            if v is None:
                continue
            top = int(y_of(max(lo, min(hi, v))))
            ap.rect(img, bx + j * bw, top, bx + (j + 1) * bw - 1, y1, col)
        label = os.path.splitext(os.path.basename(r["file"]))[0][:12]
        ap.text(img, bx - 2, y1 + 8 + (i % 3) * 30, label, (200, 200, 200))
    ap.save_png(path, img)


def chart_spectrum(music, engine, ambient, path):
    """1/3-octave levels: music (average of the stage tracks, after gain) x engine x ambient at the default mix."""
    w, h = 1000, 460
    img = np.full((h, w, 3), 18, np.uint8)
    lo, hi = -80.0, -20.0
    x0, x1, y0, y1 = 60, w - 20, 40, h - 60
    ap.text(img, x0, 12, "T-463 ESPECTRO 1/3 OITAVA NA MISTURA: VERDE MUSICA, VERMELHO MOTOR, AZUL AMBIENTE", (230, 230, 230))

    def y_of(v):
        return y1 - (max(lo, min(hi, v)) - lo) / (hi - lo) * (y1 - y0)
    xs = [x0 + i * (x1 - x0) / (len(THIRDS) - 1) for i in range(len(THIRDS))]
    for v in range(int(lo), int(hi) + 1, 10):
        yy = int(y_of(v))
        ap.rect(img, x0, yy, x1, yy + 1, (45, 45, 45))
        ap.text(img, 8, yy - 3, "%d" % v, (160, 160, 160))
    for i, fc in enumerate(THIRDS):
        if fc in (63, 125, 250, 500, 1000, 2000, 4000, 8000):
            ap.text(img, int(xs[i]) - 10, y1 + 10, str(fc), (180, 180, 180))
    for series, col in [(music, (80, 220, 110)), (engine, (240, 80, 70)), (ambient, (90, 150, 255))]:
        ys = [y_of(v) for v in series]
        for dy in (0, 1):
            ap.polyline(img, xs, [y + dy for y in ys], col)
    ap.save_png(path, img)


def self_test():
    rate = 48000
    t = np.arange(rate * 5) / rate
    s = np.sin(2 * np.pi * 997.0 * t)
    # BS.1770: a 0 dBFS 1 kHz sine in ONE channel reads -3.01 LKFS; the same sine in both channels reads 0.0.
    l1 = integrated_lufs(np.stack([s, s * 0.0], axis=1), rate)
    print("SELFTEST sine 997 Hz 0 dBFS so no canal esquerdo: %.2f LUFS (esperado -3.01)" % l1)
    assert abs(l1 + 3.01) < 0.1, l1
    d = np.stack([s, s], axis=1)
    l2 = integrated_lufs(d * 10 ** (-20 / 20), rate)
    print("SELFTEST sine -20 dBFS nos 2 canais: %.2f LUFS (esperado -20.0)" % l2)
    assert abs(l2 + 20.0) < 0.1, l2
    # inter-sample peak: a sine at fs/4 with 45 degree phase has sample peak 0.707 and true peak 1.0
    s2 = np.sin(2 * np.pi * (rate / 4) * t[:4800] + np.pi / 4)
    tp = true_peak_db(np.stack([s2, s2], axis=1))
    print("SELFTEST true peak fs/4 sine (amostra -3,01 dB): %.2f dBTP (esperado ~0)" % tp)
    assert tp > -0.5, tp
    print("SELFTEST OK")


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if "--self-test" in args:
        self_test()
    # T-513: + the freight route tracks (music/frete/frete_NN.ogg; the gain key is the file name, as for the stages)
    files = sorted(f for f in glob.glob(os.path.join(MUSIC_DIR, "*")) + glob.glob(os.path.join(MUSIC_DIR, "frete", "*"))
                   if os.path.splitext(f)[1] in (".mp3", ".ogg", ".wav"))
    rows = []
    gains = {}
    for f in files:
        r = measure(f)
        g = gain_for(r["lufs"], r["true_peak_dbtp"])
        r["gain_db"] = g
        if g is not None:
            d, rate = r["_data"]
            scaled = d * 10 ** (g / 20.0)
            r["lufs_after"] = round(integrated_lufs(scaled, rate), 2)
            r["true_peak_after"] = round(r["true_peak_dbtp"] + g, 2)
            gains[os.path.splitext(os.path.basename(f))[0]] = g
        else:
            r["lufs_after"] = r["lufs"]
            r["true_peak_after"] = r["true_peak_dbtp"]
        print("MUSIC %-30s LUFS %7s  TP %6.2f  RMS %6.2f  ganho %5s  depois %7s" % (
            os.path.basename(f), r["lufs"], r["true_peak_dbtp"], r["rms_dbfs"], g, r["lufs_after"]))
        rows.append(r)
    refs = {}
    for kind, lst in REFERENCES.items():
        for rel in lst:
            p = os.path.join(AUDIO_DIR, rel)
            if not os.path.exists(p):
                print("REF faltando", rel)
                continue
            r = measure(p)
            r["kind"] = kind
            refs[rel] = r
            print("REF %-8s %-40s LUFS %7s  TP %6.2f  RMS %6.2f" % (kind, rel, r["lufs"], r["true_peak_dbtp"], r["rms_dbfs"]))
    if "--write" in args:
        os.makedirs(OUT_DOCS, exist_ok=True)
        write_tres(gains)
        for r in list(rows) + list(refs.values()):
            r.pop("_data", None)
        with open(os.path.join(OUT_DOCS, "medicoes.json"), "w", encoding="utf-8") as fh:
            json.dump({"target_lufs": TARGET_LUFS, "peak_dbtp": PEAK_DBTP, "thirds_hz": THIRDS,
                       "music": rows, "references": refs}, fh, indent=1, ensure_ascii=False)
        chart_tracks([r for r in rows if r["lufs"] is not None], os.path.join(OUT_DOCS, "lufs_por_faixa.png"))
        print("WROTE", OUT_TRES)


if __name__ == "__main__":
    main()
