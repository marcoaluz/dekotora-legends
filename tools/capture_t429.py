"""T-429: degraus da oficina (antes = modelo clássico no ponto fixo; depois = encaixe medido `steps_r/l`).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t429.py --tag=antes|depois [--sheets-only]
    ("antes": rode com os 5 .tres dos degraus no accessory_id antigo, ex.: `git stash` só deles)

Prints brutos em builds/capturas_t429_raw (fora do Git); folhas em docs/capturas/novos/pecas_t429/:
  t429_<tag>_cabines.png  7 cabines, Degraus cromados de perto (3/4 da frente, lado direito), dia
  t429_<tag>_lado.png     7 cabines, Degrau metálico com LED de lado, noite
  t429_<tag>_cabine.png   7 cabines, Estribo iluminado deluxe com a cabine (3/4), noite
  t429_<tag>_cargas.png   6 cargas (o lugar muda com a saia/escapamento), Degraus cromados com LED, dia
  t429_<tag>_pecas.png    as 5 peças na cabine chata (dia) + lado esquerdo
  t429_antes_depois.png   (com --tag=depois) as 7 cabines antes x depois
Um processo Godot por vez (espera o que estiver rodando; janela: não use --headless).
"""
import os
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t429_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "novos", "pecas_t429")
CABS = [("base", "chata"), ("base", "jac"), ("base", "curta"), ("base", "americana"), ("base", "flat_wide"),
        ("base", "flat_quad"), ("canter", "canter")]
CARGOS = [("dump", "curta"), ("tanker", "americana"), ("pinkbox", "curta"), ("leve", "flat_quad"), ("longo", "jac"),
          ("graneleira", "chata")]
PARTS = ["step_metal", "step_metal_led", "kw_steps", "kw_steps_led", "step_lit_dx"]


def jobs(tag):
    j = []
    for body, cab in CABS:
        j.append(("%s_%s_perto" % (tag, cab), body, cab, "kw_steps", "step_34", ""))
        j.append(("%s_%s_lado" % (tag, cab), body, cab, "step_metal_led", "step_side", "--night"))
        j.append(("%s_%s_cabine" % (tag, cab), body, cab, "step_lit_dx", "step_cab", "--night"))
    for body, cab in CARGOS:
        j.append(("%s_%s_%s_carga" % (tag, body, cab), body, cab, "kw_steps_led", "step_34", ""))
    for pid in PARTS:
        j.append(("%s_chata_%s" % (tag, pid), "base", "chata", pid, "step_34", ""))
    j.append(("%s_chata_esquerdo" % tag, "base", "chata", "kw_steps_led", "step_l34", ""))
    return j


def wait_free():
    for _ in range(600):
        out = subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower()
        if not any(line.startswith(("godot", "blender.exe")) for line in out.splitlines()):
            return
        time.sleep(3)


def run(tag):
    batch = os.path.join(RAW, "batch_%s.txt" % tag)
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view, extra in jobs(tag):
            outp = os.path.join(RAW, name + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s %s --out=%s\n" % (body, cab, parts, view, name,
                                                                                         extra, outp))
    wait_free()
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1800)


def sheet(name, files, cols, w=400):
    files = [os.path.join(RAW, f + ".png").replace("\\", "/") for f in files]
    files = [f for f in files if os.path.exists(f)]
    if not files:
        print("sem prints para", name)
        return
    out = os.path.join(OUT, name).replace("\\", "/")
    wait_free()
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
    cabs = [c for _, c in CABS]
    sheet("t429_%s_cabines.png" % tag, ["%s_%s_perto" % (tag, c) for c in cabs], 4, 400)
    sheet("t429_%s_lado.png" % tag, ["%s_%s_lado" % (tag, c) for c in cabs], 4, 400)
    sheet("t429_%s_cabine.png" % tag, ["%s_%s_cabine" % (tag, c) for c in cabs], 4, 400)
    sheet("t429_%s_cargas.png" % tag, ["%s_%s_%s_carga" % (tag, b, c) for b, c in CARGOS], 3, 420)
    sheet("t429_%s_pecas.png" % tag, ["%s_chata_%s" % (tag, p) for p in PARTS + ["esquerdo"]], 3, 420)
    if tag == "depois":
        sheet("t429_antes_depois.png", ["%s_%s_perto" % (t, c) for c in cabs for t in ("antes", "depois")], 4, 360)


main()
