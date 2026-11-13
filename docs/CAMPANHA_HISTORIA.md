# A história da Campanha: a Dinastia Cromada (capítulo 1, Kantō, 12 fases)

Gerado por `python -I tools/gen_t313_campaign.py` a partir de **`tools/campaign_story_t380.py`** (a fonte das falas; T-380 trocou os nomes dos chefes e montou as 12 fases). Não edite este arquivo à mão.

## Enredo

Sete reis dominam sete trechos da estrada de Kantō: a **Dinastia Cromada**. O mecânico **Oyassan** (o da garagem) foi um dos Sete e saiu quando **Daichi Shirogane**, o Oyabun, transformou a família em negócio. O jogador, aprendiz do Oyassan, derruba os cinco primeiros reis (fases 1 a 5), enfrenta a revanche de cada um com o caminhão mais forte (fases 6 a 10) e só então chega aos dois do topo: **Renji Kuroda** (fase 11) e **Daichi Shirogane** (fase 12). As fases 11 e 12 só abrem com as fases 1 a 10 vencidas.

O protagonista é **escolhido pelo jogador**: **Kaito** (ele) ou **Aiko** (ela). As falas dele(a) não usam palavras de gênero.

| # | Chefe | Título | Trecho / hora | Nível do caminhão | Caminhão | Voz | Fama exigida | Prêmio |
|---|---|---|---|---|---|---|---|---|
| 1 | Daigo Tanaka | O Homem de Naniwa | Serra de Hakone, noite | 1 | Naniwa Tatsu-maru (base) | aniki_m40 | 0 | ¥30.000 + 15 Fama |
| 2 | Reika Nakamura | A Rainha Rosa do Viaduto | Viaduto de Tóquio, entardecer | 1 | Kurobara-maru (base) | yankii_f22 | 15 | ¥36.000 + 15 Fama |
| 3 | Takeshi Mori | O Dragão de Aço | Costa de Shōnan, dia com chuva | 1 | Tetsuryū-maru (dump) | oyaji_m60 | 35 | ¥44.000 + 20 Fama |
| 4 | Ren Kurogane | A Lua Cromada | Serra de Hakone, noite | 1 | Gekkō-maru (tanker) | kozo_m19 | 60 | ¥56.000 + 25 Fama |
| 5 | Miyuki Kanzaki | A Gueixa de Ouro | Costa de Shōnan, entardecer | 1 | Sakura-maru (pinkbox) | reigi_f32 | 90 | ¥72.000 + 30 Fama |
| 6 | Daigo Tanaka | O Homem de Naniwa | Serra de Hakone, entardecer | 2 | Naniwa Tatsu-maru (base) | aniki_m40 | 100 | ¥76.000 + 30 Fama |
| 7 | Takeshi Mori | O Dragão de Aço | Costa de Shōnan, dia | 2 | Tetsuryū-maru (dump) | oyaji_m60 | 105 | ¥80.000 + 32 Fama |
| 8 | Reika Nakamura | A Rainha Rosa do Viaduto | Viaduto de Tóquio, noite com chuva | 2 | Kurobara-maru (base) | yankii_f22 | 110 | ¥84.000 + 34 Fama |
| 9 | Ren Kurogane | A Lua Cromada | Serra de Hakone, noite | 2 | Gekkō-maru (tanker) | kozo_m19 | 115 | ¥88.000 + 36 Fama |
| 10 | Miyuki Kanzaki | A Gueixa de Ouro | Costa de Shōnan, entardecer com chuva | 2 | Sakura-maru (pinkbox) | reigi_f32 | 120 | ¥90.000 + 38 Fama |
| 11 | Renji Kuroda | O Presidente | Viaduto de Tóquio, noite | único (final) | Shachō-maru (alubox) | leader_m35 | 130 | ¥92.000 + 40 Fama |
| 12 | Daichi Shirogane | O Oyabun | Serra de Hakone, noite | único (final) | Shirogane-maru (longo) | boss_m50 | 180 | ¥150.000 + 60 Fama |

Fama exigida e prêmios são **proposta** (docs/BALANCEAMENTO.md); as fases 6 a 10 são novas (T-380).

