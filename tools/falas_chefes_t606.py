# -*- coding: utf-8 -*-
"""T-606 (PROMPT 32 Parte 2, etapa 2): falas NOVAS dos 7 chefes ligadas ao comportamento da corrida intensa.

Fonte única destas falas; tools/falas_chefes_t394.py junta com as da T-394 (mesmo formato, mesma voz de cada chefe) e
tools/gen_vozes_chefes_t394.py grava falas.tres + docs/audio_falas_chefes_t394.csv. Todo japonês daqui é PENDENTE DE
REVISÃO DE NATIVO (docs/REVISAO_JAPONES.md). Regras: sem ofensa a raça, etnia, religião ou grupo; sem palavrão extremo;
0,6 a 2,5 s; pt-BR sem palavra de gênero para o jogador.

Situações novas (VoiceOwnLine.SITUATIONS):
  chase   o jogador abriu distância na frente e ele vai atrás ("não foge")           -> chase_start
  contact ele tinha perdido contato e voltou a encostar                              -> recovered_contact
  sign    a ASSINATURA dele na pista (o gatilho muda por chefe, TRIGGERS_BY_VOICE)
  horn    reação à sua buzina/farol: irrita (esquentado/provocador) ou ignora (frio/preciso)
  adapt   percebeu o lado por onde você sempre passa (avisa ANTES de reagir: "não lê a mente")
Os gatilhos são emitidos pelo cérebro de disputa (DisputeBrain / DisputeVoice) só com `ritmo_disputa` ligado.

Linha: (id, marcação v3, japonês, romaji, pt-BR, en, tom, intensidade 1-3, forte, direção)
"""

SITUATION_PT = {
    "chase": "você abriu distância: ele vai atrás", "contact": "voltou a encostar em você",
    "sign": "assinatura dele na pista", "horn": "reação à sua buzina e farol",
    "adapt": "percebeu o seu lado de ultrapassagem",
}

# gatilho padrão de cada id (o mesmo em todas as vozes); sign_* e horn_* mudam por voz
TRIGGERS = {
    "chase_1": ["chase_start"], "chase_2": ["chase_start"],
    "contact_1": ["recovered_contact"], "contact_2": ["recovered_contact"],
    "sign_1": [], "sign_2": [], "horn_1": [], "horn_2": [],
    "adapt_1": ["adapt_left"], "adapt_2": ["adapt_right"],
}

SIGN = {"chefe_01": "door_closed", "chefe_02": "vanish_mirror", "chefe_03": "shove_given", "chefe_04": "risk_taken",
        "chefe_05": "punish_error", "chefe_06": "adapt_noticed", "chefe_07": "phase_two"}
HORN = {"chefe_01": ["horn_ignored"], "chefe_02": ["horn_annoyed"], "chefe_03": ["horn_annoyed"],
        "chefe_04": ["horn_annoyed"], "chefe_05": ["horn_ignored"], "chefe_06": ["horn_ignored"],
        "chefe_07": ["horn_annoyed"]}

TRIGGERS_BY_VOICE = {}
for _v, _t in SIGN.items():
    TRIGGERS_BY_VOICE[_v] = {"sign_1": [_t], "sign_2": [_t], "horn_1": list(HORN[_v])}
TRIGGERS_BY_VOICE["chefe_07"]["horn_2"] = ["horn_ignored"]       # Daichi: provoca na 1a fase, frio na 2a

# Gatilho novo que a voz não tem fala própria = fala de uma situação parecida que ela JÁ tem (sem áudio novo).
GENERIC = {
    "door_closed": ["taunt_3"], "vanish_mirror": ["contact_1", "contact_2"], "shove_given": ["taunt_3"],
    "risk_taken": ["pass_1", "pass_2"], "punish_error": ["taunt_2"], "adapt_noticed": ["taunt_1"],
    "phase_two": ["boost_1"], "horn_annoyed": ["horn_1"], "horn_ignored": ["horn_1"],
}
NEW_TRIGGERS = ["chase_start", "recovered_contact", "door_closed", "vanish_mirror", "shove_given", "risk_taken",
                "punish_error", "adapt_noticed", "adapt_left", "adapt_right", "phase_two", "horn_annoyed", "horn_ignored"]

