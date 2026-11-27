"""T-515: grava uma tomada do MODO CINEMA (roteiro JSON de tools/cinema/shots/) com o Movie Maker do Godot.

Uso (Git Bash, na raiz do projeto; Python 3.13 do usuario, o do PATH esta quebrado):
    PY="/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python"
    "$PY" -I tools/cinema/record.py tools/cinema/shots/a01_corrida_noite.json [--res 2560x1440] [--keep] [--preview]

O que faz:
  1. escreve game/override.cfg (resolucao da janela + qualidade do MJPEG) e apaga no fim (sempre, mesmo com erro);
  2. abre o jogo com --write-movie (imagem e audio em tempo fixo, 60 quadros por segundo) e -- --cinema=<roteiro>;
  3. le as marcas CINEMA_MARK do console e corta o filme nelas (sem recomprimir: MJPEG + PCM);
  4. grava video/raw/<nome>.avi (+ <nome>_preview.mp4 com --preview) e uma linha em video/raw/index.jsonl.
O jogo so entra no modo cinema em build de depuracao (godot --path game); o pacote de release nao tem o codigo.
"""
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GAME = os.path.join(ROOT, "game")
RAW = os.path.join(ROOT, "video", "raw")
GODOT = os.environ.get("GODOT_EXE", r"D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe")
FFMPEG = os.environ.get("FFMPEG", r"C:\Program Files\DownloadHelper CoApp\ffmpeg.exe")
FPS = 60
DEFAULT_RES = "2560x1440"
SCENES = {
    "race": "res://scenes/race/race3d.tscn",
    "garage": "res://scenes/garage/garage.tscn",
    "menu": "res://scenes/menu/main_menu.tscn",
}


def godot_args(shot, shot_path):
    scene = shot.get("scene", "race")
    a = [SCENES.get(scene, scene), "--", "--cinema=" + shot_path.replace("\\", "/"),
         "--opt=show_fps=false", "--quality=%d" % int(shot.get("quality", 3))]
    if not shot.get("music", False):
        # sem a musica do jogo: o trailer poe a trilha com licenca confirmada por cima, e no site as musicas
        # nunca tocam (regra do Marco). Motor, buzina, batidas, chuva e vozes ficam.
        a.append("--opt=music_volume=0.0")
    if shot.get("lang"):
        a.append("--lang=" + shot["lang"])
    if scene == "race":
        if shot.get("route"):
            a.append("--route=" + shot["route"])
        if shot.get("climate"):
            a.append("--climate=" + shot["climate"])
        a.append("--no-cockpit")                     # cabine so pelo roteiro, e sem gravar a opcao do Marco
        a.append("--mirror=" + ("on" if shot.get("mirror", True) else "off"))
        if not shot.get("hud", True):
            a.append("--nohud")
        if "event_seed" in shot:
            a.append("--event-seed=%d" % int(shot["event_seed"]))
        if shot.get("no_events"):
            a.append("--no-events")
        intro = shot.get("intro", "none")
        a.append("--intro=" + intro if intro != "none" else "--no-intro")
        if shot.get("start_m"):
            a.append("--start=%d" % int(shot["start_m"]))
            a.append("--start-speed=%g" % float(shot.get("start_speed", 22)))
        if shot.get("rain") is False:
            a.append("--no-rain")
    a += [str(x) for x in shot.get("args", [])]
    return a


def write_override(res):
    w, h = res.split("x")
    path = os.path.join(GAME, "override.cfg")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("[display]\n\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n\n" % (w, h))
        f.write("[editor]\n\nmovie_writer/mjpeg_quality=0.92\nmovie_writer/mix_rate=48000\n")
    return path


