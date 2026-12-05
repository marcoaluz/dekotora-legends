# AUDIO_VOZES — vozes dos rivais e do jogador (T-276)

> Vozes sem áudio ficam fora da lista do jogador e dos bots desde a T-461. Lista: `docs/VOZES_FALTANDO.md`.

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

## Papéis das vozes (T-375)

- **Vozes de JOGADOR** (`uso = jogador`): as 17 vozes abaixo (T-276 a T-295), com as falas e os áudios de hoje, intactos. São as vozes que o jogador escolhe para o próprio personagem (Kaito/Aiko) na garagem. Ficam em `game/data/voices/voices/<id>.tres` (fonte: `tools/gen_voice_data_t276.py`).
- **Vozes de CHEFE** (`uso = chefe`, 7, uma exclusiva por chefe, T-394): a voz REAL que o Marco criou no ElevenLabs para cada chefe (amostra na pasta do personagem), cada uma com as suas **falas novas em japonês** (seção "As 7 vozes dos chefes" no fim deste arquivo; fonte: `tools/gen_vozes_chefes_t394.py` e `tools/falas_chefes_t394.py`). Na corrida o chefe fala só as falas dele. Ficam em `game/data/voices/<id>/voz.tres` + `falas.tres`.
- **Vozes de RIVAL comum** (`uso = rival`, 10, podem ser repartidas): **PROVISÓRIAS, aguardando o Marco** (seções ⏳; fonte: `tools/gen_voices_t375.py`). Os 3 rivais comuns ainda usam vozes de jogador (permitido).
- Pós-processamento por voz (`fx_pitch` = AudioEffectPitchShift, `fx_speed` = velocidade): no máximo ±10%% para não soar artificial. Matriz "quem é diferente de quem" no fim do arquivo. Dialetos: `docs/REVISAO_JAPONES.md`.

## Vozes

| Voz (id) | Gênero | Idade | Arquétipo | Leva | Quem usa |
| --- | --- | --- | --- | --- | --- |
| `anego_f30` | feminina | 30 (adulto(a)) | durona | **1 (gerar primeiro)** | jogador (garagem), bots por sorteio · hoje também (provisório): Trovão Rosa |
| `oyaji_m60` | masculina | 60 (veterano(a)) | veterano | **1 (gerar primeiro)** | jogador (garagem), bots por sorteio |
| `yankii_m35` | masculina | 35 (adulto(a)) | yankii | **1 (gerar primeiro)** | jogador (garagem), bots por sorteio · hoje também (provisório): Dragão de Aço |
| `aniki_m40` | masculina | 40 (adulto(a)) | durona | 2 | jogador (garagem), bots por sorteio |
| `kozo_f18` | feminina | 18 (jovem) | debochado | 2 | jogador (garagem), bots por sorteio |
| `kozo_m19` | masculina | 19 (jovem) | debochado | 2 | jogador (garagem), bots por sorteio |
| `oyaji_f60` | feminina | 60 (veterano(a)) | veterano | 2 | jogador (garagem), bots por sorteio |
| `reigi_f32` | feminina | 32 (adulto(a)) | educado | 2 | jogador (garagem), bots por sorteio |
| `reigi_m30` | masculina | 30 (adulto(a)) | educado | 2 | jogador (garagem), bots por sorteio · hoje também (provisório): Lua Cromada |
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

- **Timbre:** Mulher de 30 anos, voz aberta e expressiva (atriz da biblioteca, T-295); a irmã mais velha que manda no comboio ('anta', '-kai').
- **Origem:** Voice Library (T-295): voz ugYcuAusTuWCSOpJD0Xd da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice anego_f30` (modelo eleven_v4).
- **Direção geral:** irmã mais velha do comboio: manda (anta, -kai, -sa, choito), ri alto. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `anego_f30_01.ogg` | [shouting] どきなっ！ | どきなっ！ | Dokina! | Sai da frente! | G | 0.9 s (real 1.00) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_02.ogg` | [shouting] 邪魔だよ、どきな！ | 邪魔だよ、どきな！ | Jama da yo, dokina! | Tá atrapalhando, sai! | G | 1.3 s (real 1.88) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_03.ogg` | [angry] 死にたいのかい、あんた！ | 死にたいのかい、あんた！ | Shinitai no kai, anta! | Tá querendo morrer, seu...! | G/F | 1.6 s (real 1.91) | no jeito da voz (irmã mais velha do comboio): [angry] |
| `anego_f30_04.ogg` | [casually] ちょいと失礼、通るよ。 | ちょいと失礼、通るよ。 | Choito shitsurei, tōru yo. | Com licença, vou passar. | E | 1.6 s (real 1.89) | no jeito da voz (irmã mais velha do comboio): [casually] |
| `anego_f30_06.ogg` | [shouting] 邪魔なんだよ、あんた！ | 邪魔なんだよ、あんた！ | Jama nan da yo, anta! | Você tá atrapalhando! | G | 1.4 s (real 1.97) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_07.ogg` | [shouting] ふざけんじゃないよ！ | ふざけんじゃないよ！ | Fuzaken ja nai yo! | Tá de brincadeira?! | G | 1.2 s (real 1.46) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_08.ogg` | [shouting] 危ないじゃないか、バカ！ | 危ないじゃないか、バカ！ | Abunai ja nai ka, baka! | Perigoso, seu idiota! | G | 1.5 s (real 1.93) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_09.ogg` | [shouting] くたばりな！ | くたばりな！ | Kutabarina! | Vai à m***! | G | 0.9 s (real 1.05) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_10.ogg` | [angry] 消えな！ | 消えな！ | Kiena! | Some daqui! | G/F | 0.8 s (real 0.93) | no jeito da voz (irmã mais velha do comboio): [angry] |
| `anego_f30_12.ogg` | [mockingly] 遅いねぇ、あんた！ | 遅いねぇ、あんた！ | Osoi nee, anta! | Que lerdeza, hein! | D/G | 1.3 s (real 2.19) | no jeito da voz (irmã mais velha do comboio): [mockingly] |
| `anego_f30_13.ogg` | [shouting] どこ見て運転してんだい！ | どこ見て運転してんだい！ | Doko mite unten shiten dai! | Onde cê tá olhando?! | G | 1.7 s (real 1.85) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_15.ogg` | [confident] 上等だよ、かかってきな！ | 上等だよ、かかってきな！ | Jōtō da yo, kakatte kina! | Beleza, vem! | C | 1.5 s (real 2.20) | no jeito da voz (irmã mais velha do comboio): [confident] |
| `anego_f30_16.ogg` | [laughs] [mockingly] あっはは、ざまあないね！ | あっはは、ざまあないね！ | Ahhaha, zamā nai ne! | Haha, bem feito! | D | 1.8 s (real 3.33) | no jeito da voz (irmã mais velha do comboio): [laughs] [mockingly] |
| `anego_f30_17.ogg` | [confident] 悪いねぇ、お先に失礼するよ。 | 悪いねぇ、お先に失礼するよ。 | Warui nee, osaki ni shitsurei suru yo. | Foi mal, vou na frente. | C | 2.5 s (real 2.52) | no jeito da voz (irmã mais velha do comboio): [confident] |
| `anego_f30_20.ogg` | [excited] さあ、勝負だよ！ | さあ、勝負だよ！ | Saa, shōbu da yo! | Vamos nessa! | G/C | 1.2 s (real 1.67) | no jeito da voz (irmã mais velha do comboio): [excited] |
| `anego_f30_21.ogg` | [sarcastic] おや、もうおしまいかい？ | おや、もうおしまいかい？ | Oya, mō oshimai kai? | Ora, já acabou? | D/F | 1.5 s (real 2.52) | no jeito da voz (irmã mais velha do comboio): [sarcastic] |
| `anego_f30_23.ogg` | [sighs] しまった、やっちまったね… | しまった、やっちまったね… | Shimatta, yacchimatta ne… | Droga, me ferrei... | R | 1.8 s (real 3.54) | no jeito da voz (irmã mais velha do comboio): [sighs] |
| `anego_f30_24.ogg` | [shouting] 覚えときな！ | 覚えときな！ | Oboetokina! | Vou me lembrar disso! | G | 1.0 s (real 1.19) | no jeito da voz (irmã mais velha do comboio): [shouting] |
| `anego_f30_25.ogg` | [frustrated] くっ、やられたね！ | くっ、やられたね！ | Ku', yarareta ne! | Droga, me pegou! | R/G | 1.2 s (real 1.91) | no jeito da voz (irmã mais velha do comboio): [frustrated] |
| `anego_f30_26.ogg` | [sighs] 見事だね…今回はあたしの負けさ。 | 見事だね…今回はあたしの負けさ。 | Migoto da ne… konkai wa atashi no make sa. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.54) | no jeito da voz (irmã mais velha do comboio): [sighs] |
| `anego_f30_27.ogg` | [casually] ちょいと通しとくれ、急いでるんだよ。 | ちょいと通しとくれ、急いでるんだよ。 | Choito tōshitokure, isoideru n da yo. | Deixa passar, tô com pressa. | E | 2.2 s (real 2.59) | no jeito da voz (irmã mais velha do comboio): [casually] |
| `anego_f30_28.ogg` | [excited] 道を空けな！デコトラ魂、見せてやるよ！ | 道を空けな！デコトラ魂、見せてやるよ！ | Michi o akena! Dekotora damashii, misete yaru yo! | Abre caminho! Vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.58) | no jeito da voz (irmã mais velha do comboio): [excited] |
| `anego_f30_29.ogg` | [mockingly] ビビってんのかい？ | ビビってんのかい？ | Bibitten no kai? | Tá com medo? | D | 1.1 s (real 1.56) | no jeito da voz (irmã mais velha do comboio): [mockingly] |
| `anego_f30_30.ogg` | [laughs] ありがとね、助かったよ。 | ありがとね、助かったよ。 | Arigato ne, tasukatta yo. | Valeu, ajudou. | C | 2.5 s (real 3.08) | no jeito da voz (irmã mais velha do comboio): [laughs] |

## `oyaji_m60` — veterano, homem, 60 anos (LEVA 1)

- **Timbre:** Homem de verdade com uns 60 anos, voz grave, calma e firme (biblioteca, T-295); fala de velho ('washi', '-ja', '-wai').
- **Origem:** Voice Library (T-295): voz C6EwdDpfpjUWhKn1xeaG da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice oyaji_m60` (modelo eleven_v4).
- **Direção geral:** veterano: fala de velho (washi, -ja, -nō, -wai), calmo e firme, chama os outros de wakazō. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `oyaji_m60_01.ogg` | [firmly] どかんか、若造！ | どかんか、若造！ | Dokan ka, wakazō! | Sai da frente, moleque! | G | 1.7 s (real 1.70) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_02.ogg` | [firmly] 邪魔じゃ、どかんか！ | 邪魔じゃ、どかんか！ | Jama ja, dokan ka! | Tá atrapalhando, sai! | G | 1.5 s (real 1.63) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_04.ogg` | [calmly] すまんのう、通らせてもらうぞ。 | すまんのう、通らせてもらうぞ。 | Suman nō, tōrasete morau zo. | Com licença, vou passar. | E | 2.1 s (real 2.46) | no jeito da voz (veterano): [calmly] |
| `oyaji_m60_05.ogg` | [calmly] 前を空けてくれんかのう。 | 前を空けてくれんかのう。 | Mae o akete kuren ka nō. | Pode abrir a frente? | E | 1.9 s (real 2.08) | no jeito da voz (veterano): [calmly] |
| `oyaji_m60_06.ogg` | [firmly] 邪魔じゃと言うとるんじゃ！ | 邪魔じゃと言うとるんじゃ！ | Jama ja to iutoru n ja! | Tô dizendo que você atrapalha! | G | 1.8 s (real 1.70) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_07.ogg` | [firmly] ふざけるでないわ！ | ふざけるでないわ！ | Fuzakeru de nai wa! | Não brinque comigo! | G | 1.3 s (real 1.30) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_10.ogg` | [firmly] 消えんか、若いの！ | 消えんか、若いの！ | Kien ka, wakai no! | Suma, moleque! | G/F | 1.2 s (real 1.59) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_11.ogg` | [coldly] 邪魔するなら、容赦はせんぞ。 | 邪魔するなら、容赦はせんぞ。 | Jama suru nara, yōsha wa sen zo. | Se atrapalhar, não terei piedade. | F | 2.1 s (real 2.39) | no jeito da voz (veterano): [coldly] |
| `oyaji_m60_12.ogg` | [mockingly] 遅いのう。 | 遅いのう。 | Osoi nō. | Que lento. | D/G | 1.0 s (real 1.64) | no jeito da voz (veterano): [mockingly] |
| `oyaji_m60_14.ogg` | [firmly] ぶつけおったな…ただでは済まさんぞ！ | ぶつけおったな…ただでは済まさんぞ！ | Butsukeotta na… tada de wa sumasan zo! | Bateu em mim... isso não fica assim! | G | 2.5 s (real 2.77) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_15.ogg` | [calmly] よかろう、かかってこい！ | よかろう、かかってこい！ | Yokarō, kakatte koi! | Muito bem, venha! | C | 1.5 s (real 1.78) | no jeito da voz (veterano): [calmly] |
| `oyaji_m60_17.ogg` | [calmly] すまんのう、先に行かせてもらうぞ。 | すまんのう、先に行かせてもらうぞ。 | Suman nō, saki ni ikasete morau zo. | Desculpe, vou na frente. | C | 2.5 s (real 2.75) | no jeito da voz (veterano): [calmly] |
| `oyaji_m60_18.ogg` | [coldly] 遅すぎて話にならんのう。 | 遅すぎて話にならんのう。 | Ososugite hanashi ni naran nō. | Tão lento que nem dá conversa. | F | 2.1 s (real 2.32) | no jeito da voz (veterano): [coldly] |
| `oyaji_m60_19.ogg` | [firmly] この道はわしの道じゃ、邪魔するな！ | この道はわしの道じゃ、邪魔するな！ | Kono michi wa washi no michi ja, jama suru na! | Esta estrada é minha, não atrapalhe! | G | 2.5 s (real 2.65) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_20.ogg` | [firmly] さて、勝負といこうか。 | さて、勝負といこうか。 | Sate, shōbu to ikō ka. | Bem, vamos ao duelo. | G/C | 1.7 s (real 1.85) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_21.ogg` | [dryly] なんじゃ、もう終わりか？ | なんじゃ、もう終わりか？ | Nan ja, mō owari ka? | Ué, já acabou? | D/F | 1.4 s (real 2.25) | no jeito da voz (veterano): [dryly] |
| `oyaji_m60_22.ogg` | [firmly] 待たんか、こら！ | 待たんか、こら！ | Matan ka, kora! | Espera aí, ô! | G | 1.1 s (real 1.28) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_23.ogg` | [sighs] しまった…わしとしたことが… | しまった…わしとしたことが… | Shimatta… washi to shita koto ga… | Droga... logo eu... | R | 2.1 s (real 3.55) | no jeito da voz (veterano): [sighs] |
| `oyaji_m60_24.ogg` | [firmly] この借りは返すぞ、覚えておけ！ | この借りは返すぞ、覚えておけ！ | Kono kari wa kaesu zo, oboete oke! | Vou cobrar essa, guarde bem! | G | 2.2 s (real 2.28) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_25.ogg` | [frustrated] ぬう、抜かれたか！ | ぬう、抜かれたか！ | Nuu, nukareta ka! | Hmm, me passou! | R/G | 1.3 s (real 2.37) | no jeito da voz (veterano): [frustrated] |
| `oyaji_m60_26.ogg` | [sighs] 見事じゃ…今回はわしの負けじゃ。 | 見事じゃ…今回はわしの負けじゃ。 | Migoto ja… konkai wa washi no make ja. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.31) | no jeito da voz (veterano): [sighs] |
| `oyaji_m60_27.ogg` | [calmly] ちと通してくれんか、急いどるんじゃ。 | ちと通してくれんか、急いどるんじゃ。 | Chito tōshite kuren ka, isoidoru n ja. | Deixa passar, tô com pressa. | E | 2.4 s (real 2.76) | no jeito da voz (veterano): [calmly] |
| `oyaji_m60_28.ogg` | [firmly] 道を空けい！デコトラの魂、見せてやるわい！ | 道を空けい！デコトラの魂、見せてやるわい！ | Michi o akei! Dekotora no tamashii, misete yaru wai! | Abram caminho! Vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.46) | no jeito da voz (veterano): [firmly] |
| `oyaji_m60_30.ogg` | [warmly] ありがとよ。助かったわい。 | ありがとよ。助かったわい。 | Arigatō yo. Tasukatta wai. | Obrigado. Ajudou. | C | 2.3 s (real 2.31) | no jeito da voz (veterano): [warmly] |

## `yankii_m35` — yankii, homem, 35 anos (LEVA 1)

- **Timbre:** Homem de uns 30 anos, voz GRAVE e ROUCA (outra pessoa, biblioteca do ElevenLabs, T-295); yankii de Kanto que arrasta as vogais e enrola o R ('gorā').
- **Origem:** Voice Library (T-295): voz 4YdULuX6cCG6iCRjMFZM da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice yankii_m35` (modelo eleven_v4).
- **Direção geral:** yankii rouco: grave, arrasta as vogais, enrola o R (gorā), deboche. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `yankii_m35_01.ogg` | [shouting] どけっつってんだろ、ゴラァ！ | どけっつってんだろ、ゴラァ！ | Doke ttsutten daro, gorā! | Mandei sair, ô! | G | 1.9 s (real 2.08) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_02.ogg` | [shouting] 邪魔なんだよォ、どけやァ！ | 邪魔なんだよォ、どけやァ！ | Jama nan da yoo, dokeyaa! | Tá atrapalhando, sai daí! | G | 1.6 s (real 2.41) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_03.ogg` | [angry] 死にてえのかァ、てめえ！ | 死にてえのかァ、てめえ！ | Shinitee no kaa, temee! | Tá querendo morrer, seu...! | G/F | 1.7 s (real 2.02) | no jeito da voz (yankii rouco): [angry] |
| `yankii_m35_06.ogg` | [shouting] 邪魔くせえんだよ、ゴラァ！ | 邪魔くせえんだよ、ゴラァ！ | Jamakusee n da yo, gorā! | Que estorvo, ô! | G | 1.6 s (real 2.11) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_07.ogg` | [shouting] ふざけてんじゃねえぞ！ | ふざけてんじゃねえぞ！ | Fuzaketen ja nee zo! | Tá de brincadeira comigo?! | G | 1.3 s (real 1.40) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_08.ogg` | [shouting] あっぶねえだろ、バカ野郎ォ！ | あっぶねえだろ、バカ野郎ォ！ | Abbunee daro, bakayarō! | Perigoso, seu idiota! | G | 1.7 s (real 2.10) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_09.ogg` | [shouting] くたばれやァ！ | くたばれやァ！ | Kutabareyaa! | Vai à m***! | G | 1.0 s (real 1.17) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_10.ogg` | [angry] うせろやァ！ | うせろやァ！ | Useroyaa! | Some daqui! | G/F | 0.9 s (real 1.15) | no jeito da voz (yankii rouco): [angry] |
| `yankii_m35_11.ogg` | [coldly] 邪魔すんなら、ぶっ潰すぞ！ | 邪魔すんなら、ぶっ潰すぞ！ | Jama sun nara, buttsubusu zo! | Se atrapalhar, eu te esmago! | F | 1.8 s (real 2.17) | no jeito da voz (yankii rouco): [coldly] |
| `yankii_m35_12.ogg` | [mockingly] おっせえんだよォ！ | おっせえんだよォ！ | Ossee n da yoo! | Lerdo demais! | D/G | 1.1 s (real 1.66) | no jeito da voz (yankii rouco): [mockingly] |
| `yankii_m35_13.ogg` | [shouting] どこ見て走ってんだ、ゴラァ！ | どこ見て走ってんだ、ゴラァ！ | Doko mite hashitten da, gorā! | Onde cê tá olhando, ô?! | G | 1.8 s (real 2.17) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_14.ogg` | [shouting] ぶつけやがったなァ、上等じゃねえか！ | ぶつけやがったなァ、上等じゃねえか！ | Butsukeyagatta naa, jōtō ja nee ka! | Bateu em mim? Tá bom, então! | G | 2.2 s (real 2.71) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_15.ogg` | [mockingly] 上等だァ、かかってこいや！ | 上等だァ、かかってこいや！ | Jōtō daa, kakatte koi ya! | Beleza, vem! | C | 1.6 s (real 2.67) | no jeito da voz (yankii rouco): [mockingly] |
| `yankii_m35_16.ogg` | [laughs] [mockingly] ははっ、ざまあみろ！ | ははっ、ざまあみろ！ | Haha', zamā miro! | Haha, bem feito! | D | 1.6 s (real 2.63) | no jeito da voz (yankii rouco): [laughs] [mockingly] |
| `yankii_m35_17.ogg` | [mockingly] わりぃなぁ、お先ぃ！ | わりぃなぁ、お先ぃ！ | Warii naa, osakii! | Foi maaal, vou na frente! | C | 2.1 s (real 2.15) | no jeito da voz (yankii rouco): [mockingly] |
| `yankii_m35_19.ogg` | [shouting] 俺の道だ、どけゴラァ！ | 俺の道だ、どけゴラァ！ | Ore no michi da, doke gorā! | A estrada é minha, sai, ô! | G | 1.9 s (real 2.04) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_20.ogg` | [excited] 勝負だ、ゴラァ！ | 勝負だ、ゴラァ！ | Shōbu da, gorā! | Vamos nessa, ô! | G/C | 1.1 s (real 1.76) | no jeito da voz (yankii rouco): [excited] |
| `yankii_m35_22.ogg` | [shouting] 待てやゴラァ！ | 待てやゴラァ！ | Mateya gorā! | Espera aí, ô! | G | 1.0 s (real 1.26) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_23.ogg` | [annoyed] ちっ、やっちまったか… | ちっ、やっちまったか… | Chi', yacchimatta ka… | Tsc, me ferrei... | R | 1.6 s (real 2.19) | no jeito da voz (yankii rouco): [annoyed] |
| `yankii_m35_24.ogg` | [shouting] 覚えてやがれ！ | 覚えてやがれ！ | Oboete yagare! | Vou me lembrar disso! | G | 1.1 s (real 1.29) | no jeito da voz (yankii rouco): [shouting] |
| `yankii_m35_25.ogg` | [frustrated] くそがァ、やられた！ | くそがァ、やられた！ | Kuso gaa, yarareta! | Droga, me pegou! | R/G | 1.4 s (real 2.06) | no jeito da voz (yankii rouco): [frustrated] |
| `yankii_m35_27.ogg` | [impatiently] ちょい通せや、急いでんだよ。 | ちょい通せや、急いでんだよ。 | Choi tōse ya, isoiden da yo. | Deixa passar, tô com pressa. | E | 1.9 s (real 2.40) | no jeito da voz (yankii rouco): [impatiently] |
| `yankii_m35_28.ogg` | [excited] 道空けろォ、デコトラ魂見せてやらァ！ | 道空けろォ、デコトラ魂見せてやらァ！ | Michi akeroo, dekotora damashii misete yaraa! | Abre caminho, vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 2.94) | no jeito da voz (yankii rouco): [excited] |
| `yankii_m35_30.ogg` | [laughs] へっ、ありがとよぉ。助かったぜ。 | へっ、ありがとよぉ。助かったぜ。 | He', arigatō yoo. Tasukatta ze. | Heh, valeu. Ajudou. | C | 2.4 s (real 3.62) | no jeito da voz (yankii rouco): [laughs] |

