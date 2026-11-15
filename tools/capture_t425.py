"""T-425: foguetes dos chefes do tamanho da caçamba (foguete da Meshy cortado em cabeça/meio/cauda, o meio repete).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t425.py --tag=antes|depois [--sheets-only] [--only=meshy,bars,kits]

Folhas em docs/capturas_t425/ (TAG = antes ou depois):
  t425_TAG_daichi.png  foguete do dragão (Meshy) em 6 caminhões de comprimentos diferentes (Canter 4,5 m a longo curta
                       10,5 m), 3/4 da frente e de lado, dia
  t425_TAG_renji.png   foguete art déco (Meshy), o mesmo
  t425_TAG_barras.png  barras esticáveis dos dois chefes nos mesmos caminhões (de lado)
  t425_TAG_kits.png    caminhão inteiro dos chefes com o foguete da Meshy + torii/leque com baú (T-424), dia e noite,
                       e de perto (cabeça, meio, cauda)
Prints brutos em builds/capturas_t425_raw/TAG (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
OUT = os.path.join(ROOT, "docs", "capturas_t425")
TRUCKS = [("canter", "canter"), ("leve", "chata"), ("leve", "curta"), ("base", "chata"), ("alubox", "jac"),
          ("longo", "curta")]
MESHY = [("daichi", "rocket_ryu_missile_daichi"), ("renji", "rocket_deco_ship_renji")]
BARS = [("barra_daichi", "rocket_ryu_daichi"), ("barra_renji", "rocket_deco_renji")]
DAICHI_KIT = ["hub_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi", "underglow_ryu_daichi", "grille_ryujin_daichi",
              "fb_samurai_daichi", "rb_uroko_daichi", "deck_torii_daichi", "roofbox_shrine_daichi", "visor_ryu_megane_daichi",
              "rocket_ryu_missile_daichi"]
RENJI_KIT = ["hub_deco_renji", "skirt_deco_renji", "stack_deco_renji", "underglow_deco_renji", "grille_neon_renji",
             "deck_fan_renji", "roofcyl_twin_led", "visor_deco_specs_renji", "rocket_deco_ship_renji", "fb_deco_sky_renji",
             "rb_deco_sky_renji"]


def tag() -> str:
    return next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--tag=")), "depois")


def raw() -> str:
    return os.path.join(ROOT, "builds", "capturas_t425_raw", tag())


def jobs(only):
    j = []
    if "meshy" in only:
        for name, pid in MESHY:
            for body, cab in TRUCKS:
                for view in ("q34", "side"):
                    j.append((f"{name}_{body}_{cab}_{view}", body, cab, pid, view, False))
    if "bars" in only:
        for name, pid in BARS:
            for body, cab in TRUCKS:
                j.append((f"{name}_{body}_{cab}_side", body, cab, pid, "side", False))
    if "kits" in only:
        for kit, parts in (("daichi", DAICHI_KIT), ("renji", RENJI_KIT)):
            for view in ("q34", "q34_back", "roof_back", "horn34", "roof_corner"):
                for night in (False, True):
                    if night and view in ("roof_back", "roof_corner"):
                        continue
                    j.append((f"kit_{kit}_{view}_{'noite' if night else 'dia'}", "longo", "chata", ",".join(parts), view,
                              night))
    return j


def run(only):
    os.makedirs(raw(), exist_ok=True)
    batch = os.path.join(raw(), "batch.txt")
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view, night in jobs(only):
            outp = os.path.join(raw(), name + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s%s --out=%s\n" % (
                body, cab, parts, view, f"{tag()}_{name}", " --night" if night else "", outp))
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=2400)


def sheet(name, files, cols, w=420):
    files = [os.path.join(raw(), f + ".png").replace("\\", "/") for f in files]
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
    os.makedirs(OUT, exist_ok=True)
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["meshy", "bars", "kits"])
    if "--sheets-only" not in sys.argv:
        run(only)
    t = tag()
    for name, _pid in MESHY:
        sheet(f"t425_{t}_{name}.png", [f"{name}_{b}_{c}_{v}" for b, c in TRUCKS for v in ("q34", "side")], 4)
    sheet(f"t425_{t}_barras.png", [f"{n}_{b}_{c}_side" for b, c in TRUCKS for n, _p in BARS], 4)
    sheet(f"t425_{t}_kits.png", [n for n, *_ in jobs(["kits"])], 4)


main()
