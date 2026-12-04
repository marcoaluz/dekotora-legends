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
    # T-308 etapa 2 (A2, rival reage): new triggers that reuse the existing lines (no new audio). Every voice
    # profile has at least one of each list (tests); "Falas fortes" off keeps 17/15/28 (rival_scrape is only strong).
    "retake": ["17", "12", "19"],                  # the rival passes the player back after being passed
    "rival_close_pass": ["08", "22", "15"],        # the player squeezes past traffic right next to the rival
    "rival_scrape": ["16", "21"],                  # the player scrapes the wall / guard rail near the rival
    "rival_combo": ["15", "28", "22"],             # the player's style combo reaches x10, x20...
    # T-606 (corrida intensa): the dispute brain's triggers (only with ritmo_disputa on). The common rivals reuse the
    # lines they have (no new audio); the bosses have their own new lines (tools/falas_chefes_t606.py).
    "chase_start": ["22", "01", "04", "27"],             # the player pulled away ahead: he goes after him
    "recovered_contact": ["15", "11", "29"],       # he lost contact and got back on the player's tail
    "door_closed": ["19", "11", "10", "15"],             # he closed the door (defend move)
    "vanish_mirror": ["22", "15", "10"],           # he lines up in the player's slipstream
    "shove_given": ["16", "15", "12"],             # he shoved the player with his mass (side contact, heavier)
    "risk_taken": ["17", "12", "28"],              # he passed the player in a curve, above the safe speed
    "punish_error": ["21", "29", "12", "17"],            # he attacks right after the player's mistake
    "adapt_noticed": ["15", "29", "21"],           # he noticed a pattern of the player (abrupt moves, always attacking)
    "adapt_left": ["15", "29", "21"],              # ... the player always passes on the left
    "adapt_right": ["15", "29", "21"],             # ... on the right
    "phase_two": ["28", "20", "15"],               # Daichi's second phase (bosses only in practice)
    "horn_annoyed": ["07", "10", "29", "15"],            # the player's horn/high beam annoys him (hot/provoker)
    "horn_ignored": ["18", "21", "12", "17"],            # ... he ignores it (cold/precise)
}

