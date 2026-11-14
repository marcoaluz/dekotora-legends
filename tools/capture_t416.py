"""T-416: imagens das peças novas da Meshy montadas pelo jogo, dia e noite.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t416.py [--sheets-only] [--only=ext,editor,inside,race]

Folhas em docs/capturas_t416/:
  t416_daichi_pecas.png     grade e baú novos de perto (dia/noite), as antigas da T-399 ao lado (dia), a grade na JAC
  t416_daichi_caminhao.png  o caminhão inteiro do Daichi (peças da T-399 com a grade e o baú NOVOS), 3/4 e frente
  t416_bau_onda.png         4 quadros seguidos da luz do baú (noite): a onda andando
  t416_editor.png           editor de rivais (garagem do Daichi) com a grade e o baú em prévia, dia e noite
  t416_interior.png         garagem "ver por dentro" com banco, lustre e câmbio (dia/noite, 3 olhares) + câmera de dentro
Prints brutos em builds/capturas_t416_raw (fora do Git). Um processo Godot por vez (janela: não use --headless).
"""
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t416_raw")
OUT = os.path.join(ROOT, "docs", "capturas_t416")
NEW = "grille_ryujin_daichi,roofbox_shrine_daichi"
KIT_T399 = ["hub_ryu_daichi", "fb_ryu_daichi", "rb_ryu_daichi", "visor_ryu_daichi", "skirt_ryu_daichi", "stack_ryu_daichi",
            "underglow_ryu_daichi", "deck_oyabun_daichi"]
KIT = ",".join(KIT_T399 + NEW.split(","))


def ext_jobs():
    j = []
    for tod in ("dia", "noite"):
        j.append(("grade_nova_" + tod, "longo", "chata", "grille_ryujin_daichi", "front_close", tod, ""))
        j.append(("bau_novo_" + tod, "longo", "chata", "deck_oyabun_daichi,roofbox_shrine_daichi", "andon_q34", tod, ""))
        j.append(("kit_q34_" + tod, "longo", "chata", KIT, "q34", tod, ""))
        j.append(("kit_frente_" + tod, "longo", "chata", KIT, "front", tod, ""))
    j.append(("grade_antiga_dia", "longo", "chata", "grille_ryu_daichi", "front_close", "dia", ""))
    j.append(("bau_antigo_dia", "longo", "chata", "deck_oyabun_daichi,roofbox_ryu_daichi", "andon_q34", "dia", ""))
    j.append(("grade_nova_jac_noite", "longo", "jac", "grille_ryujin_daichi", "front_close", "noite", ""))
    for k in range(4):
        j.append(("bau_onda_%d" % k, "longo", "chata", "deck_oyabun_daichi,roofbox_shrine_daichi", "andon_q34", "noite", " --wait=26"))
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
    subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=900)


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
        garage(sc, ["--editor-select=boss_oyabun", "--editor-level=1", "--preview=grille_ryujin_daichi", "--view=front",
                    "--zoom=1.3"] + day, "editor_grade_" + tod, ui=True)
        garage(sc, ["--editor-select=boss_oyabun", "--editor-level=1", "--preview=roofbox_shrine_daichi", "--view=roof",
                    "--zoom=1.6"] + day, "editor_bau_" + tod, ui=True)


def run_inside():
    sc = "res://scenes/garage/garage.tscn"
    looks = {"volante": [], "lustre": ["--inside-look=-4,58"], "cambio": ["--inside-look=22,-24"]}
    for tod in ("dia", "noite"):
        for k, look in looks.items():
            day = ["--day"] if tod == "dia" else []
            garage(sc, ["--demo", "--noparts", "--cab=chata", "--interior-parts=t416", "--view=inside"] + look + day,
                   "dentro_%s_%s" % (k, tod))
    garage(sc, ["--demo", "--noparts", "--cab=americana", "--interior-parts=t416", "--view=inside", "--inside-look=-4,58"],
           "dentro_lustre_americana_noite")


def run_race():
    for tod, t, extra in (("dia", "day", []), ("noite", "night", []), ("noite_esq", "night", ["--look=left"])):
        name = "corrida_dentro_" + tod
        shots = os.path.join(RAW, name).replace("\\", "/")
        shutil.rmtree(shots, ignore_errors=True)
        cmd = [GODOT, "--path", "game", "--quit-after", "900", "res://scenes/race/race3d.tscn", "--",
               "--no-motion-blur", "--no-rain", "--life=off", "--start-speed=24", "--autoplay", "--event-seed=7", "--mirror=on",
               "--decorated", "--no-perf", "--cockpit", "--route=kanto_1_coast", "--start=400", "--window=1600x900",
               "--no-touch", "--quality=2", "--cab=chata", "--body=base", "--noparts", "--interior-parts=t416",
               "--time=" + t, "--shots=" + shots, "--snap-every=3"] + extra
        try:
            subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=200)
        except subprocess.TimeoutExpired:
            print("tempo esgotado:", name)
        src = os.path.join(shots, "t02_1.png")
        if os.path.exists(src):
            shutil.copy(src, os.path.join(RAW, name + ".png"))
        print("print", name, os.path.exists(src), flush=True)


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
    only = next((a.split("=", 1)[1].split(",") for a in sys.argv if a.startswith("--only=")), ["ext", "editor", "inside", "race"])
    if "--sheets-only" not in sys.argv:
        if "ext" in only:
            run_ext()
        if "editor" in only:
            run_editor()
        if "inside" in only:
            run_inside()
        if "race" in only:
            run_race()
    sheet("t416_daichi_pecas.png", ["grade_nova_dia", "grade_nova_noite", "grade_antiga_dia", "grade_nova_jac_noite",
                                    "bau_novo_dia", "bau_novo_noite", "bau_antigo_dia"], 4)
    sheet("t416_daichi_caminhao.png", ["kit_q34_dia", "kit_q34_noite", "kit_frente_dia", "kit_frente_noite"], 2, 560)
    sheet("t416_bau_onda.png", ["bau_onda_%d" % k for k in range(4)], 4)
    sheet("t416_editor.png", ["editor_grade_dia", "editor_grade_noite", "editor_bau_dia", "editor_bau_noite"], 2, 560)
    sheet("t416_interior.png", ["dentro_volante_dia", "dentro_lustre_dia", "dentro_cambio_dia", "dentro_volante_noite",
                                "dentro_lustre_noite", "dentro_cambio_noite", "dentro_lustre_americana_noite",
                                "corrida_dentro_dia", "corrida_dentro_noite", "corrida_dentro_noite_esq"], 3, 520)


main()
