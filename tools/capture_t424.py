"""T-424: torii do Daichi e leque do Renji COM o baú (2ª parte do teto): o baú no teto e o topo em cima, encolhido.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t424.py [--sheets-only] [--only=ext,editor]

Folhas em docs/capturas_t424/:
  t424_daichi.png   torii + santuário, torii + baú do dragão, torii + baú cromado; frente, 3/4, de trás; dia e noite
  t424_renji.png    leque + cilindros com LED, leque + baú com LED, leque + cilindro cromado; dia e noite
  t424_cabines.png  torii + santuário e leque + cilindros nas 7 cabines (chata, JAC, curta, americana, chata larga,
                    chata quádrupla, Canter)
  t424_kits.png     caminhão inteiro do Daichi (kit T-421 com o santuário) e do Renji (kit T-421 com cilindros), dia e noite
(`--only=editor` grava prints do editor de rivais em builds/capturas_t424_raw: o nível 1 do Daichi não tem baú, só o torii.)
Prints brutos em builds/capturas_t424_raw (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t424_raw")
OUT = os.path.join(ROOT, "docs", "capturas_t424")
DAICHI_KIT = ["hub_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi", "underglow_ryu_daichi", "grille_ryujin_daichi",
              "fb_samurai_daichi", "rb_uroko_daichi", "deck_torii_daichi", "roofbox_shrine_daichi", "visor_ryu_uroko_daichi",
              "rocket_ryu_daichi"]
RENJI_KIT = ["hub_deco_renji", "skirt_deco_renji", "stack_deco_renji", "underglow_deco_renji", "grille_neon_renji",
             "deck_fan_renji", "roofcyl_twin_led", "visor_deco_sky_renji", "rocket_deco_renji", "fb_deco_sky_renji",
             "rb_deco_sky_renji"]
PAIRS = [("torii_santuario", "deck_torii_daichi,roofbox_shrine_daichi"),
         ("torii_dragao", "deck_torii_daichi,roofbox_ryu_daichi"),
         ("torii_cromado", "deck_torii_daichi,roofbox_chrome"),
         ("leque_cilindros", "deck_fan_renji,roofcyl_twin_led"),
         ("leque_bau_led", "deck_fan_renji,roofbox_led"),
         ("leque_cilindro", "deck_fan_renji,roofcyl_chrome")]
CABS = [("chata", "longo"), ("jac", "longo"), ("curta", "longo"), ("americana", "longo"), ("flat_wide", "longo"),
        ("flat_quad", "longo"), ("canter", "canter")]


def ext_jobs():
    j = []
    for tod in ("dia", "noite"):
        for name, parts in PAIRS:
            for view in ("cab34", "front"):
                j.append((f"{name}_{view}_{tod}", "longo", "chata", parts, view, tod))
        for kit, parts in (("daichi", DAICHI_KIT), ("renji", RENJI_KIT)):
            for view in ("q34", "q34_back"):
                j.append((f"kit_{kit}_{view}_{tod}", "longo", "chata", ",".join(parts), view, tod))
    for cab, body in CABS:
        j.append((f"cab_torii_{cab}", body, cab, PAIRS[0][1], "cab34", "dia"))
        j.append((f"cab_leque_{cab}", body, cab, PAIRS[3][1], "cab34", "dia"))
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
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=2400)


def run_editor():
    sc = "res://scenes/creator/rival_garage.tscn"
    for tod in ("dia", "noite"):
        day = ["--day"] if tod == "dia" else []
        out = os.path.join(RAW, "editor_" + tod + ".png").replace("\\", "/")
        cmd = [GODOT, "--path", "game", "--resolution", "1600x900", "--position", "0,0", sc, "--",
               "--editor-select=boss_oyabun", "--editor-level=1", "--preview=deck_torii_daichi", "--view=front",
               "--zoom=1.9", "--shot-size=1600x900", "--shot=" + out] + day
        try:
            subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=150)
        except subprocess.TimeoutExpired:
            print("tempo esgotado: editor", tod)
        print("print editor", tod, os.path.exists(out), flush=True)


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
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["ext"])
    if "--sheets-only" not in sys.argv:
        if "ext" in only:
            run_ext()
        if "editor" in only:
            run_editor()
    vt = lambda names: [f"{n}_{v}_{t}" for n in names for t in ("dia", "noite") for v in ("cab34", "front")]  # noqa: E731
    sheet("t424_daichi.png", vt([p[0] for p in PAIRS[:3]]), 4, 420)
    sheet("t424_renji.png", vt([p[0] for p in PAIRS[3:]]), 4, 420)
    sheet("t424_cabines.png", [f"cab_{k}_{c}" for c, _ in CABS for k in ("torii", "leque")], 4, 420)
    sheet("t424_kits.png", [f"kit_{k}_{v}_{t}" for k in ("daichi", "renji") for t in ("dia", "noite")
                            for v in ("q34", "q34_back")], 4, 420)


main()
