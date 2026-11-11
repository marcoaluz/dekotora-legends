# A história da Campanha: a Dinastia Cromada (capítulo 1, Kantō)

Feito na T-369. Esta é a leitura da história para o Marco revisar. **A fonte dos diálogos é `tools/campaign_story_t369.py`** (muda a fala, roda `python -I tools/gen_t313_campaign.py` e os textos pt-BR e en são regravados). Os chefes ficam em `tools/gen_t369_rivals.py`.

## Enredo

Sete reis dominam sete trechos da estrada de Kantō: a **Dinastia Cromada**. O mecânico **Oyassan** (o da garagem) foi um dos Sete e saiu quando o **Shishido**, o Oyabun, transformou a família em negócio. O jogador, aprendiz do Oyassan, derruba os reis um a um até o topo, em Hakone. No fim o Shishido reconhece a derrota e manda dizer ao Oyassan que "a dívida está paga".

O protagonista é **escolhido pelo jogador** na primeira vez que abre a Campanha: **Kaito** (ele) ou **Aiko** (ela). As falas dele(a) não usam palavras de gênero (servem para os dois).

| # | Chefe | Título | Trecho / hora | Caminhão | Voz | Fama exigida | Destaque | Prêmio |
|---|---|---|---|---|---|---|---|---|
| 1 | Ryū | O Homem de Naniwa | Serra de Hakone, noite | Naniwa Ryū-maru (base) | aniki_m40 | 0 | 0 | ¥30.000 + 15 Fama |
| 2 | Reika | A Rainha Rosa do Viaduto | Viaduto de Tóquio, noite | Kurobara-maru (base) | yankii_f22 | 15 | 25 | ¥36.000 + 15 Fama |
| 3 | Gen | O Dragão de Aço | Costa de Shōnan, dia | Tetsuryū-maru (dump) | oyaji_m60 | 35 | 50 | ¥44.000 + 20 Fama |
| 4 | Yuma | A Lua Cromada | Serra de Hakone, noite | Gekkō-maru (tanker) | kozo_m19 | 60 | 80 | ¥56.000 + 25 Fama |
| 5 | Kikuno | A Gueixa de Ouro | Costa de Shōnan, entardecer | Sakura-maru (pinkbox) | reigi_f32 | 90 | 110 | ¥72.000 + 30 Fama |
| 6 | Tōdō | O Presidente | Viaduto de Tóquio, noite | Shachō-maru (alubox) | leader_m35 | 130 | 140 | ¥92.000 + 40 Fama |
| 7 | Shishido | O Oyabun | Serra de Hakone, noite | Kurogane-maru (carreta) | boss_m50 | 180 | 180 | ¥150.000 + 60 Fama |

Fama e Destaque exigidos, prêmios e dificuldade são **proposta** (docs/BALANCEAMENTO.md): ajuste em `tools/campaign_story_t369.py` e `tools/gen_t369_rivals.py`.

## 1. Ryū: O Homem de Naniwa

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
- *chefe, rosto sério:* A Dinastia Cromada: sete reis, sete trechos de estrada, e eu sou só o primeiro. A próxima é a Reika, no viaduto de Tóquio. Ela morde.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta pros fretes e aprende a dirigir!

**Depois de perder (volta à Campanha)**

- *chefe, rosto sério · voz 19:* A estrada é minha. Sempre foi.

## 2. Reika: A Rainha Rosa do Viaduto

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Olha só quem sobreviveu ao dragão. Eu sou a Reika, e esse viaduto é o meu palco.
- *VOCÊ (protagonista), rosto falando:* O Ryū disse que você morde.
- *chefe, rosto debochando/ganhou · voz 29:* Morder é pouco. Tá com medo?
- *chefe, rosto sério · voz 28:* Então abre caminho: vou te mostrar a alma do Dekotora!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! No MEU viaduto!
- *chefe, rosto sério:* ...Tá, você corre bonito. Nos vemos de novo, e eu vou estar mais rápida e mais cruel.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* O velhote do galpão ainda sabe escolher aluno.
- *VOCÊ (protagonista), rosto falando:* Você conhece o Oyassan?
- *chefe, rosto sério:* Todo mundo na estrada conhece. Ele já foi um dos Sete, sabia? Vai pra costa: o Gen, o velho dragão de aço, ainda corre de dia.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Você é lento! Volta quando tiver neon.

**Depois de perder (volta à Campanha)**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Que pena, eu estava só aquecendo.

## 3. Gen: O Dragão de Aço

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Hm. A Reika te mandou pra cá? Aquela menina fala demais.
- *VOCÊ (protagonista), rosto falando:* Disseram que o senhor é o mais velho dos Sete.
- *chefe, rosto debochando/ganhou:* Velho, não: experiente. Eu rodo esta costa desde que você nem sonhava em dirigir.
- *chefe, rosto sério · voz 20:* Vamos nessa, devagar e sempre. Mas sem frear!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 23:* Droga, me ferrei... logo hoje, com o sol a meu favor!
- *chefe, rosto sério:* ...Cheguei atrasado pro meu próprio velório. Nos vemos de novo, e eu vou estar mais velho e mais teimoso.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi.
- *VOCÊ (protagonista), rosto falando:* O senhor conhece o Oyassan?
- *chefe, rosto sério:* Fui eu que ensinei ele a soldar escapamento. Agora vai pra serra: o Yuma só aparece quando a lua nasce, e ele desce de lado.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Caminhão não é brinquedo.

**Depois de perder (volta à Campanha)**

- *chefe, rosto sério:* Volta quando entender a estrada. Ela não tem pressa.

## 4. Yuma: A Lua Cromada

**Antes da corrida (tela da Campanha)**

