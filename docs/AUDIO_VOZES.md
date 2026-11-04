# AUDIO_VOZES — vozes dos rivais e do jogador (T-276)

> Gerado por `godot --headless --path game -s res://tools_dev/gen_voice_docs_t276.gd` a partir de `game/data/voices/`
> (textos em `tools/gen_voice_data_t276.py`). Não edite à mão: mude o gerador e rode os dois de novo. Planilha: `docs/audio_vozes.csv`.

## Como gerar no ElevenLabs

- **Todas as vozes falam JAPONÊS.** Crie cada voz em *Voice Design* colando o prompt em inglês da seção da voz (idioma japonês), gere 3 prévias e fique com a que mais bate com o timbre descrito. Os timbres foram escolhidos para serem bem diferentes entre si.
- Modelo: o mais expressivo da conta (ex.: **Eleven v3**, que aceita as marcações entre colchetes como `[shouting]`, `[laughs]`). Em modelo sem marcação, cole só o japonês (coluna *Japonês*) e baixe *Stability* / suba *Style*.
- Gere cada fala 2–3 vezes e fique com a melhor. **Duração alvo 0,6 a 2,5 s** (coluna *Dur.*): corte o silêncio do começo e do fim.
- Depois de gerar ou trocar um arquivo, rode `python tools/gen_voices.py --durations` (T-280): mede a duração REAL de cada .ogg e grava nos dados (`VoiceDef.audio_durations`). O diretor de falas segura o canal pelo maior entre o alvo e o real, para uma fala nunca tocar em cima da outra. Na coluna *Dur.*, "real" é o arquivo que está no jogo.
- Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg` (ex.: `yankii_m35/yankii_m35_01.ogg`). `.mp3` e `.wav` com o mesmo nome também funcionam. Mono, 44,1 ou 48 kHz, pico em −1 dBFS, volume parecido entre as falas.
- O jogo funciona sem os arquivos: a legenda aparece e nada toca. Arquivo novo vale depois de abrir o editor uma vez (ou `godot --headless --path game --import`).
- Sem ofensa a raça, etnia, religião ou grupo; nada de palavrão extremo. Na Google Play, declarar linguagem agressiva.

## Vozes

| Voz (id) | Gênero | Idade | Arquétipo | Leva | Quem usa |
| --- | --- | --- | --- | --- | --- |
| `anego_f30` | feminina | 30 (adulto(a)) | durona | **1 (gerar primeiro)** | rival Trovão Rosa |
| `oyaji_m60` | masculina | 60 (veterano(a)) | veterano | **1 (gerar primeiro)** | rival Imperador da Estrada |
| `yankii_m35` | masculina | 35 (adulto(a)) | yankii | **1 (gerar primeiro)** | jogador (padrão), rival Dragão de Aço |
| `aniki_m40` | masculina | 40 (adulto(a)) | durona | 2 | jogador (garagem), bots por sorteio |
| `kozo_f18` | feminina | 18 (jovem) | debochado | 2 | jogador (garagem), bots por sorteio |
| `kozo_m19` | masculina | 19 (jovem) | debochado | 2 | jogador (garagem), bots por sorteio |
| `oyaji_f60` | feminina | 60 (veterano(a)) | veterano | 2 | jogador (garagem), bots por sorteio |
| `reigi_f32` | feminina | 32 (adulto(a)) | educado | 2 | jogador (garagem), bots por sorteio |
| `reigi_m30` | masculina | 30 (adulto(a)) | educado | 2 | rival Lua Cromada |
| `yankii_f22` | feminina | 22 (jovem) | yankii | 2 | jogador (garagem), bots por sorteio |
| `yankii_m20` | masculina | 20 (jovem) | yankii | 2 | jogador (garagem), bots por sorteio |
| `boss_m50` | masculina | 50 (veterano(a)) | educado | 3 | jogador (garagem), bots por sorteio |
| `cool_f30` | feminina | 30 (adulto(a)) | veterano | 3 | jogador (garagem), bots por sorteio |
| `fierce_f20` | feminina | 20 (jovem) | durona | 3 | jogador (garagem), bots por sorteio |
| `gentle_f18` | feminina | 18 (jovem) | educado | 3 | jogador (garagem), bots por sorteio |
| `leader_m35` | masculina | 35 (adulto(a)) | veterano | 3 | jogador (garagem), bots por sorteio |
| `rookie_m18` | masculina | 18 (jovem) | yankii | 3 | jogador (garagem), bots por sorteio |

Leva 1 = 3 vozes × 24 falas = 72 arquivos. As outras vozes ficam prontas nos dados (legenda) e entram quando forem geradas. Leva 3 (T-292) = 6 vozes originais de tom dramático (vilão, líder, novato, serena, brava, tímida), cada uma com o próprio jeito de falar as mesmas falas; por enquanto só 3 amostras por voz.

## `anego_f30` — durona, mulher, 30 anos (LEVA 1)

- **Timbre:** Mulher de 30 anos. Contralto FORTE e encorpado, projeta a voz, confiante; a onee-san que manda no comboio.
- **Voice Design (colar no ElevenLabs):** `A 30-year-old Japanese woman, strong full-bodied contralto that projects, confident and commanding, the tough big-sister boss (anego) of a truck convoy. Native Japanese.`
- **Direção geral:** durão/durona: voz que manda, projeta, confiante. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `anego_f30_01.ogg` | [shouting] どきな！ | どきな！ | Dokina! | Sai da frente! | G | 0.7 s (real 0.80) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_02.ogg` | [shouting] 邪魔よ、どきな！ | 邪魔よ、どきな！ | Jama yo, dokina! | Tá atrapalhando, sai! | G | 1.3 s (real 1.53) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_03.ogg` | [angry] 死にたいのかい、あんた！ | 死にたいのかい、あんた！ | Shinitai no kai, anta! | Tá querendo morrer, seu...! | G/F | 1.6 s (real 1.61) | raiva contida que explode no fim, voz baixa e perigosa |
| `anego_f30_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s (real 1.62) | educado na superfície, ironia no sorriso, ritmo calmo |
| `anego_f30_06.ogg` | [shouting] 邪魔なのよ！ | 邪魔なのよ！ | Jama na no yo! | Você está me atrapalhando! | G | 1.2 s (real 1.26) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_07.ogg` | [shouting] ふざけんじゃないよ！ | ふざけんじゃないよ！ | Fuzaken ja nai yo! | Tá de brincadeira?! | G | 1.0 s (real 1.35) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_08.ogg` | [shouting] 危ないじゃない、バカ！ | 危ないじゃない、バカ！ | Abunai ja nai, baka! | Perigoso, seu idiota! | G | 1.6 s (real 1.55) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_09.ogg` | [shouting] くたばりな！ | くたばりな！ | Kutabarina! | Vai à m***! | G | 0.8 s (real 1.12) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_10.ogg` | [angry] 失せな！ | 失せな！ | Usena! | Some daqui! | G/F | 0.7 s (real 1.16) | raiva contida que explode no fim, voz baixa e perigosa |
| `anego_f30_12.ogg` | [mockingly] 遅いのよ！ | 遅いのよ！ | Osoi no yo! | Você é lento! | D/G | 1.0 s (real 1.37) | deboche com irritação, quase rindo |
| `anego_f30_13.ogg` | [shouting] どこ見て運転してんのよ！ | どこ見て運転してんのよ！ | Doko mite unten shiten no yo! | Onde cê tá olhando?! | G | 1.8 s (real 1.83) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_15.ogg` | [confident] 上等よ、かかってきな！ | 上等よ、かかってきな！ | Jōtō yo, kakatte kina! | Beleza, vem! | C | 1.5 s (real 1.75) | confiante e firme, sorriso na voz, volume médio |
| `anego_f30_16.ogg` | [laughs] [mockingly] あはは、ざまあみろ！ | あはは、ざまあみろ！ | Ahaha, zamā miro! | Haha, bem feito! | D | 1.8 s (real 2.29) | deboche, risada no começo ou no fim, entonação cantada |
| `anego_f30_17.ogg` | [confident] 悪いわね、先に行かせてもらうわ。 | 悪いわね、先に行かせてもらうわ。 | Warui wa ne, saki ni ikasete morau wa. | Foi mal, vou na frente. | C | 2.2 s (real 2.17) | confiante e firme, sorriso na voz, volume médio |
| `anego_f30_20.ogg` | [excited] 勝負よ！ | 勝負よ！ | Shōbu yo! | Vamos nessa! | G/C | 0.9 s (real 0.84) | empolgado, grito de guerra curto, cheio de energia |
| `anego_f30_21.ogg` | [sarcastic] あら、もうおしまい？ | あら、もうおしまい？ | Ara, mō oshimai? | Já acabou? | D/F | 1.4 s (real 1.56) | deboche frio, pausa curta antes da pergunta |
| `anego_f30_23.ogg` | [sighs] しまった、やっちゃった… | しまった、やっちゃった… | Shimatta, yacchatta… | Droga, me ferrei… | R | 1.7 s (real 2.50) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `anego_f30_24.ogg` | [shouting] 覚えてなさいよ！ | 覚えてなさいよ！ | Oboetenasai yo! | Vou me lembrar disso! | G | 1.0 s (real 1.31) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `anego_f30_25.ogg` | [frustrated] くっ、やられた！ | くっ、やられた！ | Ku', yarareta! | Droga, me pegou! | R/G | 1.2 s (real 1.56) | frustração rápida, entre os dentes |
| `anego_f30_26.ogg` | [sighs] 見事ね…今度は負けを認めるわ。 | 見事ね…今度は負けを認めるわ。 | Migoto ne… kondo wa make o mitomeru wa. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 2.90) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `anego_f30_27.ogg` | [politely] ちょっと通して、急いでるの。 | ちょっと通して、急いでるの。 | Chotto tōshite, isoideru no. | Deixa passar, tô com pressa. | E | 2.2 s (real 2.23) | educado na superfície, ironia no sorriso, ritmo calmo |
| `anego_f30_28.ogg` | [excited] 道を空けな、デコトラ魂を見せてあげる！ | 道を空けな、デコトラ魂を見せてあげる！ | Michi o akena, dekotora damashii o misete ageru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.05) | empolgado, grito de guerra curto, cheio de energia |
| `anego_f30_29.ogg` | [mockingly] ビビってんの？ | ビビってんの？ | Bibitten no? | Tá com medo? | D | 1.0 s (real 1.12) | deboche, risada no começo ou no fim, entonação cantada |
| `anego_f30_30.ogg` | [confident] ありがとね、助かったわ。 | ありがとね、助かったわ。 | Arigato ne, tasukatta wa. | Valeu, ajudou. | C | 1.7 s (real 1.83) | confiante e firme, sorriso na voz, volume médio |

## `oyaji_m60` — veterano, homem, 60 anos (LEVA 1)

- **Timbre:** Homem de 60 anos. BAIXO grave, firme e pausado, voz gasta pelo tempo mas calma; respeito e autoridade.
- **Voice Design (colar no ElevenLabs):** `A 60-year-old Japanese man, deep bass voice worn by years on the road, firm, slow and calm, a respected veteran truck driver with natural authority. Native Japanese.`
- **Direção geral:** veterano: firme e pausado, autoridade, nunca histérico. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `oyaji_m60_01.ogg` | [firmly] どけっ！ | どけっ！ | Doke! | Sai da frente! | G | 0.7 s (real 0.87) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_02.ogg` | [firmly] 邪魔だ、どけよ！ | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | 1.3 s (real 1.74) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s (real 1.99) | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_m60_05.ogg` | [politely] 前、空けてくれません？ | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | 1.5 s (real 1.86) | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_m60_06.ogg` | [firmly] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s (real 1.43) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_07.ogg` | [firmly] ふざけんな！ | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | 1.0 s (real 1.31) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_10.ogg` | [firmly] 失せろ！ | 失せろ！ | Usero! | Some daqui! | G/F | 0.7 s (real 1.17) | raiva contida que explode no fim, voz baixa e perigosa |
| `oyaji_m60_11.ogg` | [coldly] 邪魔するなら潰すぞ！ | 邪魔するなら潰すぞ！ | Jama suru nara tsubusu zo! | Se atrapalhar, eu esmago! | F | 1.9 s (real 2.21) | frio e lento, ameaça falada quase sem subir o volume |
| `oyaji_m60_12.ogg` | [mockingly] 遅えんだよ！ | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | 1.0 s (real 1.56) | deboche com irritação, quase rindo |
| `oyaji_m60_14.ogg` | [firmly] ぶつけやがったな、やってやる！ | ぶつけやがったな、やってやる！ | Butsukeyagatta na, yatte yaru! | Bateu em mim? É guerra! | G | 2.1 s (real 2.59) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_15.ogg` | [confident] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s (real 2.38) | confiante e firme, sorriso na voz, volume médio |
| `oyaji_m60_17.ogg` | [confident] 悪いな、先に行かせてもらうぜ。 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | 2.2 s (real 2.73) | confiante e firme, sorriso na voz, volume médio |
| `oyaji_m60_18.ogg` | [coldly] 遅すぎて話にならねえな。 | 遅すぎて話にならねえな。 | Ososugite hanashi ni naranee na. | Tão lento que nem dá conversa. | F | 2.0 s (real 2.48) | frio e lento, ameaça falada quase sem subir o volume |
| `oyaji_m60_19.ogg` | [firmly] 俺の道だ、邪魔すんな！ | 俺の道だ、邪魔すんな！ | Ore no michi da, jama sun'na! | A estrada é minha! | G | 1.9 s (real 2.09) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_20.ogg` | [excited] 勝負だ！ | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | 0.9 s (real 1.12) | empolgado, grito de guerra curto, cheio de energia |
| `oyaji_m60_21.ogg` | [sarcastic] おい、もう終わりか？ | おい、もう終わりか？ | Oi, mō owari ka? | Já acabou? | D/F | 1.4 s (real 1.69) | deboche frio, pausa curta antes da pergunta |
| `oyaji_m60_22.ogg` | [firmly] 待て、この野郎！ | 待て、この野郎！ | Mate, kono yarō! | Espera, seu...! | G | 1.2 s (real 1.83) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_23.ogg` | [sighs] しまった、やっちまった… | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | 1.7 s (real 2.62) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `oyaji_m60_24.ogg` | [firmly] 覚えてろよ！ | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | 1.0 s (real 1.17) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_m60_25.ogg` | [frustrated] くそっ、やられた！ | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | 1.2 s (real 1.81) | frustração rápida, entre os dentes |
| `oyaji_m60_26.ogg` | [sighs] 見事だ…今度は負けを認める。 | 見事だ…今度は負けを認める。 | Migoto da… kondo wa make o mitomeru. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.59) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `oyaji_m60_27.ogg` | [politely] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s (real 2.19) | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_m60_28.ogg` | [excited] 道を空けろ、デコトラ魂を見せてやる！ | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.52) | empolgado, grito de guerra curto, cheio de energia |
| `oyaji_m60_30.ogg` | [confident] ありがとよ、助かったぜ。 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | 1.7 s (real 2.34) | confiante e firme, sorriso na voz, volume médio |

## `yankii_m35` — yankii, homem, 35 anos (LEVA 1)

- **Timbre:** Homem de 35 anos. Voz GRAVE e ROUCA, garganta arranhada de quem grita no rádio, fala rápida arrastando as vogais, briguento.
- **Voice Design (colar no ElevenLabs):** `A 35-year-old Japanese man, deep raspy gravelly voice, an aggressive delinquent 'yankii' truck driver who shouts a lot. Rough, fast, slurred speech. Native Japanese.`
- **Direção geral:** yankii: arrasta as vogais, garganta, sem polidez. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `yankii_m35_01.ogg` | [shouting] どけっ！ | どけっ！ | Doke! | Sai da frente! | G | 0.7 s (real 0.99) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_02.ogg` | [shouting] 邪魔だ、どけよ！ | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | 1.3 s (real 1.85) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_03.ogg` | [angry] 死にてえのか、てめえ！ | 死にてえのか、てめえ！ | Shinitee no ka, temee! | Tá querendo morrer, seu...! | G/F | 1.6 s (real 1.87) | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_m35_06.ogg` | [shouting] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s (real 1.41) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_07.ogg` | [shouting] ふざけんな！ | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | 1.0 s (real 1.25) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_08.ogg` | [shouting] 危ねえだろ、バカ野郎！ | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.6 s (real 1.96) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_09.ogg` | [shouting] くたばれ！ | くたばれ！ | Kutabare! | Vai à m***! | G | 0.8 s (real 1.10) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_10.ogg` | [angry] 失せろ！ | 失せろ！ | Usero! | Some daqui! | G/F | 0.7 s (real 1.20) | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_m35_11.ogg` | [coldly] 邪魔するなら潰すぞ！ | 邪魔するなら潰すぞ！ | Jama suru nara tsubusu zo! | Se atrapalhar, eu esmago! | F | 1.9 s (real 1.93) | frio e lento, ameaça falada quase sem subir o volume |
| `yankii_m35_12.ogg` | [mockingly] 遅えんだよ！ | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | 1.0 s (real 1.51) | deboche com irritação, quase rindo |
| `yankii_m35_13.ogg` | [shouting] どこ見て運転してんだ！ | どこ見て運転してんだ！ | Doko mite unten shitenda! | Onde cê tá olhando?! | G | 1.8 s (real 1.75) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_14.ogg` | [shouting] ぶつけやがったな、やってやる！ | ぶつけやがったな、やってやる！ | Butsukeyagatta na, yatte yaru! | Bateu em mim? É guerra! | G | 2.1 s (real 2.11) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_15.ogg` | [confident] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s (real 2.54) | confiante e firme, sorriso na voz, volume médio |
| `yankii_m35_16.ogg` | [laughs] [mockingly] ははは、ざまあみろ！ | ははは、ざまあみろ！ | Hahaha, zamā miro! | Haha, bem feito! | D | 1.8 s (real 3.48) | deboche, risada no começo ou no fim, entonação cantada |
| `yankii_m35_17.ogg` | [confident] 悪いな、先に行かせてもらうぜ。 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | 2.2 s (real 2.77) | confiante e firme, sorriso na voz, volume médio |
| `yankii_m35_19.ogg` | [shouting] 俺の道だ、邪魔すんな！ | 俺の道だ、邪魔すんな！ | Ore no michi da, jama sun'na! | A estrada é minha! | G | 1.9 s (real 2.38) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_20.ogg` | [excited] 勝負だ！ | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | 0.9 s (real 1.05) | empolgado, grito de guerra curto, cheio de energia |
| `yankii_m35_22.ogg` | [shouting] 待て、この野郎！ | 待て、この野郎！ | Mate, kono yarō! | Espera, seu...! | G | 1.2 s (real 1.45) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_23.ogg` | [sighs] しまった、やっちまった… | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | 1.7 s (real 2.67) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `yankii_m35_24.ogg` | [shouting] 覚えてろよ！ | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | 1.0 s (real 1.33) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m35_25.ogg` | [frustrated] くそっ、やられた！ | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | 1.2 s (real 1.97) | frustração rápida, entre os dentes |
| `yankii_m35_27.ogg` | [politely] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s (real 2.52) | educado na superfície, ironia no sorriso, ritmo calmo |
| `yankii_m35_28.ogg` | [excited] 道を空けろ、デコトラ魂を見せてやる！ | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.19) | empolgado, grito de guerra curto, cheio de energia |
| `yankii_m35_30.ogg` | [confident] ありがとよ、助かったぜ。 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | 1.7 s (real 2.46) | confiante e firme, sorriso na voz, volume médio |

