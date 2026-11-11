#!/usr/bin/env python
"""T-370: o REGISTRO DE PERSONAGENS (game/data/characters/<id>.tres) e as FASES (game/data/stages/<id>.tres).

Uso (raiz do projeto, só biblioteca padrão):  python -I tools/gen_t370_data.py
- Personagens: regrava sempre (esta tabela é a fonte).
- Fases: cria as que faltam. Numa fase que já existe SÓ troca a linha `music` (lida de tools/musicas.csv): o personagem, o nível do rival,
  a calibração e o resto que o Marco mexeu no editor continuam. A duração NÃO se digita: é lida do arquivo de áudio pelo jogo.
- As 7 fases são as 7 etapas da Campanha (mesmo id), ver tools/campaign_story_t369.py.
"""
import csv
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from campaign_story_t369 import STAGES  # noqa: E402

CHARS_DIR = os.path.join(ROOT, "game", "data", "characters")
STAGES_DIR = os.path.join(ROOT, "game", "data", "stages")
PORT = "res://assets/ui/portraits/"
MUSIC = "res://assets/audio/music/"

# id, nome, kanji (só no mundo), papel, modelo, retrato, voz (VoiceDef; "" = a escolher), rival, notas
CHARACTERS = [
    ("ryu", "Ryū", "龍", "boss", "", PORT + "rival1.png", "aniki_m40", "boss_kanto", "Chefe 1. Retrato = foto do 3D (T-301)."),
    ("reika", "Reika", "麗華", "boss", "", PORT + "boss_punk_goth.png", "yankii_f22", "boss_punk", "Chefe 2 (punk)."),
    ("gen", "Gen", "源", "boss", "", PORT + "boss_veteran.png", "oyaji_m60", "boss_veteran", "Chefe 3 (veterano)."),
    ("yuma", "Yuma", "月真", "boss", "", PORT + "boss_night_drift.png", "kozo_m19", "boss_drift", "Chefe 4 (jovem da madrugada)."),
    ("kikuno", "Kikuno", "菊乃", "boss", "", PORT + "boss_kimono.png", "reigi_f32", "boss_geisha", "Chefe 5 (gueixa)."),
    ("todo", "Tōdō", "藤堂", "boss", "", PORT + "boss_suit.png", "leader_m35", "boss_suit", "Chefe 6 (terno)."),
    ("shishido", "Shishido", "宍戸", "boss", "", PORT + "boss_yakuza.png", "boss_m50", "boss_oyabun", "Chefe 7 (Yakuza, o último)."),
    ("trovao_rosa", "Trovão Rosa", "桜", "rival", "", "", "anego_f30", "rival_coast", "Rival comum (fretes e corrida rápida)."),
    ("dragao_aco", "Dragão de Aço", "鉄竜", "rival", "", "", "yankii_m35", "rival_urban", "Rival comum (fretes e corrida rápida)."),
    ("lua_cromada", "Lua Cromada", "月光", "rival", "", "", "reigi_m30", "rival_mountain", "Rival comum (fretes e corrida rápida)."),
    ("oyassan", "Oyassan", "親父さん", "mentor", "res://assets/characters/oyassan/oyassan.glb", PORT + "mechanic.png", "", "",
     "Mecânico da garagem. 3D animado (15 clipes). Voz a escolher (docs/AUDIO_MECANICO.md)."),
    ("kaito", "Kaito", "海斗", "protagonist", "", PORT + "male_protagonist.png", "", "", "Protagonista (escolha do jogador). Voz a escolher."),
    ("aiko", "Aiko", "愛子", "protagonist", "", PORT + "female_protagonist.png", "", "", "Protagonista (escolha do jogador). Voz a escolher."),
]
RIVAL_TO_CHAR = {c[7]: c[0] for c in CHARACTERS if c[7]}

STAGE_KANJI = {"ch1_boss_ryu": "箱根の夜", "ch1_boss_punk": "首都高の夜", "ch1_boss_veteran": "湘南の昼", "ch1_boss_drift": "峠の下り",
               "ch1_boss_geisha": "湘南の夕暮れ", "ch1_boss_suit": "都心高架", "ch1_boss_oyabun": "箱根の頂"}


def char_tres(c):
    cid, name, kanji, role, model, portrait, voice, rival, notes = c
    tri = 16511 if model else 0
    anims = '"comer", "mapa", "acenar"' if model else ""
    return f'''[gd_resource type="Resource" script_class="CharacterDef" format=3]

[ext_resource type="Script" path="res://scripts/data/character_def.gd" id="1_cd"]

[resource]
script = ExtResource("1_cd")
id = &"{cid}"
display_name = "{name}"
kanji = "{kanji}"
role = &"{role}"
model = "{model}"
portrait = "{portrait}"
voice_id = "{voice}"
extra_anims = PackedStringArray({anims})
scale = 1.0
offset = Vector3(0, 0, 0)
tri_budget = {tri}
rival_id = "{rival}"
notes = "{notes}"
'''


def stage_tres(s, music):
    sid = s["id"]
    cid = RIVAL_TO_CHAR.get(s["rival"], "")
    boss = "true" if s.get("boss") else "false"
    return f'''[gd_resource type="Resource" script_class="StageDef" format=3]

[ext_resource type="Script" path="res://scripts/data/stage_def.gd" id="1_sd"]

[resource]
script = ExtResource("1_sd")
id = &"{sid}"
name_key = "camp.{sid}.name"
kanji = "{STAGE_KANJI[sid]}"
chapter = 1
order = {s["number"]}
route_id = &"{s["route"]}"
time_of_day = &"{s["time"]}"
climate = ""
music = "{music}"
margin_s = 12.0
time_limit_mult = 1.25
character_id = "{cid}"
boss = {boss}
rival_level = 0
cargo = ""
extra_length_m = 0.0
calibrated_duration = 0.0
calibrated_time_s = 0.0
calibrated_length_m = 0.0
'''


def read_csv():
    path = os.path.join(HERE, "musicas.csv")
    out = {}
    with open(path, encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            sid = (row.get("stage_id") or "").strip()
            fn = (row.get("file") or "").strip()
            if sid and not sid.startswith("#"):
                out[sid] = fn if fn.startswith("res://") else MUSIC + fn
    return out


def main():
    os.makedirs(CHARS_DIR, exist_ok=True)
    os.makedirs(STAGES_DIR, exist_ok=True)
    for c in CHARACTERS:
        with open(os.path.join(CHARS_DIR, c[0] + ".tres"), "w", encoding="utf-8", newline="\n") as f:
            f.write(char_tres(c))
        print("T370_PERSONAGEM", c[0])
    music = read_csv()
    for s in STAGES:
        p = os.path.join(STAGES_DIR, s["id"] + ".tres")
        m = music.get(s["id"], "")
        if os.path.exists(p):
            text = open(p, encoding="utf-8").read()
            new = re.sub(r'^music = ".*"$', 'music = "%s"' % m, text, flags=re.M)
            if new != text:
                open(p, "w", encoding="utf-8", newline="\n").write(new)
                print("T370_FASE música trocada:", s["id"], "->", m)
            else:
                print("T370_FASE sem mudança:", s["id"])
        else:
            with open(p, "w", encoding="utf-8", newline="\n") as f:
                f.write(stage_tres(s, m))
            print("T370_FASE criada:", s["id"], m)


if __name__ == "__main__":
    main()