## 1. Serra de Hakone à noite: Daigo Tanaka

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou · voz 07:* Hã? Vou correr com uma criança dessas?!
- *VOCÊ (protagonista), rosto falando:* O velho do galpão disse que a estrada de Hakone precisa de um novo dono.
- *chefe, rosto bravo · voz 19:* Aquele fantasma ainda respira?! Eu desci de Naniwa e esmaguei esta serra inteira com este dragão! A estrada é minha!
- *chefe, rosto sério · voz 20:* Hoje à noite eu te mostro um dragão de verdade. Vamos nessa!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Impossível... uma criança passou o meu dragão?! Droga, me pegou!
- *chefe, rosto sério:* ...Guarda bem esta noite. Nos vemos de novo, e da próxima eu não seguro nada.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Fica com o meu dragão. Gostei de você.
- *VOCÊ (protagonista), rosto falando:* Você falou como se mandasse em tudo. Quem mais manda por aqui?
- *chefe, rosto sério:* A Dinastia Cromada: sete reis, sete trechos de estrada, e eu sou só o primeiro. A próxima é a Reika Nakamura, no viaduto de Tóquio. Ela morde.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta pros fretes e aprende a dirigir!

**Depois de perder**

- *chefe, rosto sério · voz 19:* A estrada é minha. Sempre foi.

## 2. Viaduto de Tóquio: Reika Nakamura

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Olha só quem sobreviveu ao dragão. Eu sou a Reika Nakamura, e esse viaduto é o meu palco.
- *VOCÊ (protagonista), rosto falando:* O Daigo disse que você morde.
- *chefe, rosto debochando/ganhou · voz 29:* Morder é pouco. Tá com medo?
- *chefe, rosto sério · voz 28:* Então abre caminho: vou te mostrar a alma do Dekotora!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! No MEU viaduto!
- *chefe, rosto sério:* ...Tá, você corre bonito. Nos vemos de novo, e eu vou estar mais rápida e mais cruel.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* O velhote do galpão ainda sabe escolher aluno.
- *VOCÊ (protagonista), rosto falando:* Você conhece o Oyassan?
- *chefe, rosto sério:* Todo mundo na estrada conhece. Ele já foi um dos Sete, sabia? Vai pra costa: o Takeshi Mori, o velho dragão de aço, corre lá até debaixo de chuva.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Você é lento! Volta quando tiver neon.

**Depois de perder**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Que pena, eu estava só aquecendo.

## 3. Costa de Shōnan: Takeshi Mori

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Hm. A Nakamura te mandou pra cá? Aquela menina fala demais.
- *VOCÊ (protagonista), rosto falando:* Disseram que o senhor é o mais velho dos Sete.
- *chefe, rosto debochando/ganhou:* Velho, não: experiente. Eu rodo esta costa desde que você nem sonhava em dirigir. Com sol ou com tempestade.
- *chefe, rosto sério · voz 20:* Vamos nessa, devagar e sempre. Mas sem frear!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 23:* Droga, me ferrei... logo hoje, com a chuva a meu favor!
- *chefe, rosto sério:* ...Cheguei atrasado pro meu próprio velório. Nos vemos de novo, e eu vou estar mais velho e mais teimoso.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi.
- *VOCÊ (protagonista), rosto falando:* O senhor conhece o Oyassan?
- *chefe, rosto sério:* Fui eu que ensinei ele a soldar escapamento. Agora vai pra serra: o Ren só aparece quando a lua nasce, e ele desce de lado.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Caminhão não é brinquedo.

**Depois de perder**

- *chefe, rosto sério:* Volta quando entender a estrada. Ela não tem pressa.

## 4. Descida da serra, de madrugada: Ren Kurogane

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Você derrubou o velho Takeshi? Manda uma foto, ninguém acredita.
- *VOCÊ (protagonista), rosto falando:* Tenho testemunha: o caminhão dele ficou lá atrás.
- *chefe, rosto debochando/ganhou · voz 29:* Eu desço a serra de lado. Tá com medo?
- *chefe, rosto sério · voz 20:* Vamos nessa! Segura a curva!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Em cima da minha curva!
- *chefe, rosto sério:* ...Nenhuma curva me ensinou isso. Nos vemos de novo, e da próxima eu desço mais forte.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Tá certo, tá certo. Você é de verdade.
- *VOCÊ (protagonista), rosto falando:* E agora, quem sobrou?
- *chefe, rosto sério:* Agora vem a pior: a Miyuki. Ela não corre, ela dança. Dizem que nunca errou uma curva da costa no pôr do sol.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Você é lento! A serra come gente assim.

**Depois de perder**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta quando tiver pneu.