## `aniki_m40` — durona, homem, 40 anos

- **Timbre:** Homem de 40 anos. Caminhoneiro de ESTRADA: voz RASGADA e rouca de tanto gritar, fala ALTO como por cima do motor e do vento, aniki durão e barulhento (T-278).
- **Voice Design (colar no ElevenLabs):** `A 40-year-old Japanese long-haul truck driver, hoarse torn voice worn out from years of shouting, loud and strained, always yelling as if over a roaring diesel engine and highway wind, rough tough big-brother (aniki) road guy. Native Japanese.`
- **Direção geral:** durão/durona: voz que manda, projeta, confiante. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `aniki_m40_01.ogg` | [shouting] どけっ！ | どけっ！ | Doke! | Sai da frente! | G | 0.7 s (real 1.12) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_02.ogg` | [shouting] 邪魔だ、どけよ！ | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | 1.3 s (real 1.80) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_03.ogg` | [angry] 死にてえのか、てめえ！ | 死にてえのか、てめえ！ | Shinitee no ka, temee! | Tá querendo morrer, seu...! | G/F | 1.6 s (real 1.89) | raiva contida que explode no fim, voz baixa e perigosa |
| `aniki_m40_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s (real 2.11) | educado na superfície, ironia no sorriso, ritmo calmo |
| `aniki_m40_06.ogg` | [shouting] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s (real 1.43) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_07.ogg` | [shouting] ふざけんな！ | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | 1.0 s (real 1.20) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_08.ogg` | [shouting] 危ねえだろ、バカ野郎！ | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.6 s (real 1.98) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_09.ogg` | [shouting] くたばれ！ | くたばれ！ | Kutabare! | Vai à m***! | G | 0.8 s (real 1.02) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_10.ogg` | [angry] 失せろ！ | 失せろ！ | Usero! | Some daqui! | G/F | 0.7 s (real 0.97) | raiva contida que explode no fim, voz baixa e perigosa |
| `aniki_m40_12.ogg` | [mockingly] 遅えんだよ！ | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | 1.0 s (real 1.63) | deboche com irritação, quase rindo |
| `aniki_m40_13.ogg` | [shouting] どこ見て運転してんだ！ | どこ見て運転してんだ！ | Doko mite unten shitenda! | Onde cê tá olhando?! | G | 1.8 s (real 1.96) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_15.ogg` | [confident] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s (real 2.27) | confiante e firme, sorriso na voz, volume médio |
| `aniki_m40_16.ogg` | [laughs] [mockingly] ははは、ざまあみろ！ | ははは、ざまあみろ！ | Hahaha, zamā miro! | Haha, bem feito! | D | 1.8 s (real 3.77) | deboche, risada no começo ou no fim, entonação cantada |
| `aniki_m40_17.ogg` | [confident] 悪いな、先に行かせてもらうぜ。 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | 2.2 s (real 2.96) | confiante e firme, sorriso na voz, volume médio |
| `aniki_m40_20.ogg` | [excited] 勝負だ！ | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | 0.9 s (real 0.84) | empolgado, grito de guerra curto, cheio de energia |
| `aniki_m40_21.ogg` | [sarcastic] おい、もう終わりか？ | おい、もう終わりか？ | Oi, mō owari ka? | Já acabou? | D/F | 1.4 s (real 1.51) | deboche frio, pausa curta antes da pergunta |
| `aniki_m40_23.ogg` | [sighs] しまった、やっちまった… | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | 1.7 s (real 2.92) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `aniki_m40_24.ogg` | [shouting] 覚えてろよ！ | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | 1.0 s (real 1.56) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `aniki_m40_25.ogg` | [frustrated] くそっ、やられた！ | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | 1.2 s (real 1.91) | frustração rápida, entre os dentes |
| `aniki_m40_26.ogg` | [sighs] 見事だ…今度は負けを認める。 | 見事だ…今度は負けを認める。 | Migoto da… kondo wa make o mitomeru. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.42) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `aniki_m40_27.ogg` | [politely] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s (real 2.36) | educado na superfície, ironia no sorriso, ritmo calmo |
| `aniki_m40_28.ogg` | [excited] 道を空けろ、デコトラ魂を見せてやる！ | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.54) | empolgado, grito de guerra curto, cheio de energia |
| `aniki_m40_29.ogg` | [mockingly] ビビってんのか？ | ビビってんのか？ | Bibitten no ka? | Tá com medo? | D | 1.0 s (real 1.37) | deboche, risada no começo ou no fim, entonação cantada |
| `aniki_m40_30.ogg` | [confident] ありがとよ、助かったぜ。 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | 1.7 s (real 2.40) | confiante e firme, sorriso na voz, volume médio |

## `kozo_f18` — debochado, mulher, 18 anos

