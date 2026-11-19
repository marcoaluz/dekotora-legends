# Vozes que faltam gerar (T-461)

Gerado por `godot --headless --path game -s res://tools_dev/voices_missing_t461.gd` (não editar à mão).
Uma voz só entra na lista do jogador (cadastro e garagem) e no sorteio dos bots quando TODAS as falas dela têm
arquivo. Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg`; depois de gerar, rode
`python tools/gen_voices.py --durations` (grava a duração real; sem isso a voz continua fora da lista).

## Completas (18)

`anego_f30`, `aniki_m40`, `boss_m50`, `cool_f30`, `gentle_f18`, `leader_m35`, `oyaji_m60`, `reigi_f32`, `reigi_m30`, `rookie_m18`, `yankii_m35`, `chefe_01`, `chefe_02`, `chefe_03`, `chefe_04`, `chefe_05`, `chefe_06`, `chefe_07`

## Faltando (6 vozes)

| Voz | Tipo | Falta | Ids que faltam |
| --- | --- | --- | --- |
| `fierce_f20` | durona, 20 anos | 21 de 24 | 02, 03, 04, 06, 07, 08, 09, 10, 12, 13, 15, 16, 17, 20, 21, 23, 24, 25, 27, 28, 30 |
| `kozo_f18` | debochado, 18 anos | 24 de 24 | 01, 02, 04, 06, 07, 08, 09, 10, 12, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30 |
| `kozo_m19` | debochado, 19 anos | 24 de 24 | 01, 02, 04, 06, 07, 08, 09, 10, 12, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30 |
| `oyaji_f60` | veterano, 60 anos | 24 de 24 | 01, 02, 04, 05, 06, 07, 10, 11, 12, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 30 |
| `yankii_f22` | yankii, 22 anos | 24 de 24 | 01, 02, 03, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 23, 24, 25, 27, 28, 30 |
| `yankii_m20` | yankii, 20 anos | 24 de 24 | 01, 02, 03, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 23, 24, 25, 27, 28, 30 |

Total: **141 falas** em 6 vozes.

### fierce_f20

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 02 | `fierce_f20/fierce_f20_02.ogg` | 邪魔！どいてってば！ | Atrapalha! Sai, já falei! |
| 03 | `fierce_f20/fierce_f20_03.ogg` | ちょっと、死にたいわけ？！ | Ei, tá querendo morrer?! |
| 04 | `fierce_f20/fierce_f20_04.ogg` | ごめん、通るよ！ | Foi mal, vou passar! |
| 06 | `fierce_f20/fierce_f20_06.ogg` | 邪魔なのよ！ | Você está me atrapalhando! |
| 07 | `fierce_f20/fierce_f20_07.ogg` | ふざけないでよ！ | Não brinca comigo! |
| 08 | `fierce_f20/fierce_f20_08.ogg` | 危ないじゃない、バカ！ | Perigoso, seu idiota! |
| 09 | `fierce_f20/fierce_f20_09.ogg` | もう、ぶっ飛ばすわよ！ | Chega, vou te arrebentar! |
| 10 | `fierce_f20/fierce_f20_10.ogg` | あっち行って！ | Vai pra lá! |
| 12 | `fierce_f20/fierce_f20_12.ogg` | 遅いのよ！ | Você é lento! |
| 13 | `fierce_f20/fierce_f20_13.ogg` | どこ見て運転してんのよ！ | Onde cê tá olhando?! |
| 15 | `fierce_f20/fierce_f20_15.ogg` | 上等よ、かかってきなさい！ | Beleza, pode vir! |
| 16 | `fierce_f20/fierce_f20_16.ogg` | あはは、ざまあみろ！ | Haha, bem feito! |
| 17 | `fierce_f20/fierce_f20_17.ogg` | 悪いけど、先に行くから！ | Foi mal, vou na frente! |
| 20 | `fierce_f20/fierce_f20_20.ogg` | 勝負よ！ | Vamos nessa! |
| 21 | `fierce_f20/fierce_f20_21.ogg` | なに、もう終わり？ | Quê, já acabou? |
| 23 | `fierce_f20/fierce_f20_23.ogg` | しまった…やっちゃった！ | Droga, me ferrei! |
| 24 | `fierce_f20/fierce_f20_24.ogg` | 覚えてなさいよ！ | Vou me lembrar disso! |
| 25 | `fierce_f20/fierce_f20_25.ogg` | くっ、やられた！ | Droga, me pegou! |
| 27 | `fierce_f20/fierce_f20_27.ogg` | ちょっと通して、急いでるの！ | Deixa passar, tô com pressa! |
| 28 | `fierce_f20/fierce_f20_28.ogg` | 道を空けな、デコトラ魂を見せてあげる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 30 | `fierce_f20/fierce_f20_30.ogg` | ありがと、助かった！ | Valeu, ajudou! |

### kozo_f18

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 01 | `kozo_f18/kozo_f18_01.ogg` | どきな！ | Sai da frente! |
| 02 | `kozo_f18/kozo_f18_02.ogg` | 邪魔よ、どきな！ | Tá atrapalhando, sai! |
| 04 | `kozo_f18/kozo_f18_04.ogg` | すみません、通ります。 | Com licença, vou passar. |
| 06 | `kozo_f18/kozo_f18_06.ogg` | 邪魔なのよ！ | Você está me atrapalhando! |
| 07 | `kozo_f18/kozo_f18_07.ogg` | ふざけんじゃないよ！ | Tá de brincadeira?! |
| 08 | `kozo_f18/kozo_f18_08.ogg` | 危ないじゃない、バカ！ | Perigoso, seu idiota! |
| 09 | `kozo_f18/kozo_f18_09.ogg` | くたばりな！ | Vai à m***! |
| 10 | `kozo_f18/kozo_f18_10.ogg` | 失せな！ | Some daqui! |
| 12 | `kozo_f18/kozo_f18_12.ogg` | 遅いのよ！ | Você é lento! |
| 14 | `kozo_f18/kozo_f18_14.ogg` | ぶつけたわね、やってやろうじゃない！ | Bateu em mim? É guerra! |
| 15 | `kozo_f18/kozo_f18_15.ogg` | 上等よ、かかってきな！ | Beleza, vem! |
| 16 | `kozo_f18/kozo_f18_16.ogg` | あはは、ざまあみろ！ | Haha, bem feito! |
| 17 | `kozo_f18/kozo_f18_17.ogg` | 悪いわね、先に行かせてもらうわ。 | Foi mal, vou na frente. |
| 18 | `kozo_f18/kozo_f18_18.ogg` | 遅すぎて話にならないわね。 | Tão lento que nem dá conversa. |
| 20 | `kozo_f18/kozo_f18_20.ogg` | 勝負よ！ | Vamos nessa! |
| 21 | `kozo_f18/kozo_f18_21.ogg` | あら、もうおしまい？ | Já acabou? |
| 22 | `kozo_f18/kozo_f18_22.ogg` | 待ちな、この野郎！ | Espera, seu...! |
| 23 | `kozo_f18/kozo_f18_23.ogg` | しまった、やっちゃった… | Droga, me ferrei… |
| 24 | `kozo_f18/kozo_f18_24.ogg` | 覚えてなさいよ！ | Vou me lembrar disso! |
| 25 | `kozo_f18/kozo_f18_25.ogg` | くっ、やられた！ | Droga, me pegou! |
| 27 | `kozo_f18/kozo_f18_27.ogg` | ちょっと通して、急いでるの。 | Deixa passar, tô com pressa. |
| 28 | `kozo_f18/kozo_f18_28.ogg` | 道を空けな、デコトラ魂を見せてあげる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 29 | `kozo_f18/kozo_f18_29.ogg` | ビビってんの？ | Tá com medo? |
| 30 | `kozo_f18/kozo_f18_30.ogg` | ありがとね、助かったわ。 | Valeu, ajudou. |

### kozo_m19

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 01 | `kozo_m19/kozo_m19_01.ogg` | どけっ！ | Sai da frente! |
| 02 | `kozo_m19/kozo_m19_02.ogg` | 邪魔だ、どけよ！ | Tá atrapalhando, sai! |
| 04 | `kozo_m19/kozo_m19_04.ogg` | すみません、通ります。 | Com licença, vou passar. |
| 06 | `kozo_m19/kozo_m19_06.ogg` | 邪魔なんだよ！ | Você está me atrapalhando! |
| 07 | `kozo_m19/kozo_m19_07.ogg` | ふざけんな！ | Tá de brincadeira?! |
| 08 | `kozo_m19/kozo_m19_08.ogg` | 危ねえだろ、バカ野郎！ | Perigoso, seu idiota! |
| 09 | `kozo_m19/kozo_m19_09.ogg` | くたばれ！ | Vai à m***! |
| 10 | `kozo_m19/kozo_m19_10.ogg` | 失せろ！ | Some daqui! |
| 12 | `kozo_m19/kozo_m19_12.ogg` | 遅えんだよ！ | Você é lento! |
| 14 | `kozo_m19/kozo_m19_14.ogg` | ぶつけやがったな、やってやる！ | Bateu em mim? É guerra! |
| 15 | `kozo_m19/kozo_m19_15.ogg` | 上等だ、かかってこい！ | Beleza, vem! |
| 16 | `kozo_m19/kozo_m19_16.ogg` | ははは、ざまあみろ！ | Haha, bem feito! |
| 17 | `kozo_m19/kozo_m19_17.ogg` | 悪いな、先に行かせてもらうぜ。 | Foi mal, vou na frente. |
| 18 | `kozo_m19/kozo_m19_18.ogg` | 遅すぎて話にならねえな。 | Tão lento que nem dá conversa. |
| 20 | `kozo_m19/kozo_m19_20.ogg` | 勝負だ！ | Vamos nessa! |
| 21 | `kozo_m19/kozo_m19_21.ogg` | おい、もう終わりか？ | Já acabou? |
| 22 | `kozo_m19/kozo_m19_22.ogg` | 待て、この野郎！ | Espera, seu...! |
| 23 | `kozo_m19/kozo_m19_23.ogg` | しまった、やっちまった… | Droga, me ferrei… |
| 24 | `kozo_m19/kozo_m19_24.ogg` | 覚えてろよ！ | Vou me lembrar disso! |
| 25 | `kozo_m19/kozo_m19_25.ogg` | くそっ、やられた！ | Droga, me pegou! |
| 27 | `kozo_m19/kozo_m19_27.ogg` | ちょっと通してくれ、急いでるんだ。 | Deixa passar, tô com pressa. |
| 28 | `kozo_m19/kozo_m19_28.ogg` | 道を空けろ、デコトラ魂を見せてやる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 29 | `kozo_m19/kozo_m19_29.ogg` | ビビってんのか？ | Tá com medo? |
| 30 | `kozo_m19/kozo_m19_30.ogg` | ありがとよ、助かったぜ。 | Valeu, ajudou. |

### oyaji_f60

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 01 | `oyaji_f60/oyaji_f60_01.ogg` | どきな！ | Sai da frente! |
| 02 | `oyaji_f60/oyaji_f60_02.ogg` | 邪魔よ、どきな！ | Tá atrapalhando, sai! |
| 04 | `oyaji_f60/oyaji_f60_04.ogg` | すみません、通ります。 | Com licença, vou passar. |
| 05 | `oyaji_f60/oyaji_f60_05.ogg` | 前、空けてくれません？ | Pode abrir a frente? |
| 06 | `oyaji_f60/oyaji_f60_06.ogg` | 邪魔なのよ！ | Você está me atrapalhando! |
| 07 | `oyaji_f60/oyaji_f60_07.ogg` | ふざけんじゃないよ！ | Tá de brincadeira?! |
| 10 | `oyaji_f60/oyaji_f60_10.ogg` | 失せな！ | Some daqui! |
| 11 | `oyaji_f60/oyaji_f60_11.ogg` | 邪魔するなら潰すわよ！ | Se atrapalhar, eu esmago! |
| 12 | `oyaji_f60/oyaji_f60_12.ogg` | 遅いのよ！ | Você é lento! |
| 14 | `oyaji_f60/oyaji_f60_14.ogg` | ぶつけたわね、やってやろうじゃない！ | Bateu em mim? É guerra! |
| 15 | `oyaji_f60/oyaji_f60_15.ogg` | 上等よ、かかってきな！ | Beleza, vem! |
| 17 | `oyaji_f60/oyaji_f60_17.ogg` | 悪いわね、先に行かせてもらうわ。 | Foi mal, vou na frente. |
| 18 | `oyaji_f60/oyaji_f60_18.ogg` | 遅すぎて話にならないわね。 | Tão lento que nem dá conversa. |
| 19 | `oyaji_f60/oyaji_f60_19.ogg` | あたしの道だ、邪魔すんな！ | A estrada é minha! |
| 20 | `oyaji_f60/oyaji_f60_20.ogg` | 勝負よ！ | Vamos nessa! |
| 21 | `oyaji_f60/oyaji_f60_21.ogg` | あら、もうおしまい？ | Já acabou? |
| 22 | `oyaji_f60/oyaji_f60_22.ogg` | 待ちな、この野郎！ | Espera, seu...! |
| 23 | `oyaji_f60/oyaji_f60_23.ogg` | しまった、やっちゃった… | Droga, me ferrei… |
| 24 | `oyaji_f60/oyaji_f60_24.ogg` | 覚えてなさいよ！ | Vou me lembrar disso! |
| 25 | `oyaji_f60/oyaji_f60_25.ogg` | くっ、やられた！ | Droga, me pegou! |
| 26 | `oyaji_f60/oyaji_f60_26.ogg` | 見事ね…今度は負けを認めるわ。 | Admirável... dessa vez eu perdi. |
| 27 | `oyaji_f60/oyaji_f60_27.ogg` | ちょっと通して、急いでるの。 | Deixa passar, tô com pressa. |
| 28 | `oyaji_f60/oyaji_f60_28.ogg` | 道を空けな、デコトラ魂を見せてあげる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 30 | `oyaji_f60/oyaji_f60_30.ogg` | ありがとね、助かったわ。 | Valeu, ajudou. |

### yankii_f22

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 01 | `yankii_f22/yankii_f22_01.ogg` | どきな！ | Sai da frente! |
| 02 | `yankii_f22/yankii_f22_02.ogg` | 邪魔よ、どきな！ | Tá atrapalhando, sai! |
| 03 | `yankii_f22/yankii_f22_03.ogg` | 死にたいのかい、あんた！ | Tá querendo morrer, seu...! |
| 06 | `yankii_f22/yankii_f22_06.ogg` | 邪魔なのよ！ | Você está me atrapalhando! |
| 07 | `yankii_f22/yankii_f22_07.ogg` | ふざけんじゃないよ！ | Tá de brincadeira?! |
| 08 | `yankii_f22/yankii_f22_08.ogg` | 危ないじゃない、バカ！ | Perigoso, seu idiota! |
| 09 | `yankii_f22/yankii_f22_09.ogg` | くたばりな！ | Vai à m***! |
| 10 | `yankii_f22/yankii_f22_10.ogg` | 失せな！ | Some daqui! |
| 11 | `yankii_f22/yankii_f22_11.ogg` | 邪魔するなら潰すわよ！ | Se atrapalhar, eu esmago! |
| 12 | `yankii_f22/yankii_f22_12.ogg` | 遅いのよ！ | Você é lento! |
| 13 | `yankii_f22/yankii_f22_13.ogg` | どこ見て運転してんのよ！ | Onde cê tá olhando?! |
| 14 | `yankii_f22/yankii_f22_14.ogg` | ぶつけたわね、やってやろうじゃない！ | Bateu em mim? É guerra! |
| 15 | `yankii_f22/yankii_f22_15.ogg` | 上等よ、かかってきな！ | Beleza, vem! |
| 16 | `yankii_f22/yankii_f22_16.ogg` | あはは、ざまあみろ！ | Haha, bem feito! |
| 17 | `yankii_f22/yankii_f22_17.ogg` | 悪いわね、先に行かせてもらうわ。 | Foi mal, vou na frente. |
| 19 | `yankii_f22/yankii_f22_19.ogg` | あたしの道だ、邪魔すんな！ | A estrada é minha! |
| 20 | `yankii_f22/yankii_f22_20.ogg` | 勝負よ！ | Vamos nessa! |
| 22 | `yankii_f22/yankii_f22_22.ogg` | 待ちな、この野郎！ | Espera, seu...! |
| 23 | `yankii_f22/yankii_f22_23.ogg` | しまった、やっちゃった… | Droga, me ferrei… |
| 24 | `yankii_f22/yankii_f22_24.ogg` | 覚えてなさいよ！ | Vou me lembrar disso! |
| 25 | `yankii_f22/yankii_f22_25.ogg` | くっ、やられた！ | Droga, me pegou! |
| 27 | `yankii_f22/yankii_f22_27.ogg` | ちょっと通して、急いでるの。 | Deixa passar, tô com pressa. |
| 28 | `yankii_f22/yankii_f22_28.ogg` | 道を空けな、デコトラ魂を見せてあげる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 30 | `yankii_f22/yankii_f22_30.ogg` | ありがとね、助かったわ。 | Valeu, ajudou. |

### yankii_m20

| Fala | Arquivo | Japonês (falar) | Legenda (pt) |
| --- | --- | --- | --- |
| 01 | `yankii_m20/yankii_m20_01.ogg` | どけっ！ | Sai da frente! |
| 02 | `yankii_m20/yankii_m20_02.ogg` | 邪魔だ、どけよ！ | Tá atrapalhando, sai! |
| 03 | `yankii_m20/yankii_m20_03.ogg` | 死にてえのか、てめえ！ | Tá querendo morrer, seu...! |
| 06 | `yankii_m20/yankii_m20_06.ogg` | 邪魔なんだよ！ | Você está me atrapalhando! |
| 07 | `yankii_m20/yankii_m20_07.ogg` | ふざけんな！ | Tá de brincadeira?! |
| 08 | `yankii_m20/yankii_m20_08.ogg` | 危ねえだろ、バカ野郎！ | Perigoso, seu idiota! |
| 09 | `yankii_m20/yankii_m20_09.ogg` | くたばれ！ | Vai à m***! |
| 10 | `yankii_m20/yankii_m20_10.ogg` | 失せろ！ | Some daqui! |
| 11 | `yankii_m20/yankii_m20_11.ogg` | 邪魔するなら潰すぞ！ | Se atrapalhar, eu esmago! |
| 12 | `yankii_m20/yankii_m20_12.ogg` | 遅えんだよ！ | Você é lento! |
| 13 | `yankii_m20/yankii_m20_13.ogg` | どこ見て運転してんだ！ | Onde cê tá olhando?! |
| 14 | `yankii_m20/yankii_m20_14.ogg` | ぶつけやがったな、やってやる！ | Bateu em mim? É guerra! |
| 15 | `yankii_m20/yankii_m20_15.ogg` | 上等だ、かかってこい！ | Beleza, vem! |
| 16 | `yankii_m20/yankii_m20_16.ogg` | ははは、ざまあみろ！ | Haha, bem feito! |
| 17 | `yankii_m20/yankii_m20_17.ogg` | 悪いな、先に行かせてもらうぜ。 | Foi mal, vou na frente. |
| 19 | `yankii_m20/yankii_m20_19.ogg` | 俺の道だ、邪魔すんな！ | A estrada é minha! |
| 20 | `yankii_m20/yankii_m20_20.ogg` | 勝負だ！ | Vamos nessa! |
| 22 | `yankii_m20/yankii_m20_22.ogg` | 待て、この野郎！ | Espera, seu...! |
| 23 | `yankii_m20/yankii_m20_23.ogg` | しまった、やっちまった… | Droga, me ferrei… |
| 24 | `yankii_m20/yankii_m20_24.ogg` | 覚えてろよ！ | Vou me lembrar disso! |
| 25 | `yankii_m20/yankii_m20_25.ogg` | くそっ、やられた！ | Droga, me pegou! |
| 27 | `yankii_m20/yankii_m20_27.ogg` | ちょっと通してくれ、急いでるんだ。 | Deixa passar, tô com pressa. |
| 28 | `yankii_m20/yankii_m20_28.ogg` | 道を空けろ、デコトラ魂を見せてやる！ | Abre caminho, vou mostrar a alma do Dekotora! |
| 30 | `yankii_m20/yankii_m20_30.ogg` | ありがとよ、助かったぜ。 | Valeu, ajudou. |
