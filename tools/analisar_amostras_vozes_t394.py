"""T-394: mede as 7 amostras de voz dos chefes (o mp3 solto na pasta de cada personagem, feito pelo Marco no ElevenLabs).
Roda dentro do Blender (audaspace decodifica mp3; numpy faz as contas; nada é instalado):
    "$BLENDER" -b --factory-startup -P tools/analisar_amostras_vozes_t394.py -- SAIDA.json
Para cada amostra: duração, tempo falando, F0 (altura da voz) mediana e faixa (p10..p90, em Hz e em semitons),
brilho (centroide do espectro), ritmo (picos de energia por segundo de fala ~ sílabas/s) e variação de volume.
Determinístico (mesmo arquivo, mesmo número). O resultado alimenta tools/gen_vozes_chefes_t394.py (descrição curta e
a tabela "quem é diferente de quem" de docs/AUDIO_VOZES.md).
"""
import json
import math
import os
import sys

import aud
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RATE = 16000
# voz -> (pasta do personagem, arquivo da amostra). Conferido em docs/INVENTARIO_PERSONAGENS_2026-11.md.
SAMPLES = {
    "chefe_01": ("Daigo Tanaka - Primeiro Chefe", "Homem_Jovem_adulto_ch1.mp3"),
    "chefe_02": ("Reika Nakamura - Gotica", "Mulher_jovem_animada.mp3"),
    "chefe_03": ("Takeshi Mori - Gordinho", "Homem_Adulto_gord.mp3"),
    "chefe_04": ("Ren Kurogane - Jovem", "Homem_voz_energica_jovem.mp3"),
    "chefe_05": ("Miyuki Kanzaki - Queixa", "MUlher_voz_normal.mp3"),
    "chefe_06": ("Renji Kuroda - Homem com terno", "Homem_Jovem_boa.mp3"),
    "chefe_07": ("Daichi Shirogane - Yakuza", "Homem_voz_forte_centrada.mp3"),
}


def load(path):
    s = aud.Sound(path)
    if int(s.specs[0]) != RATE:
        s = s.resample(RATE, True)
    d = np.asarray(s.data(), dtype=np.float64)
    return d.mean(axis=1) if d.ndim == 2 else d


