"""T-373 parte 1: imagens-contato das pecas por categoria (4 angulos, dia e noite) + folha dos problemas da auditoria.

Uso (raiz do projeto, Git Bash):
    PYTHONIOENCODING=utf-8 python -I tools/capture_t373.py [--cats=frente,teto,laterais,traseira,pinturas]
        [--problems] [--no-cats] [--sheets-only] [--rows=8]

- Cada categoria = varias montagens; a montagem i usa a peca i de cada encaixe da categoria (todas as pecas aparecem
  pelo menos uma vez) e a cabine CABS[i % 7] (carga base; Canter no Canter). `--rules` do shot_t231 tira o que a loja
  nao deixaria instalar.
- `--problems` le docs/capturas/pecas/medidas_t373.json (tools_dev/audit_parts_t373.gd) e fotografa os casos graves e
  soltos de perto (2 vistas, dia).
- Prints brutos em builds/capturas_t373_raw (fora do Git); folhas (4 colunas, `--rows` linhas por pagina) e a legenda
  em docs/capturas/pecas/. Um processo Godot por vez (janela: nao use --headless nos prints).
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
RAW = os.path.join(ROOT, "builds", "capturas_t373_raw")
OUT = os.path.join(ROOT, "docs", "capturas", "pecas")
CABS = [("base", "chata"), ("base", "jac"), ("base", "curta"), ("base", "americana"), ("base", "flat_wide"),
        ("base", "flat_quad"), ("canter", "canter")]
CATS = {
    # categoria: (encaixes, 4 vistas do shot_t231)
    "frente": (["front_bumper", "grille", "front_lip", "aux_lights", "plate_front", "mirror_stay"],
               ["front34", "front_low", "fb_side", "cab34"]),
    "teto": (["andon", "visor", "roof_box", "rocket", "box_light_top", "cargo_sign", "horn"],
             ["roof_front", "q34", "side", "roof_back"]),
    "laterais": (["side_skirts", "exhaust_stacks", "ladder", "underglow", "fenders", "steps", "hubcaps",
                  "box_light_r", "box_light_l"],
                 ["side", "skirt34", "sk_arch", "ladder34"]),
    "traseira": (["rear_bumper", "plate", "box_light_rear"], ["back34", "back", "rb_side", "rb_34"]),
    "pinturas": (["mural", "rear_paint", "roof_paint", "interior"], ["side", "side_l", "back", "roof"]),
}
FRONT_TRIM_EVERY = 3        # a cada 3 montagens da frente, frisos no lugar da grade (P9: excluem-se)
CLOSE = {                   # vistas de perto para os problemas, por encaixe
    "front_bumper": ["fb_ref", "fb_side"], "grille": ["front_close", "grille_side"], "front_lip": ["fb_ref", "fb_side"],
    "aux_lights": ["fb_ref", "fb_front"], "plate_front": ["plate_fclose", "fb_side"], "mirror_stay": ["mirror_close", "mirror_top"],
    "visor": ["visor_close", "roof_front"], "andon": ["roof_front", "deck_tail"], "roof_box": ["roof_front", "deck_tail"],
    "horn": ["horn34", "horn_back"], "exhaust_stacks": ["stack34", "front34"], "ladder": ["ladder_ref", "ladder_side"],
    "side_skirts": ["sk_arch", "sk_side"], "underglow": ["sk_low", "sk_arch"], "fenders": ["fender_close", "sk_arch"],
    "steps": ["front34", "wheel_close"], "hubcaps": ["wheel_close", "wheels_rear"], "rear_bumper": ["rb_34", "rb_side"],
    "plate": ["plate_close", "rb_back"], "interior": ["front_close", "visor_close"],
}


def parts_by_slot():
    """slot -> [ids] dos .tres (sem as pecas retiradas), em ordem alfabetica."""
    retired_src = open(os.path.join(ROOT, "game", "scripts", "data", "retired_parts.gd"), encoding="utf-8").read()
    ids_block = retired_src.split("const IDS")[1].split("]")[0]
    retired = set(re.findall(r'"([a-z0-9_]+)"', ids_block))
    out = {}
    pdir = os.path.join(ROOT, "game", "data", "parts")
    for f in sorted(os.listdir(pdir)):
        if not f.endswith(".tres"):
            continue
        t = open(os.path.join(pdir, f), encoding="utf-8").read()
        pid = re.search(r'id = &"([^"]+)"', t).group(1)
        slot = re.search(r'slot = &"([^"]+)"', t).group(1)
        fac = re.search(r'factory_of = "([^"]*)"', t)
        if pid in retired or (fac and fac.group(1)):
            continue
        out.setdefault(slot, []).append(pid)
    return out


def plan_category(cat, by_slot):
    slots, views = CATS[cat]
    n = max(len(by_slot.get(s, [])) for s in slots)
    if cat == "frente":
        n = max(n, len(by_slot.get("front_trim", [])) * FRONT_TRIM_EVERY)
    rows = []
    for i in range(n):
        body, cab = CABS[i % len(CABS)]
        parts = []
        for s in slots:
            lst = by_slot.get(s, [])
            if not lst:
                continue
            if cat == "frente" and s == "grille" and i % FRONT_TRIM_EVERY == FRONT_TRIM_EVERY - 1:
                trims = by_slot.get("front_trim", [])
                parts.append(trims[(i // FRONT_TRIM_EVERY) % len(trims)])
                continue
            parts.append(lst[i % len(lst)])
        rows.append({"cat": cat, "i": i, "body": body, "cab": cab, "parts": parts, "views": views})
    return rows


def plan_problems():
    path = os.path.join(OUT, "medidas_t373.json")
    data = json.load(open(path, encoding="utf-8"))
    rows = []
    seen = set()
    order = {"grave": 0, "solta": 1}
    probs = []
    for r in data.get("matrix", []):
        key = "grave" if r.get("severity") == "grave" else ("solta" if r.get("verdict") == "solta" else "")
        if key:
            probs.append((order[key], r["part"], r["cab"], r))
    def badness(r):
        g = r.get("gap", -1)
        return -(r.get("depth", 0) if r.get("verdict") == "enterrada" else (1.0 if g < 0 else g))
    probs.sort(key=lambda x: (x[0], x[1], badness(x[3])))
    for _, pid, cab, r in probs:
        if pid in seen:          # um print por peca (o PIOR caso dela entre as cabines)
            continue
        seen.add(pid)
        views = CLOSE.get(r.get("slot", ""), ["q34", "side"])
        rows.append({"cat": "problemas", "i": len(rows), "body": r["body"], "cab": cab, "parts": [pid],
                     "views": views, "note": ("entra %.3f m" % r.get("depth", 0)) if r.get("verdict") == "enterrada" else
                     ("folga %s m" % ("%.3f" % r["gap"] if r.get("gap", -1) >= 0 else "> 0,04"))})
    return rows


def shot_name(row, view, night):
    return "%s_%02d_%s_%s_%s.png" % (row["cat"], row["i"], row["cab"], "noite" if night else "dia", view)


def write_batch(rows, nights, path):
    with open(path, "w", encoding="utf-8") as f:
        for row in rows:
            for night in nights:
                for v in row["views"]:
                    label = "%s_#%02d_%s/%s_%s_%s" % (row["cat"], row["i"], row["cab"], row["body"], "noite" if night else "dia", v)
                    out = os.path.join(RAW, shot_name(row, v, night)).replace("\\", "/")
                    f.write("--body=%s --cab=%s --parts=%s --view=%s --rules --label=%s%s --out=%s\n" % (
                        row["body"], row["cab"], ",".join(row["parts"]), v, label, " --night" if night else "", out))


def run_shots(batch):
    cmd = [GODOT, "--path", "game", "--resolution", "960x600", "-s", "res://tools_dev/shot_t231.gd", "--",
           "--batch=" + batch.replace("\\", "/")]
    print(" ".join(cmd), flush=True)
    subprocess.run(cmd, cwd=ROOT, check=False)


def make_sheets(rows, nights, rows_per_page, legend):
    by_cat = {}
    for r in rows:
        by_cat.setdefault(r["cat"], []).append(r)
    for cat, lst in by_cat.items():
        for night in nights:
            tag = "noite" if night else "dia"
            for page in range(0, len(lst), rows_per_page):
                chunk = lst[page:page + rows_per_page]
                files = []
                for r in chunk:
                    for v in r["views"]:
                        p = os.path.join(RAW, shot_name(r, v, night))
                        if os.path.exists(p):
                            files.append(p.replace("\\", "/"))
                if not files:
                    continue
                sheet = os.path.join(OUT, "%s_%s_%d.png" % (cat, tag, page // rows_per_page + 1)).replace("\\", "/")
                cols = len(chunk[0]["views"])
                cmd = [GODOT, "--headless", "--path", "game", "-s", "res://tools_dev/make_compare_sheet.gd", "--",
                       "--out=" + sheet, "--cols=%d" % cols, "--w=320"] + files
                subprocess.run(cmd, cwd=ROOT, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                legend.append((os.path.basename(sheet), chunk))


def write_legend(legend):
    lines = ["# Legenda das folhas de peças (T-373, gerado por `tools/capture_t373.py`)", "",
             "Cada linha da folha = uma montagem; as 4 colunas são as vistas (ordem abaixo). O rótulo amarelo no canto",
             "de cada print repete categoria, número, cabine/carga, dia/noite e vista. `--rules`: o que a loja não deixa",
             "instalar naquela cabine fica de fora do print.", ""]
    for sheet, chunk in legend:
        lines.append("## %s" % sheet)
        lines.append("")
        lines.append("| # | Cabine / carga | Vistas | Peças | Nota |")
        lines.append("| --- | --- | --- | --- | --- |")
        for r in chunk:
            lines.append("| %02d | %s / %s | %s | %s | %s |" % (r["i"], r["cab"], r["body"], ", ".join(r["views"]),
                         ", ".join("`%s`" % p for p in r["parts"]), r.get("note", "")))
        lines.append("")
    open(os.path.join(OUT, "LEGENDA.md"), "w", encoding="utf-8").write("\n".join(lines))


def main():
    args = sys.argv[1:]
    cats = list(CATS.keys())
    rows_per_page = 8
    for a in args:
        if a.startswith("--cats="):
            cats = [c for c in a.split("=", 1)[1].split(",") if c]
        elif a.startswith("--rows="):
            rows_per_page = int(a.split("=", 1)[1])
    os.makedirs(RAW, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    by_slot = parts_by_slot()
    legend = []
    if "--no-cats" not in args:
        rows = []
        for c in cats:
            rows += plan_category(c, by_slot)
        if "--sheets-only" not in args:
            batch = os.path.join(RAW, "batch_cats.txt")
            write_batch(rows, [False, True], batch)
            run_shots(batch)
        make_sheets(rows, [False, True], rows_per_page, legend)
    if "--problems" in args:
        prows = plan_problems()
        if "--sheets-only" not in args:
            batch = os.path.join(RAW, "batch_problems.txt")
            write_batch(prows, [False], batch)
            run_shots(batch)
        make_sheets(prows, [False], 6, legend)
    write_legend(legend)
    print("folhas em", OUT)


if __name__ == "__main__":
    main()
