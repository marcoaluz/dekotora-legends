# Prompt 18 — Vozes dos rivais e botão de voz (xingamentos e provocações em japonês)

Inspirado no jogo original, mas com falas e vozes NOSSAS. Voz gerada no ElevenLabs pelo Marco; o Claude do PC escreve o sistema e os prompts de voz.
Tom: gíria de "yankii"/caminhoneiro, provocação pesada. Sem ofensas a raça, etnia, religião ou grupo, e sem palavrão extremo. "Vai se f***" vira くたばれ ou ふざけんな, o equivalente natural em japonês.

## A. Banco de falas (30)

Tons: G = grito/raiva, F = frio/ameaçador, E = educado irônico, D = deboche/risada, R = respeito/derrota, C = confiante.

| # | Japonês | Romaji | Português | Tom | Quando toca |
|---|---|---|---|---|---|
| 01 | どけっ！ | Doke! | Sai da frente! | G | está logo atrás de alguém e quer passar |
| 02 | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | bloqueado por carro/caminhão |
| 03 | 死にてえのか、てめえ！ | Shinitee no ka, temee! | Tá querendo morrer, seu...! | G/F | levou fechada ou batida |
| 04 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | antes de ultrapassar |
| 05 | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | atrás de alguém na mesma faixa |
| 06 | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | rival na frente freando |
| 07 | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | depois de uma batida |
| 08 | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | troca de faixa fechando o rival |
| 09 | くたばれ！ | Kutabare! | Vai à m***! / Morre! | G | raiva máxima (batida forte, perde posição) |
| 10 | 失せろ！ | Usero! | Some daqui! | G/F | pressão forte atrás |
| 11 | 邪魔するなら潰すぞ！ | Jama suru nara tsubusu zo! | Se atrapalhar, eu esmago! | F | ameaça antes de bater |
| 12 | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | ultrapassa devagar |
| 13 | どこ見て運転してんだ！ | Doko mite unten shitenda! | Onde cê tá olhando?! | G | bateu de lado |
| 14 | ぶつけやがったな、やってやる！ | Butsukeyagatta na, yatte yaru! | Bateu em mim? É guerra! | G | revida |
| 15 | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | aceita o desafio |
| 16 | ははは、ざまあみろ！ | Hahaha, zamā miro! | Haha, bem feito! | D | rival bate/derrapa |
| 17 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | ultrapassa |
| 18 | 遅すぎて話にならねえな。 | Ososugite hanashi ni naranee na. | Tão lento que nem dá conversa. | F | lidera folgado |
| 19 | 俺の道だ、邪魔すんな！ | Ore no michi da, jama sun'na! | A estrada é minha! | G | na liderança, pressionado |
| 20 | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | início do duelo |
| 21 | おい、もう終わりか？ | Oi, mō owari ka? | Já acabou? | D/F | player perde velocidade |
| 22 | 待て、この野郎！ | Mate, kono yarō! | Espera, seu...! | G | perseguindo |
| 23 | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | levou dano grave |
| 24 | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | perdeu a corrida |
| 25 | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | foi ultrapassado |
| 26 | 見事だ…今回は負けを認める。 | Migoto da… kondo wa make o mitomeru. | Admirável... dessa vez eu perdi. | R | derrota digna |
| 27 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | trânsito lento |
| 28 | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | boost/nitro, intro |
| 29 | ビビってんのか？ | Bibitten no ka? | Tá com medo? | D | player freia perto |
| 30 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | player abre passagem |

## B. Prompt para colar

