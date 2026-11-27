#!/usr/bin/env python
"""T-370 / T-380: o REGISTRO DE PERSONAGENS (game/data/characters/<id>.tres) e as FASES (game/data/stages/<id>.tres).

Uso (raiz do projeto, só biblioteca padrão):  python -I tools/gen_t370_data.py
- Personagens: T-513: só cria os que faltam; `--characters` regrava todos desta tabela (CUIDADO: a tabela está mais velha
  que os .tres: retratos T-420 e vozes T-483 foram mudados direto neles). T-380: chefes renomeados (ids novos; os antigos ficam em
  game/scripts/data/id_aliases.gd para o save antigo continuar carregando) e os arquivos antigos saem.
- Fases: as 12 da Campanha oficial (tools/campaign_story_t380.py). Cria as que faltam. Numa fase que já existe SÓ troca as linhas
  da música (`music`, `music_title`, `music_source`, `music_provisional`, `music_note`, lidas de tools/musicas.csv): o personagem,
  o nível do rival, a calibração e o resto que o Marco mexeu no editor continuam. A duração NÃO se digita: o jogo lê do arquivo.
"""
import csv
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from campaign_story_t380 import STAGES, STAGE_KANJI, MUSIC, MUSIC_NOTES  # noqa: E402

CHARS_DIR = os.path.join(ROOT, "game", "data", "characters")
STAGES_DIR = os.path.join(ROOT, "game", "data", "stages")
PORT = "res://assets/ui/portraits/"
MUSIC_DIR = "res://assets/audio/music/"
CSV_PATH = os.path.join(HERE, "musicas.csv")

# id, nome, apelido (pasta de docs/Personagens), kanji (só no mundo; chefes = PROPOSTA pendente de nativo), papel, modelo,
# retrato, voz (VoiceDef; "" = a escolher), rival, notas
CHARACTERS = [
    ("daigo_tanaka", "Daigo Tanaka", "Primeiro Chefe", "田中大悟", "boss", "", PORT + "rival1.png", "aniki_m40", "boss_kanto_02",
     "Chefe das fases 1 e 6. Retrato = foto do 3D (T-301); docs/Personagens tem chefe1.png sem as expressões."),
    ("reika_nakamura", "Reika Nakamura", "Gótica", "中村麗華", "boss", "", PORT + "boss_punk_goth.png", "yankii_f22", "boss_punk",
     "Chefe das fases 2 e 8."),
    ("takeshi_mori", "Takeshi Mori", "Gordinho", "森武", "boss", "", PORT + "boss_veteran.png", "oyaji_m60", "boss_veteran",
     "Chefe das fases 3 e 7 (veterano)."),
    ("ren_kurogane", "Ren Kurogane", "Jovem", "黒鉄蓮", "boss", "", PORT + "boss_night_drift.png", "kozo_m19", "boss_drift",
     "Chefe das fases 4 e 9 (jovem da madrugada)."),
    ("miyuki_kanzaki", "Miyuki Kanzaki", "Gueixa", "神崎美雪", "boss", "", PORT + "boss_kimono.png", "reigi_f32", "boss_geisha",
     "Chefe das fases 5 e 10. Apelido \\\"Gueixa\\\" confirmado pelo Marco em 2026-11-13 (a pasta em docs/Personagens ainda se chama \\\"Queixa\\\")."),
    ("renji_kuroda", "Renji Kuroda", "Homem de terno", "黒田蓮司", "boss", "", PORT + "boss_suit.png", "leader_m35", "boss_suit",
     "Último chefe (fase 11), nível único."),
    ("daichi_shirogane", "Daichi Shirogane", "Yakuza", "白銀大地", "boss", "", PORT + "boss_yakuza.png", "boss_m50", "boss_oyabun",
     "Último chefe (fase 12), nível único: o Oyabun."),
    ("trovao_rosa", "Trovão Rosa", "", "桜", "rival", "", "", "anego_f30", "rival_coast", "Rival comum (fretes e corrida rápida)."),
    ("dragao_aco", "Dragão de Aço", "", "鉄竜", "rival", "", "", "yankii_m35", "rival_urban", "Rival comum (fretes e corrida rápida)."),
    ("lua_cromada", "Lua Cromada", "", "月光", "rival", "", "", "reigi_m30", "rival_mountain", "Rival comum (fretes e corrida rápida)."),
    ("oyassan", "Oyassan", "Mecânico", "親父さん", "mentor", "res://assets/characters/oyassan/oyassan.glb", PORT + "mechanic.png", "", "",
     "Mecânico da garagem. 3D animado (15 clipes). Voz a escolher (docs/AUDIO_MECANICO.md)."),
    ("kaito", "Kaito", "", "海斗", "protagonist", "", PORT + "male_protagonist.png", "", "", "Protagonista (escolha do jogador). Voz a escolher."),
    ("aiko", "Aiko", "", "愛子", "protagonist", "", PORT + "female_protagonist.png", "", "", "Protagonista (escolha do jogador). Voz a escolher."),
]
SINGLE_FRAME = ["renji_kuroda", "daichi_shirogane"]   # T-479: chefes de nível único (só frame_n2)
OLD_CHARACTER_FILES = ["ryu", "reika", "gen", "yuma", "kikuno", "todo", "shishido"]   # T-380: viraram os ids novos
OLD_STAGE_FILES = ["ch1_boss_ryu", "ch1_boss_punk", "ch1_boss_veteran", "ch1_boss_drift", "ch1_boss_geisha", "ch1_boss_suit",
                   "ch1_boss_oyabun"]
CSV_FIELDS = ["fase", "pasta_origem", "arquivo_original", "arquivo_final", "duracao_s", "provisoria"]


