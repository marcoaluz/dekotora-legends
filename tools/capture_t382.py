"""T-382: imagens dos tetos raros (torii, leque, pagode) montados pelo jogo (tools_dev/shot_t231.gd).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t382.py [--sheets-only]

Folhas em docs/capturas/pecas/t382/ (legenda em docs/capturas/pecas/LEGENDA.md, secao T-382):
  t382_<peca>_angulos.png  4 angulos (3/4 frente, frente, lado, 3/4 de tras e de cima), dia em cima e noite embaixo,
                           cabine chata (carga base), cor de fabrica da peca;
  t382_cabines_<peca>.png  a peca nas 7 cabines (3/4 frente, dia): chata, JAC, curta, americana, HAYATE larga,
                           HAYATE quad, Canter;
  t382_dano.png            estados de dano a noite (inteira, amassada, quebrada), uma linha por peca;
  t382_animacao.png        noite, 3/4 frente, 4 quadros seguidos de cada peca (a luz andando).
Prints brutos em builds/capturas_t382_raw (fora do Git). Um processo Godot por vez (janela: nao use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t382_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "pecas", "t382")
PARTS = ["deck_torii", "deck_sensu", "deck_pagoda"]
VIEWS = ["andon_q34", "andon_front", "andon_side", "andon_back34"]
CABS = [("base", "chata"), ("base", "jac"), ("base", "curta"), ("base", "americana"), ("base", "flat_wide"),
        ("base", "flat_quad"), ("canter", "canter")]


def jobs():
    out = []
    for p in PARTS:
        for night in (False, True):
            for v in VIEWS:
                out.append({"name": f"{p}_{'noite' if night else 'dia'}_{v}", "body": "base", "cab": "chata", "parts": p,
                            "view": v, "night": night, "extra": ""})
        for body, cab in CABS:
            out.append({"name": f"{p}_cab_{cab}", "body": body, "cab": cab, "parts": p, "view": "andon_q34", "night": False,
                        "extra": ""})
        for st in ("ok", "dent", "broken"):
            out.append({"name": f"{p}_dano_{st}", "body": "base", "cab": "chata", "parts": p, "view": "andon_q34",
                        "night": True, "extra": "" if st == "ok" else f" --state={p}:{st}"})
        for k in range(4):                     # quadros da animacao: o mesmo print em instantes seguidos
            out.append({"name": f"{p}_anim_{k}", "body": "base", "cab": "chata", "parts": p, "view": "andon_q34",
                        "night": True, "extra": " --wait=26"})
    return out


def write_batch(js, path):
    with open(path, "w", encoding="utf-8") as f:
        for j in js:
            label = j["name"]
            outp = os.path.join(RAW, j["name"] + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s%s%s --out=%s\n" % (
                j["body"], j["cab"], j["parts"], j["view"], label, " --night" if j["night"] else "", j["extra"], outp))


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
        write_batch(jobs(), b)               # (os 4 quadros da animacao saem em sequencia, ~0,7 s um do outro: --wait)
        run_shots(b)
    for p in PARTS:
        sheet(f"t382_{p}_angulos.png", [f"{p}_{t}_{v}" for t in ("dia", "noite") for v in VIEWS], 4)
        sheet(f"t382_cabines_{p}.png", [f"{p}_cab_{cab}" for _, cab in CABS], 4)
    sheet("t382_dano.png", [f"{p}_dano_{s}" for p in PARTS for s in ("ok", "dent", "broken")], 3)
    sheet("t382_animacao.png", [f"{p}_anim_{k}" for p in PARTS for k in range(4)], 4)


main()
