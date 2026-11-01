"""T-272 etapa 6 (traseira e placas): dados do catálogo, PartDef (.tres) e nomes em pt-BR.
Uso (raiz do projeto): python -I tools/gen_t272e6_data.py
(DEPOIS de `build_sockets.py` (contorno da porta de trás medido) e de `build_t272e6_parts.py` (molduras das placas).)
- 6-1: o para-choque traseiro clássico (`rb_decorative`, peças `rb_basic`/`rb_chrome`) monta no encaixe medido
  `rear_bumper` (topo encostado no fundo da carga, longarina até ele: RearFit), como os da oficina.
- 6-2: placas compráveis (P8 + docx): 4 molduras x frente/trás; a "Placa personalizada" (rear_plate_custom) é refeita
  como a moldura cromada de trás (mesmo id, preço e peso). Entradas do catálogo: build_t272e6_parts.py.
- 6-3: contorno de LED da PORTA DE TRÁS (P12 do Marco): os 4 modelos do contorno do baú (T-272 4b) no encaixe medido
  `box_light_rear` (só baú fechado).
Preços, pesos e Fama das peças novas = PROPOSTA (faixas da docs/REFERENCIA_PECAS.md §18). Reexecutável.
"""
import glob
import json
import os

CATALOG = "game/assets/vehicles/dekotora/catalog.json"
SOCKETS = "game/assets/vehicles/dekotora/truck/sockets"
PARTS = "game/data/parts"
I18N = "game/data/i18n/pt-BR.json"

# id, nome, slot, zonas, peso, durab., destaque, preço, fama_req, raridade
REAR_LED = [
    ("boxlight_dash_rear", "Contorno de luz – porta de trás", "dash", 6, 15, 5, 5000, 0, "comum"),
    ("boxlight_bulb_rear", "Contorno de lâmpadas grandes – porta de trás", "bulb", 7, 15, 6, 7000, 0, "comum"),
    ("boxlight_block_rear", "Contorno de blocos de LED – porta de trás", "block", 8, 15, 6, 8000, 0, "comum"),
    ("boxlight_neon_rear", "Contorno de neon contínuo – porta de trás", "neon", 7, 15, 7, 9000, 20, "incomum"),
]
PLATES = [
    ("plate_chrome_front", "Placa com moldura cromada – dianteira", "plate_front", ["front"], 10, 15, 5, 3000, 0, "comum"),
    ("plate_led_front", "Placa com moldura de LED – dianteira", "plate_front", ["front"], 6, 15, 8, 8000, 0, "comum"),
    ("plate_bulbs_front", "Placa com moldura de lâmpadas – dianteira", "plate_front", ["front"], 8, 15, 10, 12000, 20, "incomum"),
    ("plate_wing_front", "Placa com aba iluminada – dianteira", "plate_front", ["front"], 9, 15, 9, 10000, 20, "incomum"),
    ("plate_led_rear", "Placa com moldura de LED – traseira", "plate", ["rear"], 6, 15, 8, 8000, 0, "comum"),
    ("plate_bulbs_rear", "Placa com moldura de lâmpadas – traseira", "plate", ["rear"], 8, 15, 10, 12000, 20, "incomum"),
    ("plate_wing_rear", "Placa com aba iluminada – traseira", "plate", ["rear"], 9, 15, 9, 10000, 20, "incomum"),
]
RENAME = {"part.rear_plate_custom": "Placa com moldura cromada – traseira", "slot.plate": "Placa traseira"}
SLOT_NAMES = [("slot.plate_front", "Placa dianteira", "slot.aux_lights"),
              ("slot.box_light_rear", "Contorno da porta de trás", "slot.box_light_top")]

TRES = """[gd_resource type="Resource" script_class="PartDef" format=3]

[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]

[resource]
script = ExtResource("1_pd")
id = &"{id}"
display_key = "part.{id}"
slot = &"{slot}"
zones = PackedStringArray({zones})
weight_kg = {w:.1f}
durability = {d:.1f}
fame = {fame}
price = {price}
fame_required = {req}
accessory_id = "{id}"
rarity = &"{rar}"
fame_min = {req}
"""


def load_catalog() -> dict:
    return json.load(open(CATALOG, encoding="utf-8"))


def save_catalog(cat: dict) -> None:
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        json.dump(cat, f, ensure_ascii=False, indent=2)


def entry(cat: dict, aid: str) -> dict:
    for e in cat["accessories"]:
        if e["id"] == aid:
            return e
    raise KeyError(aid)


