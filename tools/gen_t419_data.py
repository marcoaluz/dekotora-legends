"""T-419: dados das 4 peças da Meshy do lote 2 (T-415).

  - 3 exclusivas de chefe, fora da loja como as da T-399/T-416 (flag do editor de rivais `boss_parts_t399`), lendárias,
    sem preço, com `alt_of` = a peça da T-399 do mesmo encaixe (as duas ficam; o editor não avisa "duas exclusivas no
    mesmo encaixe" para esse par): para-choque samurai e traseiro das escamas do Daichi (`boss_oyabun`), grade de neon
    azul do Renji (`boss_suit`);
  - 1 peça da LOJA: para-choque bull-bar de LED. Preço/Destaque/raridade = PROPOSTA na faixa dos para-choques
    "incomum" da loja (26.000 a 29.000, Destaque 16 a 18, fama mínima 20); um pouco acima por ser cromado com LED.
Gera game/data/parts/<id>.tres e põe os textos (nome + descrição, pt-BR e en) logo depois de âncoras fixas do i18n
(troca as linhas se já existirem; não mexe em mais nada do arquivo). Modelos: blender/scripts/build_t419_parts.py.

Uso (raiz do projeto):  python -I tools/gen_t419_data.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
FLAG = "boss_parts_t399"

BOSS = [
    # id, slot, zonas, peso, durab., destaque, dono, alt_of, nome pt, desc pt, nome en, desc en
    ("fb_samurai_daichi", "front_bumper", ["front"], 500, 300, 42, "boss_oyabun", "fb_ryu_daichi",
     "Para-choque do samurai de ouro",
     "Armadura de samurai em laca preta e ouro, com chifres dourados e asas laterais. Alternativa ao Para-choque das garras de dragão.",
     "Golden samurai bumper",
     "Black lacquer and gold samurai armour with golden horns and side wings. Alternative to the Dragon claw front bumper."),
    ("rb_uroko_daichi", "rear_bumper", ["rear"], 330, 200, 42, "boss_oyabun", "rb_ryu_daichi",
     "Para-choque traseiro das escamas de dragão",
     "Traseiro cromado gravado com escamas de dragão e fileiras de lanternas vermelhas que acendem à noite e no freio. Alternativa ao Para-choque do dragão de ouro.",
     "Dragon scale rear bumper",
     "Chrome rear bumper engraved with dragon scales and rows of red lamps that light up at night and when braking. Alternative to the Golden dragon rear bumper."),
    ("grille_neon_renji", "grille", ["front"], 65, 55, 18, "boss_suit", "grille_deco_renji",
     "Grade dourada de neon azul",
     "Moldura dourada entalhada, barras cromadas e um fundo de neon azul com o medalhão no meio. Alternativa à Grade do arranha-céu.",
     "Golden blue neon grille",
     "A carved golden frame, chrome bars and a blue neon backdrop with the medallion in the middle. Alternative to the Skyscraper grille."),
]
SHOP = [
    # id, slot, zonas, peso, durab., destaque, preço, raridade, fama mínima, nome pt, desc pt, nome en, desc en
    ("fb_bullbar_led", "front_bumper", ["front"], 360, 240, 20, 32000, "incomum", 20, "Para-choque bull-bar de LED",
     "Bull-bar de tubos cromados com fileiras de LED âmbar que acendem à noite e seguem o padrão das luzes.",
     "LED bull bar bumper",
     "A chrome tube bull bar with rows of amber LEDs that light up at night and follow the light pattern."),
]
ANCHOR_BOSS = '"part.roofbox_shrine_daichi.desc"'
ANCHOR_SHOP = '"part.fb_gold_wing"'


def _head(pid):
    return ['[gd_resource type="Resource" script_class="PartDef" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "", "[resource]",
            'script = ExtResource("1_pd")', f'id = &"{pid}"', f'display_key = "part.{pid}"']


def _common(pid, slot, zones, w, dur, fame):
    z = ", ".join('"%s"' % x for x in zones)
    return [f'slot = &"{slot}"', f"zones = PackedStringArray({z})", f"weight_kg = {float(w)}",
            f"durability = {float(dur)}", f"fame = {fame}"]


def boss_tres(pid, slot, zones, w, dur, fame, owner, alt):
    lines = _head(pid) + _common(pid, slot, zones, w, dur, fame) + [f'accessory_id = "{pid}"', 'rarity = &"lendaria"']
    if slot == "grille":
        lines.append('fit_cabs = PackedStringArray("chata", "jac", "curta", "canter")')
    lines += ["shop_hidden = true", f'unlock_flag = &"{FLAG}"', f'rival_exclusive = "{owner}"', f'alt_of = "{alt}"', ""]
    return "\n".join(lines)


def shop_tres(pid, slot, zones, w, dur, fame, price, rarity, fame_min):
    lines = _head(pid) + _common(pid, slot, zones, w, dur, fame) + [f"price = {price}", f'accessory_id = "{pid}"',
                                                                     f'rarity = &"{rarity}"', f"fame_min = {fame_min}", ""]
    return "\n".join(lines)


def _lines(rows, lang, k):
    out = []
    for r in rows:
        n, d = (r[k], r[k + 1]) if lang == "pt-BR" else (r[k + 2], r[k + 3])
        out.append(' "part.%s": %s,' % (r[0], json.dumps(n, ensure_ascii=False)))
        out.append(' "part.%s.desc": %s,' % (r[0], json.dumps(d, ensure_ascii=False)))
    return out


def insert_i18n(path, lang):
    with open(path, encoding="utf-8", newline="") as f:
        raw = f.read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    ids = [r[0] for r in BOSS + SHOP]
    keys = {f'"part.{i}"' for i in ids} | {f'"part.{i}.desc"' for i in ids}
    lines = [ln for ln in raw.split(nl) if not any(ln.strip().startswith(k + ":") for k in keys)]
    for anchor, new in ((ANCHOR_BOSS, _lines(BOSS, lang, 8)), (ANCHOR_SHOP, _lines(SHOP, lang, 9))):
        at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(anchor + ":"))
        if not lines[at].rstrip().endswith(","):
            raise SystemExit("âncora sem vírgula: " + anchor)
        lines[at + 1:at + 1] = new
    out = nl.join(lines)
    json.loads(out)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(out)


def main():
    for pid, slot, zones, w, dur, fame, owner, alt, *_ in BOSS:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(boss_tres(pid, slot, zones, w, dur, fame, owner, alt))
    for pid, slot, zones, w, dur, fame, price, rarity, fmin, *_ in SHOP:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(shop_tres(pid, slot, zones, w, dur, fame, price, rarity, fmin))
    for lang in ("pt-BR", "en"):
        insert_i18n(os.path.join(I18N, lang + ".json"), lang)
    print("OK gen_t419_data:", len(BOSS), "exclusivas +", len(SHOP), "da loja (.tres + textos pt-BR/en)")


if __name__ == "__main__":
    main()