- **Timbre:** Mulher de 18 anos. Soprano BRILHANTE, risadinha zombeteira, provocadora e rápida.
- **Voice Design (colar no ElevenLabs):** `An 18-year-old Japanese girl, bright high voice, mocking giggle, playful and provocative, fast talker. Native Japanese.`
- **Direção geral:** debochado: ri muito, provoca, ritmo rápido. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `kozo_f18_01.ogg` | [shouting] どきな！ | どきな！ | Dokina! | Sai da frente! | G | 0.7 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_02.ogg` | [shouting] 邪魔よ、どきな！ | 邪魔よ、どきな！ | Jama yo, dokina! | Tá atrapalhando, sai! | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `kozo_f18_06.ogg` | [shouting] 邪魔なのよ！ | 邪魔なのよ！ | Jama na no yo! | Você está me atrapalhando! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_07.ogg` | [shouting] ふざけんじゃないよ！ | ふざけんじゃないよ！ | Fuzaken ja nai yo! | Tá de brincadeira?! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_08.ogg` | [shouting] 危ないじゃない、バカ！ | 危ないじゃない、バカ！ | Abunai ja nai, baka! | Perigoso, seu idiota! | G | 1.6 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_09.ogg` | [shouting] くたばりな！ | くたばりな！ | Kutabarina! | Vai à m***! | G | 0.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_10.ogg` | [angry] 失せな！ | 失せな！ | Usena! | Some daqui! | G/F | 0.7 s | raiva contida que explode no fim, voz baixa e perigosa |
| `kozo_f18_12.ogg` | [laughs] [mockingly] 遅いのよ！ | 遅いのよ！ | Osoi no yo! | Você é lento! | D/G | 1.0 s | deboche com irritação, quase rindo |
| `kozo_f18_14.ogg` | [shouting] ぶつけたわね、やってやろうじゃない！ | ぶつけたわね、やってやろうじゃない！ | Butsuketa wa ne, yatte yarō ja nai! | Bateu em mim? É guerra! | G | 2.1 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_15.ogg` | [laughs] [confident] 上等よ、かかってきな！ | 上等よ、かかってきな！ | Jōtō yo, kakatte kina! | Beleza, vem! | C | 1.5 s | confiante e firme, sorriso na voz, volume médio |
| `kozo_f18_16.ogg` | [laughs] [mockingly] あはは、ざまあみろ！ | あはは、ざまあみろ！ | Ahaha, zamā miro! | Haha, bem feito! | D | 1.8 s | deboche, risada no começo ou no fim, entonação cantada |
| `kozo_f18_17.ogg` | [laughs] [confident] 悪いわね、先に行かせてもらうわ。 | 悪いわね、先に行かせてもらうわ。 | Warui wa ne, saki ni ikasete morau wa. | Foi mal, vou na frente. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `kozo_f18_18.ogg` | [coldly] 遅すぎて話にならないわね。 | 遅すぎて話にならないわね。 | Ososugite hanashi ni naranai wa ne. | Tão lento que nem dá conversa. | F | 2.0 s | frio e lento, ameaça falada quase sem subir o volume |
| `kozo_f18_20.ogg` | [excited] 勝負よ！ | 勝負よ！ | Shōbu yo! | Vamos nessa! | G/C | 0.9 s | empolgado, grito de guerra curto, cheio de energia |
| `kozo_f18_21.ogg` | [laughs] [sarcastic] あら、もうおしまい？ | あら、もうおしまい？ | Ara, mō oshimai? | Já acabou? | D/F | 1.4 s | deboche frio, pausa curta antes da pergunta |
| `kozo_f18_22.ogg` | [shouting] 待ちな、この野郎！ | 待ちな、この野郎！ | Machina, kono yarō! | Espera, seu...! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_23.ogg` | [sighs] しまった、やっちゃった… | しまった、やっちゃった… | Shimatta, yacchatta… | Droga, me ferrei… | R | 1.7 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `kozo_f18_24.ogg` | [shouting] 覚えてなさいよ！ | 覚えてなさいよ！ | Oboetenasai yo! | Vou me lembrar disso! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_f18_25.ogg` | [frustrated] くっ、やられた！ | くっ、やられた！ | Ku', yarareta! | Droga, me pegou! | R/G | 1.2 s | frustração rápida, entre os dentes |
| `kozo_f18_27.ogg` | [politely] ちょっと通して、急いでるの。 | ちょっと通して、急いでるの。 | Chotto tōshite, isoideru no. | Deixa passar, tô com pressa. | E | 2.2 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `kozo_f18_28.ogg` | [excited] 道を空けな、デコトラ魂を見せてあげる！ | 道を空けな、デコトラ魂を見せてあげる！ | Michi o akena, dekotora damashii o misete ageru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `kozo_f18_29.ogg` | [laughs] [mockingly] ビビってんの？ | ビビってんの？ | Bibitten no? | Tá com medo? | D | 1.0 s | deboche, risada no começo ou no fim, entonação cantada |
| `kozo_f18_30.ogg` | [laughs] [confident] ありがとね、助かったわ。 | ありがとね、助かったわ。 | Arigato ne, tasukatta wa. | Valeu, ajudou. | C | 1.7 s | confiante e firme, sorriso na voz, volume médio |

## `kozo_m19` — debochado, homem, 19 anos

- **Timbre:** Homem de 19 anos. Tenor LEVE e agudo, RI o tempo todo, fala cantada provocando.
- **Voice Design (colar no ElevenLabs):** `A 19-year-old Japanese guy, light high tenor, laughs constantly, teasing sing-song mocking tone, cheeky brat. Native Japanese.`
- **Direção geral:** debochado: ri muito, provoca, ritmo rápido. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `kozo_m19_01.ogg` | [shouting] どけっ！ | どけっ！ | Doke! | Sai da frente! | G | 0.7 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_02.ogg` | [shouting] 邪魔だ、どけよ！ | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `kozo_m19_06.ogg` | [shouting] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_07.ogg` | [shouting] ふざけんな！ | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_08.ogg` | [shouting] 危ねえだろ、バカ野郎！ | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.6 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_09.ogg` | [shouting] くたばれ！ | くたばれ！ | Kutabare! | Vai à m***! | G | 0.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_10.ogg` | [angry] 失せろ！ | 失せろ！ | Usero! | Some daqui! | G/F | 0.7 s | raiva contida que explode no fim, voz baixa e perigosa |
| `kozo_m19_12.ogg` | [laughs] [mockingly] 遅えんだよ！ | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | 1.0 s | deboche com irritação, quase rindo |
| `kozo_m19_14.ogg` | [shouting] ぶつけやがったな、やってやる！ | ぶつけやがったな、やってやる！ | Butsukeyagatta na, yatte yaru! | Bateu em mim? É guerra! | G | 2.1 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_15.ogg` | [laughs] [confident] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s | confiante e firme, sorriso na voz, volume médio |
| `kozo_m19_16.ogg` | [laughs] [mockingly] ははは、ざまあみろ！ | ははは、ざまあみろ！ | Hahaha, zamā miro! | Haha, bem feito! | D | 1.8 s | deboche, risada no começo ou no fim, entonação cantada |
| `kozo_m19_17.ogg` | [laughs] [confident] 悪いな、先に行かせてもらうぜ。 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `kozo_m19_18.ogg` | [coldly] 遅すぎて話にならねえな。 | 遅すぎて話にならねえな。 | Ososugite hanashi ni naranee na. | Tão lento que nem dá conversa. | F | 2.0 s | frio e lento, ameaça falada quase sem subir o volume |
| `kozo_m19_20.ogg` | [excited] 勝負だ！ | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | 0.9 s | empolgado, grito de guerra curto, cheio de energia |
| `kozo_m19_21.ogg` | [laughs] [sarcastic] おい、もう終わりか？ | おい、もう終わりか？ | Oi, mō owari ka? | Já acabou? | D/F | 1.4 s | deboche frio, pausa curta antes da pergunta |
| `kozo_m19_22.ogg` | [shouting] 待て、この野郎！ | 待て、この野郎！ | Mate, kono yarō! | Espera, seu...! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_23.ogg` | [sighs] しまった、やっちまった… | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | 1.7 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `kozo_m19_24.ogg` | [shouting] 覚えてろよ！ | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `kozo_m19_25.ogg` | [frustrated] くそっ、やられた！ | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | 1.2 s | frustração rápida, entre os dentes |
| `kozo_m19_27.ogg` | [politely] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `kozo_m19_28.ogg` | [excited] 道を空けろ、デコトラ魂を見せてやる！ | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `kozo_m19_29.ogg` | [laughs] [mockingly] ビビってんのか？ | ビビってんのか？ | Bibitten no ka? | Tá com medo? | D | 1.0 s | deboche, risada no começo ou no fim, entonação cantada |
| `kozo_m19_30.ogg` | [laughs] [confident] ありがとよ、助かったぜ。 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | 1.7 s | confiante e firme, sorriso na voz, volume médio |

## `oyaji_f60` — veterano, mulher, 60 anos

- **Timbre:** Mulher de 60 anos. Contralto MADURO, levemente rouco, firme e calorosa; caminhoneira veterana que já viu tudo.
- **Voice Design (colar no ElevenLabs):** `A 60-year-old Japanese woman, mature warm contralto, slightly husky, firm and steady, a veteran female truck driver who has seen it all. Native Japanese.`
- **Direção geral:** veterano: firme e pausado, autoridade, nunca histérico. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `oyaji_f60_01.ogg` | [firmly] どきな！ | どきな！ | Dokina! | Sai da frente! | G | 0.7 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_02.ogg` | [firmly] 邪魔よ、どきな！ | 邪魔よ、どきな！ | Jama yo, dokina! | Tá atrapalhando, sai! | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_f60_05.ogg` | [politely] 前、空けてくれません？ | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_f60_06.ogg` | [firmly] 邪魔なのよ！ | 邪魔なのよ！ | Jama na no yo! | Você está me atrapalhando! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_07.ogg` | [firmly] ふざけんじゃないよ！ | ふざけんじゃないよ！ | Fuzaken ja nai yo! | Tá de brincadeira?! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_10.ogg` | [firmly] 失せな！ | 失せな！ | Usena! | Some daqui! | G/F | 0.7 s | raiva contida que explode no fim, voz baixa e perigosa |
| `oyaji_f60_11.ogg` | [coldly] 邪魔するなら潰すわよ！ | 邪魔するなら潰すわよ！ | Jama suru nara tsubusu wa yo! | Se atrapalhar, eu esmago! | F | 1.9 s | frio e lento, ameaça falada quase sem subir o volume |
| `oyaji_f60_12.ogg` | [mockingly] 遅いのよ！ | 遅いのよ！ | Osoi no yo! | Você é lento! | D/G | 1.0 s | deboche com irritação, quase rindo |
| `oyaji_f60_14.ogg` | [firmly] ぶつけたわね、やってやろうじゃない！ | ぶつけたわね、やってやろうじゃない！ | Butsuketa wa ne, yatte yarō ja nai! | Bateu em mim? É guerra! | G | 2.1 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_15.ogg` | [confident] 上等よ、かかってきな！ | 上等よ、かかってきな！ | Jōtō yo, kakatte kina! | Beleza, vem! | C | 1.5 s | confiante e firme, sorriso na voz, volume médio |
| `oyaji_f60_17.ogg` | [confident] 悪いわね、先に行かせてもらうわ。 | 悪いわね、先に行かせてもらうわ。 | Warui wa ne, saki ni ikasete morau wa. | Foi mal, vou na frente. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `oyaji_f60_18.ogg` | [coldly] 遅すぎて話にならないわね。 | 遅すぎて話にならないわね。 | Ososugite hanashi ni naranai wa ne. | Tão lento que nem dá conversa. | F | 2.0 s | frio e lento, ameaça falada quase sem subir o volume |
| `oyaji_f60_19.ogg` | [firmly] あたしの道だ、邪魔すんな！ | あたしの道だ、邪魔すんな！ | Atashi no michi da, jama sun'na! | A estrada é minha! | G | 1.9 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_20.ogg` | [excited] 勝負よ！ | 勝負よ！ | Shōbu yo! | Vamos nessa! | G/C | 0.9 s | empolgado, grito de guerra curto, cheio de energia |
| `oyaji_f60_21.ogg` | [sarcastic] あら、もうおしまい？ | あら、もうおしまい？ | Ara, mō oshimai? | Já acabou? | D/F | 1.4 s | deboche frio, pausa curta antes da pergunta |
| `oyaji_f60_22.ogg` | [firmly] 待ちな、この野郎！ | 待ちな、この野郎！ | Machina, kono yarō! | Espera, seu...! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_23.ogg` | [sighs] しまった、やっちゃった… | しまった、やっちゃった… | Shimatta, yacchatta… | Droga, me ferrei… | R | 1.7 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `oyaji_f60_24.ogg` | [firmly] 覚えてなさいよ！ | 覚えてなさいよ！ | Oboetenasai yo! | Vou me lembrar disso! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `oyaji_f60_25.ogg` | [frustrated] くっ、やられた！ | くっ、やられた！ | Ku', yarareta! | Droga, me pegou! | R/G | 1.2 s | frustração rápida, entre os dentes |
| `oyaji_f60_26.ogg` | [sighs] 見事ね…今度は負けを認めるわ。 | 見事ね…今度は負けを認めるわ。 | Migoto ne… kondo wa make o mitomeru wa. | Admirável... dessa vez eu perdi. | R | 2.5 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `oyaji_f60_27.ogg` | [politely] ちょっと通して、急いでるの。 | ちょっと通して、急いでるの。 | Chotto tōshite, isoideru no. | Deixa passar, tô com pressa. | E | 2.2 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `oyaji_f60_28.ogg` | [excited] 道を空けな、デコトラ魂を見せてあげる！ | 道を空けな、デコトラ魂を見せてあげる！ | Michi o akena, dekotora damashii o misete ageru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `oyaji_f60_30.ogg` | [confident] ありがとね、助かったわ。 | ありがとね、助かったわ。 | Arigato ne, tasukatta wa. | Valeu, ajudou. | C | 1.7 s | confiante e firme, sorriso na voz, volume médio |

## `reigi_f32` — educado, mulher, 32 anos

- **Timbre:** Mulher de 32 anos. Meio-soprano CLARO e sereno, CALMA, FIRME e educada: profissional que fala keigo impecável com segurança tranquila; nada sensual nem sussurrado (T-280).
- **Voice Design (colar no ElevenLabs):** `A 32-year-old Japanese woman, clear composed mid-range voice, calm, firm and courteous, a professional long-distance truck driver who speaks impeccable polite keigo at a steady even pace with quiet self-assurance. Natural speaking voice, not breathy, not whispery, not flirtatious, not seductive. Native Japanese.`
- **Direção geral:** educado frio: keigo impecável, nunca grita, a ofensa vem no tom. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `reigi_f32_01.ogg` | [coldly] 退いていただけますか。 | 退いていただけますか。 | Doite itadakemasu ka. | Poderia sair da frente? | G | 1.4 s (real 1.43) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_f32_03.ogg` | [coldly] 死にたいんですか？ | 死にたいんですか？ | Shinitai n desu ka? | O senhor quer morrer? | G/F | 1.3 s (real 1.28) | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_f32_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s (real 1.54) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_f32_05.ogg` | [politely] 前、空けてくれません？ | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | 1.5 s (real 1.54) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_f32_09.ogg` | [coldly] くたばってください。 | くたばってください。 | Kutabatte kudasai. | Morra, por favor. | G | 1.3 s (real 1.24) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_f32_10.ogg` | [coldly] 消えてください。 | 消えてください。 | Kiete kudasai. | Suma, por favor. | G/F | 1.0 s (real 0.98) | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_f32_11.ogg` | [coldly] 邪魔をするなら、潰しますよ。 | 邪魔をするなら、潰しますよ。 | Jama o suru nara, tsubushimasu yo. | Se atrapalhar, eu esmago. | F | 2.0 s (real 1.86) | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_f32_12.ogg` | [sarcastic] 遅いですね。 | 遅いですね。 | Osoi desu ne. | Que lento. | D/G | 1.0 s (real 1.06) | deboche com irritação, quase rindo |
| `reigi_f32_14.ogg` | [coldly] ぶつけましたね…お返ししますよ。 | ぶつけましたね…お返ししますよ。 | Butsukemashita ne… okaeshi shimasu yo. | Bateu em mim... vou devolver. | G | 2.3 s (real 2.33) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_f32_15.ogg` | [confident] いいでしょう、どうぞかかってきなさい。 | いいでしょう、どうぞかかってきなさい。 | Ii deshō, dōzo kakatte kinasai. | Muito bem, pode vir. | C | 2.2 s (real 2.21) | confiante e firme, sorriso na voz, volume médio |
| `reigi_f32_16.ogg` | [laughs] [sarcastic] ふふ、いい気味ですね。 | ふふ、いい気味ですね。 | Fufu, ii kimi desu ne. | Hehe, bem feito. | D | 1.6 s (real 1.65) | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_f32_17.ogg` | [confident] 失礼、お先に。 | 失礼、お先に。 | Shitsurei, osaki ni. | Com licença, vou na frente. | C | 1.2 s (real 1.33) | confiante e firme, sorriso na voz, volume médio |
| `reigi_f32_18.ogg` | [coldly] 遅すぎて話になりませんね。 | 遅すぎて話になりませんね。 | Ososugite hanashi ni narimasen ne. | Tão lento que nem dá conversa. | F | 2.1 s (real 2.13) | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_f32_19.ogg` | [coldly] ここは私の道です。邪魔しないでください。 | ここは私の道です。邪魔しないでください。 | Koko wa watashi no michi desu. Jama shinaide kudasai. | Esta estrada é minha. Não atrapalhe. | G | 2.5 s (real 2.86) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_f32_20.ogg` | [coldly] 勝負しましょう。 | 勝負しましょう。 | Shōbu shimashō. | Vamos decidir isso. | G/C | 1.1 s (real 1.11) | empolgado, grito de guerra curto, cheio de energia |
| `reigi_f32_21.ogg` | [sarcastic] おや、もう終わりですか？ | おや、もう終わりですか？ | Oya, mō owari desu ka? | Ora, já acabou? | D/F | 1.4 s (real 1.50) | deboche frio, pausa curta antes da pergunta |
| `reigi_f32_23.ogg` | [sighs] しまった…やってしまいました。 | しまった…やってしまいました。 | Shimatta… yatte shimaimashita. | Droga... errei. | R | 1.8 s (real 2.16) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_f32_24.ogg` | [coldly] 覚えておいてくださいね。 | 覚えておいてくださいね。 | Oboete oite kudasai ne. | Guarde bem isso. | G | 1.4 s (real 1.40) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_f32_25.ogg` | [frustrated] くっ…やられましたね。 | くっ…やられましたね。 | Ku'… yararemashita ne. | Droga... me pegou. | R/G | 1.4 s (real 1.60) | frustração rápida, entre os dentes |
| `reigi_f32_26.ogg` | [sighs] 見事です…今度は負けを認めます。 | 見事です…今度は負けを認めます。 | Migoto desu… kondo wa make o mitomemasu. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 2.71) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_f32_27.ogg` | [politely] 少し通していただけますか、急いでいるので。 | 少し通していただけますか、急いでいるので。 | Sukoshi tōshite itadakemasu ka, isoide iru node. | Poderia me deixar passar? Estou com pressa. | E | 2.5 s (real 2.85) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_f32_28.ogg` | [coldly] 道を空けなさい。デコトラの魂、お見せします。 | 道を空けなさい。デコトラの魂、お見せします。 | Michi o akenasai. Dekotora no tamashii, omise shimasu. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s (real 3.62) | empolgado, grito de guerra curto, cheio de energia |
| `reigi_f32_29.ogg` | [sarcastic] 怖いんですか？ | 怖いんですか？ | Kowai n desu ka? | Está com medo? | D | 1.0 s (real 0.99) | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_f32_30.ogg` | [confident] ありがとうございます、助かりました。 | ありがとうございます、助かりました。 | Arigatō gozaimasu, tasukarimashita. | Muito obrigado, ajudou. | C | 2.0 s (real 2.08) | confiante e firme, sorriso na voz, volume médio |