LINES = {
    # Daigo Tanaka: kansai-ben, orgulhoso; na pista é "O muro" (fecha a porta), frio com a buzina.
    "chefe_01": [
        ("chase_1", "shouting", "逃がさへんで、待たんかい！", "Nigasahen de, matan kai!",
         "Não vai fugir, espera aí!", "You're not getting away, wait up!", "G", 2, False,
         "grita do peito, kansai rápido, pisando fundo"),
        ("chase_2", "determined", "オレの龍は、獲物を逃がさへん！", "Ore no ryū wa, emono o nigasahen!",
         "O meu dragão não deixa a presa fugir!", "My dragon never lets its prey escape!", "C", 2, False,
         "firme, sorriso de caçador"),
        ("contact_1", "laughs", "ほら、追いついたで！", "Hora, oitsuita de!",
         "Viu? Te alcancei!", "See? I caught up!", "C", 2, False,
         "ri curto, satisfeito"),
        ("contact_2", "mockingly", "背中、丸見えやで！", "Senaka, marumie ya de!",
         "Tô vendo as suas costas!", "I can see your back!", "D", 2, False,
         "deboche alto, colado atrás"),
        ("sign_1", "firmly", "ここは通行止めや！", "Koko wa tsūkōdome ya!",
         "Aqui tá fechado!", "Road closed!", "C", 2, False,
         "seco e orgulhoso, como quem bate a porta"),
        ("sign_2", "laughs", "扉は閉めたで、残念！", "Tobira wa shimeta de, zannen!",
         "Fechei a porta, que pena!", "Door's shut. Too bad!", "D", 2, False,
         "rindo, cantado no zannen"),
        ("horn_1", "laughs", "そんなクラクション、効かへんわ！", "Sonna kurakushon, kikahen wa!",
         "Essa buzina não me assusta!", "That horn doesn't scare me!", "D", 1, False,
         "ri de desdém, não se abala"),
        ("adapt_1", "mockingly", "また左か？読めとるで！", "Mata hidari ka? Yometoru de!",
         "De novo pela esquerda? Já saquei!", "Left again? I see it coming!", "D", 2, False,
         "esperto, como quem pegou o truque"),
        ("adapt_2", "mockingly", "右ばっかりやな、ワンパターンや！", "Migi bakkari ya na, wanpatān ya!",
         "Sempre pela direita, que manjado!", "Always the right. So predictable!", "D", 2, False,
         "debochado, arrasta o na"),
    ],
    # Reika Nakamura: teatral, atashi; na pista "A assombração" (cola e some do retrovisor), a buzina a irrita.
    "chefe_02": [
        ("chase_1", "mischievously", "逃げても無駄だよ？", "Nigete mo muda da yo?",
         "Fugir não adianta, sabia?", "Running is pointless, you know?", "C", 2, False,
         "provocante, sobe no fim"),
        ("chase_2", "shouting", "ちょっと、待ちなさいよ！", "Chotto, machinasai yo!",
         "Ei, espera aí!", "Hey, wait up!", "G", 2, False,
         "mandona, meio irritada"),
        ("contact_1", "laughs", "見ーつけた！", "Mītsuketa!",
         "Achei você!", "Found you!", "D", 2, False,
         "esconde-esconde, cantado e assustador"),
        ("contact_2", "whispers", "ほら、すぐ後ろにいるよ。", "Hora, sugu ushiro ni iru yo.",
         "Olha, tô logo atrás.", "Look, I'm right behind you.", "C", 1, False,
         "sussurrado, fantasma no ouvido"),
        ("sign_1", "whispers", "ミラーから消えてあげる。", "Mirā kara kiete ageru.",
         "Vou sumir do seu retrovisor.", "I'll vanish from your mirror.", "C", 1, False,
         "sussurro teatral, sorrindo"),
        ("sign_2", "mischievously", "鬼火は背後から来るの。", "Onibi wa haigo kara kuru no.",
         "O fogo-fátuo vem por trás.", "The will-o'-wisp comes from behind.", "C", 2, False,
         "história de fantasma, devagar no fim"),
        ("horn_1", "angry", "うるさい！耳障りなんだけど！", "Urusai! Mimizawari nan da kedo!",
         "Que barulho! Que irritante!", "So loud! That's annoying!", "G", 2, False,
         "explode de verdade, a buzina tira ela do sério"),
        ("adapt_1", "mockingly", "また左？バレバレだよ。", "Mata hidari? Barebare da yo.",
         "De novo pela esquerda? Tá na cara.", "Left again? So obvious.", "D", 2, False,
         "debochada, revira os olhos"),
        ("adapt_2", "mockingly", "右ばっかり。つまんない！", "Migi bakkari. Tsumannai!",
         "Só pela direita. Que tédio!", "Always the right. Boring!", "D", 2, False,
         "entediada e teatral"),
    ],
    # Takeshi Mori: velho caminhoneiro (washi, ja, nō); na pista "O touro" (empurra com o peso), provocador.
    "chefe_03": [
        ("chase_1", "chuckles", "逃げ足は速いのう。", "Nigeashi wa hayai nō.",
         "Rápido pra fugir, hein.", "Quick to run away, eh?", "D", 1, False,
         "ri pelo nariz, sem pressa"),
        ("chase_2", "firmly", "待て待て、まだ走れるぞ！", "Mate mate, mada hashireru zo!",
         "Espera, ainda tenho fôlego!", "Wait, I've still got legs!", "C", 2, False,
         "teimoso, sobe o volume"),
        ("contact_1", "laughs", "ほっほ、追いついたわい！", "Hohho, oitsuita wai!",
         "Ho-ho, te alcancei!", "Ho-ho, caught up!", "D", 2, False,
         "risada de bonachão"),
        ("contact_2", "warmly", "年寄りをなめるでないぞ。", "Toshiyori o nameru de nai zo.",
         "Não subestime um velho.", "Don't underestimate an old man.", "C", 2, False,
         "conselho de avô, com orgulho"),
        ("sign_1", "laughs", "どすこい！重さが違うわい！", "Dosukoi! Omosa ga chigau wai!",
         "Dosukoi! O peso é outro!", "Dosukoi! I'm heavier!", "D", 3, False,
         "grito de sumô e risada, empurrando"),
        ("sign_2", "shouting", "鉄龍丸の体当たりじゃ！", "Tetsuryū-maru no taiatari ja!",
         "Trombada do Tetsuryū-maru!", "Tetsuryu-maru body slam!", "G", 3, False,
         "grito de guerra, peito estufado"),
        ("horn_1", "annoyed", "やかましいのう、若いの！", "Yakamashii nō, wakai no!",
         "Que barulheira, jovem!", "So noisy, youngster!", "G", 2, False,
         "ranzinza, mas se diverte"),
        ("adapt_1", "chuckles", "また左か。読めとるわい。", "Mata hidari ka. Yometoru wai.",
         "De novo pela esquerda. Já sei.", "Left again. I can read that.", "D", 1, False,
         "ri de leve, esperto"),
        ("adapt_2", "chuckles", "右ばかりじゃのう、ふむ。", "Migi bakari ja nō, fumu.",
         "Sempre pela direita, hmm.", "Always the right side, hmm.", "D", 1, False,
         "pensativo, coça o queixo"),
    ],
    # Ren Kurogane: jovem convencido (ore, ssho, maji); na pista "O relâmpago" (passa no risco), buzina o deixa pior.
    "chefe_04": [
        ("chase_1", "excited", "逃がすかよ、追いつくぜ！", "Nigasu ka yo, oitsuku ze!",
         "Não vai fugir, eu te alcanço!", "No escape, I'm catching up!", "C", 2, False,
         "acelerado, empolgado"),
        ("chase_2", "laughs", "鬼ごっこ？乗ったぜ！", "Onigokko? Notta ze!",
         "Pega-pega? Tô dentro!", "Tag? I'm in!", "D", 2, False,
         "rindo, adora a brincadeira"),
        ("contact_1", "excited", "はい、追いついたー！", "Hai, oitsuitā!",
         "Pronto, alcancei!", "Aaand caught up!", "D", 2, False,
         "cantado, arrasta o fim"),
        ("contact_2", "confident", "背中、もらったぜ。", "Senaka, moratta ze.",
         "As suas costas são minhas.", "Your back is mine.", "C", 2, False,
         "baixo e convencido"),
        ("sign_1", "shouting", "ギリギリ最高ォ！", "Girigiri saikō!",
         "No limite é demais!", "Right on the edge, awesome!", "G", 3, False,
         "grito de adrenalina"),
        ("sign_2", "laughs", "今の見た？ノーブレーキだぜ！", "Ima no mita? Nō burēki da ze!",
         "Viu essa? Sem freio!", "See that? No brakes!", "D", 2, False,
         "rindo de nervoso e orgulho"),
        ("horn_1", "angry", "うっせえ！ビビるかよ！", "Ussē! Biburu ka yo!",
         "Fica quieto! Não tenho medo!", "Shut up! You don't scare me!", "G", 2, False,
         "irritado, pisa mais fundo"),
        ("adapt_1", "mockingly", "また左？ワンパターンじゃん！", "Mata hidari? Wanpatān jan!",
         "De novo pela esquerda? Manjado!", "Left again? Same old trick!", "D", 2, False,
         "debochado e rápido"),
        ("adapt_2", "mockingly", "右から来んの、バレてるって！", "Migi kara kun no, bareteru tte!",
         "Vem pela direita, eu já saquei!", "Coming on the right? I know!", "D", 2, False,
         "esperto, rindo"),
    ],
    # Miyuki Kanzaki: Kyoto leve, educada e fria; na pista "A precisa" (pune o seu erro), ignora a buzina.
    "chefe_05": [
        ("chase_1", "calmly", "お待ちやす、踊りはまだどす。", "Omachiyasu, odori wa mada dosu.",
         "Espere, a dança ainda não acabou.", "Wait, the dance isn't over.", "E", 1, False,
         "devagar e cortês, sem pressa"),
        ("chase_2", "sweetly", "そない急いで、どこ行かはるの？", "Sonai isoide, doko ikaharu no?",
         "Com tanta pressa, vai aonde?", "Where are you off to in such a hurry?", "E", 1, False,
         "doce, ironia leve"),
        ("contact_1", "softly", "ほら、すぐお隣どすえ。", "Hora, sugu otonari dosu e.",
         "Olha, estou bem ao lado.", "Look, I'm right beside you.", "E", 1, False,
         "quase sussurrado, gentil demais"),
        ("contact_2", "teasing", "追いつきましたえ。", "Oitsukimashita e.",
         "Alcancei.", "I've caught up.", "E", 1, False,
         "sorriso na voz"),
        ("sign_1", "coldly", "その隙、いただきます。", "Sono suki, itadakimasu.",
         "Essa brecha é minha.", "I'll take that opening.", "F", 2, False,
         "fria e exata, a lâmina por trás do leque"),
        ("sign_2", "coldly", "間違えはりましたな。", "Machigae harimashita na.",
         "Errou, não foi?", "You slipped, didn't you?", "F", 2, False,
         "calma, pune sem levantar a voz"),
        ("horn_1", "calmly", "騒がしいお方やこと。", "Sawagashii okata ya koto.",
         "Que pessoa barulhenta.", "What a noisy one.", "E", 1, False,
         "ignora com elegância"),
        ("adapt_1", "softly", "また左どすか。覚えましたえ。", "Mata hidari dosu ka. Oboemashita e.",
         "Pela esquerda de novo? Já aprendi.", "The left again? I've learned that.", "E", 1, False,
         "suave, avisa com educação"),
        ("adapt_2", "softly", "右がお好きなんどすな。", "Migi ga osuki nan dosu na.",
         "Gosta mesmo da direita.", "You do like the right side.", "E", 1, False,
         "observadora, doce"),
    ],
    # Renji Kuroda: executivo, keigo frio; na pista "O executivo" (a adaptação mais forte), ignora a buzina.
    "chefe_06": [
        ("chase_1", "coldly", "逃げても、損をするだけです。", "Nigete mo, son o suru dake desu.",
         "Fugir só dá prejuízo.", "Running away is just a loss.", "F", 1, False,
         "frio, tom de reunião"),
        ("chase_2", "dryly", "追跡を開始します。", "Tsuiseki o kaishi shimasu.",
         "Iniciando a perseguição.", "Commencing pursuit.", "F", 1, False,
         "seco, como um anúncio"),
        ("contact_1", "calmly", "予定どおり、追いつきました。", "Yotei dōri, oitsukimashita.",
         "Como previsto, alcancei.", "As planned, I've caught up.", "F", 1, False,
         "sem emoção, relatório"),
        ("contact_2", "coldly", "ここから回収します。", "Koko kara kaishū shimasu.",
         "Agora eu recupero o investimento.", "Now I collect.", "F", 2, False,
         "ameaça educada"),
        ("sign_1", "dryly", "あなたの手口は、分析済みです。", "Anata no teguchi wa, bunsekizumi desu.",
         "O seu método já foi analisado.", "Your methods have been analyzed.", "F", 2, False,
         "seco, um degrau mais grave no fim"),
        ("sign_2", "coldly", "データは揃いました。", "Dēta wa soroimashita.",
         "Os dados estão completos.", "The data is complete.", "F", 2, False,
         "frio, sentença"),
        ("horn_1", "dryly", "雑音は、議事録に残しません。", "Zatsuon wa, gijiroku ni nokoshimasen.",
         "Ruído não entra na ata.", "Noise doesn't go in the minutes.", "E", 1, False,
         "ignora, ironia de escritório"),
        ("adapt_1", "dryly", "また左ですか。想定内です。", "Mata hidari desu ka. Sōteinai desu.",
         "Esquerda de novo? Previsto.", "The left again? As expected.", "F", 1, False,
         "monótono, sem surpresa"),
        ("adapt_2", "dryly", "右からですね。対策済みです。", "Migi kara desu ne. Taisakuzumi desu.",
         "Pela direita, não é? Já tenho a resposta.", "From the right? Countermeasure ready.", "F", 1, False,
         "seco, confirma um item da pauta"),
    ],
    # Daichi Shirogane: o Oyabun (washi, ja, nō); provoca na 1a fase, frio na 2a (aos 60% do trecho).
    "chefe_07": [
        ("chase_1", "slowly", "逃げ切れると思うたか。", "Nigekireru to omōta ka.",
         "Achou que ia escapar?", "You thought you could escape?", "F", 2, False,
         "devagar, voz de sentença"),
        ("chase_2", "threatening", "ワシからは、逃げられん。", "Washi kara wa, nigeraren.",
         "De mim ninguém foge.", "Nobody escapes me.", "F", 2, False,
         "grave e baixo, ameaça calma"),
        ("contact_1", "coldly", "追いついたぞ。覚悟せい。", "Oitsuita zo. Kakugo sei.",
         "Te alcancei. Prepare-se.", "Caught you. Brace yourself.", "F", 2, False,
         "frio, pausa no meio"),
        ("contact_2", "chuckles", "背中が震えとるのう。", "Senaka ga furuetoru nō.",
         "As suas costas estão tremendo.", "Your back is trembling.", "D", 2, False,
         "ri baixo, intimida"),
        ("sign_1", "slowly", "遊びは終わりじゃ。", "Asobi wa owari ja.",
         "A brincadeira acabou.", "Playtime is over.", "F", 3, False,
         "muito devagar, a segunda fase começa aqui"),
        ("sign_2", "firmly", "ここからが、本当の王の道じゃ。", "Koko kara ga, hontō no ō no michi ja.",
         "Agora começa o verdadeiro caminho do rei.", "Now begins the true king's road.", "F", 3, False,
         "firme, cada palavra pesa"),
        ("horn_1", "threatening", "クラクションか…いい度胸じゃ。", "Kurakushon ka… ii dokyō ja.",
         "Buzina? Que coragem.", "A horn? Bold.", "F", 3, False,
         "pausa longa, depois a ameaça"),
        ("horn_2", "coldly", "吠えるだけなら、犬でもできる。", "Hoeru dake nara, inu demo dekiru.",
         "Latir até cachorro sabe.", "Any dog can bark.", "F", 2, False,
         "gelado, na segunda fase nada o abala"),
        ("adapt_1", "slowly", "また左か。見えとるぞ。", "Mata hidari ka. Mietoru zo.",
         "Esquerda de novo. Estou vendo.", "Left again. I see it.", "F", 2, False,
         "calmo, olha pelo retrovisor"),
        ("adapt_2", "slowly", "右から来るのは、お見通しじゃ。", "Migi kara kuru no wa, omitōshi ja.",
         "Que vem pela direita, eu já sei.", "I saw your right-side move coming.", "F", 2, False,
         "sentença, sem pressa"),
    ],
}


def triggers_of(vid, lid, base_triggers):
    """Gatilhos da fala `lid` da voz `vid`: os da T-394 (base_triggers[lid]) ou os desta tarefa, mais os gatilhos novos
    que a voz não tem com fala própria (GENERIC: reaproveita uma fala parecida que ela já tem, sem áudio novo)."""
    own = {r[0] for r in LINES.get(vid, [])}
    per = TRIGGERS_BY_VOICE.get(vid, {})
    out = list(per.get(lid, base_triggers.get(lid, [])))
    covered = set()
    for l2 in own:
        covered.update(per.get(l2, TRIGGERS.get(l2, [])))
    for trig in NEW_TRIGGERS:
        if trig in covered:
            continue
        if lid in GENERIC.get(trig, []) and trig not in out:
            out.append(trig)
    return out
