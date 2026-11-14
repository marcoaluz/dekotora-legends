"""T-404: WAV loops -> OGG Vorbis (mono) and back, inside Blender (module `aud` = ffmpeg, nothing to install).
    blender -b --factory-startup -P tools/wav_to_ogg_t404.py -- WAV_DIR OGG_DIR BACK_DIR BITRATE name1 name2 ...
Writes OGG_DIR/<name>.ogg (BITRATE 0 = do not encode, only decode the existing ones) and decodes each OGG back to
BACK_DIR/<name>.wav (16-bit mono) so tools/el_engine_t404.py measures what the game will really play (length, seam).
"""
import os
import sys
import wave

import aud
import numpy as np

args = sys.argv[sys.argv.index("--") + 1:]
wav_dir, ogg_dir, back_dir, bitrate = args[0], args[1], args[2], int(args[3])
os.makedirs(back_dir, exist_ok=True)
n = 0
for name in args[4:]:
    dst = os.path.join(ogg_dir, name + ".ogg")
    if bitrate > 0:
        snd = aud.Sound(os.path.join(wav_dir, name + ".wav"))
        rate = int(snd.specs[0])
        snd.write(dst, rate=rate, channels=aud.CHANNELS_MONO, format=aud.FORMAT_FLOAT32, container=aud.CONTAINER_OGG,
                  codec=aud.CODEC_VORBIS, bitrate=bitrate)
    out = aud.Sound(dst)
    rate = int(out.specs[0])
    d = np.asarray(out.data(), dtype=np.float64)
    mono = d.mean(axis=1) if d.ndim == 2 else d
    with wave.open(os.path.join(back_dir, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes((np.clip(mono, -1.0, 1.0) * 32767.0).astype("<i2").tobytes())
    n += 1
print("OGG %d arquivo(s) (%s)" % (n, "codificados e conferidos" if bitrate > 0 else "so conferidos"))
