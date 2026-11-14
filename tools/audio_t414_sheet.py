"""T-414: picture of candidates (waveform + log spectrogram 40 Hz..16 kHz per row, label, time ticks every second).
    python -P tools/audio_t414_sheet.py DIR_NPY OUT.png name1 name2 ...   (width fixed, so rows of 2.8 s and 14 s are comparable per second)"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audio_plot as ap  # noqa: E402

d, out = sys.argv[1], sys.argv[2]
names = sys.argv[3:]
PPS = float(os.environ.get("PPS", "120"))   # pixels per second
H_SP, H_WV, GAP = 110, 40, 22
rows = []
maxw = 0
for n in names:
    x = np.load(os.path.join(d, n + ".npy")).astype(np.float64)
    sr = int(open(os.path.join(d, n + ".sr.txt")).read())
    mono = x.mean(axis=1)
    mono = mono / (np.abs(mono).max() + 1e-9)
    W = int(len(mono) / sr * PPS)
    win = 2048
    hop = max(1, (len(mono) - win) // W)
    hann = np.hanning(win)
    fr = np.fft.rfftfreq(win, 1 / sr)
    edges = np.geomspace(40, 16000, H_SP + 1)
    idx = np.clip(np.searchsorted(fr, edges), 0, len(fr) - 1)
    sp = np.zeros((H_SP, W))
    for i in range(W):
        seg = mono[i * hop:i * hop + win]
        if len(seg) < win:
            break
        p = np.abs(np.fft.rfft(seg * hann)) ** 2
        sp[:, i] = [p[idx[k]:max(idx[k] + 1, idx[k + 1])].max() for k in range(H_SP)]
    db = 10 * np.log10(sp + 1e-12)
    db = np.clip((db - (db.max() - 75)) / 75, 0, 1)[::-1]
    img = np.zeros((GAP + H_WV + H_SP, W, 3), dtype=np.uint8)
    c = np.stack([np.clip(db * 3, 0, 1), np.clip(db * 3 - 1, 0, 1), np.clip(db * 3 - 2, 0, 1)], axis=-1)
    img[GAP + H_WV:] = (c * 255).astype(np.uint8)
    seg = len(mono) // W
    for i in range(W):
        a = mono[i * seg:(i + 1) * seg]
        if len(a) == 0:
            continue
        hi, lo = a.max(), a.min()
        y0 = GAP + int(H_WV / 2 - hi * H_WV / 2)
        y1 = GAP + int(H_WV / 2 - lo * H_WV / 2)
        img[y0:max(y1, y0 + 1), i] = (80, 200, 255)
    for s in range(int(len(mono) / sr) + 1):
        xx = int(s * PPS)
        if xx < W:
            img[GAP - 6:GAP + H_WV + H_SP, xx] = (60, 60, 90) if s % 5 else (160, 160, 60)
    for fm in (100, 1000, 10000):
        yy = GAP + H_WV + H_SP - 1 - int(np.searchsorted(edges, fm))
        img[yy, 0:6] = (0, 255, 0)
    ap.text(img, 4, 4, n.upper() + "  %.2fS" % (len(mono) / sr), (255, 255, 255), 1)
    rows.append(img)
    maxw = max(maxw, W)
canvas = np.zeros((sum(r.shape[0] + 4 for r in rows), maxw, 3), dtype=np.uint8)
y = 0
for r in rows:
    canvas[y:y + r.shape[0], :r.shape[1]] = r
    y += r.shape[0] + 4
ap.save_png(out, canvas)
print("wrote", out, canvas.shape)
