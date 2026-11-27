"""T-515: folha de contato de um video (1 quadro a cada N segundos), para conferir sem assistir.

Uso: "$PY" -I tools/cinema/sheet.py VIDEO [--every 2] [--cols 4] [--w 480] [--out ARQ.png]
Usa o ffmpeg para tirar os quadros e o Godot (sem tela) para montar a folha (tools_dev/contact_sheet_t300.gd).
"""
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GODOT = os.environ.get("GODOT_EXE", r"D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe")
FFMPEG = os.environ.get("FFMPEG", r"C:\Program Files\DownloadHelper CoApp\ffmpeg.exe")
FFPROBE = FFMPEG.replace("ffmpeg.exe", "ffprobe.exe")


def opt(args, name, default):
    return args[args.index(name) + 1] if name in args else default


def main():
    args = sys.argv[1:]
    video = os.path.abspath(args[0])
    every = float(opt(args, "--every", "2"))
    cols = opt(args, "--cols", "4")
    w = opt(args, "--w", "480")
    out = os.path.abspath(opt(args, "--out", os.path.splitext(video)[0] + "_sheet.png"))
    dur = float(subprocess.run([FFPROBE, "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", video],
                               capture_output=True, text=True).stdout.strip() or 0)
    tmp = tempfile.mkdtemp(prefix="t515_sheet_")
    frames = []
    t = 0.0
    i = 0
    while t < dur - 0.05:
        f = os.path.join(tmp, "f%03d.png" % i)
        subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % t, "-i", video,
                        "-frames:v", "1", "-vf", "scale=%s:-2" % w, f], check=True)
        frames.append(f.replace("\\", "/"))
        t += every
        i += 1
    subprocess.run([GODOT, "--headless", "--path", os.path.join(ROOT, "game"), "-s", "res://tools_dev/contact_sheet_t300.gd",
                    "--", "--out=" + out.replace("\\", "/"), "--cols=" + cols, "--w=" + w] + frames,
                   capture_output=True, text=True)
    shutil.rmtree(tmp, ignore_errors=True)
    print("FOLHA", out, "%d quadros (%.1f s)" % (len(frames), dur))


if __name__ == "__main__":
    main()
