# -*- coding: utf-8 -*-
"""T-369: a HISTÓRIA da Campanha (capítulo 1, Kantō): 7 chefes, a Dinastia Cromada.

FONTE dos diálogos. Lido por tools/gen_t313_campaign.py (que grava os .tres e os textos pt-BR/en).
Cada fala: (quem, expressão, voz, pt-BR, en). quem = rival | player.
  expressão do rival: taunt (sorriso de quem ganha), angry, confident (rosto calmo/sério), talk (falando)
  expressão do jogador (protagonista escolhido): confident (calmo), talk, win, angry, lose
  voz = fala de voz EXISTENTE da voz do chefe (VoiceBank) com o mesmo sentido ("" = só texto).
Etapa: intro (antes da corrida), react_win (logo ao ganhar, na tela de resultado: chefe BRAVO e depois SÉRIO, "nos vemos de
novo"), win (história depois, na tela da Campanha), react_lose (ao perder, na tela de resultado), lose (depois).

Enredo: sete reis dominam sete trechos da estrada de Kantō, a Dinastia Cromada. O mecânico Oyassan foi um dos Sete e saiu
quando o Shishido, o Oyabun, transformou a estrada em negócio. O jogador (aprendiz do Oyassan) derruba os reis um a um até o topo.
Linhas SEM palavra de gênero para o jogador (o protagonista pode ser homem ou mulher).
Números (Fama, prêmios) = PROPOSTA (docs/BALANCEAMENTO.md).
"""

