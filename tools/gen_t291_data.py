"""T-291: neon de chão ENTRE AS RODAS (4 modelos aprovados pelo Marco na folha da T-288; ACRESCENTAM, a underglow_neon_dx
continua como está). Grava os PartDef (.tres), os nomes em pt-BR e as entradas do catalog.json. A forma é feita no jogo
pela medida de cada caminhão (game/scripts/truck/underglow_fit.gd); o .glb é só a amostra de materiais dos para-lamas.
Uso (raiz do projeto): python -I tools/gen_t291_data.py
Preços, pesos e Fama = PROPOSTA (faixa da underglow_neon_dx: 24.000 ¥, 18 kg; REFERENCIA_PECAS §18), para o Marco aprovar.
Triângulos/comprimento: pior caso medido no jogo (godot --headless --path game -s res://tools_dev/probe_underglow_t291.gd).
Determinístico e idempotente.
"""
import json
import os

PARTS = "game/data/parts"
I18N = "game/data/i18n/pt-BR.json"
CATALOG = "game/assets/vehicles/dekotora/catalog.json"
MATS_GLB = "res://assets/vehicles/dekotora/accessories/fender_t272/fender_mats.glb"
AFTER = "underglow_neon_dx"                       # as entradas novas ficam logo depois da peça de hoje
LICENSE = "original (feito pelo jogo; desenho nosso, proposta T-288 aprovada pelo Marco, T-291)"
CAPS = "proposta T-288 (docs/capturas_t288/folha_neon_modelos.png), aprovada pelo Marco"
# pior caso dos 2 lados num caminhão jogável (probe_underglow_t291.gd: "UG_T291 PIOR")
TRIS = {"underglow_tube": 420, "underglow_dash": 784, "underglow_twin": 700, "underglow_led": 338}
# maior extensão de um lado (do 1º ao último trecho, longo + cabine curta: 10,73 m) + a mancha de luz nas pontas
MAX_LEN = 10.73
# id, nome, modelo (UnderglowFit.KINDS), cor de fábrica (DecoColorDef), materiais, peso, durab., destaque, preço, fama, raridade
NEW = [
    ("underglow_tube", "Neon de chão contínuo", "tube", "cromo_ciano", ["deco_body", "deco_neon"], 16, 25, 18, 22000, 20, "incomum"),
    ("underglow_dash", "Neon de chão tracejado", "dash", "preto_rosa", ["deco_body", "deco_neon"], 14, 25, 16, 20000, 20, "incomum"),
    ("underglow_twin", "Neon de chão de 2 linhas", "twin", "preto_verde", ["deco_body", "deco_neon"], 20, 25, 22, 26000, 20, "incomum"),
    ("underglow_led", "Trilho de LED cromado", "led", "dourado_ambar", ["chrome", "deco_led"], 24, 35, 22, 28000, 20, "incomum"),
]

TRES = """[gd_resource type="Resource" script_class="PartDef" format=3]

[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]

[resource]
script = ExtResource("1_pd")
id = &"{id}"
display_key = "part.{id}"
slot = &"underglow"
zones = PackedStringArray("left", "right")
weight_kg = {w:.1f}
durability = {d:.1f}
fame = {fame}
price = {price}
fame_required = {req}
accessory_id = "{id}"
rarity = &"{rar}"
fame_min = {req}
"""


def entry(pid, name, kind, color, mats):
    return {
        "id": pid, "name": name, "category": "sides", "model": MATS_GLB,
        "mount_point": "SOCKET_side_skirts_r", "mount_point_left": "SOCKET_side_skirts_l", "mirror_for_left": True,
        "socket": "side_skirts_r", "socket_left": "side_skirts_l", "fit": "underglow", "underglow": {"kind": kind},
        "dimensions_m": {"x": 1.3, "y": 0.43, "z": round(MAX_LEN + 0.5, 2)}, "triangles": TRIS[pid],
        "compatibility": ["todos (entre as rodas, pela medida de cada caminhão: side_skirts_r/l; UnderglowFit)"],
        "materials_used": sorted(mats + ["glow_floor_ug"]), "materials_available": {}, "customizable": None,
        "preview": "", "license": LICENSE, "fit_warnings": [], "tier": "oficina", "style": "deco", "default_color": color,
        "has_sign": False, "sign_cell": -1, "captures": CAPS, "pods": 0, "stack": None, "broken_tilt": [0.0, 0.0],
        "fade_end": 120.0,
    }


def main():
    for pid, name, kind, color, mats, w, d, fame, price, req, rar in NEW:
        with open(os.path.join(PARTS, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(TRES.format(id=pid, w=w, d=d, fame=fame, price=price, req=req, rar=rar))
    # nomes: logo depois de part.underglow_neon_dx
    lines = open(I18N, encoding="utf-8").read().split("\n")
    for pid, name, *_ in reversed(NEW):
        key = "part." + pid
        lines = [ln for ln in lines if not ln.strip().startswith('"%s"' % key)]
        idx = next(i for i, ln in enumerate(lines) if ln.strip().startswith('"part.%s"' % AFTER))
        lines.insert(idx + 1, ' %s: %s,' % (json.dumps(key), json.dumps(name, ensure_ascii=False)))
    txt = "\n".join(lines)
    json.loads(txt)                                     # (continua JSON válido)
    open(I18N, "w", encoding="utf-8", newline="\n").write(txt)
    # catálogo: tira as antigas destas ids e põe as novas depois da underglow_neon_dx
    raw = open(CATALOG, encoding="utf-8").read()
    cat = json.loads(raw)
    acc = [e for e in cat["accessories"] if e["id"] not in {n[0] for n in NEW}]
    at = next(i for i, e in enumerate(acc) if e["id"] == AFTER) + 1
    acc[at:at] = [entry(pid, name, kind, color, mats) for pid, name, kind, color, mats, *_ in NEW]
    cat["accessories"] = acc
    out = json.dumps(cat, indent=2, ensure_ascii=False)
    if not raw.endswith("\n"):
        out = out.rstrip("\n")
    open(CATALOG, "w", encoding="utf-8", newline="\n").write(out)
    print("OK gen_t291_data:", len(NEW), "peças; tris", TRIS, "maior lado %.2f m" % MAX_LEN)


main()
