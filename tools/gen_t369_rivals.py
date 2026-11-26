#!/usr/bin/env python
"""T-369: os 6 novos chefes da Campanha (game/data/rivals/<id>/rival.tres) + os textos deles (pt-BR e en).

Uso (raiz do projeto, Python do sistema, só biblioteca padrão):  python -I tools/gen_t369_rivals.py
Idempotente. FONTE dos chefes novos: para trocar nome, título, fala de recusa, cor ou peça, mude aqui e rode de novo.
Os 3 caminhões "legados" (sem arquivos de nível, T-314) usam o que está aqui; o Modo Criador pode refinar depois.
Daigo Tanaka (boss_kanto_02) é o chefe 1 e já existia; aqui só se ajusta a Fama exigida (começa a Campanha sem exigir nada).
T-380: nomes novos (Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi
Shirogane), etapas f01..f12 e "levels": 1 nos dois últimos chefes. Um rival.tres que JÁ EXISTE não é mais regravado inteiro
(o Modo Criador mexe nele): só as linhas de nome, letra do brasão, etapa planejada e níveis são trocadas.
Números (Fama, Destaque, dificuldade) = PROPOSTA (docs/BALANCEAMENTO.md).
"""
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "game", "data", "rivals")

# Peças comuns do caminhão do chefe 1 (Daigo Tanaka), sem os murais exclusivos dele.
BOSS1_BASE = ["fb_wrap_tower", "grille_panel_neon", "aux_cannon", "visor_neon_frame", "deck_triple_sign", "rocket_frame",
            "mirror_stay_grand", "ladder_neon", "skirt_neon_arrows", "fender_neon_line", "hub_neon_spinner", "horn_ship",
            "rb_double_deck", "boxlight_neon_r", "boxlight_neon_l", "boxlight_neon_top", "boxlight_neon_rear", "underglow_tube"]

