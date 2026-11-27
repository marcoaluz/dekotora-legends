# -*- coding: utf-8 -*-
"""T-513: FONTE das 10 rotas de frete (uma por música de docs/Fretes/).

Uso (raiz do projeto):  PYTHONIOENCODING=utf-8 python -I tools/gen_t513_fretes.py
Faz três coisas (todas repetíveis):
  1. tools/musicas.csv: linhas r01..r10 (rota, pasta de origem, arquivo original, arquivo final; duracao_s fica como está:
     quem escreve é o Godot, lendo o .ogg, em tools_dev/calibrar_pista.gd);
  2. game/data/freight_routes/rNN.tres (FreightRouteDef): cria as que faltam. Numa rota que JÁ existe só troca as linhas
     da música (music, music_title, music_source): trecho, hora, clima e trânsito são do Modo Criador depois de criadas;
  3. textos pt-BR / en dos nomes (froute.rNN.name) pelo tools/i18n_add.py.
Depois: converter (Blender) + calibrar = bash tools/recalibrar_tudo.sh.

Regras da escolha (T-513): nenhuma rota repete a combinação trecho + hora + clima de uma fase de chefe; chuva em 2 rotas;
sem chuva os chefes deixam livres só costa à noite, viaduto de dia e montanha de dia, por isso o TRÂNSITO (leve, normal,
pesado) separa as rotas do mesmo trecho e hora (docs/DECISOES.md, T-513).
T-518 (Marco liberou o AMANHECER, "dawn", só nas rotas de frete): r01, r05 e r08 de amanhecer, r10 dia com chuva. Só a costa
à noite repete (r02 x r04, trânsito normal x pesado): os chefes deixam só 3 combinações livres na costa (noite, noite com
chuva, amanhecer) para 4 rotas, e "Noite de Atami" pede a noite.
"""
import csv
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
CSV_PATH = os.path.join(HERE, "musicas.csv")
OUT_DIR = os.path.join(ROOT, "game", "data", "freight_routes")
CSV_FIELDS = ["fase", "pasta_origem", "arquivo_original", "arquivo_final", "duracao_s", "provisoria"]
MUSIC_RES = "res://assets/audio/music/frete/"
SRC_FOLDER = "Fretes"                         # docs/Fretes/ (cópia dos .mp3 do Marco, fora do jogo)

# Nomes sem "Shōnan" e "Hakone": esses já são das fases dos chefes (Costa de Shōnan, Serra de Hakone).
# id, trecho, hora, clima ("" = seco), trânsito (0 leve, 1 normal, 2 pesado), kanji (só mundo), nome pt, nome en,
# arquivo original (docs/Fretes/), título original
ROUTES = [
    ("r01", "kanto_1_coast", "dawn", "", 0, "茅ヶ崎海岸", "Praia de Chigasaki", "Chigasaki Beach",
     "1 - 夢桜 — Yumezakura.mp3", "夢桜 — Yumezakura"),
    ("r02", "kanto_1_coast", "night", "", 1, "小田原港", "Porto de Odawara", "Odawara Harbor",
     "4 - 涙の港 — Namida no Minato.mp3", "涙の港 — Namida no Minato"),
    ("r03", "kanto_1_coast", "night", "night_rain", 0, "真鶴岬", "Cabo de Manazuru", "Cape Manazuru",
     "3 - 最後の灯 — Saigo no Akari.mp3", "最後の灯 — Saigo no Akari"),
    ("r04", "kanto_1_coast", "night", "", 2, "熱海", "Noite de Atami", "Atami Night",
     "5 - 男の背中 — Otoko no Senaka.mp3", "男の背中 — Otoko no Senaka"),
    ("r05", "kanto_2_viaduct", "dawn", "", 1, "東京湾", "Baía de Tóquio", "Tokyo Bay",
     "2 - 明日へ咲く花 — Ashita e Saku Hana.mp3", "明日へ咲く花 — Ashita e Saku Hana"),
    ("r06", "kanto_2_viaduct", "day", "", 2, "首都高環状線", "Anel do Shutokō", "Shutokō Loop",
     "6 - 突き抜けろ (Tsukinukero).mp3", "突き抜けろ (Tsukinukero)"),
    ("r07", "kanto_2_viaduct", "dusk", "dusk_rain", 1, "品川", "Pontes de Shinagawa", "Shinagawa Bridges",
     "8 - 青春の残響 (Seishun no Zankyō).mp3", "青春の残響 (Seishun no Zankyō)"),
    ("r08", "kanto_3_mountain", "dawn", "", 0, "富士五湖", "Lagos do Fuji", "Fuji Lakes",
     "9 - 風の行方 — Kaze no Yukue.mp3", "風の行方 — Kaze no Yukue"),
    ("r09", "kanto_3_mountain", "day", "", 1, "富士宮", "Estrada de Fujinomiya", "Fujinomiya Road",
     "7 - 蒼炎 — Sōen.mp3", "蒼炎 — Sōen"),
    ("r10", "kanto_3_mountain", "day", "day_rain", 2, "御殿場", "Subida de Gotemba", "Gotemba Climb",
     "10 - 鬼神の宴 — Kishin no Utage.mp3", "鬼神の宴 — Kishin no Utage"),
]


