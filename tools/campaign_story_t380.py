# -*- coding: utf-8 -*-
"""T-380: a CAMPANHA OFICIAL de 12 fases (capítulo 1, Kantō): 7 chefes renomeados, as revanches e os dois últimos chefes.

FONTE de tudo o que é "história" e "fase". Lido por:
  - tools/gen_t313_campaign.py (grava game/data/campaign/f01..f12.tres e os textos pt-BR/en),
  - tools/gen_t370_data.py (grava game/data/stages/f01..f12.tres e o registro de personagens).
Substitui tools/campaign_story_t369.py (7 etapas ch1_boss_*; cópia em docs/backup_campanha_2026-11/tools/).

Cada fala: (quem, expressão, voz, pt-BR, en). quem = rival | player.
  expressão do rival: taunt (sorriso de quem ganha), angry, confident (rosto calmo/sério), talk (falando)
  expressão do jogador (protagonista escolhido): confident (calmo), talk, win, angry, lose
  voz = fala de voz EXISTENTE da voz do chefe (VoiceBank) com o mesmo sentido ("" = só texto).
Etapa: intro (antes da corrida), react_win (logo ao ganhar, na tela de resultado), win (história depois, na tela da Campanha),
react_lose (ao perder, na tela de resultado), lose (depois).

Enredo: sete reis dominam sete trechos da estrada de Kantō, a Dinastia Cromada. O mecânico Oyassan foi um dos Sete e saiu
quando Daichi Shirogane, o Oyabun, transformou a estrada em negócio. O jogador (aprendiz do Oyassan) derruba os cinco
primeiros reis (fases 1 a 5), enfrenta a revanche de cada um com o caminhão mais forte (fases 6 a 10) e só então chega aos
dois do topo: Renji Kuroda (fase 11) e Daichi Shirogane (fase 12).
Linhas SEM palavra de gênero para o jogador (o protagonista pode ser homem ou mulher).
Nomes na fala: Reika SEMPRE com o sobrenome ("Reika Nakamura" ou "a Nakamura"), para não confundir com o nome antigo.
Números (Fama, prêmios) = PROPOSTA (docs/BALANCEAMENTO.md); as fases 6 a 10 são novas (valores entre a 5 e a 11).

Tabela da fase (T-380): rota, hora, clima (RaceClimate; "" = seco, pela hora), chefe (personagem), nível do caminhão do chefe
(1, 2; 1 também nas fases de NÍVEL ÚNICO 11 e 12, onde o rival só tem um caminhão), música (pasta do chefe em docs/Personagens/).
"""

ROUTE_MOUNTAIN = "kanto_3_mountain"
ROUTE_VIADUCT = "kanto_2_viaduct"
ROUTE_COAST = "kanto_1_coast"

# personagem (id do registro) -> rival (data/rivals/<id>/) que corre por ele
CHARACTER_RIVAL = {
    "daigo_tanaka": "boss_kanto", "reika_nakamura": "boss_punk", "takeshi_mori": "boss_veteran", "ren_kurogane": "boss_drift",
    "miyuki_kanzaki": "boss_geisha", "renji_kuroda": "boss_suit", "daichi_shirogane": "boss_oyabun",
}

