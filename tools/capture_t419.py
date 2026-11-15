"""T-419: imagens das 4 peças da Meshy (lote 2) montadas pelo jogo, dia e noite.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t419.py [--sheets-only] [--only=ext,editor,thumbs]

Folhas em docs/capturas_t419/:
  t419_pecas.png          cada peça de perto, dia e noite (bull-bar, samurai, traseiro das escamas com freio, grade do Renji)
  t419_bullbar_cabines.png o bull-bar (loja) nas cabines chata, JAC, curta, americana, chata larga e Canter (a faixa do
                          meio estica/encolhe com a altura livre de cada uma)
  t419_daichi_caminhao.png caminhão inteiro do Daichi (T-399 + T-416 + samurai e escamas novos), frente, 3/4 e trás
  t419_renji_caminhao.png  caminhão inteiro do Renji com a grade de neon azul, frente e 3/4
  t419_editor.png          editor de rivais (Daichi e Renji) com as peças novas em prévia, dia e noite
Prints brutos em builds/capturas_t419_raw (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t419_raw")
OUT = os.path.join(ROOT, "docs", "capturas_t419")
NEW = ["fb_bullbar_led", "fb_samurai_daichi", "rb_uroko_daichi", "grille_neon_renji"]
DAICHI = ["hub_ryu_daichi", "visor_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi", "underglow_ryu_daichi",
          "deck_oyabun_daichi", "grille_ryujin_daichi", "roofbox_shrine_daichi", "fb_samurai_daichi", "rb_uroko_daichi"]
RENJI = ["hub_deco_renji", "fb_deco_renji", "rb_deco_renji", "visor_deco_renji", "skirt_deco_renji", "stack_deco_renji",
         "underglow_deco_renji", "deck_crown_renji", "grille_neon_renji"]


def ext_jobs():
    j = []
    for tod in ("dia", "noite"):
        j.append(("bullbar_" + tod, "longo", "chata", "fb_bullbar_led", "front34", tod, ""))
        j.append(("samurai_" + tod, "longo", "chata", "fb_samurai_daichi", "front34", tod, ""))
        j.append(("uroko_" + tod, "longo", "chata", "rb_uroko_daichi", "back34", tod, ""))
        j.append(("grade_renji_" + tod, "longo", "chata", "grille_neon_renji", "front_close", tod, ""))
        j.append(("daichi_frente_" + tod, "longo", "chata", ",".join(DAICHI), "front", tod, ""))
        j.append(("daichi_q34_" + tod, "longo", "chata", ",".join(DAICHI), "q34", tod, ""))
        j.append(("daichi_tras_" + tod, "longo", "chata", ",".join(DAICHI), "back34", tod, ""))
        j.append(("renji_frente_" + tod, "longo", "chata", ",".join(RENJI), "front", tod, ""))
        j.append(("renji_q34_" + tod, "longo", "chata", ",".join(RENJI), "q34", tod, ""))
    j.append(("uroko_freio_noite", "longo", "chata", "rb_uroko_daichi", "back34", "noite", " --brake"))
    for cab, body in (("jac", "longo"), ("curta", "longo"), ("americana", "longo"), ("flat_wide", "longo"), ("canter", "canter")):
        j.append(("bullbar_%s_dia" % cab, body, cab, "fb_bullbar_led", "front34", "dia", ""))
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
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1200)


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
        garage(sc, ["--editor-select=boss_oyabun", "--editor-level=1", "--preview=fb_samurai_daichi", "--view=front",
                    "--zoom=1.3"] + day, "editor_samurai_" + tod, ui=True)
        garage(sc, ["--editor-select=boss_suit", "--editor-level=1", "--preview=grille_neon_renji", "--view=front",
                    "--zoom=1.3"] + day, "editor_renji_" + tod, ui=True)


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
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["ext", "editor", "thumbs"])
    if "--sheets-only" not in sys.argv:
        if "ext" in only:
            run_ext()
        if "editor" in only:
            run_editor()
        if "thumbs" in only:
            run_thumbs()
    sheet("t419_pecas.png", ["bullbar_dia", "bullbar_noite", "samurai_dia", "samurai_noite", "uroko_dia", "uroko_noite",
                             "uroko_freio_noite", "grade_renji_dia", "grade_renji_noite"], 3, 480)
    sheet("t419_bullbar_cabines.png", ["bullbar_dia"] + ["bullbar_%s_dia" % c for c in ("jac", "curta", "americana",
                                                                                         "flat_wide", "canter")], 3, 480)
    sheet("t419_daichi_caminhao.png", ["daichi_frente_dia", "daichi_frente_noite", "daichi_q34_dia", "daichi_q34_noite",
                                       "daichi_tras_dia", "daichi_tras_noite"], 2, 560)
    sheet("t419_renji_caminhao.png", ["renji_frente_dia", "renji_frente_noite", "renji_q34_dia", "renji_q34_noite"], 2, 560)
    sheet("t419_editor.png", ["editor_samurai_dia", "editor_samurai_noite", "editor_renji_dia", "editor_renji_noite"], 2, 560)


main()