## `reigi_m30` — educado, homem, 30 anos

- **Timbre:** Homem de 30 anos. Barítono SUAVE e limpo, calmo, frio, keigo perfeito com ironia, quase sem emoção.
- **Voice Design (colar no ElevenLabs):** `A 30-year-old Japanese man, smooth clean baritone, calm, cold and extremely polite, speaks perfect keigo with quiet sarcasm and almost no emotion. Native Japanese.`
- **Direção geral:** educado frio: keigo impecável, nunca grita, a ofensa vem no tom. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `reigi_m30_01.ogg` | [coldly] 退いていただけますか。 | 退いていただけますか。 | Doite itadakemasu ka. | Poderia sair da frente? | G | 1.4 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_03.ogg` | [coldly] 死にたいんですか？ | 死にたいんですか？ | Shinitai n desu ka? | O senhor quer morrer? | G/F | 1.3 s | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_m30_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_05.ogg` | [politely] 前、空けてくれません？ | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | 1.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_09.ogg` | [coldly] くたばってください。 | くたばってください。 | Kutabatte kudasai. | Morra, por favor. | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_10.ogg` | [coldly] 消えてください。 | 消えてください。 | Kiete kudasai. | Suma, por favor. | G/F | 1.0 s | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_m30_11.ogg` | [coldly] 邪魔をするなら、潰しますよ。 | 邪魔をするなら、潰しますよ。 | Jama o suru nara, tsubushimasu yo. | Se atrapalhar, eu esmago. | F | 2.0 s | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_m30_12.ogg` | [sarcastic] 遅いですね。 | 遅いですね。 | Osoi desu ne. | Que lento. | D/G | 1.0 s | deboche com irritação, quase rindo |
| `reigi_m30_14.ogg` | [coldly] ぶつけましたね…お返ししますよ。 | ぶつけましたね…お返ししますよ。 | Butsukemashita ne… okaeshi shimasu yo. | Bateu em mim... vou devolver. | G | 2.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_15.ogg` | [confident] いいでしょう、どうぞかかってきなさい。 | いいでしょう、どうぞかかってきなさい。 | Ii deshō, dōzo kakatte kinasai. | Muito bem, pode vir. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `reigi_m30_16.ogg` | [laughs] [sarcastic] ふふ、いい気味ですね。 | ふふ、いい気味ですね。 | Fufu, ii kimi desu ne. | Hehe, bem feito. | D | 1.6 s | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_m30_17.ogg` | [confident] 失礼、お先に。 | 失礼、お先に。 | Shitsurei, osaki ni. | Com licença, vou na frente. | C | 1.2 s | confiante e firme, sorriso na voz, volume médio |
| `reigi_m30_18.ogg` | [coldly] 遅すぎて話になりませんね。 | 遅すぎて話になりませんね。 | Ososugite hanashi ni narimasen ne. | Tão lento que nem dá conversa. | F | 2.1 s | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_m30_19.ogg` | [coldly] ここは私の道です。邪魔しないでください。 | ここは私の道です。邪魔しないでください。 | Koko wa watashi no michi desu. Jama shinaide kudasai. | Esta estrada é minha. Não atrapalhe. | G | 2.5 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_20.ogg` | [coldly] 勝負しましょう。 | 勝負しましょう。 | Shōbu shimashō. | Vamos decidir isso. | G/C | 1.1 s | empolgado, grito de guerra curto, cheio de energia |
| `reigi_m30_21.ogg` | [sarcastic] おや、もう終わりですか？ | おや、もう終わりですか？ | Oya, mō owari desu ka? | Ora, já acabou? | D/F | 1.4 s | deboche frio, pausa curta antes da pergunta |
| `reigi_m30_23.ogg` | [sighs] しまった…やってしまいました。 | しまった…やってしまいました。 | Shimatta… yatte shimaimashita. | Droga... errei. | R | 1.8 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_m30_24.ogg` | [coldly] 覚えておいてくださいね。 | 覚えておいてくださいね。 | Oboete oite kudasai ne. | Guarde bem isso. | G | 1.4 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_25.ogg` | [frustrated] くっ…やられましたね。 | くっ…やられましたね。 | Ku'… yararemashita ne. | Droga... me pegou. | R/G | 1.4 s | frustração rápida, entre os dentes |
| `reigi_m30_26.ogg` | [sighs] 見事です…今度は負けを認めます。 | 見事です…今度は負けを認めます。 | Migoto desu… kondo wa make o mitomemasu. | Admirável... dessa vez eu perdi. | R | 2.5 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_m30_27.ogg` | [politely] 少し通していただけますか、急いでいるので。 | 少し通していただけますか、急いでいるので。 | Sukoshi tōshite itadakemasu ka, isoide iru node. | Poderia me deixar passar? Estou com pressa. | E | 2.5 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_28.ogg` | [coldly] 道を空けなさい。デコトラの魂、お見せします。 | 道を空けなさい。デコトラの魂、お見せします。 | Michi o akenasai. Dekotora no tamashii, omise shimasu. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `reigi_m30_29.ogg` | [sarcastic] 怖いんですか？ | 怖いんですか？ | Kowai n desu ka? | Está com medo? | D | 1.0 s | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_m30_30.ogg` | [confident] ありがとうございます、助かりました。 | ありがとうございます、助かりました。 | Arigatō gozaimasu, tasukarimashita. | Muito obrigado, ajudou. | C | 2.0 s | confiante e firme, sorriso na voz, volume médio |

## `yankii_f22` — yankii, mulher, 22 anos

- **Timbre:** Mulher de 22 anos. Contralto ROUCO de garota yankii (sukeban), fala arrastada e grossa, grito estridente.
- **Voice Design (colar no ElevenLabs):** `A 22-year-old Japanese woman, husky low raspy voice of a tough delinquent girl (sukeban), drawling and rough, piercing when she shouts. Native Japanese.`
- **Direção geral:** yankii: arrasta as vogais, garganta, sem polidez. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `yankii_f22_01.ogg` | [shouting] どきな！ | どきな！ | Dokina! | Sai da frente! | G | 0.7 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_02.ogg` | [shouting] 邪魔よ、どきな！ | 邪魔よ、どきな！ | Jama yo, dokina! | Tá atrapalhando, sai! | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_03.ogg` | [angry] 死にたいのかい、あんた！ | 死にたいのかい、あんた！ | Shinitai no kai, anta! | Tá querendo morrer, seu...! | G/F | 1.6 s | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_f22_06.ogg` | [shouting] 邪魔なのよ！ | 邪魔なのよ！ | Jama na no yo! | Você está me atrapalhando! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_07.ogg` | [shouting] ふざけんじゃないよ！ | ふざけんじゃないよ！ | Fuzaken ja nai yo! | Tá de brincadeira?! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_08.ogg` | [shouting] 危ないじゃない、バカ！ | 危ないじゃない、バカ！ | Abunai ja nai, baka! | Perigoso, seu idiota! | G | 1.6 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_09.ogg` | [shouting] くたばりな！ | くたばりな！ | Kutabarina! | Vai à m***! | G | 0.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_10.ogg` | [angry] 失せな！ | 失せな！ | Usena! | Some daqui! | G/F | 0.7 s | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_f22_11.ogg` | [coldly] 邪魔するなら潰すわよ！ | 邪魔するなら潰すわよ！ | Jama suru nara tsubusu wa yo! | Se atrapalhar, eu esmago! | F | 1.9 s | frio e lento, ameaça falada quase sem subir o volume |
| `yankii_f22_12.ogg` | [mockingly] 遅いのよ！ | 遅いのよ！ | Osoi no yo! | Você é lento! | D/G | 1.0 s | deboche com irritação, quase rindo |
| `yankii_f22_13.ogg` | [shouting] どこ見て運転してんのよ！ | どこ見て運転してんのよ！ | Doko mite unten shiten no yo! | Onde cê tá olhando?! | G | 1.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_14.ogg` | [shouting] ぶつけたわね、やってやろうじゃない！ | ぶつけたわね、やってやろうじゃない！ | Butsuketa wa ne, yatte yarō ja nai! | Bateu em mim? É guerra! | G | 2.1 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_15.ogg` | [confident] 上等よ、かかってきな！ | 上等よ、かかってきな！ | Jōtō yo, kakatte kina! | Beleza, vem! | C | 1.5 s | confiante e firme, sorriso na voz, volume médio |
| `yankii_f22_16.ogg` | [laughs] [mockingly] あはは、ざまあみろ！ | あはは、ざまあみろ！ | Ahaha, zamā miro! | Haha, bem feito! | D | 1.8 s | deboche, risada no começo ou no fim, entonação cantada |
| `yankii_f22_17.ogg` | [confident] 悪いわね、先に行かせてもらうわ。 | 悪いわね、先に行かせてもらうわ。 | Warui wa ne, saki ni ikasete morau wa. | Foi mal, vou na frente. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `yankii_f22_19.ogg` | [shouting] あたしの道だ、邪魔すんな！ | あたしの道だ、邪魔すんな！ | Atashi no michi da, jama sun'na! | A estrada é minha! | G | 1.9 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_20.ogg` | [excited] 勝負よ！ | 勝負よ！ | Shōbu yo! | Vamos nessa! | G/C | 0.9 s | empolgado, grito de guerra curto, cheio de energia |
| `yankii_f22_22.ogg` | [shouting] 待ちな、この野郎！ | 待ちな、この野郎！ | Machina, kono yarō! | Espera, seu...! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_23.ogg` | [sighs] しまった、やっちゃった… | しまった、やっちゃった… | Shimatta, yacchatta… | Droga, me ferrei… | R | 1.7 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `yankii_f22_24.ogg` | [shouting] 覚えてなさいよ！ | 覚えてなさいよ！ | Oboetenasai yo! | Vou me lembrar disso! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_f22_25.ogg` | [frustrated] くっ、やられた！ | くっ、やられた！ | Ku', yarareta! | Droga, me pegou! | R/G | 1.2 s | frustração rápida, entre os dentes |
| `yankii_f22_27.ogg` | [politely] ちょっと通して、急いでるの。 | ちょっと通して、急いでるの。 | Chotto tōshite, isoideru no. | Deixa passar, tô com pressa. | E | 2.2 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `yankii_f22_28.ogg` | [excited] 道を空けな、デコトラ魂を見せてあげる！ | 道を空けな、デコトラ魂を見せてあげる！ | Michi o akena, dekotora damashii o misete ageru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `yankii_f22_30.ogg` | [confident] ありがとね、助かったわ。 | ありがとね、助かったわ。 | Arigato ne, tasukatta wa. | Valeu, ajudou. | C | 1.7 s | confiante e firme, sorriso na voz, volume médio |

