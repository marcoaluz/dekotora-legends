"""T-430: foguetes da Meshy dos chefes com a seção dos foguetes da oficina (comparação no mesmo caminhão).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t430.py --tag=antes|depois [--sheets-only]

Folhas em docs/capturas_t430/ (TAG = antes ou depois):
  t430_TAG_lado_a_lado.png  no mesmo caminhão (longo chata), de cima/trás, 3/4 da frente e de perto: foguetes da
                            oficina (redondo, quadrado, LED, duplo, tracejado) e os 4 dos chefes (foguete da Meshy e
                            barra do Daichi e do Renji)
  t430_TAG_caminhoes.png    os 2 foguetes da Meshy na Canter (4,5 m), leve chata, base JAC e longo curta (10,5 m), de
                            cima/trás
  t430_TAG_kits.png         caminhão inteiro dos chefes (kit com torii/leque e baú, T-424), dia e noite
Prints brutos em builds/capturas_t430_raw/TAG (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
OUT = os.path.join(ROOT, "docs", "capturas_t430")
SIDE = ["rocket_round", "rocket_square", "rocket_led", "rocket_twin", "rocket_neon_dash", "rocket_ryu_missile_daichi",
        "rocket_deco_ship_renji", "rocket_ryu_daichi", "rocket_deco_renji"]
SIDE_VIEWS = ["roof_back", "q34", "roof_corner"]
TRUCKS = [("canter", "canter"), ("leve", "chata"), ("base", "jac"), ("longo", "curta")]
MESHY = ["rocket_ryu_missile_daichi", "rocket_deco_ship_renji"]
DAICHI_KIT = ["hub_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi", "underglow_ryu_daichi", "grille_ryujin_daichi",
              "fb_samurai_daichi", "rb_uroko_daichi", "deck_torii_daichi", "roofbox_shrine_daichi", "visor_ryu_megane_daichi",
              "rocket_ryu_missile_daichi"]
RENJI_KIT = ["hub_deco_renji", "skirt_deco_renji", "stack_deco_renji", "underglow_deco_renji", "grille_neon_renji",
             "deck_fan_renji", "roofcyl_twin_led", "visor_deco_specs_renji", "rocket_deco_ship_renji", "fb_deco_sky_renji",
             "rb_deco_sky_renji"]


def tag() -> str:
    return next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--tag=")), "depois")


def raw() -> str:
    return os.path.join(ROOT, "builds", "capturas_t430_raw", tag())


def jobs():
    j = []
    for pid in SIDE:
        for view in SIDE_VIEWS:
            j.append((f"lado_{pid}_{view}", "longo", "chata", pid, view, False))
    for pid in MESHY:
        for body, cab in TRUCKS:
            j.append((f"cam_{pid}_{body}_{cab}", body, cab, pid, "roof_back", False))   # (q34 não mostra o teto da leve chata)
    for kit, parts in (("daichi", DAICHI_KIT), ("renji", RENJI_KIT)):
        for view in ("q34_back", "roof_back", "roof_corner"):
            for night in (False, True):
                if night and view != "q34_back":
                    continue
                j.append((f"kit_{kit}_{view}_{'noite' if night else 'dia'}", "longo", "chata", ",".join(parts), view, night))
    return j


def run():
    os.makedirs(raw(), exist_ok=True)
    batch = os.path.join(raw(), "batch.txt")
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view, night in jobs():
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
    if "--sheets-only" not in sys.argv:
        run()
    t = tag()
    sheet(f"t430_{t}_lado_a_lado.png", [f"lado_{p}_{v}" for p in SIDE for v in SIDE_VIEWS], 3, 380)
    sheet(f"t430_{t}_caminhoes.png", [f"cam_{p}_{b}_{c}" for b, c in TRUCKS for p in MESHY], 4)
    sheet(f"t430_{t}_kits.png", [n for n, *_ in jobs() if n.startswith("kit_")], 4)


main()