def rear_bumper_classic(cat: dict) -> None:
    e = entry(cat, "rb_decorative")
    e["mount_point"] = "SOCKET_rear_bumper"
    e["socket"] = "rear_bumper"
    e["fit"] = "uniform"
    e["nominal_w"] = 2.6                    # (a barra tem 2,8 m com as pontas: encolhe até a largura da carga)
    e["align"] = "top_front"                # RearFit: topo-frente-meio da peça no ponto do encaixe
    e["compatibility"] = ["todos (encaixe por caminhão: truck/sockets/*.json)"]
    e["fit_warnings"] = []


def worst_modules(sock: str, mid: float) -> int:
    """Pior caso de módulos num caminhão jogável (soma dos trechos medidos / módulo), lido dos encaixes."""
    best = 0
    for f in sorted(glob.glob(os.path.join(SOCKETS, "*.json"))):
        if f.endswith(".surf.json") or "carreta" in f:
            continue
        s = json.load(open(f, encoding="utf-8"))["sockets"].get(sock, {})
        n = 0
        for g in s.get("strips", []):
            ln = sum((g["b"][i] - g["a"][i]) ** 2 for i in range(3)) ** 0.5
            n += max(1, round(ln / mid))
        best = max(best, n)
    return best


def rear_contours(cat: dict) -> None:
    ids = [e["id"] for e in cat["accessories"]]
    for pid, name, style, *_ in REAR_LED:
        src = dict(entry(cat, f"boxlight_{style}_top"))
        mid = float(src["stretch"]["mid"])
        src.update({"id": pid, "name": name, "mount_point": "SOCKET_box_light_rear", "socket": "box_light_rear",
                    "triangles": int(src["module_tris"]["MID"]) * worst_modules("box_light_rear", mid),
                    "captures": "docx do Marco (T-272 etapa 6, P12)"})
        if pid in ids:
            cat["accessories"][ids.index(pid)] = src
        else:
            after = ids.index(f"boxlight_{style}_top")
            cat["accessories"].insert(after + 1, src)
            ids.insert(after + 1, pid)


def write_tres() -> None:
    rows = [(p, n, "box_light_rear", ["rear"], w, d, f, pr, rq, ra) for p, n, _s, w, d, f, pr, rq, ra in REAR_LED] + PLATES
    for pid, name, slot, zones, w, d, fame, price, req, rar in rows:
        with open(os.path.join(PARTS, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(TRES.format(id=pid, slot=slot, zones=", ".join('"%s"' % z for z in zones), w=w, d=d, fame=fame,
                                price=price, req=req, rar=rar))


def i18n() -> None:
    lines = open(I18N, encoding="utf-8").read().split("\n")
    have = {ln.split('"')[1] for ln in lines if ln.strip().startswith('"')}

    def insert_after(anchor: str, key: str, name: str) -> None:
        idx = max(i for i, ln in enumerate(lines) if ln.strip().startswith('"' + anchor + '"'))
        lines.insert(idx + 1, ' %s: %s,' % (json.dumps(key), json.dumps(name, ensure_ascii=False)))
        have.add(key)

    for key, name, anchor in SLOT_NAMES:
        if key not in have:
            insert_after(anchor, key, name)
    prev = "part.boxlight_neon_top"
    for pid, name, *_ in REAR_LED:
        if "part." + pid not in have:
            insert_after(prev, "part." + pid, name)
        prev = "part." + pid
    prev = "part.rear_plate_custom"
    for pid, name, *_ in PLATES:
        if "part." + pid not in have:
            insert_after(prev, "part." + pid, name)
        prev = "part." + pid
    for key, name in RENAME.items():
        for i, ln in enumerate(lines):
            if ln.strip().startswith('"%s"' % key):
                end = "," if ln.rstrip().endswith(",") else ""
                lines[i] = ' %s: %s%s' % (json.dumps(key), json.dumps(name, ensure_ascii=False), end)
    txt = "\n".join(lines)
    json.loads(txt)                                     # (confere que continua JSON válido)
    open(I18N, "w", encoding="utf-8", newline="\n").write(txt)


def main() -> None:
    cat = load_catalog()
    rear_bumper_classic(cat)
    rear_contours(cat)
    missing = [p[0] for p in PLATES if p[0] not in {e["id"] for e in cat["accessories"]}]
    if missing:
        raise SystemExit("rode antes blender/scripts/build_t272e6_parts.py (faltam no catálogo: %s)" % missing)
    save_catalog(cat)
    write_tres()
    i18n()
    print("OK gen_t272e6_data:", len(REAR_LED), "contornos da porta,", len(PLATES), "placas novas")


main()