## `yankii_m20` — yankii, homem, 20 anos

- **Timbre:** Homem de 20 anos. Tenor RASGADO e meio anasalado, fica AGUDO quando grita, esquentado e impaciente.
- **Voice Design (colar no ElevenLabs):** `A 20-year-old Japanese man, raspy nasal tenor that cracks high when he yells, hot-headed young delinquent street racer. Native Japanese.`
- **Direção geral:** yankii: arrasta as vogais, garganta, sem polidez. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `yankii_m20_01.ogg` | [shouting] どけっ！ | どけっ！ | Doke! | Sai da frente! | G | 0.7 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_02.ogg` | [shouting] 邪魔だ、どけよ！ | 邪魔だ、どけよ！ | Jama da, doke yo! | Tá atrapalhando, sai! | G | 1.3 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_03.ogg` | [angry] 死にてえのか、てめえ！ | 死にてえのか、てめえ！ | Shinitee no ka, temee! | Tá querendo morrer, seu...! | G/F | 1.6 s | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_m20_06.ogg` | [shouting] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_07.ogg` | [shouting] ふざけんな！ | ふざけんな！ | Fuzaken'na! | Tá de brincadeira?! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_08.ogg` | [shouting] 危ねえだろ、バカ野郎！ | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.6 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_09.ogg` | [shouting] くたばれ！ | くたばれ！ | Kutabare! | Vai à m***! | G | 0.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_10.ogg` | [angry] 失せろ！ | 失せろ！ | Usero! | Some daqui! | G/F | 0.7 s | raiva contida que explode no fim, voz baixa e perigosa |
| `yankii_m20_11.ogg` | [coldly] 邪魔するなら潰すぞ！ | 邪魔するなら潰すぞ！ | Jama suru nara tsubusu zo! | Se atrapalhar, eu esmago! | F | 1.9 s | frio e lento, ameaça falada quase sem subir o volume |
| `yankii_m20_12.ogg` | [mockingly] 遅えんだよ！ | 遅えんだよ！ | Osoin da yo! | Você é lento! | D/G | 1.0 s | deboche com irritação, quase rindo |
| `yankii_m20_13.ogg` | [shouting] どこ見て運転してんだ！ | どこ見て運転してんだ！ | Doko mite unten shitenda! | Onde cê tá olhando?! | G | 1.8 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_14.ogg` | [shouting] ぶつけやがったな、やってやる！ | ぶつけやがったな、やってやる！ | Butsukeyagatta na, yatte yaru! | Bateu em mim? É guerra! | G | 2.1 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_15.ogg` | [confident] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s | confiante e firme, sorriso na voz, volume médio |
| `yankii_m20_16.ogg` | [laughs] [mockingly] ははは、ざまあみろ！ | ははは、ざまあみろ！ | Hahaha, zamā miro! | Haha, bem feito! | D | 1.8 s | deboche, risada no começo ou no fim, entonação cantada |
| `yankii_m20_17.ogg` | [confident] 悪いな、先に行かせてもらうぜ。 | 悪いな、先に行かせてもらうぜ。 | Warui na, saki ni ikasete morau ze. | Foi mal, vou na frente. | C | 2.2 s | confiante e firme, sorriso na voz, volume médio |
| `yankii_m20_19.ogg` | [shouting] 俺の道だ、邪魔すんな！ | 俺の道だ、邪魔すんな！ | Ore no michi da, jama sun'na! | A estrada é minha! | G | 1.9 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_20.ogg` | [excited] 勝負だ！ | 勝負だ！ | Shōbu da! | Vamos nessa! | G/C | 0.9 s | empolgado, grito de guerra curto, cheio de energia |
| `yankii_m20_22.ogg` | [shouting] 待て、この野郎！ | 待て、この野郎！ | Mate, kono yarō! | Espera, seu...! | G | 1.2 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_23.ogg` | [sighs] しまった、やっちまった… | しまった、やっちまった… | Shimatta, yacchimatta… | Droga, me ferrei… | R | 1.7 s | respeito ou derrota, suspiro, mais baixo e mais lento |
| `yankii_m20_24.ogg` | [shouting] 覚えてろよ！ | 覚えてろよ！ | Oboetero yo! | Vou me lembrar disso! | G | 1.0 s | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `yankii_m20_25.ogg` | [frustrated] くそっ、やられた！ | くそっ、やられた！ | Kuso, yarareta! | Droga, me pegou! | R/G | 1.2 s | frustração rápida, entre os dentes |
| `yankii_m20_27.ogg` | [politely] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s | educado na superfície, ironia no sorriso, ritmo calmo |
| `yankii_m20_28.ogg` | [excited] 道を空けろ、デコトラ魂を見せてやる！ | 道を空けろ、デコトラ魂を見せてやる！ | Michi o akero, dekotora damashii o misete yaru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | empolgado, grito de guerra curto, cheio de energia |
| `yankii_m20_30.ogg` | [confident] ありがとよ、助かったぜ。 | ありがとよ、助かったぜ。 | Arigatō yo, tasukatta ze. | Valeu, ajudou. | C | 1.7 s | confiante e firme, sorriso na voz, volume médio |

## `boss_m50` — educado, homem, 50 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Homem de 50 anos. Vilão SOMBRIO: baixo-barítono muito grave e imponente, fala LENTA e pausada, arrogante, ameaça sem gritar; olha todo mundo de cima (T-292).
- **Voice Design (colar no ElevenLabs):** `A 50-year-old Japanese man, very deep, dark and imposing bass-baritone with a slight gravelly resonance, speaks slowly and deliberately with cold arrogance and quiet menace, a powerful villain who looks down on everyone, dramatic Japanese anime-style delivery. Native Japanese.`
- **Direção geral:** vilão sombrio: grave, lento e arrogante (ore/kisama, sem keigo), ameaça sem gritar, risada curta de desprezo. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `boss_m50_01.ogg` | [coldly] どけ、雑魚が。 | どけ、雑魚が。 | Doke, zako ga. | Sai, verme. | G | 1.2 s (real 2.06) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_03.ogg` | [menacingly] 死にたいのか、貴様。 | 死にたいのか、貴様。 | Shinitai no ka, kisama. | Quer morrer, é? | G/F | 1.6 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_04.ogg` | [arrogantly] 通らせてもらうぞ。 | 通らせてもらうぞ。 | Tōrasete morau zo. | Vou passar. | E | 1.4 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_05.ogg` | [arrogantly] 前を空けろ。二度は言わん。 | 前を空けろ。二度は言わん。 | Mae o akero. Nido wa iwan. | Abra a frente. Não vou repetir. | E | 2.2 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_09.ogg` | [coldly] 消え失せろ。 | 消え失せろ。 | Kieusero. | Desapareça. | G | 1.0 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_10.ogg` | [menacingly] 失せろ。 | 失せろ。 | Usero. | Some daqui. | G/F | 0.8 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_11.ogg` | [menacingly] 邪魔をするなら、潰すまでだ。 | 邪魔をするなら、潰すまでだ。 | Jama o suru nara, tsubusu made da. | Se atrapalhar, eu esmago. | F | 2.0 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_12.ogg` | [arrogantly] 遅い…遅すぎる。 | 遅い…遅すぎる。 | Osoi… ososugiru. | Lento... lento demais. | D/G | 1.6 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_14.ogg` | [coldly] 俺にぶつけたな…後悔させてやる。 | 俺にぶつけたな…後悔させてやる。 | Ore ni butsuketa na… kōkai sasete yaru. | Bateu em mim... vai se arrepender. | G | 2.3 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_15.ogg` | [arrogantly] いいだろう、かかってこい。 | いいだろう、かかってこい。 | Ii darō, kakatte koi. | Muito bem, venha. | C | 1.6 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_16.ogg` | [laughs] [mockingly] ふははは、無様だな。 | ふははは、無様だな。 | Fuhahaha, buzama da na. | Hahaha, patético. | D | 1.8 s (real 3.52) | no jeito da voz (vilão sombrio): [laughs] [mockingly] |
| `boss_m50_17.ogg` | [arrogantly] 先に行かせてもらう。 | 先に行かせてもらう。 | Saki ni ikasete morau. | Vou na frente. | C | 1.4 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_18.ogg` | [menacingly] 遅すぎて、話にもならんな。 | 遅すぎて、話にもならんな。 | Ososugite, hanashi ni mo naran na. | Tão lento que nem dá conversa. | F | 2.0 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_19.ogg` | [coldly] この道は俺のものだ。邪魔をするな。 | この道は俺のものだ。邪魔をするな。 | Kono michi wa ore no mono da. Jama o suru na. | Esta estrada é minha. Não atrapalhe. | G | 2.5 s (real 3.54) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_20.ogg` | [menacingly] さあ、始めようか。 | さあ、始めようか。 | Saa, hajimeyō ka. | Vamos começar. | G/C | 1.3 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_21.ogg` | [arrogantly] もう終わりか？つまらん。 | もう終わりか？つまらん。 | Mō owari ka? Tsumaran. | Já acabou? Que tédio. | D/F | 1.8 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_23.ogg` | [coldly] ちっ…しくじったか。 | ちっ…しくじったか。 | Chi'… shikujitta ka. | Tsc... errei. | R | 1.6 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_24.ogg` | [coldly] 覚えておけ。 | 覚えておけ。 | Oboete oke. | Guarde bem isso. | G | 1.0 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_25.ogg` | [coldly] くっ…やるではないか。 | くっ…やるではないか。 | Ku'… yaru dewa nai ka. | Hm... nada mal. | R/G | 1.6 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_26.ogg` | [coldly] 見事だ…今回は負けを認めてやろう。 | 見事だ…今回は負けを認めてやろう。 | Migoto da… konkai wa make o mitomete yarō. | Admirável... dessa vez admito a derrota. | R | 2.5 s | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_27.ogg` | [arrogantly] 道を空けろ。急いでいる。 | 道を空けろ。急いでいる。 | Michi o akero. Isoide iru. | Abra caminho. Tenho pressa. | E | 1.8 s | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_28.ogg` | [menacingly] 道を空けろ。デコトラの真の力を見せてやる。 | 道を空けろ。デコトラの真の力を見せてやる。 | Michi o akero. Dekotora no shin no chikara o misete yaru. | Abra caminho. Vou mostrar o verdadeiro poder do Dekotora. | G/C | 2.5 s | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_29.ogg` | [mockingly] 怖いか？ | 怖いか？ | Kowai ka? | Tá com medo? | D | 0.9 s | no jeito da voz (vilão sombrio): [mockingly] |
| `boss_m50_30.ogg` | [arrogantly] 礼を言う。助かった。 | 礼を言う。助かった。 | Rei o iu. Tasukatta. | Agradeço. Ajudou. | C | 1.5 s | no jeito da voz (vilão sombrio): [arrogantly] |

