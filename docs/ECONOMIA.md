# Economia nova: proposta T-432 (2026-11-16) — APROVADA PELO MARCO em 2026-11-16

> **Aprovação (Marco, 2026-11-16):** alvo ~2 meses para o casual: sim; combustível (tanque 6, 1 por hora) e derrota paga 25%: sim; preços novos das raras e lendárias: sim; corrida rápida 25.000 → 1.500 ¥: sim; perfis existentes são só de teste, podem ser apagados/migrados sem problema. Itens pagos, passe/VIP e anúncio (inclusive ao fim da corrida quando a carga estraga) ficam para depois, só ganchos. Quanto mais o jogador bate, mais peças quebram: ele precisa mudar a estratégia (divertido e estratégico).
> Implementada na T-434 atrás de interruptores (game/data/economy/flags.tres), todos desligados.

Implementada na T-434 atrás de interruptores, todos desligados por padrão (nada muda no jogo até o Marco ligar). Os números de hoje estão em `docs/ECONOMIA_ATUAL.md`; o simulador e os parâmetros, em
`docs/economia/` (`parametros.json`, cenário `proposta`). Gráficos e planilha: `docs/economia/saida/`.

## 1. O problema em números (simulador, economia de hoje)

| Jogador | Tempo por dia | 1ª peça rara | Fase 5 | Campanha 12/12 | Caminhão completo | Coleção 100% |
| --- | --- | --- | --- | --- | --- | --- |
| casual | 30 min | 3 dias (2,1 h) | 1 dia (1,1 h) | 4 dias (2,4 h) | **6,5 dias (3,9 h)** | 39 dias (22 h) |
| regular | 1 h | 1 dia (1,7 h) | no 1º dia | 1 dia (2,1 h) | **2 dias (2,7 h)** | 11 dias (12 h) |
| intenso | 3 h | no 1º dia | no 1º dia | no 1º dia (1,5 h) | **no 1º dia (1,6 h)** | 2 dias (6,5 h) |

"Caminhão completo" = a peça de maior Destaque de **cada um dos 33 encaixes** + V8 + turbo duplo. "Coleção 100%" = as
259 peças da loja + os 9 itens de mecânica + os 5 modelos pagos.

Por que é tão rápido:

1. **Uma vitória paga demais para o preço das peças.** A 1ª corrida da Campanha (Montanha) paga ~120.000 ¥ (frete
   67.500 + 50% de bônus + prêmio de 30.000); a peça mais cara da loja custa 72.000. Uma vitória média do casual vale
   ~140.000 ¥; uma lendária custa 0,4 vitória.
2. **A Fama não trava nada.** A Fama da corrida é o Destaque inteiro do caminhão (×1,0): com o caminhão decorado, uma
   vitória dá ~180 de Fama, que é a exigência da última fase. 224 das 259 peças pedem Fama 0, inclusive as lendárias.
3. **O reparo é o único freio, e é um freio ruim.** As peças das laterais quebram em quase toda corrida no duelo (o
   rival encosta de lado; medido no Godot). O casual gasta ~55.000 ¥ de reparo por corrida para ~84.000 de ganho: não
   segura o ritmo e ainda dá a sensação de "pagar para correr".
4. **Nada limita quem joga muito.** ATUALIZAR o quadro é grátis e infinito, dá para repetir o melhor frete sem perda e
   a corrida rápida paga 25.000 ¥ fixos.

## 2. Alvo proposto

| Marco | Casual (30 min/dia) | Regular (1 h/dia) | Intenso (3 h/dia) |
| --- | --- | --- | --- |
| Fase 5 | ~1 semana | — | — |
| Campanha 12/12 | ~1 mês | — | — |
| **Caminhão completo (o "terminar")** | **~2 meses (~30 h de jogo)** | ~¾ do casual | **≥ ~metade do casual** |
| Coleção 100% (opcional, cauda longa) | ~6–8 meses | — | — |

Justificativa: o loop do jogo é "correr → ganhar → decorar". Com 30 min por dia, 2 meses é o tempo de um jogo de
celular que vira hábito sem cansar; o caminhão dos sonhos é a meta principal e a coleção inteira é para quem quer tudo.
O intenso joga 6× mais tempo por dia, mas não deve chegar em 1/6 do tempo: com metade dos dias ele ainda chega primeiro
(é justo com quem se dedica), mas o casual não fica tão para trás que desista.

Interpretei "o intenso não passar de metade" como: **o intenso leva no mínimo cerca de metade dos dias do casual**
(pergunta aberta 2).

## 3. Resultado da proposta (simulador, 16 jogadores sorteados por perfil, mediana)

| Jogador | 1ª peça rara | Fase 5 | Campanha 12/12 | Caminhão completo | Coleção 100% | Ganho médio/corrida | Corridas de treino* |
| --- | --- | --- | --- | --- | --- | --- | --- |
| casual | 32 d (17,6 h) | 4 d (2,4 h) | 32 d (17,3 h) | **58 d (31 h)** | 234 d (124 h) | 30.656 ¥ | 0% |
| regular | 24 d (25 h) | 3 d (3,2 h) | 22,5 d (23,5 h) | **43 d (45 h)** (0,74 do casual) | 177 d (190 h) | 35.260 ¥ | 49% |
| intenso | 15 d (45 h) | 1 d (3,3 h) | 13 d (39,5 h) | **26 d (79 h)** (0,45 do casual) | 106 d (322 h) | 34.982 ¥ | 78% |

\* corrida rápida jogada sem combustível (paga pouco, ver 4.3).