## `aniki_m40` — durona, homem, 40 anos

- **Timbre:** Caminhoneiro de Osaka de uns 40 anos, voz grossa e rude (biblioteca, falante nativo de Kansai, T-295); kansai-ben, ri alto.
- **Origem:** Voice Library (T-295): voz OixLI492Bx532sSKQRim da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice aniki_m40` (modelo eleven_v4).
- **Direção geral:** caminhoneiro de Osaka: kansai-ben (-ya, -nen, ōkini, honma), voz grossa, ri alto. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `aniki_m40_01.ogg` | [gruffly] どかんかい、ボケェ！ | どかんかい、ボケェ！ | Dokan kai, bokē! | Sai da frente, seu pamonha! | G | 1.8 s (real 1.78) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_02.ogg` | [gruffly] 邪魔や、どかんかい！ | 邪魔や、どかんかい！ | Jama ya, dokan kai! | Tá atrapalhando, sai! | G | 1.4 s (real 1.81) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_03.ogg` | [angrily] 死にたいんか、ワレ！ | 死にたいんか、ワレ！ | Shinitai n ka, ware! | Tá querendo morrer, ô?! | G/F | 1.5 s (real 1.67) | no jeito da voz (caminhoneiro de Osaka): [angrily] |
| `aniki_m40_04.ogg` | [casually] すんまへん、通らしてもらいまっせ。 | すんまへん、通らしてもらいまっせ。 | Sunmahen, tōrashite moraimasse. | Com licença, vou passar. | E | 2.1 s (real 1.96) | no jeito da voz (caminhoneiro de Osaka): [casually] |
| `aniki_m40_06.ogg` | [gruffly] 邪魔やっちゅうねん！ | 邪魔やっちゅうねん！ | Jama yattchū nen! | Tô falando que atrapalha! | G | 1.3 s (real 1.55) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_07.ogg` | [gruffly] なめとんのか、コラ！ | なめとんのか、コラ！ | Name ton no ka, kora! | Tá me tirando, ô?! | G | 1.3 s (real 1.54) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_08.ogg` | [gruffly] 危ないやろ、アホンダラ！ | 危ないやろ、アホンダラ！ | Abunai yaro, ahondara! | Perigoso, seu besta! | G | 1.6 s (real 1.91) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_09.ogg` | [gruffly] いてもうたろか！ | いてもうたろか！ | Itemōtaro ka! | Vou acabar com você! | G | 1.1 s (real 1.35) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_10.ogg` | [angrily] どっか行けや！ | どっか行けや！ | Dokka ike ya! | Some daqui! | G/F | 1.0 s (real 1.31) | no jeito da voz (caminhoneiro de Osaka): [angrily] |
| `aniki_m40_12.ogg` | [gruffly] 遅いんじゃ、ボケ！ | 遅いんじゃ、ボケ！ | Osoi n ja, boke! | Lerdo, seu tonto! | D/G | 1.2 s (real 1.57) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_13.ogg` | [gruffly] どこ見て走っとんねん！ | どこ見て走っとんねん！ | Doko mite hashitton nen! | Onde cê tá olhando?! | G | 1.6 s (real 1.67) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_15.ogg` | [gruffly] 上等や、かかってこんかい！ | 上等や、かかってこんかい！ | Jōtō ya, kakatte konkai! | Beleza, vem! | C | 1.6 s (real 2.19) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_16.ogg` | [laughs] [mockingly] がははっ、ざまあ見さらせ！ | がははっ、ざまあ見さらせ！ | Gahaha', zamā misarase! | Hahaha, bem feito! | D | 1.9 s (real 2.90) | no jeito da voz (caminhoneiro de Osaka): [laughs] [mockingly] |
| `aniki_m40_17.ogg` | [chuckles] すまんな、先行かしてもらうで。 | すまんな、先行かしてもらうで。 | Suman na, saki ikashite morau de. | Foi mal, vou na frente. | C | 2.5 s (real 2.88) | no jeito da voz (caminhoneiro de Osaka): [chuckles] |
| `aniki_m40_20.ogg` | [gruffly] ほな、勝負や！ | ほな、勝負や！ | Hona, shōbu ya! | Então, vamos nessa! | G/C | 1.1 s (real 1.42) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_21.ogg` | [sarcastic] なんや、もう終わりかいな？ | なんや、もう終わりかいな？ | Nan ya, mō owari kai na? | Ué, já acabou? | D/F | 1.5 s (real 2.19) | no jeito da voz (caminhoneiro de Osaka): [sarcastic] |
| `aniki_m40_23.ogg` | [sighs] しもた、やってもうた… | しもた、やってもうた… | Shimota, yatte mōta… | Droga, me ferrei... | R | 1.7 s (real 3.17) | no jeito da voz (caminhoneiro de Osaka): [sighs] |
| `aniki_m40_24.ogg` | [gruffly] 覚えとけよ、ほんま！ | 覚えとけよ、ほんま！ | Oboetoke yo, honma! | Vou me lembrar disso, viu! | G | 1.4 s (real 1.83) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_25.ogg` | [frustrated] くっそ、やられてもうた！ | くっそ、やられてもうた！ | Kusso, yararete mōta! | Droga, me pegou! | R/G | 1.5 s (real 2.29) | no jeito da voz (caminhoneiro de Osaka): [frustrated] |
| `aniki_m40_26.ogg` | [sighs] 見事や…今回はワシの負けや。 | 見事や…今回はワシの負けや。 | Migoto ya… konkai wa washi no make ya. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.08) | no jeito da voz (caminhoneiro de Osaka): [sighs] |
| `aniki_m40_27.ogg` | [casually] ちょっと通してんか、急いでんねん。 | ちょっと通してんか、急いでんねん。 | Chotto tōshiten ka, isoiden nen. | Deixa passar, tô com pressa. | E | 2.0 s (real 2.46) | no jeito da voz (caminhoneiro de Osaka): [casually] |
| `aniki_m40_28.ogg` | [gruffly] 道空けんかい！デコトラ魂、見せたるわ！ | 道空けんかい！デコトラ魂、見せたるわ！ | Michi aken kai! Dekotora damashii, misetaru wa! | Abre caminho! Vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.21) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |
| `aniki_m40_29.ogg` | [mockingly] ビビっとんのか？ | ビビっとんのか？ | Bibitton no ka? | Tá com medo? | D | 1.0 s (real 1.35) | no jeito da voz (caminhoneiro de Osaka): [mockingly] |
| `aniki_m40_30.ogg` | [gruffly] おおきに。ほんま助かったわ。 | おおきに。ほんま助かったわ。 | Ōkini. Honma tasukatta wa. | Valeu. Ajudou de verdade. | C | 2.5 s (real 2.88) | no jeito da voz (caminhoneiro de Osaka): [gruffly] |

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

- **Timbre:** Homem de 30 anos, voz limpa e bem articulada de locutor (biblioteca, T-295); keigo impecável, frio e irônico.
- **Origem:** Voice Library (T-295): voz NvSwc1Fm9CxYkup0obxp da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice reigi_m30` (modelo eleven_v4).
- **Direção geral:** educado frio: keigo impecável, nunca grita, a ofensa vem no tom. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `reigi_m30_01.ogg` | [coldly] 退いていただけますか。 | 退いていただけますか。 | Doite itadakemasu ka. | Poderia sair da frente? | G | 1.4 s (real 1.53) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_03.ogg` | [coldly] 死にたいんですか？ | 死にたいんですか？ | Shinitai n desu ka? | O senhor quer morrer? | G/F | 1.3 s (real 1.25) | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_m30_04.ogg` | [politely] すみません、通ります。 | すみません、通ります。 | Sumimasen, tōrimasu. | Com licença, vou passar. | E | 1.5 s (real 1.65) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_05.ogg` | [politely] 前、空けてくれません？ | 前、空けてくれません？ | Mae, akete kuremasen? | Pode abrir a frente? | E | 1.5 s (real 1.62) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_09.ogg` | [coldly] くたばってください。 | くたばってください。 | Kutabatte kudasai. | Morra, por favor. | G | 1.3 s (real 1.15) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_10.ogg` | [coldly] 消えてください。 | 消えてください。 | Kiete kudasai. | Suma, por favor. | G/F | 1.0 s (real 1.10) | raiva contida que explode no fim, voz baixa e perigosa |
| `reigi_m30_11.ogg` | [coldly] 邪魔をするなら、潰しますよ。 | 邪魔をするなら、潰しますよ。 | Jama o suru nara, tsubushimasu yo. | Se atrapalhar, eu esmago. | F | 2.0 s (real 2.23) | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_m30_12.ogg` | [sarcastic] 遅いですね。 | 遅いですね。 | Osoi desu ne. | Que lento. | D/G | 1.0 s (real 1.42) | deboche com irritação, quase rindo |
| `reigi_m30_14.ogg` | [coldly] ぶつけましたね…お返ししますよ。 | ぶつけましたね…お返ししますよ。 | Butsukemashita ne… okaeshi shimasu yo. | Bateu em mim... vou devolver. | G | 2.3 s (real 2.37) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_15.ogg` | [politely] いいでしょう、どうぞかかってきなさい。 | いいでしょう、どうぞかかってきなさい。 | Ii deshō, dōzo kakatte kinasai. | Muito bem, pode vir. | C | 2.2 s (real 2.12) | confiante e firme, sorriso na voz, volume médio |
| `reigi_m30_16.ogg` | [laughs] [sarcastic] ふふ、いい気味ですね。 | ふふ、いい気味ですね。 | Fufu, ii kimi desu ne. | Hehe, bem feito. | D | 1.6 s (real 2.24) | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_m30_17.ogg` | [politely] 失礼、お先に。 | 失礼、お先に。 | Shitsurei, osaki ni. | Com licença, vou na frente. | C | 1.2 s (real 1.30) | confiante e firme, sorriso na voz, volume médio |
| `reigi_m30_18.ogg` | [coldly] 遅すぎて話になりませんね。 | 遅すぎて話になりませんね。 | Ososugite hanashi ni narimasen ne. | Tão lento que nem dá conversa. | F | 2.1 s (real 2.23) | frio e lento, ameaça falada quase sem subir o volume |
| `reigi_m30_19.ogg` | [coldly] ここは私の道です。邪魔しないでください。 | ここは私の道です。邪魔しないでください。 | Koko wa watashi no michi desu. Jama shinaide kudasai. | Esta estrada é minha. Não atrapalhe. | G | 2.5 s (real 2.71) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_20.ogg` | [coldly] 勝負しましょう。 | 勝負しましょう。 | Shōbu shimashō. | Vamos decidir isso. | G/C | 1.1 s (real 1.01) | empolgado, grito de guerra curto, cheio de energia |
| `reigi_m30_21.ogg` | [sarcastic] おや、もう終わりですか？ | おや、もう終わりですか？ | Oya, mō owari desu ka? | Ora, já acabou? | D/F | 1.4 s (real 2.12) | deboche frio, pausa curta antes da pergunta |
| `reigi_m30_23.ogg` | [sighs] しまった…やってしまいました。 | しまった…やってしまいました。 | Shimatta… yatte shimaimashita. | Droga... errei. | R | 1.8 s (real 2.98) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_m30_24.ogg` | [coldly] 覚えておいてくださいね。 | 覚えておいてくださいね。 | Oboete oite kudasai ne. | Guarde bem isso. | G | 1.4 s (real 1.48) | grito curto e rasgado, ataque forte na 1a sílaba, sem respirar antes |
| `reigi_m30_25.ogg` | [frustrated] くっ…やられましたね。 | くっ…やられましたね。 | Ku'… yararemashita ne. | Droga... me pegou. | R/G | 1.4 s (real 2.23) | frustração rápida, entre os dentes |
| `reigi_m30_26.ogg` | [sighs] 見事です…今度は負けを認めます。 | 見事です…今度は負けを認めます。 | Migoto desu… kondo wa make o mitomemasu. | Admirável... dessa vez eu perdi. | R | 2.5 s (real 3.12) | respeito ou derrota, suspiro, mais baixo e mais lento |
| `reigi_m30_27.ogg` | [politely] 少し通していただけますか、急いでいるので。 | 少し通していただけますか、急いでいるので。 | Sukoshi tōshite itadakemasu ka, isoide iru node. | Poderia me deixar passar? Estou com pressa. | E | 2.5 s (real 2.85) | educado na superfície, ironia no sorriso, ritmo calmo |
| `reigi_m30_28.ogg` | [coldly] 道を空けなさい。デコトラの魂、お見せします。 | 道を空けなさい。デコトラの魂、お見せします。 | Michi o akenasai. Dekotora no tamashii, omise shimasu. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s (real 3.34) | empolgado, grito de guerra curto, cheio de energia |
| `reigi_m30_29.ogg` | [sarcastic] 怖いんですか？ | 怖いんですか？ | Kowai n desu ka? | Está com medo? | D | 1.0 s (real 1.30) | deboche, risada no começo ou no fim, entonação cantada |
| `reigi_m30_30.ogg` | [politely] ありがとうございます、助かりました。 | ありがとうございます、助かりました。 | Arigatō gozaimasu, tasukarimashita. | Muito obrigado, ajudou. | C | 2.0 s (real 2.10) | confiante e firme, sorriso na voz, volume médio |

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

- **Timbre:** Vilão SOMBRIO: voz forte e pesada (biblioteca, T-295), fala LENTA e arrogante, ameaça sem gritar.
- **Origem:** Voice Library (T-295): voz TlxVR97quVHvTxE8Qkcm da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice boss_m50` (modelo eleven_v4).
- **Direção geral:** vilão sombrio: grave, lento e arrogante (ore/kisama, sem keigo), ameaça sem gritar, risada curta de desprezo. Provocação padrão do botão: fala 29.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `boss_m50_01.ogg` | [menacingly] どけ、雑魚が。 | どけ、雑魚が。 | Doke, zako ga. | Sai, verme. | G | 1.2 s (real 1.69) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_03.ogg` | [menacingly] 死にたいのか、貴様。 | 死にたいのか、貴様。 | Shinitai no ka, kisama. | Quer morrer, é? | G/F | 1.6 s (real 2.19) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_04.ogg` | [arrogantly] 通らせてもらうぞ。 | 通らせてもらうぞ。 | Tōrasete morau zo. | Vou passar. | E | 1.4 s (real 1.47) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_05.ogg` | [arrogantly] 前を空けろ。二度は言わん。 | 前を空けろ。二度は言わん。 | Mae o akero. Nido wa iwan. | Abra a frente. Não vou repetir. | E | 2.2 s (real 2.19) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_09.ogg` | [coldly] 消え失せろ。 | 消え失せろ。 | Kieusero. | Desapareça. | G | 1.0 s (real 1.10) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_10.ogg` | [menacingly] 失せろ。 | 失せろ。 | Usero. | Some daqui. | G/F | 0.8 s (real 0.94) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_11.ogg` | [menacingly] 邪魔をするなら、潰すまでだ。 | 邪魔をするなら、潰すまでだ。 | Jama o suru nara, tsubusu made da. | Se atrapalhar, eu esmago. | F | 2.0 s (real 2.67) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_12.ogg` | [arrogantly] 遅い…遅すぎる。 | 遅い…遅すぎる。 | Osoi… ososugiru. | Lento... lento demais. | D/G | 1.6 s (real 2.06) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_14.ogg` | [coldly] 俺にぶつけたな…後悔させてやる。 | 俺にぶつけたな…後悔させてやる。 | Ore ni butsuketa na… kōkai sasete yaru. | Bateu em mim... vai se arrepender. | G | 2.3 s (real 2.65) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_15.ogg` | [arrogantly] いいだろう、かかってこい。 | いいだろう、かかってこい。 | Ii darō, kakatte koi. | Muito bem, venha. | C | 1.6 s (real 1.75) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_16.ogg` | [laughs] [mockingly] ふははは、無様だな。 | ふははは、無様だな。 | Fuhahaha, buzama da na. | Hahaha, patético. | D | 1.8 s (real 2.60) | no jeito da voz (vilão sombrio): [laughs] [mockingly] |
| `boss_m50_17.ogg` | [arrogantly] ふっ…先に行かせてもらう。 | ふっ…先に行かせてもらう。 | Fu'… saki ni ikasete morau. | Hmph... vou na frente. | C | 1.9 s (real 1.97) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_18.ogg` | [menacingly] 遅すぎて、話にもならんな。 | 遅すぎて、話にもならんな。 | Ososugite, hanashi ni mo naran na. | Tão lento que nem dá conversa. | F | 2.0 s (real 2.81) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_19.ogg` | [coldly] この道は俺のものだ。邪魔をするな。 | この道は俺のものだ。邪魔をするな。 | Kono michi wa ore no mono da. Jama o suru na. | Esta estrada é minha. Não atrapalhe. | G | 2.5 s (real 2.54) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_20.ogg` | [menacingly] さあ、始めようか。 | さあ、始めようか。 | Saa, hajimeyō ka. | Vamos começar. | G/C | 1.3 s (real 2.19) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_21.ogg` | [arrogantly] もう終わりか？つまらん。 | もう終わりか？つまらん。 | Mō owari ka? Tsumaran. | Já acabou? Que tédio. | D/F | 1.8 s (real 2.19) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_23.ogg` | [coldly] ちっ…しくじったか。 | ちっ…しくじったか。 | Chi'… shikujitta ka. | Tsc... errei. | R | 1.6 s (real 1.87) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_24.ogg` | [coldly] 覚えておけ。 | 覚えておけ。 | Oboete oke. | Guarde bem isso. | G | 1.0 s (real 1.00) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_25.ogg` | [coldly] くっ…やるではないか。 | くっ…やるではないか。 | Ku'… yaru dewa nai ka. | Hm... nada mal. | R/G | 1.6 s (real 1.90) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_26.ogg` | [coldly] 見事だ…今回は負けを認めてやろう。 | 見事だ…今回は負けを認めてやろう。 | Migoto da… konkai wa make o mitomete yarō. | Admirável... dessa vez admito a derrota. | R | 2.5 s (real 2.94) | no jeito da voz (vilão sombrio): [coldly] |
| `boss_m50_27.ogg` | [arrogantly] 道を空けろ。急いでいる。 | 道を空けろ。急いでいる。 | Michi o akero. Isoide iru. | Abra caminho. Tenho pressa. | E | 1.8 s (real 1.97) | no jeito da voz (vilão sombrio): [arrogantly] |
| `boss_m50_28.ogg` | [menacingly] 道を空けろ。デコトラの真の力を見せてやる。 | 道を空けろ。デコトラの真の力を見せてやる。 | Michi o akero. Dekotora no shin no chikara o misete yaru. | Abra caminho. Vou mostrar o verdadeiro poder do Dekotora. | G/C | 2.5 s (real 2.90) | no jeito da voz (vilão sombrio): [menacingly] |
| `boss_m50_29.ogg` | [mockingly] 怖いか？ | 怖いか？ | Kowai ka? | Tá com medo? | D | 0.9 s (real 1.30) | no jeito da voz (vilão sombrio): [mockingly] |
| `boss_m50_30.ogg` | [coldly] 礼を言う。助かった。 | 礼を言う。助かった。 | Rei o iu. Tasukatta. | Agradeço. Ajudou. | C | 1.5 s (real 1.85) | no jeito da voz (vilão sombrio): [coldly] |

## `cool_f30` — veterano, mulher, 30 anos (LEVA 3, T-292: só amostras)

