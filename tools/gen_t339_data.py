"""T-339: placas do teto da carga (lugar `cargo_sign`). Grava os PartDef (.tres) e os textos em pt-BR e inglês (nomes das
peças, do lugar e da escolha FRENTE/TRÁS/AS DUAS). Os modelos e as entradas do catálogo vêm do Blender
(blender/scripts/build_t339_parts.py); o encaixe por caminhão, de tools/gen_t339_sockets.py.
Uso (raiz do projeto): python -I tools/gen_t339_data.py
Preço, peso, durabilidade, Destaque e Fama sugerida = PROPOSTA na faixa dos deques (docs/BALANCEAMENTO.md, T-339).
Determinístico e idempotente (usa tools/i18n_add.py, que não reformata o arquivo).
"""
import json
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS = os.path.join(ROOT, "game", "data", "parts")
I18N_ADD = os.path.join(ROOT, "tools", "i18n_add.py")
# id, nome pt, nome en, peso kg, durabilidade, destaque, preço, Fama sugerida, raridade
NEW = [
    ("csign_classic", "Andon clássico", "Classic andon", 60, 35, 14, 16000, 20, "incomum"),
    ("csign_neon", "Placa neon", "Neon sign", 55, 35, 18, 22000, 20, "incomum"),
    ("csign_marquee", "Letreiro de lâmpadas", "Bulb marquee sign", 70, 40, 24, 28000, 60, "rara"),
    ("csign_triple", "Placa tripla com artes", "Triple sign with art", 80, 40, 28, 34000, 60, "rara"),
    ("csign_arch", "Andon em arco", "Arched andon", 75, 40, 30, 38000, 60, "rara"),
]
TEXTS = {
    "pt-BR": {
        "slot.cargo_sign": "Placas do teto da carga",
        "garage.sign_pos": "Onde fica no teto da carga:",
        "garage.sign_pos.front": "FRENTE",
        "garage.sign_pos.rear": "TRÁS",
        "garage.sign_pos.both": "AS DUAS",
        "garage.sign_pos.note": "Grátis para trocar. AS DUAS põe uma placa no início e outra no fim do baú.",
    },
    "en": {
        "slot.cargo_sign": "Cargo roof signs",
        "garage.sign_pos": "Where it sits on the cargo roof:",
        "garage.sign_pos.front": "FRONT",
        "garage.sign_pos.rear": "REAR",
        "garage.sign_pos.both": "BOTH",
        "garage.sign_pos.note": "Free to change. BOTH puts one sign at the start and one at the end of the box.",
    },
}
AFTER = "garage.roof_pos.top_off"

TRES = """[gd_resource type="Resource" script_class="PartDef" format=3]

[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]

[resource]
script = ExtResource("1_pd")
id = &"{id}"
display_key = "part.{id}"
slot = &"cargo_sign"
zones = PackedStringArray("roof")
weight_kg = {w:.1f}
durability = {d:.1f}
fame = {fame}
price = {price}
fame_required = 0
accessory_id = "{id}"
rarity = &"{rar}"
fame_min = {fmin}
"""


def main():
    for pid, _pt, _en, w, d, fame, price, fmin, rar in NEW:
        with open(os.path.join(PARTS, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(TRES.format(id=pid, w=w, d=d, fame=fame, price=price, fmin=fmin, rar=rar))
    for lang, idx in (("pt-BR", 1), ("en", 2)):
        keys = dict(TEXTS[lang])
        for p in NEW:
            keys["part." + p[0]] = p[idx]
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as tf:
            json.dump(keys, tf, ensure_ascii=False)
            tmp = tf.name
        try:
            subprocess.run([sys.executable, "-I", I18N_ADD, AFTER, tmp, "--lang", lang], check=True)
        finally:
            os.remove(tmp)
    print("OK gen_t339_data:", len(NEW), "pecas")


if __name__ == "__main__":
    main()