CHANCES = {
    "behind_close": 0.3, "blocked_traffic": 0.3, "cut_suffered": 0.8, "front_braking": 0.5, "crash_suffered": 0.85,
    "crash_side": 0.8, "crash_given": 0.6, "traffic_hit": 0.5, "heavy_damage": 0.9, "rival_crash": 0.5,
    "overtake": 0.7, "overtaken": 0.8, "lead_pressured": 0.35, "lead_comfortable": 0.3, "pressing": 0.35,
    "target_slow": 0.35, "given_way": 0.7, "boost": 0.6, "duel_start": 1.0, "win": 1.0, "lose": 1.0, "provoked": 1.0,
    "retake": 0.8, "rival_close_pass": 0.45, "rival_scrape": 0.5, "rival_combo": 0.7,
    # T-606: the dispute brain (adapt_* and phase_two always: the rival must "warn" that he learned, rule B)
    "chase_start": 0.7, "recovered_contact": 0.8, "door_closed": 0.6, "vanish_mirror": 0.5, "shove_given": 0.8,
    "risk_taken": 0.7, "punish_error": 0.8, "adapt_noticed": 1.0, "adapt_left": 1.0, "adapt_right": 1.0,
    "phase_two": 1.0, "horn_annoyed": 0.7, "horn_ignored": 0.5,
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

# T-292: six original voices described only by tone/archetype (no real person, character or work is imitated or
# named). Each one says its profile's lines in its own register, same line ids. id -> ja|romaji|pt|dur.
# Dark imposing villain (educado profile, but arrogant plain speech instead of keigo: ore/kisama, -n endings).
SOMBER = {
    "01": "どけ、雑魚が。|Doke, zako ga.|Sai, verme.|1.2",
    "03": "死にたいのか、貴様。|Shinitai no ka, kisama.|Quer morrer, é?|1.6",
    "04": "通らせてもらうぞ。|Tōrasete morau zo.|Vou passar.|1.4",
    "05": "前を空けろ。二度は言わん。|Mae o akero. Nido wa iwan.|Abra a frente. Não vou repetir.|2.2",
    "09": "消え失せろ。|Kieusero.|Desapareça.|1.0",
    "10": "失せろ。|Usero.|Some daqui.|0.8",
    "11": "邪魔をするなら、潰すまでだ。|Jama o suru nara, tsubusu made da.|Se atrapalhar, eu esmago.|2.0",
    "12": "遅い…遅すぎる。|Osoi… ososugiru.|Lento... lento demais.|1.6",
    "14": "俺にぶつけたな…後悔させてやる。|Ore ni butsuketa na… kōkai sasete yaru.|Bateu em mim... vai se arrepender.|2.3",
    "15": "いいだろう、かかってこい。|Ii darō, kakatte koi.|Muito bem, venha.|1.6",
    "16": "ふははは、無様だな。|Fuhahaha, buzama da na.|Hahaha, patético.|1.8",
    "17": "ふっ…先に行かせてもらう。|Fu'… saki ni ikasete morau.|Hmph... vou na frente.|1.9",  # T-295
    "18": "遅すぎて、話にもならんな。|Ososugite, hanashi ni mo naran na.|Tão lento que nem dá conversa.|2.0",
    "19": "この道は俺のものだ。邪魔をするな。|Kono michi wa ore no mono da. Jama o suru na.|Esta estrada é minha. Não atrapalhe.|2.5",
    "20": "さあ、始めようか。|Saa, hajimeyō ka.|Vamos começar.|1.3",
    "21": "もう終わりか？つまらん。|Mō owari ka? Tsumaran.|Já acabou? Que tédio.|1.8",
    "23": "ちっ…しくじったか。|Chi'… shikujitta ka.|Tsc... errei.|1.6",
    "24": "覚えておけ。|Oboete oke.|Guarde bem isso.|1.0",
    "25": "くっ…やるではないか。|Ku'… yaru dewa nai ka.|Hm... nada mal.|1.6",
    "26": "見事だ…今回は負けを認めてやろう。|Migoto da… konkai wa make o mitomete yarō.|Admirável... dessa vez admito a derrota.|2.5",
    "27": "道を空けろ。急いでいる。|Michi o akero. Isoide iru.|Abra caminho. Tenho pressa.|1.8",
    "28": "道を空けろ。デコトラの真の力を見せてやる。|Michi o akero. Dekotora no shin no chikara o misete yaru.|Abra caminho. Vou mostrar o verdadeiro poder do Dekotora.|2.5",
    "29": "怖いか？|Kowai ka?|Tá com medo?|0.9",
    "30": "礼を言う。助かった。|Rei o iu. Tasukatta.|Agradeço. Ajudou.|1.5",
}
# Cold monotone leader (veterano profile): short flat sentences, never shouts.
LEADER = {
    "01": "どけ。|Doke.|Sai.|0.7",
    "02": "邪魔だ。どけ。|Jama da. Doke.|Atrapalha. Sai.|1.3",
    "04": "通るぞ。|Tōru zo.|Vou passar.|0.9",
    "05": "前を空けろ。|Mae o akero.|Abra a frente.|1.1",
    "06": "邪魔だ。|Jama da.|Você atrapalha.|0.8",
    "07": "ふざけるな。|Fuzakeru na.|Não brinque comigo.|1.0",
    "10": "消えろ。|Kiero.|Suma.|0.7",
    "11": "邪魔をするなら、排除する。|Jama o suru nara, haijo suru.|Se atrapalhar, eu tiro você do caminho.|1.9",
    "12": "遅いな。|Osoi na.|Lento.|0.8",
    "14": "ぶつけたか。…なら、容赦はしない。|Butsuketa ka. …Nara, yōsha wa shinai.|Bateu? Então, sem piedade.|2.3",
    "15": "いいだろう。来い。|Ii darō. Koi.|Muito bem. Venha.|1.3",
    "17": "先に行く。|Saki ni iku.|Vou na frente.|0.9",
    "18": "話にならないな。|Hanashi ni naranai na.|Nem dá conversa.|1.3",
    "19": "ここは俺の道だ。下がれ。|Koko wa ore no michi da. Sagare.|Esta estrada é minha. Para trás.|2.0",
    "20": "始めるぞ。|Hajimeru zo.|Vamos começar.|0.9",
    "21": "もう終わりか。|Mō owari ka.|Já acabou.|1.0",
    "22": "待て。|Mate.|Espere.|0.6",
    "23": "…しくじったか。|…Shikujitta ka.|Falhei...|1.2",
    "24": "この借りは返す。|Kono kari wa kaesu.|Vou cobrar essa.|1.3",
    "25": "…抜かれたか。|…Nukareta ka.|Me passou...|1.1",
    "26": "見事だ。今回は、俺の負けだ。|Migoto da. Konkai wa, ore no make da.|Admirável. Dessa vez, perdi.|2.3",
    "27": "道を空けろ。急いでいる。|Michi o akero. Isoide iru.|Abra caminho. Tenho pressa.|1.8",
    "28": "道を空けろ。デコトラの魂、見せてやる。|Michi o akero. Dekotora no tamashii, misete yaru.|Abra caminho. Vou mostrar a alma do Dekotora.|2.5",
    "30": "感謝する。|Kansha suru.|Agradeço.|0.9",
}
# Young loud stubborn rookie (yankii profile): shouts with energy, less vulgar than the delinquent.
ROOKIE = {
    # T-295: the rookie talks like a first-year kouhai ("-ssu", "senpai"), approved with the T-294 sample
    "01": "どけどけーっ！|Dokedoke!|Sai, sai da frente!|1.0",
    "02": "邪魔っす、どいてくださいっす！|Jama ssu, doite kudasai ssu!|Atrapalha, sai da frente!|1.6",
    "03": "危ねえっすよ、死にてえんすか！|Abunee ssu yo, shinitee n su ka!|Perigoso! Quer morrer?!|1.9",
    "06": "邪魔っすよ！|Jama ssu yo!|Tá atrapalhando!|0.9",
    "07": "ふざけんなっす！|Fuzaken na ssu!|Tá de brincadeira?!|1.0",
    "08": "危ねえっす、バカ野郎！|Abunee ssu, bakayarō!|Perigoso, seu idiota!|1.4",
    "09": "くたばれーっ！|Kutabare!|Vai à m***!|1.0",
    "10": "どけって言ってるっす！|Doke tte itteru ssu!|Eu falei pra sair!|1.4",
    "11": "邪魔するなら、ぶっ飛ばすっすよ！|Jama suru nara, buttobasu ssu yo!|Se atrapalhar, eu te arrebento!|1.9",
    "12": "おっせえっす！|Ossee ssu!|Lento demais!|0.9",
    "13": "どこ見て走ってんすか！|Doko mite hashitten su ka!|Onde cê tá olhando?!|1.5",
    "14": "やりやがったな！倍返しっす！|Yariyagatta na! Baigaeshi ssu!|Fez isso? Vou devolver em dobro!|2.0",
    "15": "上等っす、かかってこいっす！|Jōtō ssu, kakatte koi ssu!|Beleza, pode vir!|1.6",
    "16": "へへっ、ざまあみろっす！|Hehe', zamā miro ssu!|Hehe, bem feito!|1.5",
    "17": "すんません先輩、お先っす！|Sunmasen senpai, osaki ssu!|Foi mal, veterano, vou na frente!|2.1",
    "19": "この道は譲らねえっす！|Kono michi wa yuzuranee ssu!|Essa estrada eu não cedo!|1.6",
    "20": "よっしゃあ、勝負っす！|Yosshaa, shōbu ssu!|Bora, vamos nessa!|1.3",
    "22": "待ってくださいよ、先輩！|Matte kudasai yo, senpai!|Espera aí, veterano!|1.4",
    "23": "しまった…けど、まだまだっす！|Shimatta… kedo, mada mada ssu!|Droga... mas ainda não acabou!|2.0",
    "24": "次は絶対負けねえっす！|Tsugi wa zettai makenee ssu!|Na próxima eu não perco!|1.7",
    "25": "くそっ、抜かれたっす！|Kuso', nukareta ssu!|Droga, me passou!|1.2",
    "27": "ちょっと通してくださいっす、急いでるんで！|Chotto tōshite kudasai ssu, isoideru n de!|Deixa passar, tô com pressa!|2.3",
    "28": "道を空けろ！デコトラ魂、見せてやるっす！|Michi o akero! Dekotora damashii, misete yaru ssu!|Abre caminho! Vou mostrar a alma do Dekotora!|2.5",
    "30": "あざっす！マジ助かったっす！|Azassu! Maji tasukatta ssu!|Valeu demais! Ajudou muito!|2.4",
}
# Calm, serene, cold adult woman (veterano profile): quiet plain feminine speech, little emotion.
COOL = {
    "01": "どいて。|Doite.|Sai.|0.7",
    "02": "邪魔よ。どいて。|Jama yo. Doite.|Atrapalha. Sai.|1.3",
    "04": "通るわ。|Tōru wa.|Vou passar.|0.9",
    "05": "前を空けて。|Mae o akete.|Abra a frente.|1.0",
    "06": "邪魔ね。|Jama ne.|Você atrapalha.|0.8",
    "07": "ふざけないで。|Fuzakenaide.|Não brinque comigo.|1.0",
    "10": "消えて。|Kiete.|Suma.|0.7",
    "11": "邪魔をするなら、容赦しないわ。|Jama o suru nara, yōsha shinai wa.|Se atrapalhar, não terei piedade.|2.0",
    "12": "遅いわね。|Osoi wa ne.|Que lento.|0.9",
    "14": "ぶつけたわね。…後悔するわよ。|Butsuketa wa ne. …Kōkai suru wa yo.|Bateu em mim... vai se arrepender.|2.2",
    "15": "いいわ。来なさい。|Ii wa. Kinasai.|Tudo bem. Venha.|1.3",
    "17": "先に行くわ。|Saki ni iku wa.|Vou na frente.|1.0",
    "18": "話にならないわね。|Hanashi ni naranai wa ne.|Nem dá conversa.|1.4",
    "19": "ここは私の道。下がりなさい。|Koko wa watashi no michi. Sagarinasai.|Esta estrada é minha. Para trás.|2.0",
    "20": "始めましょう。|Hajimemashō.|Vamos começar.|1.0",
    "21": "もう終わり？|Mō owari?|Já acabou?|0.9",
    "22": "待ちなさい。|Machinasai.|Espere.|0.9",
    "23": "…しくじったわ。|…Shikujitta wa.|Falhei...|1.1",
    "24": "この借りは返すわ。|Kono kari wa kaesu wa.|Vou cobrar essa.|1.3",
    "25": "…抜かれたわね。|…Nukareta wa ne.|Me passou...|1.1",
    "26": "見事ね。今回は私の負けよ。|Migoto ne. Konkai wa watashi no make yo.|Admirável. Dessa vez, perdi.|2.2",
    "27": "道を空けて。急いでいるの。|Michi o akete. Isoide iru no.|Abra caminho. Estou com pressa.|1.8",
    "28": "道を空けなさい。デコトラの魂、見せてあげる。|Michi o akenasai. Dekotora no tamashii, misete ageru.|Abra caminho. Vou mostrar a alma do Dekotora.|2.5",
    "30": "ありがとう。助かったわ。|Arigatō. Tasukatta wa.|Obrigada. Ajudou.|1.6",
}
# Strong, expressive, angry, decisive young woman (durona profile): direct and loud, young register.
FIERCE = {
    "01": "どいてよっ！|Doite yo!|Sai da frente!|0.8",
    "02": "邪魔！どいてってば！|Jama! Doite tteba!|Atrapalha! Sai, já falei!|1.4",
    "03": "ちょっと、死にたいわけ？！|Chotto, shinitai wake?!|Ei, tá querendo morrer?!|1.5",
    "04": "ごめん、通るよ！|Gomen, tōru yo!|Foi mal, vou passar!|1.0",
    "07": "ふざけないでよ！|Fuzakenaide yo!|Não brinca comigo!|1.1",
    "09": "もう、ぶっ飛ばすわよ！|Mō, buttobasu wa yo!|Chega, vou te arrebentar!|1.4",
    "10": "あっち行って！|Acchi itte!|Vai pra lá!|0.8",
    "15": "上等よ、かかってきなさい！|Jōtō yo, kakatte kinasai!|Beleza, pode vir!|1.5",
    "17": "悪いけど、先に行くから！|Warui kedo, saki ni iku kara!|Foi mal, vou na frente!|1.5",
    "21": "なに、もう終わり？|Nani, mō owari?|Quê, já acabou?|1.2",
    "23": "しまった…やっちゃった！|Shimatta… yacchatta!|Droga, me ferrei!|1.6",
    "26": "…やるじゃない。今回は認めてあげる。|…Yaru ja nai. Konkai wa mitomete ageru.|...Nada mal. Dessa vez eu admito.|2.3",
    "27": "ちょっと通して、急いでるの！|Chotto tōshite, isoideru no!|Deixa passar, tô com pressa!|1.8",
    "29": "なに、ビビってんの？|Nani, bibitten no?|Que foi, tá com medo?|1.2",
    "30": "ありがと、助かった！|Arigato, tasukatta!|Valeu, ajudou!|1.3",
}
# Soft, shy, gentle young woman (educado profile): quiet teineigo with a little hesitation.
GENTLE = {
    "01": "あの…どいてください…|Ano… doite kudasai…|Hã... pode sair da frente...?|1.6",
    "03": "あ、危ないです…！|A, abunai desu…!|C-cuidado, é perigoso...!|1.2",
    "04": "す、すみません、通ります…|Su, sumimasen, tōrimasu…|D-desculpe, vou passar...|1.7",
    "05": "あの、前を空けてもらえますか…？|Ano, mae o akete moraemasu ka…?|Hã, pode abrir a frente...?|2.0",
    "09": "も、もう…ひどいです！|Mo, mō… hidoi desu!|P-poxa... que maldade!|1.4",
    "10": "こ、来ないでください！|Ko, konaide kudasai!|N-não chega perto!|1.3",
    "11": "じゃ、邪魔しないでください…本気、出しますから。|Ja, jama shinaide kudasai… honki, dashimasu kara.|N-não atrapalhe... vou falar sério.|2.5",
    "12": "ちょっと…遅い、です。|Chotto… osoi, desu.|Um pouco... lento.|1.4",
    "14": "ぶつかりましたよね…？お、お返しします！|Butsukarimashita yo ne…? O, okaeshi shimasu!|Bateu em mim, né...? V-vou devolver!|2.4",
    "15": "が、頑張ります…！|Ga, ganbarimasu…!|V-vou dar o meu melhor...!|1.2",
    "16": "ふふ…ごめんなさい。|Fufu… gomen nasai.|Hehe... desculpa.|1.4",
    "17": "す、すみません、お先に…！|Su, sumimasen, osaki ni…!|D-desculpe, vou na frente...!|1.6",
    "18": "あの…ちょっと遅すぎます…|Ano… chotto ososugimasu…|Hã... lento demais...|1.8",
    "19": "こ、この道は…譲れません！|Ko, kono michi wa… yuzuremasen!|E-esta estrada... eu não cedo!|1.8",
    "20": "よ、よろしくお願いします！|Yo, yoroshiku onegai shimasu!|V-vamos lá, conto com você!|1.6",
    "21": "あの…もう、終わりですか？|Ano… mō, owari desu ka?|Hã... já acabou?|1.6",
    "23": "ど、どうしよう…やっちゃいました…|Do, dō shiyō… yacchaimashita…|E-e agora... errei...|2.0",
    "24": "つ、次は負けませんから…！|Tsu, tsugi wa makemasen kara…!|N-na próxima eu não perco...!|1.6",
    "25": "あっ…抜かれちゃいました…|A'… nukarechaimashita…|Ah... me passaram...|1.6",
    "26": "すごいです…今回は、私の負けです。|Sugoi desu… konkai wa, watashi no make desu.|Incrível... dessa vez eu perdi.|2.3",
    "27": "あの、通していただけますか…？急いでいて…|Ano, tōshite itadakemasu ka…? Isoide ite…|Hã, poderia me deixar passar...? Estou com pressa...|2.5",
    "28": "道を空けてください…！デコトラの魂、見せます！|Michi o akete kudasai…! Dekotora no tamashii, misemasu!|Abram caminho...! Vou mostrar a alma do Dekotora!|2.5",
    "29": "こ、怖いんですか…？|Ko, kowai n desu ka…?|E-está com medo...?|1.2",
    "30": "あ、ありがとうございます…！助かりました。|A, arigatō gozaimasu…! Tasukarimashita.|O-obrigada...! Ajudou.|2.2",
}
# T-295: the four voices that used the archetype's shared text now have their own way of speaking (approved with
# the T-294 samples). Rough Kanto yankii who drags the vowels ("gorā", "-yaa").
YANKII = {
    "01": "どけっつってんだろ、ゴラァ！|Doke ttsutten daro, gorā!|Mandei sair, ô!|1.9",
    "02": "邪魔なんだよォ、どけやァ！|Jama nan da yoo, dokeyaa!|Tá atrapalhando, sai daí!|1.6",
    "03": "死にてえのかァ、てめえ！|Shinitee no kaa, temee!|Tá querendo morrer, seu...!|1.7",
    "06": "邪魔くせえんだよ、ゴラァ！|Jamakusee n da yo, gorā!|Que estorvo, ô!|1.6",
    "07": "ふざけてんじゃねえぞ！|Fuzaketen ja nee zo!|Tá de brincadeira comigo?!|1.3",
    "08": "あっぶねえだろ、バカ野郎ォ！|Abbunee daro, bakayarō!|Perigoso, seu idiota!|1.7",
    "09": "くたばれやァ！|Kutabareyaa!|Vai à m***!|1.0",
    "10": "うせろやァ！|Useroyaa!|Some daqui!|0.9",
    "11": "邪魔すんなら、ぶっ潰すぞ！|Jama sun nara, buttsubusu zo!|Se atrapalhar, eu te esmago!|1.8",
    "12": "おっせえんだよォ！|Ossee n da yoo!|Lerdo demais!|1.1",
    "13": "どこ見て走ってんだ、ゴラァ！|Doko mite hashitten da, gorā!|Onde cê tá olhando, ô?!|1.8",
    "14": "ぶつけやがったなァ、上等じゃねえか！|Butsukeyagatta naa, jōtō ja nee ka!|Bateu em mim? Tá bom, então!|2.2",
    "15": "上等だァ、かかってこいや！|Jōtō daa, kakatte koi ya!|Beleza, vem!|1.6",
    "16": "ははっ、ざまあみろ！|Haha', zamā miro!|Haha, bem feito!|1.6",
    "17": "わりぃなぁ、お先ぃ！|Warii naa, osakii!|Foi maaal, vou na frente!|2.1",
    "19": "俺の道だ、どけゴラァ！|Ore no michi da, doke gorā!|A estrada é minha, sai, ô!|1.9",
    "20": "勝負だ、ゴラァ！|Shōbu da, gorā!|Vamos nessa, ô!|1.1",
    "22": "待てやゴラァ！|Mateya gorā!|Espera aí, ô!|1.0",
    "23": "ちっ、やっちまったか…|Chi', yacchimatta ka…|Tsc, me ferrei...|1.6",
    "24": "覚えてやがれ！|Oboete yagare!|Vou me lembrar disso!|1.1",
    "25": "くそがァ、やられた！|Kuso gaa, yarareta!|Droga, me pegou!|1.4",
    "27": "ちょい通せや、急いでんだよ。|Choi tōse ya, isoiden da yo.|Deixa passar, tô com pressa.|1.9",
    "28": "道空けろォ、デコトラ魂見せてやらァ！|Michi akeroo, dekotora damashii misete yaraa!|Abre caminho, vou mostrar a alma do Dekotora!|2.5",
    "30": "へっ、ありがとよぉ。助かったぜ。|He', arigatō yoo. Tasukatta ze.|Heh, valeu. Ajudou.|2.4",
}
# Old veteran: "washi", "-ja", "-nō", "-wai", calls the others "wakazō".
OYAJI = {
    "01": "どかんか、若造！|Dokan ka, wakazō!|Sai da frente, moleque!|1.7",
    "02": "邪魔じゃ、どかんか！|Jama ja, dokan ka!|Tá atrapalhando, sai!|1.5",
    "04": "すまんのう、通らせてもらうぞ。|Suman nō, tōrasete morau zo.|Com licença, vou passar.|2.1",
    "05": "前を空けてくれんかのう。|Mae o akete kuren ka nō.|Pode abrir a frente?|1.9",
    "06": "邪魔じゃと言うとるんじゃ！|Jama ja to iutoru n ja!|Tô dizendo que você atrapalha!|1.8",
    "07": "ふざけるでないわ！|Fuzakeru de nai wa!|Não brinque comigo!|1.3",
    "10": "消えんか、若いの！|Kien ka, wakai no!|Suma, moleque!|1.2",
    "11": "邪魔するなら、容赦はせんぞ。|Jama suru nara, yōsha wa sen zo.|Se atrapalhar, não terei piedade.|2.1",
    "12": "遅いのう。|Osoi nō.|Que lento.|1.0",
    "14": "ぶつけおったな…ただでは済まさんぞ！|Butsukeotta na… tada de wa sumasan zo!|Bateu em mim... isso não fica assim!|2.5",
    "15": "よかろう、かかってこい！|Yokarō, kakatte koi!|Muito bem, venha!|1.5",
    "17": "すまんのう、先に行かせてもらうぞ。|Suman nō, saki ni ikasete morau zo.|Desculpe, vou na frente.|2.5",
    "18": "遅すぎて話にならんのう。|Ososugite hanashi ni naran nō.|Tão lento que nem dá conversa.|2.1",
    "19": "この道はわしの道じゃ、邪魔するな！|Kono michi wa washi no michi ja, jama suru na!|Esta estrada é minha, não atrapalhe!|2.5",
    "20": "さて、勝負といこうか。|Sate, shōbu to ikō ka.|Bem, vamos ao duelo.|1.7",
    "21": "なんじゃ、もう終わりか？|Nan ja, mō owari ka?|Ué, já acabou?|1.4",
    "22": "待たんか、こら！|Matan ka, kora!|Espera aí, ô!|1.1",
    "23": "しまった…わしとしたことが…|Shimatta… washi to shita koto ga…|Droga... logo eu...|2.1",
    "24": "この借りは返すぞ、覚えておけ！|Kono kari wa kaesu zo, oboete oke!|Vou cobrar essa, guarde bem!|2.2",
    "25": "ぬう、抜かれたか！|Nuu, nukareta ka!|Hmm, me passou!|1.3",
    "26": "見事じゃ…今回はわしの負けじゃ。|Migoto ja… konkai wa washi no make ja.|Admirável... dessa vez eu perdi.|2.5",
    "27": "ちと通してくれんか、急いどるんじゃ。|Chito tōshite kuren ka, isoidoru n ja.|Deixa passar, tô com pressa.|2.4",
    "28": "道を空けい！デコトラの魂、見せてやるわい！|Michi o akei! Dekotora no tamashii, misete yaru wai!|Abram caminho! Vou mostrar a alma do Dekotora!|2.5",
    "30": "ありがとよ。助かったわい。|Arigatō yo. Tasukatta wai.|Obrigado. Ajudou.|2.3",
}
# Osaka trucker: real kansai-ben ("-ya", "-nen", "ōkini", "honma"), gruff low voice.
ANIKI = {
    "01": "どかんかい、ボケェ！|Dokan kai, bokē!|Sai da frente, seu pamonha!|1.8",
    "02": "邪魔や、どかんかい！|Jama ya, dokan kai!|Tá atrapalhando, sai!|1.4",
    "03": "死にたいんか、ワレ！|Shinitai n ka, ware!|Tá querendo morrer, ô?!|1.5",
    "04": "すんまへん、通らしてもらいまっせ。|Sunmahen, tōrashite moraimasse.|Com licença, vou passar.|2.1",
    "06": "邪魔やっちゅうねん！|Jama yattchū nen!|Tô falando que atrapalha!|1.3",
    "07": "なめとんのか、コラ！|Name ton no ka, kora!|Tá me tirando, ô?!|1.3",
    "08": "危ないやろ、アホンダラ！|Abunai yaro, ahondara!|Perigoso, seu besta!|1.6",
    "09": "いてもうたろか！|Itemōtaro ka!|Vou acabar com você!|1.1",
    "10": "どっか行けや！|Dokka ike ya!|Some daqui!|1.0",
    "12": "遅いんじゃ、ボケ！|Osoi n ja, boke!|Lerdo, seu tonto!|1.2",
    "13": "どこ見て走っとんねん！|Doko mite hashitton nen!|Onde cê tá olhando?!|1.6",
    "15": "上等や、かかってこんかい！|Jōtō ya, kakatte konkai!|Beleza, vem!|1.6",
    "16": "がははっ、ざまあ見さらせ！|Gahaha', zamā misarase!|Hahaha, bem feito!|1.9",
    "17": "すまんな、先行かしてもらうで。|Suman na, saki ikashite morau de.|Foi mal, vou na frente.|2.5",
    "20": "ほな、勝負や！|Hona, shōbu ya!|Então, vamos nessa!|1.1",
    "21": "なんや、もう終わりかいな？|Nan ya, mō owari kai na?|Ué, já acabou?|1.5",
    "23": "しもた、やってもうた…|Shimota, yatte mōta…|Droga, me ferrei...|1.7",
    "24": "覚えとけよ、ほんま！|Oboetoke yo, honma!|Vou me lembrar disso, viu!|1.4",
    "25": "くっそ、やられてもうた！|Kusso, yararete mōta!|Droga, me pegou!|1.5",
    "26": "見事や…今回はワシの負けや。|Migoto ya… konkai wa washi no make ya.|Admirável... dessa vez eu perdi.|2.5",
    "27": "ちょっと通してんか、急いでんねん。|Chotto tōshiten ka, isoiden nen.|Deixa passar, tô com pressa.|2.0",
    "28": "道空けんかい！デコトラ魂、見せたるわ！|Michi aken kai! Dekotora damashii, misetaru wa!|Abre caminho! Vou mostrar a alma do Dekotora!|2.5",
    "29": "ビビっとんのか？|Bibitton no ka?|Tá com medo?|1.0",
    "30": "おおきに。ほんま助かったわ。|Ōkini. Honma tasukatta wa.|Valeu. Ajudou de verdade.|2.5",
}
# Convoy big sister: "anta", "-kai", "-sa", "choito", gives the orders.
ANEGO = {
    "01": "どきなっ！|Dokina!|Sai da frente!|0.9",
    "02": "邪魔だよ、どきな！|Jama da yo, dokina!|Tá atrapalhando, sai!|1.3",
    "03": "死にたいのかい、あんた！|Shinitai no kai, anta!|Tá querendo morrer, seu...!|1.6",
    "04": "ちょいと失礼、通るよ。|Choito shitsurei, tōru yo.|Com licença, vou passar.|1.6",
    "06": "邪魔なんだよ、あんた！|Jama nan da yo, anta!|Você tá atrapalhando!|1.4",
    "07": "ふざけんじゃないよ！|Fuzaken ja nai yo!|Tá de brincadeira?!|1.2",
    "08": "危ないじゃないか、バカ！|Abunai ja nai ka, baka!|Perigoso, seu idiota!|1.5",
    "09": "くたばりな！|Kutabarina!|Vai à m***!|0.9",
    "10": "消えな！|Kiena!|Some daqui!|0.8",
    "12": "遅いねぇ、あんた！|Osoi nee, anta!|Que lerdeza, hein!|1.3",
    "13": "どこ見て運転してんだい！|Doko mite unten shiten dai!|Onde cê tá olhando?!|1.7",
    "15": "上等だよ、かかってきな！|Jōtō da yo, kakatte kina!|Beleza, vem!|1.5",
    "16": "あっはは、ざまあないね！|Ahhaha, zamā nai ne!|Haha, bem feito!|1.8",
    "17": "悪いねぇ、お先に失礼するよ。|Warui nee, osaki ni shitsurei suru yo.|Foi mal, vou na frente.|2.5",
    "20": "さあ、勝負だよ！|Saa, shōbu da yo!|Vamos nessa!|1.2",
    "21": "おや、もうおしまいかい？|Oya, mō oshimai kai?|Ora, já acabou?|1.5",
    "23": "しまった、やっちまったね…|Shimatta, yacchimatta ne…|Droga, me ferrei...|1.8",
    "24": "覚えときな！|Oboetokina!|Vou me lembrar disso!|1.0",
    "25": "くっ、やられたね！|Ku', yarareta ne!|Droga, me pegou!|1.2",
    "26": "見事だね…今回はあたしの負けさ。|Migoto da ne… konkai wa atashi no make sa.|Admirável... dessa vez eu perdi.|2.5",
    "27": "ちょいと通しとくれ、急いでるんだよ。|Choito tōshitokure, isoideru n da yo.|Deixa passar, tô com pressa.|2.2",
    "28": "道を空けな！デコトラ魂、見せてやるよ！|Michi o akena! Dekotora damashii, misete yaru yo!|Abre caminho! Vou mostrar a alma do Dekotora!|2.5",
    "29": "ビビってんのかい？|Bibitten no kai?|Tá com medo?|1.1",
    "30": "ありがとね、助かったよ。|Arigato ne, tasukatta yo.|Valeu, ajudou.|2.5",
}
VOICE_TEXT = {"boss_m50": SOMBER, "leader_m35": LEADER, "rookie_m18": ROOKIE,
              "yankii_m35": YANKII, "oyaji_m60": OYAJI, "aniki_m40": ANIKI, "anego_f30": ANEGO,
              "cool_f30": COOL, "fierce_f20": FIERCE, "gentle_f18": GENTLE}

# id, gender, age, band, archetype, wave, default taunt, chatty, timbre (pt-BR), Voice Design prompt (English)
VOICES = [
    ("yankii_m35", "m", 35, "adult", "yankii", 1, "15", 1.0,
     "Homem de uns 30 anos, voz GRAVE e ROUCA (outra pessoa, biblioteca do ElevenLabs, T-295); yankii de Kanto que arrasta as vogais e enrola o R ('gorā').",
     "Voice Library (T-295): voz 4YdULuX6cCG6iCRjMFZM da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("yankii_m20", "m", 20, "young", "yankii", 2, "15", 1.1,
     "Homem de 20 anos. Tenor RASGADO e meio anasalado, fica AGUDO quando grita, esquentado e impaciente.",
     "A 20-year-old Japanese man, raspy nasal tenor that cracks high when he yells, hot-headed young delinquent street racer. Native Japanese."),
    ("yankii_f22", "f", 22, "young", "yankii", 2, "15", 1.1,
     "Mulher de 22 anos. Contralto ROUCO de garota yankii (sukeban), fala arrastada e grossa, grito estridente.",
     "A 22-year-old Japanese woman, husky low raspy voice of a tough delinquent girl (sukeban), drawling and rough, piercing when she shouts. Native Japanese."),
    ("reigi_m30", "m", 30, "adult", "educado", 2, "29", 0.9,
     "Homem de 30 anos, voz limpa e bem articulada de locutor (biblioteca, T-295); keigo impecável, frio e irônico.",
     "Voice Library (T-295): voz NvSwc1Fm9CxYkup0obxp da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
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
     "Homem de verdade com uns 60 anos, voz grave, calma e firme (biblioteca, T-295); fala de velho ('washi', '-ja', '-wai').",
     "Voice Library (T-295): voz C6EwdDpfpjUWhKn1xeaG da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("oyaji_f60", "f", 60, "old", "veterano", 2, "15", 0.8,
     "Mulher de 60 anos. Contralto MADURO, levemente rouco, firme e calorosa; caminhoneira veterana que já viu tudo.",
     "A 60-year-old Japanese woman, mature warm contralto, slightly husky, firm and steady, a veteran female truck driver who has seen it all. Native Japanese."),
    ("anego_f30", "f", 30, "adult", "durona", 1, "29", 1.0,
     "Mulher de 30 anos, voz aberta e expressiva (atriz da biblioteca, T-295); a irmã mais velha que manda no comboio ('anta', '-kai').",
     "Voice Library (T-295): voz ugYcuAusTuWCSOpJD0Xd da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("aniki_m40", "m", 40, "adult", "durona", 2, "15", 1.0,
     "Caminhoneiro de Osaka de uns 40 anos, voz grossa e rude (biblioteca, falante nativo de Kansai, T-295); kansai-ben, ri alto.",
     "Voice Library (T-295): voz OixLI492Bx532sSKQRim da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    # T-292 (wave 3): original voices in a dramatic anime-like tone, described only by tone and archetype.
    ("boss_m50", "m", 50, "old", "educado", 3, "29", 0.8,
     "Vilão SOMBRIO: voz forte e pesada (biblioteca, T-295), fala LENTA e arrogante, ameaça sem gritar.",
     "Voice Library (T-295): voz TlxVR97quVHvTxE8Qkcm da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("leader_m35", "m", 35, "adult", "veterano", 3, "15", 0.7,
     "LÍDER calmo e frio: voz grave e baixa (biblioteca, T-295), monótono, frases curtas, nunca levanta a voz.",
     "Voice Library (T-295): voz KJje3wzepLiSIQjVGCB6 da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("rookie_m18", "m", 18, "young", "yankii", 3, "15", 1.2,
     "NOVATO: rapaz jovem de voz clara (biblioteca, T-295), fala de calouro ('-ssu', 'senpai'), grita com garra, teimoso.",
     "Voice Library (T-295): voz F8ocrZHRdjmRh0HR6mJL da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("cool_f30", "f", 30, "adult", "veterano", 3, "15", 0.8,
     "Mulher de 30 anos CALMA, serena e fria: voz baixa, séria e contida (biblioteca, T-295), pouca emoção.",
     "Voice Library (T-295): voz ioLsi3BGjCKHDhF2fNod da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
    ("fierce_f20", "f", 20, "young", "durona", 3, "29", 1.1,
     "Mulher de 20 anos. FORTE e expressiva: voz clara e firme, brava e decidida, explode quando fica com raiva, ousada, grita com energia (T-292).",
     "A 20-year-old Japanese young woman, strong clear expressive voice, fiery, quick-tempered and decisive, shouts with energy when angry, bold and determined, Japanese anime-style delivery. Native Japanese."),
    ("gentle_f18", "f", 18, "young", "educado", 3, "15", 0.8,
     "Mulher jovem TÍMIDA e gentil: voz suave e natural, não infantil (biblioteca, T-295), keigo com hesitação.",
     "Voice Library (T-295): voz K4K6BTclwhxowAzvqVs9 da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md)."),
]


# T-375: these 17 voices are the PLAYER voices (uso = "jogador": the player picks one for Kaito/Aiko in the garage).
# Traits for the matrix "quem é diferente de quem" (pitch relative to the gender): id -> (pitch, rhythm, dialect).
TRAITS = {
    "yankii_m35": ("grave", "medio", "padrao"), "yankii_m20": ("agudo", "rapido", "padrao"),
    "yankii_f22": ("grave", "medio", "padrao"), "reigi_m30": ("medio", "medio", "padrao"),
    "reigi_f32": ("medio", "medio", "padrao"), "kozo_m19": ("agudo", "rapido", "padrao"),
    "kozo_f18": ("agudo", "rapido", "padrao"), "oyaji_m60": ("grave", "lento", "padrao"),
    "oyaji_f60": ("grave", "lento", "padrao"), "anego_f30": ("medio", "medio", "padrao"),
    "aniki_m40": ("grave", "medio", "kansai"), "boss_m50": ("grave", "lento", "padrao"),
    "leader_m35": ("grave", "lento", "padrao"), "rookie_m18": ("medio", "rapido", "padrao"),
    "cool_f30": ("grave", "lento", "padrao"), "fierce_f20": ("medio", "rapido", "padrao"),
    "gentle_f18": ("medio", "lento", "padrao"),
}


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
        ov = VOICE_TEXT.get(vid, POLITE if arch == "educado" else {})
        extra = sorted(set(ov) - set(PROFILES[arch]))
        assert not extra, "%s: texto para falas fora do perfil %s" % (vid, extra)
        ov_txt = "{}" if not ov else "{\n" + ",\n".join("%s: %s" % (q(k), q(v)) for k, v in sorted(ov.items())) + "\n}"
        rd = {k: v for k, v in real.get(vid, {}).items() if k in PROFILES[arch]}
        rd_txt = "{}" if not rd else "{\n" + ",\n".join("%s: %s" % (q(k), repr(float(v))) for k, v in sorted(rd.items())) + "\n}"
        write(os.path.join(ROOT, "voices", "%s.tres" % vid), "VoiceDef", "voice_def.gd", [
            "id = %s" % q(vid), "gender = %s" % q(g), "age = %d" % age, "age_band = %s" % q(band),
            "archetype = %s" % q(arch), "wave = %d" % wave, "lines = %s" % psa(PROFILES[arch]),
            "default_taunt = %s" % q(taunt), "chatty = %s" % chatty, "timbre_pt = %s" % q(timbre),
            "design_prompt = %s" % q(prompt), "overrides = %s" % ov_txt, "audio_durations = %s" % rd_txt,
            'uso = "jogador"', "pitch = %s" % q(TRAITS[vid][0]), "rhythm = %s" % q(TRAITS[vid][1]),
            "dialect = %s" % q(TRAITS[vid][2])])
    ch = "{\n" + ",\n".join("%s: %s" % (q(k), v) for k, v in CHANCES.items()) + "\n}"
    write(os.path.join(ROOT, "voice_rules.tres"), "VoiceRules", "voice_rules.gd",
          ["duel_range_m = 700.0", "chances = %s" % ch])   # T-461 duel range (was hand-written; T-606 keeps it here)
    print("T276_DATA lines=%d voices=%d audio_durations=%d" % (len(LINES), len(VOICES),
                                                                sum(len(v) for v in real.values())))


if __name__ == "__main__":
    main()
