"""T-399 (lote 1): imagens das pecas exclusivas dos chefes montadas pelo jogo (tools_dev/shot_t231.gd), dia e noite.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t399.py [--sheets-only]

Folhas em docs/capturas_t399/ (legenda em docs/capturas_t399/LEGENDA.md):
  t399_daichi_pecas.png / t399_renji_pecas.png   cada peca sozinha no caminhao de teste (cabine chata; carga do chefe:
                                                 Daichi = bau longo, Renji = bau de aluminio), dia e noite lado a lado
  t399_renji_x_daichi.png                        o caminhao inteiro de cada chefe (todas as pecas do lote), 3/4 da frente
                                                 e de tras, dia e noite: um chefe por linha
  t399_coroa_animacao.png / t399_dragao_animacao.png   4 quadros seguidos da luz propria (noite)
Prints brutos em builds/capturas_t399_raw (fora do Git). Um processo Godot por vez (janela: nao use --headless).
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t399_raw")
OUT = os.path.join(ROOT, "docs", "capturas_t399")
BOSS = {
    "daichi": {"body": "longo", "parts": [
        ("hub_ryu_daichi", "wheel_close"), ("grille_ryu_daichi", "front_close"), ("fb_ryu_daichi", "fb_ref"),
        ("rb_ryu_daichi", "rb_34"), ("visor_ryu_daichi", "visor_close"), ("skirt_ryu_daichi", "sk_ref"),
        ("stack_ryu_daichi", "stack34"), ("underglow_ryu_daichi", "skirt34"), ("deck_oyabun_daichi", "andon_q34"),
        ("deck_oyabun_daichi,roofbox_ryu_daichi", "andon_q34")]},
    "renji": {"body": "alubox", "parts": [
        ("hub_deco_renji", "wheel_close"), ("grille_deco_renji", "front_close"), ("fb_deco_renji", "fb_ref"),
        ("rb_deco_renji", "rb_34"), ("visor_deco_renji", "visor_close"), ("skirt_deco_renji", "sk_ref"),
        ("stack_deco_renji", "stack34"), ("underglow_deco_renji", "skirt34"), ("deck_crown_renji", "andon_q34"),
        ("deck_crown_renji", "andon_front")]},
}
KIT_VIEWS = ["q34", "back34"]


def _name(parts):
    return parts.split(",")[-1] if "," not in parts else "roofbox_sobre_deque"


def jobs():
    out = []
    for boss, b in BOSS.items():
        for parts, view in b["parts"]:
            for night in (False, True):
                out.append({"name": f"{boss}_{_name(parts)}_{view}_{'noite' if night else 'dia'}", "body": b["body"], "cab": "chata",
                            "parts": parts, "view": view, "night": night, "extra": ""})
        kit = ",".join(sorted({p for ps, _ in b["parts"] for p in ps.split(",")}))
        for view in KIT_VIEWS:
            for night in (False, True):
                out.append({"name": f"{boss}_kit_{view}_{'noite' if night else 'dia'}", "body": b["body"], "cab": "chata",
                            "parts": kit, "view": view, "night": night, "extra": ""})
        anim = "roofbox_ryu_daichi" if boss == "daichi" else "deck_crown_renji"
        parts = "deck_oyabun_daichi,roofbox_ryu_daichi" if boss == "daichi" else anim
        for k in range(4):
            out.append({"name": f"{boss}_anim_{k}", "body": b["body"], "cab": "chata", "parts": parts, "view": "andon_q34",
                        "night": True, "extra": " --wait=26"})
    return out


def write_batch(js, path):
    with open(path, "w", encoding="utf-8") as f:
        for j in js:
            outp = os.path.join(RAW, j["name"] + ".png").replace("\\", "/")
            f.write("--body=%s --cab=%s --parts=%s --view=%s --label=%s%s%s --out=%s\n" % (
                j["body"], j["cab"], j["parts"], j["view"], j["name"], " --night" if j["night"] else "", j["extra"], outp))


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
    for boss, b in BOSS.items():
        files = [f"{boss}_{_name(p)}_{v}_{t}" for p, v in b["parts"] for t in ("dia", "noite")]
        sheet(f"t399_{boss}_pecas.png", files, 4)
        sheet(f"t399_{'dragao' if boss == 'daichi' else 'coroa'}_animacao.png", [f"{boss}_anim_{k}" for k in range(4)], 4)
    sheet("t399_renji_x_daichi.png", [f"{boss}_kit_{v}_{t}" for boss in ("renji", "daichi") for v in KIT_VIEWS
                                       for t in ("dia", "noite")], 4)


main()