- *chefe, rosto debochando/ganhou:* Você derrubou o Gen? Manda uma foto, ninguém acredita.
- *VOCÊ (protagonista), rosto falando:* Tenho testemunha: o caminhão dele ficou lá atrás.
- *chefe, rosto debochando/ganhou · voz 29:* Eu desço a serra de lado. Tá com medo?
- *chefe, rosto sério · voz 20:* Vamos nessa! Segura a curva!

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Em cima da minha curva!
- *chefe, rosto sério:* ...Nenhuma curva me ensinou isso. Nos vemos de novo, e da próxima eu desço mais forte.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Tá certo, tá certo. Você é de verdade.
- *VOCÊ (protagonista), rosto falando:* E agora, quem sobrou?
- *chefe, rosto sério:* Agora vem a pior: a Kikuno. Ela não corre, ela dança. Dizem que nunca errou uma curva da costa no pôr do sol.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 12:* Você é lento! A serra come gente assim.

**Depois de perder (volta à Campanha)**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta quando tiver pneu.

## 5. Kikuno: A Gueixa de Ouro

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Boa tarde. Você derrubou três reis e ainda arruma tempo pra um chá?
- *VOCÊ (protagonista), rosto falando:* Prefiro correr. O sol está caindo.
- *chefe, rosto debochando/ganhou:* Então corra. Mas escute: eu danço com a estrada, não contra ela. Você vai ver a diferença no fim.
- *chefe, rosto sério · voz 04:* Com licença, vou passar. Até Atami.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo:* ...Você me passou na minha costa? Na hora do meu pôr do sol?
- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi. Nos vemos de novo, e o leque vai cortar mais fundo.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Você corre como quem aprendeu com ele. O Oyassan sempre teve bom olho.
- *VOCÊ (protagonista), rosto falando:* Vocês eram amigos?
- *chefe, rosto sério:* Éramos uma família. Depois o Shishido transformou a família em negócio. O Tōdō, de terno, cuida dos livros. Ele espera na cidade.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Que pena, a dança mal começou.

**Depois de perder (volta à Campanha)**

- *chefe, rosto sério:* Volte quando souber ouvir a estrada.

## 6. Tōdō: O Presidente

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Cinco reis caíram e minha mesa recebeu cinco relatórios de prejuízo. Você sai caro.
- *VOCÊ (protagonista), rosto falando:* A estrada não é uma empresa.
- *chefe, rosto debochando/ganhou:* Tudo é uma empresa. Eu só decidi ganhar em todas.
- *chefe, rosto sério · voz 20:* Assine aqui: se perder, sai da Dinastia. Vamos nessa.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 25:* Droga, me pegou! Isso não estava no orçamento!
- *chefe, rosto sério:* ...Registre-se: perdi. Nos vemos de novo, e da próxima eu compro a pista inteira.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério:* Vá. O Oyabun está na serra de Hakone, onde tudo começou.
- *VOCÊ (protagonista), rosto falando:* Quem é ele de verdade?
- *chefe, rosto sério:* Shishido. O homem que ensinou o Oyassan a pintar de ouro, e o mesmo que o tirou da própria estrada. Não faça perguntas na curva: ele não responde.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 21:* Já acabou? Pensei que daria mais trabalho.

**Depois de perder (volta à Campanha)**

- *chefe, rosto sério:* Seu nome já está no meu relatório: "sem importância".

## 7. Shishido: O Oyabun

**Antes da corrida (tela da Campanha)**

- *chefe, rosto sério:* Então é você. O aprendiz do Oyassan. Aquela raposa velha ainda treina gente.
- *VOCÊ (protagonista), rosto falando:* O Oyassan disse que você era amigo dele.
- *chefe, rosto bravo · voz 19:* Amigo? Eu dividi esta estrada com ele, e ele quis devolvê-la pro povo. A estrada é minha!
- *chefe, rosto debochando/ganhou · voz 29:* Última pergunta: tá com medo?
- *VOCÊ (protagonista), rosto ganhou:* Nem um pouco.
- *chefe, rosto sério · voz 20:* Então vamos nessa.

**Ao GANHAR, na tela de resultado (o chefe fica bravo e depois sério)**

- *chefe, rosto bravo · voz 23:* Droga, me ferrei... um aprendiz de raposa velha me passou.
- *chefe, rosto sério:* ...A estrada ensina até quem não quer. Nos vemos de novo; a Dinastia não termina numa corrida.

**Depois de ganhar (volta à Campanha: a história continua)**

- *chefe, rosto sério · voz 26:* Admirável... dessa vez eu perdi.
- *chefe, rosto sério:* Leve o cromado pra casa. E diga ao Oyassan que a dívida está paga.
- *VOCÊ (protagonista), rosto ganhou:* Eu digo. E a estrada agora é de quem corre.
- *chefe, rosto sério:* Hah. Você fala igualzinho a ele.

**Ao PERDER, na tela de resultado**

- *chefe, rosto debochando/ganhou · voz 16:* Haha, bem feito! Volta pro galpão.

**Depois de perder (volta à Campanha)**

- *chefe, rosto sério · voz 19:* A estrada é minha. Sempre foi.

## Como ver no jogo

- Campanha: menu → CAMPANHA (a primeira vez pergunta o piloto). CORRER toca a abertura e depois a corrida.
- Prints: `-- --screen=campaign --campaign-demo=novo --protagonist=male|female --campaign-dialog=intro --dialog-line=N` (menu) e `-- --demo=result --result-boss=ch1_boss_punk[:lose]` (corrida).
- Voz: os números são falas de voz que já existem na voz de cada chefe (`VoiceBank`) e que dizem o mesmo que o texto ("A estrada é minha!", "Tá com medo?", "Droga, me pegou!"...). Sem número, a fala só aparece escrita.
