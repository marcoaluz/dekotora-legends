"""T-414: reads 16/24-bit PCM WAV files into the .npy/.sr.txt format used by audio_t414_metrics/sheet/env.
    python -P tools/audio_t414_wavnpy.py OUT_DIR file1.wav ..."""
import os, sys, wave
import numpy as np
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
for p in sys.argv[2:]:
    w = wave.open(p)
    ch, sw, sr, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
    raw = w.readframes(n)
    if sw == 3:
        a = np.frombuffer(raw, dtype=np.uint8).reshape(-1, 3)
        v = (a[:, 0].astype(np.int32) | (a[:, 1].astype(np.int32) << 8) | (a[:, 2].astype(np.int32) << 16))
        v = np.where(v >= 1 << 23, v - (1 << 24), v) / 8388608.0
    elif sw == 2:
        v = np.frombuffer(raw, dtype="<i2") / 32768.0
    else:
        raise SystemExit("bits?")
    x = v.reshape(-1, ch).astype(np.float32)
    nme = os.path.splitext(os.path.basename(p))[0]
    np.save(os.path.join(out, nme + ".npy"), x)
    open(os.path.join(out, nme + ".sr.txt"), "w").write(str(sr))