## `cool_f30` — veterano, mulher, 30 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Mulher de 30 anos. CALMA, serena e fria: voz média-grave, séria e contida, fala devagar e por igual, pouca emoção, elegância fria; nada sensual (T-292).
- **Voice Design (colar no ElevenLabs):** `A 30-year-old Japanese woman, calm, serene and cool mid-low voice, serious and composed, quiet cold elegance, speaks slowly and evenly with little emotion, Japanese anime-style delivery. Natural speaking voice, not breathy, not seductive. Native Japanese.`
- **Direção geral:** serena e fria: calma, séria, fala baixa e por igual, pouca emoção. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `cool_f30_01.ogg` | [coldly] どいて。 | どいて。 | Doite. | Sai. | G | 0.7 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_02.ogg` | [coldly] 邪魔よ。どいて。 | 邪魔よ。どいて。 | Jama yo. Doite. | Atrapalha. Sai. | G | 1.3 s (real 1.36) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_04.ogg` | [calmly] 通るわ。 | 通るわ。 | Tōru wa. | Vou passar. | E | 0.9 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_05.ogg` | [calmly] 前を空けて。 | 前を空けて。 | Mae o akete. | Abra a frente. | E | 1.0 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_06.ogg` | [coldly] 邪魔ね。 | 邪魔ね。 | Jama ne. | Você atrapalha. | G | 0.8 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_07.ogg` | [coldly] ふざけないで。 | ふざけないで。 | Fuzakenaide. | Não brinque comigo. | G | 1.0 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_10.ogg` | [coldly] 消えて。 | 消えて。 | Kiete. | Suma. | G/F | 0.7 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_11.ogg` | [coldly] 邪魔をするなら、容赦しないわ。 | 邪魔をするなら、容赦しないわ。 | Jama o suru nara, yōsha shinai wa. | Se atrapalhar, não terei piedade. | F | 2.0 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_12.ogg` | [calmly] 遅いわね。 | 遅いわね。 | Osoi wa ne. | Que lento. | D/G | 0.9 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_14.ogg` | [coldly] ぶつけたわね。…後悔するわよ。 | ぶつけたわね。…後悔するわよ。 | Butsuketa wa ne. …Kōkai suru wa yo. | Bateu em mim... vai se arrepender. | G | 2.2 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_15.ogg` | [calmly] いいわ。来なさい。 | いいわ。来なさい。 | Ii wa. Kinasai. | Tudo bem. Venha. | C | 1.3 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_17.ogg` | [calmly] 先に行くわ。 | 先に行くわ。 | Saki ni iku wa. | Vou na frente. | C | 1.0 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_18.ogg` | [coldly] 話にならないわね。 | 話にならないわね。 | Hanashi ni naranai wa ne. | Nem dá conversa. | F | 1.4 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_19.ogg` | [coldly] ここは私の道。下がりなさい。 | ここは私の道。下がりなさい。 | Koko wa watashi no michi. Sagarinasai. | Esta estrada é minha. Para trás. | G | 2.0 s (real 2.27) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_20.ogg` | [calmly] 始めましょう。 | 始めましょう。 | Hajimemashō. | Vamos começar. | G/C | 1.0 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_21.ogg` | [coldly] もう終わり？ | もう終わり？ | Mō owari? | Já acabou? | D/F | 0.9 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_22.ogg` | [coldly] 待ちなさい。 | 待ちなさい。 | Machinasai. | Espere. | G | 0.9 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_23.ogg` | [quietly] …しくじったわ。 | …しくじったわ。 | …Shikujitta wa. | Falhei... | R | 1.1 s | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_24.ogg` | [coldly] この借りは返すわ。 | この借りは返すわ。 | Kono kari wa kaesu wa. | Vou cobrar essa. | G | 1.3 s | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_25.ogg` | [quietly] …抜かれたわね。 | …抜かれたわね。 | …Nukareta wa ne. | Me passou... | R/G | 1.1 s | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_26.ogg` | [quietly] 見事ね。今回は私の負けよ。 | 見事ね。今回は私の負けよ。 | Migoto ne. Konkai wa watashi no make yo. | Admirável. Dessa vez, perdi. | R | 2.2 s | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_27.ogg` | [calmly] 道を空けて。急いでいるの。 | 道を空けて。急いでいるの。 | Michi o akete. Isoide iru no. | Abra caminho. Estou com pressa. | E | 1.8 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_28.ogg` | [calmly] 道を空けなさい。デコトラの魂、見せてあげる。 | 道を空けなさい。デコトラの魂、見せてあげる。 | Michi o akenasai. Dekotora no tamashii, misete ageru. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_30.ogg` | [calmly] ありがとう。助かったわ。 | ありがとう。助かったわ。 | Arigatō. Tasukatta wa. | Obrigada. Ajudou. | C | 1.6 s (real 1.72) | no jeito da voz (serena e fria): [calmly] |

## `fierce_f20` — durona, mulher, 20 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Mulher de 20 anos. FORTE e expressiva: voz clara e firme, brava e decidida, explode quando fica com raiva, ousada, grita com energia (T-292).
- **Voice Design (colar no ElevenLabs):** `A 20-year-old Japanese young woman, strong clear expressive voice, fiery, quick-tempered and decisive, shouts with energy when angry, bold and determined, Japanese anime-style delivery. Native Japanese.`
- **Direção geral:** brava e decidida: direta, explode na raiva, fala de garota jovem. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `fierce_f20_01.ogg` | [shouting] どいてよっ！ | どいてよっ！ | Doite yo! | Sai da frente! | G | 0.8 s (real 1.04) | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_02.ogg` | [shouting] 邪魔！どいてってば！ | 邪魔！どいてってば！ | Jama! Doite tteba! | Atrapalha! Sai, já falei! | G | 1.4 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_03.ogg` | [angry] ちょっと、死にたいわけ？！ | ちょっと、死にたいわけ？！ | Chotto, shinitai wake?! | Ei, tá querendo morrer?! | G/F | 1.5 s | no jeito da voz (brava e decidida): [angry] |
| `fierce_f20_04.ogg` | [impatiently] ごめん、通るよ！ | ごめん、通るよ！ | Gomen, tōru yo! | Foi mal, vou passar! | E | 1.0 s | no jeito da voz (brava e decidida): [impatiently] |
| `fierce_f20_06.ogg` | [shouting] 邪魔なのよ！ | 邪魔なのよ！ | Jama na no yo! | Você está me atrapalhando! | G | 1.2 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_07.ogg` | [shouting] ふざけないでよ！ | ふざけないでよ！ | Fuzakenaide yo! | Não brinca comigo! | G | 1.1 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_08.ogg` | [shouting] 危ないじゃない、バカ！ | 危ないじゃない、バカ！ | Abunai ja nai, baka! | Perigoso, seu idiota! | G | 1.6 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_09.ogg` | [shouting] もう、ぶっ飛ばすわよ！ | もう、ぶっ飛ばすわよ！ | Mō, buttobasu wa yo! | Chega, vou te arrebentar! | G | 1.4 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_10.ogg` | [angry] あっち行って！ | あっち行って！ | Acchi itte! | Vai pra lá! | G/F | 0.8 s | no jeito da voz (brava e decidida): [angry] |
| `fierce_f20_12.ogg` | [mockingly] 遅いのよ！ | 遅いのよ！ | Osoi no yo! | Você é lento! | D/G | 1.0 s | no jeito da voz (brava e decidida): [mockingly] |
| `fierce_f20_13.ogg` | [shouting] どこ見て運転してんのよ！ | どこ見て運転してんのよ！ | Doko mite unten shiten no yo! | Onde cê tá olhando?! | G | 1.8 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_15.ogg` | [confident] 上等よ、かかってきなさい！ | 上等よ、かかってきなさい！ | Jōtō yo, kakatte kinasai! | Beleza, pode vir! | C | 1.5 s | no jeito da voz (brava e decidida): [confident] |
| `fierce_f20_16.ogg` | [laughs] [mockingly] あはは、ざまあみろ！ | あはは、ざまあみろ！ | Ahaha, zamā miro! | Haha, bem feito! | D | 1.8 s | no jeito da voz (brava e decidida): [laughs] [mockingly] |
| `fierce_f20_17.ogg` | [confident] 悪いけど、先に行くから！ | 悪いけど、先に行くから！ | Warui kedo, saki ni iku kara! | Foi mal, vou na frente! | C | 1.5 s | no jeito da voz (brava e decidida): [confident] |
| `fierce_f20_20.ogg` | [excited] 勝負よ！ | 勝負よ！ | Shōbu yo! | Vamos nessa! | G/C | 0.9 s | no jeito da voz (brava e decidida): [excited] |
| `fierce_f20_21.ogg` | [sarcastic] なに、もう終わり？ | なに、もう終わり？ | Nani, mō owari? | Quê, já acabou? | D/F | 1.2 s | no jeito da voz (brava e decidida): [sarcastic] |
| `fierce_f20_23.ogg` | [sighs] しまった…やっちゃった！ | しまった…やっちゃった！ | Shimatta… yacchatta! | Droga, me ferrei! | R | 1.6 s | no jeito da voz (brava e decidida): [sighs] |
| `fierce_f20_24.ogg` | [shouting] 覚えてなさいよ！ | 覚えてなさいよ！ | Oboetenasai yo! | Vou me lembrar disso! | G | 1.0 s | no jeito da voz (brava e decidida): [shouting] |
| `fierce_f20_25.ogg` | [frustrated] くっ、やられた！ | くっ、やられた！ | Ku', yarareta! | Droga, me pegou! | R/G | 1.2 s | no jeito da voz (brava e decidida): [frustrated] |
| `fierce_f20_26.ogg` | [sighs] …やるじゃない。今回は認めてあげる。 | …やるじゃない。今回は認めてあげる。 | …Yaru ja nai. Konkai wa mitomete ageru. | ...Nada mal. Dessa vez eu admito. | R | 2.3 s (real 2.86) | no jeito da voz (brava e decidida): [sighs] |
| `fierce_f20_27.ogg` | [impatiently] ちょっと通して、急いでるの！ | ちょっと通して、急いでるの！ | Chotto tōshite, isoideru no! | Deixa passar, tô com pressa! | E | 1.8 s | no jeito da voz (brava e decidida): [impatiently] |
| `fierce_f20_28.ogg` | [excited] 道を空けな、デコトラ魂を見せてあげる！ | 道を空けな、デコトラ魂を見せてあげる！ | Michi o akena, dekotora damashii o misete ageru! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s | no jeito da voz (brava e decidida): [excited] |
| `fierce_f20_29.ogg` | [mockingly] なに、ビビってんの？ | なに、ビビってんの？ | Nani, bibitten no? | Que foi, tá com medo? | D | 1.2 s (real 1.73) | no jeito da voz (brava e decidida): [mockingly] |
| `fierce_f20_30.ogg` | [confident] ありがと、助かった！ | ありがと、助かった！ | Arigato, tasukatta! | Valeu, ajudou! | C | 1.3 s | no jeito da voz (brava e decidida): [confident] |

