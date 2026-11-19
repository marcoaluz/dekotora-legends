# Nomes das vozes do jogador (T-484) — PROPOSTA, esperando o Marco aprovar

O jogador escolhe a voz dele (botão VOZ da corrida) no cadastro, na garagem (Mecânica > Buzina) e, depois da T-485,
no Perfil. A tela mostra duas abas, **MASCULINAS** e **FEMININAS**, com um cartão por voz (alto-falante, nome e ▶ para
ouvir uma fala de amostra com legenda).

**Hoje (sem aprovação) os cartões mostram só "Voz 1, Voz 2…".** Quando o Marco aprovar, os nomes abaixo aparecem
no lugar (o "Voz N" fica pequeno embaixo). Nunca aparece na tela o nome técnico/arquivo da voz.

## Como aprovar

1. Marque na coluna "OK?" (ou troque o nome que quiser) e devolva ao coordenador; ou
2. Sozinho: abra `game/data/voices/player_voices.tres` num editor de texto e troque `names_approved = false` por
   `names_approved = true`. Os textos ficam em `game/data/i18n/pt-BR.json` e `en.json` (chaves `voice.pick.name.<id>`).

Ver antes de aprovar: `docs/capturas_t484/cadastro_nomes_1200.png` (como fica com os nomes).

## Vozes que aparecem hoje (11, todas com as 24 falas gravadas)

| Aba | Número | Nome proposto (pt) | Nome proposto (en) | Como soa (resumo) | Gênero | OK? |
| --- | --- | --- | --- | --- | --- | --- |
| Masculinas | Voz 1 (padrão do Kaito) | Rouco de Kanto | Kanto Rasp | grave e rouco, yankii de Kanto, arrasta as vogais | confirmado | |
| Masculinas | Voz 2 | Novato | Rookie | rapaz jovem, voz clara, calouro teimoso que grita com garra | confirmado | |
| Masculinas | Voz 3 | Locutor | Announcer | voz limpa de locutor, educado, frio e irônico | confirmado | |
| Masculinas | Voz 4 | Líder Frio | Cold Leader | grave e baixo, calmo, frases curtas, nunca grita | confirmado | |
| Masculinas | Voz 5 | Grandão de Osaka | Osaka Big Bro | caminhoneiro de Osaka de 40 anos, voz grossa, ri alto | confirmado | |
| Masculinas | Voz 6 | Sombrio | Shadow | vilão de voz forte e pesada, fala lenta e arrogante | confirmado | |
| Masculinas | Voz 7 | Veterano | Old-Timer | homem de uns 60 anos, grave, calmo e firme | confirmado | |
| Femininas | Voz 1 (padrão da Aiko) | Serena | Serene | mulher de 30 anos, calma e fria, voz baixa | confirmado | |
| Femininas | Voz 2 | Tímida | Shy | jovem tímida e gentil, voz suave (não infantil) | confirmado | |
| Femininas | Voz 3 | Irmãzona | Big Sis | mulher de 30 anos, aberta e expressiva, manda no comboio | confirmado | |
| Femininas | Voz 4 | Profissional | Pro | mulher de 32 anos, clara, calma, firme e educada | confirmado | |

Obs.: a "Voz 6 · Sombrio" **não** é voz de chefe da Campanha; é uma voz comum de rival (os bots também usam).

## Vozes que entram sozinhas quando o áudio ficar pronto (6)

Elas já têm número e nome reservados; aparecem na aba assim que o Marco gerar as falas (lista do que falta em
`docs/VOZES_FALTANDO.md`).

| Aba | Número | Nome proposto (pt) | Nome proposto (en) | Como soa | Gênero | OK? |
| --- | --- | --- | --- | --- | --- | --- |
| Masculinas | Voz 8 | Esquentado | Hothead | 20 anos, tenor rasgado, fica agudo quando grita | confirmado | |
| Masculinas | Voz 9 | Debochado | Joker | 19 anos, tenor leve, ri o tempo todo | confirmado | |
| Femininas | Voz 5 | Brava | Fierce | 20 anos, forte e expressiva, explode quando fica brava | confirmado | |
| Femininas | Voz 6 | Rouca | Raspy | 22 anos, contralto rouco de garota yankii | confirmado | |
| Femininas | Voz 7 | Zombeteira | Teaser | 18 anos, soprano brilhante, risadinha de deboche | confirmado | |
| Femininas | Voz 8 | Veterana | Old Hand | 60 anos, contralto maduro, rouco e caloroso | confirmado | |

## Gênero "a confirmar"

**Nenhuma.** Todas as 17 vozes têm o gênero claro: as 10 da biblioteca do ElevenLabs vêm marcadas como masculina ou
feminina, e as outras 7 dizem "homem"/"mulher" na descrição. Se uma voz nova não tiver o gênero claro, ela entra em
`player_voices.tres` com `gender_confirmed = false` e aparece aqui.

## Fora da lista do jogador (bloqueadas)

As 7 vozes dos chefes da Campanha (Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane, Miyuki Kanzaki,
Renji Kuroda e Daichi Shirogane) estão na lista de bloqueio (`blocked` em `player_voices.tres`). Um teste falha se
alguma delas aparecer para o jogador (`game/tests/test_voice_picker_t484.gd`).

## Fala de amostra

O ▶ toca a fala 28 de cada voz ("Abre caminho! Vou mostrar a alma do Dekotora!"), a mesma frase para todas: assim dá
para comparar só o jeito de cada voz. Não é fala forte (vale com "Falas fortes" desligado). Trocar a amostra de uma voz:
campo `sample_line` dela em `player_voices.tres`.