- **Timbre:** Mulher de 30 anos CALMA, serena e fria: voz baixa, séria e contida (biblioteca, T-295), pouca emoção.
- **Origem:** Voice Library (T-295): voz ioLsi3BGjCKHDhF2fNod da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice cool_f30` (modelo eleven_v4).
- **Direção geral:** serena e fria: calma, séria, fala baixa e por igual, pouca emoção. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `cool_f30_01.ogg` | [coldly] どいて。 | どいて。 | Doite. | Sai. | G | 0.7 s (real 0.74) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_02.ogg` | [coldly] 邪魔よ。どいて。 | 邪魔よ。どいて。 | Jama yo. Doite. | Atrapalha. Sai. | G | 1.3 s (real 1.55) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_04.ogg` | [calmly] 通るわ。 | 通るわ。 | Tōru wa. | Vou passar. | E | 0.9 s (real 0.87) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_05.ogg` | [calmly] 前を空けて。 | 前を空けて。 | Mae o akete. | Abra a frente. | E | 1.0 s (real 1.34) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_06.ogg` | [coldly] 邪魔ね。 | 邪魔ね。 | Jama ne. | Você atrapalha. | G | 0.8 s (real 1.05) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_07.ogg` | [coldly] ふざけないで。 | ふざけないで。 | Fuzakenaide. | Não brinque comigo. | G | 1.0 s (real 1.13) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_10.ogg` | [coldly] 消えて。 | 消えて。 | Kiete. | Suma. | G/F | 0.7 s (real 1.09) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_11.ogg` | [coldly] 邪魔をするなら、容赦しないわ。 | 邪魔をするなら、容赦しないわ。 | Jama o suru nara, yōsha shinai wa. | Se atrapalhar, não terei piedade. | F | 2.0 s (real 2.52) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_12.ogg` | [calmly] 遅いわね。 | 遅いわね。 | Osoi wa ne. | Que lento. | D/G | 0.9 s (real 1.51) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_14.ogg` | [coldly] ぶつけたわね。…後悔するわよ。 | ぶつけたわね。…後悔するわよ。 | Butsuketa wa ne. …Kōkai suru wa yo. | Bateu em mim... vai se arrepender. | G | 2.2 s (real 2.96) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_15.ogg` | [calmly] いいわ。来なさい。 | いいわ。来なさい。 | Ii wa. Kinasai. | Tudo bem. Venha. | C | 1.3 s (real 1.51) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_17.ogg` | [calmly] 先に行くわ。 | 先に行くわ。 | Saki ni iku wa. | Vou na frente. | C | 1.0 s (real 1.24) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_18.ogg` | [coldly] 話にならないわね。 | 話にならないわね。 | Hanashi ni naranai wa ne. | Nem dá conversa. | F | 1.4 s (real 2.00) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_19.ogg` | [coldly] ここは私の道。下がりなさい。 | ここは私の道。下がりなさい。 | Koko wa watashi no michi. Sagarinasai. | Esta estrada é minha. Para trás. | G | 2.0 s (real 2.65) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_20.ogg` | [calmly] 始めましょう。 | 始めましょう。 | Hajimemashō. | Vamos começar. | G/C | 1.0 s (real 1.15) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_21.ogg` | [coldly] もう終わり？ | もう終わり？ | Mō owari? | Já acabou? | D/F | 0.9 s (real 1.36) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_22.ogg` | [coldly] 待ちなさい。 | 待ちなさい。 | Machinasai. | Espere. | G | 0.9 s (real 0.96) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_23.ogg` | [quietly] …しくじったわ。 | …しくじったわ。 | …Shikujitta wa. | Falhei... | R | 1.1 s (real 1.50) | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_24.ogg` | [coldly] この借りは返すわ。 | この借りは返すわ。 | Kono kari wa kaesu wa. | Vou cobrar essa. | G | 1.3 s (real 1.68) | no jeito da voz (serena e fria): [coldly] |
| `cool_f30_25.ogg` | [quietly] …抜かれたわね。 | …抜かれたわね。 | …Nukareta wa ne. | Me passou... | R/G | 1.1 s (real 1.51) | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_26.ogg` | [quietly] 見事ね。今回は私の負けよ。 | 見事ね。今回は私の負けよ。 | Migoto ne. Konkai wa watashi no make yo. | Admirável. Dessa vez, perdi. | R | 2.2 s (real 3.44) | no jeito da voz (serena e fria): [quietly] |
| `cool_f30_27.ogg` | [calmly] 道を空けて。急いでいるの。 | 道を空けて。急いでいるの。 | Michi o akete. Isoide iru no. | Abra caminho. Estou com pressa. | E | 1.8 s (real 2.59) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_28.ogg` | [calmly] 道を空けなさい。デコトラの魂、見せてあげる。 | 道を空けなさい。デコトラの魂、見せてあげる。 | Michi o akenasai. Dekotora no tamashii, misete ageru. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s (real 3.44) | no jeito da voz (serena e fria): [calmly] |
| `cool_f30_30.ogg` | [calmly] ありがとう。助かったわ。 | ありがとう。助かったわ。 | Arigatō. Tasukatta wa. | Obrigada. Ajudou. | C | 1.6 s (real 2.29) | no jeito da voz (serena e fria): [calmly] |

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

- **Timbre:** Mulher jovem TÍMIDA e gentil: voz suave e natural, não infantil (biblioteca, T-295), keigo com hesitação.
- **Origem:** Voice Library (T-295): voz K4K6BTclwhxowAzvqVs9 da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice gentle_f18` (modelo eleven_v4).
- **Direção geral:** tímida e gentil: keigo simples, voz baixa, hesita (gaguejo leve), nunca grita de verdade. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `gentle_f18_01.ogg` | [timidly] あの…どいてください… | あの…どいてください… | Ano… doite kudasai… | Hã... pode sair da frente...? | G | 1.6 s (real 2.34) | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_03.ogg` | [nervously] あ、危ないです…！ | あ、危ないです…！ | A, abunai desu…! | C-cuidado, é perigoso...! | G/F | 1.2 s (real 1.84) | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_04.ogg` | [shyly] す、すみません、通ります… | す、すみません、通ります… | Su, sumimasen, tōrimasu… | D-desculpe, vou passar... | E | 1.7 s (real 3.06) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_05.ogg` | [shyly] あの、前を空けてもらえますか…？ | あの、前を空けてもらえますか…？ | Ano, mae o akete moraemasu ka…? | Hã, pode abrir a frente...? | E | 2.0 s (real 2.88) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_09.ogg` | [timidly] も、もう…ひどいです！ | も、もう…ひどいです！ | Mo, mō… hidoi desu! | P-poxa... que maldade! | G | 1.4 s (real 2.61) | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_10.ogg` | [nervously] こ、来ないでください！ | こ、来ないでください！ | Ko, konaide kudasai! | N-não chega perto! | G/F | 1.3 s (real 1.64) | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_11.ogg` | [softly] じゃ、邪魔しないでください…本気、出しますから。 | じゃ、邪魔しないでください…本気、出しますから。 | Ja, jama shinaide kudasai… honki, dashimasu kara. | N-não atrapalhe... vou falar sério. | F | 2.5 s (real 3.54) | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_12.ogg` | [softly] ちょっと…遅い、です。 | ちょっと…遅い、です。 | Chotto… osoi, desu. | Um pouco... lento. | D/G | 1.4 s (real 2.50) | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_14.ogg` | [timidly] ぶつかりましたよね…？お、お返しします！ | ぶつかりましたよね…？お、お返しします！ | Butsukarimashita yo ne…? O, okaeshi shimasu! | Bateu em mim, né...? V-vou devolver! | G | 2.4 s (real 3.44) | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_15.ogg` | [shyly] が、頑張ります…！ | が、頑張ります…！ | Ga, ganbarimasu…! | V-vou dar o meu melhor...! | C | 1.2 s (real 1.75) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_16.ogg` | [laughs] [softly] ふふ…ごめんなさい。 | ふふ…ごめんなさい。 | Fufu… gomen nasai. | Hehe... desculpa. | D | 1.4 s (real 2.36) | no jeito da voz (tímida e gentil): [laughs] [softly] |
| `gentle_f18_17.ogg` | [shyly] す、すみません、お先に…！ | す、すみません、お先に…！ | Su, sumimasen, osaki ni…! | D-desculpe, vou na frente...! | C | 1.6 s (real 2.92) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_18.ogg` | [softly] あの…ちょっと遅すぎます… | あの…ちょっと遅すぎます… | Ano… chotto ososugimasu… | Hã... lento demais... | F | 1.8 s (real 2.65) | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_19.ogg` | [timidly] こ、この道は…譲れません！ | こ、この道は…譲れません！ | Ko, kono michi wa… yuzuremasen! | E-esta estrada... eu não cedo! | G | 1.8 s (real 2.71) | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_20.ogg` | [nervously] よ、よろしくお願いします！ | よ、よろしくお願いします！ | Yo, yoroshiku onegai shimasu! | V-vamos lá, conto com você! | G/C | 1.6 s (real 2.42) | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_21.ogg` | [softly] あの…もう、終わりですか？ | あの…もう、終わりですか？ | Ano… mō, owari desu ka? | Hã... já acabou? | D/F | 1.6 s (real 2.84) | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_23.ogg` | [sadly] ど、どうしよう…やっちゃいました… | ど、どうしよう…やっちゃいました… | Do, dō shiyō… yacchaimashita… | E-e agora... errei... | R | 2.0 s (real 3.19) | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_24.ogg` | [timidly] つ、次は負けませんから…！ | つ、次は負けませんから…！ | Tsu, tsugi wa makemasen kara…! | N-na próxima eu não perco...! | G | 1.6 s (real 2.42) | no jeito da voz (tímida e gentil): [timidly] |
| `gentle_f18_25.ogg` | [sadly] あっ…抜かれちゃいました… | あっ…抜かれちゃいました… | A'… nukarechaimashita… | Ah... me passaram... | R/G | 1.6 s (real 2.69) | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_26.ogg` | [sadly] すごいです…今回は、私の負けです。 | すごいです…今回は、私の負けです。 | Sugoi desu… konkai wa, watashi no make desu. | Incrível... dessa vez eu perdi. | R | 2.3 s (real 3.36) | no jeito da voz (tímida e gentil): [sadly] |
| `gentle_f18_27.ogg` | [shyly] あの、通していただけますか…？急いでいて… | あの、通していただけますか…？急いでいて… | Ano, tōshite itadakemasu ka…? Isoide ite… | Hã, poderia me deixar passar...? Estou com pressa... | E | 2.5 s (real 3.38) | no jeito da voz (tímida e gentil): [shyly] |
| `gentle_f18_28.ogg` | [nervously] 道を空けてください…！デコトラの魂、見せます！ | 道を空けてください…！デコトラの魂、見せます！ | Michi o akete kudasai…! Dekotora no tamashii, misemasu! | Abram caminho...! Vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.50) | no jeito da voz (tímida e gentil): [nervously] |
| `gentle_f18_29.ogg` | [softly] こ、怖いんですか…？ | こ、怖いんですか…？ | Ko, kowai n desu ka…? | E-está com medo...? | D | 1.2 s (real 1.83) | no jeito da voz (tímida e gentil): [softly] |
| `gentle_f18_30.ogg` | [shyly] あ、ありがとうございます…！助かりました。 | あ、ありがとうございます…！助かりました。 | A, arigatō gozaimasu…! Tasukarimashita. | O-obrigada...! Ajudou. | C | 2.2 s (real 3.17) | no jeito da voz (tímida e gentil): [shyly] |

## `leader_m35` — veterano, homem, 35 anos (LEVA 3, T-292: só amostras)

- **Timbre:** LÍDER calmo e frio: voz grave e baixa (biblioteca, T-295), monótono, frases curtas, nunca levanta a voz.
- **Origem:** Voice Library (T-295): voz KJje3wzepLiSIQjVGCB6 da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice leader_m35` (modelo eleven_v4).
- **Direção geral:** líder frio: monótono, frases curtas, autoridade, nunca grita. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `leader_m35_01.ogg` | [coldly] どけ。 | どけ。 | Doke. | Sai. | G | 0.7 s (real 0.71) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_02.ogg` | [coldly] 邪魔だ。どけ。 | 邪魔だ。どけ。 | Jama da. Doke. | Atrapalha. Sai. | G | 1.3 s (real 1.37) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_04.ogg` | [calmly] 通るぞ。 | 通るぞ。 | Tōru zo. | Vou passar. | E | 0.9 s (real 0.82) | no jeito da voz (líder frio): [calmly] |
| `leader_m35_05.ogg` | [calmly] 前を空けろ。 | 前を空けろ。 | Mae o akero. | Abra a frente. | E | 1.1 s (real 1.09) | no jeito da voz (líder frio): [calmly] |
| `leader_m35_06.ogg` | [coldly] 邪魔だ。 | 邪魔だ。 | Jama da. | Você atrapalha. | G | 0.8 s (real 0.92) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_07.ogg` | [coldly] ふざけるな。 | ふざけるな。 | Fuzakeru na. | Não brinque comigo. | G | 1.0 s (real 1.01) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_10.ogg` | [coldly] 消えろ。 | 消えろ。 | Kiero. | Suma. | G/F | 0.7 s (real 0.81) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_11.ogg` | [coldly] 邪魔をするなら、排除する。 | 邪魔をするなら、排除する。 | Jama o suru nara, haijo suru. | Se atrapalhar, eu tiro você do caminho. | F | 1.9 s (real 2.13) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_12.ogg` | [coldly] 遅いな。 | 遅いな。 | Osoi na. | Lento. | D/G | 0.8 s (real 1.12) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_14.ogg` | [coldly] ぶつけたか。…なら、容赦はしない。 | ぶつけたか。…なら、容赦はしない。 | Butsuketa ka. …Nara, yōsha wa shinai. | Bateu? Então, sem piedade. | G | 2.3 s (real 2.79) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_15.ogg` | [calmly] いいだろう。来い。 | いいだろう。来い。 | Ii darō. Koi. | Muito bem. Venha. | C | 1.3 s (real 1.14) | no jeito da voz (líder frio): [calmly] |
| `leader_m35_17.ogg` | [calmly] 先に行く。 | 先に行く。 | Saki ni iku. | Vou na frente. | C | 0.9 s (real 1.17) | no jeito da voz (líder frio): [calmly] |
| `leader_m35_18.ogg` | [coldly] 話にならないな。 | 話にならないな。 | Hanashi ni naranai na. | Nem dá conversa. | F | 1.3 s (real 1.71) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_19.ogg` | [coldly] ここは俺の道だ。下がれ。 | ここは俺の道だ。下がれ。 | Koko wa ore no michi da. Sagare. | Esta estrada é minha. Para trás. | G | 2.0 s (real 2.04) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_20.ogg` | [firmly] 始めるぞ。 | 始めるぞ。 | Hajimeru zo. | Vamos começar. | G/C | 0.9 s (real 0.79) | no jeito da voz (líder frio): [firmly] |
| `leader_m35_21.ogg` | [coldly] もう終わりか。 | もう終わりか。 | Mō owari ka. | Já acabou. | D/F | 1.0 s (real 1.30) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_22.ogg` | [coldly] 待て。 | 待て。 | Mate. | Espere. | G | 0.6 s (real 0.63) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_23.ogg` | [quietly] …しくじったか。 | …しくじったか。 | …Shikujitta ka. | Falhei... | R | 1.2 s (real 1.44) | no jeito da voz (líder frio): [quietly] |
| `leader_m35_24.ogg` | [coldly] この借りは返す。 | この借りは返す。 | Kono kari wa kaesu. | Vou cobrar essa. | G | 1.3 s (real 1.36) | no jeito da voz (líder frio): [coldly] |
| `leader_m35_25.ogg` | [quietly] …抜かれたか。 | …抜かれたか。 | …Nukareta ka. | Me passou... | R/G | 1.1 s (real 1.37) | no jeito da voz (líder frio): [quietly] |
| `leader_m35_26.ogg` | [quietly] 見事だ。今回は、俺の負けだ。 | 見事だ。今回は、俺の負けだ。 | Migoto da. Konkai wa, ore no make da. | Admirável. Dessa vez, perdi. | R | 2.3 s (real 2.98) | no jeito da voz (líder frio): [quietly] |
| `leader_m35_27.ogg` | [calmly] 道を空けろ。急いでいる。 | 道を空けろ。急いでいる。 | Michi o akero. Isoide iru. | Abra caminho. Tenho pressa. | E | 1.8 s (real 1.91) | no jeito da voz (líder frio): [calmly] |
| `leader_m35_28.ogg` | [firmly] 道を空けろ。デコトラの魂、見せてやる。 | 道を空けろ。デコトラの魂、見せてやる。 | Michi o akero. Dekotora no tamashii, misete yaru. | Abra caminho. Vou mostrar a alma do Dekotora. | G/C | 2.5 s (real 3.10) | no jeito da voz (líder frio): [firmly] |
| `leader_m35_30.ogg` | [calmly] 感謝する。 | 感謝する。 | Kansha suru. | Agradeço. | C | 0.9 s (real 0.98) | no jeito da voz (líder frio): [calmly] |

## `rookie_m18` — yankii, homem, 18 anos (LEVA 3, T-292: só amostras)

- **Timbre:** NOVATO: rapaz jovem de voz clara (biblioteca, T-295), fala de calouro ('-ssu', 'senpai'), grita com garra, teimoso.
- **Origem:** Voice Library (T-295): voz F8ocrZHRdjmRh0HR6mJL da biblioteca do ElevenLabs (pessoa real, uso licenciado; ver docs/AUDIO_FONTES.md). Gerar com `python tools/gen_voices.py --voice rookie_m18` (modelo eleven_v4).
- **Direção geral:** novato teimoso: grita com garra e energia, determinado, menos vulgar que o yankii. Provocação padrão do botão: fala 15.

| Arquivo | Texto para colar (v3) | Japonês | Romaji | Legenda | Tom | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `rookie_m18_01.ogg` | [shouting] どけどけーっ！ | どけどけーっ！ | Dokedoke! | Sai, sai da frente! | G | 1.0 s (real 1.44) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_02.ogg` | [shouting] 邪魔っす、どいてくださいっす！ | 邪魔っす、どいてくださいっす！ | Jama ssu, doite kudasai ssu! | Atrapalha, sai da frente! | G | 1.6 s (real 2.15) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_03.ogg` | [angry] 危ねえっすよ、死にてえんすか！ | 危ねえっすよ、死にてえんすか！ | Abunee ssu yo, shinitee n su ka! | Perigoso! Quer morrer?! | G/F | 1.9 s (real 2.19) | no jeito da voz (novato teimoso): [angry] |
| `rookie_m18_06.ogg` | [shouting] 邪魔っすよ！ | 邪魔っすよ！ | Jama ssu yo! | Tá atrapalhando! | G | 0.9 s (real 1.08) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_07.ogg` | [shouting] ふざけんなっす！ | ふざけんなっす！ | Fuzaken na ssu! | Tá de brincadeira?! | G | 1.0 s (real 1.28) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_08.ogg` | [shouting] 危ねえっす、バカ野郎！ | 危ねえっす、バカ野郎！ | Abunee ssu, bakayarō! | Perigoso, seu idiota! | G | 1.4 s (real 1.80) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_09.ogg` | [shouting] くたばれーっ！ | くたばれーっ！ | Kutabare! | Vai à m***! | G | 1.0 s (real 1.14) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_10.ogg` | [angry] どけって言ってるっす！ | どけって言ってるっす！ | Doke tte itteru ssu! | Eu falei pra sair! | G/F | 1.4 s (real 1.56) | no jeito da voz (novato teimoso): [angry] |
| `rookie_m18_11.ogg` | [determined] 邪魔するなら、ぶっ飛ばすっすよ！ | 邪魔するなら、ぶっ飛ばすっすよ！ | Jama suru nara, buttobasu ssu yo! | Se atrapalhar, eu te arrebento! | F | 1.9 s (real 2.17) | no jeito da voz (novato teimoso): [determined] |
| `rookie_m18_12.ogg` | [mockingly] おっせえっす！ | おっせえっす！ | Ossee ssu! | Lento demais! | D/G | 0.9 s (real 1.33) | no jeito da voz (novato teimoso): [mockingly] |
| `rookie_m18_13.ogg` | [shouting] どこ見て走ってんすか！ | どこ見て走ってんすか！ | Doko mite hashitten su ka! | Onde cê tá olhando?! | G | 1.5 s (real 1.63) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_14.ogg` | [shouting] やりやがったな！倍返しっす！ | やりやがったな！倍返しっす！ | Yariyagatta na! Baigaeshi ssu! | Fez isso? Vou devolver em dobro! | G | 2.0 s (real 2.21) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_15.ogg` | [excited] 上等っす、かかってこいっす！ | 上等っす、かかってこいっす！ | Jōtō ssu, kakatte koi ssu! | Beleza, pode vir! | C | 1.6 s (real 2.21) | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_16.ogg` | [laughs] [mockingly] へへっ、ざまあみろっす！ | へへっ、ざまあみろっす！ | Hehe', zamā miro ssu! | Hehe, bem feito! | D | 1.5 s (real 2.23) | no jeito da voz (novato teimoso): [laughs] [mockingly] |
| `rookie_m18_17.ogg` | [excited] すんません先輩、お先っす！ | すんません先輩、お先っす！ | Sunmasen senpai, osaki ssu! | Foi mal, veterano, vou na frente! | C | 2.1 s (real 2.11) | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_19.ogg` | [shouting] この道は譲らねえっす！ | この道は譲らねえっす！ | Kono michi wa yuzuranee ssu! | Essa estrada eu não cedo! | G | 1.6 s (real 1.70) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_20.ogg` | [excited] よっしゃあ、勝負っす！ | よっしゃあ、勝負っす！ | Yosshaa, shōbu ssu! | Bora, vamos nessa! | G/C | 1.3 s (real 1.90) | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_22.ogg` | [shouting] 待ってくださいよ、先輩！ | 待ってくださいよ、先輩！ | Matte kudasai yo, senpai! | Espera aí, veterano! | G | 1.4 s (real 1.93) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_23.ogg` | [frustrated] しまった…けど、まだまだっす！ | しまった…けど、まだまだっす！ | Shimatta… kedo, mada mada ssu! | Droga... mas ainda não acabou! | R | 2.0 s (real 2.60) | no jeito da voz (novato teimoso): [frustrated] |
| `rookie_m18_24.ogg` | [shouting] 次は絶対負けねえっす！ | 次は絶対負けねえっす！ | Tsugi wa zettai makenee ssu! | Na próxima eu não perco! | G | 1.7 s (real 1.87) | no jeito da voz (novato teimoso): [shouting] |
| `rookie_m18_25.ogg` | [frustrated] くそっ、抜かれたっす！ | くそっ、抜かれたっす！ | Kuso', nukareta ssu! | Droga, me passou! | R/G | 1.2 s (real 1.78) | no jeito da voz (novato teimoso): [frustrated] |
| `rookie_m18_27.ogg` | [impatiently] ちょっと通してくださいっす、急いでるんで！ | ちょっと通してくださいっす、急いでるんで！ | Chotto tōshite kudasai ssu, isoideru n de! | Deixa passar, tô com pressa! | E | 2.3 s (real 2.48) | no jeito da voz (novato teimoso): [impatiently] |
| `rookie_m18_28.ogg` | [excited] 道を空けろ！デコトラ魂、見せてやるっす！ | 道を空けろ！デコトラ魂、見せてやるっす！ | Michi o akero! Dekotora damashii, misete yaru ssu! | Abre caminho! Vou mostrar a alma do Dekotora! | G/C | 2.5 s (real 3.13) | no jeito da voz (novato teimoso): [excited] |
| `rookie_m18_30.ogg` | [excited] あざっす！マジ助かったっす！ | あざっす！マジ助かったっす！ | Azassu! Maji tasukatta ssu! | Valeu demais! Ajudou muito! | C | 2.4 s (real 2.42) | no jeito da voz (novato teimoso): [excited] |

## Banco de falas (30)

Tons: G grito, F frio, E educado irônico, D deboche, R respeito/derrota, C confiante. *Forte* = some com a opção "Falas fortes" desligada.
Texto feminino = registro de mulher durona (atashi, imperativo -na, finais wa/yo); a voz educada fala tudo em keigo.

