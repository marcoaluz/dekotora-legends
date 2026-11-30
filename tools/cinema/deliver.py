"""T-515: entrega para o site a partir das gravacoes brutas de video/raw/ (modo cinema).

Uso (Git Bash, na raiz): "$PY" -I tools/cinema/deliver.py index|stills|clips|all [--dry] [--only PREFIXO]
  index   video/raw/INDEX.md (tabela das gravacoes, a partir de video/raw/index.jsonl e dos roteiros)
  stills  capturas do site (mesmos nomes e tamanhos de antes) tiradas de quadros das gravacoes -> site/.../a/
  clips   clipes do site (pista, batida, montagem inteira e em loop) H.264 (+ WebM na montagem) e posteres -> a/
Os instantes de cada quadro/trecho estao nas tabelas STILLS e CLIPS abaixo (segundos da gravacao bruta).
--only PREFIXO: so os arquivos do site cujo nome comeca com PREFIXO (ex.: --only clip-build refaz so a montagem, T-522).
"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RAW = os.path.join(ROOT, "video", "raw")
SITE_A = os.path.join(ROOT, "site", "chrome-dynasty-site-v3", "chrome-dynasty-site", "a")
FFMPEG = os.environ.get("FFMPEG", r"C:\Program Files\DownloadHelper CoApp\ffmpeg.exe")

# (gravacao, segundo, nome no site sem extensao, [(largura, altura), ...])
STILLS = [
    ("a01_noite_costa", 4.0, "play-night", [(1600, 900), (960, 540)]),
    ("c01_dia_costa_hud", 6.0, "play-day-pt", [(1600, 900), (960, 540)]),
    ("c01_dia_costa_hud_en", 6.0, "play-day-en", [(1600, 900), (960, 540)]),
    ("a06_cabine", 5.0, "play-cockpit", [(960, 540)]),
    ("a01_noite_costa_celular", 4.0, "play-mobile", [(960, 432)]),
    ("m01_menu_parada", 2.0, "menu", [(1600, 900), (960, 540)]),
    ("a12_resultado", 9.5, "result", [(1600, 900), (960, 540)]),
    ("m02_mercado_fretes", 7.0, "freight", [(1600, 900), (960, 540)]),
]

# (gravacao, inicio s, fim s, nome no site, opcoes)
CLIPS = [
    ("a01_noite_costa", 1.5, 14.0, "clip-lanes", {"poster": 3.5}),
    ("a01_noite_costa", 12.5, 24.0, "clip-crash", {"poster": 4.0}),
    ("g01_montagem", 0.0, 38.0, "clip-build", {"poster": 30.0, "webm": True}),
    ("g01_montagem", 26.0, 38.0, "clip-build-loop", {"poster": 2.0, "webm": True, "mute": True}),
]


def run(cmd, dry):
    if dry:
        print("  ", " ".join(cmd))
        return
    subprocess.run(cmd, check=True)


def src(name):
    p = os.path.join(RAW, name + ".avi")
    return p if os.path.exists(p) else None


def stills(dry, only=""):
    for name, t, out, sizes in STILLS:
        if not out.startswith(only):
            continue
        s = src(name)
        if s is None:
            print("FALTA a gravacao", name, "->", out)
            continue
        for w, h in sizes:
            dest = os.path.join(SITE_A, "%s-%d.webp" % (out, w))
            vf = "scale=%d:%d:force_original_aspect_ratio=increase:flags=lanczos,crop=%d:%d" % (w, h, w, h)
            run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % t, "-i", s, "-frames:v", "1",
                 "-vf", vf, "-c:v", "libwebp", "-quality", "85", dest], dry)
            print("CAPTURA", os.path.basename(dest), "de", name, "t=%.1f" % t)


def clips(dry, only=""):
    for name, a, b, out, o in CLIPS:
        if not out.startswith(only):
            continue
        s = src(name)
        if s is None:
            print("FALTA a gravacao", name, "->", out)
            continue
        base = os.path.join(SITE_A, out)
        dur = b - a
        common = [FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % a, "-i", s, "-t", "%.3f" % dur,
                  "-vf", "scale=1280:720:flags=lanczos,fps=30"]
        audio = ["-an"] if o.get("mute") else ["-c:a", "aac", "-b:a", "128k", "-af", "loudnorm=I=-16:TP=-1.5:LRA=11"]
        run(common + ["-c:v", "libx264", "-preset", "slow", "-crf", "23", "-maxrate", "2500k", "-bufsize", "5000k", "-pix_fmt", "yuv420p", "-movflags", "+faststart"]
            + audio + [base + ".mp4"], dry)
        if o.get("webm"):
            aw = ["-an"] if o.get("mute") else ["-c:a", "libopus", "-b:a", "96k"]
            run(common + ["-c:v", "libvpx-vp9", "-crf", "36", "-b:v", "2000k", "-row-mt", "1", "-deadline", "good",
                          "-cpu-used", "4"] + aw + [base + ".webm"], dry)
        pt = a + float(o.get("poster", 1.0))
        run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.3f" % pt, "-i", s, "-frames:v", "1",
             "-vf", "scale=1280:720:flags=lanczos", "-c:v", "libwebp", "-quality", "85", base + ".webp"], dry)
        print("CLIPE", out, "%.1f s" % dur)


def index(dry):
    rows = {}
    path = os.path.join(RAW, "index.jsonl")
    if os.path.exists(path):
        for line in open(path, encoding="utf-8"):
            try:
                d = json.loads(line)
            except ValueError:
                continue
            if d["name"].endswith("_teste") or not os.path.exists(os.path.join(RAW, d["name"] + ".avi")):
                continue
            rows[d["name"]] = d                            # a ultima gravacao de cada nome vale
    lines = ["# Gravacoes brutas (T-515, modo cinema)", "",
             "Arquivos em `video/raw/` (fora do Git). MJPEG + audio PCM 48 kHz, 60 quadros/s, sem a musica do jogo",
             "(so motor, buzina, batidas, chuva e vozes). Gerado por `tools/cinema/deliver.py index`.", "",
             "| Arquivo | O que mostra | Roteiro | Resolucao | Duracao | Tamanho | Tempo para gravar | Erros de script |",
             "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for name in sorted(rows):
        d = rows[name]
        title = ""
        shot = os.path.join(ROOT, d["shot"])
        if os.path.exists(shot):
            title = json.load(open(shot, encoding="utf-8")).get("title", "")
        lines.append("| `%s.avi` | %s | `%s` | %s | %.1f s | %.0f MB | %d min %02d s | %d |" % (
            name, title, d["shot"], d["res"], d["seconds"], d["bytes"] / 1e6, d["record_s"] // 60, d["record_s"] % 60,
            d.get("script_errors", 0)))
    text = "\n".join(lines) + "\n"
    if dry:
        print(text)
        return
    with open(os.path.join(RAW, "INDEX.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print("INDEX", len(rows), "gravacoes")


def main():
    what = sys.argv[1] if len(sys.argv) > 1 else "all"
    dry = "--dry" in sys.argv
    only = sys.argv[sys.argv.index("--only") + 1] if "--only" in sys.argv else ""
    if what in ("index", "all"):
        index(dry)
    if what in ("stills", "all"):
        stills(dry, only)
    if what in ("clips", "all"):
        clips(dry, only)


if __name__ == "__main__":
    main()
