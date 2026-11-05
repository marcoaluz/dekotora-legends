"""T-298: what the engine sounds Marco liked have in common (numpy only).

    python -P tools/audio_t298_analyze.py [--out docs/audio_t298] [extra.wav ...]

Reads every engine demo in docs/audio_t197, docs/audio_t220 and docs/audio_t260 (the tram is left out), marks the 8
favourites (docs/DECISOES.md, "Som do motor: preferencias do Marco") and measures, per file:
  * level: RMS in idle (first 1.8 s) and in the loud part (frames within 8 dB of the file's p95), and the range;
  * spectrum shape: share of energy per octave band (31 Hz .. 10 kHz), "brilho" (spectral centroid), sub (<80 Hz),
    phone band (>300 Hz);
  * harmonics / roughness: periodicity of the 200 Hz..4 kHz band at the best lag (1 = every firing identical),
    harmonicity below 1 kHz, AM depth of the 300 Hz..3 kHz envelope in 15..150 Hz (the "grain" of the firings) and in
    4..15 Hz (slow wobble), shimmer (variation of the firing peaks);
  * noise: spectral flatness 200 Hz..4 kHz (0 = pure tones, 1 = white noise);
  * transients ("estalos"): clicks per second in the >1.5 kHz band (+10 dB above the local median in 5 ms);
  * liveliness: spectral flux (how much the spectrum changes frame to frame).
Writes OUT/analise.txt (table + favourites x others with effect size) and OUT/analise.json. Extra wav files given on
the command line are measured too (label "novo") and compared against the favourite average.
"""
import glob
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audio_plot as ap  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SR = 24000
FAVS = ["antes_elevenlabs", "demo_i6t_syn", "demo_i4_syn", "depois_6cil_estalos", "depois_6cil_cabine",
        "antes_6cil_prep_reto", "antes_6cil_padrao", "depois_v8_chamines_jake"]
# what each file is (render_t197_audio.sh, render_t220_audio.sh, demo_engine_t260.py)
WHAT = {
    "antes_6cil_padrao": "ElevenLabs 6cil turbo, jogo (sweep)",
    "antes_6cil_prep_reto": "ElevenLabs 6cil prep. escape reto (exh_rasp), jogo",
    "antes_v8_chamines_jake": "ElevenLabs V8 chamines + jake, jogo",
    "depois_6cil_padrao": "loops syn i6 turbo, jogo",
    "depois_6cil_prep_reto": "loops syn i6t reto (open -1 dB), jogo",
    "depois_6cil_estalos": "loops syn i6 cromado (open -4 dB + estalos), jogo",
    "depois_6cil_cabine": "loops syn i6 turbo, dentro da cabine, jogo",
    "depois_leve_canter": "loops syn i4 (Canter), jogo",
    "depois_v8_chamines_jake": "loops syn v8 chamines (open -6) + jake, jogo",
    "antes_elevenlabs": "ElevenLabs 6cil sem turbo, rampa",
    "antes_loops_t197": "loops syn i6 sem turbo, rampa",
    "depois_sintetizador": "DieselSynth (procedural), rampa",
    "depois_sintetizador_leve": "DieselSynth leve, rampa",
    "depois_mistura": "DieselSynth + loops agudos, rampa",
    "demo_i4_rec": "gravacao real Iveco i4, prevista offline",
    "demo_i6_rec": "gravacao real recriada i6, offline",
    "demo_i6t_rec": "gravacao real recriada i6t, offline",
    "demo_i4_syn": "loops syn i4 puros, offline",
    "demo_i6_syn": "loops syn i6 puros, offline",
    "demo_i6t_syn": "loops syn i6t puros, offline",
}
OCT = [31.25 * 2 ** k for k in range(10)]          # 31 .. 16k edges -> 9 bands 31-62 .. 8k-16k (we stop at 10 kHz)
BAND_NAMES = ["31-62", "62-125", "125-250", "250-500", "500-1k", "1k-2k", "2k-4k", "4k-8k", "8k-12k"]


def band(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1.0 / SR)
    X[(f < lo) | (f > hi)] = 0.0
    return np.fft.irfft(X, n=len(x))


