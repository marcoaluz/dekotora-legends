"""T-416: dados das peças novas da Meshy (aprovadas pelo Marco).

  - 2 exclusivas do Daichi Shirogane (`boss_oyabun`), fora da loja como as da T-399 (flag do editor de rivais
    `boss_parts_t399`), lendárias, sem preço, com `alt_of` = a peça da T-399 do mesmo encaixe (as duas ficam; o editor
    não avisa "duas exclusivas no mesmo encaixe" para esse par);
  - 3 peças de INTERIOR da LOJA (InteriorParts, sistema da T-391): banco de veludo, lustre de borlas, câmbio de dragão.
    Preço/Destaque/raridade = PROPOSTA na faixa das peças de interior da loja (cortina 9.000, lustre 18.000,
    capitonê 24.000; Destaque 8 a 16). Peso 0 (como todas as peças de interior).
Gera game/data/parts/<id>.tres e põe os textos (nome + descrição, pt-BR e en) logo depois de âncoras fixas do i18n
(troca as linhas se já existirem; não mexe em mais nada do arquivo). Modelos: blender/scripts/build_t416_daichi.py e
build_t416_interior.py.

Uso (raiz do projeto):  python -I tools/gen_t416_data.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
FLAG = "boss_parts_t399"

BOSS = [
    # id, slot, zonas, peso, durab., destaque (PROPOSTA), alt_of, nome pt, desc pt, nome en, desc en
    ("grille_ryujin_daichi", "grille", ["front"], 70, 55, 22, "grille_ryu_daichi", "Grade da cabeça do dragão de ouro",
     "A cabeça de dragão dourada esculpida no meio da grade de laca, olhos e brasas acesos e contorno de neon. Alternativa à Grade da cara de dragão.",
     "Golden dragon head grille",
     "The carved golden dragon head in the middle of the lacquer grille, glowing eyes and embers and a neon outline. Alternative to the Dragon face grille."),
    ("roofbox_shrine_daichi", "roof_box", ["roof"], 110, 40, 30, "roofbox_ryu_daichi", "Baú do santuário do dragão",
     "Santuário-pagode com o dragão enrolado sobre um baú de laca, lanternas de pedra e neon de contorno: as luzes acendem em onda. Alternativa ao Baú de teto do dragão.",
     "Dragon shrine roof box",
     "A pagoda shrine with the coiled dragon on a lacquer box, stone lanterns and a neon outline: the lights come on in a wave. Alternative to the Dragon roof box."),
]
INTERIOR = [
    # id, slot, preço (PROPOSTA), destaque, raridade, nome pt, desc pt, nome en, desc en
    ("int_seat_velvet_t416", "int_seat", 22000, 14, "incomum", "Banco capitonê de veludo roxo",
     "Banco de veludo roxo profundo, capitonê, com frisos dourados e uma fita de LED rosa que acende à noite.",
     "Purple velvet tufted seat",
     "Deep purple velvet tufted seat with gold piping and a pink LED strip that lights up at night."),
    ("int_chandelier_t416", "int_hang", 20000, 14, "incomum", "Lustre de borlas aceso",
     "Lanterna de ouro com cristais e borla dourada pendurada no teto. Acesa, ilumina a cabine de âmbar à noite.",
     "Lit tasselled chandelier",
     "A gold lantern with crystals and a golden tassel hanging from the roof. Lit, it fills the cab with amber light at night."),
    ("int_shift_dragon_t416", "int_shift", 14000, 10, "incomum", "Câmbio de dragão de ouro",
     "Manopla de câmbio com um dragão de ouro sobre a rocha de laca e os olhos vermelhos acesos.",
     "Golden dragon gear knob",
     "Gear knob with a golden dragon on a lacquer rock and glowing red eyes."),
]
SLOT_TEXT = {"pt-BR": ("slot.int_shift", "Câmbio"), "en": ("slot.int_shift", "Gear knob")}
ANCHOR_BOSS = '"part.deck_crown_renji.desc"'
ANCHOR_INT = '"part.int_cb_radio_t390.desc"'
ANCHOR_SLOT = '"slot.int_hang"'


def _head(pid):
    return ['[gd_resource type="Resource" script_class="PartDef" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "", "[resource]",
            'script = ExtResource("1_pd")', f'id = &"{pid}"', f'display_key = "part.{pid}"']


def boss_tres(pid, slot, zones, w, dur, fame, alt):
    z = ", ".join('"%s"' % x for x in zones)
    lines = _head(pid) + [f'slot = &"{slot}"', f"zones = PackedStringArray({z})", f"weight_kg = {float(w)}",
                          f"durability = {float(dur)}", f"fame = {fame}", f'accessory_id = "{pid}"', 'rarity = &"lendaria"']
    if slot == "grille":
        lines.append('fit_cabs = PackedStringArray("chata", "jac", "curta", "canter")')
    lines += ["shop_hidden = true", f'unlock_flag = &"{FLAG}"', 'rival_exclusive = "boss_oyabun"', f'alt_of = "{alt}"', ""]
    return "\n".join(lines)


def interior_tres(pid, slot, price, fame, rarity):
    lines = _head(pid) + [f'slot = &"{slot}"', "weight_kg = 0.0", "durability = 0.0", f"fame = {fame}", f"price = {price}",
                          f'rarity = &"{rarity}"', "fame_min = 20", ""]
    return "\n".join(lines)


def _lines(rows, lang, k_name, k_desc_offset):
    out = []
    for r in rows:
        pid = r[0]
        n, d = (r[k_name], r[k_name + 1]) if lang == "pt-BR" else (r[k_name + 2], r[k_name + 3])
        out.append(' "part.%s": %s,' % (pid, json.dumps(n, ensure_ascii=False)))
        out.append(' "part.%s.desc": %s,' % (pid, json.dumps(d, ensure_ascii=False)))
    return out


def insert_i18n(path, lang):
    with open(path, encoding="utf-8", newline="") as f:
        raw = f.read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    ids = [r[0] for r in BOSS + INTERIOR]
    keys = {f'"part.{i}"' for i in ids} | {f'"part.{i}.desc"' for i in ids} | {'"slot.int_shift"'}
    lines = [ln for ln in raw.split(nl) if not any(ln.strip().startswith(k + ":") for k in keys)]
    for anchor, new in ((ANCHOR_BOSS, _lines(BOSS, lang, 7, 0)), (ANCHOR_INT, _lines(INTERIOR, lang, 5, 0)),
                        (ANCHOR_SLOT, [' "%s": %s,' % (SLOT_TEXT[lang][0], json.dumps(SLOT_TEXT[lang][1], ensure_ascii=False))])):
        at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(anchor + ":"))
        if not lines[at].rstrip().endswith(","):
            raise SystemExit("âncora sem vírgula: " + anchor)
        lines[at + 1:at + 1] = new
    out = nl.join(lines)
    json.loads(out)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(out)


def main():
    for pid, slot, zones, w, dur, fame, alt, *_ in BOSS:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(boss_tres(pid, slot, zones, w, dur, fame, alt))
    for pid, slot, price, fame, rarity, *_ in INTERIOR:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(interior_tres(pid, slot, price, fame, rarity))
    for lang in ("pt-BR", "en"):
        insert_i18n(os.path.join(I18N, lang + ".json"), lang)
    print("OK gen_t416_data:", len(BOSS), "do Daichi +", len(INTERIOR), "de interior (.tres + textos pt-BR/en)")


if __name__ == "__main__":
    main()
