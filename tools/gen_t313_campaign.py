#!/usr/bin/env python
"""T-313: dados da Campanha por capítulos (game/data/campaign/*.tres) e os textos dos diálogos (pt-BR e en).

Uso (raiz do projeto, Python do sistema, só biblioteca padrão):  python -I tools/gen_t313_campaign.py
Idempotente: regrava os mesmos arquivos; as chaves de texto entram/atualizam pelo tools/i18n_add.py (sem reformatar).
Esta tabela é a FONTE: para trocar uma fala, o nome do chefe ou um prêmio, mude aqui e rode de novo.
Números (Fama exigida, prêmios) = PROPOSTA (docs/BALANCEAMENTO.md, T-313).
"""
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "game", "data", "campaign")

# Falas: (quem, expressão, voz existente (VoiceBank) ou "", pt-BR, en). quem = rival | player.
STAGES = [
    {
        "id": "ch1_s1_coast", "number": 1, "route": "kanto_1_coast", "rival": "rival_coast", "time": "dusk",
        "fame": 0, "money": 12000, "fame_rw": 5, "part": "", "from": "Yokohama", "to": "Atami",
        "legacy": "kanto_1_coast",
        "intro": [
            ("rival", "taunt", "29", "Olha só, um novato na costa de Shōnan com esse caminhão pelado. Que fofo.",
             "Well, well, a rookie on the Shōnan coast with a naked truck. How cute."),
            ("player", "confident", "", "Vim aprender a estrada. E passar você.", "I came to learn the road. And to pass you."),
            ("rival", "confident", "20", "Então acompanha o rosa, se conseguir. Até Atami!", "Then keep up with the pink, if you can. To Atami!"),
        ],
        "win": [
            ("rival", "angry", "23", "Hmph... sorte de principiante.", "Hmph... beginner's luck."),
            ("rival", "confident", "", "Cuidado: o Dragão de Aço manda no viaduto de Tóquio. E acima de todos está o Ryū.",
             "Careful: Steel Dragon rules the Tokyo viaduct. And above them all stands Ryū."),
        ],
        "lose": [
            ("rival", "taunt", "16", "Haha! Volta quando esse caminhão tiver brilho.", "Haha! Come back when that truck has some shine."),
        ],
    },
    {
        "id": "ch1_s2_viaduct", "number": 2, "route": "kanto_2_viaduct", "rival": "rival_urban", "time": "night",
        "fame": 20, "money": 18000, "fame_rw": 8, "part": "", "from": "Saitama", "to": "Chiba",
        "legacy": "kanto_2_viaduct",
        "intro": [
            ("rival", "angry", "19", "Ei! Esse viaduto é meu território, moleque!", "Hey! This viaduct is my turf, kid!"),
            ("player", "confident", "", "A estrada é de quem chega primeiro.", "The road belongs to whoever gets there first."),
            ("rival", "taunt", "11", "Então reza pra não ficar preso no meu para-choque!", "Then pray you don't get stuck on my bumper!"),
        ],
        "win": [
            ("rival", "angry", "25", "Droga... me pegou!", "Damn... you got me!"),
            ("rival", "confident", "", "Tá bom. Na serra tem a Lua Cromada. Depois dela, só o chefe.",
             "Fine. In the mountains there's Chrome Moon. After her, only the boss."),
        ],
        "lose": [
            ("rival", "taunt", "12", "Você é lento! Some do meu viaduto!", "You're slow! Get off my viaduct!"),
        ],
    },
    {
        "id": "ch1_s3_mountain", "number": 3, "route": "kanto_3_mountain", "rival": "rival_mountain", "time": "day",
        "fame": 40, "money": 24000, "fame_rw": 10, "part": "", "from": "Hakone", "to": "Kofu",
        "legacy": "kanto_3_mountain",
        "intro": [
            ("rival", "confident", "04", "Boa tarde. A serra de Hakone não perdoa quem freia tarde.",
             "Good afternoon. The Hakone pass does not forgive late braking."),
            ("player", "confident", "", "Obrigado pelo aviso. Não vou frear.", "Thanks for the warning. I won't brake."),
            ("rival", "taunt", "15", "Então mostre o que tem.", "Then show me what you've got."),
        ],
        "win": [
            ("rival", "confident", "26", "Admirável... desta vez eu perdi.", "Admirable... this time I lost."),
            ("rival", "angry", "", "Ele já sabe de você. Ryū, o Homem de Naniwa, espera na serra à noite.",
             "He already knows about you. Ryū, the Man from Naniwa, waits in the mountains tonight."),
        ],
        "lose": [
            ("rival", "confident", "30", "Ainda falta disciplina. Volte quando estiver pronto.", "You still lack discipline. Come back when you are ready."),
        ],
    },
    {
        "id": "ch1_boss_ryu", "number": 4, "boss": True, "route": "kanto_3_mountain", "rival": "boss_kanto", "time": "night",
        "fame": 60, "money": 60000, "fame_rw": 25, "part": "mural_ryu_naniwa,rearpaint_ryu_naniwa,mural_ryu_t337,rearpaint_ryu_t337,roofpaint_ryu_t337", "from": "Hakone", "to": "Kofu",
        "legacy": "kanto_3_mountain",
        "intro": [
            ("rival", "taunt", "07", "Hã? Vou lutar com um pirralho como você?!", "Huh? You want ME to race a brat like you?!"),
            ("player", "confident", "", "Vim tomar a sua estrada, Ryū.", "I came to take your road, Ryū."),
            ("rival", "angry", "11", "Tomar?! Eu desci de Naniwa e esmaguei Kantō inteiro com este dragão!",
             "Take it?! I came down from Naniwa and crushed all of Kantō with this dragon!"),
            ("rival", "confident", "19", "Hoje à noite, na serra, eu te mostro o que é um dragão de verdade. Segura firme, moleque!",
             "Tonight, in the mountains, I'll show you a real dragon. Hold on tight, kid!"),
        ],
        "win": [
            ("rival", "angry", "23", "Impossível... um pirralho passou o dragão?!", "Impossible... a brat got past the dragon?!"),
            ("rival", "confident", "26", "Hah... gostei de você. Fica com o meu dragão. O próximo chefe não vai ser tão bonzinho.",
             "Hah... I like you. Keep my dragon. The next boss won't be this nice."),
        ],
        "lose": [
            ("rival", "taunt", "16", "Hahaha! Volta pros fretes e aprende a dirigir, moleque!", "Hahaha! Go back to hauling freight and learn to drive, kid!"),
            ("rival", "confident", "19", "A estrada é minha. Sempre foi.", "The road is mine. It always was."),
        ],
    },
]

