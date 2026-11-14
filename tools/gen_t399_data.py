"""T-399 (lote 1): dados das pecas exclusivas dos chefes Daichi Shirogane (`boss_oyabun`) e Renji Kuroda (`boss_suit`).

Gera game/data/parts/<id>.tres (PartDef: fora da loja, flag do editor de rivais, exclusiva do rival, raridade lendaria)
e poe os textos (nome + descricao, pt-BR e en) em game/data/i18n/*.json logo depois de "part.deck_pagoda.desc" (troca
as linhas se ja existirem; nao mexe em mais nada do arquivo). Modelos e catalogo: blender/scripts/build_t399_parts.py.

Economia (T-399, como a T-382): PRECO 0 (nao se compra nem se ganha; os premios dos chefes foram adiados pelo Marco).
DESTAQUE (fame) = a PROPOSTA abaixo (conta no destaque do caminhao do chefe no editor de rivais). O preco proposto fica
so em docs/CONFERENCIA_MARCO.md (secao T-399) para quando o Marco decidir os premios.

Uso (raiz do projeto):  python -I tools/gen_t399_data.py [--i18n-only ARQ_ENTRADA ARQ_SAIDA LINGUA]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
FLAG = "boss_parts_t399"
ANCHOR = '"part.deck_pagoda.desc"'
JAPANESE_CABS = ["chata", "jac", "curta", "canter"]

# slot, zonas, peso (kg), durabilidade, destaque (fame, PROPOSTA), preco PROPOSTO (so nos docs)
SLOT = {
    "hub": ("hubcaps", ["wheels"], 50, 70, 24, 36000),
    "grille": ("grille", ["front"], 65, 55, 18, 26000),
    "fb": ("front_bumper", ["front"], 500, 300, 42, 76000),
    "rb": ("rear_bumper", ["rear"], 330, 200, 42, 76000),
    "visor": ("visor", ["front"], 62, 50, 24, 32000),
    "skirt": ("side_skirts", ["left", "right"], 160, 90, 26, 38000),
    "stack": ("exhaust_stacks", ["left", "right"], 95, 60, 22, 34000),
    "underglow": ("underglow", ["left", "right"], 20, 30, 24, 30000),
    "deck": ("andon", ["roof"], 115, 45, 42, 60000),
    "crown": ("andon", ["roof"], 130, 50, 50, 80000),
    "roofbox": ("roof_box", ["roof"], 95, 40, 24, 30000),
}

PARTS = [
    # (id, tipo, dono, nome pt, descricao pt, nome en, descricao en)
    ("hub_ryu_daichi", "hub", "boss_oyabun", "Calota do dragão enrolado",
     "Disco de laca preta com um dragão de ouro enrolado em espiral, aro de ouro e anel de neon.",
     "Coiled dragon hubcap", "Black lacquer disc with a golden dragon coiled in a spiral, a gold rim and a neon ring."),
    ("grille_ryu_daichi", "grille", "boss_oyabun", "Grade da cara de dragão",
     "Lâminas de ouro sobre laca preta e a cara do dragão no meio: chifres, bigodes, pérola e olhos acesos.",
     "Dragon face grille", "Gold slats over black lacquer with a dragon face in the middle: horns, whiskers, pearl and glowing eyes."),
    ("fb_ryu_daichi", "fb", "boss_oyabun", "Para-choque das garras de dragão",
     "Garras de dragão de ouro agarradas nas pontas, ondas acesas e brasões de família ao lado da placa.",
     "Dragon claw front bumper", "Golden dragon claws gripping the ends, lit waves and family crests beside the plate."),
    ("rb_ryu_daichi", "rb", "boss_oyabun", "Para-choque do dragão de ouro",
     "Um dragão de ouro corre de ponta a ponta sobre as lanternas, com brasões de família ao lado da placa.",
     "Golden dragon rear bumper", "A golden dragon runs end to end above the tail lamps, with family crests beside the plate."),
    ("visor_ryu_daichi", "visor", "boss_oyabun", "Viseira de escamas de dragão",
     "Fileira de escamas de ouro sobre o neon, frisos de ouro e garras nas pontas.",
     "Dragon scale visor", "A row of gold scales over the neon, gold trims and claws at the ends."),
    ("skirt_ryu_daichi", "skirt", "boss_oyabun", "Saia de escamas de dragão",
     "Escamas de dragão de ouro ao longo da carga, com frisos de ouro e uma linha de neon.",
     "Dragon scale skirts", "Golden dragon scales along the cargo, with gold trims and a neon line."),
    ("stack_ryu_daichi", "stack", "boss_oyabun", "Chaminé do dragão subindo",
     "Chaminé cromada com um dragão de ouro subindo em espiral até a ponta acesa.",
     "Climbing dragon stack", "Chrome stack with a golden dragon climbing in a spiral up to the lit tip."),
    ("underglow_ryu_daichi", "underglow", "boss_oyabun", "Neon de chão de escamas",
     "Neon de chão num canal de ouro com escamas por baixo, entre as rodas.",
     "Dragon scale underglow", "Underglow in a gold channel with scales underneath, between the wheels."),
    ("deck_oyabun_daichi", "deck", "boss_oyabun", "Deque do Oyabun",
     "Caixa de laca com ondas acesas e um dragão de ouro na frente; brasões de família dos lados. Aceita a segunda parte do teto em cima.",
     "Oyabun's roof deck", "Lacquer box with lit waves and a golden dragon in front; family crests on the sides. Takes the second roof part on top."),
    ("roofbox_ryu_daichi", "roofbox", "boss_oyabun", "Baú de teto do dragão",
     "Baú de laca com um dragão de ouro enrolado por cima. A crista de neon acende em onda, do rabo até a cabeça.",
     "Dragon roof box", "Lacquer box with a golden dragon coiled on top. The neon crest lights up in a wave, from tail to head."),
    ("hub_deco_renji", "hub", "boss_suit", "Calota de leque art déco",
     "Leque de raios cromados em volta de um miolo em degraus, com anel de neon.",
     "Art deco sunburst hubcap", "Chrome sunburst rays around a stepped center, with a neon ring."),
    ("grille_deco_renji", "grille", "boss_suit", "Grade do arranha-céu",
     "Caneluras cromadas como a risca de giz e uma torre em degraus com raios no meio.",
     "Skyscraper grille", "Chrome flutes like a pinstripe and a stepped tower with rays in the middle."),
    ("fb_deco_renji", "fb", "boss_suit", "Para-choque de letreiro art déco",
     "Fileira de lâmpadas de letreiro, frisos de velocidade cromados e leques de raios ao lado da placa.",
     "Art deco marquee front bumper", "A row of marquee bulbs, chrome speed lines and sunbursts beside the plate."),
    ("rb_deco_renji", "rb", "boss_suit", "Para-choque das torres de luz",
     "Lanternas em torres com coroa em degraus, caneluras cromadas, leque sobre a placa e lâmpadas de letreiro.",
     "Light tower rear bumper", "Tail lamps in towers with stepped crowns, chrome flutes, a sunburst over the plate and marquee bulbs."),
    ("visor_deco_renji", "visor", "boss_suit", "Viseira de letreiro art déco",
     "Letreiro de lâmpadas entre frisos cromados, com um V em degraus no meio.",
     "Art deco marquee visor", "A marquee of bulbs between chrome trims, with a stepped V in the middle."),
    ("skirt_deco_renji", "skirt", "boss_suit", "Saia de leques e risca de giz",
     "Leques de raios cromados, fileira de lâmpadas de letreiro, neon e frisos finos.",
     "Sunburst pinstripe skirts", "Chrome sunbursts, a row of marquee bulbs, neon and thin trims."),
    ("stack_deco_renji", "stack", "boss_suit", "Chaminé arranha-céu",
     "Coluna preta canelada com três recuos de arranha-céu, lâmpadas e agulha cromada.",
     "Skyscraper stack", "Black fluted column with three skyscraper setbacks, bulbs and a chrome needle."),
    ("underglow_deco_renji", "underglow", "boss_suit", "Neon de chão risca de giz",
     "Trilho cromado fino com duas riscas de neon e presilhas, entre as rodas.",
     "Pinstripe underglow", "Thin chrome rail with two neon pinstripes and clips, between the wheels."),
    ("deck_crown_renji", "crown", "boss_suit", "Coroa do arranha-céu",
     "Coroa de arranha-céu art déco: pódio canelado e três andares com arcos de raios. As janelas acendem de baixo para cima até a agulha.",
     "Skyscraper crown", "Art deco skyscraper crown: a fluted podium and three stories with sunburst arches. The windows light up from bottom to top, up to the spire."),
]


def tres(pid, kind, owner):
    slot, zones, w, dur, fame, _price = SLOT[kind]
    z = ", ".join('"%s"' % x for x in zones)
    lines = ['[gd_resource type="Resource" script_class="PartDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "", "[resource]",
             'script = ExtResource("1_pd")', f'id = &"{pid}"', f'display_key = "part.{pid}"', f'slot = &"{slot}"',
             f"zones = PackedStringArray({z})", f"weight_kg = {float(w)}", f"durability = {float(dur)}", f"fame = {fame}",
             f'accessory_id = "{pid}"', 'rarity = &"lendaria"']
    if kind == "grille":
        lines.append("fit_cabs = PackedStringArray(%s)" % ", ".join('"%s"' % c for c in JAPANESE_CABS))
    lines += ["shop_hidden = true", f'unlock_flag = &"{FLAG}"', f'rival_exclusive = "{owner}"', ""]
    return "\n".join(lines)


def text_lines(lang):
    out = []
    for pid, _k, _o, npt, dpt, nen, den in PARTS:
        n, d = (npt, dpt) if lang == "pt-BR" else (nen, den)
        out.append(' "part.%s": %s,' % (pid, json.dumps(n, ensure_ascii=False)))
        out.append(' "part.%s.desc": %s,' % (pid, json.dumps(d, ensure_ascii=False)))
    return out


def insert_i18n(src, dst, lang):
    """Tira as linhas antigas destas pecas e poe as novas logo depois da ancora (mesma formatacao do arquivo)."""
    with open(src, encoding="utf-8", newline="") as f:
        raw = f.read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    keys = {f'"part.{p[0]}"' for p in PARTS} | {f'"part.{p[0]}.desc"' for p in PARTS}
    lines = [ln for ln in raw.split(nl) if not any(ln.strip().startswith(k + ":") for k in keys)]
    at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(ANCHOR + ":"))
    if not lines[at].rstrip().endswith(","):
        raise SystemExit("ancora sem virgula (fim do arquivo?)")
    lines[at + 1:at + 1] = text_lines(lang)
    out = nl.join(lines)
    json.loads(out)                                   # continua JSON valido
    with open(dst, "w", encoding="utf-8", newline="") as f:
        f.write(out)


def main():
    if "--i18n-only" in sys.argv:
        i = sys.argv.index("--i18n-only")
        insert_i18n(sys.argv[i + 1], sys.argv[i + 2], sys.argv[i + 3])
        return
    for pid, kind, owner, *_ in PARTS:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(tres(pid, kind, owner))
    for lang in ("pt-BR", "en"):
        p = os.path.join(I18N, lang + ".json")
        insert_i18n(p, p, lang)
    print("OK gen_t399_data:", len(PARTS), "peças (.tres + textos pt-BR/en)")


if __name__ == "__main__":
    main()