## `gentle_f18` — educado, mulher, 18 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Mulher de 18 anos. TÍMIDA e gentil: voz suave, baixa e delicada, fala educada (keigo simples) com um pouco de hesitação, doce; nunca grita de verdade (T-292).
- **Voice Design (colar no ElevenLabs):** `An 18-year-old Japanese young woman, soft, gentle and delicate voice at a natural medium pitch (not childish, not squeaky, not high-pitched), shy and timid, speaks quietly and politely with a little hesitation, kind and calm, Japanese anime-style delivery. Native Japanese.`
- **Direção geral:** tímida e gentil: keigo simples, voz baixa, hesita (gaguejo leve), nunca grita de verdade. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `gentle_f18_01.ogg` | [timidly] あの…どいてください… | あの…どいてください… | Ano… doite kudasai… | Hã... pode sair da frente...? | G | 1.6 s | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_03.ogg` | [nervously] あ、危ないです…！ | あ、危ないです…！ | A, abunai desu…! | C-cuidado, é perigoso...! | G/F | 1.2 s | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_04.ogg` | [shyly] す、すみません、通ります… | す、すみません、通ります… | Su, sumimasen, tōrimasu… | D-desculpe, vou passar... | E | 1.7 s | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_05.ogg` | [shyly] あの、前を空けてもらえますか…？ | あの、前を空けてもらえますか…？ | Ano, mae o akete moraemasu ka…? | Hã, pode abrir a frente...? | E | 2.0 s | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_09.ogg` | [timidly] も、もう…ひどいです！ | も、もう…ひどいです！ | Mo, mō… hidoi desu! | P-poxa... que maldade! | G | 1.4 s | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_10.ogg` | [nervously] こ、来ないでください！ | こ、来ないでください！ | Ko, konaide kudasai! | N-não chega perto! | G/F | 1.3 s (real 1.76) | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_11.ogg` | [softly] じゃ、邪魔しないでください…本気、出しますから。 | じゃ、邪魔しないでください…本気、出しますから。 | Ja, jama shinaide kudasai… honki, dashimasu kara. | N-não atrapalhe... vou falar sério. | F | 2.5 s | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_12.ogg` | [softly] ちょっと…遅い、です。 | ちょっと…遅い、です。 | Chotto… osoi, desu. | Um pouco... lento. | D/G | 1.4 s | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_14.ogg` | [timidly] ぶつかりましたよね…？お、お返しします！ | ぶつかりましたよね…？お、お返しします！ | Butsukarimashita yo ne…? O, okaeshi shimasu! | Bateu em mim, né...? V-vou devolver! | G | 2.4 s | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_15.ogg` | [shyly] が、頑張ります…！ | が、頑張ります…！ | Ga, ganbarimasu…! | V-vou dar o meu melhor...! | C | 1.2 s | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_16.ogg` | [laughs] [softly] ふふ…ごめんなさい。 | ふふ…ごめんなさい。 | Fufu… gomen nasai. | Hehe... desculpa. | D | 1.4 s | no jeito da voz (tímida e gentil): [laughs] [softly] |
| `gentle_f18_17.ogg` | [shyly] す、すみません、お先に…！ | す、すみません、お先に…！ | Su, sumimasen, osaki ni…! | D-desculpe, vou na frente...! | C | 1.6 s | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_18.ogg` | [softly] あの…ちょっと遅すぎます… | あの…ちょっと遅すぎます… | Ano… chotto ososugimasu… | Hã... lento demais... | F | 1.8 s | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_19.ogg` | [timidly] こ、この道は…譲れません！ | こ、この道は…譲れません！ | Ko, kono michi wa… yuzuremasen! | E-esta estrada... eu não cedo! | G | 1.8 s | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_20.ogg` | [nervously] よ、よろしくお願いします！ | よ、よろしくお願いします！ | Yo, yoroshiku onegai shimasu! | V-vamos lá, conto com você! | G/C | 1.6 s | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_21.ogg` | [softly] あの…もう、終わりですか？ | あの…もう、終わりですか？ | Ano… mō, owari desu ka? | Hã... já acabou? | D/F | 1.6 s | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_23.ogg` | [sadly] ど、どうしよう…やっちゃいました… | ど、どうしよう…やっちゃいました… | Do, dō shiyō… yacchaimashita… | E-e agora... errei... | R | 2.0 s | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_24.ogg` | [timidly] つ、次は負けませんから…！ | つ、次は負けませんから…！ | Tsu, tsugi wa makemasen kara…! | N-na próxima eu não perco...! | G | 1.6 s | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_25.ogg` | [sadly] あっ…抜かれちゃいました… | あっ…抜かれちゃいました… | A'… nukarechaimashita… | Ah... me passaram... | R/G | 1.6 s | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_26.ogg` | [sadly] すごいです…今回は、私の負けです。 | すごいです…今回は、私の負けです。 | Sugoi desu… konkai wa, watashi no make desu. | Incrível... dessa vez eu perdi. | R | 2.3 s | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_27.ogg` | [shyly] あの、通していただけますか…？急いでいて… | あの、通していただけますか…？急いでいて… | Ano, tōshite itadakemasu ka…? Isoide ite… | Hã, poderia me deixar passar...? Estou com pressa... | E | 2.5 s (real 3.61) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_28.ogg` | [nervously] 道を空けてください…！デコトラの魂、見せます！ | 道を空けてください…！デコトラの魂、見せます！ | Michi o akete kudasai…! Dekotora no tamashii, misemasu! | Abram caminho...! Vou mostrar a alma do Dekotora! | G/C | 2.5 s | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_29.ogg` | [softly] こ、怖いんですか…？ | こ、怖いんですか…？ | Ko, kowai n desu ka…? | E-está com medo...? | D | 1.2 s | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_30.ogg` | [shyly] あ、ありがとうございます…！助かりました。 | あ、ありがとうございます…！助かりました。 | A, arigatō gozaimasu…! Tasukarimashita. | O-obrigada...! Ajudou. | C | 2.2 s (real 3.40) | no jeito da voz (tímida e gentil): [shyly] |

## `leader_m35` — veterano, homem, 35 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Homem de 35 anos. LÍDER calmo e frio: barítono baixo, monótono, quase sem emoção, frases curtas e medidas, autoridade total, nunca levanta a voz (T-292).
- **Voice Design (colar no ElevenLabs):** `A 35-year-old Japanese man, low calm baritone, cold, flat and monotone, almost emotionless, speaks in short measured sentences with absolute authority, a detached leader who never raises his voice, dramatic Japanese anime-style delivery. Native Japanese.`
- **Direção geral:** líder frio: monótono, frases curtas, autoridade, nunca grita. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `leader_m35_01.ogg` | [coldly] どけ。 | どけ。 | Doke. | Sai. | G | 0.7 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_02.ogg` | [coldly] 邪魔だ。どけ。 | 邪魔だ。どけ。 | Jama da. Doke. | Atrapalha. Sai. | G | 1.3 s (real 1.76) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_04.ogg` | [calmly] 通るぞ。 | 通るぞ。 | Tōru zo. | Vou passar. | E | 0.9 s | no jeito da voz (líder frio): [calmly] |
| `leader_m35_05.ogg` | [calmly] 前を空けろ。 | 前を空けろ。 | Mae o akero. | Abra a frente. | E | 1.1 s | no jeito da voz (líder frio): [calmly] |
| `leader_m35_06.ogg` | [coldly] 邪魔だ。 | 邪魔だ。 | Jama da. | Você atrapalha. | G | 0.8 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_07.ogg` | [coldly] ふざけるな。 | ふざけるな。 | Fuzakeru na. | Não brinque comigo. | G | 1.0 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_10.ogg` | [coldly] 消えろ。 | 消えろ。 | Kiero. | Suma. | G/F | 0.7 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_11.ogg` | [coldly] 邪魔をするなら、排除する。 | 邪魔をするなら、排除する。 | Jama o suru nara, haijo suru. | Se atrapalhar, eu tiro você do caminho. | F | 1.9 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_12.ogg` | [coldly] 遅いな。 | 遅いな。 | Osoi na. | Lento. | D/G | 0.8 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_14.ogg` | [coldly] ぶつけたか。…なら、容赦はしない。 | ぶつけたか。…なら、容赦はしない。 | Butsuketa ka. …Nara, yōsha wa shinai. | Bateu? Então, sem piedade. | G | 2.3 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_15.ogg` | [calmly] いいだろう。来い。 | いいだろう。来い。 | Ii darō. Koi. | Muito bem. Venha. | C | 1.3 s | no jeito da voz (líder frio): [calmly] |
| `leader_m35_17.ogg` | [calmly] 先に行く。 | 先に行く。 | Saki ni iku. | Vou na frente. | C | 0.9 s | no jeito da voz (líder frio): [calmly] |
| `leader_m35_18.ogg` | [coldly] 話にならないな。 | 話にならないな。 | Hanashi ni naranai na. | Nem dá conversa. | F | 1.3 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_19.ogg` | [coldly] ここは俺の道だ。下がれ。 | ここは俺の道だ。下がれ。 | Koko wa ore no michi da. Sagare. | Esta estrada é minha. Para trás. | G | 2.0 s (real 2.63) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_20.ogg` | [firmly] 始めるぞ。 | 始めるぞ。 | Hajimeru zo. | Vamos começar. | G/C | 0.9 s | no jeito da voz (líder frio): [firmly] |
| `leader_m35_21.ogg` | [coldly] もう終わりか。 | もう終わりか。 | Mō owari ka. | Já acabou. | D/F | 1.0 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_22.ogg` | [coldly] 待て。 | 待て。 | Mate. | Espere. | G | 0.6 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_23.ogg` | [quietly] …しくじったか。 | …しくじったか。 | …Shikujitta ka. | Falhei... | R | 1.2 s | no jeito da voz (líder frio): [quietly] |
| `leader_m35_24.ogg` | [coldly] この借りは返す。 | この借りは返す。 | Kono kari wa kaesu. | Vou cobrar essa. | G | 1.3 s | no jeito da voz (líder frio): [coldly] |
| `leader_m35_25.ogg` | [quietly] …抜かれたか。 | …抜かれたか。 | …Nukareta ka. | Me passou... | R/G | 1.1 s | no jeito da voz (líder frio): [quietly] |
| `leader_m35_26.ogg` | [quietly] 見事だ。今回は、俺の負けだ。 | 見事だ。今回は、俺の負けだ。 | Migoto da. Konkai wa, ore no make da. | Admirável. Dessa vez, perdi. | R | 2.3 s | no jeito da voz (líder frio): [quietly] |
| `leader_m35_27.ogg` | [calmly] 道を空けろ。急いでいる。 | 道を空けろ。急いでいる。 | Michi o akero. Isoide iru. | Abra caminho. Tenho pressa. | E | 1.8 s | no jeito da voz (líder frio): [calmly] |
| `leader_m35_28.ogg` | [firmly] 道を空けろ。デコトラの魂、見せてやる。 | 道を空けろ。デコトラの魂、見せてやる。 | Michi o akero. Dekotora no tamashii, misete yaru. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s | no jeito da voz (líder frio): [firmly] |
| `leader_m35_30.ogg` | [calmly] 感謝する。 | 感謝する。 | Kansha suru. | Agradeço. | C | 0.9 s (real 1.03) | no jeito da voz (líder frio): [calmly] |