def frames(x, win, hop):
    n = 1 + max(0, (len(x) - win) // hop)
    idx = np.arange(win)[None, :] + hop * np.arange(n)[:, None]
    return x[idx]


def f0_track(x):
    """F0 por autocorrelação normalizada (janela 40 ms, passo 10 ms, 65..420 Hz). 0 = sem voz."""
    win, hop = int(0.040 * RATE), int(0.010 * RATE)
    fr = frames(x, win, hop) * np.hanning(win)[None, :]
    rms = np.sqrt(np.mean(fr ** 2, axis=1) + 1e-12)
    gate = np.percentile(rms, 95) * 10 ** (-30 / 20)
    lo, hi = int(RATE / 420), int(RATE / 65)
    out = np.zeros(len(fr))
    nfft = 1 << int(math.ceil(math.log2(2 * win)))
    spec = np.fft.rfft(fr, nfft, axis=1)
    ac = np.fft.irfft(np.abs(spec) ** 2, nfft, axis=1)[:, :win]
    ac0 = ac[:, :1] + 1e-12
    acn = ac / ac0
    for i in range(len(fr)):
        if rms[i] < gate:
            continue
        seg = acn[i, lo:hi]
        k = int(np.argmax(seg))
        if seg[k] < 0.45:
            continue
        lag = lo + k
        if 0 < k < len(seg) - 1:                      # interpolação parabólica do pico
            a, b, c = seg[k - 1], seg[k], seg[k + 1]
            den = a - 2 * b + c
            if abs(den) > 1e-9:
                lag = lo + k + 0.5 * (a - c) / den
        out[i] = RATE / lag
    return out, rms, gate


def octave_clean(f0):
    """Tira saltos de oitava isolados (erro clássico da autocorrelação) usando a mediana local."""
    v = f0.copy()
    med = np.median(v[v > 0]) if np.any(v > 0) else 0
    for i in np.nonzero(v)[0]:
        r = v[i] / med
        if r > 1.8:
            v[i] /= 2.0
        elif r < 0.55:
            v[i] *= 2.0
    return v


def syllable_rate(rms, gate, hop_s=0.010):
    """Picos do envelope de energia (suavizado ~ 50 ms) por segundo de fala: aproxima sílabas por segundo."""
    env = np.convolve(rms, np.ones(5) / 5.0, mode="same")
    talk = env > gate * 2
    peaks = 0
    for i in range(2, len(env) - 2):
        if talk[i] and env[i] >= env[i - 1] and env[i] > env[i + 1] and env[i] >= env[i - 2] and env[i] > env[i + 2]:
            if env[i] > 1.25 * min(env[max(0, i - 12):i + 1].min(), env[i:i + 13].min()) + 1e-9:
                peaks += 1
    speech_s = float(np.sum(talk)) * hop_s
    return peaks / speech_s if speech_s > 0 else 0.0, speech_s


def centroid(x):
    win, hop = 1024, 512
    fr = frames(x, win, hop) * np.hanning(win)[None, :]
    mag = np.abs(np.fft.rfft(fr, axis=1))
    freqs = np.fft.rfftfreq(win, 1.0 / RATE)
    e = mag.sum(axis=1)
    keep = e > np.percentile(e, 60)
    c = (mag[keep] * freqs[None, :]).sum(axis=1) / (e[keep] + 1e-12)
    return float(np.median(c))


def analyse(path):
    x = load(path)
    x = x / (np.max(np.abs(x)) + 1e-12)
    f0, rms, gate = f0_track(x)
    f0 = octave_clean(f0)
    v = f0[f0 > 0]
    rate, speech_s = syllable_rate(rms, gate)
    loud = 20 * np.log10(rms[rms > gate] + 1e-12)
    st = 12 * np.log2(v / np.median(v)) if v.size else np.zeros(1)
    return {
        "dur_s": round(len(x) / RATE, 2),
        "fala_s": round(speech_s, 2),
        "f0_mediana_hz": round(float(np.median(v)), 1) if v.size else 0.0,
        "f0_p10_hz": round(float(np.percentile(v, 10)), 1) if v.size else 0.0,
        "f0_p90_hz": round(float(np.percentile(v, 90)), 1) if v.size else 0.0,
        "f0_faixa_st": round(float(np.percentile(st, 90) - np.percentile(st, 10)), 1),
        "brilho_hz": round(centroid(x), 0),
        "silabas_s": round(rate, 2),
        "volume_var_db": round(float(np.std(loud)), 1) if loud.size else 0.0,
        "vozeado": round(float(v.size) / max(1, int(np.sum(rms > gate))), 2),
    }


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out_path = argv[0] if argv else os.path.join(ROOT, "tools", "amostras_vozes_t394.json")
    res = {}
    for vid, (folder, name) in SAMPLES.items():
        p = os.path.join(ROOT, "docs", "Personagens", folder, name)
        if not os.path.isfile(p):
            res[vid] = {"arquivo": name, "pasta": folder, "erro": "arquivo não encontrado"}
            print("T394_AMOSTRA %s FALTA %s" % (vid, p))
            continue
        r = analyse(p)
        r.update({"arquivo": name, "pasta": folder})
        res[vid] = r
        print("T394_AMOSTRA %s %s f0=%.0f Hz (%.0f-%.0f, %.1f st) brilho=%.0f silabas/s=%.2f vol=%.1f dB" % (
            vid, name, r["f0_mediana_hz"], r["f0_p10_hz"], r["f0_p90_hz"], r["f0_faixa_st"], r["brilho_hz"],
            r["silabas_s"], r["volume_var_db"]))
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1, sort_keys=True)
    print("T394_AMOSTRAS ok=%d -> %s" % (sum(1 for r in res.values() if "erro" not in r), out_path))


main()
