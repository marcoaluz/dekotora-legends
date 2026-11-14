"""T-407 (lote 1 da parte 4 do 23F): imagens das 6 rodas da Meshy montadas pelo jogo (tools_dev/shot_t231.gd), dia e noite.

Uso (raiz do projeto, Git Bash; precisa de janela, um processo Godot por vez):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t407.py [--sheets-only]

Folhas em docs/capturas/novos/rodas/:
  rodas_<id>.png      uma roda: 4 ângulos (3/4 da frente de perto, de lado na roda da frente, rodas de trás de lado,
                      3/4 de trás no arco de trás); linha de cima = dia, de baixo = noite
  rodas_todas.png     as 6 rodas no mesmo ângulo (3/4 da frente de perto), dia em cima e noite embaixo
Prévia do catálogo (fora do APK: previews/.gdignore): game/assets/vehicles/dekotora/previews/t407_<id>_day.png.
Prints brutos em builds/capturas_t407_raw (fora do Git).
"""
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t407_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "novos", "rodas")
PREV = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "previews")
IDS = ["wheel_chrome_spokes", "wheel_deep_dish", "wheel_star", "wheel_turbine", "wheel_neon", "wheel_rusty_work"]
VIEWS = ["wheel_close", "wheel_front", "wheels_rear", "fender_close"]


def jobs():
    out = []
    for pid in IDS:
        for view in VIEWS:
            for night in (False, True):
                out.append({"name": "%s_%s_%s" % (pid, view, "noite" if night else "dia"), "parts": pid, "view": view,
                            "night": night})
    return out


def write_batch(js, path):
    with open(path, "w", encoding="utf-8") as f:
        for j in js:
            outp = os.path.join(RAW, j["name"] + ".png").replace("\\", "/")
            f.write("--body=base --cab=chata --parts=%s --view=%s --label=%s%s --out=%s\n" % (
                j["parts"], j["view"], j["name"], " --night" if j["night"] else "", outp))


def run_shots(batch):
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    print(" ".join(cmd), flush=True)
    subprocess.run(cmd, cwd=ROOT, check=False)


def sheet(name, files, cols, w=320):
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
    if "--sheets-only" not in sys.argv:
        b = os.path.join(RAW, "batch.txt")
        write_batch(jobs(), b)
        run_shots(b)
    for pid in IDS:
        sheet("rodas_%s.png" % pid, ["%s_%s_%s" % (pid, v, t) for t in ("dia", "noite") for v in VIEWS], 4)
        src = os.path.join(RAW, "%s_wheel_close_dia.png" % pid)
        if os.path.exists(src):
            shutil.copyfile(src, os.path.join(PREV, "t407_%s_day.png" % pid))
    sheet("rodas_todas.png", ["%s_wheel_close_%s" % (pid, t) for t in ("dia", "noite") for pid in IDS], 6)


main()