| Antes × depois (caminhão completo) | Hoje | Proposta |
| --- | --- | --- |
| casual | 6,5 dias / 3,9 h | 58 dias / 31 h |
| regular | 2 dias / 2,7 h | 43 dias / 45 h |
| intenso | 1,6 h no 1º dia | 26 dias / 79 h |
| razão intenso ÷ casual (dias) | 0,02 | 0,45 |

Gráficos: `docs/economia/saida/grafico_caminhao_completo.png`, `grafico_colecao.png`, `grafico_pecas.png`,
`grafico_destaque.png`, `grafico_saldo.png` (tracejado = hoje, cheio = proposta). Planilha: `economia.xlsx`.

Chegar a 0,50 exato no intenso só apertando bem mais o combustível (recarga de 90 min ainda dá 0,47) ou tirando a
vantagem de quem pilota melhor; os dois punem quem joga muito, então parei em 0,45.

## 4. Números propostos

### 4.1 Pagamento da corrida (mesma fórmula de hoje, outros números)

| Item | Hoje | Proposta | Por quê |
| --- | --- | --- | --- |
| Frete dos trechos | 30.000 / 45.000 / 67.500 | **×0,3** → 9.000 / 13.500 / 20.250 | tamanho da renda; o resto da fórmula fica igual |
| Bônus do 1º lugar | +50% | **+20%** | hoje é metade do frete de graça |
| Fama → ienes | 50 ¥ por Fama | **20 ¥** | |
| Combo | 120 ¥/ponto, teto 6.000 | **60 ¥/ponto, teto 3.000** | proporcional ao frete menor |
| **Derrota no prazo** | 0 ¥ | **25% do frete** (sem bônus) | casual perde ~45% das corridas e hoje sai sem nada |
| **Bônus do dia** (novo) | — | **as 4 primeiras vitórias do dia pagam o frete ×1,75** | favorece quem volta todo dia; quase não ajuda quem faz 20 corridas |
| **Rendimento decrescente** (novo) | — | **−25% por frete repetido no mesmo trecho no mesmo dia, piso 25%** | 1ª vez 100%, 2ª 75%, 3ª 50%, 4ª em diante 25%; zera à meia-noite |
| **Nível do caminhão** (novo) | — | **+6% no frete por nível; nível = 1 + Destaque ÷ 40, até 6 (+30%)** | decorar rende; teto para não virar bola de neve |
| Prêmio das fases | 30.000 a 150.000 (898.000 no total) | **×0,5** (15.000 a 75.000) | |
| Corrida rápida | 25.000 fixos | **1.500 ¥** e não gasta combustível | é a saída grátis quando o tanque acaba |
| Dinheiro inicial | 50.000 | **20.000** | dá 1 a 3 peças comuns |
| Contratos | `frete × carga × peso` | igual | a carga e a capacidade do baú já são o "multiplicador por nível" do modelo |

Exemplo (casual, Costa, 1ª vitória do dia, contrato de 1,1×): frete 9.900 × 1,75 = 17.300; carga −16% → 14.500;
+20% → +3.500; Fama ~25 → +500; combo ~10 → +600 = **~19.000 ¥**. Montanha com cerâmica: **~45.000–55.000 ¥**.

### 4.2 Fama

| Item | Hoje | Proposta |
| --- | --- | --- |
| Fama da vitória | Destaque × 1,0 + 2 por ultrapassagem | **6 / 9 / 12 (Costa / Viaduto / Montanha) + Destaque × 0,1 + 1 por ultrapassagem** |
| Fama da derrota | 0 | **2** |
| Prêmio de Fama das fases | 15 a 60 | igual |

Com isso a Fama volta a crescer devagar (~15–50 por vitória, conforme o Destaque) e as travas de Fama dos trechos (20, 60) e das peças passam a
valer alguma coisa. Mesmo assim os prêmios de Fama das fases (375 no total) já cobrem as exigências das fases: por isso a
trava da Campanha passa a ser o Destaque (4.6).

### 4.3 Combustível (novo; só ganchos de anúncio/gemas)

| Item | Proposta |
| --- | --- |
| Tanque | **6 corridas** (frete, fase da Campanha, corrida online valendo dinheiro) |
| Recarga | **1 a cada 60 min** de relógio real; cheio de novo em 6 h (o casual sempre volta com o tanque cheio) |
| Tanque vazio | **corrida rápida grátis** (1.500 ¥, sem prazo) ou esperar; online com amigos: sala "Só na corrida" não gasta |
| Encher na hora | **gancho só**: `ad` (anúncio) e `gems` (gemas) ficam desligados nesta fase |
| Quem sente | casual: nunca (30 min = 5 corridas). Regular: ~5 de cada 10 corridas viram treino. Intenso: ~3 em cada 4 corridas viram treino |

### 4.4 Reparo (grátis com espera, pago na hora)

| Item | Hoje | Proposta |
| --- | --- | --- |
| Peça quebrada ou amassada | paga `preço × dano × 0,5`, na hora | **grátis esperando** ou paga `preço × dano × 0,3` na hora |
| Tempo da oficina grátis | — | **comum 30 min · incomum 1 h · rara 2 h · lendária 4 h** (amassada: proporcional ao dano) |
| Durante a espera | — | a peça fica fora do caminhão (não conta no Destaque nem no nível); dá para correr |
| Motor e direção | 30.000 / 20.000 × dano | **12.000 / 8.000 × dano**; **reparo de estrada grátis até 60% de saúde** |
| Mural riscado | 30% do preço × risco | **20%**, ou grátis esperando |
| Pular a espera com anúncio ou gemas | — | **gancho só** (desligado) |

