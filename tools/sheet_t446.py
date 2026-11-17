"""T-446: folhas ANTES x DEPOIS do portico de chegada (JPEG pequeno, entra no Git).
Uso (raiz do projeto): python tools/sheet_t446.py [PASTA=docs/capturas/novos/chegada_t446]
Le PASTA/brutas/{antes,depois}/<pc|cel>_<day|night>/<rota>_<pose>.png (tools/capture_t446.sh) e grava:
- PASTA/folha_t446_principal.jpg  (6 vistas escolhidas, antes | depois)
- PASTA/folha_t446_<pc|cel>_<day|night>.jpg  (3 rotas x 4 poses, antes | depois)
- PASTA/folha_t446_depois_extra.jpg  (vista de tras, como a camera do resultado, so depois)"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

BASE = sys.argv[1] if len(sys.argv) > 1 else "docs/capturas/novos/chegada_t446"
RAW = os.path.join(BASE, "brutas")
ROUTES = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
NAMES = {"kanto_1_coast": "Litoral", "kanto_2_viaduct": "Viaduto", "kanto_3_mountain": "Montanha"}
POSES = ["aprox", "perto", "lado", "alto"]
TOD = {"day": "dia", "night": "noite"}
CELL_W = 640


def font(size):
    for f in ("C:/Windows/Fonts/arialbd.ttf", "C:/Windows/Fonts/arial.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


def cell(path, label):
    if not os.path.exists(path):
        im = Image.new("RGB", (CELL_W, 296), (20, 20, 24))
    else:
        im = Image.open(path).convert("RGB")
        im = im.resize((CELL_W, round(im.height * CELL_W / im.width)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, CELL_W, 24], fill=(0, 0, 0))
    d.text((6, 3), label, fill=(255, 240, 168), font=font(16))
    return im


def sheet(rows, out, title):
    """rows = [[(path, label), ...], ...] (each row same number of cells)."""
    cells = [[cell(p, l) for p, l in r] for r in rows]
    cols = max(len(r) for r in cells)
    hh = [max(c.height for c in r) for r in cells]
    gap, top = 6, 40
    w = cols * CELL_W + (cols + 1) * gap
    h = top + sum(hh) + (len(hh) + 1) * gap
    s = Image.new("RGB", (w, h), (12, 11, 20))
    d = ImageDraw.Draw(s)
    d.text((gap, 8), title, fill=(255, 46, 136), font=font(22))
    y = top + gap
    for r, rh in zip(cells, hh):
        x = gap
        for c in r:
            s.paste(c, (x, y))
            x += CELL_W + gap
        y += rh + gap
    s.save(out, quality=86, optimize=True)
    print("folha", out, s.size, os.path.getsize(out) // 1024, "KB")


def p(state, dev, tod, route, pose):
    return os.path.join(RAW, state, "%s_%s" % (dev, tod), "%s_%s.png" % (route, pose))


def pair(dev, tod, route, pose):
    tag = "%s %s %s %s" % (NAMES[route], pose, TOD[tod], "PC" if dev == "pc" else "celular")
    return [(p("antes", dev, tod, route, pose), "ANTES  " + tag), (p("depois", dev, tod, route, pose), "DEPOIS  " + tag)]


main = [pair("pc", "day", "kanto_3_mountain", "perto"), pair("pc", "night", "kanto_3_mountain", "perto"),
        pair("pc", "day", "kanto_2_viaduct", "aprox"), pair("pc", "night", "kanto_1_coast", "alto"),
        pair("pc", "night", "kanto_2_viaduct", "lado"), pair("cel", "night", "kanto_3_mountain", "alto")]
sheet(main, os.path.join(BASE, "folha_t446_principal.jpg"), "T-446 placa de chegada: ANTES | DEPOIS")
for dev in ("pc", "cel"):
    for tod in ("day", "night"):
        rows = [pair(dev, tod, r, po) for r in ROUTES for po in POSES]
        sheet(rows, os.path.join(BASE, "folha_t446_%s_%s.jpg" % (dev, tod)),
              "T-446 %s %s: ANTES | DEPOIS" % ("PC" if dev == "pc" else "celular", TOD[tod]))
extra = [[(p("depois", "pc", tod, r, "tras"), "DEPOIS %s tras %s (camera do resultado)" % (NAMES[r], TOD[tod]))
          for tod in ("day", "night")] for r in ROUTES]
sheet(extra, os.path.join(BASE, "folha_t446_depois_extra.jpg"), "T-446 o verso da placa (visto depois da chegada)")
