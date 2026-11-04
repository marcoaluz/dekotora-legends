# T-276: writes the voice bank as Godot resources (one .tres per line, one per voice, plus the rules).
# Run from the project root:  python -I tools/gen_voice_data_t276.py
# Source of truth for the texts: this file (the docs are generated from the .tres by
# game/tools_dev/gen_voice_docs_t276.gd). Deterministic: same input, same files.
# T-280: the real length of every generated .ogg comes from game/data/voices/audio_durations.json (written by
# `python tools/gen_voices.py --durations`, which then runs this file) into VoiceDef.audio_durations.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "data", "voices")
DURATIONS_JSON = os.path.join(ROOT, "audio_durations.json")

# id, ja, romaji, ja_f, romaji_f, pt, tone, intensity, strong, duration, when (prompt table)
LINES = [
    ("01", "どけっ！", "Doke!", "どきな！", "Dokina!", "Sai da frente!", "G", 3, True, 0.7, "está logo atrás de alguém e quer passar"),
    ("02", "邪魔だ、どけよ！", "Jama da, doke yo!", "邪魔よ、どきな！", "Jama yo, dokina!", "Tá atrapalhando, sai!", "G", 3, True, 1.3, "bloqueado por carro/caminhão"),
    ("03", "死にてえのか、てめえ！", "Shinitee no ka, temee!", "死にたいのかい、あんた！", "Shinitai no kai, anta!", "Tá querendo morrer, seu...!", "G/F", 3, True, 1.6, "levou fechada ou batida"),
    ("04", "すみません、通ります。", "Sumimasen, tōrimasu.", "", "", "Com licença, vou passar.", "E", 1, False, 1.5, "antes de ultrapassar"),
    ("05", "前、空けてくれません？", "Mae, akete kuremasen?", "", "", "Pode abrir a frente?", "E", 1, False, 1.5, "atrás de alguém na mesma faixa"),
    ("06", "邪魔なんだよ！", "Jama nan da yo!", "邪魔なのよ！", "Jama na no yo!", "Você está me atrapalhando!", "G", 3, True, 1.2, "rival na frente freando"),
    ("07", "ふざけんな！", "Fuzaken'na!", "ふざけんじゃないよ！", "Fuzaken ja nai yo!", "Tá de brincadeira?!", "G", 3, True, 1.0, "depois de uma batida"),
    ("08", "危ねえだろ、バカ野郎！", "Abunee daro, bakayarō!", "危ないじゃない、バカ！", "Abunai ja nai, baka!", "Perigoso, seu idiota!", "G", 3, True, 1.6, "troca de faixa fechando o rival"),
    ("09", "くたばれ！", "Kutabare!", "くたばりな！", "Kutabarina!", "Vai à m***!", "G", 3, True, 0.8, "raiva máxima (batida forte, perde posição)"),
    ("10", "失せろ！", "Usero!", "失せな！", "Usena!", "Some daqui!", "G/F", 3, True, 0.7, "pressão forte atrás"),
    ("11", "邪魔するなら潰すぞ！", "Jama suru nara tsubusu zo!", "邪魔するなら潰すわよ！", "Jama suru nara tsubusu wa yo!", "Se atrapalhar, eu esmago!", "F", 2, True, 1.9, "ameaça antes de bater"),
    ("12", "遅えんだよ！", "Osoin da yo!", "遅いのよ！", "Osoi no yo!", "Você é lento!", "D/G", 2, True, 1.0, "ultrapassa devagar"),
    ("13", "どこ見て運転してんだ！", "Doko mite unten shitenda!", "どこ見て運転してんのよ！", "Doko mite unten shiten no yo!", "Onde cê tá olhando?!", "G", 3, True, 1.8, "bateu de lado"),
    ("14", "ぶつけやがったな、やってやる！", "Butsukeyagatta na, yatte yaru!", "ぶつけたわね、やってやろうじゃない！", "Butsuketa wa ne, yatte yarō ja nai!", "Bateu em mim? É guerra!", "G", 3, True, 2.1, "revida"),
    ("15", "上等だ、かかってこい！", "Jōtō da, kakatte koi!", "上等よ、かかってきな！", "Jōtō yo, kakatte kina!", "Beleza, vem!", "C", 2, False, 1.5, "aceita o desafio"),
    ("16", "ははは、ざまあみろ！", "Hahaha, zamā miro!", "あはは、ざまあみろ！", "Ahaha, zamā miro!", "Haha, bem feito!", "D", 2, True, 1.8, "rival bate/derrapa"),
    ("17", "悪いな、先に行かせてもらうぜ。", "Warui na, saki ni ikasete morau ze.", "悪いわね、先に行かせてもらうわ。", "Warui wa ne, saki ni ikasete morau wa.", "Foi mal, vou na frente.", "C", 2, False, 2.2, "ultrapassa"),
    ("18", "遅すぎて話にならねえな。", "Ososugite hanashi ni naranee na.", "遅すぎて話にならないわね。", "Ososugite hanashi ni naranai wa ne.", "Tão lento que nem dá conversa.", "F", 2, True, 2.0, "lidera folgado"),
    ("19", "俺の道だ、邪魔すんな！", "Ore no michi da, jama sun'na!", "あたしの道だ、邪魔すんな！", "Atashi no michi da, jama sun'na!", "A estrada é minha!", "G", 3, True, 1.9, "na liderança, pressionado"),
    ("20", "勝負だ！", "Shōbu da!", "勝負よ！", "Shōbu yo!", "Vamos nessa!", "G/C", 3, False, 0.9, "início do duelo"),
    ("21", "おい、もう終わりか？", "Oi, mō owari ka?", "あら、もうおしまい？", "Ara, mō oshimai?", "Já acabou?", "D/F", 2, True, 1.4, "o outro perde velocidade"),
    ("22", "待て、この野郎！", "Mate, kono yarō!", "待ちな、この野郎！", "Machina, kono yarō!", "Espera, seu...!", "G", 3, True, 1.2, "perseguindo"),
    ("23", "しまった、やっちまった…", "Shimatta, yacchimatta…", "しまった、やっちゃった…", "Shimatta, yacchatta…", "Droga, me ferrei…", "R", 1, False, 1.7, "levou dano grave"),
    ("24", "覚えてろよ！", "Oboetero yo!", "覚えてなさいよ！", "Oboetenasai yo!", "Vou me lembrar disso!", "G", 3, True, 1.0, "perdeu a corrida"),
    ("25", "くそっ、やられた！", "Kuso, yarareta!", "くっ、やられた！", "Ku', yarareta!", "Droga, me pegou!", "R/G", 2, False, 1.2, "foi ultrapassado"),
    ("26", "見事だ…今度は負けを認める。", "Migoto da… kondo wa make o mitomeru.", "見事ね…今度は負けを認めるわ。", "Migoto ne… kondo wa make o mitomeru wa.", "Admirável... dessa vez eu perdi.", "R", 1, False, 2.5, "derrota digna"),
    ("27", "ちょっと通してくれ、急いでるんだ。", "Chotto tōshite kure, isoide'run da.", "ちょっと通して、急いでるの。", "Chotto tōshite, isoideru no.", "Deixa passar, tô com pressa.", "E", 1, False, 2.2, "trânsito lento"),
    ("28", "道を空けろ、デコトラ魂を見せてやる！", "Michi o akero, dekotora damashii o misete yaru!", "道を空けな、デコトラ魂を見せてあげる！", "Michi o akena, dekotora damashii o misete ageru!", "Abre caminho, vou mostrar a alma do Dekotora!", "G/C", 3, False, 2.5, "boost/nitro, intro"),
    ("29", "ビビってんのか？", "Bibitten no ka?", "ビビってんの？", "Bibitten no?", "Tá com medo?", "D", 2, True, 1.0, "o outro freia perto"),
    ("30", "ありがとよ、助かったぜ。", "Arigatō yo, tasukatta ze.", "ありがとね、助かったわ。", "Arigato ne, tasukatta wa.", "Valeu, ajudou.", "C", 2, False, 1.7, "o outro abre passagem"),
]

