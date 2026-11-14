"""T-414: text envelope (dB, one char per 0.1 s) of decoded candidates: python -P tools/audio_t414_env.py DIR name..."""
import os, sys
import numpy as np
d = sys.argv[1]
for n in sys.argv[2:]:
    x = np.load(os.path.join(d, n + ".npy")).astype(np.float64).mean(axis=1)
    sr = int(open(os.path.join(d, n + ".sr.txt")).read())
    w = int(sr * 0.1)
    m = len(x) // w
    e = np.sqrt((x[:m * w].reshape(m, w) ** 2).mean(axis=1))
    db = 20 * np.log10(e + 1e-9)
    mx = db.max()
    chars = " .:-=+*#%@"
    s = "".join(chars[int(np.clip((v - (mx - 36)) / 36 * 9.99, 0, 9))] for v in db)
    print("%-10s|%s| max%.0f" % (n, s, mx))