def _q(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def final_name(rid):
    return "frete_%02d.ogg" % int(rid[1:])


def music_lines(r):
    return {
        "music": MUSIC_RES + final_name(r[0]),
        "music_title": r[9],
        "music_source": "docs/%s/%s" % (SRC_FOLDER, r[8]),
    }


def route_tres(r):
    ml = music_lines(r)
    return f'''[gd_resource type="Resource" script_class="FreightRouteDef" format=3]

[ext_resource type="Script" path="res://scripts/data/freight_route_def.gd" id="1_fr"]

[resource]
script = ExtResource("1_fr")
traffic = {r[4]}
deadline_mult = 1.2
id = &"{r[0]}"
name_key = "froute.{r[0]}.name"
kanji = "{r[5]}"
order = {int(r[0][1:])}
route_id = &"{r[1]}"
time_of_day = &"{r[2]}"
climate = "{r[3]}"
music = "{ml["music"]}"
music_title = "{_q(ml["music_title"])}"
music_source = "{_q(ml["music_source"])}"
margin_s = 2.0
'''


def write_csv():
    rows = []
    if os.path.exists(CSV_PATH):
        with open(CSV_PATH, encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f))
    by_id = {(row.get("fase") or "").strip(): row for row in rows}
    for r in ROUTES:
        old = by_id.get(r[0], {})
        new = {"fase": r[0], "pasta_origem": SRC_FOLDER, "arquivo_original": r[8], "arquivo_final": "frete/" + final_name(r[0]),
               "duracao_s": old.get("duracao_s", ""), "provisoria": old.get("provisoria", "")}
        if r[0] in by_id:
            by_id[r[0]].update(new)
        else:
            rows.append(new)
            by_id[r[0]] = new
    with open(CSV_PATH, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=CSV_FIELDS, lineterminator="\n")
        w.writeheader()
        for row in rows:
            w.writerow({k: row.get(k, "") for k in CSV_FIELDS})
    print("T513_CSV", os.path.relpath(CSV_PATH, ROOT), len(rows), "linhas")


def write_routes():
    os.makedirs(OUT_DIR, exist_ok=True)
    for r in ROUTES:
        p = os.path.join(OUT_DIR, r[0] + ".tres")
        if not os.path.exists(p):
            with open(p, "w", encoding="utf-8", newline="\n") as f:
                f.write(route_tres(r))
            print("T513_ROTA criada:", r[0], r[1], r[3] or r[2], "trânsito", r[4])
            continue
        text = open(p, encoding="utf-8").read()
        new = text
        for k, v in music_lines(r).items():
            val = '"%s"' % _q(v)
            if re.search(r"^%s = .*$" % k, new, flags=re.M):
                new = re.sub(r"^%s = .*$" % k, lambda _m: "%s = %s" % (k, val), new, flags=re.M)
            else:
                new = new.rstrip("\n") + "\n%s = %s\n" % (k, val)
        if new != text:
            open(p, "w", encoding="utf-8", newline="\n").write(new)
            print("T513_ROTA música atualizada:", r[0])
        else:
            print("T513_ROTA sem mudança:", r[0])


def write_texts():
    for lang, col, after in (("pt-BR", 6, "route.kanto_3_mountain"), ("en", 7, "route.kanto_3_mountain")):
        keys = {"froute.%s.name" % r[0]: r[col] for r in ROUTES}
        fd, tmp = tempfile.mkstemp(suffix=".json")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(keys, f, ensure_ascii=False)
        subprocess.run([sys.executable, "-I", os.path.join(HERE, "i18n_add.py"), after, tmp, "--lang", lang], check=True)
        os.remove(tmp)
    print("T513_TEXTOS ok")


def main():
    write_csv()
    write_routes()
    if "--no-texts" not in sys.argv:
        write_texts()


if __name__ == "__main__":
    main()
