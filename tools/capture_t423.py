"""T-423: imagens ANTES/DEPOIS das 4 peças externas da Meshy montadas pelo jogo (dia e noite) e miniaturas da loja.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t423.py [--sheets-only] [--only=ext,thumbs]

Folhas em docs/capturas/novos/pecas_t423/:
  t423_antes_depois.png   cada peça: caminhão de fábrica (antes) e com a peça (depois), de dia
  t423_noite.png          as 4 peças à noite (o para-choque acende as luzes âmbar e os faróis de neblina)
  t423_cabines.png        para-choque e grade em outras cabines (JAC, curta, chata larga, Canter)
Prints brutos em builds/capturas_t423_raw (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t423_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t423")
NEW = ["wheel_spike_chrome", "stack_shield_chrome", "grille_crest_chrome", "fb_fog_chrome"]
VIEW = {"wheel_spike_chrome": "wheel_close", "stack_shield_chrome": "stack34", "grille_crest_chrome": "front_close",
        "fb_fog_chrome": "front34"}
SHORT = {"wheel_spike_chrome": "aro", "stack_shield_chrome": "chamine", "grille_crest_chrome": "grade",
         "fb_fog_chrome": "parachoque"}


def ext_jobs():
    j = []
    for pid in NEW:
        s, v = SHORT[pid], VIEW[pid]
        j.append((s + "_antes_dia", "longo", "chata", "", v, "dia"))
        j.append((s + "_depois_dia", "longo", "chata", pid, v, "dia"))
        j.append((s + "_depois_noite", "longo", "chata", pid, v, "noite"))
    for cab, body in (("jac", "longo"), ("curta", "longo"), ("flat_wide", "longo"), ("canter", "canter")):
        j.append(("parachoque_%s_dia" % cab, body, cab, "fb_fog_chrome", "front34", "dia"))
        if cab != "flat_wide":
            j.append(("grade_%s_dia" % cab, body, cab, "grille_crest_chrome", "front_close", "dia"))
    return j


def run_ext():
    batch = os.path.join(RAW, "batch.txt")
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view, tod in ext_jobs():
            outp = os.path.join(RAW, name + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s%s --out=%s\n" % (
                body, cab, parts, view, name, " --night" if tod == "noite" else "", outp))
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1200)


def run_thumbs():
    cmd = [GODOT, "--path", "game", "--resolution", "640x400", "-s", "res://tools_dev/make_thumbs_t271.gd", "--",
           "--kind=parts", "--only=" + ",".join(NEW)]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600)
    subprocess.run([GODOT, "--headless", "--path", "game", "--import"], cwd=ROOT, check=False,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600)
    for i in NEW:
        print("miniatura", i, os.path.exists(os.path.join(ROOT, "game", "assets", "ui", "thumbs", "parts", i + ".png")))


def sheet(name, files, cols, w=400):
    files = [os.path.join(RAW, f + ".png").replace("\\", "/") for f in files]
    files = [f for f in files if os.path.exists(f)]
    if not files:
        print("sem prints para", name)
        return
    out = os.path.join(OUT, name).replace("\\", "/")
    cmd = [GODOT, "--headless", "--path", "game", "-s", "res://tools_dev/make_compare_sheet.gd", "--",
           "--out=" + out, "--cols=%d" % cols, "--w=%d" % w] + files
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print("folha", out, flush=True)


def main():
    os.makedirs(RAW, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["ext", "thumbs"])
    if "--sheets-only" not in sys.argv:
        if "ext" in only:
            run_ext()
        if "thumbs" in only:
            run_thumbs()
    sheet("t423_antes_depois.png", [SHORT[p] + s for p in NEW for s in ("_antes_dia", "_depois_dia")], 2, 560)
    sheet("t423_noite.png", [SHORT[p] + "_depois_noite" for p in NEW], 2, 560)
    sheet("t423_cabines.png", ["parachoque_depois_dia"] + ["parachoque_%s_dia" % c for c in ("jac", "curta", "flat_wide", "canter")]
          + ["grade_depois_dia"] + ["grade_%s_dia" % c for c in ("jac", "curta", "canter")], 3, 480)


main()