def parse_log(text):
    start = re.findall(r"CINEMA_MARK start=(\d+) pre=([\d.]+)", text)
    end = re.findall(r"CINEMA_MARK end=(\d+)", text)
    quit_f = re.findall(r"CINEMA_FRAMES process=(\d+)", text)
    total = re.findall(r"(\d+) frames at (\d+) FPS", text)
    if not start or not end or not total:
        return None
    return {"start": int(start[0][0]), "pre": float(start[0][1]), "end": int(end[-1]),
            "quit": int(quit_f[-1]) if quit_f else None, "total": int(total[-1][0])}


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        return 2
    shot_path = os.path.abspath(args[0])
    with open(shot_path, encoding="utf-8") as f:
        shot = json.load(f)
    # --set chave=valor (pode repetir; valor em JSON: true, 12, "texto") e --suffix _x: variantes sem copiar o roteiro
    for i, a in enumerate(args):
        if a == "--set":
            k, v = args[i + 1].split("=", 1)
            try:
                shot[k] = json.loads(v)
            except ValueError:
                shot[k] = v
    name = shot.get("name", os.path.splitext(os.path.basename(shot_path))[0])
    if "--suffix" in args:
        name += args[args.index("--suffix") + 1]
        shot["name"] = name
    if any(a == "--set" for a in args) or "--suffix" in args:   # o jogo le o roteiro do arquivo: grava a variante
        os.makedirs(os.path.join(RAW, "_shots"), exist_ok=True)
        shot_path = os.path.join(RAW, "_shots", name + ".json")
        with open(shot_path, "w", encoding="utf-8") as f:
            json.dump(shot, f, ensure_ascii=False, indent=1)
    res = shot.get("res", DEFAULT_RES)
    if "--res" in args:
        res = args[args.index("--res") + 1]
    os.makedirs(RAW, exist_ok=True)
    full = os.path.join(RAW, name + "_full.avi")
    log_path = os.path.join(RAW, name + ".log")
    # rede de seguranca: o jogo fecha sozinho no fim da tomada; se algo travar, --quit-after fecha depois de
    # duracao + 90 s de quadros (carregamento, abertura do duelo, contagem)
    safety = int((float(shot.get("duration_s", 20)) + float(shot.get("pre_s", 0)) + 90) * FPS)
    movie = not (shot.get("no_movie") or "--no-movie" in args)   # fotos: sem o Movie Maker (tempo real)
    movie_args = ["--write-movie", full, "--fixed-fps", str(FPS)] if movie else []
    cmd = [GODOT, "--path", GAME] + movie_args + ["--quit-after", str(safety)] + godot_args(shot, shot_path)
    print("GRAVANDO", name, res, " ".join(cmd[3:]))
    ov = write_override(res)
    t0 = time.time()
    try:
        with open(log_path, "w", encoding="utf-8", errors="replace") as lf:
            subprocess.run(cmd, stdout=lf, stderr=subprocess.STDOUT, timeout=60 * 60)
    finally:
        os.remove(ov)
    secs = time.time() - t0
    text = open(log_path, encoding="utf-8", errors="replace").read()
    if not movie:
        print("PRONTO (sem filme)", log_path)
        return 0
    m = parse_log(text)
    if m is None:
        print("ERRO: marcas CINEMA_MARK ou total de quadros nao encontrados; veja", log_path)
        return 1
    offset = m["total"] - m["quit"] if m["quit"] else 0
    first = max(m["start"] - int(round(m["pre"] * FPS)) + offset, 0)
    last = min(m["end"] + offset, m["total"] - 1)
    n = last - first
    out = os.path.join(RAW, name + ".avi")
    subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-ss", "%.4f" % (first / FPS), "-i", full,
                    "-frames:v", str(n), "-t", "%.4f" % (n / FPS), "-c", "copy", out], check=True)
    if "--preview" in args:
        subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-i", out, "-vf", "scale=1280:-2",
                        "-c:v", "libx264", "-crf", "23", "-preset", "veryfast", "-c:a", "aac", "-b:a", "160k",
                        os.path.join(RAW, name + "_preview.mp4")], check=True)
    if "--keep" not in args:
        os.remove(full)
    errors = [l for l in text.splitlines() if "SCRIPT ERROR" in l or "Parse Error" in l]
    info = {"name": name, "shot": os.path.relpath(shot_path, ROOT).replace("\\", "/"), "res": res, "fps": FPS,
            "seconds": round(n / FPS, 2), "frames": n, "bytes": os.path.getsize(out), "record_s": round(secs),
            "date": time.strftime("%Y-%m-%d %H:%M"), "script_errors": len(errors)}
    with open(os.path.join(RAW, "index.jsonl"), "a", encoding="utf-8") as f:
        f.write(json.dumps(info, ensure_ascii=False) + "\n")
    print("PRONTO", json.dumps(info, ensure_ascii=False))
    for l in errors[:10]:
        print("  ", l)
    return 0


if __name__ == "__main__":
    sys.exit(main())
