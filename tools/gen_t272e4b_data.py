"""T-272 etapa 4b: PartDef (.tres) e nomes em pt-BR das peças novas/refeitas do teto e das laterais.
Uso (raiz do projeto): python -I tools/gen_t272e4b_data.py
Preços, pesos e Fama = PROPOSTA (faixas da docs/REFERENCIA_PECAS.md §18); os ids refeitos mantêm os números.
"""
import json
import os

PARTS = "game/data/parts"
I18N = "game/data/i18n/pt-BR.json"
# id, nome, slot, zonas, peso, durab., destaque, preço, fama_req, raridade
NEW = [
    ("boxlight_bulb_r", "Contorno de lâmpadas grandes – direita", "box_light_r", ["right"], 14, 15, 7, 9000, 0, "comum"),
    ("boxlight_bulb_l", "Contorno de lâmpadas grandes – esquerda", "box_light_l", ["left"], 14, 15, 7, 9000, 0, "comum"),
    ("boxlight_bulb_top", "Contorno de lâmpadas grandes – teto", "box_light_top", ["roof"], 14, 15, 7, 9000, 0, "comum"),
    ("boxlight_block_r", "Contorno de blocos de LED – direita", "box_light_r", ["right"], 15, 15, 8, 10000, 0, "comum"),
    ("boxlight_block_l", "Contorno de blocos de LED – esquerda", "box_light_l", ["left"], 15, 15, 8, 10000, 0, "comum"),
    ("boxlight_block_top", "Contorno de blocos de LED – teto", "box_light_top", ["roof"], 15, 15, 8, 10000, 0, "comum"),
    ("boxlight_neon_r", "Contorno de neon contínuo – direita", "box_light_r", ["right"], 13, 15, 8, 11000, 20, "incomum"),
    ("boxlight_neon_l", "Contorno de neon contínuo – esquerda", "box_light_l", ["left"], 13, 15, 8, 11000, 20, "incomum"),
    ("boxlight_neon_top", "Contorno de neon contínuo – teto", "box_light_top", ["roof"], 13, 15, 8, 11000, 20, "incomum"),
    ("fender_chrome_ribs", "Para-lama cromado com nervuras", "fenders", ["left", "right"], 100, 90, 12, 18000, 20, "incomum"),
    ("fender_led_dots", "Para-lama com pontos de LED", "fenders", ["left", "right"], 105, 90, 14, 22000, 20, "incomum"),
    ("fender_neon_line", "Para-lama com linha de neon", "fenders", ["left", "right"], 100, 90, 14, 21000, 20, "incomum"),
    ("fender_checker_led", "Para-lama xadrez com LED", "fenders", ["left", "right"], 120, 95, 16, 26000, 20, "raro"),
    ("step_metal_led", "Degrau metálico com LED", "steps", ["left", "right"], 38, 40, 6, 7000, 0, "comum"),
    ("kw_steps_led", "Degraus cromados com LED", "steps", ["left", "right"], 63, 80, 12, 18000, 20, "incomum"),
]
RENAME = {"part.fender_extension": "Para-lama em arco com friso"}
# T-429: os degraus com LED usam o modelo da oficina (encaixe `steps` medido); id, preço e peso continuam
ACC = {"step_metal_led": "step_t429_metal_led", "kw_steps_led": "step_t429_chrome_led"}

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
accessory_id = "{acc}"
rarity = &"{rar}"
fame_min = {req}
"""


def main():
    for pid, name, slot, zones, w, d, fame, price, req, rar in NEW:
        with open(os.path.join(PARTS, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(TRES.format(id=pid, acc=ACC.get(pid, pid), slot=slot, zones=", ".join('"%s"' % z for z in zones), w=w, d=d, fame=fame,
                                price=price, req=req, rar=rar))
    lines = open(I18N, encoding="utf-8").read().split("\n")
    have = {ln.split('"')[1] for ln in lines if ln.strip().startswith('"')}
    # insere cada nome novo logo depois da última chave da mesma família (ou do contorno de luz)
    for pid, name, *_ in NEW:
        key = "part." + pid
        if key in have:
            continue
        fam = "part." + ("boxlight_dash_top" if pid.startswith("boxlight") else ("fender_extension" if pid.startswith("fender")
                                                                                 else pid.replace("_led", "")))
        idx = max(i for i, ln in enumerate(lines) if ln.strip().startswith('"' + fam + '"') or
                  (ln.strip().startswith('"part.') and ln.split('"')[1] in [("part." + p[0]) for p in NEW] and ln.split('"')[1].startswith(fam[:14])))
        lines.insert(idx + 1, ' %s: %s,' % (json.dumps(key), json.dumps(name, ensure_ascii=False)))
        have.add(key)
    for key, name in RENAME.items():
        for i, ln in enumerate(lines):
            if ln.strip().startswith('"%s"' % key):
                end = "," if ln.rstrip().endswith(",") else ""
                lines[i] = ' %s: %s%s' % (json.dumps(key), json.dumps(name, ensure_ascii=False), end)
    txt = "\n".join(lines)
    json.loads(txt)                                     # (confere que continua JSON válido)
    open(I18N, "w", encoding="utf-8", newline="\n").write(txt)
    print("OK gen_t272e4b_data:", len(NEW), "peças")


main()
