#!/usr/bin/env python
"""T-313 / T-380: dados da Campanha por capítulos (game/data/campaign/*.tres) e os textos dos diálogos (pt-BR e en).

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

sys.path.insert(0, HERE)
from campaign_story_t380 import STAGES, STAGE_NAMES, CHARACTER_RIVAL, GATE_ALL   # T-380: as 12 fases moram em tools/campaign_story_t380.py

OLD_STAGE_FILES = ["ch1_boss_ryu", "ch1_boss_punk", "ch1_boss_veteran", "ch1_boss_drift", "ch1_boss_geisha", "ch1_boss_suit",
                   "ch1_boss_oyabun"]   # T-380: as 7 etapas antigas (cópia em docs/backup_campanha_2026-11/); saem do jogo
OLD_KEY_PREFIXES = ["camp.ch1_"]   # textos das etapas antigas (as falas foram para camp.fNN.*)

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
    "campaign.boss_n": ("CHEFE %d", "BOSS %d"),
    "protagonist.title": ("Escolha o seu piloto", "Choose your driver"),
    "protagonist.sub": ("Quem vai encarar os sete reis da estrada?", "Who will face the seven kings of the road?"),
    "protagonist.pick": ("ESCOLHER", "CHOOSE"),
    "character.male_protagonist.name": ("Kaito", "Kaito"),
    "character.female_protagonist.name": ("Aiko", "Aiko"),
    "character.male_protagonist.desc": ("Calmo, rápido e teimoso.", "Calm, fast and stubborn."),
    "character.female_protagonist.desc": ("Esperta, ousada e implacável na curva.", "Sharp, bold and relentless in the corner."),
    "campaign.stage_line": ("%s · contra %s", "%s · vs %s"),
    "campaign.reward": ("Prêmio da 1ª vitória: %s", "First-win prize: %s"),
    "campaign.reward_parts": ("+%d peças exclusivas do chefe", "+%d exclusive boss parts"),
    "campaign.won_reward": ("PRÊMIO DA CAMPANHA", "CAMPAIGN PRIZE"),
    "campaign.got_part": ("Peça exclusiva na garagem: %s", "Exclusive part in the garage: %s"),
    "campaign.replay_boss": ("REVANCHE", "REMATCH"),
    "campaign.collect": ("PEGAR O PRÊMIO", "COLLECT PRIZE"),
    "campaign.all_done": ("Capítulo fechado. Os próximos estão na estrada; a revanche com o chefe continua aberta.",
                          "Chapter closed. The next ones are on the road; the boss rematch stays open."),
    "campaign.at_time": ("%s · %s", "%s · %s"),
    "time.day": ("dia", "day"), "time.dusk": ("fim de tarde", "dusk"), "time.night": ("noite", "night"),
    "dialog.next": ("toque para continuar", "tap to continue"),
    "dialog.skip": ("PULAR", "SKIP"),
    "dialog.you": ("VOCÊ", "YOU"),
    "reason.campaign_reward": ("prêmio da Campanha: vença %s", "Campaign prize: beat %s"),
    "menu.campaign_sub": ("história e chefes", "story and bosses"),
    "menu.freight_sub": ("carga, prazo e pagamento", "cargo, deadline, payday"),
    "options.boss_difficulty": ("Dificuldade dos chefes", "Boss difficulty"),
    "options.boss_diff.0": ("Fácil", "Easy"), "options.boss_diff.1": ("Normal", "Normal"), "options.boss_diff.2": ("Difícil", "Hard"),
    "options.boss_difficulty_hint": ("Só a Campanha: o caminhão do chefe é sempre um pouco mais forte que o seu.",
                                     "Campaign only: the boss's truck is always a little stronger than yours."),
    "intro.boss_tag": ("CHEFE", "BOSS"),
    "rival.boss_kanto.name": ("Daigo Tanaka", "Daigo Tanaka"),
    "rival.boss_kanto.title": ("O Homem de Naniwa", "The Man from Naniwa"),
    "rival.boss_kanto.truck": ("Naniwa Tatsu-maru", "Naniwa Tatsu-maru"),
    "rival.boss_kanto.taunt": ("Vou lutar com um pirralho como você?!", "You want me to race a brat like you?!"),
    "rival.boss_kanto.refuse": ("Eu não perco tempo com pirralho sem nome. Volta quando for alguém.",
                                "I don't waste time on nameless brats. Come back when you're somebody."),
    "part.mural_ryu_naniwa": ("Mural: Dragão de Naniwa (exclusivo)", "Mural: Naniwa Dragon (exclusive)"),
    "part.rearpaint_ryu_naniwa": ("Traseira: Dragão de Naniwa (exclusiva)", "Rear: Naniwa Dragon (exclusive)"),
    "part.mural_ryu_t337": ("Mural: Dragão de Daigo e Determinação (exclusivo)", "Mural: Daigo's Dragon and Resolve (exclusive)"),
    "part.rearpaint_ryu_t337": ("Traseira: Olho do Dragão de Daigo (exclusiva)", "Rear: Daigo's Dragon Eye (exclusive)"),
    "part.roofpaint_ryu_t337": ("Teto: Dragão de Daigo e a Força (exclusivo)", "Roof: Daigo's Dragon and Strength (exclusive)"),
    "campaign.stage_locked_all": ("Vença as fases 1 a 10", "Beat stages 1 to 10"),
    "campaign.stage_locked_prev": ("Vença a fase %d", "Beat stage %d"),
}


def _dlg(stage_id, part, lines):
    items = []
    for i, (who, expr, voice, pt, en) in enumerate(lines):
        key = "camp.%s.%s.%d" % (stage_id, part, i + 1)
        TEXTS[key] = (pt, en)
        items.append('{\n"expr": "%s",\n"key": "%s",\n"voice": "%s",\n"who": "%s"\n}' % (expr, key, voice, who))
    return "Array[Dictionary]([%s])" % ", ".join(items)


def _requires(s):
    req = GATE_ALL.get(s["id"], [])
    return "PackedStringArray(%s)" % ", ".join('"%s"' % r for r in req)


def stage_tres(s):
    return f'''[gd_resource type="Resource" script_class="CampaignStageDef" format=3]

[ext_resource type="Script" path="res://scripts/data/campaign_stage_def.gd" id="1_st"]

[resource]
script = ExtResource("1_st")
id = &"{s["id"]}"
number = {s["number"]}
boss = {"true" if s.get("boss") else "false"}
route_id = &"{s["route"]}"
rival_id = &"{CHARACTER_RIVAL[s["character"]]}"
time_of_day = &"{s["time"]}"
fame_required = {s["fame"]}
reward_money = {s["money"]}
reward_fame = {s["fame_rw"]}
reward_part = "{s["part"]}"
from_city = "{s["from"]}"
to_city = "{s["to"]}"
intro = {_dlg(s["id"], "intro", s["intro"])}
reaction_win = {_dlg(s["id"], "react_win", s["react_win"])}
outro_win = {_dlg(s["id"], "win", s["win"])}
reaction_lose = {_dlg(s["id"], "react_lose", s["react_lose"])}
outro_lose = {_dlg(s["id"], "lose", s["lose"])}
legacy_route = &"{s["legacy"]}"
requires = {_requires(s)}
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


def _drop_old():
    """T-380: tira as etapas antigas (ch1_boss_*) e os textos delas (sem reformatar o JSON)."""
    for sid in OLD_STAGE_FILES:
        p = os.path.join(OUT, sid + ".tres")
        if os.path.exists(p):
            os.remove(p)
            print("T313_DATA removida (backup em docs/backup_campanha_2026-11):", os.path.relpath(p, ROOT))
    for lang in ("pt-BR", "en"):
        path = os.path.join(ROOT, "game", "data", "i18n", lang + ".json")
        with open(path, encoding="utf-8", newline="") as f:
            lines = f.read().split(chr(10))
        keep = [l for l in lines if not any(l.strip().startswith('"%s' % pre) for pre in OLD_KEY_PREFIXES)]
        for i in range(len(keep) - 1, 0, -1):          # a última chave antes do "}" não pode terminar em vírgula
            if keep[i].strip() == "}":
                j = i - 1
                while j > 0 and keep[j].strip() == "":
                    j -= 1
                keep[j] = keep[j].rstrip().rstrip(",")
                break
        text = chr(10).join(keep)
        json.loads(text)
        if len(keep) != len(lines):
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(text)
            print("T313_DATA %s: %d textos antigos removidos" % (lang, len(lines) - len(keep)))


def main():
    os.makedirs(OUT, exist_ok=True)
    _drop_old()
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


# ---------------------------------------------------------------- T-380: docs/CAMPANHA_HISTORIA.md (gerado, não editar à mão)

CHAR_INFO = {  # personagem: (nome, título, caminhão, modelo, voz)
    "daigo_tanaka": ("Daigo Tanaka", "O Homem de Naniwa", "Naniwa Tatsu-maru", "base", "aniki_m40"),
    "reika_nakamura": ("Reika Nakamura", "A Rainha Rosa do Viaduto", "Kurobara-maru", "base", "yankii_f22"),
    "takeshi_mori": ("Takeshi Mori", "O Dragão de Aço", "Tetsuryū-maru", "dump", "oyaji_m60"),
    "ren_kurogane": ("Ren Kurogane", "A Lua Cromada", "Gekkō-maru", "tanker", "kozo_m19"),
    "miyuki_kanzaki": ("Miyuki Kanzaki", "A Gueixa de Ouro", "Sakura-maru", "pinkbox", "reigi_f32"),
    "renji_kuroda": ("Renji Kuroda", "O Presidente", "Shachō-maru", "alubox", "leader_m35"),
    "daichi_shirogane": ("Daichi Shirogane", "O Oyabun", "Shirogane-maru", "longo", "boss_m50"),
}
ROUTE_PT = {"kanto_3_mountain": "Serra de Hakone", "kanto_2_viaduct": "Viaduto de Tóquio", "kanto_1_coast": "Costa de Shōnan"}
CLIMATE_PT = {"night": "noite", "dusk": "entardecer", "day": "dia", "night_rain": "noite com chuva", "day_rain": "dia com chuva",
              "dusk_rain": "entardecer com chuva"}
EXPR_PT = {"taunt": "debochando/ganhou", "angry": "bravo", "confident": "sério", "talk": "falando", "win": "venceu", "lose": "perdeu"}
PARTS = [("intro", "Antes da corrida (tela da Campanha)"), ("react_win", "Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)"),
         ("win", "Depois de ganhar (volta à Campanha: a história continua)"), ("react_lose", "Ao PERDER, na tela de resultado"),
         ("lose", "Depois de perder")]


def write_story_doc():
    L = ["# A história da Campanha: a Dinastia Cromada (capítulo 1, Kantō, 12 fases)", "",
         "Gerado por `python -I tools/gen_t313_campaign.py` a partir de **`tools/campaign_story_t380.py`** (a fonte das falas; T-380 "
         "trocou os nomes dos chefes e montou as 12 fases). Não edite este arquivo à mão.", "",
         "## Enredo", "",
         "Sete reis dominam sete trechos da estrada de Kantō: a **Dinastia Cromada**. O mecânico **Oyassan** (o da garagem) foi um dos "
         "Sete e saiu quando **Daichi Shirogane**, o Oyabun, transformou a família em negócio. O jogador, aprendiz do Oyassan, derruba os "
         "cinco primeiros reis (fases 1 a 5), enfrenta a revanche de cada um com o caminhão mais forte (fases 6 a 10) e só então chega aos "
         "dois do topo: **Renji Kuroda** (fase 11) e **Daichi Shirogane** (fase 12). As fases 11 e 12 só abrem com as fases 1 a 10 vencidas.", "",
         "O protagonista é **escolhido pelo jogador**: **Kaito** (ele) ou **Aiko** (ela). As falas dele(a) não usam palavras de gênero.", "",
         "| # | Chefe | Título | Trecho / hora | Nível do caminhão | Caminhão | Voz | Fama exigida | Prêmio |",
         "|---|---|---|---|---|---|---|---|---|"]
    for s in STAGES:
        name, title, truck, body, voice = CHAR_INFO[s["character"]]
        clim = CLIMATE_PT[s["climate"] or s["time"]]
        lv = "único (final)" if s["number"] >= 11 else str(s["level"])
        L.append("| %d | %s | %s | %s, %s | %s | %s (%s) | %s | %d | ¥%s + %d Fama |" % (
            s["number"], name, title, ROUTE_PT[s["route"]], clim, lv, truck, body, voice, s["fame"],
            "{:,}".format(s["money"]).replace(",", "."), s["fame_rw"]))
    L += ["", "Fama exigida e prêmios são **proposta** (docs/BALANCEAMENTO.md); as fases 6 a 10 são novas (T-380).", ""]
    for s in STAGES:
        name, title = CHAR_INFO[s["character"]][:2]
        L.append("## %d. %s: %s" % (s["number"], STAGE_NAMES[s["id"]][0], name))
        L.append("")
        for part, head in PARTS:
            L.append("**%s**" % head)
            L.append("")
            for who, expr, voice, pt, _en in s[part]:
                tag = ("chefe, rosto " + EXPR_PT.get(expr, expr)) if who == "rival" else ("VOCÊ (protagonista), rosto " + EXPR_PT.get(expr, expr))
                if voice:
                    tag += " · voz " + voice
                L.append("- *%s:* %s" % (tag, pt))
            L.append("")
    path = os.path.join(ROOT, "docs", "CAMPANHA_HISTORIA.md")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(L))
    print("T313_DATA", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    write_story_doc()