CHAPTER = {"id": "ch1_kanto", "number": 1, "map_view": (138.25, 34.85, 2.1, 1.2), "plate": (139.72, 35.86)}
FUTURE = [  # placas do mapa do Japão (romaji, sem escrita japonesa na interface): capítulos que ainda não existem
    ("map.region.tohoku", 140.9, 38.6), ("map.region.kanetsu", 139.0, 36.75), ("map.region.chuo", 137.95, 36.0),
    ("map.region.tomei", 137.35, 35.05), ("map.region.kansai", 135.5, 34.75),
]

TEXTS = {  # chave: (pt-BR, en)
    "campaign.choose_highway": ("Escolha a rodovia", "Choose the highway"),
    "campaign.chapter.ch1_kanto": ("Capítulo 1 · Kantō", "Chapter 1 · Kantō"),
    "map.region.kanto": ("Kantō", "Kantō"),
    "map.region.tohoku": ("Tōhoku", "Tōhoku"),
    "map.region.kanetsu": ("Kan-etsu", "Kan-etsu"),
    "map.region.chuo": ("Chūō", "Chūō"),
    "map.region.tomei": ("Tōmei", "Tōmei"),
    "map.region.kansai": ("Kansai", "Kansai"),
    "map.soon": ("em breve", "coming soon"),
    "map.japan": ("JAPÃO", "JAPAN"),
    "campaign.stage_n": ("Etapa %d", "Stage %d"),
    "campaign.boss_stage": ("CHEFE", "BOSS"),
    "campaign.stage_line": ("%s · contra %s", "%s · vs %s"),
    "campaign.reward": ("Prêmio da 1ª vitória: %s", "First-win prize: %s"),
    "campaign.reward_parts": ("+%d peças exclusivas do chefe", "+%d exclusive boss parts"),
    "campaign.won_reward": ("PRÊMIO DA CAMPANHA", "CAMPAIGN PRIZE"),
    "campaign.got_part": ("Peça exclusiva na garagem: %s", "Exclusive part in the garage: %s"),
    "campaign.replay_boss": ("REVANCHE", "REMATCH"),
    "campaign.collect": ("PEGAR O PRÊMIO", "COLLECT PRIZE"),
    "campaign.all_done": ("Capítulo completo! Os próximos capítulos vêm em breve; a revanche com o chefe fica aberta.",
                          "Chapter complete! More chapters are coming; the rematch with the boss stays open."),
    "campaign.at_time": ("%s · %s", "%s · %s"),
    "time.day": ("dia", "day"), "time.dusk": ("fim de tarde", "dusk"), "time.night": ("noite", "night"),
    "dialog.next": ("toque para continuar", "tap to continue"),
    "dialog.skip": ("PULAR", "SKIP"),
    "dialog.you": ("VOCÊ", "YOU"),
    "reason.campaign_reward": ("prêmio da Campanha: vença %s", "Campaign prize: beat %s"),
    "menu.campaign_sub": ("história e chefes", "story and bosses"),
    "menu.freight_sub": ("carreira de entregas", "delivery career"),
    "options.boss_difficulty": ("Dificuldade dos chefes", "Boss difficulty"),
    "options.boss_diff.0": ("Fácil", "Easy"), "options.boss_diff.1": ("Normal", "Normal"), "options.boss_diff.2": ("Difícil", "Hard"),
    "options.boss_difficulty_hint": ("Só a Campanha: o caminhão do chefe é sempre um pouco mais forte que o seu.",
                                     "Campaign only: the boss's truck is always a little stronger than yours."),
    "intro.boss_tag": ("CHEFE", "BOSS"),
    "rival.boss_kanto.name": ("Ryū", "Ryū"),
    "rival.boss_kanto.title": ("O Homem de Naniwa", "The Man from Naniwa"),
    "rival.boss_kanto.truck": ("Naniwa Ryū-maru", "Naniwa Ryū-maru"),
    "rival.boss_kanto.taunt": ("Vou lutar com um pirralho como você?!", "You want me to race a brat like you?!"),
    "rival.boss_kanto.refuse": ("Eu não perco tempo com pirralho sem nome. Volta quando for alguém.",
                                "I don't waste time on nameless brats. Come back when you're somebody."),
    "part.mural_ryu_naniwa": ("Mural: Dragão de Naniwa (exclusivo)", "Mural: Naniwa Dragon (exclusive)"),
    "part.rearpaint_ryu_naniwa": ("Traseira: Dragão de Naniwa (exclusiva)", "Rear: Naniwa Dragon (exclusive)"),
}