# trigger -> lines (the "Quando toca" column turned into simulation events; VoiceRules.TRIGGERS)
TRIGGERS = {
    "behind_close": ["01", "05", "02", "10", "22", "27", "04"],
    "blocked_traffic": ["02", "27", "06"],
    "cut_suffered": ["08", "03", "06"],
    "front_braking": ["06", "29", "21"],
    "crash_suffered": ["03", "07", "09", "14"],
    "crash_side": ["13", "07", "08", "14"],
    "crash_given": ["16", "15", "29", "12"],
    "traffic_hit": ["07", "13", "23"],
    "heavy_damage": ["23", "07"],
    "rival_crash": ["16", "21"],
    "overtake": ["17", "12"],
    "overtaken": ["25", "22", "09"],
    "lead_pressured": ["19", "10", "11"],
    "lead_comfortable": ["18", "12"],
    "pressing": ["11", "10", "15"],
    "target_slow": ["21", "29", "12"],
    "given_way": ["30"],
    "boost": ["28", "01", "10"],
    "duel_start": ["20", "28", "15"],
    "win": ["18", "16", "28"],
    "lose": ["24", "26", "25"],
    "provoked": ["15", "14", "07", "29", "10", "21"],
}

CHANCES = {
    "behind_close": 0.3, "blocked_traffic": 0.3, "cut_suffered": 0.8, "front_braking": 0.5, "crash_suffered": 0.85,
    "crash_side": 0.8, "crash_given": 0.6, "traffic_hit": 0.5, "heavy_damage": 0.9, "rival_crash": 0.5,
    "overtake": 0.7, "overtaken": 0.8, "lead_pressured": 0.35, "lead_comfortable": 0.3, "pressing": 0.35,
    "target_slow": 0.35, "given_way": 0.7, "boost": 0.6, "duel_start": 1.0, "win": 1.0, "lose": 1.0, "provoked": 1.0,
}