# id: slot do editor, rank do chefe, dados. paint = RGB 0..1. style = cor/LED/neon de TODAS as peças (DecoColorDef / DecoLightDef).
BOSSES = [
    {"id": "boss_punk", "slot": 6, "rank": 2, "name": ("Reika Nakamura", "Reika Nakamura"), "title": ("A Rainha Rosa do Viaduto", "The Pink Queen of the Viaduct"),
     "truck": "Kurobara-maru", "crest": "H", "body": "base", "voice": "yankii_f22", "figure": "boss_punk_goth", "diff": 1,
     "paint": (0.09, 0.05, 0.12), "fame": 15, "destaque": 25, "stage": "f02",
     "style": {"color": "preto_rosa", "led": "rosa", "neon": "rosa"},
     "parts": BOSS1_BASE + ["mural_mascara_hannya", "rearpaint_hannya", "roofpaint_07"],
     "taunt": ("Esse viaduto é o meu palco. Chega mais, que eu dou um show.", "This viaduct is my stage. Come closer, I'll give you a show."),
     "refuse": ("Volta quando tiver um caminhão com brilho de verdade.", "Come back when you have a truck with real shine.")},
    {"id": "boss_veteran", "slot": 7, "rank": 3, "name": ("Takeshi Mori", "Takeshi Mori"), "title": ("O Dragão de Aço", "The Steel Dragon"),
     "truck": "Tetsuryū-maru", "crest": "T", "body": "dump", "voice": "oyaji_m60", "figure": "boss_veteran", "diff": 1,
     "paint": (0.12, 0.17, 0.30), "fame": 35, "destaque": 50, "stage": "f03",
     "style": {"color": "prata_marinho", "led": "ambar", "neon": "ambar"},
     "parts": ["fb_box_amber", "mirror_stay_box", "deck_cap_trio", "rb_torpedo", "visor_lamp_row", "underglow_dash"],
     "taunt": ("Eu rodo essa costa desde antes de você nascer.", "I've driven this coast since before you were born."),
     "refuse": ("Sem brilho, sem conversa. Enfeita esse caminhão primeiro.", "No shine, no talk. Dress up that truck first.")},
    {"id": "boss_drift", "slot": 8, "rank": 4, "name": ("Ren Kurogane", "Ren Kurogane"), "title": ("A Lua Cromada", "The Chrome Moon"),
     "truck": "Gekkō-maru", "crest": "R", "body": "tanker", "voice": "kozo_m19", "figure": "boss_night_drift", "diff": 2,
     "paint": (0.36, 0.16, 0.78), "fame": 60, "destaque": 80, "stage": "f04",
     "style": {"color": "grafite_violeta", "led": "ciano", "neon": "violeta"},
     "parts": ["fb_smooth_chrome", "skirt_chrome_rails", "mirror_stay_frame", "rb_target", "visor_twin_line", "deck_pods_round", "underglow_led"],
     "taunt": ("Eu desço a serra de lado. Tenta me acompanhar.", "I go down the pass sideways. Try to keep up."),
     "refuse": ("Na serra só corro com quem já é visto de longe.", "In the mountains I only race people you can see from afar.")},
    {"id": "boss_geisha", "slot": 9, "rank": 5, "name": ("Miyuki Kanzaki", "Miyuki Kanzaki"), "title": ("A Gueixa de Ouro", "The Golden Geisha"),
     "truck": "Sakura-maru", "crest": "M", "body": "pinkbox", "voice": "reigi_f32", "figure": "boss_kimono", "diff": 2,
     "paint": (0.93, 0.84, 0.55), "fame": 90, "destaque": 110, "stage": "f05",
     "style": {"color": "perola_dourado", "led": "ambar", "neon": "rosa"},
     "parts": ["fb_fan_stripe", "skirt_neon_twin", "rb_neon_rows", "rocket_neon_dash", "rearpaint_bijin", "roofpaint_07", "mural_geisha_pinkbox",
               "visor_v_chevron", "deck_led_cyan", "boxlight_dash_top", "boxlight_dash_r", "boxlight_dash_l", "underglow_tube"],
     "taunt": ("A estrada é uma dança. Venha aprender os passos.", "The road is a dance. Come and learn the steps."),
     "refuse": ("Ainda é cedo. Traga mais brilho e eu danço com você.", "It's too early. Bring more shine and I'll dance with you.")},
    {"id": "boss_suit", "slot": 10, "rank": 6, "name": ("Renji Kuroda", "Renji Kuroda"), "title": ("O Presidente", "The President"),
     "truck": "Shachō-maru", "crest": "K", "levels": 1, "body": "alubox", "voice": "leader_m35", "figure": "boss_suit", "diff": 2,
     "paint": (0.16, 0.18, 0.24), "fame": 130, "destaque": 140, "stage": "f11",
     "style": {"color": "preto_ciano", "led": "branco", "neon": "ciano"},
     "parts": BOSS1_BASE + ["mural_tigre_branco", "rearpaint_dragao_lua_dourada", "roofpaint_03"],
     "taunt": ("Tudo tem preço. Inclusive a sua derrota.", "Everything has a price. Your defeat too."),
     "refuse": ("Seu nome ainda não consta nos meus registros.", "Your name is not in my records yet.")},
    {"id": "boss_oyabun", "slot": 11, "rank": 7, "name": ("Daichi Shirogane", "Daichi Shirogane"), "title": ("O Oyabun", "The Oyabun"),
     "truck": "Shirogane-maru", "crest": "S", "levels": 1, "body": "longo", "voice": "boss_m50", "figure": "boss_yakuza", "diff": 2,
     "paint": (0.07, 0.06, 0.05), "fame": 180, "destaque": 180, "stage": "f12",
     "style": {"color": "dourado_ambar", "led": "vermelho", "neon": "ambar"},
     "parts": BOSS1_BASE + ["mural_oni_templo", "rearpaint_dragao_templos", "roofpaint_03"],
     "taunt": ("Esta estrada tem dono. E o dono sou eu.", "This road has an owner. And the owner is me."),
     "refuse": ("Só falo com quem derrubou todos os outros.", "I only talk to those who beat all the others.")},
]


