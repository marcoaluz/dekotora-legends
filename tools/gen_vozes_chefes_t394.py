#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""T-394: a voz de cada chefe (a voz REAL que o Marco criou no ElevenLabs) e as falas novas dele.

Grava, para os 7 chefes:
  game/data/voices/chefe_0N/voz.tres     nome no ElevenLabs, amostra, descrição curta, números medidos, quem usa
  game/data/voices/chefe_0N/falas.tres   as falas novas (tools/falas_chefes_t394.py): japonês, romaji, pt, en,
                                         gatilho, intensidade, texto para colar e arquivo esperado
  game/data/characters/<chefe>.tres      voice_id = chefe_0N (só essa linha muda)
  game/data/rivals/boss_*/rival.tres     voice = chefe_0N (só essa linha; boss_kanto_02 fica de fora: alteração do Marco)
  docs/audio_falas_chefes_t394.csv       id, voz, texto, gatilho, arquivo (uma linha por fala)
PRESERVA o que o importador grava (status "pronta" e audio_durations): rodar de novo não apaga nada.
A descrição de cada voz vem das amostras medidas por tools/analisar_amostras_vozes_t394.py (tools/amostras_vozes_t394.json).

Uso (raiz do projeto):  python -I tools/gen_vozes_chefes_t394.py [--sem-ligar]
Depois: godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd   (docs/AUDIO_VOZES.md e REVISAO_JAPONES.md)
"""
import csv
import json
import math
import os
import re
import sys
import unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_voice_data_t276 as base  # noqa: E402  (PROFILES, POLITE, q, psa, write)
import falas_chefes_t394 as falas  # noqa: E402

ROOT = os.path.dirname(HERE)
GAME = os.path.join(ROOT, "game")
MEASURED = os.path.join(HERE, "amostras_vozes_t394.json")
CSV_OUT = os.path.join(ROOT, "docs", "audio_falas_chefes_t394.csv")
# Rival que NÃO é tocado aqui (alteração do Marco em andamento): fica listado no relatório como pendência.
PROTECTED_RIVALS = {"boss_kanto_02"}

# voz, personagem, rival, pasta em docs/Personagens, nome no ElevenLabs (= arquivo sem .mp3), gênero, idade aparente,
# faixa, arquétipo, dialeto, energia, fx_pitch, fx_speed, falante (chatty), provocação padrão,
# descrição curta (pt), descrição (pt), descrição (en), direção geral (pt)
VOICES = [
    ("chefe_01", "daigo_tanaka", "boss_kanto_02", "Daigo Tanaka - Primeiro Chefe", "Homem_Jovem_adulto_ch1", "m", 28, "adult",
     "durona", "kansai", "alta", 0.96, 1.0, 1.1, "taunt_1",
     "Homem jovem-adulto, voz alta e clara, rápida e cheia de energia, melodia larga (grita e ri do peito).",
     "Homem japonês jovem-adulto (uns 28 anos), voz mais aguda que a média masculina, clara e projetada, fala rápida e "
     "expressiva, sobe e desce muito; no jogo fala kansai-ben (dialeto de Osaka) de quem desceu de Naniwa.",
     "Young adult Japanese man (about 28), higher than average male pitch, clear projecting voice, fast and very "
     "expressive delivery; speaks Kansai-ben in the game.",
     "kansai-ben rápido e orgulhoso (-ya, -nen, -de, -hen), grita do peito, ri alto; pitch do jogo 4% abaixo para não "
     "ficar igual ao Ren"),
    ("chefe_02", "reika_nakamura", "boss_punk", "Reika Nakamura - Gotica", "Mulher_jovem_animada", "f", 22, "young",
     "yankii", "padrao", "alta", 1.0, 1.0, 1.2, "taunt_1",
     "Mulher jovem, voz aguda e animada, ritmo médio, teatral.",
     "Mulher japonesa jovem (uns 22 anos), voz aguda e brilhante, animada, ritmo médio com subidas teatrais; no jogo é "
     "a rainha gótica do viaduto (fala de Tóquio, atashi).",
     "Young Japanese woman (about 22), high bright lively voice, medium pace with theatrical rises; Tokyo speech.",
     "teatral e debochada, sobe no fim das frases, ri curto pelo nariz; nunca grita de verdade, provoca"),
    ("chefe_03", "takeshi_mori", "boss_veteran", "Takeshi Mori - Gordinho", "Homem_Adulto_gord", "m", 45, "adult",
     "veterano", "padrao", "media", 1.03, 0.98, 0.8, "taunt_1",
     "Homem adulto, voz média e redonda, ritmo médio, bem-humorado.",
     "Homem japonês adulto (uns 45 anos), voz de altura média, redonda e calorosa, ritmo médio, bem-humorado; no jogo "
     "fala como velho caminhoneiro (washi, -ja, -nō).",
     "Adult Japanese man (about 45), medium round warm voice, medium pace, good-humoured; old trucker speech style.",
     "bonachão e teimoso, ri de si mesmo, frases que terminam caindo; pitch do jogo 3% acima para separar do Daichi"),
    ("chefe_04", "ren_kurogane", "boss_drift", "Ren Kurogane - Jovem", "Homem_voz_energica_jovem", "m", 20, "young",
     "debochado", "padrao", "alta", 1.04, 1.02, 1.3, "taunt_1",
     "Rapaz jovem, voz aguda e enérgica, rápida, melodia larga.",
     "Rapaz japonês jovem (uns 20 anos), voz aguda e enérgica, fala rápida e solta, muita melodia; no jogo é o piloto "
     "de drift convencido (ore, -ssho, maji).",
     "Young Japanese man (about 20), high energetic voice, fast loose delivery, lots of melody; cocky drift racer.",
     "leve e convencido, risada fácil, acelera quando provoca; pitch do jogo 4% acima para não ficar igual ao Daigo"),
    ("chefe_05", "miyuki_kanzaki", "boss_geisha", "Miyuki Kanzaki - Queixa", "MUlher_voz_normal", "f", 30, "adult",
     "educado", "kyoto", "media", 1.0, 0.97, 0.8, "taunt_1",
     "Mulher adulta, voz média e escura, calma, sem pressa.",
     "Mulher japonesa adulta (uns 30 anos), voz de altura média e timbre escuro, calma e controlada; no jogo é a "
     "Gueixa de Ouro, educada e fria por trás do sorriso (fala de Kyoto leve: -dosu, -e, ōkini).",
     "Adult Japanese woman (about 30), medium-pitched dark calm voice, unhurried; light Kyoto speech in the game.",
     "devagar e cortês, nunca levanta a voz (só no quimono sujo), a ameaça vem na doçura"),
    ("chefe_06", "renji_kuroda", "boss_suit", "Renji Kuroda - Homem com terno", "Homem_Jovem_boa", "m", 32, "adult",
     "educado", "padrao", "baixa", 1.0, 1.04, 0.7, "taunt_1",
     "Homem adulto jovem, voz grave e escura, quase sem melodia, lenta e controlada.",
     "Homem japonês adulto jovem (uns 32 anos), voz grave, escura e macia, quase monótona, ritmo lento e controlado; no "
     "jogo é o Presidente de terno (keigo de negócios frio).",
     "Japanese man in his early thirties, low dark smooth voice, almost monotone, slow controlled delivery; cold "
     "business keigo.",
     "seco e exato, desprezo educado, nunca grita; o keigo cai quando perde; velocidade do jogo 4% acima (executivo)"),
    ("chefe_07", "daichi_shirogane", "boss_oyabun", "Daichi Shirogane - Yakuza", "Homem_voz_forte_centrada", "m", 50,
     "old", "veterano", "padrao", "media", 0.95, 0.93, 0.6, "taunt_1",
     "Homem maduro, a voz mais grave e pesada, lenta, forte e centrada, desce muito no fim das frases.",
     "Homem japonês maduro (uns 50 anos), a voz mais grave e escura do elenco, forte e centrada, lenta, com quedas "
     "fundas no fim das frases; no jogo é o Oyabun (washi, -ja), cada frase é uma sentença.",
     "Mature Japanese man (about 50), the deepest and darkest voice of the cast, strong and centred, slow, deep falls "
     "at the end of sentences; yakuza patriarch.",
     "lentíssimo, a ameaça quase sussurrada, um único grito curto; pitch e velocidade do jogo abaixo (o mais grave)"),
]

STATUS_KEEP = ("pronta",)


def pitch_band(g, f0):
    lo, hi = (128.0, 165.0) if g == "m" else (200.0, 260.0)
    return "grave" if f0 < lo else ("agudo" if f0 > hi else "medio")


def rhythm_band(syll):
    return "lento" if syll < 6.6 else ("rapido" if syll > 7.2 else "medio")


def read_field(txt, key):
    m = re.search(r"^%s = (.*)$" % re.escape(key), txt, re.M)
    return m.group(1) if m else None


def read_block(txt, key):
    m = re.search(r"^%s = \{.*?^\}\s*$|^%s = \{\}\s*$" % (re.escape(key), re.escape(key)), txt, re.M | re.S)
    return m.group(0).split(" = ", 1)[1].strip() if m else "{}"


def morae(romaji):
    """Moras aproximadas de um romaji (vogal longa = 2, n silábico = 1, consoante dobrada = 1)."""
    s = unicodedata.normalize("NFC", romaji.lower())
    n = 0
    for i, ch in enumerate(s):
        if ch in "aeiou":
            n += 1
        elif ch in "āēīōū":
            n += 2
        elif ch == "n" and (i + 1 >= len(s) or s[i + 1] not in "aeiouāēīōūy"):
            n += 1
        elif ch.isalpha() and i + 1 < len(s) and s[i + 1] == ch and ch not in "aeioun":
            n += 1
    return n


def target_duration(row, meas, speed):
    _id, tag, ja, romaji = row[0], row[1], row[2], row[3]
    rate = 8.0 * (float(meas.get("syll_s", 7.0)) / 7.0) * speed           # moras por segundo desta voz
    d = morae(romaji) / rate
    d += 0.35 * (ja.count("…")) + 0.12 * ja.count("、") + 0.18 * max(0, len(re.findall(r"[。！？]", ja.rstrip("！？。…"))))
    if tag in ("laughs", "laughing", "chuckles"):
        d += 0.3
    return round(d + 0.15, 2)


def esc(s):
    return base.q(s)


def own_lines_tres(vid, folder, rows, durs):
    out = ['[gd_resource type="Resource" script_class="VoiceLinesDef" load_steps=%d format=3]' % (len(rows) + 3), "",
           '[ext_resource type="Script" path="res://scripts/data/voice_lines_def.gd" id="1_vl"]',
           '[ext_resource type="Script" path="res://scripts/data/voice_own_line.gd" id="2_ol"]', ""]
    ids = []
    for r, d in zip(rows, durs):
        lid, tag, ja, romaji, pt, en, tone, inten, strong, direction = r
        sit = lid.rsplit("_", 1)[0]
        sub = "ol_" + lid
        ids.append(sub)
        out += ['[sub_resource type="Resource" id="%s"]' % sub, 'script = ExtResource("2_ol")',
                "id = %s" % esc(lid), "ja = %s" % esc(ja), "romaji = %s" % esc(romaji), "pt = %s" % esc(pt),
                "tone = %s" % esc(tone), "triggers = %s" % base.psa(falas.triggers_of(vid, lid)), "intensity = %d" % inten,
                "strong = %s" % ("true" if strong else "false"), "duration = %s" % d,
                "when_pt = %s" % esc(falas.SITUATION_PT[sit]), "en = %s" % esc(en), "situation = %s" % esc(sit),
                "eleven_text = %s" % esc("[%s] %s" % (tag, ja)), "direction_pt = %s" % esc(direction),
                "file = %s" % esc("docs/Personagens/%s/voz/%s.mp3" % (folder, lid)), ""]
    out += ["[resource]", 'script = ExtResource("1_vl")', "voice_id = %s" % esc(vid),
            "lines = [%s]" % ", ".join('SubResource("%s")' % i for i in ids)]
    return "\n".join(out) + "\n"


def set_line(path, key, value):
    with open(path, encoding="utf-8") as f:
        txt = f.read()
    new, n = re.subn(r'^(%s = )&?"[^"]*"\s*$' % re.escape(key), lambda m: '%s"%s"' % (m.group(1), value), txt,
                     count=1, flags=re.M)
    if n == 0 or new == txt:
        return False
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(new)
    return True


def st_between(a, b):
    return abs(12.0 * math.log2(a / b))


def close(ma, mb, pa, pb, sa, sb):
    """Mesma regra de VoiceCast.measured_close: altura < 1,5 st, sílabas/s < 0,5 e melodia < 4 st de diferença."""
    return (st_between(ma["f0_mediana_hz"] * pa, mb["f0_mediana_hz"] * pb) < 1.5
            and abs(ma["silabas_s"] * sa - mb["silabas_s"] * sb) < 0.5 and abs(ma["f0_faixa_st"] - mb["f0_faixa_st"]) < 4.0)


def main():
    link = "--sem-ligar" not in sys.argv
    with open(MEASURED, encoding="utf-8") as f:
        meas_all = json.load(f)
    rows_csv = [["id", "voz", "personagem", "nome_elevenlabs", "situacao", "texto_elevenlabs", "japones", "romaji",
                 "legenda_pt", "legenda_en", "gatilho", "intensidade", "forte", "duracao_alvo_s", "arquivo_esperado",
                 "arquivo_no_jogo"]]
    over = []
    users = {}
    for v in VOICES:
        (vid, cid, rid, folder, eleven, g, age, band, arch, dialect, energy, fxp, fxs, chatty, taunt,
         short, design_pt, design_en, direction) = v
        assert 0.9 <= fxp <= 1.1 and 0.9 <= fxs <= 1.1, vid
        meas = meas_all[vid]
        assert "erro" not in meas, "%s: amostra %s não encontrada" % (vid, eleven)
        assert meas["arquivo"] == eleven + ".mp3", "%s: nome não bate (%s x %s)" % (vid, meas["arquivo"], eleven)
        path = os.path.join(GAME, "data", "voices", vid, "voz.tres")
        old = open(path, encoding="utf-8").read() if os.path.exists(path) else ""
        st = (read_field(old, "status") or '"escolhida"').strip('"')
        status = st if st in STATUS_KEEP else "escolhida"
        durs_block = read_block(old, "audio_durations") if old else "{}"
        rows = falas.LINES[vid]
        assert len({r[0] for r in rows}) == len(rows), "%s: id repetido" % vid
        durs = [target_duration(r, meas, fxs) for r in rows]
        for r, d in zip(rows, durs):
            if not 0.6 <= d <= 2.5:
                over.append("%s %s %.2f s" % (vid, r[0], d))
        ov = base.POLITE if arch == "educado" else {}
        ov_txt = "{}" if not ov else "{\n" + ",\n".join("%s: %s" % (base.q(k), base.q(t)) for k, t in sorted(ov.items())) + "\n}"
        mtxt = "{\n%s\n}" % ",\n".join('"%s": %s' % (k, meas[k2]) for k, k2 in
                                         (("f0_hz", "f0_mediana_hz"), ("f0_range_st", "f0_faixa_st"),
                                          ("syll_s", "silabas_s"), ("bright_hz", "brilho_hz")))
        sample = "docs/Personagens/%s/%s.mp3" % (folder, eleven)
        name = "%s · %s" % (eleven, cid.replace("_", " ").title())
        base.write(path, "VoiceDef", "voice_def.gd", [
            "id = %s" % esc(vid), "gender = %s" % esc(g), "age = %d" % age, "age_band = %s" % esc(band),
            "archetype = %s" % esc(arch), "wave = 4", "lines = %s" % base.psa(base.PROFILES[arch]),
            "default_taunt = %s" % esc(taunt), "chatty = %s" % chatty, "timbre_pt = %s" % esc(short),
            "design_prompt = %s" % esc(design_en), "overrides = %s" % ov_txt, "audio_durations = %s" % durs_block,
            "uso = \"chefe\"", "status = %s" % esc(status), "display_name = %s" % esc(name),
            "design_pt = %s" % esc(design_pt), "pitch = %s" % esc(pitch_band(g, meas["f0_mediana_hz"])),
            "rhythm = %s" % esc(rhythm_band(meas["silabas_s"])), "dialect = %s" % esc(dialect),
            "fx_pitch = %s" % fxp, "fx_speed = %s" % fxs, "exclusive_lines = {}", "suggested_for = %s" % esc(cid),
            "direction_pt = %s" % esc(direction), "elevenlabs_name = %s" % esc(eleven), "sample_path = %s" % esc(sample),
            "energy = %s" % esc(energy), "used_by = %s" % base.psa([cid]), "measured = %s" % mtxt])
        fpath = os.path.join(GAME, "data", "voices", vid, "falas.tres")
        with open(fpath, "w", encoding="utf-8", newline="\n") as f:
            f.write(own_lines_tres(vid, folder, rows, durs))
        for r, d in zip(rows, durs):
            rows_csv.append([r[0], vid, cid, eleven, r[0].rsplit("_", 1)[0], "[%s] %s" % (r[1], r[2]), r[2], r[3], r[4],
                             r[5], " ".join(falas.triggers_of(vid, r[0])) or "abertura (%s)" % r[0].rsplit("_", 1)[0], r[7],
                             "sim" if r[8] else "não", d, "docs/Personagens/%s/voz/%s.mp3" % (folder, r[0]),
                             "game/assets/audio/voices/%s/%s_%s.ogg" % (vid, vid, r[0])])
        users[vid] = (cid, rid)
        print("T394_VOZ %s %s status=%s falas=%d" % (vid, eleven, status, len(rows)))
    # quem é diferente de quem (no original e com o pós-processamento do jogo)
    for i, a in enumerate(VOICES):
        for b in VOICES[i + 1:]:
            if a[5] != b[5]:
                continue
            ma, mb = meas_all[a[0]], meas_all[b[0]]
            raw, game = close(ma, mb, 1.0, 1.0, 1.0, 1.0), close(ma, mb, a[11], b[11], a[12], b[12])
            if raw or game:
                print("T394_PARECIDAS %s x %s: original=%s jogo=%s (altura %.1f st no original, %.1f st no jogo; "
                      "melodia %.1f st de diferença)" % (a[0], b[0], "sim" if raw else "não", "sim" if game else "não",
                      st_between(ma["f0_mediana_hz"], mb["f0_mediana_hz"]),
                      st_between(ma["f0_mediana_hz"] * a[11], mb["f0_mediana_hz"] * b[11]),
                      abs(ma["f0_faixa_st"] - mb["f0_faixa_st"])))
    if link:
        for vid, (cid, rid) in users.items():
            cp = os.path.join(GAME, "data", "characters", cid + ".tres")
            if set_line(cp, "voice_id", vid):
                print("T394_LIGOU personagem %s -> %s" % (cid, vid))
            d = os.path.join(GAME, "data", "rivals")
            for r in sorted(os.listdir(d)):
                if r == rid or re.fullmatch(re.escape(rid) + r"_\d+", r):
                    if r in PROTECTED_RIVALS:
                        print("T394_PULOU rival %s (alteração do Marco em andamento; trocar voice para %s depois)" % (r, vid))
                        continue
                    if set_line(os.path.join(d, r, "rival.tres"), "voice", vid):
                        print("T394_LIGOU rival %s -> %s" % (r, vid))
    with open(CSV_OUT, "w", encoding="utf-8", newline="") as f:
        csv.writer(f, lineterminator="\n").writerows(rows_csv)
    print("T394_FALAS total=%d csv=%s" % (len(rows_csv) - 1, os.path.relpath(CSV_OUT, ROOT)))
    if over:
        print("T394_DURACAO_FORA (0,6 a 2,5 s): " + "; ".join(over))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