# archetype -> the 24 lines of its profile (6 of the 30 do not fit the personality)
PROFILES = {
    "yankii":    ["01", "02", "03", "06", "07", "08", "09", "10", "11", "12", "13", "14", "15", "16", "17", "19", "20", "22", "23", "24", "25", "27", "28", "30"],
    "educado":   ["01", "03", "04", "05", "09", "10", "11", "12", "14", "15", "16", "17", "18", "19", "20", "21", "23", "24", "25", "26", "27", "28", "29", "30"],
    "debochado": ["01", "02", "04", "06", "07", "08", "09", "10", "12", "14", "15", "16", "17", "18", "20", "21", "22", "23", "24", "25", "27", "28", "29", "30"],
    "veterano":  ["01", "02", "04", "05", "06", "07", "10", "11", "12", "14", "15", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "27", "28", "30"],
    "durona":    ["01", "02", "03", "04", "06", "07", "08", "09", "10", "12", "13", "15", "16", "17", "20", "21", "23", "24", "25", "26", "27", "28", "29", "30"],
}

# The polite (cold, ironic) archetype says everything in keigo: same for men and women. id -> ja|romaji|pt|dur
POLITE = {
    "01": "退いていただけますか。|Doite itadakemasu ka.|Poderia sair da frente?|1.4",
    "03": "死にたいんですか？|Shinitai n desu ka?|O senhor quer morrer?|1.3",
    "09": "くたばってください。|Kutabatte kudasai.|Morra, por favor.|1.3",
    "10": "消えてください。|Kiete kudasai.|Suma, por favor.|1.0",
    "11": "邪魔をするなら、潰しますよ。|Jama o suru nara, tsubushimasu yo.|Se atrapalhar, eu esmago.|2.0",
    "12": "遅いですね。|Osoi desu ne.|Que lento.|1.0",
    "14": "ぶつけましたね…お返ししますよ。|Butsukemashita ne… okaeshi shimasu yo.|Bateu em mim... vou devolver.|2.3",
    "15": "いいでしょう、どうぞかかってきなさい。|Ii deshō, dōzo kakatte kinasai.|Muito bem, pode vir.|2.2",
    "16": "ふふ、いい気味ですね。|Fufu, ii kimi desu ne.|Hehe, bem feito.|1.6",
    "17": "失礼、お先に。|Shitsurei, osaki ni.|Com licença, vou na frente.|1.2",
    "18": "遅すぎて話になりませんね。|Ososugite hanashi ni narimasen ne.|Tão lento que nem dá conversa.|2.1",
    "19": "ここは私の道です。邪魔しないでください。|Koko wa watashi no michi desu. Jama shinaide kudasai.|Esta estrada é minha. Não atrapalhe.|2.5",
    "20": "勝負しましょう。|Shōbu shimashō.|Vamos decidir isso.|1.1",
    "21": "おや、もう終わりですか？|Oya, mō owari desu ka?|Ora, já acabou?|1.4",
    "23": "しまった…やってしまいました。|Shimatta… yatte shimaimashita.|Droga... errei.|1.8",
    "24": "覚えておいてくださいね。|Oboete oite kudasai ne.|Guarde bem isso.|1.4",
    "25": "くっ…やられましたね。|Ku'… yararemashita ne.|Droga... me pegou.|1.4",
    "26": "見事です…今度は負けを認めます。|Migoto desu… kondo wa make o mitomemasu.|Admirável... dessa vez eu perdi.|2.5",
    "27": "少し通していただけますか、急いでいるので。|Sukoshi tōshite itadakemasu ka, isoide iru node.|Poderia me deixar passar? Estou com pressa.|2.5",
    "28": "道を空けなさい。デコトラの魂、お見せします。|Michi o akenasai. Dekotora no tamashii, omise shimasu.|Abra caminho. Vou mostrar a alma do Dekotora.|2.5",
    "29": "怖いんですか？|Kowai n desu ka?|Está com medo?|1.0",
    "30": "ありがとうございます、助かりました。|Arigatō gozaimasu, tasukarimashita.|Muito obrigado, ajudou.|2.0",
}

