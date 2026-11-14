"""T-414: decode mp3/ogg/wav with Blender's ffmpeg into float32 .npy (frames x channels) + sample rate in <name>.sr.txt.
    blender -b --factory-startup -P tools/decode_npy_t414.py -- OUT_DIR file1 file2 ...
Also encodes: -- --ogg OUT.ogg IN.wav BITRATE  (Vorbis, keeps channels and rate)."""
import os
import sys

import aud
import numpy as np

args = sys.argv[sys.argv.index("--") + 1:]
if args[0] == "--ogg":
    out, src, br = args[1], args[2], int(args[3])
    s = aud.Sound(src)
    ch = int(s.specs[1])
    s.write(out, rate=int(s.specs[0]), channels=aud.CHANNELS_STEREO if ch == 2 else aud.CHANNELS_MONO,
            format=aud.FORMAT_FLOAT32, container=aud.CONTAINER_OGG, codec=aud.CODEC_VORBIS, bitrate=br)
    print("OGG", out, os.path.getsize(out))
else:
    out_dir = args[0]
    os.makedirs(out_dir, exist_ok=True)
    for p in args[1:]:
        s = aud.Sound(p)
        d = np.asarray(s.data(), dtype=np.float32)
        if d.ndim == 1:
            d = d[:, None]
        n = os.path.splitext(os.path.basename(p))[0]
        np.save(os.path.join(out_dir, n + ".npy"), d)
        open(os.path.join(out_dir, n + ".sr.txt"), "w").write(str(int(s.specs[0])))
        print("DEC", n, int(s.specs[0]), d.shape)