O casual quase não paga reparo (a oficina termina durante a noite); o intenso escolhe entre esperar ou pagar. O freio
deixa de ser "reparo come metade do ganho" e passa a ser "decoração parada na oficina".

**Fora da economia, mas pesa nela:** as peças laterais quebram em quase todo duelo (o empurrão do rival passa de 90 pontos
de dano). Vale uma tarefa à parte para rever o dano lateral entre caminhões (pergunta 5).
**Feito na T-436 (opção a do Marco):** o encosto lateral entre caminhões agora causa 8% do dano. Com isso, os duelos com
peça lateral quebrada caíram de 100% para 40 a 53%. O simulador foi rodado de novo com a medição nova: o casual chega ao
caminhão completo em 51 dias (antes 58). A proposta de frete × 0,27 para voltar a ~56 dias espera o Marco. Detalhes em
`docs/BALANCEAMENTO.md`, seção T-436.

### 4.5 Preços em "corridas para comprar"

Referência: **uma vitória média do casual = ~44.000 ¥ na proposta** (~140.000 hoje, com os prêmios das fases).

| Raridade | Multiplicador do preço de hoje | Faixa proposta ¥ | Corridas (proposta) | Corridas (hoje) |
| --- | --- | --- | --- | --- |
| comum (55 com as clássicas baratas) | ×2 | 6.000 – 40.000 | 0,1 – 0,9 | ~0,1 |
| incomum (155) | ×4,5 | 40.500 – 144.000 | 0,9 – 3,3 | 0,1 – 0,2 |
| **rara (38)** | **×8** | **208.000 – 384.000** | **~5 – 9** | 0,2 – 0,3 |
| **lendária (11)** | **×11** | **572.000 – 792.000** | **~13 – 18** | 0,4 – 0,5 |
| motor, turbo, escape, extras | ×4 | 72.000 (escape direto) a 600.000 (V8) | 1,6 – 14 | 0,1 – 1,1 |
| modelos pagos | ×3 | 180.000 – 600.000 | 4 – 14 | 0,4 – 1,4 |

- O multiplicador mantém a ordem de preço que o Marco já definiu dentro de cada raridade (o para-choque continua mais caro
  que a placa).
- Loja inteira: 5,8 milhões ¥ hoje → **33,9 milhões ¥**. Tabela de todas as peças no fim deste documento.
- Peças raras e lendárias continuam sem trava de Fama: a trava é o preço (pergunta 6 sobre pôr Fama nelas).

### 4.6 Campanha: Destaque mínimo por fase (campo novo)

Para a Campanha acompanhar o caminhão (em vez de acabar na 1ª semana), cada fase pediria um Destaque mínimo, além do que
o rival já pede. Hoje o Destaque mínimo é do **rival** (`RivalDef.min_destaque`), e o mesmo chefe aparece em duas fases;
a proposta é um campo novo `CampaignStageDef.min_destaque`.

| Fase | f03 | f04 | f05 | f06 | f07 | f08 | f09 | f10 | f11 | f12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Destaque hoje (do rival) | 50 | 80 | 110 | 0 | 50 | 25 | 80 | 110 | 140 | 180 |
| **Proposta (fase)** | 80 | 120 | 160 | 180 | 200 | 220 | 240 | 260 | 290 | 330 |

Resultado: casual na fase 5 no 4º dia e Campanha completa em ~1 mês (32 dias); sem essa trava, a Campanha acabaria em
~5 a 7 dias mesmo com o resto da proposta.

## 5. O que acontece se um número mudar 20% (dias até o caminhão completo)

| Parâmetro | Casual −20% | Casual (58 d) +20% | Intenso −20% | Intenso (26 d) +20% |
| --- | --- | --- | --- | --- |
| Frete | 70 | 47 | 31,5 | 22 |
| Preço das peças | 48 | 64,5 | 22 | 31 |
| Chance de vitória do jogador | 66 | 49,5 | 30 | 24 |
| Rendimento decrescente (passo) | 54,5 | 60 | 24 | 27 |
| Custo do reparo pago | 58 | 57 | 28 | 25 |
| Tanque | 57,5 | 58 | 27 | 26 |

Leitura: **frete e preço são as duas alavancas fortes** (±20% muda o casual em ~±10 dias). A habilidade do jogador mexe
quase tanto: é bom, porque pilotar bem compensa. Tanque e reparo pago quase não mudam o casual (ele não usa); o que segura o
intenso é a **recarga** do combustível, o bônus do dia e o rendimento decrescente. Arquivo: `saida/sensibilidade_20pct.csv`.

## 6. Riscos e como evitar

**Regra de ouro: sempre existe uma opção grátis e nunca se fica sem saída.**