# id, gender, age, band, archetype, wave, default taunt, chatty, timbre (pt-BR), Voice Design prompt (English)
VOICES = [
    ("yankii_m35", "m", 35, "adult", "yankii", 1, "15", 1.0,
     "Homem de 35 anos. Voz GRAVE e ROUCA, garganta arranhada de quem grita no rádio, fala rápida arrastando as vogais, briguento.",
     "A 35-year-old Japanese man, deep raspy gravelly voice, an aggressive delinquent 'yankii' truck driver who shouts a lot. Rough, fast, slurred speech. Native Japanese."),
    ("yankii_m20", "m", 20, "young", "yankii", 2, "15", 1.1,
     "Homem de 20 anos. Tenor RASGADO e meio anasalado, fica AGUDO quando grita, esquentado e impaciente.",
     "A 20-year-old Japanese man, raspy nasal tenor that cracks high when he yells, hot-headed young delinquent street racer. Native Japanese."),
    ("yankii_f22", "f", 22, "young", "yankii", 2, "15", 1.1,
     "Mulher de 22 anos. Contralto ROUCO de garota yankii (sukeban), fala arrastada e grossa, grito estridente.",
     "A 22-year-old Japanese woman, husky low raspy voice of a tough delinquent girl (sukeban), drawling and rough, piercing when she shouts. Native Japanese."),
    ("reigi_m30", "m", 30, "adult", "educado", 2, "29", 0.9,
     "Homem de 30 anos. Barítono SUAVE e limpo, calmo, frio, keigo perfeito com ironia, quase sem emoção.",
     "A 30-year-old Japanese man, smooth clean baritone, calm, cold and extremely polite, speaks perfect keigo with quiet sarcasm and almost no emotion. Native Japanese."),
    ("reigi_f32", "f", 32, "adult", "educado", 2, "29", 0.9,
     "Mulher de 32 anos. Meio-soprano CLARO e sereno, CALMA, FIRME e educada: profissional que fala keigo impecável com segurança tranquila; nada sensual nem sussurrado (T-280).",
     "A 32-year-old Japanese woman, clear composed mid-range voice, calm, firm and courteous, a professional long-distance truck driver who speaks impeccable polite keigo at a steady even pace with quiet self-assurance. Natural speaking voice, not breathy, not whispery, not flirtatious, not seductive. Native Japanese."),
    ("kozo_m19", "m", 19, "young", "debochado", 2, "29", 1.3,
     "Homem de 19 anos. Tenor LEVE e agudo, RI o tempo todo, fala cantada provocando.",
     "A 19-year-old Japanese guy, light high tenor, laughs constantly, teasing sing-song mocking tone, cheeky brat. Native Japanese."),
    ("kozo_f18", "f", 18, "young", "debochado", 2, "29", 1.3,
     "Mulher de 18 anos. Soprano BRILHANTE, risadinha zombeteira, provocadora e rápida.",
     "An 18-year-old Japanese girl, bright high voice, mocking giggle, playful and provocative, fast talker. Native Japanese."),
    ("oyaji_m60", "m", 60, "old", "veterano", 1, "15", 0.8,
     "Homem de 60 anos. BAIXO grave, firme e pausado, voz gasta pelo tempo mas calma; respeito e autoridade.",
     "A 60-year-old Japanese man, deep bass voice worn by years on the road, firm, slow and calm, a respected veteran truck driver with natural authority. Native Japanese."),
    ("oyaji_f60", "f", 60, "old", "veterano", 2, "15", 0.8,
     "Mulher de 60 anos. Contralto MADURO, levemente rouco, firme e calorosa; caminhoneira veterana que já viu tudo.",
     "A 60-year-old Japanese woman, mature warm contralto, slightly husky, firm and steady, a veteran female truck driver who has seen it all. Native Japanese."),
    ("anego_f30", "f", 30, "adult", "durona", 1, "29", 1.0,
     "Mulher de 30 anos. Contralto FORTE e encorpado, projeta a voz, confiante; a onee-san que manda no comboio.",
     "A 30-year-old Japanese woman, strong full-bodied contralto that projects, confident and commanding, the tough big-sister boss (anego) of a truck convoy. Native Japanese."),
    ("aniki_m40", "m", 40, "adult", "durona", 2, "15", 1.0,
     "Homem de 40 anos. Caminhoneiro de ESTRADA: voz RASGADA e rouca de tanto gritar, fala ALTO como por cima do motor e do vento, aniki durão e barulhento (T-278).",
     "A 40-year-old Japanese long-haul truck driver, hoarse torn voice worn out from years of shouting, loud and strained, always yelling as if over a roaring diesel engine and highway wind, rough tough big-brother (aniki) road guy. Native Japanese."),
]


