"""T-522: fotos de sonda da garagem em varios angulos de camera (sem Movie Maker, ~2 min por chamada).

Uso (Git Bash, na raiz):
    "$PY" -I tools/cinema/garage_probe.py PASTA_ABS NOME --cab flat_wide --body longo [--body-hex "#1d3f8a"]
          [--cab-hex "#e9eef5"] [--day] [--angles full|four|sweep] [--compat] [--quality 3]
Grava PASTA/NOME_azAAA_elEE.png (1 por angulo), PASTA/NOME.json (roteiro de cinema) e PASTA/NOME.log.
Perfil descartavel do modo cinema (o perfil do Marco nao muda). --compat = renderizador do celular (Compatibility).
"""
import argparse
import json
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GODOT = os.environ.get("GODOT_EXE", r"D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe")
ANGLES = {
    "full": [(38, 10, 18), (38, 25, 18), (95, 8, 16), (150, 20, 14), (200, 12, 16), (270, 30, 16), (320, 45, 18),
             (20, 58, 17)],
    "four": [(38, 25, 18), (95, 8, 16), (200, 12, 16), (320, 45, 18)],
    "sweep": [(0, 30, 17), (30, 30, 17), (60, 30, 17), (90, 30, 17)],   # mesmo teto, camera girando
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("name")
    ap.add_argument("--cab", default="chata")
    ap.add_argument("--body", default="longo")
    ap.add_argument("--body-hex", default="#1d3f8a")
    ap.add_argument("--cab-hex", default="#e9eef5")
    ap.add_argument("--day", action="store_true")
    ap.add_argument("--angles", default="four", choices=sorted(ANGLES))
    ap.add_argument("--compat", action="store_true")
    ap.add_argument("--quality", type=int, default=3)
    a = ap.parse_args()
    out = os.path.abspath(a.out)
    os.makedirs(out, exist_ok=True)
    ev = [{"at": 0.2, "do": "cab", "id": a.cab}, {"at": 0.8, "do": "body", "id": a.body},
          {"at": 1.4, "do": "paint", "part": "body", "hex": a.body_hex},
          {"at": 1.8, "do": "paint", "part": "cab", "hex": a.cab_hex}, {"at": 2.2, "do": "ui", "on": False}]
    if a.day:
        ev.append({"at": 2.4, "do": "night", "on": False})   # interruptor ligado = NOITE; desligado = previa de dia
    t = 3.0
    for az, el, d in ANGLES[a.angles]:
        ev.append({"at": round(t, 2), "do": "cam", "az": az, "el": el, "dist": d, "target": [0.0, 1.8, -6.8]})
        ev.append({"at": round(t + 0.6, 2), "do": "photo",
                   "file": os.path.join(out, "%s_az%03d_el%02d.png" % (a.name, az, el)).replace("\\", "/")})
        t += 0.9
    shot = {"name": a.name, "scene": "garage", "truck": "factory", "money": 3000000, "fame": 400,
            "duration_s": round(t + 0.5, 2), "settle_s": 1.0, "quiet_mechanic": True, "events": ev}
    sp = os.path.join(out, a.name + ".json")
    with open(sp, "w", encoding="utf-8") as f:
        json.dump(shot, f, indent=1)
    cmd = [GODOT, "--path", os.path.join(ROOT, "game")]
    if a.compat:
        cmd += ["--rendering-method", "gl_compatibility"]
    cmd += ["--quit-after", "3000", "res://scenes/garage/garage.tscn", "--", "--cinema=" + sp.replace("\\", "/"),
            "--opt=show_fps=false", "--quality=%d" % a.quality, "--opt=music_volume=0.0"]
    log = os.path.join(out, a.name + ".log")
    with open(log, "w", encoding="utf-8", errors="replace") as lf:
        subprocess.run(cmd, stdout=lf, stderr=subprocess.STDOUT, timeout=600)
    text = open(log, encoding="utf-8", errors="replace").read()
    errs = [l for l in text.splitlines() if "SCRIPT ERROR" in l or "SHADER ERROR" in l or "Parse Error" in l]
    print("FOTOS", text.count("FOTO:"), "de", len(ANGLES[a.angles]), "->", out)
    for l in errs[:10]:
        print("  ", l)
    return 1 if errs else 0


if __name__ == "__main__":
    raise SystemExit(main())
