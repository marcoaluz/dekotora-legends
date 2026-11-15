"""T-421: imagens das 12 peças novas dos chefes montadas pelo jogo, dia e noite (cópia do fluxo da capture_t419).

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t421.py [--sheets-only] [--only=ext,editor,thumbs]

Folhas em docs/capturas_t421/:
  t421_pecas_daichi.png   torii, viseiras (placa e óculos), barra e foguete do Daichi, dia e noite
  t421_pecas_renji.png    leque, viseiras, barra, foguete, para-choques (traseiro também no freio), dia e noite
  t421_daichi_caminhao.png caminhão inteiro do Daichi (T-399/T-416/T-419 + torii, viseira placa, barra), frente, 3/4,
                          trás, dia e noite; e a 2ª montagem (foguete + viseira óculos)
  t421_renji_caminhao.png  caminhão inteiro do Renji (leque, viseira placa, barra, para-choques novos) e a 2ª montagem
  t421_cabines.png        torii, leque e as 4 viseiras nas cabines JAC, curta, americana, chata larga e Canter
  t421_editor.png         editor de rivais (Daichi e Renji) com o topo novo em prévia, dia e noite
Prints brutos em builds/capturas_t421_raw (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t421_raw")
OUT = os.path.join(ROOT, "docs", "capturas_t421")
NEW = ["deck_torii_daichi", "visor_ryu_uroko_daichi", "visor_ryu_megane_daichi", "rocket_ryu_daichi",
       "rocket_ryu_missile_daichi", "deck_fan_renji", "visor_deco_sky_renji", "visor_deco_specs_renji", "rocket_deco_renji",
       "rocket_deco_ship_renji", "fb_deco_sky_renji", "rb_deco_sky_renji"]
DAICHI_BASE = ["hub_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi", "underglow_ryu_daichi", "grille_ryujin_daichi",
               "fb_samurai_daichi", "rb_uroko_daichi"]
DAICHI_A = DAICHI_BASE + ["deck_torii_daichi", "visor_ryu_uroko_daichi", "rocket_ryu_daichi"]
DAICHI_B = DAICHI_BASE + ["deck_oyabun_daichi", "roofbox_shrine_daichi", "visor_ryu_megane_daichi", "rocket_ryu_missile_daichi"]
RENJI_BASE = ["hub_deco_renji", "skirt_deco_renji", "stack_deco_renji", "underglow_deco_renji", "grille_neon_renji"]
RENJI_A = RENJI_BASE + ["deck_fan_renji", "visor_deco_sky_renji", "rocket_deco_renji", "fb_deco_sky_renji", "rb_deco_sky_renji"]
RENJI_B = RENJI_BASE + ["deck_crown_renji", "fb_deco_renji", "rb_deco_renji", "visor_deco_specs_renji", "rocket_deco_ship_renji"]
SINGLE = [("torii", "deck_torii_daichi", "cab34"), ("uroko", "visor_ryu_uroko_daichi", "front_close"),
          ("megane", "visor_ryu_megane_daichi", "front_close"), ("barra_daichi", "rocket_ryu_daichi", "roof_back"),
          ("missil", "rocket_ryu_missile_daichi", "horn34"), ("leque", "deck_fan_renji", "cab34"),
          ("sky", "visor_deco_sky_renji", "front_close"), ("specs", "visor_deco_specs_renji", "front_close"),
          ("barra_renji", "rocket_deco_renji", "roof_back"), ("nave", "rocket_deco_ship_renji", "horn34"),
          ("fb_sky", "fb_deco_sky_renji", "front34"), ("rb_sky", "rb_deco_sky_renji", "back34")]


def ext_jobs():
    j = []
    for tod in ("dia", "noite"):
        for name, pid, view in SINGLE:
            j.append((f"{name}_{tod}", "longo", "chata", pid, view, tod, ""))
        for kit, parts in (("daichi", DAICHI_A), ("renji", RENJI_A)):
            for view in ("front", "q34", "q34_back"):
                j.append((f"{kit}_{view}_{tod}", "longo", "chata", ",".join(parts), view, tod, ""))
    j.append(("rb_sky_freio_noite", "longo", "chata", "rb_deco_sky_renji", "back34", "noite", " --brake"))
    for kit, parts in (("daichi_b", DAICHI_B), ("renji_b", RENJI_B)):
        for view in ("q34", "q34_back"):
            j.append((f"{kit}_{view}_dia", "longo", "chata", ",".join(parts), view, "dia", ""))
    for cab, body in (("jac", "longo"), ("curta", "longo"), ("americana", "longo"), ("flat_wide", "longo"), ("canter", "canter")):
        j.append((f"cab_torii_{cab}", body, cab, "deck_torii_daichi,visor_ryu_uroko_daichi", "cab34", "dia", ""))
        j.append((f"cab_leque_{cab}", body, cab, "deck_fan_renji,visor_deco_specs_renji", "cab34", "dia", ""))
    return j


def run_ext():
    batch = os.path.join(RAW, "batch.txt")
    with open(batch, "w", encoding="utf-8") as f:
        for name, body, cab, parts, view, tod, extra in ext_jobs():
            outp = os.path.join(RAW, name + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s%s%s --out=%s\n" % (
                body, cab, parts, view, name, " --night" if tod == "noite" else "", extra, outp))
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=2400)


def garage(scene, args, name, ui=False):
    out = os.path.join(RAW, name + ".png").replace("\\", "/")
    cmd = [GODOT, "--path", "game", "--resolution", "1600x900", "--position", "0,0", scene, "--"] + args + \
          ["--shot-size=1600x900", "--shot=" + out] + ([] if ui else ["--hideui"])
    try:
        subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=150)
    except subprocess.TimeoutExpired:
        print("tempo esgotado:", name)
    print("print", name, os.path.exists(out), flush=True)


def run_editor():
    sc = "res://scenes/creator/rival_garage.tscn"
    for tod in ("dia", "noite"):
        day = ["--day"] if tod == "dia" else []
        garage(sc, ["--editor-select=boss_oyabun", "--editor-level=1", "--preview=deck_torii_daichi", "--view=front",
                    "--zoom=1.9"] + day, "editor_torii_" + tod, ui=True)
        garage(sc, ["--editor-select=boss_suit", "--editor-level=1", "--preview=deck_fan_renji", "--view=front",
                    "--zoom=1.9"] + day, "editor_leque_" + tod, ui=True)


def run_thumbs():
    cmd = [GODOT, "--path", "game", "--resolution", "640x400", "-s", "res://tools_dev/make_thumbs_t271.gd", "--",
           "--kind=parts", "--only=" + ",".join(NEW)]
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=900)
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
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["ext", "editor", "thumbs"])
    if "--sheets-only" not in sys.argv:
        if "ext" in only:
            run_ext()
        if "editor" in only:
            run_editor()
        if "thumbs" in only:
            run_thumbs()
    dn = lambda names: [f"{n}_{t}" for n in names for t in ("dia", "noite")]  # noqa: E731
    sheet("t421_pecas_daichi.png", dn(["torii", "uroko", "megane", "barra_daichi", "missil"]), 4, 420)
    sheet("t421_pecas_renji.png", dn(["leque", "sky", "specs", "barra_renji", "nave", "fb_sky", "rb_sky"]) +
          ["rb_sky_freio_noite"], 4, 420)
    sheet("t421_daichi_caminhao.png", dn(["daichi_front", "daichi_q34", "daichi_q34_back"]) +
          ["daichi_b_q34_dia", "daichi_b_q34_back_dia"], 2, 560)
    sheet("t421_renji_caminhao.png", dn(["renji_front", "renji_q34", "renji_q34_back"]) +
          ["renji_b_q34_dia", "renji_b_q34_back_dia"], 2, 560)
    sheet("t421_cabines.png", [f"cab_{k}_{c}" for c in ("jac", "curta", "americana", "flat_wide", "canter")
                               for k in ("torii", "leque")], 4, 420)
    sheet("t421_editor.png", ["editor_torii_dia", "editor_torii_noite", "editor_leque_dia", "editor_leque_noite"], 2, 560)


main()