def q(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def psa(items):
    return "PackedStringArray(" + ", ".join(q(i) for i in items) + ")"


def write(path, cls, script, fields):
    out = ['[gd_resource type="Resource" script_class="%s" format=3]' % cls, "",
           '[ext_resource type="Script" path="res://scripts/data/%s" id="1_s"]' % script, "", "[resource]",
           'script = ExtResource("1_s")']
    out += fields
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


def audio_durations():
    """voice id -> {line id: real seconds} (empty when the json does not exist yet)."""
    if not os.path.exists(DURATIONS_JSON):
        return {}
    with open(DURATIONS_JSON, encoding="utf-8") as f:
        return json.load(f).get("voices", {})


def main():
    real = audio_durations()
    by_line = {lid: [] for lid, *_ in LINES}
    for trig, ids in TRIGGERS.items():
        for lid in ids:
            by_line[lid].append(trig)
    for (lid, ja, ro, jaf, rof, pt, tone, inten, strong, dur, when) in LINES:
        write(os.path.join(ROOT, "lines", "line_%s.tres" % lid), "VoiceLineDef", "voice_line_def.gd", [
            "id = %s" % q(lid), "ja = %s" % q(ja), "romaji = %s" % q(ro), "ja_f = %s" % q(jaf),
            "romaji_f = %s" % q(rof), "pt = %s" % q(pt), "tone = %s" % q(tone), "triggers = %s" % psa(by_line[lid]),
            "intensity = %d" % inten, "strong = %s" % ("true" if strong else "false"), "duration = %s" % dur,
            "when_pt = %s" % q(when)])
    for (vid, g, age, band, arch, wave, taunt, chatty, timbre, prompt) in VOICES:
        ov = POLITE if arch == "educado" else {}
        ov_txt = "{}" if not ov else "{\n" + ",\n".join("%s: %s" % (q(k), q(v)) for k, v in sorted(ov.items())) + "\n}"
        rd = {k: v for k, v in real.get(vid, {}).items() if k in PROFILES[arch]}
        rd_txt = "{}" if not rd else "{\n" + ",\n".join("%s: %s" % (q(k), repr(float(v))) for k, v in sorted(rd.items())) + "\n}"
        write(os.path.join(ROOT, "voices", "%s.tres" % vid), "VoiceDef", "voice_def.gd", [
            "id = %s" % q(vid), "gender = %s" % q(g), "age = %d" % age, "age_band = %s" % q(band),
            "archetype = %s" % q(arch), "wave = %d" % wave, "lines = %s" % psa(PROFILES[arch]),
            "default_taunt = %s" % q(taunt), "chatty = %s" % chatty, "timbre_pt = %s" % q(timbre),
            "design_prompt = %s" % q(prompt), "overrides = %s" % ov_txt, "audio_durations = %s" % rd_txt])
    ch = "{\n" + ",\n".join("%s: %s" % (q(k), v) for k, v in CHANCES.items()) + "\n}"
    write(os.path.join(ROOT, "voice_rules.tres"), "VoiceRules", "voice_rules.gd", ["chances = %s" % ch])
    print("T276_DATA lines=%d voices=%d audio_durations=%d" % (len(LINES), len(VOICES),
                                                                sum(len(v) for v in real.values())))


if __name__ == "__main__":
    main()