def _dlg(stage_id, part, lines):
    items = []
    for i, (who, expr, voice, pt, en) in enumerate(lines):
        key = "camp.%s.%s.%d" % (stage_id, part, i + 1)
        TEXTS[key] = (pt, en)
        items.append('{\n"expr": "%s",\n"key": "%s",\n"voice": "%s",\n"who": "%s"\n}' % (expr, key, voice, who))
    return "Array[Dictionary]([%s])" % ", ".join(items)


def stage_tres(s):
    return f'''[gd_resource type="Resource" script_class="CampaignStageDef" format=3]

[ext_resource type="Script" path="res://scripts/data/campaign_stage_def.gd" id="1_st"]

[resource]
script = ExtResource("1_st")
id = &"{s["id"]}"
number = {s["number"]}
boss = {"true" if s.get("boss") else "false"}
route_id = &"{s["route"]}"
rival_id = &"{s["rival"]}"
time_of_day = &"{s["time"]}"
fame_required = {s["fame"]}
reward_money = {s["money"]}
reward_fame = {s["fame_rw"]}
reward_part = "{s["part"]}"
from_city = "{s["from"]}"
to_city = "{s["to"]}"
intro = {_dlg(s["id"], "intro", s["intro"])}
outro_win = {_dlg(s["id"], "win", s["win"])}
outro_lose = {_dlg(s["id"], "lose", s["lose"])}
legacy_route = &"{s["legacy"]}"
'''