def char_tres(c):
    cid, name, nick, kanji, role, model, portrait, voice, rival, notes = c
    tri = 16511 if model else 0
    anims = '"comer", "mapa", "acenar"' if model else ""
    # T-479: molduras dos chefes (BossFrames); Renji e Daichi só têm a N2 (nível único).
    frames = ""
    if role == "boss":
        fdir = "res://assets/ui/boss_frames/"
        if cid not in SINGLE_FRAME:
            frames += f'frame_n1 = "{fdir}{cid}_n1"\n'
        frames += f'frame_n2 = "{fdir}{cid}_n2"\n'
    return f'''[gd_resource type="Resource" script_class="CharacterDef" format=3]

[ext_resource type="Script" path="res://scripts/data/character_def.gd" id="1_cd"]

[resource]
script = ExtResource("1_cd")
id = &"{cid}"
display_name = "{name}"
nickname = "{nick}"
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
{frames}'''


def _q(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def music_lines(sid, row):
    folder, original, final, title, prov = MUSIC[sid]
    music = MUSIC_DIR + (row.get("arquivo_final") or final)
    prov = (row.get("provisoria", "") or ("sim" if prov else "")).strip().lower() in ("sim", "1", "true", "yes")
    src = "docs/Personagens/%s/%s" % (row.get("pasta_origem") or folder, row.get("arquivo_original") or original)
    return {
        "music": music,
        "music_title": title,
        "music_source": src,
        "music_provisional": "true" if prov else "false",
        "music_note": MUSIC_NOTES.get(sid, ""),
    }


def stage_tres(s, ml):
    sid = s["id"]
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
climate = "{s["climate"]}"
music = "{ml["music"]}"
music_title = "{_q(ml["music_title"])}"
music_source = "{_q(ml["music_source"])}"
music_provisional = {ml["music_provisional"]}
music_note = "{_q(ml["music_note"])}"
margin_s = 5.0
time_limit_mult = 1.25
character_id = "{s["character"]}"
boss = {"true" if s.get("boss") else "false"}
rival_level = {s["level"]}
cargo = ""
extra_length_m = 0.0
calibrated_duration = 0.0
calibrated_time_s = 0.0
calibrated_length_m = 0.0
'''


def read_csv():
    """tools/musicas.csv (fase, pasta_origem, arquivo_original, arquivo_final, duracao_s, provisoria). Se não existir, nasce da
    tabela MUSIC (a duração fica vazia até o Godot ler o arquivo: tools_dev/calibrar_pista.gd preenche)."""
    out = {}
    if os.path.exists(CSV_PATH):
        with open(CSV_PATH, encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f))
        if rows and "fase" in rows[0]:
            for row in rows:
                sid = (row.get("fase") or "").strip()
                if sid and not sid.startswith("#"):
                    out[sid] = row
    if not out:
        for sid, (folder, original, final, _title, prov) in MUSIC.items():
            out[sid] = {"fase": sid, "pasta_origem": folder, "arquivo_original": original, "arquivo_final": final, "duracao_s": "",
                        "provisoria": "sim" if prov else ""}
        with open(CSV_PATH, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=CSV_FIELDS, lineterminator="\n")
            w.writeheader()
            for sid in sorted(out):
                w.writerow(out[sid])
        print("T370_CSV criado:", os.path.relpath(CSV_PATH, ROOT))
    return out


def main():
    os.makedirs(CHARS_DIR, exist_ok=True)
    os.makedirs(STAGES_DIR, exist_ok=True)
    import sys
    for c in CHARACTERS:
        # T-513: só cria o que falta (ou com --characters). Retratos e vozes mudaram depois nos .tres (T-420, T-483...) e
        # esta tabela ficou velha: regravar sempre desfazia isso a cada "recalibrar tudo".
        cp = os.path.join(CHARS_DIR, c[0] + ".tres")
        if os.path.exists(cp) and "--characters" not in sys.argv:
            continue
        with open(cp, "w", encoding="utf-8", newline="\n") as f:
            f.write(char_tres(c))
        print("T370_PERSONAGEM", c[0])
    for old in OLD_CHARACTER_FILES:
        p = os.path.join(CHARS_DIR, old + ".tres")
        if os.path.exists(p):
            os.remove(p)
            print("T370_PERSONAGEM removido (id antigo, alias em id_aliases.gd):", old)
    for old in OLD_STAGE_FILES:
        p = os.path.join(STAGES_DIR, old + ".tres")
        if os.path.exists(p):
            os.remove(p)
            print("T370_FASE removida (etapa antiga, backup em docs/backup_campanha_2026-11):", old)
    rows = read_csv()
    for s in STAGES:
        sid = s["id"]
        p = os.path.join(STAGES_DIR, sid + ".tres")
        ml = music_lines(sid, rows.get(sid, {}))
        if os.path.exists(p):
            text = open(p, encoding="utf-8").read()
            new = text
            for k, v in ml.items():
                val = v if k == "music_provisional" else '"%s"' % _q(v)
                if re.search(r"^%s = .*$" % k, new, flags=re.M):
                    new = re.sub(r"^%s = .*$" % k, lambda _m: "%s = %s" % (k, val), new, flags=re.M)
                else:
                    new = new.replace("\nmargin_s", "\n%s = %s\nmargin_s" % (k, val), 1)
            if new != text:
                open(p, "w", encoding="utf-8", newline="\n").write(new)
                print("T370_FASE música atualizada:", sid, "->", ml["music"])
            else:
                print("T370_FASE sem mudança:", sid)
        else:
            with open(p, "w", encoding="utf-8", newline="\n") as f:
                f.write(stage_tres(s, ml))
            print("T370_FASE criada:", sid, ml["music"])


if __name__ == "__main__":
    main()
