"""T-421: dados das 12 peças exclusivas novas dos chefes Daichi (`boss_oyabun`) e Renji (`boss_suit`).

Todas como as da T-399/T-416/T-419: fora da loja (flag do editor de rivais `boss_parts_t399`), lendárias, sem preço,
`rival_exclusive` = dono e `alt_of` = a peça do mesmo rival e encaixe que já existia (o editor não avisa "duas exclusivas
no mesmo encaixe" para esse par). Regra do aviso (RivalExclusive.collisions): a 1ª peça do encaixe em ordem alfabética
de arquivo é a "âncora" e as outras apontam para ela; por isso os ids novos ficam DEPOIS da âncora no alfabeto.
  Foguete (encaixe novo para os dois chefes): a BARRA esticável é a âncora; o foguete de verdade aponta para ela.
Gera game/data/parts/<id>.tres e põe os textos (nome + descrição, pt-BR e en) logo depois de uma âncora fixa do i18n
(troca as linhas se já existirem). Modelos: blender/scripts/build_t421_parts.py e build_t421_rockets.py.

Uso (raiz do projeto):  python -I tools/gen_t421_data.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
FLAG = "boss_parts_t399"
D, R = "boss_oyabun", "boss_suit"

BOSS = [
    # id, slot, zonas, peso, durab., destaque, dono, alt_of, nome pt, desc pt, nome en, desc en
    ("rocket_ryu_daichi", "rocket", ["roof"], 70, 55, 14, D, "",
     "Barra de foguete do dragão",
     "Tubo de laca preta nas bordas do teto da carga, com faixas de escamas de ouro, miolo de neon vermelho e uma cabeça de dragão dourada na ponta da frente.",
     "Dragon rocket bar",
     "A black lacquer tube along the cargo roof edges with golden scale bands, a red neon core and a golden dragon head at the front tip."),
    ("rocket_ryu_missile_daichi", "rocket", ["roof"], 55, 45, 16, D, "rocket_ryu_daichi",
     "Foguete do dragão",
     "Um foguete de verdade em laca preta com escamas de ouro e tira de neon vermelho, do comprimento da carga em cada borda do teto: cabeça de dragão na frente, aletas atrás. Olhos do dragão acesos. Alternativa à Barra de foguete do dragão.",
     "Dragon rocket",
     "A real rocket in black lacquer with golden scales and a red neon stripe, as long as the cargo on each roof edge: dragon head at the front, fins at the back. The dragon's eyes glow. Alternative to the Dragon rocket bar."),
    ("visor_ryu_megane_daichi", "visor", ["front"], 58, 45, 24, D, "visor_ryu_daichi",
     "Viseira óculos do dragão",
     "Viseira curva de laca preta e ouro que abraça o alto do para-brisa, com contorno de neon vermelho. Alternativa à Viseira de escamas de dragão.",
     "Dragon goggle visor",
     "A curved black lacquer and gold visor that wraps the top of the windscreen, outlined in red neon. Alternative to the Dragon scale visor."),
    ("visor_ryu_uroko_daichi", "visor", ["front"], 62, 50, 26, D, "visor_ryu_daichi",
     "Viseira das escamas de ouro",
     "Placa de laca preta com uma fileira de escamas de ouro e neon vermelho na borda da frente e dragões dourados nas pontas. Alternativa à Viseira de escamas de dragão.",
     "Golden scale visor",
     "A black lacquer slab with a row of golden scales and red neon on the front edge and golden dragons on the corners. Alternative to the Dragon scale visor."),
    ("deck_torii_daichi", "andon", ["roof"], 125, 45, 48, D, "deck_oyabun_daichi",
     "Deque do portal torii do dragão",
     "Portal torii dourado com dois dragões no telhado e lanternas vermelhas que acendem em onda, num estrado de laca com neon vermelho. Alternativa ao Deque do Oyabun.",
     "Dragon torii gate deck",
     "A golden torii gate with two dragons on the roof and red lanterns that light up in a wave, on a lacquer platform with red neon. Alternative to Oyabun's roof deck."),
    ("rocket_deco_renji", "rocket", ["roof"], 70, 55, 14, R, "",
     "Barra de foguete art déco",
     "Calha em degraus de arranha-céu nas bordas do teto da carga, preta com frisos cromados e miolo de neon ciano; tampas escalonadas.",
     "Art deco rocket bar",
     "A stepped skyscraper rail along the cargo roof edges, black with chrome trims and a cyan neon core; stepped end caps."),
    ("rocket_deco_ship_renji", "rocket", ["roof"], 55, 45, 16, R, "rocket_deco_renji",
     "Foguete art déco",
     "Um foguete de verdade em cromo e preto com aletas e tira de neon ciano, do comprimento da carga em cada borda do teto, com anéis cromados ao longo do corpo. Alternativa à Barra de foguete art déco.",
     "Art deco rocket",
     "A real chrome and black rocket with fins and a cyan neon stripe, as long as the cargo on each roof edge, with chrome rings along the body. Alternative to the Art deco rocket bar."),
    ("visor_deco_specs_renji", "visor", ["front"], 58, 45, 24, R, "visor_deco_renji",
     "Viseira óculos art déco",
     "Viseira curva preta com frisos cromados que abraça o alto do para-brisa, com contorno de neon ciano. Alternativa à Viseira de letreiro art déco.",
     "Art deco goggle visor",
     "A curved black visor with chrome trims that wraps the top of the windscreen, outlined in cyan neon. Alternative to the Art deco marquee visor."),
    ("visor_deco_sky_renji", "visor", ["front"], 62, 50, 26, R, "visor_deco_renji",
     "Viseira da linha de arranha-céus",
     "Placa preta com silhuetas cromadas de arranha-céus e neon ciano na borda da frente, com torres cromadas nas pontas. Alternativa à Viseira de letreiro art déco.",
     "Skyline visor",
     "A black slab with chrome skyscraper silhouettes and cyan neon on the front edge and chrome towers on the corners. Alternative to the Art deco marquee visor."),
    ("deck_fan_renji", "andon", ["roof"], 125, 50, 48, R, "deck_crown_renji",
     "Deque do leque de arranha-céus",
     "Leque art déco de arranha-céus cromados com neon ciano que acende em onda, num estrado preto com frisos cromados. Alternativa à Coroa do arranha-céu.",
     "Skyscraper fan deck",
     "An art deco fan of chrome skyscrapers with cyan neon that lights up in a wave, on a black platform with chrome trims. Alternative to the Skyscraper crown."),
    ("fb_deco_sky_renji", "front_bumper", ["front"], 500, 300, 42, R, "fb_deco_renji",
     "Para-choque das aletas de arranha-céu",
     "Para-choque art déco de barras cromadas em degraus, com aletas de arranha-céu nas pontas e faixas de neon ciano. Alternativa ao Para-choque de letreiro art déco.",
     "Skyscraper fin bumper",
     "An art deco bumper of stepped chrome bars with skyscraper fins on the ends and cyan neon strips. Alternative to the Art deco marquee front bumper."),
    ("rb_deco_sky_renji", "rear_bumper", ["rear"], 330, 200, 42, R, "rb_deco_renji",
     "Para-choque traseiro das colunas de luz ciano",
     "Traseiro preto com frisos cromados verticais, duas colunas de neon ciano nas pontas e lanternas vermelhas que acendem à noite e no freio. Alternativa ao Para-choque das torres de luz.",
     "Cyan light column rear bumper",
     "A black rear bumper with vertical chrome trims, two cyan neon columns on the ends and red lamps that light up at night and when braking. Alternative to the Light tower rear bumper."),
]
ANCHOR = '"part.grille_neon_renji.desc"'


def boss_tres(pid, slot, zones, w, dur, fame, owner, alt):
    z = ", ".join('"%s"' % x for x in zones)
    lines = ['[gd_resource type="Resource" script_class="PartDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "", "[resource]",
             'script = ExtResource("1_pd")', f'id = &"{pid}"', f'display_key = "part.{pid}"', f'slot = &"{slot}"',
             f"zones = PackedStringArray({z})", f"weight_kg = {float(w)}", f"durability = {float(dur)}", f"fame = {fame}",
             f'accessory_id = "{pid}"', 'rarity = &"lendaria"', "shop_hidden = true", f'unlock_flag = &"{FLAG}"',
             f'rival_exclusive = "{owner}"']
    if alt:
        lines.append(f'alt_of = "{alt}"')
    return "\n".join(lines + [""])


def _lines(lang):
    out = []
    for r in BOSS:
        n, d = (r[8], r[9]) if lang == "pt-BR" else (r[10], r[11])
        out.append(' "part.%s": %s,' % (r[0], json.dumps(n, ensure_ascii=False)))
        out.append(' "part.%s.desc": %s,' % (r[0], json.dumps(d, ensure_ascii=False)))
    return out


def insert_i18n(path, lang):
    with open(path, encoding="utf-8", newline="") as f:
        raw = f.read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    keys = {f'"part.{r[0]}"' for r in BOSS} | {f'"part.{r[0]}.desc"' for r in BOSS}
    lines = [ln for ln in raw.split(nl) if not any(ln.strip().startswith(k + ":") for k in keys)]
    at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(ANCHOR + ":"))
    if not lines[at].rstrip().endswith(","):
        raise SystemExit("âncora sem vírgula: " + ANCHOR)
    lines[at + 1:at + 1] = _lines(lang)
    out = nl.join(lines)
    json.loads(out)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(out)


def main():
    for pid, slot, zones, w, dur, fame, owner, alt, *_ in BOSS:
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(boss_tres(pid, slot, zones, w, dur, fame, owner, alt))
    for lang in ("pt-BR", "en"):
        insert_i18n(os.path.join(I18N, lang + ".json"), lang)
    print("OK gen_t421_data:", len(BOSS), "exclusivas (.tres + textos pt-BR/en)")


if __name__ == "__main__":
    main()