def chapter_tres():
    ext = "\n".join(f'[ext_resource type="Resource" path="res://data/campaign/{s["id"]}.tres" id="{i + 2}_s"]'
                    for i, s in enumerate(STAGES))
    refs = ", ".join(f'ExtResource("{i + 2}_s")' for i in range(len(STAGES)))
    v = CHAPTER["map_view"]
    return f'''[gd_resource type="Resource" script_class="CampaignChapterDef" format=3]

[ext_resource type="Script" path="res://scripts/data/campaign_chapter_def.gd" id="1_ch"]
[ext_resource type="Script" path="res://scripts/data/campaign_stage_def.gd" id="1_st"]
{ext}

[resource]
script = ExtResource("1_ch")
id = &"{CHAPTER["id"]}"
number = {CHAPTER["number"]}
name_key = "campaign.chapter.{CHAPTER["id"]}"
region_key = "map.region.kanto"
stages = Array[ExtResource("1_st")]([{refs}])
map_view = Rect2({v[0]}, {v[1]}, {v[2]}, {v[3]})
plate_at = Vector2({CHAPTER["plate"][0]}, {CHAPTER["plate"][1]})
'''


def campaign_tres():
    plates = ", ".join('{\n"key": "%s",\n"lat": %s,\n"lon": %s\n}' % (k, lat, lon) for k, lon, lat in FUTURE)
    return f'''[gd_resource type="Resource" script_class="CampaignDef" format=3]

[ext_resource type="Script" path="res://scripts/data/campaign_def.gd" id="1_cd"]
[ext_resource type="Resource" path="res://data/campaign/{CHAPTER["id"]}.tres" id="2_ch"]
[ext_resource type="Script" path="res://scripts/data/campaign_chapter_def.gd" id="3_cc"]

[resource]
script = ExtResource("1_cd")
chapters = Array[ExtResource("3_cc")]([ExtResource("2_ch")])
future_plates = Array[Dictionary]([{plates}])
'''


def _write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print("T313_DATA", os.path.relpath(path, ROOT))


STAGE_NAMES = {  # nome da etapa na tela da Campanha (pt-BR, en)
    "ch1_s1_coast": ("Costa de Shōnan", "Shōnan Coast"),
    "ch1_s2_viaduct": ("Viaduto de Tóquio", "Tokyo Viaduct"),
    "ch1_s3_mountain": ("Serra de Hakone", "Hakone Pass"),
    "ch1_boss_ryu": ("Serra de Hakone à noite", "Hakone Pass by night"),
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for sid, (pt, en) in STAGE_NAMES.items():
        TEXTS["camp.%s.name" % sid] = (pt, en)
    for s in STAGES:
        _write(os.path.join(OUT, s["id"] + ".tres"), stage_tres(s))
    _write(os.path.join(OUT, CHAPTER["id"] + ".tres"), chapter_tres())
    _write(os.path.join(OUT, "campaign.tres"), campaign_tres())
    for lang, idx in (("pt-BR", 0), ("en", 1)):
        keys = {k: v[idx] for k, v in TEXTS.items()}
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            json.dump(keys, f, ensure_ascii=False)
            tmp = f.name
        try:
            subprocess.check_call([sys.executable, "-I", os.path.join(HERE, "i18n_add.py"), "briefing.locked", tmp, "--lang", lang])
        finally:
            os.remove(tmp)
    print("T313_DATA textos:", len(TEXTS))


if __name__ == "__main__":
    main()
