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
    "17": "先に行かせてもらう。|Saki ni ikasete morau.|Vou na frente.|1.4",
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
    "01": "どけどけーっ！|Dokedoke!|Sai, sai da frente!|1.0",
    "02": "邪魔だ、どいてくれ！|Jama da, doite kure!|Tá atrapalhando, sai!|1.3",
    "03": "危ねえだろ、死にてえのか！|Abunee daro, shinitee no ka!|Perigoso! Quer morrer?!|1.8",
    "07": "ふざけんなよ！|Fuzaken'na yo!|Tá de brincadeira?!|1.0",
    "09": "くたばれーっ！|Kutabare!|Vai à m***!|1.0",
    "10": "どけって言ってんだろ！|Doke tte itten daro!|Eu falei pra sair!|1.4",
    "11": "邪魔するなら、ぶっ飛ばすぞ！|Jama suru nara, buttobasu zo!|Se atrapalhar, eu te arrebento!|1.9",
    "12": "おっせえんだよ！|Osseen da yo!|Lento demais!|1.0",
    "14": "やりやがったな！倍にして返してやる！|Yariyagatta na! Bai ni shite kaeshite yaru!|Fez isso? Vou devolver em dobro!|2.3",
    "16": "へへっ、ざまあみろ！|Hehe', zamā miro!|Hehe, bem feito!|1.4",
    "17": "わりいな、先に行かせてもらうぜ！|Warii na, saki ni ikasete morau ze!|Foi mal, vou na frente!|2.0",
    "19": "この道は譲らねえ！|Kono michi wa yuzuranee!|Essa estrada eu não cedo!|1.6",
    "20": "よっしゃあ、勝負だ！|Yosshaa, shōbu da!|Bora, vamos nessa!|1.3",
    "22": "待ちやがれ、この野郎！|Machiyagare, kono yarō!|Espera aí, seu...!|1.4",
    "23": "しまった…けど、まだまだぁ！|Shimatta… kedo, mada madaa!|Droga... mas ainda não acabou!|2.0",
    "24": "次は絶対負けねえからな！|Tsugi wa zettai makenee kara na!|Na próxima eu não perco de jeito nenhum!|1.8",
    "25": "くそっ、抜かれた！|Kuso', nukareta!|Droga, me passou!|1.1",
    "28": "道を空けろ！デコトラ魂、見せてやるぜ！|Michi o akero! Dekotora damashii, misete yaru ze!|Abre caminho! Vou mostrar a alma do Dekotora!|2.5",
    "30": "サンキュー、助かったぜ！|Sankyū, tasukatta ze!|Valeu, ajudou!|1.5",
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
VOICE_TEXT = {"boss_m50": SOMBER, "leader_m35": LEADER, "rookie_m18": ROOKIE,
              "cool_f30": COOL, "fierce_f20": FIERCE, "gentle_f18": GENTLE}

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
    # T-292 (wave 3): original voices in a dramatic anime-like tone, described only by tone and archetype.
    ("boss_m50", "m", 50, "old", "educado", 3, "29", 0.8,
     "Homem de 50 anos. Vilão SOMBRIO: baixo-barítono muito grave e imponente, fala LENTA e pausada, arrogante, ameaça sem gritar; olha todo mundo de cima (T-292).",
     "A 50-year-old Japanese man, very deep, dark and imposing bass-baritone with a slight gravelly resonance, speaks slowly and deliberately with cold arrogance and quiet menace, a powerful villain who looks down on everyone, dramatic Japanese anime-style delivery. Native Japanese."),
    ("leader_m35", "m", 35, "adult", "veterano", 3, "15", 0.7,
     "Homem de 35 anos. LÍDER calmo e frio: barítono baixo, monótono, quase sem emoção, frases curtas e medidas, autoridade total, nunca levanta a voz (T-292).",
     "A 35-year-old Japanese man, low calm baritone, cold, flat and monotone, almost emotionless, speaks in short measured sentences with absolute authority, a detached leader who never raises his voice, dramatic Japanese anime-style delivery. Native Japanese."),
    ("rookie_m18", "m", 18, "young", "yankii", 3, "15", 1.2,
     "Homem de 18 anos. NOVATO enérgico: tenor jovem e brilhante, fala ALTO e GRITA com garra, determinado e teimoso, impulsivo, não aceita perder (T-292).",
     "An 18-year-old Japanese young man with a clearly male, mid-range youthful tenor voice (not a child, not a boy, not high-pitched), energetic, loud, passionate and stubborn, raises his voice with fiery determination, an impulsive hot-blooded rookie truck driver who hates to lose, Japanese anime-style delivery. Native Japanese."),
    ("cool_f30", "f", 30, "adult", "veterano", 3, "15", 0.8,
     "Mulher de 30 anos. CALMA, serena e fria: voz média-grave, séria e contida, fala devagar e por igual, pouca emoção, elegância fria; nada sensual (T-292).",
     "A 30-year-old Japanese woman, calm, serene and cool mid-low voice, serious and composed, quiet cold elegance, speaks slowly and evenly with little emotion, Japanese anime-style delivery. Natural speaking voice, not breathy, not seductive. Native Japanese."),
    ("fierce_f20", "f", 20, "young", "durona", 3, "29", 1.1,
     "Mulher de 20 anos. FORTE e expressiva: voz clara e firme, brava e decidida, explode quando fica com raiva, ousada, grita com energia (T-292).",
     "A 20-year-old Japanese young woman, strong clear expressive voice, fiery, quick-tempered and decisive, shouts with energy when angry, bold and determined, Japanese anime-style delivery. Native Japanese."),
    ("gentle_f18", "f", 18, "young", "educado", 3, "15", 0.8,
     "Mulher de 18 anos. TÍMIDA e gentil: voz suave, baixa e delicada, fala educada (keigo simples) com um pouco de hesitação, doce; nunca grita de verdade (T-292).",
     "An 18-year-old Japanese young woman, soft, gentle and delicate voice at a natural medium pitch (not childish, not squeaky, not high-pitched), shy and timid, speaks quietly and politely with a little hesitation, kind and calm, Japanese anime-style delivery. Native Japanese."),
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
            "design_prompt = %s" % q(prompt), "overrides = %s" % ov_txt, "audio_durations = %s" % rd_txt])
    ch = "{\n" + ",\n".join("%s: %s" % (q(k), v) for k, v in CHANCES.items()) + "\n}"
    write(os.path.join(ROOT, "voice_rules.tres"), "VoiceRules", "voice_rules.gd", ["chances = %s" % ch])
    print("T276_DATA lines=%d voices=%d audio_durations=%d" % (len(LINES), len(VOICES),
                                                                sum(len(v) for v in real.values())))


if __name__ == "__main__":
    main()