## 5. Costa de Shōnan ao entardecer: Miyuki Kanzaki

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Boa tarde. Você derrubou quatro reis e ainda arruma tempo pra um chá?
- *VOCÊ (protagonista), rosto falando:* Prefiro correr. O sol está caindo.
- *chefe, rosto debochando/ganhou:* Então corra. Mas escute: eu danço com a estrada, não contra ela. Você vai ver a diferença no fim.
- *chefe, rosto sério · voz 04:* Com licença, vou passar. Até Atami.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo:* ...Você me passou na minha costa? Na hora do meu pôr do sol?
- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi. Nos vemos de novo, e o leque vai cortar mais fundo.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Você corre como quem aprendeu com ele. O Oyassan sempre teve bom olho.
- *VOCÊ (protagonista), rosto falando:* Faltam dois reis. Onde eles estão?
- *chefe, rosto sério:* Calma. Os dois do topo só recebem quem derrubou os cinco DUAS vezes. E nós cinco já estamos montando caminhões novos. O Daigo foi o primeiro: ele espera na serra, ao entardecer.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Que pena, a dança mal começou.

**Depois de perder**

- *chefe, rosto sério:* Volte quando souber ouvir a estrada.

## 6. Serra de Hakone · Revanche ao entardecer: Daigo Tanaka

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Lembra de mim? Eu disse que não ia segurar nada. O dragão ganhou garras novas.
- *VOCÊ (protagonista), rosto falando:* Eu também não vim do mesmo jeito.
- *chefe, rosto bravo · voz 19:* Ótimo! Hoje a serra decide de quem ela é. A estrada é minha!
- *chefe, rosto sério · voz 20:* O sol tá caindo. Vamos nessa!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* De novo?! Droga, me pegou de novo!
- *chefe, rosto sério:* ...Tá. Duas vezes não é sorte. Você ganhou o meu respeito.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Vai pra costa. O velho Takeshi trocou o motor e não para de falar de você.
- *VOCÊ (protagonista), rosto falando:* De dia de novo?
- *chefe, rosto sério:* Com sol, dessa vez. Ele diz que a chuva te ajudou.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha! O dragão voltou, e você ficou pra trás!

**Depois de perder**

- *chefe, rosto sério · voz 19:* A serra é minha. Volta quando aprender a subir.

## 7. Costa de Shōnan · Revanche ao sol: Takeshi Mori

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Sol, asfalto seco e um motor novo. Sem desculpa pra nenhum de nós dois.
- *VOCÊ (protagonista), rosto falando:* O senhor disse que ia voltar mais teimoso.
- *chefe, rosto debochando/ganhou:* E mais pesado. Experiência pesa, sabia?
- *chefe, rosto sério · voz 20:* Vamos nessa. Desta vez, sem frear mesmo!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 23:* Droga, me ferrei... com motor novo e tudo!
- *chefe, rosto sério · voz 26:* Admirável... a costa agora tem dono novo.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* A Nakamura está furiosa. Ela vai te esperar no viaduto, de noite, debaixo da tempestade.
- *VOCÊ (protagonista), rosto falando:* Tempestade de verdade?
- *chefe, rosto sério:* Com raio e tudo. Ela diz que o neon dela brilha mais na chuva.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha! Caminhão continua não sendo brinquedo.

**Depois de perder**

- *chefe, rosto sério:* A estrada não tem pressa. E eu também não.

## 8. Viaduto de Tóquio · Revanche na tempestade: Reika Nakamura

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Ouviu o trovão? É o meu caminhão novo chegando.
- *VOCÊ (protagonista), rosto falando:* Você prometeu voltar mais cruel.
- *chefe, rosto debochando/ganhou · voz 29:* E cumpro. Tá com medo da chuva?
- *chefe, rosto sério · voz 28:* Então segura o volante: o show é na tempestade!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Até na chuva!
- *chefe, rosto sério:* ...Tá bom. Você é a estrela desse palco agora.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* O Ren está te esperando na descida da serra. Meia-noite, sem lua.
- *VOCÊ (protagonista), rosto falando:* Ele ainda desce de lado?
- *chefe, rosto sério:* Agora ele desce voando. Boa sorte.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Lento até na chuva! Volta pra garagem.

**Depois de perder**

- *chefe, rosto debochando/ganhou · voz 21:* A tempestade é minha. O palco também.