def envelope(x):
    X = np.fft.fft(x)
    h = np.zeros(len(x))
    h[0] = 1.0
    h[1:(len(x) + 1) // 2] = 2.0
    if len(x) % 2 == 0:
        h[len(x) // 2] = 1.0
    return np.abs(np.fft.ifft(X * h))


def frames(x, n=4096, hop=2048):
    idx = np.arange(0, len(x) - n, hop)
    return np.stack([x[i:i + n] for i in idx]), idx


def best_period(y, lo_hz=15.0, hi_hz=300.0):
    """Normalised autocorrelation peak for lags 1/hi..1/lo s (free lag)."""
    y = y - np.mean(y)
    n = len(y)
    F = np.fft.rfft(y, 2 * n)
    ac = np.fft.irfft(F * np.conj(F))[:n]
    if ac[0] <= 1e-12:
        return 0.0, 0.0
    ac = ac / ac[0] * (n / np.maximum(n - np.arange(n), 1))      # unbiased
    a, b = int(SR / hi_hz), min(int(SR / lo_hz), n // 2)
    k = a + int(np.argmax(ac[a:b]))
    return float(np.clip(ac[k], -1, 1)), SR / k


def analyse(x):
    r = {}
    fr, idx = frames(x)
    win = np.hanning(fr.shape[1])
    S = np.abs(np.fft.rfft(fr * win, axis=1)) ** 2
    f = np.fft.rfftfreq(fr.shape[1], 1.0 / SR)
    rms_db = 10 * np.log10(np.mean(fr ** 2, axis=1) + 1e-12)
    t = (idx + fr.shape[1] / 2) / SR
    idle = t < 1.8
    loud = rms_db > np.percentile(rms_db, 95) - 8.0
    active = rms_db > np.percentile(rms_db, 95) - 30.0
    r["rms_idle_db"] = float(10 * np.log10(np.mean(10 ** (rms_db[idle] / 10))))
    r["rms_loud_db"] = float(10 * np.log10(np.mean(10 ** (rms_db[loud] / 10))))
    r["faixa_db"] = r["rms_loud_db"] - r["rms_idle_db"]
    for name, m in (("idle", idle), ("loud", loud)):
        P = S[m].mean(axis=0)
        tot = P[(f >= 20) & (f <= 12000)].sum() + 1e-18
        for i, bn in enumerate(BAND_NAMES):
            hi = min(OCT[i + 1], 12000.0)
            r["oct_%s_%s" % (name, bn)] = float(10 * np.log10(P[(f >= OCT[i]) & (f < hi)].sum() / tot + 1e-12))
        sel = (f >= 20) & (f <= 12000)
        r["brilho_%s_hz" % name] = float((P[sel] * f[sel]).sum() / P[sel].sum())
        r["sub80_%s_pct" % name] = float(100 * P[(f >= 20) & (f < 80)].sum() / tot)
        r["acima300_%s_pct" % name] = float(100 * P[(f >= 300) & (f <= 12000)].sum() / tot)
        sel2 = (f >= 200) & (f <= 4000)
        Q = S[m][:, sel2] + 1e-18
        r["planura_%s" % name] = float(np.mean(np.exp(np.mean(np.log(Q), axis=1)) / np.mean(Q, axis=1)))
    # spectral flux (log spectrum 100 Hz..4 kHz, normalised per frame), active frames only
    sel3 = (f >= 100) & (f <= 4000)
    L = np.log10(S[:, sel3] + 1e-14)
    L = L - L.mean(axis=1, keepdims=True)
    d = np.sqrt(np.mean(np.diff(L, axis=0) ** 2, axis=1))
    r["fluxo"] = float(np.mean(d[active[1:] & active[:-1]]))
    # periodicity / harmonicity / AM on 0.3 s windows of the active part
    hb = band(x, 200.0, 4000.0)
    lb = band(x, 20.0, 1000.0)
    mb = band(x, 300.0, 3000.0)
    env = envelope(mb)
    w = int(0.3 * SR)
    per, har, am_r, am_s, shim, f0s = [], [], [], [], [], []
    hop = int(0.15 * SR)
    lvl = 10 * np.log10(np.array([np.mean(x[i:i + w] ** 2) for i in range(0, len(x) - w, hop)]) + 1e-12)
    thr = np.percentile(lvl, 95) - 30.0
    for k, i in enumerate(range(0, len(x) - w, hop)):
        if lvl[k] < thr:
            continue
        p, _ = best_period(hb[i:i + w], 15.0, 300.0)
        h, f0 = best_period(lb[i:i + w], 15.0, 300.0)
        per.append(p)
        har.append(h)
        f0s.append(f0)
        e = env[i:i + w]
        e = e.reshape(-1, 12).mean(axis=1)                       # 2 kHz envelope
        m = np.mean(e) + 1e-12
        E = np.abs(np.fft.rfft((e - m) * np.hanning(len(e)))) / (len(e) / 4) / m
        fm = np.fft.rfftfreq(len(e), 12.0 / SR)
        am_r.append(np.sqrt(np.sum(E[(fm >= 15) & (fm <= 150)] ** 2)))
        am_s.append(np.sqrt(np.sum(E[(fm >= 4) & (fm < 15)] ** 2)))
        # shimmer: variation of the envelope peaks spaced at least one firing period apart
        per_s = max(4, int(0.8 * 2000.0 / max(f0, 15.0)))
        pk = []
        j = 0
        while j < len(e) - per_s:
            seg = e[j:j + per_s]
            pk.append(np.max(seg))
            j += per_s
        pk = np.array(pk)
        if len(pk) > 3:
            shim.append(float(np.mean(np.abs(np.diff(pk))) / (np.mean(pk) + 1e-12)))
    r["periodicidade"] = float(np.mean(per)) if per else 0.0
    r["harmonicidade_lt1k"] = float(np.mean(har)) if har else 0.0
    r["am_grao_15_150"] = float(np.mean(am_r)) if am_r else 0.0
    r["am_lento_4_15"] = float(np.mean(am_s)) if am_s else 0.0
    r["shimmer"] = float(np.mean(shim)) if shim else 0.0
    f0s = np.array(f0s)
    r["f0_faixa_semitons"] = float(12 * np.log2(np.percentile(f0s, 90) / np.percentile(f0s, 10))) if len(f0s) > 4 else 0.0
    # clicks (estalos): 5 ms energy of the >1.5 kHz band above the local median (300 ms) by +10 dB
    hp = band(x, 1500.0, 11000.0) ** 2
    n5 = int(0.005 * SR)
    e5 = hp[:len(hp) // n5 * n5].reshape(-1, n5).mean(axis=1)
    med = np.array([np.median(e5[max(0, i - 30):i + 30]) for i in range(len(e5))])
    hit = (e5 > med * 10.0) & (10 * np.log10(e5 + 1e-14) > 10 * np.log10(np.max(e5)) - 40)
    starts = np.sum(hit[1:] & ~hit[:-1])
    r["estalos_por_s"] = float(starts / (len(x) / SR))
    c = band(x, 1500.0, 11000.0)
    r["curtose_agudos"] = float(np.mean(c ** 4) / (np.mean(c ** 2) ** 2 + 1e-18))
    return r


def cohen(a, b):
    a, b = np.asarray(a, float), np.asarray(b, float)
    s = np.sqrt(((len(a) - 1) * a.var(ddof=1) + (len(b) - 1) * b.var(ddof=1)) / (len(a) + len(b) - 2) + 1e-18)
    return float((a.mean() - b.mean()) / s)


def load(path):
    x, sr = ap.read_wav(path)
    return ap.resample(x, sr, SR) if sr != SR else x


def main():
    a = sys.argv[1:]
    out = os.path.join(ROOT, "docs", "audio_t298")
    if "--out" in a:
        out = a[a.index("--out") + 1]
        del a[a.index("--out"):a.index("--out") + 2]
    os.makedirs(out, exist_ok=True)
    files = []
    for d in ("audio_t197", "audio_t220", "audio_t260"):
        for p in sorted(glob.glob(os.path.join(ROOT, "docs", d, "*.wav"))):
            n = os.path.splitext(os.path.basename(p))[0]
            if "bonde" in n:
                continue
            files.append((n, p, "FAV" if n in FAVS else "nao"))
    for p in a:                     # prefixed with the folder: docs/audio_t298 reuses names of docs/audio_t197
        files.append(("%s/%s" % (os.path.basename(os.path.dirname(os.path.abspath(p))).replace("audio_", ""),
                                 os.path.splitext(os.path.basename(p))[0]), p, "novo"))
    res = {}
    for n, p, lab in files:
        r = analyse(load(p))
        r["grupo"] = lab
        r["arquivo"] = os.path.relpath(p, ROOT).replace("\\", "/")
        res[n] = r
        print("ok", lab, n)
    keys = [k for k in res[files[0][0]] if k not in ("grupo", "arquivo")]
    fav = [n for n in res if res[n]["grupo"] == "FAV"]
    oth = [n for n in res if res[n]["grupo"] == "nao"]
    rows = []
    for k in keys:
        fa = [res[n][k] for n in fav]
        ot = [res[n][k] for n in oth]
        rows.append((k, float(np.mean(fa)), float(np.mean(ot)), cohen(fa, ot)))
    rows.sort(key=lambda r: -abs(r[3]))
    L = ["T-298: favoritos do Marco (8) x nao escolhidos (%d). Efeito = diferenca em desvios-padrao (|d|>0,8 = grande)." % len(oth), ""]
    L.append("%-26s %10s %10s %7s" % ("medida", "favoritos", "outros", "efeito"))
    for k, mf, mo, d in rows:
        L.append("%-26s %10.3f %10.3f %+7.2f" % (k, mf, mo, d))
    L += ["", "Por arquivo (grupo, medidas principais):"]
    main_k = ["rms_idle_db", "faixa_db", "brilho_loud_hz", "acima300_loud_pct", "sub80_loud_pct", "periodicidade",
              "harmonicidade_lt1k", "am_grao_15_150", "shimmer", "planura_loud", "estalos_por_s", "fluxo", "f0_faixa_semitons"]
    L.append("%-26s %-4s " % ("arquivo", "grp") + " ".join("%9s" % k[:9] for k in main_k))
    for n in sorted(res, key=lambda n: (res[n]["grupo"], n)):
        L.append("%-26s %-4s " % (n, res[n]["grupo"]) + " ".join("%9.2f" % res[n][k] for k in main_k))
    new = [n for n in res if res[n]["grupo"] == "novo"]
    if new:
        # distance to the favourites: mean |value - favourite mean| / pooled sd over the 12 measures that separate the
        # favourites best (lower = closer). Compare antes x depois of the SAME script, not files of different scripts.
        top = [r for r in rows if not r[0].startswith("rms_")][:12]
        sd = {}
        for k, _mf, _mo, _d in top:
            allv = np.array([res[n][k] for n in fav + oth], float)
            sd[k] = float(np.std(allv)) + 1e-9
        favm = {k: float(np.mean([res[n][k] for n in fav])) for k, _a, _b, _c in top}
        L += ["", "Arquivos novos: distancia ao perfil dos favoritos (media de |valor - favoritos| / desvio, nas 12 medidas"
              " que mais separam; menor = mais parecido; compare so arquivos do mesmo roteiro):"]
        for n in sorted(new):
            dist = float(np.mean([abs(res[n][k] - favm[k]) / sd[k] for k in favm]))
            res[n]["distancia_favoritos"] = dist
            L.append("  %-28s %5.2f   " % (n, dist) + "  ".join("%s=%.2f" % (k.replace("oct_", "")[:14], res[n][k]) for k in list(favm)[:6]))
        L.append("  (referencia: favoritos %.2f em media, nao escolhidos %.2f)" % (
            float(np.mean([np.mean([abs(res[n][k] - favm[k]) / sd[k] for k in favm]) for n in fav])),
            float(np.mean([np.mean([abs(res[n][k] - favm[k]) / sd[k] for k in favm]) for n in oth]))))
    L += ["", "O que e cada arquivo:"] + ["  %-26s %s" % (n, WHAT.get(n, "(novo)")) for n in sorted(res)]
    txt = "\n".join(L) + "\n"
    with open(os.path.join(out, "analise.txt"), "w", encoding="utf-8") as fh:
        fh.write(txt)
    with open(os.path.join(out, "analise.json"), "w", encoding="utf-8") as fh:
        json.dump(res, fh, indent=1)
    print(txt)


if __name__ == "__main__":
    main()