def rival_tres(b):
    r, g, bl = b["paint"]
    parts = ", ".join('"%s"' % p for p in b["parts"])
    st = b["style"]
    return f'''[gd_resource type="Resource" script_class="RivalDef" format=3]

[ext_resource type="Script" path="res://scripts/data/rival_def.gd" id="1_rv"]

[resource]
script = ExtResource("1_rv")
id = &"{b["id"]}"
display_name = "{b["name"][0]}"
difficulty = {b["diff"]}
paint = Color({r}, {g}, {bl}, 1)
part_ids = PackedStringArray({parts})
boss = true
taunt_key = "rival.{b["id"]}.taunt"
truck_key = "rival.{b["id"]}.truck"
crest = "{b["crest"]}"
min_fame = {b["fame"]}
min_destaque = {b["destaque"]}
refuse_key = "rival.{b["id"]}.refuse"
body = "{b["body"]}"
voice = "{b["voice"]}"
figure = "{b["figure"]}"
title_key = "rival.{b["id"]}.title"
part_style = {{
"color": "{st["color"]}",
"led": "{st["led"]}",
"neon": "{st["neon"]}"
}}
slot = {b["slot"]}
boss_rank = {b["rank"]}
planned_stage = "{b["stage"]}"
levels = {b.get("levels", 2)}
'''


def patch_existing(path, b):
    """T-380: só as linhas de identidade (o resto é do Modo Criador)."""
    s = open(path, encoding="utf-8").read()
    for key, val in (("display_name", '"%s"' % b["name"][0]), ("crest", '"%s"' % b["crest"]), ("planned_stage", '"%s"' % b["stage"]),
                     ("levels", str(b.get("levels", 2)))):
        if re.search(r"^%s = .*$" % key, s, flags=re.M):
            s = re.sub(r"^%s = .*$" % key, lambda _m: "%s = %s" % (key, val), s, flags=re.M)
        elif key != "levels" or b.get("levels", 2) != 2:
            s = s.rstrip(chr(10)) + chr(10) + "%s = %s" % (key, val) + chr(10)
    open(path, "w", encoding="utf-8", newline=chr(10)).write(s)


def patch_ryu():
    """O chefe 1 (Daigo Tanaka) abre a Campanha: não exige Fama nem Destaque; planned_stage = a etapa dele."""
    p = os.path.join(OUT, "boss_kanto_02", "rival.tres")
    s = open(p, encoding="utf-8").read()
    s = re.sub(r"^min_fame = .*$", "min_fame = 0", s, flags=re.M)
    s = re.sub(r"^min_destaque = .*$", "min_destaque = 0", s, flags=re.M)
    s = re.sub(r'^display_name = .*$', 'display_name = "Daigo Tanaka"', s, flags=re.M)
    s = re.sub(r'^crest = .*$', 'crest = "D"', s, flags=re.M)
    s = re.sub(r"^planned_stage = .*$", 'planned_stage = "f01"', s, flags=re.M)
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    p = os.path.join(OUT, "boss_kanto_02", "rival.tres")        # cópia de teste do editor: sem etapa
    s = open(p, encoding="utf-8").read()
    s = re.sub(r"^planned_stage = .*$", 'planned_stage = ""', s, flags=re.M)
    s = re.sub(r'^display_name = .*$', 'display_name = "Daigo Tanaka 2"', s, flags=re.M)
    s = re.sub(r'^crest = .*$', 'crest = "D"', s, flags=re.M)
    open(p, "w", encoding="utf-8", newline="\n").write(s)


def texts():
    out = {}
    for b in BOSSES:
        i = b["id"]
        out["rival.%s.name" % i] = b["name"]
        out["rival.%s.title" % i] = b["title"]
        out["rival.%s.truck" % i] = (b["truck"], b["truck"])
        out["rival.%s.taunt" % i] = b["taunt"]
        out["rival.%s.refuse" % i] = b["refuse"]
    return out


def main():
    for b in BOSSES:
        d = os.path.join(OUT, b["id"])
        os.makedirs(d, exist_ok=True)
        path = os.path.join(d, "rival.tres")
        if os.path.exists(path):              # T-380: o Modo Criador mexe no arquivo; só a identidade muda
            patch_existing(path, b)
            print("T369_RIVAL linhas de identidade trocadas:", b["id"])
            continue
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(rival_tres(b))
        print("T369_RIVAL", b["id"])
    patch_ryu()
    tx = texts()
    for lang, idx in (("pt-BR", 0), ("en", 1)):
        keys = {k: v[idx] for k, v in tx.items()}
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            json.dump(keys, f, ensure_ascii=False)
            tmp = f.name
        try:
            subprocess.check_call([sys.executable, "-I", os.path.join(HERE, "i18n_add.py"), "rival.boss_kanto.name", tmp, "--lang", lang])
        finally:
            os.remove(tmp)
    print("T369_RIVAL textos:", len(tx))


if __name__ == "__main__":
    main()