## 9. Descida da serra · Revanche à meia-noite: Ren Kurogane

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Voltou pra serra? Eu passei o mês inteiro treinando só pra esta noite.
- *VOCÊ (protagonista), rosto falando:* Eu também não fiquei parado.
- *chefe, rosto debochando/ganhou · voz 29:* Então mostra. Tá com medo?
- *chefe, rosto sério · voz 20:* Vamos nessa! Hoje eu não erro uma curva!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Na minha serra, de novo!
- *chefe, rosto sério:* ...Beleza. Você é mais rápido que a lua.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Falta a Miyuki. Ela disse que vai dançar na chuva, na costa, ao entardecer.
- *VOCÊ (protagonista), rosto falando:* Depois dela, os dois do topo?
- *chefe, rosto sério:* Depois dela, ninguém mais te segura. Nem eles.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Lento! A serra ainda come gente assim.

**Depois de perder**

- *chefe, rosto debochando/ganhou · voz 16:* Haha! Volta quando tiver asas.

## 10. Costa de Shōnan · Revanche na chuva: Miyuki Kanzaki

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Boa tarde de novo. A chuva deixa a dança mais bonita, não acha?
- *VOCÊ (protagonista), rosto falando:* Eu vim correr, não dançar.
- *chefe, rosto debochando/ganhou:* Quem não dança com a estrada molhada, escorrega nela.
- *chefe, rosto sério · voz 04:* Com licença, vou passar. Até Atami, debaixo da chuva.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo:* ...Até na chuva? Na minha costa?
- *chefe, rosto sério · voz 26:* Admirável. Os cinco caíram duas vezes. O topo está aberto pra você.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Éramos uma família. Depois o Shirogane transformou a família em negócio.
- *VOCÊ (protagonista), rosto falando:* E quem cuida desse negócio?
- *chefe, rosto sério:* O Renji Kuroda, de terno, cuida dos livros. Ele espera no centro de Tóquio, no viaduto, à noite.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? A chuva mal começou.

**Depois de perder**

- *chefe, rosto sério:* Volte quando souber ouvir a estrada molhada.

## 11. Viaduto de Tóquio, centro: Renji Kuroda

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Cinco reis caíram duas vezes e minha mesa recebeu dez relatórios de prejuízo. Você sai caro.
- *VOCÊ (protagonista), rosto falando:* A estrada não é uma empresa.
- *chefe, rosto debochando/ganhou:* Tudo é uma empresa. Eu só decidi ganhar em todas.
- *chefe, rosto sério · voz 20:* Assine aqui: se perder, sai da Dinastia. Vamos nessa.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Isso não estava no orçamento!
- *chefe, rosto sério:* ...Registre-se: perdi. Nos vemos de novo, e da próxima eu compro a pista inteira.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Vá. O Oyabun está no topo da serra de Hakone, onde tudo começou.
- *VOCÊ (protagonista), rosto falando:* Quem é ele de verdade?
- *chefe, rosto sério:* Daichi Shirogane. O homem que ensinou o Oyassan a pintar de ouro, e o mesmo que o tirou da própria estrada. Não faça perguntas na curva: ele não responde.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Pensei que daria mais trabalho.

**Depois de perder**

- *chefe, rosto sério:* Seu nome já está no meu relatório: "sem importância".

## 12. O topo da serra de Hakone: Daichi Shirogane

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Então é você. O aprendiz do Oyassan. Aquela raposa velha ainda treina gente.
- *VOCÊ (protagonista), rosto falando:* O Oyassan disse que você era amigo dele.
- *chefe, rosto bravo · voz 19:* Amigo? Eu dividi esta estrada com ele, e ele quis devolvê-la pro povo. A estrada é minha!
- *chefe, rosto debochando/ganhou · voz 29:* Última pergunta: tá com medo?
- *VOCÊ (protagonista), rosto venceu:* Nem um pouco.
- *chefe, rosto sério · voz 20:* Então vamos nessa.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 23:* Droga, me ferrei... um aprendiz de raposa velha me passou.
- *chefe, rosto sério:* ...A estrada ensina até quem não quer. Nos vemos de novo; a Dinastia não termina numa corrida.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi.
- *chefe, rosto sério:* Leve o cromado pra casa. E diga ao Oyassan que a dívida está paga.
- *VOCÊ (protagonista), rosto venceu:* Eu digo. E a estrada agora é de quem corre.
- *chefe, rosto sério:* Hah. Você fala igualzinho a ele.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta pro galpão.

**Depois de perder**

- *chefe, rosto sério · voz 19:* A estrada é minha. Sempre foi.
