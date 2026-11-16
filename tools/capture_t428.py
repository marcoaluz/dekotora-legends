"""T-428: escapamento alto na caçamba com cabine chata, americana e HAYATE (antes x depois do protetor perfurado).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t428.py --tag=antes|depois [--sheets-only]

Prints brutos em builds/capturas_t428_raw (fora do Git); folhas em docs/capturas/novos/pecas_t428/:
  t428_<tag>.png       3 cabines x (sem peça, escapamento em J, escapamento do chefe), vista da frente/esquerda
  t428_<tag>_perto.png  as mesmas, de perto (lado direito, a câmera quase encosta no escapamento)
  t428_<tag>_lona.png  3 cabines com a lona da caçamba + escapamento duplo de neon (vista de lado e de trás)
  t428_antes_depois.png  (com --tag=depois) as 2 vistas lado a lado por cabine
Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t428_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t428")
CABS = ["chata", "americana", "flat_wide"]
PARTS = [("fabrica", ""), ("j", "stack_j_amber"), ("chefe", "stack_ryu_daichi")]


def jobs(tag):
    j = []
    for cab in CABS:
        for short, pid in PARTS:
            j.append(("%s_%s_%s" % (tag, cab, short), "dump", cab, pid, "ladder34"))
            j.append(("%s_%s_%s_perto" % (tag, cab, short), "dump", cab, pid, "stack34"))
        j.append(("%s_%s_lona" % (tag, cab), "dump", cab, "dump_tarp_roll,stack_neon_twin", "q34"))
        j.append(("%s_%s_lona_tras" % (tag, cab), "dump", cab, "dump_tarp_roll,stack_neon_twin", "roof_front"))
    return j


def run(tag):
    batch = os.path.join(RAW, "batch_%s.txt" % tag)
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view in jobs(tag):
            outp = os.path.join(RAW, name + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s --out=%s\n" % (body, cab, parts, view, name, outp))
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1200)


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
    tag = next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--tag=")), "antes")
    if "--sheets-only" not in sys.argv:
        run(tag)
    sheet("t428_%s.png" % tag, ["%s_%s_%s" % (tag, c, s) for c in CABS for s, _ in PARTS], 3, 420)
    sheet("t428_%s_perto.png" % tag, ["%s_%s_%s_perto" % (tag, c, s) for c in CABS for s, _ in PARTS], 3, 420)
    sheet("t428_%s_lona.png" % tag, ["%s_%s_%s" % (tag, c, s) for c in CABS for s in ("lona", "lona_tras")], 2, 480)
    if tag == "depois":
        sheet("t428_antes_depois.png", ["%s_%s_%s" % (t, c, s) for c in CABS for s in ("j", "chefe") for t in ("antes", "depois")],
              4, 360)


main()