| # | Japonês (masc.) | Japonês (fem.) | Português | Tom | Forte | Gatilhos | Quando toca |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | どけっ！ (Doke!) | どきな！ (Dokina!) | Sai da frente! | G | sim | behind_close, boost, chase_start | está logo atrás de alguém e quer passar |
| 02 | 邪魔だ、どけよ！ (Jama da, doke yo!) | 邪魔よ、どきな！ (Jama yo, dokina!) | Tá atrapalhando, sai! | G | sim | behind_close, blocked_traffic | bloqueado por carro/caminhão |
| 03 | 死にてえのか、てめえ！ (Shinitee no ka, temee!) | 死にたいのかい、あんた！ (Shinitai no kai, anta!) | Tá querendo morrer, seu...! | G/F | sim | cut_suffered, crash_suffered | levou fechada ou batida |
| 04 | すみません、通ります。 (Sumimasen, tōrimasu.) | = | Com licença, vou passar. | E | não | behind_close, chase_start | antes de ultrapassar |
| 05 | 前、空けてくれません？ (Mae, akete kuremasen?) | = | Pode abrir a frente? | E | não | behind_close | atrás de alguém na mesma faixa |
| 06 | 邪魔なんだよ！ (Jama nan da yo!) | 邪魔なのよ！ (Jama na no yo!) | Você está me atrapalhando! | G | sim | blocked_traffic, cut_suffered, front_braking | rival na frente freando |
| 07 | ふざけんな！ (Fuzaken'na!) | ふざけんじゃないよ！ (Fuzaken ja nai yo!) | Tá de brincadeira?! | G | sim | crash_suffered, crash_side, traffic_hit, heavy_damage, provoked, horn_annoyed | depois de uma batida |
| 08 | 危ねえだろ、バカ野郎！ (Abunee daro, bakayarō!) | 危ないじゃない、バカ！ (Abunai ja nai, baka!) | Perigoso, seu idiota! | G | sim | cut_suffered, crash_side, rival_close_pass | troca de faixa fechando o rival |
| 09 | くたばれ！ (Kutabare!) | くたばりな！ (Kutabarina!) | Vai à m***! | G | sim | crash_suffered, overtaken | raiva máxima (batida forte, perde posição) |
| 10 | 失せろ！ (Usero!) | 失せな！ (Usena!) | Some daqui! | G/F | sim | behind_close, lead_pressured, pressing, boost, provoked, door_closed, vanish_mirror, horn_annoyed | pressão forte atrás |
| 11 | 邪魔するなら潰すぞ！ (Jama suru nara tsubusu zo!) | 邪魔するなら潰すわよ！ (Jama suru nara tsubusu wa yo!) | Se atrapalhar, eu esmago! | F | sim | lead_pressured, pressing, recovered_contact, door_closed | ameaça antes de bater |
| 12 | 遅えんだよ！ (Osoin da yo!) | 遅いのよ！ (Osoi no yo!) | Você é lento! | D/G | sim | crash_given, overtake, lead_comfortable, target_slow, retake, shove_given, risk_taken, punish_error, horn_ignored | ultrapassa devagar |
| 13 | どこ見て運転してんだ！ (Doko mite unten shitenda!) | どこ見て運転してんのよ！ (Doko mite unten shiten no yo!) | Onde cê tá olhando?! | G | sim | crash_side, traffic_hit | bateu de lado |
| 14 | ぶつけやがったな、やってやる！ (Butsukeyagatta na, yatte yaru!) | ぶつけたわね、やってやろうじゃない！ (Butsuketa wa ne, yatte yarō ja nai!) | Bateu em mim? É guerra! | G | sim | crash_suffered, crash_side, provoked | revida |
| 15 | 上等だ、かかってこい！ (Jōtō da, kakatte koi!) | 上等よ、かかってきな！ (Jōtō yo, kakatte kina!) | Beleza, vem! | C | não | crash_given, pressing, duel_start, provoked, rival_close_pass, rival_combo, recovered_contact, door_closed, vanish_mirror, shove_given, adapt_noticed, adapt_left, adapt_right, phase_two, horn_annoyed | aceita o desafio |
| 16 | ははは、ざまあみろ！ (Hahaha, zamā miro!) | あはは、ざまあみろ！ (Ahaha, zamā miro!) | Haha, bem feito! | D | sim | crash_given, rival_crash, win, rival_scrape, shove_given | rival bate/derrapa |
| 17 | 悪いな、先に行かせてもらうぜ。 (Warui na, saki ni ikasete morau ze.) | 悪いわね、先に行かせてもらうわ。 (Warui wa ne, saki ni ikasete morau wa.) | Foi mal, vou na frente. | C | não | overtake, retake, risk_taken, punish_error, horn_ignored | ultrapassa |
| 18 | 遅すぎて話にならねえな。 (Ososugite hanashi ni naranee na.) | 遅すぎて話にならないわね。 (Ososugite hanashi ni naranai wa ne.) | Tão lento que nem dá conversa. | F | sim | lead_comfortable, win, horn_ignored | lidera folgado |
| 19 | 俺の道だ、邪魔すんな！ (Ore no michi da, jama sun'na!) | あたしの道だ、邪魔すんな！ (Atashi no michi da, jama sun'na!) | A estrada é minha! | G | sim | lead_pressured, retake, door_closed | na liderança, pressionado |
| 20 | 勝負だ！ (Shōbu da!) | 勝負よ！ (Shōbu yo!) | Vamos nessa! | G/C | não | duel_start, phase_two | início do duelo |
| 21 | おい、もう終わりか？ (Oi, mō owari ka?) | あら、もうおしまい？ (Ara, mō oshimai?) | Já acabou? | D/F | sim | front_braking, rival_crash, target_slow, provoked, rival_scrape, punish_error, adapt_noticed, adapt_left, adapt_right, horn_ignored | o outro perde velocidade |
| 22 | 待て、この野郎！ (Mate, kono yarō!) | 待ちな、この野郎！ (Machina, kono yarō!) | Espera, seu...! | G | sim | behind_close, overtaken, rival_close_pass, rival_combo, chase_start, vanish_mirror | perseguindo |
| 23 | しまった、やっちまった… (Shimatta, yacchimatta…) | しまった、やっちゃった… (Shimatta, yacchatta…) | Droga, me ferrei… | R | não | traffic_hit, heavy_damage | levou dano grave |
| 24 | 覚えてろよ！ (Oboetero yo!) | 覚えてなさいよ！ (Oboetenasai yo!) | Vou me lembrar disso! | G | sim | lose | perdeu a corrida |
| 25 | くそっ、やられた！ (Kuso, yarareta!) | くっ、やられた！ (Ku', yarareta!) | Droga, me pegou! | R/G | não | overtaken, lose | foi ultrapassado |
| 26 | 見事だ…今度は負けを認める。 (Migoto da… kondo wa make o mitomeru.) | 見事ね…今度は負けを認めるわ。 (Migoto ne… kondo wa make o mitomeru wa.) | Admirável... dessa vez eu perdi. | R | não | lose | derrota digna |
| 27 | ちょっと通してくれ、急いでるんだ。 (Chotto tōshite kure, isoide'run da.) | ちょっと通して、急いでるの。 (Chotto tōshite, isoideru no.) | Deixa passar, tô com pressa. | E | não | behind_close, blocked_traffic, chase_start | trânsito lento |
| 28 | 道を空けろ、デコトラ魂を見せてやる！ (Michi o akero, dekotora damashii o misete yaru!) | 道を空けな、デコトラ魂を見せてあげる！ (Michi o akena, dekotora damashii o misete ageru!) | Abre caminho, vou mostrar a alma do Dekotora! | G/C | não | boost, duel_start, win, rival_combo, risk_taken, phase_two | boost/nitro, intro |
| 29 | ビビってんのか？ (Bibitten no ka?) | ビビってんの？ (Bibitten no?) | Tá com medo? | D | sim | front_braking, crash_given, target_slow, provoked, recovered_contact, punish_error, adapt_noticed, adapt_left, adapt_right, horn_annoyed | o outro freia perto |
| 30 | ありがとよ、助かったぜ。 (Arigatō yo, tasukatta ze.) | ありがとね、助かったわ。 (Arigato ne, tasukatta wa.) | Valeu, ajudou. | C | não | given_way | o outro abre passagem |

Gatilhos (quando o rival fala): `behind_close` logo atrás na mesma faixa · `blocked_traffic` preso atrás de carro · `cut_suffered` levou fechada · `front_braking` o da frente freou forte · `crash_suffered` bateram na traseira dele · `crash_side` batida de lado · `crash_given` ele bateu de frente em alguém · `traffic_hit` bateu no trânsito · `heavy_damage` quebrou peça · `rival_crash` outro bateu perto · `overtake` ultrapassou · `overtaken` foi ultrapassado · `lead_pressured` lidera com alguém colado · `lead_comfortable` lidera folgado · `pressing` lado a lado · `target_slow` o outro perdeu velocidade · `given_way` o jogador abriu passagem · `boost` Passing · `duel_start` início do duelo · `win`/`lose` fim · `provoked` revide ao botão de voz do jogador.

## As 7 vozes dos chefes e as falas novas (T-394)

Cada chefe tem **uma voz exclusiva**: a voz que o Marco criou no ElevenLabs (o mp3 de amostra está na pasta do personagem). As falas abaixo são **novas e só dele** (japonês, com romaji e legenda), escritas pela personalidade da pasta, pelo enredo da Campanha e pelos temas das músicas. Todo japonês está **pendente de revisão de nativo** (`docs/REVISAO_JAPONES.md`, seção 4). Planilha: `docs/audio_falas_chefes_t394.csv` (id, voz, texto, gatilho, arquivo).

### Como gravar e colocar no jogo (o Marco)

1. No ElevenLabs, escolha a voz do chefe pelo **nome exato** (coluna da tabela abaixo) e o modelo **Eleven v3**. Cole o **Texto para colar** de cada fala (a marcação entre colchetes é a interpretação; em modelo sem marcação cole só o japonês). Gere 2–3 vezes e fique com a melhor (0,6 a 2,5 s).
2. Baixe o mp3 e salve com o **nome do arquivo** da tabela na pasta `voz/` do personagem: `docs/Personagens/<Nome - Apelido>/voz/<id>.mp3` (ex.: `docs/Personagens/Takeshi Mori - Gordinho/voz/intro_1.mp3`). Pode ter texto depois de um espaço: `intro_1 entrada.mp3`.
3. Na raiz do projeto: `python -I tools/importar_vozes_personagem.py` (só mostra) e depois `python -I tools/importar_vozes_personagem.py --aplicar` (converte, grava as durações e marca a voz como pronta). Detalhes: `docs/VOZES_POR_PERSONAGEM.md`.
4. Sem o arquivo nada quebra: a legenda aparece e não toca som (o editor mostra "sem áudio ainda" em cinza).

Quando cada fala toca: **entrada** = abertura do duelo no 1º encontro; **revanche** = abertura do 2º encontro (fases 6 a 10, caminhão nível 2); **último chefe** = abertura das fases 11 e 12 (Renji Kuroda e Daichi Shirogane, nível único); as outras tocam durante a corrida pelos gatilhos da coluna *Gatilho* (mesmos gatilhos do banco de 30 falas, ver "Banco de falas" acima). Na corrida o chefe fala **só as falas dele** (o perfil de 24 falas do banco fica de reserva).

### Quem é diferente de quem (as 7 vozes de chefe)

Medido nas amostras do ElevenLabs por `tools/analisar_amostras_vozes_t394.py` (Blender + numpy): **altura** = mediana da frequência da voz (Hz); **melodia** = quanto a voz sobe e desce (semitons entre os 10% mais graves e os 10% mais agudos); **ritmo** = picos de energia por segundo de fala (≈ sílabas/s). Tom grave/médio/agudo é relativo ao gênero. **Pós** = pós-processamento do jogo (altura × velocidade, no máximo ±10%). Idade = aparente (pelo nome da voz e pelo timbre).

| Voz | Chefe | Nome no ElevenLabs | Gênero | Idade | Tom | Ritmo | Energia | Altura (Hz) | Melodia (st) | Sílabas/s | Pós (altura × vel.) | Parecida no original | Parecida no jogo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `chefe_01` | Daigo Tanaka | `Homem_Jovem_adulto_ch1` | M | ~28 | agudo | rápido | alta | 193 | 13,3 | 7,42 | 0,96 × 1,00 | `chefe_04` | — |
| `chefe_02` | Reika Nakamura | `Mulher_jovem_animada` | F | ~22 | agudo | médio | alta | 292 | 9,1 | 6,94 | 1,00 × 1,00 | — | — |
| `chefe_03` | Takeshi Mori | `Homem_Adulto_gord` | M | ~45 | médio | médio | média | 130 | 11,5 | 6,95 | 1,03 × 0,98 | `chefe_07` | — |
| `chefe_04` | Ren Kurogane | `Homem_voz_energica_jovem` | M | ~20 | agudo | rápido | alta | 204 | 12,5 | 7,26 | 1,04 × 1,02 | `chefe_01` | — |
| `chefe_05` | Miyuki Kanzaki | `MUlher_voz_normal` | F | ~30 | médio | médio | média | 211 | 10,7 | 6,81 | 1,00 × 0,97 | — | — |
| `chefe_06` | Renji Kuroda | `Homem_Jovem_boa` | M | ~32 | grave | lento | baixa | 117 | 6,9 | 6,46 | 1,00 × 1,04 | — | — |
| `chefe_07` | Daichi Shirogane | `Homem_voz_forte_centrada` | M | ~50 | grave | lento | média | 127 | 13,7 | 6,54 | 0,95 × 0,93 | `chefe_03` | — |

Leitura: **Daigo e Ren** são as duas vozes mais parecidas no original (homens jovens, agudos, rápidos e cheios de melodia) e **Takeshi e Daichi** quase têm a mesma altura. O jogo separa os pares com o pós-processamento (Daigo 4% mais grave, Ren 4% mais agudo; Takeshi 3% mais agudo, Daichi 5% mais grave e 7% mais lento) e com a interpretação (Daigo grita em kansai-ben, Ren ri e canta; Takeshi é bonachão, Daichi quase sussurra). **Renji e Daichi** têm altura parecida, mas o Renji é quase monótono (melodia 6,9 st) e o Daichi desce fundo no fim das frases (13,7 st). Se o Marco preferir a voz sem ajuste, é só pôr `fx_pitch`/`fx_speed` = 1,0 na tabela de `tools/gen_vozes_chefes_t394.py` e rodar de novo.

### `chefe_01` — Daigo Tanaka (Primeiro Chefe) · voz `Homem_Jovem_adulto_ch1`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Daigo Tanaka.
- **Voz no ElevenLabs:** `Homem_Jovem_adulto_ch1` · amostra: `docs/Personagens/Daigo Tanaka - Primeiro Chefe/Homem_Jovem_adulto_ch1.mp3`.
- **Descrição curta:** Homem jovem-adulto, voz alta e clara, rápida e cheia de energia, melodia larga (grita e ri do peito).
- **Faixa:** idade aparente ~28 · tom agudo · ritmo rápido · energia alta · fala Kansai (Osaka).
- **Direção geral:** kansai-ben rápido e orgulhoso (-ya, -nen, -de, -hen), grita do peito, ri alto; pitch do jogo 4% abaixo para não ficar igual ao Ren.
- **Onde soltar os mp3:** `docs/Personagens/Daigo Tanaka - Primeiro Chefe/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [shouting] 浪速の龍が相手したるわ！ | 浪速の龍が相手したるわ！ | Naniwa no ryū ga aite shitaru wa! | O dragão de Naniwa vai te encarar! | duel_start | 2 | não | 1,9 s (real 2,15) | apresentação de peito estufado, kansai rápido, termina rindo |
| `intro_2.mp3` | entrada | [excited] これが男の道や、ついてこいや！ | これが男の道や、ついてこいや！ | Kore ga otoko no michi ya, tsuite koi ya! | Este é o caminho do homem, vem atrás! | duel_start | 2 | não | 2,3 s (real 2,38) | orgulho e desafio, a frase da música com força |
| `taunt_1.mp3` | provocação | [mockingly] なんや、そのへっぴり腰は！ | なんや、そのへっぴり腰は！ | Nan ya, sono heppirigoshi wa! | Que é isso, dirigindo com medo?! | behind_close pressing provoked adapt_noticed | 2 | sim | 1,8 s (real 2,00) | deboche alto, como quem ri na cara |
| `taunt_2.mp3` | provocação | [laughing] 鋼の魂、見せたろか！ | 鋼の魂、見せたろか！ | Hagane no tamashii, misetaro ka! | Quer ver uma alma de aço? | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 2 | sim | 2,2 s (real 3,58) | rindo no começo, firme no fim |
| `taunt_3.mp3` | provocação | [mockingly] ほんま、ぬるい走りやなぁ！ | ほんま、ぬるい走りやなぁ！ | Honma, nurui hashiri ya nā! | Sério, que corrida mole! | lead_pressured crash_given rival_close_pass provoked shove_given | 1 | sim | 1,8 s (real 2,06) | arrasta o nā do fim, desdém |
| `boost_1.mp3` | acelerada | [shouting] いくでぇ、龍の咆哮や！ | いくでぇ、龍の咆哮や！ | Iku dē, ryū no hōkō ya! | Lá vou eu! O rugido do dragão! | boost rival_combo phase_two | 3 | não | 1,8 s (real 2,17) | grito de guerra, o mais alto dele |
| `pass_1.mp3` | ultrapassou | [laughs] お先ぃ！ほな、さいならー！ | お先ぃ！ほな、さいならー！ | Osakii! Hona, sainarā! | Vou na frente! Tchauzinho! | overtake retake risk_taken | 2 | não | 2,1 s (real 3,21) | passando rindo, cantado no sainarā |
| `pass_2.mp3` | ultrapassou | [confident] よう見とけ、龍の背中や！ | よう見とけ、龍の背中や！ | Yō mitoke, ryū no senaka ya! | Olha bem as costas do dragão! | overtake retake given_way risk_taken | 2 | não | 1,8 s (real 2,46) | convencido, sem gritar |
| `passed_1.mp3` | foi ultrapassado | [shouting] なんでやねん！待たんかい！ | なんでやねん！待たんかい！ | Nande ya nen! Matan kai! | Como assim?! Volta aqui! | overtaken | 3 | não | 1,7 s (real 1,97) | indignado de verdade, kansai explosivo |
| `passed_2.mp3` | foi ultrapassado | [surprised] ちょ、ウソやろ！？ | ちょ、ウソやろ！？ | Cho, uso yaro!? | Ei, tá brincando?! | overtaken | 2 | não | 0,9 s (real 1,24) | susto curto, sobe no fim |
| `hit_1.mp3` | dano/batida | [shouting] いったぁ！どこ見とんねん！ | いったぁ！どこ見とんねん！ | Ittā! Doko miton nen! | Ai! Olha por onde anda! | crash_suffered crash_side cut_suffered | 3 | não | 1,7 s (real 2,12) | dor e raiva juntas |
| `hit_2.mp3` | dano/batida | [angry] オレの龍に傷つけたな！ | オレの龍に傷つけたな！ | Ore no ryū ni kizu tsuketa na! | Arranhou o meu dragão! | traffic_hit heavy_damage blocked_traffic crash_side | 3 | não | 1,6 s (real 1,98) | raiva crescente, ameaça |
| `win_1.mp3` | vitória dele | [laughs] がはは！これが浪速の走りや！ | がはは！これが浪速の走りや！ | Gahaha! Kore ga Naniwa no hashiri ya! | Hahaha! Isso é correr à moda de Naniwa! | win | 2 | não | 2,4 s (real 4,26) | gargalhada do peito e orgulho |
| `win_2.mp3` | vitória dele | [mockingly] 十年早いわ、出直してこい！ | 十年早いわ、出直してこい！ | Jūnen hayai wa, denaoshite koi! | Dez anos cedo demais, volta depois! | win | 2 | sim | 2,1 s (real 2,42) | desdém de quem nem suou |
| `lose_1.mp3` | derrota dele | [sighs] くっそぉ…やるやんけ。 | くっそぉ…やるやんけ。 | Kussō… yaru yanke. | Droga... você manda bem. | lose | 1 | não | 1,6 s (real 2,88) | raiva que vira respeito, mais baixo no fim |
| `lose_2.mp3` | derrota dele | [frustrated] 覚えとけよ、次は負けへんで！ | 覚えとけよ、次は負けへんで！ | Oboetoke yo, tsugi wa makehen de! | Guarda essa, da próxima eu não perco! | lose | 2 | não | 2,0 s (real 2,60) | promessa teimosa, firme |
| `rematch_1.mp3` | REVANCHE (abertura) | [excited] 待っとったで！リベンジの時間や！ | 待っとったで！リベンジの時間や！ | Mattotta de! Ribenji no jikan ya! | Tava te esperando! Hora da revanche! | abertura do duelo | 3 | não | 2,2 s (real 2,40) | empolgado, quase pulando |
| `rematch_2.mp3` | REVANCHE (abertura) | [confident] 新しい爪や、今度は逃がさへん！ | 新しい爪や、今度は逃がさへん！ | Atarashii tsume ya, kondo wa nigasahen! | Garras novas: desta vez não escapa! | abertura do duelo | 2 | não | 2,4 s (real 2,52) | ameaça confiante, o dragão voltou mais forte |
| `rematch_3.mp3` | REVANCHE (abertura) | [firmly] 夕焼けのうちに決着つけたる！ | 夕焼けのうちに決着つけたる！ | Yūyake no uchi ni kecchaku tsuketaru! | Vamos acertar as contas antes do sol se pôr! | abertura do duelo | 2 | não | 2,1 s (real 1,98) | sério, olhando o entardecer (fase 6) |
| `chase_1.mp3` | persegue (T-606) | [shouting] 逃がさへんで、待たんかい！ | 逃がさへんで、待たんかい！ | Nigasahen de, matan kai! | Não vai fugir, espera aí! | chase_start | 2 | não | 1,6 s (real 1,91) | grita do peito, kansai rápido, pisando fundo |
| `chase_2.mp3` | persegue (T-606) | [determined] オレの龍は、獲物を逃がさへん！ | オレの龍は、獲物を逃がさへん！ | Ore no ryū wa, emono o nigasahen! | O meu dragão não deixa a presa fugir! | chase_start | 2 | não | 2,1 s (real 2,60) | firme, sorriso de caçador |
| `contact_1.mp3` | voltou a encostar (T-606) | [laughs] ほら、追いついたで！ | ほら、追いついたで！ | Hora, oitsuita de! | Viu? Te alcancei! | recovered_contact vanish_mirror | 2 | não | 1,6 s (real 2,42) | ri curto, satisfeito |
| `contact_2.mp3` | voltou a encostar (T-606) | [mockingly] 背中、丸見えやで！ | 背中、丸見えやで！ | Senaka, marumie ya de! | Tô vendo as suas costas! | recovered_contact vanish_mirror | 2 | não | 1,4 s (real 2,23) | deboche alto, colado atrás |
| `sign_1.mp3` | assinatura (T-606) | [firmly] ここは通行止めや！ | ここは通行止めや！ | Koko wa tsūkōdome ya! | Aqui tá fechado! | door_closed | 2 | não | 1,4 s (real 1,45) | seco e orgulhoso, como quem bate a porta |
| `sign_2.mp3` | assinatura (T-606) | [laughs] 扉は閉めたで、残念！ | 扉は閉めたで、残念！ | Tobira wa shimeta de, zannen! | Fechei a porta, que pena! | door_closed | 2 | não | 2,1 s (real 2,63) | rindo, cantado no zannen |
| `horn_1.mp3` | buzina/farol (T-606) | [laughs] そんなクラクション、効かへんわ！ | そんなクラクション、効かへんわ！ | Sonna kurakushon, kikahen wa! | Essa buzina não me assusta! | horn_ignored horn_annoyed | 1 | não | 2,2 s (real 3,21) | ri de desdém, não se abala |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [mockingly] また左か？読めとるで！ | また左か？読めとるで！ | Mata hidari ka? Yometoru de! | De novo pela esquerda? Já saquei! | adapt_left | 2 | não | 1,7 s (real 2,25) | esperto, como quem pegou o truque |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [mockingly] 右ばっかりやな、ワンパターンや！ | 右ばっかりやな、ワンパターンや！ | Migi bakkari ya na, wanpatān ya! | Sempre pela direita, que manjado! | adapt_right | 2 | não | 2,1 s (real 2,31) | debochado, arrasta o na |

### `chefe_02` — Reika Nakamura (Gótica) · voz `Mulher_jovem_animada`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Reika Nakamura.
- **Voz no ElevenLabs:** `Mulher_jovem_animada` · amostra: `docs/Personagens/Reika Nakamura - Gotica/Mulher_jovem_animada.mp3`.
- **Descrição curta:** Mulher jovem, voz aguda e animada, ritmo médio, teatral.
- **Faixa:** idade aparente ~22 · tom agudo · ritmo médio · energia alta · fala padrão (Tóquio).
- **Direção geral:** teatral e debochada, sobe no fim das frases, ri curto pelo nariz; nunca grita de verdade, provoca.
- **Onde soltar os mp3:** `docs/Personagens/Reika Nakamura - Gotica/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [excited] ようこそ、あたしの舞台へ！ | ようこそ、あたしの舞台へ！ | Yōkoso, atashi no butai e! | Sobe no meu palco! | duel_start | 2 | não | 1,8 s (real 1,88) | teatral, como quem abre a cortina |
| `intro_2.mp3` | entrada | [mischievously] 鬼火みたいに燃やしてあげる！ | 鬼火みたいに燃やしてあげる！ | Onibi mitai ni moyashite ageru! | Vou te queimar como um fogo-fátuo! | duel_start | 2 | não | 1,9 s (real 2,35) | sorriso perigoso, a palavra onibi bem marcada |
| `taunt_1.mp3` | provocação | [laughs] ねえ、それで本気？ウケる！ | ねえ、それで本気？ウケる！ | Nē, sore de honki? Ukeru! | Ei, isso é sério? Que piada! | behind_close pressing provoked adapt_noticed | 2 | sim | 2,1 s (real 3,27) | risada pelo nariz, deboche cantado |
| `taunt_2.mp3` | provocação | [mockingly] 黒薔薇のトゲ、痛いよ？ | 黒薔薇のトゲ、痛いよ？ | Kurobara no toge, itai yo? | Os espinhos da rosa negra doem, sabia? | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 1 | não | 1,6 s (real 2,34) | doce e venenosa, quase sussurrado |
| `taunt_3.mp3` | provocação | [confident] 紅蓮の牙、見せてあげる！ | 紅蓮の牙、見せてあげる！ | Guren no kiba, misete ageru! | Vou te mostrar as presas carmesim! | lead_pressured crash_given rival_close_pass provoked door_closed shove_given | 2 | não | 1,8 s (real 2,08) | ataque, sobe a energia |
| `boost_1.mp3` | acelerada | [shouting] 燃えろ、鬼火！ | 燃えろ、鬼火！ | Moero, onibi! | Queima, fogo-fátuo! | boost rival_combo phase_two | 3 | não | 1,0 s (real 1,27) | grito curto de show, cheio de fogo |
| `pass_1.mp3` | ultrapassou | [laughs] バイバーイ！ネオンでも見てな！ | バイバーイ！ネオンでも見てな！ | Baibāi! Neon demo mitena! | Tchauzinho! Fica olhando o meu neon! | overtake retake risk_taken | 2 | não | 2,3 s (real 2,73) | passando e acenando, cantado |
| `pass_2.mp3` | ultrapassou | [confident] 主役はあたし。わかった？ | 主役はあたし。わかった？ | Shuyaku wa atashi. Wakatta? | A estrela sou eu. Entendeu? | overtake retake given_way risk_taken | 1 | não | 1,7 s (real 1,99) | calma superior, pausa antes do wakatta |
| `passed_1.mp3` | foi ultrapassado | [shouting] はぁ！？ちょっと、ふざけないで！ | はぁ！？ちょっと、ふざけないで！ | Hā!? Chotto, fuzakenaide! | Hã?! Ei, não brinca comigo! | overtaken | 3 | não | 2,0 s (real 2,17) | indignação de diva |
| `passed_2.mp3` | foi ultrapassado | [angry] あたしの前を走るなっての！ | あたしの前を走るなっての！ | Atashi no mae o hashiru natte no! | Não corre na minha frente! | overtaken | 2 | não | 1,9 s (real 2,17) | irritada, entre os dentes |
| `hit_1.mp3` | dano/batida | [annoyed] ちょっと！メイク崩れるじゃん！ | ちょっと！メイク崩れるじゃん！ | Chotto! Meiku kuzureru jan! | Ei! Vai borrar minha maquiagem! | crash_suffered crash_side cut_suffered | 2 | não | 1,8 s (real 2,50) | bronca dramática, meio cômica |
| `hit_2.mp3` | dano/batida | [angry] あたしの薔薇に触んないで！ | あたしの薔薇に触んないで！ | Atashi no bara ni sawannaide! | Não toca na minha rosa! | traffic_hit heavy_damage blocked_traffic crash_side | 3 | não | 1,8 s (real 1,79) | raiva de verdade pelo caminhão |
| `win_1.mp3` | vitória dele | [mockingly] アンコールはなし。じゃあね！ | アンコールはなし。じゃあね！ | Ankōru wa nashi. Jā ne! | Sem bis. Tchau! | win | 1 | não | 1,7 s (real 2,04) | fecha a cortina com desdém |
| `win_2.mp3` | vitória dele | [laughs] あはは！最高のショーだったでしょ？ | あはは！最高のショーだったでしょ？ | Ahaha! Saikō no shō datta desho? | Haha! Que show, hein? | win | 2 | não | 2,5 s (real 3,52) | risada aberta, vaidosa |
| `lose_1.mp3` | derrota dele | [quietly] うそ…あたしの舞台で…？ | うそ…あたしの舞台で…？ | Uso… atashi no butai de…? | Não... no meu palco...? | lose | 1 | não | 2,1 s (real 2,04) | choque baixinho, voz quebra |
| `lose_2.mp3` | derrota dele | [determined] …次はもっと派手に燃えてやる。 | …次はもっと派手に燃えてやる。 | …Tsugi wa motto hade ni moete yaru. | Da próxima eu queimo com mais estilo. | lose | 1 | não | 2,3 s (real 2,04) | promessa fria depois do susto |
| `rematch_1.mp3` | REVANCHE (abertura) | [dramatically] 雷が合図よ。第二幕！ | 雷が合図よ。第二幕！ | Kaminari ga aizu yo. Dainimaku! | O trovão é o sinal. Segundo ato! | abertura do duelo | 3 | não | 2,1 s (real 2,52) | teatral ao máximo, fase 8 na tempestade |
| `rematch_2.mp3` | REVANCHE (abertura) | [mischievously] 雨の夜はね、ネオンが映えるの。 | 雨の夜はね、ネオンが映えるの。 | Ame no yoru wa ne, neon ga haeru no. | Em noite de chuva, o neon brilha mais. | abertura do duelo | 1 | não | 2,1 s (real 2,71) | sedutora e perigosa, devagar |
| `rematch_3.mp3` | REVANCHE (abertura) | [firmly] 今度は手加減なし。覚悟して！ | 今度は手加減なし。覚悟して！ | Kondo wa tekagen nashi. Kakugo shite! | Agora sem dó. Se prepara! | abertura do duelo | 2 | não | 2,2 s (real 2,46) | séria, sem risada |
| `chase_1.mp3` | persegue (T-606) | [mischievously] 逃げても無駄だよ？ | 逃げても無駄だよ？ | Nigete mo muda da yo? | Fugir não adianta, sabia? | chase_start | 2 | não | 1,1 s (real 1,47) | provocante, sobe no fim |
| `chase_2.mp3` | persegue (T-606) | [shouting] ちょっと、待ちなさいよ！ | ちょっと、待ちなさいよ！ | Chotto, machinasai yo! | Ei, espera aí! | chase_start | 2 | não | 1,4 s (real 1,84) | mandona, meio irritada |
| `contact_1.mp3` | voltou a encostar (T-606) | [laughs] 見ーつけた！ | 見ーつけた！ | Mītsuketa! | Achei você! | recovered_contact | 2 | não | 1,1 s (real 1,75) | esconde-esconde, cantado e assustador |
| `contact_2.mp3` | voltou a encostar (T-606) | [whispers] ほら、すぐ後ろにいるよ。 | ほら、すぐ後ろにいるよ。 | Hora, sugu ushiro ni iru yo. | Olha, tô logo atrás. | recovered_contact | 1 | não | 1,6 s (real 2,02) | sussurrado, fantasma no ouvido |
| `sign_1.mp3` | assinatura (T-606) | [whispers] ミラーから消えてあげる。 | ミラーから消えてあげる。 | Mirā kara kiete ageru. | Vou sumir do seu retrovisor. | vanish_mirror | 1 | não | 1,5 s (real 1,83) | sussurro teatral, sorrindo |
| `sign_2.mp3` | assinatura (T-606) | [mischievously] 鬼火は背後から来るの。 | 鬼火は背後から来るの。 | Onibi wa haigo kara kuru no. | O fogo-fátuo vem por trás. | vanish_mirror | 2 | não | 1,6 s (real 2,04) | história de fantasma, devagar no fim |
| `horn_1.mp3` | buzina/farol (T-606) | [angry] うるさい！耳障りなんだけど！ | うるさい！耳障りなんだけど！ | Urusai! Mimizawari nan da kedo! | Que barulho! Que irritante! | horn_annoyed horn_ignored | 2 | não | 2,1 s (real 2,31) | explode de verdade, a buzina tira ela do sério |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [mockingly] また左？バレバレだよ。 | また左？バレバレだよ。 | Mata hidari? Barebare da yo. | De novo pela esquerda? Tá na cara. | adapt_left | 2 | não | 1,7 s (real 2,11) | debochada, revira os olhos |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [mockingly] 右ばっかり。つまんない！ | 右ばっかり。つまんない！ | Migi bakkari. Tsumannai! | Só pela direita. Que tédio! | adapt_right | 2 | não | 1,7 s (real 2,00) | entediada e teatral |

### `chefe_03` — Takeshi Mori (Gordinho) · voz `Homem_Adulto_gord`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Takeshi Mori.
- **Voz no ElevenLabs:** `Homem_Adulto_gord` · amostra: `docs/Personagens/Takeshi Mori - Gordinho/Homem_Adulto_gord.mp3`.
- **Descrição curta:** Homem adulto, voz média e redonda, ritmo médio, bem-humorado.
- **Faixa:** idade aparente ~45 · tom médio · ritmo médio · energia média · fala padrão (Tóquio).
- **Direção geral:** bonachão e teimoso, ri de si mesmo, frases que terminam caindo; pitch do jogo 3% acima para separar do Daichi.
- **Onde soltar os mp3:** `docs/Personagens/Takeshi Mori - Gordinho/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [warmly] 海風が呼んどる。行くぞ！ | 海風が呼んどる。行くぞ！ | Umikaze ga yondoru. Iku zo! | O vento do mar tá chamando. Vamos! | duel_start | 2 | não | 1,9 s (real 1,72) | calmo no começo, decidido no iku zo |
| `intro_2.mp3` | entrada | [confident] 鉄の龍は、まだ錆びとらんぞ！ | 鉄の龍は、まだ錆びとらんぞ！ | Tetsu no ryū wa, mada sabitoran zo! | O dragão de aço ainda não enferrujou! | duel_start | 2 | não | 2,1 s (real 2,13) | orgulho de veterano |
| `taunt_1.mp3` | provocação | [chuckles] 焦るな、道は逃げんわい。 | 焦るな、道は逃げんわい。 | Aseru na, michi wa nigen wai. | Calma, a estrada não foge. | behind_close pressing provoked adapt_noticed | 1 | não | 2,1 s (real 2,50) | risinho de avô, provocação mansa |
| `taunt_2.mp3` | provocação | [laughs] この腹は経験の重さじゃ！ | この腹は経験の重さじゃ！ | Kono hara wa keiken no omosa ja! | Esta barriga é o peso da experiência! | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 2 | não | 2,2 s (real 3,02) | rindo de si mesmo, batendo na barriga |
| `taunt_3.mp3` | provocação | [nostalgic] あの日のように、まだ走れるわい！ | あの日のように、まだ走れるわい！ | Ano hi no yō ni, mada hashireru wai! | Ainda corro como naquele dia! | lead_pressured crash_given rival_close_pass provoked door_closed | 2 | não | 2,2 s (real 2,04) | saudade que vira força |
| `boost_1.mp3` | acelerada | [shouting] 老いぼれの底力、見せたるわい！ | 老いぼれの底力、見せたるわい！ | Oibore no sokojikara, misetaru wai! | Vou mostrar a força escondida deste velho! | boost rival_combo phase_two | 3 | não | 2,3 s (real 2,37) | grito rouco, esforço |
| `pass_1.mp3` | ultrapassou | [chuckles] ほっほ、年寄りに抜かれたのう。 | ほっほ、年寄りに抜かれたのう。 | Hohho, toshiyori ni nukareta nō. | Ho-ho, um velho te passou, hein. | overtake retake risk_taken | 1 | não | 2,4 s (real 2,96) | risada curta e seca |
| `pass_2.mp3` | ultrapassou | [calmly] お先に。潮風でも浴びとれ。 | お先に。潮風でも浴びとれ。 | Osaki ni. Shiokaze demo abitore. | Vou na frente. Aproveita a brisa do mar. | overtake retake given_way risk_taken | 1 | não | 2,1 s (real 1,94) | tranquilo, sem pressa |
| `passed_1.mp3` | foi ultrapassado | [surprised] なんと！？こりゃ一本取られた！ | なんと！？こりゃ一本取られた！ | Nanto!? Korya ippon torareta! | O quê?! Essa foi boa! | overtaken | 2 | não | 2,2 s (real 2,17) | surpresa sincera, quase admirado |
| `passed_2.mp3` | foi ultrapassado | [firmly] 待たんかい、まだ終わっとらん！ | 待たんかい、まだ終わっとらん！ | Matan kai, mada owattoran! | Espera aí, ainda não acabou! | overtaken | 2 | não | 1,9 s (real 1,96) | teimoso, firme |
| `hit_1.mp3` | dano/batida | [grunts] おっとっと！腰にくるわい！ | おっとっと！腰にくるわい！ | Ottotto! Koshi ni kuru wai! | Opa! Essa doeu na coluna! | crash_suffered crash_side cut_suffered | 2 | não | 1,9 s (real 2,12) | gemido cômico de velho |
| `hit_2.mp3` | dano/batida | [angry] こら！鉄龍丸に何をする！ | こら！鉄龍丸に何をする！ | Kora! Tetsuryū-maru ni nani o suru! | Ei! Não mexe no Tetsuryū-maru! | traffic_hit heavy_damage blocked_traffic crash_side | 3 | não | 2,1 s (real 2,06) | bronca de pai, alta |
| `win_1.mp3` | vitória dele | [laughs] ほっほ！海はわしの味方じゃ！ | ほっほ！海はわしの味方じゃ！ | Hohho! Umi wa washi no mikata ja! | Ho-ho! O mar tá do meu lado! | win | 2 | não | 2,3 s (real 3,06) | gargalhada farta |
| `win_2.mp3` | vitória dele | [warmly] 修行が足らんのう。また来い。 | 修行が足らんのう。また来い。 | Shugyō ga taran nō. Mata koi. | Falta treino. Volta outra hora. | win | 1 | não | 2,0 s (real 2,06) | conselho de mestre, sem desprezo |
| `lose_1.mp3` | derrota dele | [sighs] まいった…いい走りじゃったわい。 | まいった…いい走りじゃったわい。 | Maitta… ii hashiri jatta wai. | Me rendo... que bela corrida. | lose | 1 | não | 2,3 s (real 2,98) | suspiro, sorriso cansado |
| `lose_2.mp3` | derrota dele | [softly] 月影の駅で、また会おうや。 | 月影の駅で、また会おうや。 | Tsukikage no eki de, mata aō ya. | A gente se vê na estação ao luar. | lose | 1 | não | 2,1 s (real 2,00) | poético, bem baixo |
| `rematch_1.mp3` | REVANCHE (abertura) | [confident] 新しい心臓じゃ。言い訳無用！ | 新しい心臓じゃ。言い訳無用！ | Atarashii shinzō ja. Iiwake muyō! | Coração novo. Sem desculpas! | abertura do duelo | 2 | não | 2,5 s (real 2,36) | orgulho do motor novo (fase 7) |
| `rematch_2.mp3` | REVANCHE (abertura) | [chuckles] 晴れじゃ。雨のせいにはできんぞ。 | 晴れじゃ。雨のせいにはできんぞ。 | Hare ja. Ame no sei ni wa dekin zo. | Tem sol. Não dá pra culpar a chuva. | abertura do duelo | 1 | não | 2,4 s (real 2,56) | provocação mansa, risinho |
| `rematch_3.mp3` | REVANCHE (abertura) | [laughs] 経験の分、重いぞ！ | 経験の分、重いぞ！ | Keiken no bun, omoi zo! | Tô mais pesado: é a experiência! | abertura do duelo | 2 | não | 2,0 s (real 2,54) | piada com a própria barriga |
| `chase_1.mp3` | persegue (T-606) | [chuckles] 逃げ足は速いのう。 | 逃げ足は速いのう。 | Nigeashi wa hayai nō. | Rápido pra fugir, hein. | chase_start | 1 | não | 1,7 s (real 1,99) | ri pelo nariz, sem pressa |
| `chase_2.mp3` | persegue (T-606) | [firmly] 待て待て、まだ走れるぞ！ | 待て待て、まだ走れるぞ！ | Mate mate, mada hashireru zo! | Espera, ainda tenho fôlego! | chase_start | 2 | não | 1,7 s (real 2,11) | teimoso, sobe o volume |
| `contact_1.mp3` | voltou a encostar (T-606) | [laughs] ほっほ、追いついたわい！ | ほっほ、追いついたわい！ | Hohho, oitsuita wai! | Ho-ho, te alcancei! | recovered_contact vanish_mirror | 2 | não | 1,9 s (real 2,21) | risada de bonachão |
| `contact_2.mp3` | voltou a encostar (T-606) | [warmly] 年寄りをなめるでないぞ。 | 年寄りをなめるでないぞ。 | Toshiyori o nameru de nai zo. | Não subestime um velho. | recovered_contact vanish_mirror | 2 | não | 1,7 s (real 1,59) | conselho de avô, com orgulho |
| `sign_1.mp3` | assinatura (T-606) | [laughs] どすこい！重さが違うわい！ | どすこい！重さが違うわい！ | Dosukoi! Omosa ga chigau wai! | Dosukoi! O peso é outro! | shove_given | 3 | não | 2,3 s (real 2,94) | grito de sumô e risada, empurrando |
| `sign_2.mp3` | assinatura (T-606) | [shouting] 鉄龍丸の体当たりじゃ！ | 鉄龍丸の体当たりじゃ！ | Tetsuryū-maru no taiatari ja! | Trombada do Tetsuryū-maru! | shove_given | 3 | não | 1,8 s (real 2,04) | grito de guerra, peito estufado |
| `horn_1.mp3` | buzina/farol (T-606) | [annoyed] やかましいのう、若いの！ | やかましいのう、若いの！ | Yakamashii nō, wakai no! | Que barulheira, jovem! | horn_annoyed horn_ignored | 2 | não | 1,7 s (real 2,04) | ranzinza, mas se diverte |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [chuckles] また左か。読めとるわい。 | また左か。読めとるわい。 | Mata hidari ka. Yometoru wai. | De novo pela esquerda. Já sei. | adapt_left | 1 | não | 2,2 s (real 2,06) | ri de leve, esperto |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [chuckles] 右ばかりじゃのう、ふむ。 | 右ばかりじゃのう、ふむ。 | Migi bakari ja nō, fumu. | Sempre pela direita, hmm. | adapt_right | 1 | não | 1,9 s (real 2,17) | pensativo, coça o queixo |

### `chefe_04` — Ren Kurogane (Jovem) · voz `Homem_voz_energica_jovem`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Ren Kurogane.
- **Voz no ElevenLabs:** `Homem_voz_energica_jovem` · amostra: `docs/Personagens/Ren Kurogane - Jovem/Homem_voz_energica_jovem.mp3`.
- **Descrição curta:** Rapaz jovem, voz aguda e enérgica, rápida, melodia larga.
- **Faixa:** idade aparente ~20 · tom agudo · ritmo rápido · energia alta · fala padrão (Tóquio).
- **Direção geral:** leve e convencido, risada fácil, acelera quando provoca; pitch do jogo 4% acima para não ficar igual ao Daigo.
- **Onde soltar os mp3:** `docs/Personagens/Ren Kurogane - Jovem/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [excited] 月が出たな。下りの時間だぜ！ | 月が出たな。下りの時間だぜ！ | Tsuki ga deta na. Kudari no jikan da ze! | A lua saiu. Hora da descida! | duel_start | 2 | não | 2,2 s (real 2,80) | animado, arrasta o na e acelera no fim |
| `intro_2.mp3` | entrada | [confident] 限界なんて、超えるためにあんだよ！ | 限界なんて、超えるためにあんだよ！ | Genkai nante, koeru tame ni an da yo! | Limite existe pra ser superado! | duel_start | 3 | não | 2,4 s (real 2,54) | a frase da música, energia lá em cima |
| `taunt_1.mp3` | provocação | [laughs] 遅っ！寝てんの？ | 遅っ！寝てんの？ | Osso! Neten no? | Que lerdeza! Tá dormindo? | behind_close pressing provoked adapt_noticed | 2 | sim | 1,5 s (real 2,73) | risada fácil, provoca cantando |
| `taunt_2.mp3` | provocação | [mockingly] 横向きでも余裕で勝てるっしょ！ | 横向きでも余裕で勝てるっしょ！ | Yokomuki demo yoyū de kateru ssho! | Até de lado eu ganho fácil! | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 2 | sim | 2,0 s (real 2,52) | convencido, relaxado |
| `taunt_3.mp3` | provocação | [excited] 風を追い越すぜ、ついてこれる？ | 風を追い越すぜ、ついてこれる？ | Kaze o oikosu ze, tsuite koreru? | Vou passar o vento. Consegue acompanhar? | lead_pressured crash_given rival_close_pass provoked door_closed shove_given | 2 | não | 2,0 s (real 2,29) | a frase da música, rápido |
| `boost_1.mp3` | acelerada | [shouting] 限界突破ァ！ | 限界突破ァ！ | Genkai toppaa! | Superando o limite! | boost rival_combo phase_two | 3 | não | 1,1 s (real 1,49) | grito de anime, comprido no fim |
| `pass_1.mp3` | ultrapassou | [laughs] はい、お疲れー！ | はい、お疲れー！ | Hai, otsukarē! | Pronto, valeu, falou! | overtake retake | 1 | não | 1,4 s (real 2,25) | passando rindo, leve |
| `pass_2.mp3` | ultrapassou | [confident] 見えた？今のが月光ドリフトだ！ | 見えた？今のが月光ドリフトだ！ | Mieta? Ima no ga gekkō dorifuto da! | Viu? Esse é o drift da lua! | overtake retake given_way | 2 | não | 2,3 s (real 2,57) | exibido, orgulhoso |
| `passed_1.mp3` | foi ultrapassado | [surprised] マジかよ！？今のアリ？ | マジかよ！？今のアリ？ | Maji ka yo!? Ima no ari? | Sério?! Isso vale? | overtaken | 2 | não | 1,6 s (real 1,85) | incrédulo, agudo |
| `passed_2.mp3` | foi ultrapassado | [frustrated] くっそ、次のコーナーで抜き返す！ | くっそ、次のコーナーで抜き返す！ | Kusso, tsugi no kōnā de nukikaesu! | Droga, eu passo de volta na próxima curva! | overtaken | 2 | não | 2,2 s (real 2,42) | raiva rápida que vira plano |
| `hit_1.mp3` | dano/batida | [shouting] うわっ！ボディ凹んだって！ | うわっ！ボディ凹んだって！ | Uwa! Bodi hekonda tte! | Uau! Amassou a lataria! | crash_suffered crash_side cut_suffered | 3 | não | 1,6 s (real 1,95) | susto e reclamação |
| `hit_2.mp3` | dano/batida | [angry] 痛ってぇ！今のわざとだろ！ | 痛ってぇ！今のわざとだろ！ | Ittē! Ima no wazato daro! | Ai! Isso foi de propósito! | traffic_hit heavy_damage blocked_traffic crash_side | 3 | não | 1,8 s (real 2,56) | bravo, acusando |
| `win_1.mp3` | vitória dele | [laughs] 余裕っしょ！月はオレの味方だ！ | 余裕っしょ！月はオレの味方だ！ | Yoyū ssho! Tsuki wa ore no mikata da! | Fácil! A lua tá do meu lado! | win | 2 | não | 2,5 s (real 3,53) | risada solta, vitória fácil |
| `win_2.mp3` | vitória dele | [mockingly] タイヤ替えてから出直しな！ | タイヤ替えてから出直しな！ | Taiya kaete kara denaoshi na! | Troca os pneus e volta depois! | win | 2 | sim | 1,7 s (real 1,84) | deboche de garoto |
| `lose_1.mp3` | derrota dele | [sighs] うわ、マジか…やるじゃん。 | うわ、マジか…やるじゃん。 | Uwa, maji ka… yaru jan. | Nossa, sério... você manda bem. | lose | 1 | não | 1,7 s (real 2,81) | surpresa que vira respeito |
| `lose_2.mp3` | derrota dele | [determined] 次は限界の先で待ってるぜ。 | 次は限界の先で待ってるぜ。 | Tsugi wa genkai no saki de matteru ze. | Da próxima te espero além do limite. | lose | 1 | não | 2,1 s (real 2,48) | promessa calma, olhar longe |
| `rematch_1.mp3` | REVANCHE (abertura) | [excited] 一か月、今夜のために走ってきた！ | 一か月、今夜のために走ってきた！ | Ikkagetsu, kon'ya no tame ni hashitte kita! | Treinei um mês inteiro só pra hoje! | abertura do duelo | 3 | não | 2,5 s (real 2,50) | ansioso, quase sem fôlego (fase 9) |
| `rematch_2.mp3` | REVANCHE (abertura) | [firmly] 今夜はコーナー一つも外さねえ！ | 今夜はコーナー一つも外さねえ！ | Kon'ya wa kōnā hitotsu mo hazusanee! | Hoje não erro nenhuma curva! | abertura do duelo | 2 | não | 2,2 s (real 2,49) | sério pela primeira vez |
| `rematch_3.mp3` | REVANCHE (abertura) | [confident] 今度は飛ぶぜ。見逃すなよ！ | 今度は飛ぶぜ。見逃すなよ！ | Kondo wa tobu ze. Minogasu na yo! | Agora eu voo. Não pisca! | abertura do duelo | 2 | não | 1,9 s (real 2,15) | sorriso confiante |
| `chase_1.mp3` | persegue (T-606) | [excited] 逃がすかよ、追いつくぜ！ | 逃がすかよ、追いつくぜ！ | Nigasu ka yo, oitsuku ze! | Não vai fugir, eu te alcanço! | chase_start | 2 | não | 1,5 s (real 2,04) | acelerado, empolgado |
| `chase_2.mp3` | persegue (T-606) | [laughs] 鬼ごっこ？乗ったぜ！ | 鬼ごっこ？乗ったぜ！ | Onigokko? Notta ze! | Pega-pega? Tô dentro! | chase_start | 2 | não | 1,7 s (real 3,37) | rindo, adora a brincadeira |
| `contact_1.mp3` | voltou a encostar (T-606) | [excited] はい、追いついたー！ | はい、追いついたー！ | Hai, oitsuitā! | Pronto, alcancei! | recovered_contact vanish_mirror | 2 | não | 1,3 s (real 1,52) | cantado, arrasta o fim |
| `contact_2.mp3` | voltou a encostar (T-606) | [confident] 背中、もらったぜ。 | 背中、もらったぜ。 | Senaka, moratta ze. | As suas costas são minhas. | recovered_contact vanish_mirror | 2 | não | 1,3 s (real 1,76) | baixo e convencido |
| `sign_1.mp3` | assinatura (T-606) | [shouting] ギリギリ最高ォ！ | ギリギリ最高ォ！ | Girigiri saikō! | No limite é demais! | risk_taken | 3 | não | 1,1 s (real 1,81) | grito de adrenalina |
| `sign_2.mp3` | assinatura (T-606) | [laughs] 今の見た？ノーブレーキだぜ！ | 今の見た？ノーブレーキだぜ！ | Ima no mita? Nō burēki da ze! | Viu essa? Sem freio! | risk_taken | 2 | não | 2,2 s (real 3,17) | rindo de nervoso e orgulho |
| `horn_1.mp3` | buzina/farol (T-606) | [angry] うっせえ！ビビるかよ！ | うっせえ！ビビるかよ！ | Ussē! Biburu ka yo! | Fica quieto! Não tenho medo! | horn_annoyed horn_ignored | 2 | não | 1,4 s (real 1,68) | irritado, pisa mais fundo |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [mockingly] また左？ワンパターンじゃん！ | また左？ワンパターンじゃん！ | Mata hidari? Wanpatān jan! | De novo pela esquerda? Manjado! | adapt_left | 2 | não | 1,9 s (real 2,23) | debochado e rápido |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [mockingly] 右から来んの、バレてるって！ | 右から来んの、バレてるって！ | Migi kara kun no, bareteru tte! | Vem pela direita, eu já saquei! | adapt_right | 2 | não | 1,9 s (real 2,09) | esperto, rindo |

### `chefe_05` — Miyuki Kanzaki (Gueixa) · voz `MUlher_voz_normal`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Miyuki Kanzaki.
- **Voz no ElevenLabs:** `MUlher_voz_normal` · amostra: `docs/Personagens/Miyuki Kanzaki - Queixa/MUlher_voz_normal.mp3`.
- **Descrição curta:** Mulher adulta, voz média e escura, calma, sem pressa.
- **Faixa:** idade aparente ~30 · tom médio · ritmo médio · energia média · fala Kyoto (kyō-kotoba leve).
- **Direção geral:** devagar e cortês, nunca levanta a voz (só no quimono sujo), a ameaça vem na doçura.
- **Onde soltar os mp3:** `docs/Personagens/Miyuki Kanzaki - Queixa/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [softly] ほな、一曲踊りまひょか。 | ほな、一曲踊りまひょか。 | Hona, ikkyoku odorimahyo ka. | Então, vamos dançar uma música? | duel_start | 1 | não | 1,8 s (real 2,40) | devagar e cortês, sorriso na voz |
| `intro_2.mp3` | entrada | [calmly] 夕陽が沈むまで、お相手しますえ。 | 夕陽が沈むまで、お相手しますえ。 | Yūhi ga shizumu made, oaite shimasu e. | Danço com você até o sol se pôr. | duel_start | 1 | não | 2,5 s (real 2,55) | elegante, o e do fim bem suave |
| `taunt_1.mp3` | provocação | [sweetly] あら、足元がお留守どすえ。 | あら、足元がお留守どすえ。 | Ara, ashimoto ga orusu dosu e. | Ara, olha onde pisa. | behind_close pressing provoked adapt_noticed | 1 | não | 2,0 s (real 2,71) | doçura que machuca |
| `taunt_2.mp3` | provocação | [teasing] 紅の恋路、ついて来れます？ | 紅の恋路、ついて来れます？ | Kurenai no koiji, tsuite koremasu? | Consegue seguir o caminho do amor carmesim? | lead_comfortable target_slow front_braking rival_crash rival_scrape | 1 | não | 2,2 s (real 2,26) | a frase da música, provocação delicada |
| `taunt_3.mp3` | provocação | [coldly] 扇の風で、飛ばしてしまいますえ。 | 扇の風で、飛ばしてしまいますえ。 | Ōgi no kaze de, tobashite shimaimasu e. | Vou te soprar longe com o vento do meu leque. | lead_pressured crash_given rival_close_pass provoked door_closed shove_given | 2 | não | 2,5 s (real 2,57) | fria, sem levantar a voz |
| `boost_1.mp3` | acelerada | [softly] 舞いますえ。 | 舞いますえ。 | Maimasu e. | Agora eu danço. | boost rival_combo phase_two | 2 | não | 0,8 s (real 0,90) | curto e firme, como quem abre o leque |
| `pass_1.mp3` | ultrapassou | [politely] お先に失礼しますえ。 | お先に失礼しますえ。 | Osaki ni shitsurei shimasu e. | Com licença, vou na frente. | overtake retake risk_taken | 1 | não | 1,7 s (real 2,15) | educadíssima, ironia escondida |
| `pass_2.mp3` | ultrapassou | [softly] 花は、散り際が一番きれいどす。 | 花は、散り際が一番きれいどす。 | Hana wa, chirigiwa ga ichiban kirei dosu. | A flor é mais bonita quando cai. | overtake retake given_way risk_taken | 1 | não | 2,5 s (real 2,73) | poético e cruel, devagar |
| `passed_1.mp3` | foi ultrapassado | [surprised] まあ…やらはりますなぁ。 | まあ…やらはりますなぁ。 | Mā… yaraharimasu nā. | Ora... que ousadia. | overtaken | 1 | não | 1,8 s (real 2,09) | surpresa contida, admirada |
| `passed_2.mp3` | foi ultrapassado | [calmly] 堪忍え、すぐ返してもらいます。 | 堪忍え、すぐ返してもらいます。 | Kannin e, sugu kaeshite moraimasu. | Perdão, mas eu pego de volta já. | overtaken | 2 | não | 2,3 s (real 2,38) | gentil e decidida |
| `hit_1.mp3` | dano/batida | [pained] 痛っ…乱暴なお人やこと。 | 痛っ…乱暴なお人やこと。 | Ita'… ranbō na ohito ya koto. | Ai... que pessoa grosseira. | crash_suffered crash_side cut_suffered | 2 | não | 2,2 s (real 2,59) | dor curta, desprezo educado |
| `hit_2.mp3` | dano/batida | [annoyed] 着物が汚れてしまいますやろ！ | 着物が汚れてしまいますやろ！ | Kimono ga yogorete shimaimasu yaro! | Vai sujar o meu quimono! | traffic_hit heavy_damage blocked_traffic crash_side | 2 | não | 2,1 s (real 2,31) | a única vez que sobe o tom |
| `win_1.mp3` | vitória dele | [warmly] おおきに。ええ踊りどした。 | おおきに。ええ踊りどした。 | Ōkini. Ee odori doshita. | Obrigada. Foi uma bela dança. | win | 1 | não | 1,9 s (real 1,95) | agradecimento elegante e superior |
| `win_2.mp3` | vitória dele | [calmly] 道の声、まだ聞こえまへんか？ | 道の声、まだ聞こえまへんか？ | Michi no koe, mada kikoemahen ka? | Ainda não ouve a voz da estrada? | win | 1 | não | 2,1 s (real 2,40) | conselho frio, devagar |
| `lose_1.mp3` | derrota dele | [sighs] …見事どす。うちの負けどすな。 | …見事どす。うちの負けどすな。 | …Migoto dosu. Uchi no make dosu na. | Admirável. Eu perdi. | lose | 1 | não | 2,4 s (real 2,34) | respeito, voz baixa |
| `lose_2.mp3` | derrota dele | [softly] 花よ、もう一度…咲きますえ。 | 花よ、もう一度…咲きますえ。 | Hana yo, mō ichido… sakimasu e. | Flor, mais uma vez... vou florescer. | lose | 1 | não | 2,3 s (real 2,63) | a frase da música, promessa suave |
| `rematch_1.mp3` | REVANCHE (abertura) | [softly] 雨の舞も、乙なもんどすえ。 | 雨の舞も、乙なもんどすえ。 | Ame no mai mo, otsu na mon dosu e. | Dançar na chuva também tem seu charme. | abertura do duelo | 1 | não | 2,1 s (real 2,52) | serena, fase 10 na chuva |
| `rematch_2.mp3` | REVANCHE (abertura) | [sweetly] 濡れた道、お気をつけやす。 | 濡れた道、お気をつけやす。 | Nureta michi, okiotsukeyasu. | Estrada molhada... tome cuidado. | abertura do duelo | 1 | não | 1,8 s (real 1,93) | conselho doce com ameaça por baixo |
| `rematch_3.mp3` | REVANCHE (abertura) | [coldly] 扇は二度、開きますえ。 | 扇は二度、開きますえ。 | Ōgi wa nido, hirakimasu e. | O leque se abre duas vezes. | abertura do duelo | 2 | não | 1,8 s (real 2,35) | fria e lenta, a frase mais ameaçadora dela |
| `chase_1.mp3` | persegue (T-606) | [calmly] お待ちやす、踊りはまだどす。 | お待ちやす、踊りはまだどす。 | Omachiyasu, odori wa mada dosu. | Espere, a dança ainda não acabou. | chase_start | 1 | não | 2,0 s (real 1,92) | devagar e cortês, sem pressa |
| `chase_2.mp3` | persegue (T-606) | [sweetly] そない急いで、どこ行かはるの？ | そない急いで、どこ行かはるの？ | Sonai isoide, doko ikaharu no? | Com tanta pressa, vai aonde? | chase_start | 1 | não | 2,1 s (real 2,23) | doce, ironia leve |
| `contact_1.mp3` | voltou a encostar (T-606) | [softly] ほら、すぐお隣どすえ。 | ほら、すぐお隣どすえ。 | Hora, sugu otonari dosu e. | Olha, estou bem ao lado. | recovered_contact vanish_mirror | 1 | não | 1,7 s (real 2,02) | quase sussurrado, gentil demais |
| `contact_2.mp3` | voltou a encostar (T-606) | [teasing] 追いつきましたえ。 | 追いつきましたえ。 | Oitsukimashita e. | Alcancei. | recovered_contact vanish_mirror | 1 | não | 1,2 s (real 1,29) | sorriso na voz |
| `sign_1.mp3` | assinatura (T-606) | [coldly] その隙、いただきます。 | その隙、いただきます。 | Sono suki, itadakimasu. | Essa brecha é minha. | punish_error | 2 | não | 1,6 s (real 1,96) | fria e exata, a lâmina por trás do leque |
| `sign_2.mp3` | assinatura (T-606) | [coldly] 間違えはりましたな。 | 間違えはりましたな。 | Machigae harimashita na. | Errou, não foi? | punish_error | 2 | não | 1,4 s (real 1,65) | calma, pune sem levantar a voz |
| `horn_1.mp3` | buzina/farol (T-606) | [calmly] 騒がしいお方やこと。 | 騒がしいお方やこと。 | Sawagashii okata ya koto. | Que pessoa barulhenta. | horn_ignored horn_annoyed | 1 | não | 1,6 s (real 1,77) | ignora com elegância |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [softly] また左どすか。覚えましたえ。 | また左どすか。覚えましたえ。 | Mata hidari dosu ka. Oboemashita e. | Pela esquerda de novo? Já aprendi. | adapt_left | 1 | não | 2,3 s (real 2,44) | suave, avisa com educação |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [softly] 右がお好きなんどすな。 | 右がお好きなんどすな。 | Migi ga osuki nan dosu na. | Gosta mesmo da direita. | adapt_right | 1 | não | 1,6 s (real 1,76) | observadora, doce |

### `chefe_06` — Renji Kuroda (Homem de terno) · voz `Homem_Jovem_boa`

- **Estado:** pronta (áudio importado) · 27 falas novas · 27 com áudio no jogo. Quem usa: Renji Kuroda.
- **Voz no ElevenLabs:** `Homem_Jovem_boa` · amostra: `docs/Personagens/Renji Kuroda - Homem com terno/Homem_Jovem_boa.mp3`.
- **Descrição curta:** Homem adulto jovem, voz grave e escura, quase sem melodia, lenta e controlada.
- **Faixa:** idade aparente ~32 · tom grave · ritmo lento · energia baixa · fala padrão (Tóquio).
- **Direção geral:** seco e exato, desprezo educado, nunca grita; o keigo cai quando perde; velocidade do jogo 4% acima (executivo).
- **Onde soltar os mp3:** `docs/Personagens/Renji Kuroda - Homem com terno/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [calmly] 契約です。負けたら退場。 | 契約です。負けたら退場。 | Keiyaku desu. Maketara taijō. | É contrato: perdeu, tá fora. | duel_start | 1 | não | 2,0 s (real 2,32) | seco, cada sílaba no lugar |
| `intro_2.mp3` | entrada | [dryly] 時は金なり。手短に済ませましょう。 | 時は金なり。手短に済ませましょう。 | Toki wa kane nari. Temijika ni sumasemashō. | Tempo é dinheiro. Vamos ser breves. | duel_start | 1 | não | 2,5 s (real 2,63) | olhando o relógio, entediado |
| `taunt_1.mp3` | provocação | [dryly] その走り、赤字ですね。 | その走り、赤字ですね。 | Sono hashiri, akaji desu ne. | Essa corrida só dá prejuízo. | behind_close pressing provoked | 1 | sim | 1,6 s (real 2,04) | desprezo educado |
| `taunt_2.mp3` | provocação | [coldly] 無駄な動きが多すぎます。 | 無駄な動きが多すぎます。 | Muda na ugoki ga ōsugimasu. | Movimento desperdiçado demais. | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 1 | não | 1,7 s (real 1,87) | crítica de auditor |
| `taunt_3.mp3` | provocação | [calmly] このコースは、私の資産です。 | このコースは、私の資産です。 | Kono kōsu wa, watashi no shisan desu. | Esta pista é patrimônio meu. | lead_pressured crash_given rival_close_pass provoked door_closed shove_given | 2 | não | 2,1 s (real 2,27) | posse tranquila, sem levantar a voz |
| `boost_1.mp3` | acelerada | [firmly] 投資の時間です。 | 投資の時間です。 | Tōshi no jikan desu. | Hora de investir. | boost rival_combo phase_two | 2 | não | 1,2 s (real 1,16) | decidido, frio |
| `pass_1.mp3` | ultrapassou | [calmly] 計算どおりです。 | 計算どおりです。 | Keisan dōri desu. | Exatamente como calculei. | overtake retake risk_taken | 1 | não | 1,2 s (real 1,24) | sem emoção nenhuma |
| `pass_2.mp3` | ultrapassou | [dryly] 追い越し車線は有料ですよ。 | 追い越し車線は有料ですよ。 | Oikoshi shasen wa yūryō desu yo. | A faixa de ultrapassagem é paga. | overtake retake given_way risk_taken | 1 | não | 2,0 s (real 2,21) | ironia de executivo |
| `passed_1.mp3` | foi ultrapassado | [quietly] …想定外ですね。 | …想定外ですね。 | …Sōteigai desu ne. | ...Isso não estava previsto. | overtaken | 1 | não | 1,6 s (real 1,47) | baixo, recalculando |
| `passed_2.mp3` | foi ultrapassado | [firmly] 一時的な損失だ。取り返す。 | 一時的な損失だ。取り返す。 | Ichijiteki na sonshitsu da. Torikaesu. | Prejuízo temporário. Eu recupero já. | overtaken | 2 | não | 2,3 s (real 2,46) | o keigo cai no fim: irritação escondida |
| `hit_1.mp3` | dano/batida | [coldly] 修理費は、そちらに請求します。 | 修理費は、そちらに請求します。 | Shūrihi wa, sochira ni seikyū shimasu. | A conta do conserto vai pra você. | crash_suffered crash_side cut_suffered | 2 | não | 2,2 s (real 2,23) | ameaça burocrática |
| `hit_2.mp3` | dano/batida | [annoyed] スーツに埃が…不愉快ですね。 | スーツに埃が…不愉快ですね。 | Sūtsu ni hokori ga… fuyukai desu ne. | Poeira no meu terno... desagradável. | traffic_hit heavy_damage blocked_traffic crash_side | 2 | não | 2,3 s (real 2,84) | nojo contido |
| `win_1.mp3` | vitória dele | [dryly] 予定どおりの結果です。 | 予定どおりの結果です。 | Yotei dōri no kekka desu. | Resultado dentro do previsto. | win | 1 | não | 1,6 s (real 1,67) | como quem fecha uma pasta |
| `win_2.mp3` | vitória dele | [coldly] あなたの評価は、重要度なし。 | あなたの評価は、重要度なし。 | Anata no hyōka wa, jūyōdo nashi. | Sua avaliação: sem importância. | win | 2 | sim | 2,1 s (real 2,62) | desprezo frio, devagar |
| `lose_1.mp3` | derrota dele | [quietly] …これは予算外だ。 | …これは予算外だ。 | …Kore wa yosangai da. | ...Isso não estava no orçamento. | lose | 1 | não | 1,6 s (real 1,47) | sem o keigo: a máscara cai |
| `lose_2.mp3` | derrota dele | [softly] 過ぎた季節は戻らない、か。 | 過ぎた季節は戻らない、か。 | Sugita kisetsu wa modoranai, ka. | A estação que passou não volta, hein. | lose | 1 | não | 1,8 s (real 2,08) | a frase da música, quase para si mesmo |
| `final_1.mp3` | ÚLTIMO CHEFE (abertura) | [coldly] あなたは、実に高くつく。 | あなたは、実に高くつく。 | Anata wa, jitsu ni takaku tsuku. | Você sai muito caro. | abertura do duelo | 2 | não | 1,7 s (real 2,62) | último chefe: frio, avaliando o jogador |
| `final_2.mp3` | ÚLTIMO CHEFE (abertura) | [dryly] ここから先は、役員専用です。 | ここから先は、役員専用です。 | Koko kara saki wa, yakuin sen'yō desu. | Daqui pra frente, só a diretoria. | abertura do duelo | 2 | não | 2,3 s (real 2,47) | último chefe: a porta do topo, ironia seca |
| `chase_1.mp3` | persegue (T-606) | [coldly] 逃げても、損をするだけです。 | 逃げても、損をするだけです。 | Nigete mo, son o suru dake desu. | Fugir só dá prejuízo. | chase_start | 1 | não | 1,8 s (real 2,59) | frio, tom de reunião |
| `chase_2.mp3` | persegue (T-606) | [dryly] 追跡を開始します。 | 追跡を開始します。 | Tsuiseki o kaishi shimasu. | Iniciando a perseguição. | chase_start | 1 | não | 1,5 s (real 1,53) | seco, como um anúncio |
| `contact_1.mp3` | voltou a encostar (T-606) | [calmly] 予定どおり、追いつきました。 | 予定どおり、追いつきました。 | Yotei dōri, oitsukimashita. | Como previsto, alcancei. | recovered_contact vanish_mirror | 1 | não | 1,8 s (real 1,88) | sem emoção, relatório |
| `contact_2.mp3` | voltou a encostar (T-606) | [coldly] ここから回収します。 | ここから回収します。 | Koko kara kaishū shimasu. | Agora eu recupero o investimento. | recovered_contact vanish_mirror | 2 | não | 1,5 s (real 1,55) | ameaça educada |
| `sign_1.mp3` | assinatura (T-606) | [dryly] あなたの手口は、分析済みです。 | あなたの手口は、分析済みです。 | Anata no teguchi wa, bunsekizumi desu. | O seu método já foi analisado. | adapt_noticed | 2 | não | 2,2 s (real 2,62) | seco, um degrau mais grave no fim |
| `sign_2.mp3` | assinatura (T-606) | [coldly] データは揃いました。 | データは揃いました。 | Dēta wa soroimashita. | Os dados estão completos. | adapt_noticed | 2 | não | 1,4 s (real 1,53) | frio, sentença |
| `horn_1.mp3` | buzina/farol (T-606) | [dryly] 雑音は、議事録に残しません。 | 雑音は、議事録に残しません。 | Zatsuon wa, gijiroku ni nokoshimasen. | Ruído não entra na ata. | horn_ignored horn_annoyed | 1 | não | 2,2 s (real 2,40) | ignora, ironia de escritório |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [dryly] また左ですか。想定内です。 | また左ですか。想定内です。 | Mata hidari desu ka. Sōteinai desu. | Esquerda de novo? Previsto. | adapt_left | 1 | não | 2,3 s (real 2,46) | monótono, sem surpresa |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [dryly] 右からですね。対策済みです。 | 右からですね。対策済みです。 | Migi kara desu ne. Taisakuzumi desu. | Pela direita, não é? Já tenho a resposta. | adapt_right | 1 | não | 2,1 s (real 2,10) | seco, confirma um item da pauta |

### `chefe_07` — Daichi Shirogane (Yakuza) · voz `Homem_voz_forte_centrada`

- **Estado:** pronta (áudio importado) · 28 falas novas · 28 com áudio no jogo. Quem usa: Daichi Shirogane.
- **Voz no ElevenLabs:** `Homem_voz_forte_centrada` · amostra: `docs/Personagens/Daichi Shirogane - Yakuza/Homem_voz_forte_centrada.mp3`.
- **Descrição curta:** Homem maduro, a voz mais grave e pesada, lenta, forte e centrada, desce muito no fim das frases.
- **Faixa:** idade aparente ~50 · tom grave · ritmo lento · energia média · fala padrão (Tóquio).
- **Direção geral:** lentíssimo, a ameaça quase sussurrada, um único grito curto; pitch e velocidade do jogo abaixo (o mais grave).
- **Onde soltar os mp3:** `docs/Personagens/Daichi Shirogane - Yakuza/voz/` (um arquivo por fala, com o nome da coluna *Arquivo*).

| Arquivo | Situação | Texto para colar (Eleven v3) | Japonês | Romaji | Legenda (pt-BR) | Gatilho | Int. | Forte | Dur. | Direção |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `intro_1.mp3` | entrada | [slowly] ここが、ワシの頂じゃ。 | ここが、ワシの頂じゃ。 | Koko ga, washi no itadaki ja. | Aqui é o meu topo. | duel_start | 1 | não | 1,8 s (real 2,69) | lentíssimo, voz que pesa |
| `intro_2.mp3` | entrada | [firmly] 仁義を通すなら、走りで語れ。 | 仁義を通すなら、走りで語れ。 | Jingi o tōsu nara, hashiri de katare. | Se tem honra, fala correndo. | duel_start | 2 | não | 2,4 s (real 2,50) | sentença, sem pressa |
| `taunt_1.mp3` | provocação | [coldly] 軽いのう。覚悟の重さが足らん。 | 軽いのう。覚悟の重さが足らん。 | Karui nō. Kakugo no omosa ga taran. | Leve demais. Falta peso na coragem. | behind_close pressing provoked adapt_noticed | 1 | sim | 2,5 s (real 2,46) | desprezo baixo |
| `taunt_2.mp3` | provocação | [firmly] このシロガネ丸、止められるか？ | このシロガネ丸、止められるか？ | Kono Shirogane-maru, tomerareru ka? | Consegue parar o Shirogane-maru? | lead_comfortable target_slow front_braking rival_crash rival_scrape punish_error | 2 | não | 2,1 s (real 2,54) | desafio tranquilo |
| `taunt_3.mp3` | provocação | [slowly] 黒い旅路に、終わりはないんじゃ。 | 黒い旅路に、終わりはないんじゃ。 | Kuroi tabiji ni, owari wa nai n ja. | A viagem negra não tem fim. | lead_pressured crash_given rival_close_pass provoked door_closed shove_given | 1 | não | 2,3 s (real 2,67) | a frase da música, quase sussurrada |
| `boost_1.mp3` | acelerada | [firmly] 退け。王の道じゃ！ | 退け。王の道じゃ！ | Doke. Ō no michi ja! | Sai. É a estrada do rei! | boost rival_combo | 3 | não | 1,4 s (real 1,78) | o único grito dele, curto e grave |
| `pass_1.mp3` | ultrapassou | [calmly] 道を譲るのも、礼儀じゃ。 | 道を譲るのも、礼儀じゃ。 | Michi o yuzuru no mo, reigi ja. | Dar passagem também é educação. | overtake retake risk_taken | 1 | não | 1,9 s (real 2,11) | calma de quem manda |
| `pass_2.mp3` | ultrapassou | [coldly] ワシの背中が、お前の限界じゃ。 | ワシの背中が、お前の限界じゃ。 | Washi no senaka ga, omae no genkai ja. | As minhas costas são o seu limite. | overtake retake given_way risk_taken | 2 | não | 2,4 s (real 2,92) | frio, ameaçador |
| `passed_1.mp3` | foi ultrapassado | [quietly] ほう…やるのう。 | ほう…やるのう。 | Hō… yaru nō. | Hmm... nada mal. | overtaken | 1 | não | 1,3 s (real 1,60) | interesse genuíno, grave |
| `passed_2.mp3` | foi ultrapassado | [threatening] 調子に乗るなよ、若いの。 | 調子に乗るなよ、若いの。 | Chōshi ni noru na yo, wakai no. | Não se empolga, jovem. | overtaken | 2 | não | 1,9 s (real 2,02) | ameaça baixa, devagar |
| `hit_1.mp3` | dano/batida | [coldly] ワシに当てたな…ケジメじゃ。 | ワシに当てたな…ケジメじゃ。 | Washi ni ateta na… kejime ja. | Bateu em mim... vai pagar por isso. | crash_suffered crash_side cut_suffered | 2 | não | 2,0 s (real 2,23) | frio como gelo, sem gritar |
| `hit_2.mp3` | dano/batida | [chuckles] 傷は勲章じゃ。効かんのう。 | 傷は勲章じゃ。効かんのう。 | Kizu wa kunshō ja. Kikan nō. | Cicatriz é medalha. Nem senti. | traffic_hit heavy_damage blocked_traffic crash_side | 1 | não | 2,4 s (real 2,42) | risada curta e grave |
| `win_1.mp3` | vitória dele | [slowly] これが王の走りじゃ。帰れ。 | これが王の走りじゃ。帰れ。 | Kore ga ō no hashiri ja. Kaere. | Isso é correr como rei. Vai embora. | win | 2 | não | 2,1 s (real 2,33) | veredito, pausa antes do kaere |
| `win_2.mp3` | vitória dele | [dryly] キツネに言え。まだ早いとな。 | キツネに言え。まだ早いとな。 | Kitsune ni ie. Mada hayai to na. | Diz pra raposa: ainda é cedo. | win | 1 | não | 2,1 s (real 2,50) | recado ao Oyassan, desdém |
| `lose_1.mp3` | derrota dele | [quietly] 道は、誰にでも教えるんじゃのう。 | 道は、誰にでも教えるんじゃのう。 | Michi wa, dare ni demo oshieru n ja nō. | A estrada ensina qualquer um, hein. | lose | 1 | não | 2,4 s (real 2,81) | reflexivo, baixo |
| `lose_2.mp3` | derrota dele | [softly] 借りは返したと、伝えい。 | 借りは返したと、伝えい。 | Kari wa kaeshita to, tsutaei. | Diz a ele que a dívida tá paga. | lose | 1 | não | 1,9 s (real 2,26) | respeito, quase sorrindo |
| `final_1.mp3` | ÚLTIMO CHEFE (abertura) | [slowly] 最後の王じゃ。覚悟はええか。 | 最後の王じゃ。覚悟はええか。 | Saigo no ō ja. Kakugo wa ee ka. | Sou o último rei. Está pronto? | abertura do duelo | 2 | não | 2,2 s (real 2,48) | último chefe: solene, cada palavra pesa |
| `final_2.mp3` | ÚLTIMO CHEFE (abertura) | [firmly] 王朝は、ワシそのものじゃ。 | 王朝は、ワシそのものじゃ。 | Ōchō wa, washi sono mono ja. | A Dinastia sou eu. | abertura do duelo | 3 | não | 1,9 s (real 2,19) | último chefe: a frase mais forte do jogo, grave e lenta |
| `chase_1.mp3` | persegue (T-606) | [slowly] 逃げ切れると思うたか。 | 逃げ切れると思うたか。 | Nigekireru to omōta ka. | Achou que ia escapar? | chase_start | 2 | não | 1,6 s (real 2,00) | devagar, voz de sentença |
| `chase_2.mp3` | persegue (T-606) | [threatening] ワシからは、逃げられん。 | ワシからは、逃げられん。 | Washi kara wa, nigeraren. | De mim ninguém foge. | chase_start | 2 | não | 1,6 s (real 2,06) | grave e baixo, ameaça calma |
| `contact_1.mp3` | voltou a encostar (T-606) | [coldly] 追いついたぞ。覚悟せい。 | 追いついたぞ。覚悟せい。 | Oitsuita zo. Kakugo sei. | Te alcancei. Prepare-se. | recovered_contact vanish_mirror | 2 | não | 1,8 s (real 1,93) | frio, pausa no meio |
| `contact_2.mp3` | voltou a encostar (T-606) | [chuckles] 背中が震えとるのう。 | 背中が震えとるのう。 | Senaka ga furuetoru nō. | As suas costas estão tremendo. | recovered_contact vanish_mirror | 2 | não | 1,9 s (real 1,78) | ri baixo, intimida |
| `sign_1.mp3` | assinatura (T-606) | [slowly] 遊びは終わりじゃ。 | 遊びは終わりじゃ。 | Asobi wa owari ja. | A brincadeira acabou. | phase_two | 3 | não | 1,2 s (real 1,60) | muito devagar, a segunda fase começa aqui |
| `sign_2.mp3` | assinatura (T-606) | [firmly] ここからが、本当の王の道じゃ。 | ここからが、本当の王の道じゃ。 | Koko kara ga, hontō no ō no michi ja. | Agora começa o verdadeiro caminho do rei. | phase_two | 3 | não | 2,4 s (real 3,02) | firme, cada palavra pesa |
| `horn_1.mp3` | buzina/farol (T-606) | [threatening] クラクションか…いい度胸じゃ。 | クラクションか…いい度胸じゃ。 | Kurakushon ka… ii dokyō ja. | Buzina? Que coragem. | horn_annoyed | 3 | não | 2,1 s (real 2,40) | pausa longa, depois a ameaça |
| `horn_2.mp3` | buzina/farol (T-606) | [coldly] 吠えるだけなら、犬でもできる。 | 吠えるだけなら、犬でもできる。 | Hoeru dake nara, inu demo dekiru. | Latir até cachorro sabe. | horn_ignored | 2 | não | 2,1 s (real 2,02) | gelado, na segunda fase nada o abala |
| `adapt_1.mp3` | aprendeu o seu lado (T-606) | [slowly] また左か。見えとるぞ。 | また左か。見えとるぞ。 | Mata hidari ka. Mietoru zo. | Esquerda de novo. Estou vendo. | adapt_left | 2 | não | 1,8 s (real 2,21) | calmo, olha pelo retrovisor |
| `adapt_2.mp3` | aprendeu o seu lado (T-606) | [slowly] 右から来るのは、お見通しじゃ。 | 右から来るのは、お見通しじゃ。 | Migi kara kuru no wa, omitōshi ja. | Que vem pela direita, eu já sei. | adapt_right | 2 | não | 2,1 s (real 2,73) | sentença, sem pressa |

## Vozes da disputa (T-606): 13 gatilhos novos e 64 falas novas dos chefes

Só tocam com o interruptor **`ritmo_disputa`** ligado (Opções > Avançado > "Economia nova (teste)"): é o cérebro de disputa do rival que decide. Desligado, nenhuma destas falas toca e as vozes são as de antes. A voz nunca muda a corrida (teste `test_corrida_vozes_t606`). Regras de sempre: 8 s entre falas do mesmo rival, uma fala por vez, chance por gatilho (`voice_rules.tres`).

Fontes: falas dos chefes em `tools/falas_chefes_t606.py` (somadas em `tools/falas_chefes_t394.py`); gatilhos do banco em `tools/gen_voice_data_t276.py`. Áudio gerado no ElevenLabs (eleven_v3, voz de cada chefe), 1.713 créditos (`docs/audio_falas_chefes_t422/ledger.json`).

### Os 13 gatilhos

| Gatilho | Quando toca | Chance | Quem tem fala própria |
| --- | --- | --- | --- |
| `chase_start` | você abriu mais de 40 m na frente dele e ele vai atrás (no máximo a cada 20 s) | 70% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `recovered_contact` | ele tinha te perdido (mais de 60 m por 3 s) e voltou a colar (menos de 15 m) | 80% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `door_closed` | ele fechou a faixa por onde você vinha (estado Defender) | 60% | Daigo Tanaka |
| `vanish_mirror` | ele entrou no seu vácuo, colado atrás de você na mesma faixa | 50% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `shove_given` | encostou de lado em você sendo pelo menos 15% mais pesado (contato da física, ≥ 1,5 m/s) | 80% | Takeshi Mori |
| `risk_taken` | te passou numa curva arriscando (5% ou mais acima da velocidade segura) | 70% | Ren Kurogane |
| `punish_error` | atacou logo depois de um erro seu (batida, escape, freada tarde) | 80% | Miyuki Kanzaki |
| `adapt_noticed` | percebeu um padrão seu (buzina demais, troca brusca, ataque demais) | 100% | Renji Kuroda |
| `adapt_left` | percebeu que você sempre passa pela esquerda (avisa ANTES de reagir) | 100% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `adapt_right` | percebeu que você sempre passa pela direita (avisa ANTES de reagir) | 100% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `phase_two` | Daichi muda de postura aos 60% do trecho (uma vez por corrida, espera o canal livre) | 100% | Daichi Shirogane |
| `horn_annoyed` | você buzinou/farolou perto e ele se irrita (temperamento esquentado ou provocador) | 70% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |
| `horn_ignored` | você buzinou/farolou perto e ele finge que não ouviu (frio ou preciso) | 50% | Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki, Renji Kuroda, Daichi Shirogane |

**Assinatura de cada chefe** (falas `sign_*`): Daigo `door_closed` (fecha a porta), Reika Nakamura `vanish_mirror` (some do retrovisor), Takeshi `shove_given` (empurra), Ren `risk_taken` (passa no risco), Miyuki `punish_error` (pune o seu erro), Renji `adapt_noticed` ("já entendi você"), Daichi `phase_two` (segunda fase aos 60%). Gatilho sem fala própria do chefe usa uma fala parecida que ele já tem (`GENERIC` em `tools/falas_chefes_t606.py`, sem áudio novo).

### Vozes do banco (rivais comuns e jogador): falas que já existem respondem aos gatilhos novos

| Fala do banco | Português | Forte | Gatilhos novos |
| --- | --- | --- | --- |
| 01 | Sai da frente! | sim | `chase_start` |
| 04 | Com licença, vou passar. | não | `chase_start` |
| 07 | Tá de brincadeira?! | sim | `horn_annoyed` |
| 10 | Some daqui! | sim | `door_closed`, `vanish_mirror`, `horn_annoyed` |
| 11 | Se atrapalhar, eu esmago! | sim | `recovered_contact`, `door_closed` |
| 12 | Você é lento! | sim | `shove_given`, `risk_taken`, `punish_error`, `horn_ignored` |
| 15 | Beleza, vem! | não | `recovered_contact`, `door_closed`, `vanish_mirror`, `shove_given`, `adapt_noticed`, `adapt_left`, `adapt_right`, `phase_two`, `horn_annoyed` |
| 16 | Haha, bem feito! | sim | `shove_given` |
| 17 | Foi mal, vou na frente. | não | `risk_taken`, `punish_error`, `horn_ignored` |
| 18 | Tão lento que nem dá conversa. | sim | `horn_ignored` |
| 19 | A estrada é minha! | sim | `door_closed` |
| 20 | Vamos nessa! | não | `phase_two` |
| 21 | Já acabou? | sim | `punish_error`, `adapt_noticed`, `adapt_left`, `adapt_right`, `horn_ignored` |
| 22 | Espera, seu...! | sim | `chase_start`, `vanish_mirror` |
| 27 | Deixa passar, tô com pressa. | não | `chase_start` |
| 28 | Abre caminho, vou mostrar a alma do Dekotora! | não | `risk_taken`, `phase_two` |
| 29 | Tá com medo? | sim | `recovered_contact`, `punish_error`, `adapt_noticed`, `adapt_left`, `adapt_right`, `horn_annoyed` |

### As 64 falas novas dos chefes (texto exato, arquivo e duração)

Arquivo no jogo: `game/assets/audio/voices/<voz>/<voz>_<id>.ogg`. Japonês **pendente de revisão de nativo** (`docs/REVISAO_JAPONES.md`, seção 5). Direção de interpretação e o resto das falas de cada chefe: seção "As 7 vozes dos chefes" acima.

| Voz | Chefe | Id | Situação | Gatilho | Texto para colar (Eleven v3) | Romaji | Legenda (pt-BR) | Dur. alvo | Dur. real |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `chefe_01` | Daigo Tanaka | `chase_1` | persegue (T-606) | chase_start | [shouting] 逃がさへんで、待たんかい！ | Nigasahen de, matan kai! | Não vai fugir, espera aí! | 1,6 s | 1,91 s |
| `chefe_01` | Daigo Tanaka | `chase_2` | persegue (T-606) | chase_start | [determined] オレの龍は、獲物を逃がさへん！ | Ore no ryū wa, emono o nigasahen! | O meu dragão não deixa a presa fugir! | 2,1 s | 2,60 s |
| `chefe_01` | Daigo Tanaka | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [laughs] ほら、追いついたで！ | Hora, oitsuita de! | Viu? Te alcancei! | 1,6 s | 2,42 s |
| `chefe_01` | Daigo Tanaka | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [mockingly] 背中、丸見えやで！ | Senaka, marumie ya de! | Tô vendo as suas costas! | 1,4 s | 2,23 s |
| `chefe_01` | Daigo Tanaka | `sign_1` | assinatura (T-606) | door_closed | [firmly] ここは通行止めや！ | Koko wa tsūkōdome ya! | Aqui tá fechado! | 1,4 s | 1,45 s |
| `chefe_01` | Daigo Tanaka | `sign_2` | assinatura (T-606) | door_closed | [laughs] 扉は閉めたで、残念！ | Tobira wa shimeta de, zannen! | Fechei a porta, que pena! | 2,1 s | 2,63 s |
| `chefe_01` | Daigo Tanaka | `horn_1` | buzina/farol (T-606) | horn_ignored horn_annoyed | [laughs] そんなクラクション、効かへんわ！ | Sonna kurakushon, kikahen wa! | Essa buzina não me assusta! | 2,2 s | 3,21 s |
| `chefe_01` | Daigo Tanaka | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [mockingly] また左か？読めとるで！ | Mata hidari ka? Yometoru de! | De novo pela esquerda? Já saquei! | 1,7 s | 2,25 s |
| `chefe_01` | Daigo Tanaka | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [mockingly] 右ばっかりやな、ワンパターンや！ | Migi bakkari ya na, wanpatān ya! | Sempre pela direita, que manjado! | 2,1 s | 2,31 s |
| `chefe_02` | Reika Nakamura | `chase_1` | persegue (T-606) | chase_start | [mischievously] 逃げても無駄だよ？ | Nigete mo muda da yo? | Fugir não adianta, sabia? | 1,1 s | 1,47 s |
| `chefe_02` | Reika Nakamura | `chase_2` | persegue (T-606) | chase_start | [shouting] ちょっと、待ちなさいよ！ | Chotto, machinasai yo! | Ei, espera aí! | 1,4 s | 1,84 s |
| `chefe_02` | Reika Nakamura | `contact_1` | voltou a encostar (T-606) | recovered_contact | [laughs] 見ーつけた！ | Mītsuketa! | Achei você! | 1,1 s | 1,75 s |
| `chefe_02` | Reika Nakamura | `contact_2` | voltou a encostar (T-606) | recovered_contact | [whispers] ほら、すぐ後ろにいるよ。 | Hora, sugu ushiro ni iru yo. | Olha, tô logo atrás. | 1,6 s | 2,02 s |
| `chefe_02` | Reika Nakamura | `sign_1` | assinatura (T-606) | vanish_mirror | [whispers] ミラーから消えてあげる。 | Mirā kara kiete ageru. | Vou sumir do seu retrovisor. | 1,5 s | 1,83 s |
| `chefe_02` | Reika Nakamura | `sign_2` | assinatura (T-606) | vanish_mirror | [mischievously] 鬼火は背後から来るの。 | Onibi wa haigo kara kuru no. | O fogo-fátuo vem por trás. | 1,6 s | 2,04 s |
| `chefe_02` | Reika Nakamura | `horn_1` | buzina/farol (T-606) | horn_annoyed horn_ignored | [angry] うるさい！耳障りなんだけど！ | Urusai! Mimizawari nan da kedo! | Que barulho! Que irritante! | 2,1 s | 2,31 s |
| `chefe_02` | Reika Nakamura | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [mockingly] また左？バレバレだよ。 | Mata hidari? Barebare da yo. | De novo pela esquerda? Tá na cara. | 1,7 s | 2,11 s |
| `chefe_02` | Reika Nakamura | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [mockingly] 右ばっかり。つまんない！ | Migi bakkari. Tsumannai! | Só pela direita. Que tédio! | 1,7 s | 2,00 s |
| `chefe_03` | Takeshi Mori | `chase_1` | persegue (T-606) | chase_start | [chuckles] 逃げ足は速いのう。 | Nigeashi wa hayai nō. | Rápido pra fugir, hein. | 1,7 s | 1,99 s |
| `chefe_03` | Takeshi Mori | `chase_2` | persegue (T-606) | chase_start | [firmly] 待て待て、まだ走れるぞ！ | Mate mate, mada hashireru zo! | Espera, ainda tenho fôlego! | 1,7 s | 2,11 s |
| `chefe_03` | Takeshi Mori | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [laughs] ほっほ、追いついたわい！ | Hohho, oitsuita wai! | Ho-ho, te alcancei! | 1,9 s | 2,21 s |
| `chefe_03` | Takeshi Mori | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [warmly] 年寄りをなめるでないぞ。 | Toshiyori o nameru de nai zo. | Não subestime um velho. | 1,7 s | 1,59 s |
| `chefe_03` | Takeshi Mori | `sign_1` | assinatura (T-606) | shove_given | [laughs] どすこい！重さが違うわい！ | Dosukoi! Omosa ga chigau wai! | Dosukoi! O peso é outro! | 2,3 s | 2,94 s |
| `chefe_03` | Takeshi Mori | `sign_2` | assinatura (T-606) | shove_given | [shouting] 鉄龍丸の体当たりじゃ！ | Tetsuryū-maru no taiatari ja! | Trombada do Tetsuryū-maru! | 1,8 s | 2,04 s |
| `chefe_03` | Takeshi Mori | `horn_1` | buzina/farol (T-606) | horn_annoyed horn_ignored | [annoyed] やかましいのう、若いの！ | Yakamashii nō, wakai no! | Que barulheira, jovem! | 1,7 s | 2,04 s |
| `chefe_03` | Takeshi Mori | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [chuckles] また左か。読めとるわい。 | Mata hidari ka. Yometoru wai. | De novo pela esquerda. Já sei. | 2,2 s | 2,06 s |
| `chefe_03` | Takeshi Mori | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [chuckles] 右ばかりじゃのう、ふむ。 | Migi bakari ja nō, fumu. | Sempre pela direita, hmm. | 1,9 s | 2,17 s |
| `chefe_04` | Ren Kurogane | `chase_1` | persegue (T-606) | chase_start | [excited] 逃がすかよ、追いつくぜ！ | Nigasu ka yo, oitsuku ze! | Não vai fugir, eu te alcanço! | 1,5 s | 2,04 s |
| `chefe_04` | Ren Kurogane | `chase_2` | persegue (T-606) | chase_start | [laughs] 鬼ごっこ？乗ったぜ！ | Onigokko? Notta ze! | Pega-pega? Tô dentro! | 1,7 s | 3,37 s |
| `chefe_04` | Ren Kurogane | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [excited] はい、追いついたー！ | Hai, oitsuitā! | Pronto, alcancei! | 1,3 s | 1,52 s |
| `chefe_04` | Ren Kurogane | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [confident] 背中、もらったぜ。 | Senaka, moratta ze. | As suas costas são minhas. | 1,3 s | 1,76 s |
| `chefe_04` | Ren Kurogane | `sign_1` | assinatura (T-606) | risk_taken | [shouting] ギリギリ最高ォ！ | Girigiri saikō! | No limite é demais! | 1,1 s | 1,81 s |
| `chefe_04` | Ren Kurogane | `sign_2` | assinatura (T-606) | risk_taken | [laughs] 今の見た？ノーブレーキだぜ！ | Ima no mita? Nō burēki da ze! | Viu essa? Sem freio! | 2,2 s | 3,17 s |
| `chefe_04` | Ren Kurogane | `horn_1` | buzina/farol (T-606) | horn_annoyed horn_ignored | [angry] うっせえ！ビビるかよ！ | Ussē! Biburu ka yo! | Fica quieto! Não tenho medo! | 1,4 s | 1,68 s |
| `chefe_04` | Ren Kurogane | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [mockingly] また左？ワンパターンじゃん！ | Mata hidari? Wanpatān jan! | De novo pela esquerda? Manjado! | 1,9 s | 2,23 s |
| `chefe_04` | Ren Kurogane | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [mockingly] 右から来んの、バレてるって！ | Migi kara kun no, bareteru tte! | Vem pela direita, eu já saquei! | 1,9 s | 2,09 s |
| `chefe_05` | Miyuki Kanzaki | `chase_1` | persegue (T-606) | chase_start | [calmly] お待ちやす、踊りはまだどす。 | Omachiyasu, odori wa mada dosu. | Espere, a dança ainda não acabou. | 2,0 s | 1,92 s |
| `chefe_05` | Miyuki Kanzaki | `chase_2` | persegue (T-606) | chase_start | [sweetly] そない急いで、どこ行かはるの？ | Sonai isoide, doko ikaharu no? | Com tanta pressa, vai aonde? | 2,1 s | 2,23 s |
| `chefe_05` | Miyuki Kanzaki | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [softly] ほら、すぐお隣どすえ。 | Hora, sugu otonari dosu e. | Olha, estou bem ao lado. | 1,7 s | 2,02 s |
| `chefe_05` | Miyuki Kanzaki | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [teasing] 追いつきましたえ。 | Oitsukimashita e. | Alcancei. | 1,2 s | 1,29 s |
| `chefe_05` | Miyuki Kanzaki | `sign_1` | assinatura (T-606) | punish_error | [coldly] その隙、いただきます。 | Sono suki, itadakimasu. | Essa brecha é minha. | 1,6 s | 1,96 s |
| `chefe_05` | Miyuki Kanzaki | `sign_2` | assinatura (T-606) | punish_error | [coldly] 間違えはりましたな。 | Machigae harimashita na. | Errou, não foi? | 1,4 s | 1,65 s |
| `chefe_05` | Miyuki Kanzaki | `horn_1` | buzina/farol (T-606) | horn_ignored horn_annoyed | [calmly] 騒がしいお方やこと。 | Sawagashii okata ya koto. | Que pessoa barulhenta. | 1,6 s | 1,77 s |
| `chefe_05` | Miyuki Kanzaki | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [softly] また左どすか。覚えましたえ。 | Mata hidari dosu ka. Oboemashita e. | Pela esquerda de novo? Já aprendi. | 2,3 s | 2,44 s |
| `chefe_05` | Miyuki Kanzaki | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [softly] 右がお好きなんどすな。 | Migi ga osuki nan dosu na. | Gosta mesmo da direita. | 1,6 s | 1,76 s |
| `chefe_06` | Renji Kuroda | `chase_1` | persegue (T-606) | chase_start | [coldly] 逃げても、損をするだけです。 | Nigete mo, son o suru dake desu. | Fugir só dá prejuízo. | 1,8 s | 2,59 s |
| `chefe_06` | Renji Kuroda | `chase_2` | persegue (T-606) | chase_start | [dryly] 追跡を開始します。 | Tsuiseki o kaishi shimasu. | Iniciando a perseguição. | 1,5 s | 1,53 s |
| `chefe_06` | Renji Kuroda | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [calmly] 予定どおり、追いつきました。 | Yotei dōri, oitsukimashita. | Como previsto, alcancei. | 1,8 s | 1,88 s |
| `chefe_06` | Renji Kuroda | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [coldly] ここから回収します。 | Koko kara kaishū shimasu. | Agora eu recupero o investimento. | 1,5 s | 1,55 s |
| `chefe_06` | Renji Kuroda | `sign_1` | assinatura (T-606) | adapt_noticed | [dryly] あなたの手口は、分析済みです。 | Anata no teguchi wa, bunsekizumi desu. | O seu método já foi analisado. | 2,2 s | 2,62 s |
| `chefe_06` | Renji Kuroda | `sign_2` | assinatura (T-606) | adapt_noticed | [coldly] データは揃いました。 | Dēta wa soroimashita. | Os dados estão completos. | 1,4 s | 1,53 s |
| `chefe_06` | Renji Kuroda | `horn_1` | buzina/farol (T-606) | horn_ignored horn_annoyed | [dryly] 雑音は、議事録に残しません。 | Zatsuon wa, gijiroku ni nokoshimasen. | Ruído não entra na ata. | 2,2 s | 2,40 s |
| `chefe_06` | Renji Kuroda | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [dryly] また左ですか。想定内です。 | Mata hidari desu ka. Sōteinai desu. | Esquerda de novo? Previsto. | 2,3 s | 2,46 s |
| `chefe_06` | Renji Kuroda | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [dryly] 右からですね。対策済みです。 | Migi kara desu ne. Taisakuzumi desu. | Pela direita, não é? Já tenho a resposta. | 2,1 s | 2,10 s |
| `chefe_07` | Daichi Shirogane | `chase_1` | persegue (T-606) | chase_start | [slowly] 逃げ切れると思うたか。 | Nigekireru to omōta ka. | Achou que ia escapar? | 1,6 s | 2,00 s |
| `chefe_07` | Daichi Shirogane | `chase_2` | persegue (T-606) | chase_start | [threatening] ワシからは、逃げられん。 | Washi kara wa, nigeraren. | De mim ninguém foge. | 1,6 s | 2,06 s |
| `chefe_07` | Daichi Shirogane | `contact_1` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [coldly] 追いついたぞ。覚悟せい。 | Oitsuita zo. Kakugo sei. | Te alcancei. Prepare-se. | 1,8 s | 1,93 s |
| `chefe_07` | Daichi Shirogane | `contact_2` | voltou a encostar (T-606) | recovered_contact vanish_mirror | [chuckles] 背中が震えとるのう。 | Senaka ga furuetoru nō. | As suas costas estão tremendo. | 1,9 s | 1,78 s |
| `chefe_07` | Daichi Shirogane | `sign_1` | assinatura (T-606) | phase_two | [slowly] 遊びは終わりじゃ。 | Asobi wa owari ja. | A brincadeira acabou. | 1,2 s | 1,60 s |
| `chefe_07` | Daichi Shirogane | `sign_2` | assinatura (T-606) | phase_two | [firmly] ここからが、本当の王の道じゃ。 | Koko kara ga, hontō no ō no michi ja. | Agora começa o verdadeiro caminho do rei. | 2,4 s | 3,02 s |
| `chefe_07` | Daichi Shirogane | `horn_1` | buzina/farol (T-606) | horn_annoyed | [threatening] クラクションか…いい度胸じゃ。 | Kurakushon ka… ii dokyō ja. | Buzina? Que coragem. | 2,1 s | 2,40 s |
| `chefe_07` | Daichi Shirogane | `horn_2` | buzina/farol (T-606) | horn_ignored | [coldly] 吠えるだけなら、犬でもできる。 | Hoeru dake nara, inu demo dekiru. | Latir até cachorro sabe. | 2,1 s | 2,02 s |
| `chefe_07` | Daichi Shirogane | `adapt_1` | aprendeu o seu lado (T-606) | adapt_left | [slowly] また左か。見えとるぞ。 | Mata hidari ka. Mietoru zo. | Esquerda de novo. Estou vendo. | 1,8 s | 2,21 s |
| `chefe_07` | Daichi Shirogane | `adapt_2` | aprendeu o seu lado (T-606) | adapt_right | [slowly] 右から来るのは、お見通しじゃ。 | Migi kara kuru no wa, omitōshi ja. | Que vem pela direita, eu já sei. | 2,1 s | 2,73 s |

Total: 64 falas novas.

## ⏳ Vozes de rival comum — PROVISÓRIO (aguardando o Marco)

Tudo nesta parte é **rascunho**: o Marco vai ajustar os áudios e dizer qual voz é de quem; só então as falas próprias de cada voz serão escritas (com o registro e o dialeto dela). Até lá:
- "Pensada para" é só o personagem que inspirou a descrição, **não** é atribuição. Quem decide é o seletor de voz da ficha (Modo Criador).
- O perfil usa o **texto base** do banco de 30 falas (prompt 18; o arquétipo educado usa o keigo que já existia). Textos e arquivos de cada fala: `docs/audio_vozes_t375.csv`.
- Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg` (também vale `<voz>/<fala>.ogg`). Sem arquivo = legenda sem som, nunca erro.

### Banco dos rivais comuns (podem repartir)

#### ⏳ `rival_01` — PROVISÓRIO · voz de rival comum · homem, 24 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 24-year-old Japanese young man from the Saitama suburbs, mid-range ragged voice, slurred fast delinquent slang, hot-headed. Native Japanese.`
- **Descrição em português:** Rapaz japonês de 24 anos do subúrbio de Saitama, voz média rasgada, fala embolada e rápida, esquentado.
- **Faixa:** idade 24 (jovem) · tom médio · ritmo rápido · dialeto padrão (Tóquio) · arquétipo yankii
- **Pós-processamento no jogo:** pitch 1,02 · velocidade 1,05 (no máximo ±10%)
- **Direção de interpretação:** rápido e embolado, grito curto, sem polidez. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 03, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 23, 24, 25, 27, 28, 30

#### ⏳ `rival_02` — PROVISÓRIO · voz de rival comum · mulher, 28 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 28-year-old Japanese woman, firm projecting contralto, a truck driver who runs the convoy radio, direct and self-assured. Native Japanese, natural speaking voice.`
- **Descrição em português:** Mulher japonesa de 28 anos, contralto firme e projetado, caminhoneira que manda no rádio do comboio, segura e direta.
- **Faixa:** idade 28 (adulto(a)) · tom grave · ritmo médio · dialeto padrão (Tóquio) · arquétipo durona
- **Pós-processamento no jogo:** pitch 0,98 · velocidade 1,00 (no máximo ±10%)
- **Direção de interpretação:** voz que manda, projeta, confiante. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 03, 04, 06, 07, 08, 09, 10, 12, 13, 15, 16, 17, 20, 21, 23, 24, 25, 26, 27, 28, 29, 30

#### ⏳ `rival_03` — PROVISÓRIO · voz de rival comum · homem, 45 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 45-year-old Japanese man from northern Japan, low calm voice, slow speech with a light Tohoku accent, a long-haul trucker. Native Tohoku speaker.`
- **Descrição em português:** Homem japonês de 45 anos do norte do Japão, voz grave e calma, fala devagar com sotaque de Tōhoku (zūzū-ben leve), caminhoneiro de longa distância.
- **Faixa:** idade 45 (adulto(a)) · tom grave · ritmo lento · dialeto Tōhoku · arquétipo veterano
- **Pós-processamento no jogo:** pitch 0,97 · velocidade 0,95 (no máximo ±10%)
- **Direção de interpretação:** calmo e firme, sotaque leve (revisão de nativo). Duração-alvo das falas do banco: 0,6 a 2,5 s.
- **Dialeto:** as falas próprias desta voz precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 04, 05, 06, 07, 10, 11, 12, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 30

#### ⏳ `rival_04` — PROVISÓRIO · voz de rival comum · mulher, 19 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 19-year-old Japanese girl, high quick voice, laughs at everything, sing-song teasing. Native Japanese, not childish.`
- **Descrição em português:** Garota japonesa de 19 anos, voz aguda e rápida, ri de tudo, provoca cantando.
- **Faixa:** idade 19 (jovem) · tom agudo · ritmo rápido · dialeto padrão (Tóquio) · arquétipo debochado
- **Pós-processamento no jogo:** pitch 1,05 · velocidade 1,06 (no máximo ±10%)
- **Direção de interpretação:** deboche cantado, risadinha. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 04, 06, 07, 08, 09, 10, 12, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30

#### ⏳ `rival_05` — PROVISÓRIO · voz de rival comum · homem, 33 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 33-year-old Japanese man, former office worker turned truck driver, clean mid-range voice, cold ironic polite keigo. Native Japanese.`
- **Descrição em português:** Homem japonês de 33 anos, ex-assalariado que virou caminhoneiro, voz média e limpa, keigo frio e irônico.
- **Faixa:** idade 33 (adulto(a)) · tom médio · ritmo médio · dialeto padrão (Tóquio) · arquétipo educado
- **Pós-processamento no jogo:** pitch 1,00 · velocidade 0,98 (no máximo ±10%)
- **Direção de interpretação:** educado na superfície, ironia no tom. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 03, 04, 05, 09, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 23, 24, 25, 26, 27, 28, 29, 30

#### ⏳ `rival_06` — PROVISÓRIO · voz de rival comum · homem, 55 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 55-year-old Japanese man from Fukuoka, deep warm voice, laughs loudly, Hakata dialect. Native Kyushu speaker.`
- **Descrição em português:** Homem japonês de 55 anos de Fukuoka, voz grave e calorosa, ri alto, dialeto de Hakata (-tai, -to, -bai).
- **Faixa:** idade 55 (veterano(a)) · tom grave · ritmo médio · dialeto Hakata (Fukuoka) · arquétipo durona
- **Pós-processamento no jogo:** pitch 0,97 · velocidade 1,00 (no máximo ±10%)
- **Direção de interpretação:** caloroso e mandão, dialeto de Hakata (revisão de nativo). Duração-alvo das falas do banco: 0,6 a 2,5 s.
- **Dialeto:** as falas próprias desta voz precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 03, 04, 06, 07, 08, 09, 10, 12, 13, 15, 16, 17, 20, 21, 23, 24, 25, 26, 27, 28, 29, 30

#### ⏳ `rival_07` — PROVISÓRIO · voz de rival comum · mulher, 42 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 42-year-old Japanese woman, mid-range slightly tired voice, experienced and patient, unhurried. Native Japanese.`
- **Descrição em português:** Mulher japonesa de 42 anos, voz média, um pouco cansada, experiente e paciente, fala pausada.
- **Faixa:** idade 42 (adulto(a)) · tom médio · ritmo lento · dialeto padrão (Tóquio) · arquétipo veterano
- **Pós-processamento no jogo:** pitch 0,99 · velocidade 0,95 (no máximo ±10%)
- **Direção de interpretação:** pausada, autoridade sem gritar. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 04, 05, 06, 07, 10, 11, 12, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 30

#### ⏳ `rival_08` — PROVISÓRIO · voz de rival comum · homem, 20 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 20-year-old Japanese young man from Osaka, high voice, joker, very fast Kansai-ben, laughs at his own jokes. Native Kansai speaker.`
- **Descrição em português:** Rapaz japonês de 20 anos de Osaka, voz aguda, piadista, fala kansai-ben muito rápido, ri das próprias piadas.
- **Faixa:** idade 20 (jovem) · tom agudo · ritmo rápido · dialeto Kansai (Osaka) · arquétipo debochado
- **Pós-processamento no jogo:** pitch 1,05 · velocidade 1,06 (no máximo ±10%)
- **Direção de interpretação:** comediante rápido, kansai-ben (revisão de nativo). Duração-alvo das falas do banco: 0,6 a 2,5 s.
- **Dialeto:** as falas próprias desta voz precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 04, 06, 07, 08, 09, 10, 12, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30

#### ⏳ `rival_09` — PROVISÓRIO · voz de rival comum · mulher, 23 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 23-year-old Japanese woman from Nagoya, mid-range rough voice, quarrelsome, Nagoya dialect. Native Japanese.`
- **Descrição em português:** Mulher japonesa de 23 anos de Nagoya, voz média e áspera, briguenta, dialeto de Nagoya (-dagaya, -mya).
- **Faixa:** idade 23 (jovem) · tom médio · ritmo rápido · dialeto Nagoya · arquétipo yankii
- **Pós-processamento no jogo:** pitch 1,02 · velocidade 1,04 (no máximo ±10%)
- **Direção de interpretação:** briguenta, dialeto de Nagoya (revisão de nativo). Duração-alvo das falas do banco: 0,6 a 2,5 s.
- **Dialeto:** as falas próprias desta voz precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 03, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 23, 24, 25, 27, 28, 30

#### ⏳ `rival_10` — PROVISÓRIO · voz de rival comum · homem, 72 anos

- **Estado:** aguardando o Marco. Quem usa hoje: ninguém.
- **Voice Design (colar no ElevenLabs, idioma japonês):** `A 72-year-old Japanese man, the oldest driver on the road, low slightly trembling voice, very slow wise speech. Native Japanese.`
- **Descrição em português:** Homem japonês de 72 anos, o mais velho da estrada, voz grave, levemente trêmula, fala muito devagar e sábia.
- **Faixa:** idade 72 (veterano(a)) · tom grave · ritmo lento · dialeto padrão (Tóquio) · arquétipo veterano
- **Pós-processamento no jogo:** pitch 0,96 · velocidade 0,92 (no máximo ±10%)
- **Direção de interpretação:** lento e sábio, nunca grita. Duração-alvo das falas do banco: 0,6 a 2,5 s.

- **Perfil (24 falas do banco, texto base provisório):** 01, 02, 04, 05, 06, 07, 10, 11, 12, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 30

## Matriz: quem é diferente de quem (todas as vozes)

Tom = grave/médio/agudo **para o gênero**. "Parecidas" = mesmo gênero, mesmo arquétipo e mesma faixa de tom (a tela Banco de vozes destaca em amarelo; voz de chefe usada por mais de um aparece em vermelho). ⏳ = provisória.

| Voz | Papel | Gênero | Idade | Faixa | Tom | Ritmo | Dialeto | Arquétipo | Parecidas | Quem usa |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `anego_f30` | jogador | F | 30 | adulto(a) | médio | médio | padrão (Tóquio) | durona | `fierce_f20` | Trovão Rosa |
| `aniki_m40` | jogador | M | 40 | adulto(a) | grave | médio | Kansai (Osaka) | durona | `rival_06` | — |
| `boss_m50` | jogador | M | 50 | veterano(a) | grave | lento | padrão (Tóquio) | educado | — | — |
| `chefe_01` | chefe | M | 28 | adulto(a) | agudo | rápido | Kansai (Osaka) | durona | — | Daigo Tanaka |
| `chefe_02` | chefe | F | 22 | jovem | agudo | médio | padrão (Tóquio) | yankii | — | Reika Nakamura |
| `chefe_03` | chefe | M | 45 | adulto(a) | médio | médio | padrão (Tóquio) | veterano | — | Takeshi Mori |
| `chefe_04` | chefe | M | 20 | jovem | agudo | rápido | padrão (Tóquio) | debochado | — | Ren Kurogane |
| `chefe_05` | chefe | F | 30 | adulto(a) | médio | médio | Kyoto (kyō-kotoba) | educado | — | Miyuki Kanzaki |
| `chefe_06` | chefe | M | 32 | adulto(a) | grave | lento | padrão (Tóquio) | educado | — | Renji Kuroda |
| `chefe_07` | chefe | M | 50 | veterano(a) | grave | lento | padrão (Tóquio) | veterano | — | Daichi Shirogane |
| `cool_f30` | jogador | F | 30 | adulto(a) | grave | lento | padrão (Tóquio) | veterano | `oyaji_f60` | — |
| `fierce_f20` | jogador | F | 20 | jovem | médio | rápido | padrão (Tóquio) | durona | `anego_f30` | — |
| `gentle_f18` | jogador | F | 18 | jovem | médio | lento | padrão (Tóquio) | educado | `reigi_f32` | — |
| `kozo_f18` | jogador | F | 18 | jovem | agudo | rápido | padrão (Tóquio) | debochado | `rival_04` | — |
| `kozo_m19` | jogador | M | 19 | jovem | agudo | rápido | padrão (Tóquio) | debochado | `rival_08` | — |
| `leader_m35` | jogador | M | 35 | adulto(a) | grave | lento | padrão (Tóquio) | veterano | `oyaji_m60`, `rival_03`, `rival_10` | — |
| `oyaji_f60` | jogador | F | 60 | veterano(a) | grave | lento | padrão (Tóquio) | veterano | `cool_f30` | — |
| `oyaji_m60` | jogador | M | 60 | veterano(a) | grave | lento | padrão (Tóquio) | veterano | `leader_m35`, `rival_03`, `rival_10` | — |
| `reigi_f32` | jogador | F | 32 | adulto(a) | médio | médio | padrão (Tóquio) | educado | `gentle_f18` | — |
| `reigi_m30` | jogador | M | 30 | adulto(a) | médio | médio | padrão (Tóquio) | educado | `rival_05` | Lua Cromada |
| ⏳ `rival_01` | rival comum | M | 24 | jovem | médio | rápido | padrão (Tóquio) | yankii | `rookie_m18` | — |
| ⏳ `rival_02` | rival comum | F | 28 | adulto(a) | grave | médio | padrão (Tóquio) | durona | — | — |
| ⏳ `rival_03` | rival comum | M | 45 | adulto(a) | grave | lento | Tōhoku | veterano | `leader_m35`, `oyaji_m60`, `rival_10` | — |
| ⏳ `rival_04` | rival comum | F | 19 | jovem | agudo | rápido | padrão (Tóquio) | debochado | `kozo_f18` | — |
| ⏳ `rival_05` | rival comum | M | 33 | adulto(a) | médio | médio | padrão (Tóquio) | educado | `reigi_m30` | — |
| ⏳ `rival_06` | rival comum | M | 55 | veterano(a) | grave | médio | Hakata (Fukuoka) | durona | `aniki_m40` | — |
| ⏳ `rival_07` | rival comum | F | 42 | adulto(a) | médio | lento | padrão (Tóquio) | veterano | — | — |
| ⏳ `rival_08` | rival comum | M | 20 | jovem | agudo | rápido | Kansai (Osaka) | debochado | `kozo_m19` | — |
| ⏳ `rival_09` | rival comum | F | 23 | jovem | médio | rápido | Nagoya | yankii | — | — |
| ⏳ `rival_10` | rival comum | M | 72 | veterano(a) | grave | lento | padrão (Tóquio) | veterano | `leader_m35`, `oyaji_m60`, `rival_03` | — |
| `rookie_m18` | jogador | M | 18 | jovem | médio | rápido | padrão (Tóquio) | yankii | `rival_01` | — |
| `yankii_f22` | jogador | F | 22 | jovem | grave | médio | padrão (Tóquio) | yankii | — | — |
| `yankii_m20` | jogador | M | 20 | jovem | agudo | rápido | padrão (Tóquio) | yankii | — | — |
| `yankii_m35` | jogador | M | 35 | adulto(a) | grave | médio | padrão (Tóquio) | yankii | — | Dragão de Aço |

## Quem usa cada voz hoje: avisos do elenco (provisório)

- rival Dragão de Aço usa a voz de jogador `yankii_m35` (permitido; provisório)
- rival Lua Cromada usa a voz de jogador `reigi_m30` (permitido; provisório)
- rival Trovão Rosa usa a voz de jogador `anego_f30` (permitido; provisório)