STAGES = [
    {   # 1 ------------------------------------------------------------------ Daigo Tanaka, o Homem de Naniwa
        "id": "f01", "number": 1, "boss": True, "route": ROUTE_MOUNTAIN, "character": "daigo_tanaka", "time": "night", "climate": "",
        "level": 1, "fame": 0, "money": 30000, "fame_rw": 15,
        "part": "mural_ryu_naniwa,rearpaint_ryu_naniwa,mural_ryu_t337,rearpaint_ryu_t337,roofpaint_ryu_t337",
        "from": "Hakone", "to": "Kofu", "legacy": ROUTE_MOUNTAIN,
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
            ("rival", "confident", "", "A Dinastia Cromada: sete reis, sete trechos de estrada, e eu sou só o primeiro. A próxima é a Reika Nakamura, no viaduto de Tóquio. Ela morde.",
             "The Chrome Dynasty: seven kings, seven stretches of road, and I'm only the first. Next is Reika Nakamura, on the Tokyo viaduct. She bites."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Volta pros fretes e aprende a dirigir!", "Haha, serves you right! Go back to hauling freight and learn to drive!"),
        ],
        "lose": [
            ("rival", "confident", "19", "A estrada é minha. Sempre foi.", "The road is mine. It always was."),
        ],
    },
    {   # 2 ------------------------------------------------------------------ Reika Nakamura, a rainha rosa do viaduto
        "id": "f02", "number": 2, "boss": True, "route": ROUTE_VIADUCT, "character": "reika_nakamura", "time": "dusk", "climate": "",
        "level": 1, "fame": 15, "money": 36000, "fame_rw": 15, "part": "", "from": "Saitama", "to": "Chiba", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Olha só quem sobreviveu ao dragão. Eu sou a Reika Nakamura, e esse viaduto é o meu palco.",
             "Look who survived the dragon. I'm Reika Nakamura, and this viaduct is my stage."),
            ("player", "talk", "", "O Daigo disse que você morde.", "Daigo said you bite."),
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
            ("rival", "confident", "", "Todo mundo na estrada conhece. Ele já foi um dos Sete, sabia? Vai pra costa: o Takeshi Mori, o velho dragão de aço, corre lá até debaixo de chuva.",
             "Everyone on the road knows him. He used to be one of the Seven, you know? Head to the coast: Takeshi Mori, the old steel dragon, races there even in the rain."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Você é lento! Volta quando tiver neon.", "You're slow! Come back when you have neon."),
        ],
        "lose": [
            ("rival", "taunt", "21", "Já acabou? Que pena, eu estava só aquecendo.", "Already over? Shame, I was just warming up."),
        ],
    },
    {   # 3 ------------------------------------------------------------------ Takeshi Mori, o dragão de aço (o veterano)
        "id": "f03", "number": 3, "boss": True, "route": ROUTE_COAST, "character": "takeshi_mori", "time": "day", "climate": "day_rain",
        "level": 1, "fame": 35, "money": 44000, "fame_rw": 20, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Hm. A Nakamura te mandou pra cá? Aquela menina fala demais.", "Hm. Nakamura sent you here? That girl talks too much."),
            ("player", "talk", "", "Disseram que o senhor é o mais velho dos Sete.", "They say you're the oldest of the Seven."),
            ("rival", "taunt", "", "Velho, não: experiente. Eu rodo esta costa desde que você nem sonhava em dirigir. Com sol ou com tempestade.",
             "Not old: experienced. I've driven this coast since you didn't even dream of driving. Sun or storm."),
            ("rival", "confident", "20", "Vamos nessa, devagar e sempre. Mas sem frear!", "Let's go, slow and steady. But no braking!"),
        ],
        "react_win": [
            ("rival", "angry", "23", "Droga, me ferrei... logo hoje, com a chuva a meu favor!", "Damn, I'm done for... and today, with the rain on my side!"),
            ("rival", "confident", "", "...Cheguei atrasado pro meu próprio velório. Nos vemos de novo, e eu vou estar mais velho e mais teimoso.",
             "...I showed up late to my own wake. We'll meet again, and I'll be older and more stubborn."),
        ],
        "win": [
            ("rival", "confident", "26", "Admirável... dessa vez eu perdi.", "Admirable... this time I lost."),
            ("player", "talk", "", "O senhor conhece o Oyassan?", "Do you know Oyassan?"),
            ("rival", "confident", "", "Fui eu que ensinei ele a soldar escapamento. Agora vai pra serra: o Ren só aparece quando a lua nasce, e ele desce de lado.",
             "I'm the one who taught him to weld exhausts. Now go to the mountains: Ren only shows up when the moon rises, and he comes down sideways."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Caminhão não é brinquedo.", "Haha, serves you right! A truck is not a toy."),
        ],
        "lose": [
            ("rival", "confident", "", "Volta quando entender a estrada. Ela não tem pressa.", "Come back when you understand the road. It's in no hurry."),
        ],
    },
    {   # 4 ------------------------------------------------------------------ Ren Kurogane (o jovem da madrugada)
        "id": "f04", "number": 4, "boss": True, "route": ROUTE_MOUNTAIN, "character": "ren_kurogane", "time": "night", "climate": "",
        "level": 1, "fame": 60, "money": 56000, "fame_rw": 25, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Você derrubou o velho Takeshi? Manda uma foto, ninguém acredita.", "You beat old Takeshi? Send a photo, nobody believes it."),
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
            ("rival", "confident", "", "Agora vem a pior: a Miyuki. Ela não corre, ela dança. Dizem que nunca errou uma curva da costa no pôr do sol.",
             "Now comes the worst: Miyuki. She doesn't race, she dances. They say she never missed a corner of the coast at sunset."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Você é lento! A serra come gente assim.", "You're slow! The pass eats people like you."),
        ],
        "lose": [
            ("rival", "taunt", "16", "Haha, bem feito! Volta quando tiver pneu.", "Haha, serves you right! Come back when you have tires."),
        ],
    },
    {   # 5 ------------------------------------------------------------------ Miyuki Kanzaki, a gueixa de ouro
        "id": "f05", "number": 5, "boss": True, "route": ROUTE_COAST, "character": "miyuki_kanzaki", "time": "dusk", "climate": "",
        "level": 1, "fame": 90, "money": 72000, "fame_rw": 30, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Boa tarde. Você derrubou quatro reis e ainda arruma tempo pra um chá?", "Good afternoon. You beat four kings and still have time for tea?"),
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
            ("player", "talk", "", "Faltam dois reis. Onde eles estão?", "Two kings left. Where are they?"),
            ("rival", "confident", "", "Calma. Os dois do topo só recebem quem derrubou os cinco DUAS vezes. E nós cinco já estamos montando caminhões novos. O Daigo foi o primeiro: ele espera na serra, ao entardecer.",
             "Easy. The two at the top only receive those who beat the five TWICE. And the five of us are already building new trucks. Daigo went first: he waits on the pass, at dusk."),
        ],
        "react_lose": [
            ("rival", "taunt", "21", "Já acabou? Que pena, a dança mal começou.", "Already over? Shame, the dance had barely started."),
        ],
        "lose": [
            ("rival", "confident", "", "Volte quando souber ouvir a estrada.", "Come back when you can listen to the road."),
        ],
    },
    {   # 6 ------------------------------------------------------------------ Revanche: Daigo Tanaka (caminhão Nível 2)
        "id": "f06", "number": 6, "boss": True, "route": ROUTE_MOUNTAIN, "character": "daigo_tanaka", "time": "dusk", "climate": "",
        "level": 2, "fame": 100, "money": 76000, "fame_rw": 30, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Lembra de mim? Eu disse que não ia segurar nada. O dragão ganhou garras novas.",
             "Remember me? I said I'd hold nothing back. The dragon got new claws."),
            ("player", "talk", "", "Eu também não vim do mesmo jeito.", "I didn't come back the same either."),
            ("rival", "angry", "19", "Ótimo! Hoje a serra decide de quem ela é. A estrada é minha!", "Good! Today the pass decides who it belongs to. The road is mine!"),
            ("rival", "confident", "20", "O sol tá caindo. Vamos nessa!", "The sun is going down. Let's go!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "De novo?! Droga, me pegou de novo!", "Again?! Damn, you got me again!"),
            ("rival", "confident", "", "...Tá. Duas vezes não é sorte. Você ganhou o meu respeito.", "...Fine. Twice is not luck. You earned my respect."),
        ],
        "win": [
            ("rival", "confident", "", "Vai pra costa. O velho Takeshi trocou o motor e não para de falar de você.",
             "Head to the coast. Old Takeshi swapped his engine and won't stop talking about you."),
            ("player", "talk", "", "De dia de novo?", "In daylight again?"),
            ("rival", "confident", "", "Com sol, dessa vez. Ele diz que a chuva te ajudou.", "In the sun, this time. He says the rain helped you."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha! O dragão voltou, e você ficou pra trás!", "Haha! The dragon is back, and you got left behind!"),
        ],
        "lose": [
            ("rival", "confident", "19", "A serra é minha. Volta quando aprender a subir.", "The pass is mine. Come back when you learn to climb."),
        ],
    },
    {   # 7 ------------------------------------------------------------------ Revanche: Takeshi Mori (caminhão Nível 2)
        "id": "f07", "number": 7, "boss": True, "route": ROUTE_COAST, "character": "takeshi_mori", "time": "day", "climate": "",
        "level": 2, "fame": 105, "money": 80000, "fame_rw": 32, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Sol, asfalto seco e um motor novo. Sem desculpa pra nenhum de nós dois.",
             "Sun, dry asphalt and a new engine. No excuses for either of us."),
            ("player", "talk", "", "O senhor disse que ia voltar mais teimoso.", "You said you'd come back more stubborn."),
            ("rival", "taunt", "", "E mais pesado. Experiência pesa, sabia?", "And heavier. Experience weighs, you know?"),
            ("rival", "confident", "20", "Vamos nessa. Desta vez, sem frear mesmo!", "Let's go. This time, really no braking!"),
        ],
        "react_win": [
            ("rival", "angry", "23", "Droga, me ferrei... com motor novo e tudo!", "Damn, I'm done for... new engine and all!"),
            ("rival", "confident", "26", "Admirável... a costa agora tem dono novo.", "Admirable... the coast has a new owner now."),
        ],
        "win": [
            ("rival", "confident", "", "A Nakamura está furiosa. Ela vai te esperar no viaduto, de noite, debaixo da tempestade.",
             "Nakamura is furious. She'll wait for you on the viaduct, at night, in the storm."),
            ("player", "talk", "", "Tempestade de verdade?", "A real storm?"),
            ("rival", "confident", "", "Com raio e tudo. Ela diz que o neon dela brilha mais na chuva.", "Lightning and all. She says her neon shines brighter in the rain."),
        ],
        "react_lose": [
            ("rival", "taunt", "16", "Haha! Caminhão continua não sendo brinquedo.", "Haha! A truck is still not a toy."),
        ],
        "lose": [
            ("rival", "confident", "", "A estrada não tem pressa. E eu também não.", "The road is in no hurry. Neither am I."),
        ],
    },
    {   # 8 ------------------------------------------------------------------ Revanche: Reika Nakamura (caminhão Nível 2)
        "id": "f08", "number": 8, "boss": True, "route": ROUTE_VIADUCT, "character": "reika_nakamura", "time": "night", "climate": "night_rain",
        "level": 2, "fame": 110, "money": 84000, "fame_rw": 34, "part": "", "from": "Saitama", "to": "Chiba", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Ouviu o trovão? É o meu caminhão novo chegando.", "Hear the thunder? That's my new truck arriving."),
            ("player", "talk", "", "Você prometeu voltar mais cruel.", "You promised to come back crueler."),
            ("rival", "taunt", "29", "E cumpro. Tá com medo da chuva?", "And I keep my word. Scared of the rain?"),
            ("rival", "confident", "28", "Então segura o volante: o show é na tempestade!", "Then hold the wheel: the show is in the storm!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "Droga, me pegou! Até na chuva!", "Damn, you got me! Even in the rain!"),
            ("rival", "confident", "", "...Tá bom. Você é a estrela desse palco agora.", "...Alright. You're the star of this stage now."),
        ],
        "win": [
            ("rival", "confident", "", "O Ren está te esperando na descida da serra. Meia-noite, sem lua.",
             "Ren is waiting for you on the pass descent. Midnight, no moon."),
            ("player", "talk", "", "Ele ainda desce de lado?", "Does he still go down sideways?"),
            ("rival", "confident", "", "Agora ele desce voando. Boa sorte.", "Now he goes down flying. Good luck."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Lento até na chuva! Volta pra garagem.", "Slow even in the rain! Back to the garage."),
        ],
        "lose": [
            ("rival", "taunt", "21", "A tempestade é minha. O palco também.", "The storm is mine. The stage too."),
        ],
    },
    {   # 9 ------------------------------------------------------------------ Revanche: Ren Kurogane (caminhão Nível 2)
        "id": "f09", "number": 9, "boss": True, "route": ROUTE_MOUNTAIN, "character": "ren_kurogane", "time": "night", "climate": "",
        "level": 2, "fame": 115, "money": 88000, "fame_rw": 36, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
        "intro": [
            ("rival", "taunt", "", "Voltou pra serra? Eu passei o mês inteiro treinando só pra esta noite.",
             "Back on the pass? I spent the whole month training just for tonight."),
            ("player", "talk", "", "Eu também não fiquei parado.", "I didn't sit still either."),
            ("rival", "taunt", "29", "Então mostra. Tá com medo?", "Then show me. Scared?"),
            ("rival", "confident", "20", "Vamos nessa! Hoje eu não erro uma curva!", "Let's go! Tonight I don't miss a single corner!"),
        ],
        "react_win": [
            ("rival", "angry", "25", "Droga, me pegou! Na minha serra, de novo!", "Damn, you got me! On my pass, again!"),
            ("rival", "confident", "", "...Beleza. Você é mais rápido que a lua.", "...Alright. You're faster than the moon."),
        ],
        "win": [
            ("rival", "confident", "", "Falta a Miyuki. Ela disse que vai dançar na chuva, na costa, ao entardecer.",
             "Miyuki is left. She said she'll dance in the rain, on the coast, at dusk."),
            ("player", "talk", "", "Depois dela, os dois do topo?", "After her, the two at the top?"),
            ("rival", "confident", "", "Depois dela, ninguém mais te segura. Nem eles.", "After her, nobody can stop you. Not even them."),
        ],
        "react_lose": [
            ("rival", "taunt", "12", "Lento! A serra ainda come gente assim.", "Slow! The pass still eats people like you."),
        ],
        "lose": [
            ("rival", "taunt", "16", "Haha! Volta quando tiver asas.", "Haha! Come back when you have wings."),
        ],
    },
    {   # 10 ----------------------------------------------------------------- Revanche: Miyuki Kanzaki (caminhão Nível 2)
        "id": "f10", "number": 10, "boss": True, "route": ROUTE_COAST, "character": "miyuki_kanzaki", "time": "dusk", "climate": "dusk_rain",
        "level": 2, "fame": 120, "money": 90000, "fame_rw": 38, "part": "", "from": "Yokohama", "to": "Atami", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Boa tarde de novo. A chuva deixa a dança mais bonita, não acha?",
             "Good afternoon again. The rain makes the dance more beautiful, don't you think?"),
            ("player", "talk", "", "Eu vim correr, não dançar.", "I came to race, not to dance."),
            ("rival", "taunt", "", "Quem não dança com a estrada molhada, escorrega nela.", "Whoever doesn't dance with a wet road slips on it."),
            ("rival", "confident", "04", "Com licença, vou passar. Até Atami, debaixo da chuva.", "Excuse me, I'm coming through. See you in Atami, in the rain."),
        ],
        "react_win": [
            ("rival", "angry", "", "...Até na chuva? Na minha costa?", "...Even in the rain? On my coast?"),
            ("rival", "confident", "26", "Admirável. Os cinco caíram duas vezes. O topo está aberto pra você.",
             "Admirable. The five fell twice. The top is open for you."),
        ],
        "win": [
            ("rival", "confident", "", "Éramos uma família. Depois o Shirogane transformou a família em negócio.",
             "We were a family. Then Shirogane turned the family into a business."),
            ("player", "talk", "", "E quem cuida desse negócio?", "And who runs that business?"),
            ("rival", "confident", "", "O Renji Kuroda, de terno, cuida dos livros. Ele espera no centro de Tóquio, no viaduto, à noite.",
             "Renji Kuroda, in the suit, keeps the books. He's waiting in downtown Tokyo, on the viaduct, at night."),
        ],
        "react_lose": [
            ("rival", "taunt", "21", "Já acabou? A chuva mal começou.", "Already over? The rain had barely started."),
        ],
        "lose": [
            ("rival", "confident", "", "Volte quando souber ouvir a estrada molhada.", "Come back when you can listen to the wet road."),
        ],
    },
    {   # 11 ----------------------------------------------------------------- Renji Kuroda, o presidente (último chefe, nível único)
        "id": "f11", "number": 11, "boss": True, "route": ROUTE_VIADUCT, "character": "renji_kuroda", "time": "night", "climate": "",
        "level": 1, "fame": 130, "money": 92000, "fame_rw": 40, "part": "", "from": "Saitama", "to": "Chiba", "legacy": "",
        "intro": [
            ("rival", "confident", "", "Cinco reis caíram duas vezes e minha mesa recebeu dez relatórios de prejuízo. Você sai caro.",
             "Five kings fell twice and my desk got ten loss reports. You're expensive."),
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
            ("rival", "confident", "", "Vá. O Oyabun está no topo da serra de Hakone, onde tudo começou.", "Go. The Oyabun is at the top of the Hakone pass, where it all began."),
            ("player", "talk", "", "Quem é ele de verdade?", "Who is he really?"),
            ("rival", "confident", "", "Daichi Shirogane. O homem que ensinou o Oyassan a pintar de ouro, e o mesmo que o tirou da própria estrada. Não faça perguntas na curva: ele não responde.",
             "Daichi Shirogane. The man who taught Oyassan to paint in gold, and the same one who pushed him off his own road. Don't ask questions on the curve: he doesn't answer."),
        ],
        "react_lose": [
            ("rival", "taunt", "21", "Já acabou? Pensei que daria mais trabalho.", "Already over? I thought it'd be more work."),
        ],
        "lose": [
            ("rival", "confident", "", "Seu nome já está no meu relatório: \"sem importância\".", "Your name is already in my report: \"unimportant\"."),
        ],
    },
    {   # 12 ----------------------------------------------------------------- Daichi Shirogane, o Oyabun (último chefe, nível único)
        "id": "f12", "number": 12, "boss": True, "route": ROUTE_MOUNTAIN, "character": "daichi_shirogane", "time": "night", "climate": "",
        "level": 1, "fame": 180, "money": 150000, "fame_rw": 60, "part": "", "from": "Hakone", "to": "Kofu", "legacy": "",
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

# Fases 11 e 12: só liberam com TODAS as fases 1 a 10 vencidas (além da anterior).
GATE_ALL = {"f11": ["f%02d" % i for i in range(1, 11)], "f12": ["f%02d" % i for i in range(1, 11)]}

STAGE_NAMES = {  # nome da fase na tela (pt-BR, en). 6 a 10 = PROPOSTA (Marco aprova; ver "Decisões a confirmar").
    "f01": ("Serra de Hakone à noite", "Hakone Pass by night"),
    "f02": ("Viaduto de Tóquio", "Tokyo Viaduct"),
    "f03": ("Costa de Shōnan", "Shōnan Coast"),
    "f04": ("Descida da serra, de madrugada", "Pass descent, past midnight"),
    "f05": ("Costa de Shōnan ao entardecer", "Shōnan Coast at dusk"),
    "f06": ("Serra de Hakone · Revanche ao entardecer", "Hakone Pass · Dusk rematch"),
    "f07": ("Costa de Shōnan · Revanche ao sol", "Shōnan Coast · Rematch in the sun"),
    "f08": ("Viaduto de Tóquio · Revanche na tempestade", "Tokyo Viaduct · Storm rematch"),
    "f09": ("Descida da serra · Revanche à meia-noite", "Pass descent · Midnight rematch"),
    "f10": ("Costa de Shōnan · Revanche na chuva", "Shōnan Coast · Rematch in the rain"),
    "f11": ("Viaduto de Tóquio, centro", "Tokyo Viaduct, downtown"),
    "f12": ("O topo da serra de Hakone", "The top of the Hakone Pass"),
}

# Nome em japonês da fase: SÓ no mundo do jogo (placa, letreiro; nunca na interface, regra T-309). 再戦 = revanche.
STAGE_KANJI = {
    "f01": "箱根の夜", "f02": "首都高の夕暮れ", "f03": "湘南の雨", "f04": "峠の下り", "f05": "湘南の夕暮れ",
    "f06": "箱根再戦", "f07": "湘南再戦", "f08": "首都高再戦", "f09": "峠再戦", "f10": "湘南雨中再戦",
    "f11": "都心高架", "f12": "箱根の頂",
}

# Música de cada fase: (pasta em docs/Personagens/, arquivo original, arquivo final em game/assets/audio/music/, título
# original, provisória?). O título original (com kanji) fica no campo `music_title` da fase (dado; a interface mostra só o ícone).
MUSIC = {
    "f01": ("Daigo Tanaka - Primeiro Chefe", "1 - 男の道 — Otoko no Michi.mp3", "f01_daigo_n1.ogg", "男の道 — Otoko no Michi", False),
    "f02": ("Reika Nakamura - Gotica", "1 - 鬼火 — Onibi.mp3", "f02_reika_n1.ogg", "鬼火 — Onibi", False),
    "f03": ("Takeshi Mori - Gordinho", "1 - 男の道 — Otoko no Michi.mp3", "f03_takeshi_n1.ogg", "男の道 — Otoko no Michi", True),
    "f04": ("Ren Kurogane - Jovem", "1 - 限界を超えてゆけ.mp3", "f04_ren_n1.ogg", "限界を超えてゆけ", False),
    "f05": ("Miyuki Kanzaki - Queixa", "1 -「紅の恋路」(O caminho do amor carmesim).mp3", "f05_miyuki_n1.ogg",
            "「紅の恋路」(O caminho do amor carmesim)", False),
    "f06": ("Daigo Tanaka - Primeiro Chefe", "2 - Lyrics — 鋼の魂.mp3", "f06_daigo_n2.ogg", "鋼の魂", False),
    "f07": ("Takeshi Mori - Gordinho", "2 - あの日のように.mp3", "f07_takeshi_n2.ogg", "あの日のように", False),
    "f08": ("Reika Nakamura - Gotica", "2 - 紅蓮の牙 — Guren no Kiba.mp3", "f08_reika_n2.ogg", "紅蓮の牙 — Guren no Kiba", False),
    "f09": ("Ren Kurogane - Jovem", "2 - 風を追い越して — Kaze o Oikoshite.mp3", "f09_ren_n2.ogg", "風を追い越して — Kaze o Oikoshite", False),
    "f10": ("Miyuki Kanzaki - Queixa", "2 -花よ、もう一度 — Hana yo, Mō Ichido.mp3", "f10_miyuki_n2.ogg", "花よ、もう一度 — Hana yo, Mō Ichido", False),
    "f11": ("Renji Kuroda - Homem com terno", "1 - 帰らぬ季節 — Kaeranu Kisetsu.mp3", "f11_renji.ogg", "帰らぬ季節 — Kaeranu Kisetsu", False),
    "f12": ("Daichi Shirogane - Yakuza", "1 - 黒い旅路 — Kuroi Tabiji.mp3", "f12_daichi.ogg", "黒い旅路 — Kuroi Tabiji", False),
}
MUSIC_NOTES = {
    "f03": "PROVISÓRIA: o arquivo da pasta do Takeshi é byte a byte igual à música 1 do Daigo (fase 1). Trocar quando chegar a música própria.",
}

# Save antigo -> ids novos (game/scripts/data/id_aliases.gd é a cópia que o jogo usa; o teste compara as duas).
STAGE_ALIASES = {"ch1_boss_ryu": "f01", "ch1_boss_punk": "f02", "ch1_boss_veteran": "f03", "ch1_boss_drift": "f04",
                 "ch1_boss_geisha": "f05", "ch1_boss_suit": "f11", "ch1_boss_oyabun": "f12"}