STAGES = [
    {   # 1 ------------------------------------------------------------------ Ryū, o Dragão de Naniwa (o chefe que já existia)
        "id": "ch1_boss_ryu", "number": 1, "boss": True, "route": "kanto_3_mountain", "rival": "boss_kanto", "time": "night",
        "fame": 0, "money": 30000, "fame_rw": 15,
        "part": "mural_ryu_naniwa,rearpaint_ryu_naniwa,mural_ryu_t337,rearpaint_ryu_t337,roofpaint_ryu_t337",
        "from": "Hakone", "to": "Kofu", "legacy": "kanto_3_mountain",
        "intro": [
            ("rival", "taunt", "07", "Hã? Vou correr com uma criança dessas?!", "Huh? You want ME to race a kid like this?!"),
            ("player", "talk", "", "O velho do galpão disse que a estrada de Hakone precisa de um novo dono.",
             "The old man at the garage said the Hakone road needs a new owner."),
            ("rival", "angry", "19", "Aquele fantasma ainda respira?! Eu desci de Naniwa e esmaguei esta serra inteira com este dragão! A estrada é minha!",
             "That ghost is still breathing?! I came down from Naniwa and crushed this whole pass with this dragon! The road is mine!"),
            ("rival", "confident", "20", "Hoje à noite eu te mostro um dragão de verdade. Vamos nessa!", "Tonight I'll show you a real dragon. Let's go!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "Impossível... uma criança passou o meu dragão?! Droga, me pegou!",
             "Impossible... a kid passed my dragon?! Damn, you got me!"),
            ("rival", "confident", "", "...Guarda bem esta noite. Nos vemos de novo, e da próxima eu não seguro nada.",
             "...Remember this night. We'll meet again, and next time I hold nothing back."),
        ],
        "win": [
            ("rival", "confident", "", "Fica com o meu dragão. Gostei de você.", "Keep my dragon. I like you."),
            ("player", "talk", "", "Você falou como se mandasse em tudo. Quem mais manda por aqui?", "You talked like you rule everything. Who else rules around here?"),
            ("rival", "confident", "", "A Dinastia Cromada: sete reis, sete trechos de estrada, e eu sou só o primeiro. A próxima é a Reika, no viaduto de Tóquio. Ela morde.",
             "The Chrome Dynasty: seven kings, seven stretches of road, and I'm only the first. Next is Reika, on the Tokyo viaduct. She bites."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Volta pros fretes e aprende a dirigir!", "Haha, serves you right! Go back to hauling freight and learn to drive!"),
        ],
        "lose": [
            ("rival", "confident", "19", "A estrada é minha. Sempre foi.", "The road is mine. It always was."),
        ],
    },
    {   # 2 ------------------------------------------------------------------ Reika, a rainha rosa do viaduto
        "id": "ch1_boss_punk", "number": 2, "boss": True, "route": "kanto_2_viaduct", "rival": "boss_punk", "time": "night",
        "fame": 15, "money": 36000, "fame_rw": 15, "part": "", "from": "Saitama", "to": "Chiba", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Olha só quem sobreviveu ao dragão. Eu sou a Reika, e esse viaduto é o meu palco.",
             "Look who survived the dragon. I'm Reika, and this viaduct is my stage."),
            ("player", "talk", "", "O Ryū disse que você morde.", "Ryū said you bite."),
            ("rival", "taunt", "29", "Morder é pouco. Tá com medo?", "Biting is the least of it. Scared?"),
            ("rival", "confident", "28", "Então abre caminho: vou te mostrar a alma do Dekotora!", "Then clear the way: I'll show you the soul of the Dekotora!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "Droga, me pegou! No MEU viaduto!", "Damn, you got me! On MY viaduct!"),
            ("rival", "confident", "", "...Tá, você corre bonito. Nos vemos de novo, e eu vou estar mais rápida e mais cruel.",
             "...Fine, you drive beautifully. We'll meet again, and I'll be faster and crueler."),
        ],
        "win": [
            ("rival", "confident", "", "O velhote do galpão ainda sabe escolher aluno.", "The old man at the garage still knows how to pick a student."),
            ("player", "talk", "", "Você conhece o Oyassan?", "You know Oyassan?"),
            ("rival", "confident", "", "Todo mundo na estrada conhece. Ele já foi um dos Sete, sabia? Vai pra costa: o Gen, o velho dragão de aço, ainda corre de dia.",
             "Everyone on the road knows him. He used to be one of the Seven, you know? Head to the coast: Gen, the old steel dragon, still drives in daylight."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Você é lento! Volta quando tiver neon.", "You're slow! Come back when you have neon."),
        ],
        "lose": [
            ("rival", "taunt", "21", "Já acabou? Que pena, eu estava só aquecendo.", "Already over? Shame, I was just warming up."),
        ],
    },
    {   # 3 ------------------------------------------------------------------ Gen, o dragão de aço (o veterano)
        "id": "ch1_boss_veteran", "number": 3, "boss": True, "route": "kanto_1_coast", "rival": "boss_veteran", "time": "day",
        "fame": 35, "money": 44000, "fame_rw": 20, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Hm. A Reika te mandou pra cá? Aquela menina fala demais.", "Hm. Reika sent you here? That girl talks too much."),
            ("player", "talk", "", "Disseram que o senhor é o mais velho dos Sete.", "They say you're the oldest of the Seven."),
            ("rival", "taunt", "", "Velho, não: experiente. Eu rodo esta costa desde que você nem sonhava em dirigir.",
             "Not old: experienced. I've driven this coast since you didn't even dream of driving."),
            ("rival", "confident", "20", "Vamos nessa, devagar e sempre. Mas sem frear!", "Let's go, slow and steady. But no braking!"),
        ],
        "react_win": [
            ("rival", "angry", "23", "Droga, me ferrei... logo hoje, com o sol a meu favor!", "Damn, I'm done for... and today, with the sun on my side!"),
            ("rival", "confident", "", "...Cheguei atrasado pro meu próprio velório. Nos vemos de novo, e eu vou estar mais velho e mais teimoso.",
             "...I showed up late to my own wake. We'll meet again, and I'll be older and more stubborn."),
        ],
        "win": [
            ("rival", "confident", "26", "Admirável... dessa vez eu perdi.", "Admirable... this time I lost."),
            ("player", "talk", "", "O senhor conhece o Oyassan?", "Do you know Oyassan?"),
            ("rival", "confident", "", "Fui eu que ensinei ele a soldar escapamento. Agora vai pra serra: o Yuma só aparece quando a lua nasce, e ele desce de lado.",
             "I'm the one who taught him to weld exhausts. Now go to the mountains: Yuma only shows up when the moon rises, and he comes down sideways."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Caminhão não é brinquedo.", "Haha, serves you right! A truck is not a toy."),
        ],
        "lose": [
            ("rival", "confident", "", "Volta quando entender a estrada. Ela não tem pressa.", "Come back when you understand the road. It's in no hurry."),
        ],
    },
    {   # 4 ------------------------------------------------------------------ Yuma, a lua cromada (o jovem da madrugada)
        "id": "ch1_boss_drift", "number": 4, "boss": True, "route": "kanto_3_mountain", "rival": "boss_drift", "time": "night",
        "fame": 60, "money": 56000, "fame_rw": 25, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Você derrubou o Gen? Manda uma foto, ninguém acredita.", "You beat Gen? Send a photo, nobody believes it."),
            ("player", "talk", "", "Tenho testemunha: o caminhão dele ficou lá atrás.", "I have a witness: his truck stayed way back."),
            ("rival", "taunt", "29", "Eu desço a serra de lado. Tá com medo?", "I go down the pass sideways. Scared?"),
            ("rival", "confident", "20", "Vamos nessa! Segura a curva!", "Let's go! Hold the corner!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "Droga, me pegou! Em cima da minha curva!", "Damn, you got me! On my own corner!"),
            ("rival", "confident", "", "...Nenhuma curva me ensinou isso. Nos vemos de novo, e da próxima eu desço mais forte.",
             "...No corner ever taught me that. We'll meet again, and next time I come down harder."),
        ],
        "win": [
            ("rival", "confident", "", "Tá certo, tá certo. Você é de verdade.", "Alright, alright. You're the real thing."),
            ("player", "talk", "", "E agora, quem sobrou?", "So who's left?"),
            ("rival", "confident", "", "Agora vem a pior: a Kikuno. Ela não corre, ela dança. Dizem que nunca errou uma curva da costa no pôr do sol.",
             "Now comes the worst: Kikuno. She doesn't race, she dances. They say she never missed a corner of the coast at sunset."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Você é lento! A serra come gente assim.", "You're slow! The pass eats people like you."),
        ],
        "lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Volta quando tiver pneu.", "Haha, serves you right! Come back when you have tires."),
        ],
    },
    {   # 5 ------------------------------------------------------------------ Kikuno, a gueixa de ouro
        "id": "ch1_boss_geisha", "number": 5, "boss": True, "route": "kanto_1_coast", "rival": "boss_geisha", "time": "dusk",
        "fame": 90, "money": 72000, "fame_rw": 30, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Boa tarde. Você derrubou três reis e ainda arruma tempo pra um chá?", "Good afternoon. You beat three kings and still have time for tea?"),
            ("player", "talk", "", "Prefiro correr. O sol está caindo.", "I'd rather race. The sun is going down."),
            ("rival", "taunt", "", "Então corra. Mas escute: eu danço com a estrada, não contra ela. Você vai ver a diferença no fim.",
             "Then race. But listen: I dance with the road, not against it. You'll see the difference at the end."),
            ("rival", "confident", "04", "Com licença, vou passar. Até Atami.", "Excuse me, I'm coming through. See you in Atami."),
        ],
        "react_win": [
            ("rival", "angry", "", "...Você me passou na minha costa? Na hora do meu pôr do sol?", "...You passed me on my coast? At my sunset?"),
            ("rival", "confident", "26", "Admirável... dessa vez eu perdi. Nos vemos de novo, e o leque vai cortar mais fundo.",
             "Admirable... this time I lost. We'll meet again, and the fan will cut deeper."),
        ],
        "win": [
            ("rival", "confident", "", "Você corre como quem aprendeu com ele. O Oyassan sempre teve bom olho.", "You race like someone who learned from him. Oyassan always had a good eye."),
            ("player", "talk", "", "Vocês eram amigos?", "Were you friends?"),
            ("rival", "confident", "", "Éramos uma família. Depois o Shishido transformou a família em negócio. O Tōdō, de terno, cuida dos livros. Ele espera na cidade.",
             "We were a family. Then Shishido turned the family into a business. Tōdō, in the suit, keeps the books. He's waiting in the city."),
        ],
        "react_lose": [
            ("rival", "taunt", "21", "Já acabou? Que pena, a dança mal começou.", "Already over? Shame, the dance had barely started."),
        ],
        "lose": [
            ("rival", "confident", "", "Volte quando souber ouvir a estrada.", "Come back when you can listen to the road."),
        ],
    },
    {   # 6 ------------------------------------------------------------------ Tōdō, o presidente (o de roupa chique)
        "id": "ch1_boss_suit", "number": 6, "boss": True, "route": "kanto_2_viaduct", "rival": "boss_suit", "time": "night",
        "fame": 130, "money": 92000, "fame_rw": 40, "part": "", "from": "Saitama", "to": "Chiba", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Cinco reis caíram e minha mesa recebeu cinco relatórios de prejuízo. Você sai caro.",
             "Five kings fell and my desk got five loss reports. You're expensive."),
            ("player", "talk", "", "A estrada não é uma empresa.", "The road is not a company."),
            ("rival", "taunt", "", "Tudo é uma empresa. Eu só decidi ganhar em todas.", "Everything is a company. I just decided to win at all of them."),
            ("rival", "confident", "20", "Assine aqui: se perder, sai da Dinastia. Vamos nessa.", "Sign here: if you lose, you're out of the Dynasty. Let's go."),
        ],
        "react_win": [
            ("rival", "angry", "25", "Droga, me pegou! Isso não estava no orçamento!", "Damn, you got me! That wasn't in the budget!"),
            ("rival", "confident", "", "...Registre-se: perdi. Nos vemos de novo, e da próxima eu compro a pista inteira.",
             "...Put it on record: I lost. We'll meet again, and next time I buy the whole track."),
        ],
        "win": [
            ("rival", "confident", "", "Vá. O Oyabun está na serra de Hakone, onde tudo começou.", "Go. The Oyabun is in the Hakone mountains, where it all began."),
            ("player", "talk", "", "Quem é ele de verdade?", "Who is he really?"),
            ("rival", "confident", "", "Shishido. O homem que ensinou o Oyassan a pintar de ouro, e o mesmo que o tirou da própria estrada. Não faça perguntas na curva: ele não responde.",
             "Shishido. The man who taught Oyassan to paint in gold, and the same one who pushed him off his own road. Don't ask questions on the curve: he doesn't answer."),
        ],
        "react_lose": [
            ("rival", "taunt", "21", "Já acabou? Pensei que daria mais trabalho.", "Already over? I thought it'd be more work."),
        ],
        "lose": [
            ("rival", "confident", "", "Seu nome já está no meu relatório: \"sem importância\".", "Your name is already in my report: \"unimportant\"."),
        ],
    },
    {   # 7 ------------------------------------------------------------------ Shishido, o Oyabun (o último, da Yakuza)
        "id": "ch1_boss_oyabun", "number": 7, "boss": True, "route": "kanto_3_mountain", "rival": "boss_oyabun", "time": "night",
        "fame": 180, "money": 150000, "fame_rw": 60, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Então é você. O aprendiz do Oyassan. Aquela raposa velha ainda treina gente.", "So it's you. Oyassan's apprentice. That old fox still trains people."),
            ("player", "talk", "", "O Oyassan disse que você era amigo dele.", "Oyassan said you were his friend."),
            ("rival", "angry", "19", "Amigo? Eu dividi esta estrada com ele, e ele quis devolvê-la pro povo. A estrada é minha!",
             "Friend? I shared this road with him, and he wanted to give it back to the people. The road is mine!"),
            ("rival", "taunt", "29", "Última pergunta: tá com medo?", "One last question: are you scared?"),
            ("player", "win", "", "Nem um pouco.", "Not at all."),
            ("rival", "confident", "20", "Então vamos nessa.", "Then let's go."),
        ],
        "react_win": [
            ("rival", "angry", "23", "Droga, me ferrei... um aprendiz de raposa velha me passou.", "Damn, I'm done for... an old fox's apprentice passed me."),
            ("rival", "confident", "", "...A estrada ensina até quem não quer. Nos vemos de novo; a Dinastia não termina numa corrida.",
             "...The road teaches even those who don't want to learn. We'll meet again; the Dynasty doesn't end in one race."),
        ],
        "win": [
            ("rival", "confident", "26", "Admirável... dessa vez eu perdi.", "Admirable... this time I lost."),
            ("rival", "confident", "", "Leve o cromado pra casa. E diga ao Oyassan que a dívida está paga.", "Take the chrome home. And tell Oyassan the debt is paid."),
            ("player", "win", "", "Eu digo. E a estrada agora é de quem corre.", "I will. And the road now belongs to whoever races."),
            ("rival", "confident", "", "Hah. Você fala igualzinho a ele.", "Hah. You sound just like him."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Volta pro galpão.", "Haha, serves you right! Go back to the garage."),
        ],
        "lose": [
            ("rival", "confident", "19", "A estrada é minha. Sempre foi.", "The road is mine. It always was."),
        ],
    },
]

STAGE_NAMES = {  # nome da etapa na tela da Campanha (pt-BR, en)
    "ch1_boss_ryu": ("Serra de Hakone à noite", "Hakone Pass by night"),
    "ch1_boss_punk": ("Viaduto de Tóquio", "Tokyo Viaduct"),
    "ch1_boss_veteran": ("Costa de Shōnan, de dia", "Shōnan Coast by day"),
    "ch1_boss_drift": ("Descida da serra, de madrugada", "Pass descent, past midnight"),
    "ch1_boss_geisha": ("Costa de Shōnan ao entardecer", "Shōnan Coast at dusk"),
    "ch1_boss_suit": ("Viaduto de Tóquio, centro", "Tokyo Viaduct, downtown"),
    "ch1_boss_oyabun": ("O topo da serra de Hakone", "The top of the Hakone Pass"),
}
