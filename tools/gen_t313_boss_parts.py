#!/usr/bin/env python
"""T-313: peças EXCLUSIVAS do chefe 1 (Daigo Tanaka) (prêmio da Campanha): mural "Dragão de Naniwa" e a traseira dele.
Grava os .tres (PartDef com reward_of = "boss_kanto_02": não se compra; vem na 1ª vitória contra ele) e as entradas do
catálogo (assets/vehicles/dekotora/catalog.json, fit "paint", mesmo formato da T-232).
Arte: blender/scripts/build_t313_boss_paint.py. Números (destaque, valor) = PROPOSTA (docs/BALANCEAMENTO.md, T-313).

Uso (raiz do projeto, Python do sistema):  python -I tools/gen_t313_boss_parts.py   (idempotente)
"""
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game")
RES = "res://assets/vehicles/dekotora/paint_t313"
LICENSE = "original (arte nossa feita por código, T-313; letreiro na fonte Yuji Syuku, OFL)"
# id, slot, zonas, destaque, valor (¥; só para revenda/repintura: não está na loja), nome, socket
PARTS = [
    ("mural_ryu_naniwa", "mural", ["left", "right"], 52, 90000, "Mural: Dragão de Naniwa (exclusivo)"),
    ("rearpaint_ryu_naniwa", "rear_paint", ["rear"], 30, 45000, "Traseira: Dragão de Naniwa (exclusiva)"),
]


def tres(pid, slot, zones, fame, price):
    z = ", ".join('"%s"' % x for x in zones)
    return f'''[gd_resource type="Resource" script_class="PartDef" format=3]

[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]

[resource]
script = ExtResource("1_pd")
id = &"{pid}"
display_key = "part.{pid}"
slot = &"{slot}"
zones = PackedStringArray({z})
fame = {fame}
price = {price}
accessory_id = "{pid}"
rarity = &"lendaria"
fame_min = 60
reward_of = "boss_kanto_02"
'''


def entry(pid, slot, name):
    mural = slot == "mural"
    if mural:
        paint = {s: [{"tex": f"{RES}/mural/{pid}_{s.lower()}.png", "emit": f"{RES}/mural/{pid}_{s.lower()}_emit.png",
                      "aspect": 4.0, "px": [1536, 384]}] for s in ("R", "L")}
    else:
        paint = {"R": [{"tex": f"{RES}/rear/{pid}.png", "emit": f"{RES}/rear/{pid}_emit.png", "aspect": 1.25, "px": [640, 512]}]}
    e = {"id": pid, "name": name, "category": "paint", "model": "",
         "mount_point": "SOCKET_mural_r" if mural else "SOCKET_rear_paint",
         "mount_point_left": "SOCKET_mural_l" if mural else None, "mirror_for_left": mural, "dimensions_m": None,
         "triangles": 4 if mural else 2,
         "compatibility": ["só baú fechado (retângulo medido por caminhão: truck/sockets/*.json, rect)"],
         "materials_used": ["paint_art"], "materials_available": {}, "customizable": None, "license": LICENSE,
         "fit_warnings": [], "tier": "oficina", "socket": "mural_r" if mural else "rear_paint", "fit": "paint", "paint": paint}
    if mural:
        e["socket_left"] = "mural_l"
    return e


def main():
    for pid, slot, zones, fame, price, _name in PARTS:
        path = os.path.join(ROOT, "data", "parts", pid + ".tres")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(tres(pid, slot, zones, fame, price))
        print("T313_PART", pid)
    cpath = os.path.join(ROOT, "assets", "vehicles", "dekotora", "catalog.json")
    with open(cpath, encoding="utf-8") as f:
        cat = json.load(f)
    ids = {p[0] for p in PARTS}
    cat["accessories"] = [a for a in cat["accessories"] if a.get("id") not in ids]
    for pid, slot, _z, _f, _p, name in PARTS:
        cat["accessories"].append(entry(pid, slot, name))
    with open(cpath, "w", encoding="utf-8", newline="\n") as f:
        json.dump(cat, f, ensure_ascii=False, indent=2)          # mesmo formato do gen_t232_data.py
    print("T313_CATALOG", len(cat["accessories"]))


if __name__ == "__main__":
    main()