## `rookie_m18` — yankii, homem, 18 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Homem de 18 anos. NOVATO enérgico: tenor jovem e brilhante, fala ALTO e GRITA com garra, determinado e teimoso, impulsivo, não aceita perder (T-292).
- **Voice Design (colar no ElevenLabs):** `An 18-year-old Japanese young man with a clearly male, mid-range youthful tenor voice (not a child, not a boy, not high-pitched), energetic, loud, passionate and stubborn, raises his voice with fiery determination, an impulsive hot-blooded rookie truck driver who hates to lose, Japanese anime-style delivery. Native Japanese.`
- **Direção geral:** novato teimoso: grita com garra e energia, determinado, menos vulgar que o yankii. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `rookie_m18_01.ogg` | [shouting] どけどけーっ！ | どけどけーっ！ | Dokedoke! | Sai, sai da frente! | G | 1.0 s (real 1.12) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_02.ogg` | [shouting] 邪魔だ、どいてくれ！ | 邪魔だ、どいてくれ！ | Jama da, doite kure! | Tá atrapalhando, sai! | G | 1.3 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_03.ogg` | [angry] 危ねえだろ、死にてえのか！ | 危ねえだろ、死にてえのか！ | Abunee daro, shinitee no ka! | Perigoso! Quer morrer?! | G/F | 1.8 s | no jeito da voz (novato teimoso): [angry] |
| `rookie_m18_06.ogg` | [shouting] 邪魔なんだよ！ | 邪魔なんだよ！ | Jama nan da yo! | Você está me atrapalhando! | G | 1.2 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_07.ogg` | [shouting] ふざけんなよ！ | ふざけんなよ！ | Fuzaken'na yo! | Tá de brincadeira?! | G | 1.0 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_08.ogg` | [shouting] 危ねえだろ、バカ野郎！ | 危ねえだろ、バカ野郎！ | Abunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.6 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_09.ogg` | [shouting] くたばれーっ！ | くたばれーっ！ | Kutabare! | Vai à m***! | G | 1.0 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_10.ogg` | [angry] どけって言ってんだろ！ | どけって言ってんだろ！ | Doke tte itten daro! | Eu falei pra sair! | G/F | 1.4 s | no jeito da voz (novato teimoso): [angry] |
| `rookie_m18_11.ogg` | [determined] 邪魔するなら、ぶっ飛ばすぞ！ | 邪魔するなら、ぶっ飛ばすぞ！ | Jama suru nara, buttobasu zo! | Se atrapalhar, eu te arrebento! | F | 1.9 s | no jeito da voz (novato teimoso): [determined] |
| `rookie_m18_12.ogg` | [mockingly] おっせえんだよ！ | おっせえんだよ！ | Osseen da yo! | Lento demais! | D/G | 1.0 s | no jeito da voz (novato teimoso): [mockingly] |
| `rookie_m18_13.ogg` | [shouting] どこ見て運転してんだ！ | どこ見て運転してんだ！ | Doko mite unten shitenda! | Onde cê tá olhando?! | G | 1.8 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_14.ogg` | [shouting] やりやがったな！倍にして返してやる！ | やりやがったな！倍にして返してやる！ | Yariyagatta na! Bai ni shite kaeshite yaru! | Fez isso? Vou devolver em dobro! | G | 2.3 s (real 2.95) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_15.ogg` | [excited] 上等だ、かかってこい！ | 上等だ、かかってこい！ | Jōtō da, kakatte koi! | Beleza, vem! | C | 1.5 s | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_16.ogg` | [laughs] [mockingly] へへっ、ざまあみろ！ | へへっ、ざまあみろ！ | Hehe', zamā miro! | Hehe, bem feito! | D | 1.4 s | no jeito da voz (novato teimoso): [laughs] [mockingly] |
| `rookie_m18_17.ogg` | [excited] わりいな、先に行かせてもらうぜ！ | わりいな、先に行かせてもらうぜ！ | Warii na, saki ni ikasete morau ze! | Foi mal, vou na frente! | C | 2.0 s | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_19.ogg` | [shouting] この道は譲らねえ！ | この道は譲らねえ！ | Kono michi wa yuzuranee! | Essa estrada eu não cedo! | G | 1.6 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_20.ogg` | [excited] よっしゃあ、勝負だ！ | よっしゃあ、勝負だ！ | Yosshaa, shōbu da! | Bora, vamos nessa! | G/C | 1.3 s | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_22.ogg` | [shouting] 待ちやがれ、この野郎！ | 待ちやがれ、この野郎！ | Machiyagare, kono yarō! | Espera aí, seu...! | G | 1.4 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_23.ogg` | [frustrated] しまった…けど、まだまだぁ！ | しまった…けど、まだまだぁ！ | Shimatta… kedo, mada madaa! | Droga... mas ainda não acabou! | R | 2.0 s | no jeito da voz (novato teimoso): [frustrated] |
| `rookie_m18_24.ogg` | [shouting] 次は絶対負けねえからな！ | 次は絶対負けねえからな！ | Tsugi wa zettai makenee kara na! | Na próxima eu não perco de jeito nenhum! | G | 1.8 s | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_25.ogg` | [frustrated] くそっ、抜かれた！ | くそっ、抜かれた！ | Kuso', nukareta! | Droga, me passou! | R/G | 1.1 s | no jeito da voz (novato teimoso): [frustrated] |
| `rookie_m18_27.ogg` | [impatiently] ちょっと通してくれ、急いでるんだ。 | ちょっと通してくれ、急いでるんだ。 | Chotto tōshite kure, isoide'run da. | Deixa passar, tô com pressa. | E | 2.2 s | no jeito da voz (novato teimoso): [impatiently] |
| `rookie_m18_28.ogg` | [excited] 道を空けろ！デコトラ魂、見せてやるぜ！ | 道を空けろ！デコトラ魂、見せてやるぜ！ | Michi o akero! Dekotora damashii, misete yaru ze! | Abre caminho! Vou mostrar a alma do Dekotora! | G/C | 2.5 s | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_30.ogg` | [excited] サンキュー、助かったぜ！ | サンキュー、助かったぜ！ | Sankyū, tasukatta ze! | Valeu, ajudou! | C | 1.5 s (real 1.62) | no jeito da voz (novato teimoso): [excited] |

## Banco de falas (30)

Tons: G grito, F frio, E educado irônico, D deboche, R respeito/derrota, C confiante. *Forte* = some com a opção "Falas fortes" desligada.
Texto feminino = registro de mulher durona (atashi, imperativo -na, finais wa/yo); a voz educada fala tudo em keigo.

| # | Japonês (masc.) | Japonês (fem.) | Português | Tom | Forte | Gatilhos | Quando toca |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | どけっ！ (Doke!) | どきな！ (Dokina!) | Sai da frente! | G | sim | behind_close, boost | está logo atrás de alguém e quer passar |
| 02 | 邪魔だ、どけよ！ (Jama da, doke yo!) | 邪魔よ、どきな！ (Jama yo, dokina!) | Tá atrapalhando, sai! | G | sim | behind_close, blocked_traffic | bloqueado por carro/caminhão |
| 03 | 死にてえのか、てめえ！ (Shinitee no ka, temee!) | 死にたいのかい、あんた！ (Shinitai no kai, anta!) | Tá querendo morrer, seu...! | G/F | sim | cut_suffered, crash_suffered | levou fechada ou batida |
| 04 | すみません、通ります。 (Sumimasen, tōrimasu.) | = | Com licença, vou passar. | E | não | behind_close | antes de ultrapassar |
| 05 | 前、空けてくれません？ (Mae, akete kuremasen?) | = | Pode abrir a frente? | E | não | behind_close | atrás de alguém na mesma faixa |
| 06 | 邪魔なんだよ！ (Jama nan da yo!) | 邪魔なのよ！ (Jama na no yo!) | Você está me atrapalhando! | G | sim | blocked_traffic, cut_suffered, front_braking | rival na frente freando |
| 07 | ふざけんな！ (Fuzaken'na!) | ふざけんじゃないよ！ (Fuzaken ja nai yo!) | Tá de brincadeira?! | G | sim | crash_suffered, crash_side, traffic_hit, heavy_damage, provoked | depois de uma batida |
| 08 | 危ねえだろ、バカ野郎！ (Abunee daro, bakayarō!) | 危ないじゃない、バカ！ (Abunai ja nai, baka!) | Perigoso, seu idiota! | G | sim | cut_suffered, crash_side | troca de faixa fechando o rival |
| 09 | くたばれ！ (Kutabare!) | くたばりな！ (Kutabarina!) | Vai à m***! | G | sim | crash_suffered, overtaken | raiva máxima (batida forte, perde posição) |
| 10 | 失せろ！ (Usero!) | 失せな！ (Usena!) | Some daqui! | G/F | sim | behind_close, lead_pressured, pressing, boost, provoked | pressão forte atrás |
| 11 | 邪魔するなら潰すぞ！ (Jama suru nara tsubusu zo!) | 邪魔するなら潰すわよ！ (Jama suru nara tsubusu wa yo!) | Se atrapalhar, eu esmago! | F | sim | lead_pressured, pressing | ameaça antes de bater |
| 12 | 遅えんだよ！ (Osoin da yo!) | 遅いのよ！ (Osoi no yo!) | Você é lento! | D/G | sim | crash_given, overtake, lead_comfortable, target_slow | ultrapassa devagar |
| 13 | どこ見て運転してんだ！ (Doko mite unten shitenda!) | どこ見て運転してんのよ！ (Doko mite unten shiten no yo!) | Onde cê tá olhando?! | G | sim | crash_side, traffic_hit | bateu de lado |
| 14 | ぶつけやがったな、やってやる！ (Butsukeyagatta na, yatte yaru!) | ぶつけたわね、やってやろうじゃない！ (Butsuketa wa ne, yatte yarō ja nai!) | Bateu em mim? É guerra! | G | sim | crash_suffered, crash_side, provoked | revida |
| 15 | 上等だ、かかってこい！ (Jōtō da, kakatte koi!) | 上等よ、かかってきな！ (Jōtō yo, kakatte kina!) | Beleza, vem! | C | não | crash_given, pressing, duel_start, provoked | aceita o desafio |
| 16 | ははは、ざまあみろ！ (Hahaha, zamā miro!) | あはは、ざまあみろ！ (Ahaha, zamā miro!) | Haha, bem feito! | D | sim | crash_given, rival_crash, win | rival bate/derrapa |
| 17 | 悪いな、先に行かせてもらうぜ。 (Warui na, saki ni ikasete morau ze.) | 悪いわね、先に行かせてもらうわ。 (Warui wa ne, saki ni ikasete morau wa.) | Foi mal, vou na frente. | C | não | overtake | ultrapassa |
| 18 | 遅すぎて話にならねえな。 (Ososugite hanashi ni naranee na.) | 遅すぎて話にならないわね。 (Ososugite hanashi ni naranai wa ne.) | Tão lento que nem dá conversa. | F | sim | lead_comfortable, win | lidera folgado |
| 19 | 俺の道だ、邪魔すんな！ (Ore no michi da, jama sun'na!) | あたしの道だ、邪魔すんな！ (Atashi no michi da, jama sun'na!) | A estrada é minha! | G | sim | lead_pressured | na liderança, pressionado |
| 20 | 勝負だ！ (Shōbu da!) | 勝負よ！ (Shōbu yo!) | Vamos nessa! | G/C | não | duel_start | início do duelo |
| 21 | おい、もう終わりか？ (Oi, mō owari ka?) | あら、もうおしまい？ (Ara, mō oshimai?) | Já acabou? | D/F | sim | front_braking, rival_crash, target_slow, provoked | o outro perde velocidade |
| 22 | 待て、この野郎！ (Mate, kono yarō!) | 待ちな、この野郎！ (Machina, kono yarō!) | Espera, seu...! | G | sim | behind_close, overtaken | perseguindo |
| 23 | しまった、やっちまった… (Shimatta, yacchimatta…) | しまった、やっちゃった… (Shimatta, yacchatta…) | Droga, me ferrei… | R | não | traffic_hit, heavy_damage | levou dano grave |
| 24 | 覚えてろよ！ (Oboetero yo!) | 覚えてなさいよ！ (Oboetenasai yo!) | Vou me lembrar disso! | G | sim | lose | perdeu a corrida |
| 25 | くそっ、やられた！ (Kuso, yarareta!) | くっ、やられた！ (Ku', yarareta!) | Droga, me pegou! | R/G | não | overtaken, lose | foi ultrapassado |
| 26 | 見事だ…今度は負けを認める。 (Migoto da… kondo wa make o mitomeru.) | 見事ね…今度は負けを認めるわ。 (Migoto ne… kondo wa make o mitomeru wa.) | Admirável... dessa vez eu perdi. | R | não | lose | derrota digna |
| 27 | ちょっと通してくれ、急いでるんだ。 (Chotto tōshite kure, isoide'run da.) | ちょっと通して、急いでるの。 (Chotto tōshite, isoideru no.) | Deixa passar, tô com pressa. | E | não | behind_close, blocked_traffic | trânsito lento |
| 28 | 道を空けろ、デコトラ魂を見せてやる！ (Michi o akero, dekotora damashii o misete yaru!) | 道を空けな、デコトラ魂を見せてあげる！ (Michi o akena, dekotora damashii o misete ageru!) | Abre caminho, vou mostrar a alma do Dekotora! | G/C | não | boost, duel_start, win | boost/nitro, intro |
| 29 | ビビってんのか？ (Bibitten no ka?) | ビビってんの？ (Bibitten no?) | Tá com medo? | D | sim | front_braking, crash_given, target_slow, provoked | o outro freia perto |
| 30 | ありがとよ、助かったぜ。 (Arigatō yo, tasukatta ze.) | ありがとね、助かったわ。 (Arigato ne, tasukatta wa.) | Valeu, ajudou. | C | não | given_way | o outro abre passagem |

Gatilhos (quando o rival fala): `behind_close` logo atrás na mesma faixa · `blocked_traffic` preso atrás de carro · `cut_suffered` levou fechada · `front_braking` o da frente freou forte · `crash_suffered` bateram na traseira dele · `crash_side` batida de lado · `crash_given` ele bateu de frente em alguém · `traffic_hit` bateu no trânsito · `heavy_damage` quebrou peça · `rival_crash` outro bateu perto · `overtake` ultrapassou · `overtaken` foi ultrapassado · `lead_pressured` lidera com alguém colado · `lead_comfortable` lidera folgado · `pressing` lado a lado · `target_slow` o outro perdeu velocidade · `given_way` o jogador abriu passagem · `boost` Passing · `duel_start` início do duelo · `win`/`lose` fim · `provoked` revide ao botão de voz do jogador.