| Risco | Como acontece | Saída proposta |
| --- | --- | --- |
| Sem dinheiro e sem combustível | gastou tudo e o tanque acabou | corrida rápida grátis paga 1.500 ¥ e não gasta tanque; o tanque enche sozinho (1/h) |
| Caminhão quebrado e sem dinheiro | as laterais quebram toda corrida | oficina grátis com espera; o caminhão anda quebrado (só perde Destaque) |
| Motor/direção no zero | batidas acumuladas | reparo de estrada grátis até 60% antes de cada corrida |
| Travado num chefe | perde sempre | derrota paga 25%; fretes continuam pagando; dificuldade dos chefes nas Opções (já existe) |
| Travado no Destaque da fase | falta decoração | a tela da fase diz quanto falta e qual a peça mais barata que resolve; fretes sempre disponíveis |
| Loop de grind (repetir o melhor frete) | ATUALIZAR grátis + Montanha com cerâmica | rendimento decrescente por trecho no dia; o quadro mostra o "cansaço" de cada trecho; ATUALIZAR pode continuar grátis |
| Intenso cansado/frustrado | 3 em cada 4 corridas sem combustível pagam pouco | a corrida rápida continua divertida (combo, recorde); mostrar quanto falta para o próximo tanque |
| Jogador antigo rico | perfis de hoje com centenas de milhares de ¥ | não mexer no saldo nem nas peças compradas; os preços novos valem para a próxima compra (pergunta 10) |
| Relógio do celular adiantado | recarga e oficina usam hora | online: hora do servidor; offline: só conta tempo pra frente e nunca mais que o tanque cheio |
| Saldo "inventado" offline | o servidor hoje adota o perfil offline inteiro (`net/profile_store.gd:52-62`) | gancho: cada corrida offline grava `{rota, semente, desfecho, ¥, hora}`; ao sincronizar, o servidor confere o teto (¥ máximo por corrida × corridas possíveis com o combustível daquele tempo) e recusa o que passar |

## 7. Ganchos para o futuro (só interface, nada ligado)

Nada de anúncio, gemas compradas ou dinheiro de verdade nesta fase. A ideia é deixar os lugares prontos:

| Gancho | Formato sugerido | Hoje |
| --- | --- | --- |
| Fonte de uma ação de "pular espera" | `"wait"` (grátis) · `"yen"` · `"ad"` · `"gems"` | só `wait` e `yen` aparecem; `ad`/`gems` devolvem "indisponível" |
| Combustível no save | `fuel: {amount, updated_at}` | novo |
| Oficina no save | `owned[id].ready_at` (hora em que a peça volta) | novo |
| Cansaço dos trechos | `route_runs: {date, runs: {route: n}}` e `daily_wins: {date, n}` | novo |
| Servidor | ações novas `refuel(source)`, `rush_repair(id, source)` validadas no servidor como as compras | novo |
| Diário offline | `offline_log: [{route, seed, outcome, pay, at}]` | novo |

Regra de rede (P64): compra, reparo, combustível e pagamento online continuam decididos no servidor; o cliente só pede.

## 8. Perguntas abertas para o Marco

1. **Alvo**: o casual (30 min/dia) terminar o caminhão em ~2 meses (~30 h de jogo) está bom? Ou prefere ~1 mês ou ~3 meses?
2. **"Intenso não passar de metade"**: entendi "o intenso leva pelo menos ~metade dos dias do casual" (ficou 0,45). É isso?
3. **Combustível**: aprova tanque de 6 corridas e 1 por hora? Que nome no jogo (combustível, diesel, turno do motorista)?
4. **Derrota pagar 25% do frete** (hoje paga 0; muda o GDD)?
5. **Dano lateral**: as saias/paralamas quebram em quase todo duelo. Abrir uma tarefa para rever o dano entre caminhões, ou
   deixar e contar só com a oficina grátis?
6. **Lendárias a ~13–18 vitórias (572–792 mil ¥)** e raras a ~5–9: muito caro? Quer também uma trava de Fama nelas?
7. **Destaque mínimo por fase da Campanha** (campo novo) para a Campanha durar ~1 mês para o casual?
8. **Corrida rápida** passar de 25.000 ¥ para 1.500 ¥ (e não gastar combustível)?
9. **Bônus do dia** (4 primeiras vitórias ×1,75) e **rendimento decrescente** (−25% por repetição no dia): aprova os dois?
10. **Perfis de hoje** (o seu e o dos amigos): manter saldo e peças como estão, ou zerar o saldo na troca de economia?
11. **Fama** virar "experiência" (6–12 por vitória + 10% do Destaque, em vez do Destaque inteiro): ok?
12. **Anúncio/gemas** (no futuro): só para pular espera e encher o tanque, nunca para vender peça. Confirma?

## Apêndice: todas as peças da loja, hoje × proposta

Gerada por `python -I docs/economia/tabela_md.py` a partir de `docs/economia/saida/precos_atual_x_proposta.csv`.

<!-- PECAS -->
Referência de "corridas": uma vitória média do jogador casual = 139.618 ¥ hoje e 43.905 ¥ na proposta (simulador).