```
/tarefa Implementar o sistema de VOZES e o BOTÃO DE VOZ, conforme docs/Documentos/PROMPT_18_VOZES_RIVAIS.md (leia a tabela de 30 falas). Skill godot-dekotora.

1. DADOS: game/data/voices/ com um recurso por fala (id, texto japonês, romaji, português, tom, gatilhos, intensidade, arquivo por voz). Textos de UI vêm de i18n; a legenda sai em português, com opção de mostrar kanji e romaji.
2. VOZES (personalidades): cada rival tem UMA voz fixa e um perfil de falas. Crie 5 arquétipos: (a) yankii agressivo (voz grave rouca), (b) educado frio/irônico, (c) debochado jovem (ri muito), (d) veterano respeitoso, (e) mulher durona (onee-san). Cada rival usa as falas do seu perfil (ex.: o educado usa 04, 05, 27, 18, 26; o agressivo usa 01, 03, 09, 11, 19). Começar com 3 vozes x 24 falas = 72 arquivos; as outras entram depois.
3. GATILHOS: ligar a falas aos eventos da simulação (tabela, coluna "Quando toca"): ultrapassagem, fechada, batida (dada e sofrida), perder/ganhar posição, rival bate, dano grave, boost, vitória/derrota, início do duelo (intro do duelo, junto da faixa do piloto). Regras: no máximo 1 fala por rival a cada 8 s, 1 fala simultânea no total (prioridade por intensidade), chance configurável por gatilho para não repetir; evitar repetir a mesma fala 2 vezes seguidas.
4. BOTÃO DE VOZ DO JOGADOR: botão ao lado da buzina (celular) e tecla V (PC). Toque curto = provocação padrão da voz do jogador; segurar abre uma roda com 4 falas rápidas (provocar: 01/15/29; educado: 04/27; agradecer: 30; xingar: 09). Recarga de 4 s. O jogador escolhe a voz dele na garagem. A fala do jogador pode fazer o rival revidar (chance) e muda o humor do rival (mais agressivo por alguns segundos).
5. REDE: nunca enviar áudio; enviar só (evento, id da fala, id da voz) no snapshot/mensagem, e cada cliente toca localmente. Servidor decide quem fala (determinístico por semente). Subir a versão do protocolo se mudar o formato.
6. ÁUDIO: ducking suave do motor e da música durante a fala, volume próprio (Configurações: "Vozes"), leve filtro de rádio/abafado quando o rival está longe, e um pouco de reverb dentro de túnel. Opção "Falas fortes" (liga/desliga): desligada usa só as educadas e as de respeito.
7. ARQUIVOS: game/assets/audio/voices/<voz>/<id>.ogg (nomes: yankii_01.ogg etc.). O jogo precisa funcionar sem os arquivos (legenda aparece, sem som, sem crash) até o Marco gerar.
8. DOC: crie docs/AUDIO_VOZES.md com, para CADA voz e fala, o texto exato a colar no ElevenLabs, o nome do arquivo, a duração alvo (0,6 a 2,5 s), e a direção de interpretação (ver abaixo). Gere também uma planilha CSV com id, voz, texto, tom, arquivo.
9. TESTE: cena de teste de vozes (lista, botão tocar, simula gatilhos) e teste automático de que todo gatilho encontra pelo menos 1 fala e que nenhuma fala toca em cima da outra.
```

## C. Como o Marco gera as vozes no ElevenLabs

- Criar 3 a 5 vozes em "Voice Design" (descrever a voz em texto): ex. "homem japonês de 35 anos, voz grave e rouca, caminhoneiro briguento"; "homem japonês de 28 anos, voz calma, fria e educada, sarcástico"; "jovem japonês debochado, ri com facilidade"; "veterano de 60 anos, voz firme e respeitosa"; "mulher japonesa de 30 anos, voz forte e durona".
- Idioma: japonês. Para emoção, usar o modelo mais expressivo que a conta tiver (ex.: Eleven v3, que aceita marcações entre colchetes como [shouting], [angry], [laughs], [whispers]); em modelos sem marcação, baixar "Stability" e subir "Style".
- Gerar cada fala 2 a 3 vezes e escolher a melhor; exportar e entregar ao PC.
- Custo: 72 falas curtas gastam poucos créditos; as outras vozes entram aos poucos.
- Faixa etária da loja: declarar linguagem agressiva no questionário de classificação da Google Play.