| Peça | Encaixe | Raridade | Destaque | Fama mín. | Hoje ¥ | Hoje (corridas) | Proposta ¥ | Proposta (corridas) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_cap_trio` | andon | comum | 8 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `deck_pods_round` | andon | incomum | 14 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `deck_pods_square` | andon | incomum | 14 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `deck_kanji_rail` | andon | incomum | 16 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `deck_pods_long` | andon | incomum | 18 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `deck_led_panel` | andon | incomum | 20 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `deck_led_cyan` | andon | incomum | 22 | 0 | 25.000 | 0,2 | 112.500 | 2,6 |
| `deck_led_box` | andon | incomum | 22 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `deck_led_columns` | andon | rara | 26 | 0 | 32.000 | 0,2 | 256.000 | 5,8 |
| `deck_pods_five` | andon | rara | 26 | 0 | 32.000 | 0,2 | 256.000 | 5,8 |
| `deck_lace` | andon | rara | 28 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `deck_art_band` | andon | rara | 30 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `deck_eyebrow` | andon | rara | 30 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `deck_pillars` | andon | rara | 30 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `deck_triple_sign` | andon | rara | 32 | 0 | 40.000 | 0,3 | 320.000 | 7,3 |
| `deck_cyan_frame` | andon | rara | 32 | 0 | 42.000 | 0,3 | 336.000 | 7,7 |
| `deck_painted_wings` | andon | lendaria | 40 | 0 | 56.000 | 0,4 | 616.000 | 14,0 |
| `aux_round_lamps_pair` | aux_lights | incomum | 12 | 20 | 15.000 | 0,1 | 67.500 | 1,5 |
| `aux_square_pair` | aux_lights | incomum | 12 | 20 | 16.000 | 0,1 | 72.000 | 1,6 |
| `aux_led_bar` | aux_lights | incomum | 14 | 20 | 18.000 | 0,1 | 81.000 | 1,8 |
| `aux_twin_round` | aux_lights | incomum | 14 | 20 | 19.000 | 0,1 | 85.500 | 1,9 |
| `aux_cannon` | aux_lights | incomum | 15 | 20 | 22.000 | 0,2 | 99.000 | 2,3 |
| `boxlight_dash_l` | box_light_l | comum | 6 | 0 | 6.000 | 0,0 | 12.000 | 0,3 |
| `boxlight_bulb_l` | box_light_l | comum | 7 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `boxlight_block_l` | box_light_l | comum | 8 | 0 | 10.000 | 0,1 | 20.000 | 0,5 |
| `boxlight_neon_l` | box_light_l | incomum | 8 | 20 | 11.000 | 0,1 | 49.500 | 1,1 |
| `boxlight_dash_r` | box_light_r | comum | 6 | 0 | 6.000 | 0,0 | 12.000 | 0,3 |
| `boxlight_bulb_r` | box_light_r | comum | 7 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `boxlight_block_r` | box_light_r | comum | 8 | 0 | 10.000 | 0,1 | 20.000 | 0,5 |
| `boxlight_neon_r` | box_light_r | incomum | 8 | 20 | 11.000 | 0,1 | 49.500 | 1,1 |
| `boxlight_dash_rear` | box_light_rear | comum | 5 | 0 | 5.000 | 0,0 | 10.000 | 0,2 |
| `boxlight_bulb_rear` | box_light_rear | comum | 6 | 0 | 7.000 | 0,1 | 14.000 | 0,3 |
| `boxlight_block_rear` | box_light_rear | comum | 6 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `boxlight_neon_rear` | box_light_rear | incomum | 7 | 20 | 9.000 | 0,1 | 40.500 | 0,9 |
| `boxlight_dash_top` | box_light_top | comum | 6 | 0 | 6.000 | 0,0 | 12.000 | 0,3 |
| `boxlight_bulb_top` | box_light_top | comum | 7 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `boxlight_block_top` | box_light_top | comum | 8 | 0 | 10.000 | 0,1 | 20.000 | 0,5 |
| `boxlight_neon_top` | box_light_top | incomum | 8 | 20 | 11.000 | 0,1 | 49.500 | 1,1 |
| `csign_classic` | cargo_sign | incomum | 14 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `csign_neon` | cargo_sign | incomum | 18 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `csign_marquee` | cargo_sign | rara | 24 | 0 | 28.000 | 0,2 | 224.000 | 5,1 |
| `csign_triple` | cargo_sign | rara | 28 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `csign_arch` | cargo_sign | rara | 30 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `stack_side_triple` | exhaust_stacks | comum | 14 | 0 | 20.000 | 0,1 | 40.000 | 0,9 |
| `stack_j_amber` | exhaust_stacks | incomum | 20 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `stack_neon_twin` | exhaust_stacks | incomum | 20 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `stack_shield_chrome` | exhaust_stacks | incomum | 20 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `fender_extension` | fenders | incomum | 12 | 20 | 16.000 | 0,1 | 72.000 | 1,6 |
| `fender_chrome_ribs` | fenders | incomum | 12 | 20 | 18.000 | 0,1 | 81.000 | 1,8 |
| `fender_neon_line` | fenders | incomum | 14 | 20 | 21.000 | 0,2 | 94.500 | 2,2 |
| `fender_led_dots` | fenders | incomum | 14 | 20 | 22.000 | 0,2 | 99.000 | 2,3 |
| `fender_checker_led` | fenders | rara | 16 | 20 | 26.000 | 0,2 | 208.000 | 4,7 |
| `fb_basic` | front_bumper | comum | 5 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `fb_fan_plate` | front_bumper | incomum | 16 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `fb_fan_red` | front_bumper | incomum | 16 | 0 | 27.000 | 0,2 | 121.500 | 2,8 |
| `fb_fan_amber` | front_bumper | incomum | 18 | 0 | 29.000 | 0,2 | 130.500 | 3,0 |
| `fb_fan_stripe` | front_bumper | incomum | 18 | 0 | 29.000 | 0,2 | 130.500 | 3,0 |
| `fb_fog_chrome` | front_bumper | incomum | 18 | 0 | 29.000 | 0,2 | 130.500 | 3,0 |
| `fb_bullbar_led` | front_bumper | incomum | 20 | 0 | 32.000 | 0,2 | 144.000 | 3,3 |
| `fb_fan_gold` | front_bumper | rara | 22 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `fb_smooth_chrome` | front_bumper | rara | 18 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `fb_fan_chrome` | front_bumper | rara | 20 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `fb_box_amber` | front_bumper | rara | 22 | 0 | 42.000 | 0,3 | 336.000 | 7,7 |
| `fb_box_steps` | front_bumper | rara | 24 | 0 | 46.000 | 0,3 | 368.000 | 8,4 |
| `fb_wrap_lamps` | front_bumper | rara | 30 | 0 | 48.000 | 0,3 | 384.000 | 8,7 |
| `fb_wrap_chrome` | front_bumper | lendaria | 26 | 0 | 52.000 | 0,4 | 572.000 | 13,0 |
| `fb_wrap_tower` | front_bumper | lendaria | 32 | 0 | 54.000 | 0,4 | 594.000 | 13,5 |
| `fb_deck_checker` | front_bumper | lendaria | 30 | 0 | 58.000 | 0,4 | 638.000 | 14,5 |
| `fb_deck_neon` | front_bumper | lendaria | 34 | 0 | 64.000 | 0,5 | 704.000 | 16,0 |
| `fb_wrap_deck4` | front_bumper | lendaria | 38 | 0 | 68.000 | 0,5 | 748.000 | 17,0 |
| `fb_wrap_deck_wide` | front_bumper | lendaria | 40 | 0 | 72.000 | 0,5 | 792.000 | 18,0 |
| `bumper_extension_lip` | front_lip | comum | 10 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `lip_neon_splitter` | front_lip | incomum | 14 | 20 | 19.000 | 0,1 | 85.500 | 1,9 |
| `lip_led_wing` | front_lip | incomum | 15 | 20 | 21.000 | 0,2 | 94.500 | 2,2 |
| `lip_checker_step` | front_lip | incomum | 14 | 20 | 24.000 | 0,2 | 108.000 | 2,5 |
| `lip_gold_bar` | front_lip | incomum | 16 | 20 | 26.000 | 0,2 | 117.000 | 2,7 |
| `front_trim_set` | front_trim | comum | 6 | 0 | 6.000 | 0,0 | 12.000 | 0,3 |
| `trim_chrome_triple` | front_trim | comum | 7 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `trim_led_band` | front_trim | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `grille_bars_led` | grille | comum | 12 | 0 | 16.000 | 0,1 | 32.000 | 0,7 |
| `grille_slats_neon` | grille | comum | 14 | 0 | 19.000 | 0,1 | 38.000 | 0,9 |
| `grille_panel_louver` | grille | incomum | 14 | 20 | 20.000 | 0,1 | 90.000 | 2,0 |
| `grille_rad_chrome` | grille | incomum | 15 | 20 | 21.000 | 0,2 | 94.500 | 2,2 |
| `grille_crest_chrome` | grille | incomum | 16 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `grille_honey_sun` | grille | incomum | 16 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `grille_panel_neon` | grille | incomum | 16 | 20 | 22.000 | 0,2 | 99.000 | 2,3 |
| `horn_triple` | horn | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `horn_twin_long` | horn | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `horn_ship` | horn | incomum | 14 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `jac_steel_rims` | hubcaps | comum | 9 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `hub_chrome` | hubcaps | comum | 8 | 0 | 10.000 | 0,1 | 20.000 | 0,5 |
| `hub_steel_cyan` | hubcaps | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `hub_chrome_pink` | hubcaps | comum | 12 | 10 | 14.000 | 0,1 | 28.000 | 0,6 |
| `fumi_sport_rims` | hubcaps | incomum | 14 | 20 | 20.000 | 0,1 | 90.000 | 2,0 |
| `hub_gold` | hubcaps | incomum | 16 | 30 | 22.000 | 0,2 | 99.000 | 2,3 |
| `hub_star_gold` | hubcaps | incomum | 16 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `wheel_spike_chrome` | hubcaps | incomum | 16 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `hub_led_ring` | hubcaps | incomum | 18 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `hub_neon_spinner` | hubcaps | rara | 22 | 0 | 32.000 | 0,2 | 256.000 | 5,8 |
| `int_chandelier_t416` | int_hang | incomum | 14 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `int_seat_velvet_t416` | int_seat | incomum | 14 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `int_shift_dragon_t416` | int_shift | incomum | 10 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `interior_curtain` | interior | comum | 8 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `interior_chandelier` | interior | incomum | 14 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `interior_tufted` | interior | incomum | 16 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `ladder_green` | ladder | comum | 12 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `ladder_neon` | ladder | comum | 12 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `ladder_chrome` | ladder | incomum | 10 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `mirror_stay_l` | mirror_stay | comum | 6 | 0 | 7.000 | 0,1 | 14.000 | 0,3 |
| `mirror_stay_frame` | mirror_stay | comum | 9 | 0 | 11.000 | 0,1 | 22.000 | 0,5 |
| `mirror_stay_truss` | mirror_stay | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `mirror_stay_box` | mirror_stay | comum | 10 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `mirror_stay_chain` | mirror_stay | incomum | 12 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `mirror_stay_grand` | mirror_stay | incomum | 18 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `mural_nami_fuji` | mural | incomum | 22 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `mural_koi` | mural | incomum | 22 | 0 | 28.000 | 0,2 | 126.000 | 2,9 |
| `mural_dragao_celeste` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_dragao_lua` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_mascara_azul` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_mascara_hannya` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_mascara_sakura` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_oni_lua` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_oni_templo` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_pantera_lua` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_tigre_branco` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_anime_cyber` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_anime_kitsune` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_anime_lua` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_anime_neon` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_anime_quimono` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_praia_amigas` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_praia_raposa_dourada` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `wall_praia_raposa_tropical` | mural | incomum | 22 | 0 | 30.000 | 0,2 | 135.000 | 3,1 |
| `mural_bijin_ogi` | mural | rara | 28 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `mural_hoo` | mural | rara | 28 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `mural_bijin_tsuki` | mural | rara | 28 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `mural_men` | mural | rara | 30 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `mural_kabuki` | mural | rara | 30 | 0 | 40.000 | 0,3 | 320.000 | 7,3 |
| `mural_tora_take` | mural | rara | 32 | 0 | 44.000 | 0,3 | 352.000 | 8,0 |
| `mural_tora_yuki` | mural | rara | 32 | 0 | 46.000 | 0,3 | 368.000 | 8,4 |
| `mural_musha` | mural | rara | 34 | 0 | 48.000 | 0,3 | 384.000 | 8,7 |
| `mural_ryu_nami` | mural | lendaria | 38 | 0 | 54.000 | 0,4 | 594.000 | 13,5 |
| `mural_ryu_kumo` | mural | lendaria | 40 | 0 | 58.000 | 0,4 | 638.000 | 14,5 |
| `rear_plate_custom` | plate | comum | 5 | 0 | 3.000 | 0,0 | 6.000 | 0,1 |
| `plate_led_rear` | plate | comum | 8 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `plate_wing_rear` | plate | incomum | 9 | 20 | 10.000 | 0,1 | 45.000 | 1,0 |
| `plate_bulbs_rear` | plate | incomum | 10 | 20 | 12.000 | 0,1 | 54.000 | 1,2 |
| `plate_chrome_front` | plate_front | comum | 5 | 0 | 3.000 | 0,0 | 6.000 | 0,1 |
| `plate_led_front` | plate_front | comum | 8 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `plate_wing_front` | plate_front | incomum | 9 | 20 | 10.000 | 0,1 | 45.000 | 1,0 |
| `plate_bulbs_front` | plate_front | incomum | 10 | 20 | 12.000 | 0,1 | 54.000 | 1,2 |
| `rb_basic` | rear_bumper | comum | 3 | 0 | 6.000 | 0,0 | 12.000 | 0,3 |
| `rb_square_row` | rear_bumper | incomum | 12 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `rb_chrome` | rear_bumper | incomum | 12 | 20 | 28.000 | 0,2 | 126.000 | 2,9 |
| `rb_round_twin` | rear_bumper | incomum | 20 | 0 | 28.000 | 0,2 | 126.000 | 2,9 |
| `rb_square_grid` | rear_bumper | incomum | 20 | 0 | 29.000 | 0,2 | 130.500 | 3,0 |
| `rb_round_grid` | rear_bumper | rara | 22 | 0 | 31.000 | 0,2 | 248.000 | 5,6 |
| `rb_neon_plate` | rear_bumper | rara | 24 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `rb_neon_rows` | rear_bumper | rara | 26 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `rb_target` | rear_bumper | rara | 26 | 0 | 36.000 | 0,3 | 288.000 | 6,6 |
| `rb_double_deck` | rear_bumper | rara | 26 | 0 | 38.000 | 0,3 | 304.000 | 6,9 |
| `rb_bullet` | rear_bumper | rara | 30 | 0 | 44.000 | 0,3 | 352.000 | 8,0 |
| `rb_torpedo` | rear_bumper | lendaria | 36 | 0 | 52.000 | 0,4 | 572.000 | 13,0 |
| `rb_grand_panel` | rear_bumper | lendaria | 40 | 0 | 72.000 | 0,5 | 792.000 | 18,0 |
| `rearpaint_dragao_lua_dourada` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_dragao_montanhas` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_dragao_sol_vermelho` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_dragao_templos` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_fumaca` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_galeria` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_kitsune` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_neon` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_nevoa` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_ondas` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_oni_negro` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_oni_ouro` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_mascara_sol` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_oni_lua_cheia` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_oni_lua_vermelha` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_oni_sakura` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_oni_templo` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_pantera_lua` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_pantera_negra` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_tigre_branco` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_cyber` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_lua` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_neon_a` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_neon_b` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_quimono_a` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_anime_quimono_b` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_praia_amigas` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `wallrear_praia_verao` | rear_paint | incomum | 12 | 0 | 14.000 | 0,1 | 63.000 | 1,4 |
| `rearpaint_koi` | rear_paint | incomum | 14 | 0 | 15.000 | 0,1 | 67.500 | 1,5 |
| `rearpaint_noh` | rear_paint | incomum | 14 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `rearpaint_kitsune` | rear_paint | incomum | 15 | 0 | 17.000 | 0,1 | 76.500 | 1,7 |
| `rearpaint_tengu` | rear_paint | incomum | 16 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `rearpaint_bijin` | rear_paint | incomum | 17 | 0 | 19.000 | 0,1 | 85.500 | 1,9 |
| `rearpaint_hoo` | rear_paint | incomum | 18 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `rearpaint_kabuki` | rear_paint | incomum | 18 | 0 | 21.000 | 0,2 | 94.500 | 2,2 |
| `rearpaint_shishi` | rear_paint | incomum | 19 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `rearpaint_oni` | rear_paint | incomum | 20 | 0 | 23.000 | 0,2 | 103.500 | 2,4 |
| `rearpaint_hannya` | rear_paint | incomum | 21 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `rearpaint_tora` | rear_paint | incomum | 22 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `rearpaint_ryu` | rear_paint | incomum | 24 | 0 | 28.000 | 0,2 | 126.000 | 2,9 |
| `rocket_round` | rocket | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `rocket_square` | rocket | comum | 11 | 0 | 13.000 | 0,1 | 26.000 | 0,6 |
| `rocket_twin` | rocket | incomum | 14 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `rocket_flat_neon` | rocket | incomum | 16 | 0 | 19.000 | 0,1 | 85.500 | 1,9 |
| `rocket_led` | rocket | incomum | 16 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `rocket_neon_dash` | rocket | incomum | 18 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `rocket_frame` | rocket | rara | 26 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `roofbox_chrome` | roof_box | comum | 15 | 0 | 18.000 | 0,1 | 36.000 | 0,8 |
| `roofcyl_chrome` | roof_box | incomum | 18 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `roofbox_led` | roof_box | incomum | 20 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `roofcyl_twin_led` | roof_box | incomum | 22 | 0 | 26.000 | 0,2 | 117.000 | 2,7 |
| `roofpaint_01` | roof_paint | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `roofpaint_dragao_lua_dourada` | roof_paint | incomum | 10 | 0 | 12.000 | 0,1 | 54.000 | 1,2 |
| `roofpaint_dragao_montanhas` | roof_paint | incomum | 10 | 0 | 12.000 | 0,1 | 54.000 | 1,2 |
| `wallroof_anime_neon` | roof_paint | incomum | 10 | 0 | 12.000 | 0,1 | 54.000 | 1,2 |
| `wallroof_praia_raposa` | roof_paint | incomum | 10 | 0 | 12.000 | 0,1 | 54.000 | 1,2 |
| `roofpaint_02` | roof_paint | comum | 11 | 0 | 13.000 | 0,1 | 26.000 | 0,6 |
| `roofpaint_03` | roof_paint | comum | 12 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `roofpaint_04` | roof_paint | incomum | 12 | 0 | 15.000 | 0,1 | 67.500 | 1,5 |
| `roofpaint_05` | roof_paint | incomum | 13 | 0 | 16.000 | 0,1 | 72.000 | 1,6 |
| `roofpaint_06` | roof_paint | incomum | 14 | 0 | 17.000 | 0,1 | 76.500 | 1,7 |
| `roofpaint_07` | roof_paint | incomum | 14 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `roofpaint_08` | roof_paint | incomum | 15 | 0 | 19.000 | 0,1 | 85.500 | 1,9 |
| `roofpaint_09` | roof_paint | incomum | 16 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `skirt_neon_twin` | side_skirts | incomum | 16 | 0 | 20.000 | 0,1 | 90.000 | 2,0 |
| `skirt_neon_dash` | side_skirts | incomum | 18 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `skirt_neon_diamond` | side_skirts | incomum | 18 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `skirt_neon_green` | side_skirts | incomum | 18 | 0 | 25.000 | 0,2 | 112.500 | 2,6 |
| `skirt_chrome_rails` | side_skirts | incomum | 14 | 0 | 28.000 | 0,2 | 126.000 | 2,9 |
| `skirt_neon_arch` | side_skirts | rara | 22 | 0 | 30.000 | 0,2 | 240.000 | 5,5 |
| `skirt_neon_gems` | side_skirts | rara | 22 | 0 | 32.000 | 0,2 | 256.000 | 5,8 |
| `skirt_neon_arrows` | side_skirts | rara | 24 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
| `step_metal` | steps | comum | 4 | 0 | 4.000 | 0,0 | 8.000 | 0,2 |
| `step_metal_led` | steps | comum | 6 | 0 | 7.000 | 0,1 | 14.000 | 0,3 |
| `kw_steps` | steps | comum | 10 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `step_lit_dx` | steps | incomum | 12 | 20 | 16.000 | 0,1 | 72.000 | 1,6 |
| `kw_steps_led` | steps | incomum | 12 | 20 | 18.000 | 0,1 | 81.000 | 1,8 |
| `underglow_dash` | underglow | incomum | 16 | 20 | 20.000 | 0,1 | 90.000 | 2,0 |
| `underglow_tube` | underglow | incomum | 18 | 20 | 22.000 | 0,2 | 99.000 | 2,3 |
| `underglow_twin` | underglow | incomum | 22 | 20 | 26.000 | 0,2 | 117.000 | 2,7 |
| `underglow_led` | underglow | incomum | 22 | 20 | 28.000 | 0,2 | 126.000 | 2,9 |
| `visor_single_line` | visor | comum | 7 | 0 | 8.000 | 0,1 | 16.000 | 0,4 |
| `visor_dash_short` | visor | comum | 8 | 0 | 9.000 | 0,1 | 18.000 | 0,4 |
| `visor_dash_long` | visor | comum | 9 | 0 | 10.000 | 0,1 | 20.000 | 0,5 |
| `visor_morse` | visor | comum | 10 | 0 | 11.000 | 0,1 | 22.000 | 0,5 |
| `visor_twin_line` | visor | comum | 10 | 0 | 11.000 | 0,1 | 22.000 | 0,5 |
| `visor_lamp_row` | visor | comum | 10 | 0 | 12.000 | 0,1 | 24.000 | 0,5 |
| `visor_split_bars` | visor | comum | 12 | 0 | 14.000 | 0,1 | 28.000 | 0,6 |
| `visor_v_band` | visor | incomum | 15 | 0 | 17.000 | 0,1 | 76.500 | 1,7 |
| `visor_v_split` | visor | incomum | 16 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `visor_v_step` | visor | incomum | 16 | 0 | 18.000 | 0,1 | 81.000 | 1,8 |
| `visor_chrome_v` | visor | incomum | 14 | 0 | 22.000 | 0,2 | 99.000 | 2,3 |
| `visor_v_chevron` | visor | incomum | 20 | 0 | 24.000 | 0,2 | 108.000 | 2,5 |
| `visor_neon_frame` | visor | incomum | 22 | 0 | 28.000 | 0,2 | 126.000 | 2,9 |
| `visor_chrome_louver` | visor | rara | 22 | 0 | 34.000 | 0,2 | 272.000 | 6,2 |
<!-- /PECAS -->
