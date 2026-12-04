# Progressão de desempenho: OFICINA COM NÍVEIS — PROPOSTA (T-593, PROMPT 31, Parte 1)

> **APROVADO pelo Marco em 2026-12-03: "aprovo recomendado"** (todas as 12 perguntas como recomendado; nome nos creditos: GDM Game Development Studio). Parte 2 liberada (T-600).

> **Status: IMPLEMENTADO na T-600 (Parte 2), atrás dos interruptores `progressao_desempenho`,
> `progressao_travas_campanha` e `progressao_sala_igual` (desligados = jogo de antes).** O texto abaixo é a proposta
> aprovada; a tabela final medida com o código do jogo está na seção 13 e em `docs/BALANCEAMENTO.md` ("Oficina com níveis").
> O que existia antes está em `docs/PROGRESSAO_ATUAL.md`.

Feita para a **próxima demo aberta** (níveis 1 a 3, fases 1 a 5) e já pensada para o jogo completo (níveis 4 e 5).
Números medidos na simulação real do jogo (Godot headless) com um protótipo que fica só em `game/tools_dev/`
(`progression_proto_t593.gd`); economia no simulador aprovado (`docs/economia/oficina_sim.py`).

## 1. Resumo em 10 linhas

1. **Visual e desempenho separados.** Decoração continua livre e com o peso que já tem (o peso cobra o preço da beleza).
   Desempenho vem só da **OFICINA**: 6 categorias, níveis 1 a 5 (N1 = de fábrica, grátis).
2. **Pneus · Motor · Turbo e escape · Freios · Suspensão · Chassi e proteção.** Cada nível melhora UM atributo principal;
   do N1 ao N5 o ganho medido fica entre **19% e 33%** (suspensão: ver o item 3.5, é a mais fraca).
3. **Reuso:** Motor N1/N3/N5 = `eng_i6_std` / `eng_i6_tuned` / `eng_v8`; Turbo N1/N3/N5 = `turbo_none` / `turbo_single` /
   `turbo_twin`; Pneus N3 = `tires_sport` (que hoje não faz nada e passa a funcionar); Freios N2 traz o `jake_brake`.
   Quem já comprou recebe o nível equivalente.
4. **Preço recomendado (economia aprovada):** N2 26.000 · N3 66.000 · N4 158.000 · N5 330.000 ¥ por categoria
   (= 0,6 / 1,5 / 3,6 / 7,5 vitórias médias do casual). Os preços do PROMPT 31 (2/5/12/25 vitórias) deixam o casual
   **118 dias** para completar: passam muito do alvo de ~2 meses.
5. **Com o preço recomendado:** casual com tudo N3 no **dia 10**, tudo N5 no **dia 39**, caminhão completo (decoração no
   topo + Oficina toda N5) no **dia 64**; intenso em 28 dias (0,44 do casual, igual à regra aprovada).
6. **Travas:** N3 pede vencer a fase 3, N4 a fase 6, N5 a fase 10. Cadeado com o motivo escrito.
7. **Rivais acompanham:** o chefe deixa de COPIAR o motor do jogador (+10%, regra de hoje, que faz a compra não valer nada)
   e passa a ter o **nível do jogador − 1, dentro de uma faixa da fase**. Melhorar ajuda, mas não ganha a corrida sozinho.
8. **Gemas, VIP e Passe nunca compram nível nem pulam trava.** Servidor confere os níveis pelo perfil dele.
9. **Interface:** aba **OFICINA** no lugar de MECÂNICA, com Oyassan, segmentos de nível, barras antes/depois, preço,
   cadeado e botão **MELHORAR** fixo embaixo (T-592), alvos ≥ 44 dp (T-586). Mockups em `docs/progressao/`.
10. **Pneu de chuva:** recomendação é **não** mexer na física por causa da chuva na demo (opção A); as opções B e C estão
    na seção 9 com o custo para a rede.

## 2. As 6 categorias

| Categoria | Atributo principal (o que melhora) | Efeito na simulação (um ponto só, Parte 2) | Reuso |
| --- | --- | --- | --- |
| **Pneus** | aderência: troca de faixa mais rápida, curva mais rápida sem raspar, aviso de curva mais tarde | `grip × multiplicador` (o bot e o servidor leem o mesmo número) | N3 = `tires_sport` (+12%) |
| **Motor** | aceleração e força com carga (subida com baú cheio) | torque máximo + peso do motor | N1 `eng_i6_std`, N3 `eng_i6_tuned`, N5 `eng_v8` |
| **Turbo e escape** | retomada (60–120 km/h, sair de curva, depois de batida) | ganho do turbo, atraso, rotação mínima | N1 `turbo_none`, N3 `turbo_single`, N5 `turbo_twin` |
| **Freios** | frenagem (distância de 100 a 0) | força do freio × multiplicador; freio-motor a partir do N2 | N2 inclui `jake_brake` |
| **Suspensão** | estabilidade: "perdoa o erro" na curva e o peso atrapalha menos a troca de faixa | ponto de perder a faixa 1,30 → 1,40 × a velocidade segura; deslize −30%; peso na troca de faixa −30%; balanço visual −30% | — (novo) |
| **Chassi e proteção** | resistência: aguenta mais batida antes de quebrar peça | dano recebido × multiplicador (peças e motor/direção) | — (novo) |

**Escapamentos:** proposta é que virem **só visual e som** (continuam com Destaque e o som próprio da T-347); o +2 a 3% de
torque deles entra no nível de Turbo e escape. Assim o jogador escolhe o escape pela cara e pelo ronco (pergunta P3).

**Som e Buzina** saem da aba (não são desempenho) e vão para DECORAÇÃO (pergunta P4).

## 3. Níveis e ganhos (medidos)

Caminhão de teste: baú padrão, 12,2 t (8 t + 4 t de carga + para-choques); "baú cheio" = 12 t de carga + decoração.
Cada linha mexe só naquela categoria (as outras em N1). Arquivo: `docs/progressao/fisica_niveis.csv`.
Gráfico: `docs/progressao/grafico_ganhos_niveis.png`.

![ganhos](progressao/grafico_ganhos_niveis.png)

### 3.1 Pneus

| Nível | Aderência | Troca de faixa (vazio / cheio) | Curva fechada sem perder a faixa | Velocidade perdida na curva 1,0 a 105 km/h |
| --- | --- | --- | --- | --- |
| N1 de fábrica | ×1,00 | 1,27 s / 1,93 s | 103 km/h | 10,0 km/h |
| N2 pneu de estrada (novo) | ×1,06 | 1,20 / 1,80 | 106 | 7,2 |
| **N3 pneu esportivo (`tires_sport`)** | ×1,12 | 1,13 / 1,70 | 109 | 4,6 |
| N4 pneu de competição (novo) | ×1,19 | 1,07 / 1,60 | 112 | 2,5 |
| N5 pneu "kaidō" (novo) | ×1,25 | 1,03 / 1,53 (−19% / −21%) | 115 (+11%) | 1,4 |

### 3.2 Motor

| Nível | Torque · peso a mais | 0–100 km/h | 60–120 km/h | Subida 6% com baú cheio |
| --- | --- | --- | --- | --- |
| N1 `eng_i6_std` | 1.400 N·m · 0 kg | 23,7 s | 23,5 s | 96 km/h |
| N2 I6 preparado (novo) | 1.550 · +40 kg | 22,0 | 20,9 | 103 |
| **N3 `eng_i6_tuned`** | 1.750 · +80 kg | 19,3 | 18,0 | 113 |
| N4 I6 de competição (novo) | 1.950 · +160 kg | 18,2 | 16,1 | 120 |
| **N5 `eng_v8`** | 2.200 · +300 kg | 17,8 (−25%) | 14,3 (−39%) | 127 |

O peso do V8 cobra: frenagem 75,8 → 78,6 m e a troca de faixa com baú cheio não melhora.

### 3.3 Turbo e escape

| Nível | Turbo | 60–120 km/h | 0–100 km/h | Subida 6% cheio |
| --- | --- | --- | --- | --- |
| N1 `turbo_none` | — | 23,5 s | 23,7 s | 96 km/h |
| N2 turbo pequeno (novo) | +10%, atraso 0,6 s | 21,5 | 22,4 | 101 |
| **N3 `turbo_single`** | +18%, 0,8 s | 20,2 | 21,4 | 105 |
| N4 turbo grande (novo) | +24%, 0,9 s, desde 1.400 rpm | 19,2 | 20,8 | 108 |
| **N5 `turbo_twin`** | +30%, 1,1 s, desde 1.300 rpm | 18,2 (−22%) | 20,2 (−15%) | 112 |

**Velocidade final:** hoje é 140 km/h para todos. Recomendo **manter** (a calibração das fases pela música usa esse
limite). Opção B (pergunta P5): o turbo também sobe o limite em +2/+4/+6/+8 km/h (N5 148 km/h).

**Atenção:** Motor N5 + Turbo N5 juntos dão −51% na retomada (60–120 de 23,5 s para 11,6 s). É o maior ganho do jogo; os
chefes da fase 10 em diante precisam acompanhar (seção 5).

### 3.4 Freios

| Nível | Freio | 100–0 km/h |
| --- | --- | --- |
| N1 | ×1,00 | 75,8 m |
| **N2 + freio-motor (`jake_brake`)** | ×1,06 | 71,3 m |
| N3 | ×1,12 | 67,6 m |
| N4 | ×1,19 | 63,8 m |
| N5 | ×1,25 | 60,8 m (−20%) |

### 3.5 Suspensão

| Nível | Perde a faixa a | Curva fechada sem perder a faixa | Deslize na curva 1,0 a 105 km/h | Troca de faixa com baú cheio |
| --- | --- | --- | --- | --- |
| N1 | 1,30 × a velocidade segura | 103 km/h | 0,18 m | 1,93 s |
| N2 | 1,325 × | 106 | 0,15 | 1,90 |
| N3 | 1,35 × | 108 | 0,13 | 1,83 |
| N4 | 1,375 × | 110 | 0,11 | 1,80 |
| N5 | 1,40 × | 112 (+8%) | 0,09 (−50%) | 1,77 (−8%) |

Diferença para os pneus: **pneu** sobe o limite inteiro (raspa mais tarde, troca de faixa mais rápida); **suspensão** não
deixa você mais rápido, ela "perdoa o erro" (raspa igual, mas demora mais para perder a faixa e escorrega menos) e diminui
o castigo do peso. Testei antes uma versão que tirava o atrito da curva: ela virava um upgrade de velocidade escondido e
fazia o caminhão perder a faixa MAIS vezes, por isso ficou assim. Na troca de faixa com peso o ganho é pequeno (−8%) de
propósito: mais que isso apagaria o custo do peso da decoração. Também dá para a suspensão resistir ao empurrão lateral
do chefe (`Collision._shove`); não medi isso nesta parte (pergunta P6).

### 3.6 Chassi e proteção

| Nível | Dano recebido | Batidas de carro de lado até quebrar a saia (80 de durabilidade) |
| --- | --- | --- |
| N1 | 100% | 2,8 |
| N2 | 94% | 3,0 |
| N3 | 88% | 3,2 |
| N4 | 81% | 3,4 |
| N5 | 75% | 3,7 (+33%) |

Vale também para o motor e a direção (a sobra de dano). Com a economia nova isso quer dizer menos peças na oficina grátis.

### 3.7 Tudo junto e o peso da decoração

| Tudo em | 0–100 | 60–120 | 100–0 | Troca de faixa vazio / cheio | Curva fechada sem perder a faixa |
| --- | --- | --- | --- | --- | --- |
| N1 | 23,7 s | 23,5 s | 75,8 m | 1,27 / 1,93 s | 103 km/h |
| N2 | 20,8 | 19,2 | 71,7 | 1,20 / 1,77 | 109 |
| N3 (máximo da demo) | 17,8 | 15,5 | 66,8 | 1,13 / 1,63 | 114 |
| N4 | 16,5 | 13,3 | 63,7 | 1,10 / 1,53 | 119 |
| N5 | 16,3 | 11,6 | 63,1 | 1,03 / 1,43 | 123 |

**O peso continua pesando:** a Oficina não mexe na massa. 1.240 kg de decoração (um caminhão bem enfeitado) tiram ~3% de
aderência e deixam o 0–100 ~14% e a troca de faixa ~6% mais lentos (fórmulas de `truck_sim.gd:116-126, 243`). A ficha
geral da Oficina mostra esse custo.

## 4. Preço e tempo (economia)

### 4.1 Preço por nível (o mesmo nas 6 categorias)

| | N2 | N3 | N4 | N5 | Uma categoria inteira | As 6 |
| --- | --- | --- | --- | --- | --- | --- |
| **PROMPT 31** (vitórias do casual) | 2 | 5 | 12 | 25 | 44 vitórias = 1,94 mi ¥ | 11,6 mi ¥ |
| **Recomendado** ¥ (economia aprovada, `curva_preco`) | **26.000** | **66.000** | **158.000** | **330.000** | 580.000 ¥ (13,2 vitórias) | 3,48 mi ¥ (79 vitórias) |
| Recomendado em vitórias | 0,6 | 1,5 | 3,6 | 7,5 | | |
| Preço base no `.tres` (economia de hoje e demo) | 6.500 | 16.500 | 39.500 | 82.500 | | |

Mesma regra da mecânica de hoje: o `.tres` guarda o preço base e o `curva_preco` multiplica por 4. Para comparar: toda a
mecânica de hoje custa 1,83 mi ¥ com ×4. **Sem tempo de espera:** a economia só tem espera no reparo; melhorar fica pronto
na hora.

### 4.2 Em que dia cada jogador chega (simulador, 12 sementes, mediana)

Regra do jogador simulado: depois de encher os encaixes vazios, divide o dinheiro meio a meio entre Oficina e decoração.
Chance de vitória: +5 pontos por nível de vantagem sobre o rival. Arquivos: `docs/economia/saida/oficina_marcos.csv`,
`oficina_resumo.json`; gráfico `docs/progressao/grafico_economia_oficina.png`.

| Preço | Jogador | Fase 3 | Fase 10 | 1º N3 | Todas N3 | Todas N5 | Decoração no topo | **Caminhão completo** |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PROMPT 31 | casual | 1,5 d | 21,5 | 12 | 21 | 118 | 91 | **118 d** |
| PROMPT 31 | intenso | 0,1 | 7,6 | 4 | 8 | 52 | 39 | 52 |
| ×0,5 | casual | 1,5 | 21 | 9 | 13 | 70 | 79 | 79 |
| ×0,35 | casual | 1,5 | 21,5 | 8,5 | 11 | 46 | 68 | 68 |
| **×0,3 (recomendado)** | **casual** | 1 | 21 | 8 | **10** | **39** | 64 | **64 d** |
| ×0,3 | regular | 1 | 13 | 6 | 7 | 29 | 47 | 47 (0,73) |
| ×0,3 | intenso | 0,1 | 7 | 3 | 4 | 17 | 28 | 28 (0,44) |
| ×0,25 | casual | 1,5 | 19,5 | 8 | 10 | 33 | 61 | 61 |

![economia](progressao/grafico_economia_oficina.png)

Leitura: o alvo aprovado (~2 meses para o casual "terminar") **vale com o preço ×0,3**; com os números do PROMPT 31 vira 4
meses. Ajustei o PREÇO DOS NÍVEIS, não a economia. Sensibilidade (×0,3, casual): chance de vitória por nível 0 / 5 / 10
pontos → caminhão completo 68,5 / 64 / 62 dias; quem gasta 2× mais na Oficina que na decoração: todas N5 no dia 32
(completo 65); quem gasta a metade: dia 61,5 (completo 65,5). A data final quase não muda: o dinheiro total é o mesmo.

### 4.3 Demo (fases 1 a 5, níveis 1 a 3)

A demo roda com a **economia de hoje** (`freeze_economy`, interruptores desligados): uma vitória paga ~140.000 ¥ e a Oficina
custa 6.500 / 16.500 ¥. Simulado: casual com tudo N3 **no 2º dia**, logo depois de vencer a fase 3. É uma provinha rápida
da Oficina (a demo inteira dura 2 a 4 dias de casual). Pergunta P8: deixar assim, ou dar preço próprio na demo.
Falta também pôr `f05` na demo (`data/edition/demo.tres` hoje tem f01–f04).

## 5. Travas e rivais

### 5.1 Travas

| Nível | Precisa | Na tela |
| --- | --- | --- |
| N2 | nada | preço |
| N3 | vencer a **fase 3** (Takeshi Mori, chuva no Litoral) | cadeado + "Vença a fase 3 (Takeshi Mori) para liberar o nível 3" |
| N4 | vencer a **fase 6** (revanche do Daigo Tanaka) | cadeado + motivo; na demo: segmento tracejado "versão completa" |
| N5 | vencer a **fase 10** (revanche da Miyuki Kanzaki) | idem |

### 5.2 Rivais acompanham (regra proposta)

Hoje o chefe copia o motor/turbo/escape do jogador +10% (`boss_setup.gd`): comprar motor não muda nada contra ele. Proposta:
**nível do chefe = média dos níveis do jogador − 1, preso entre o piso e o teto da fase** (as 6 categorias do chefe nesse
nível). A dificuldade dos chefes (Opções) continua mexendo na IA e passa a valer −1 / 0 / +1 nível (no lugar do +4/10/16% de
torque).

| Fase | f01 | f02 | f03 | f04 | f05 | f06 | f07 | f08 | f09 | f10 | f11 | f12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Chefe | Daigo | Reika Nakamura | Takeshi | Ren | Miyuki | Daigo (rev.) | Takeshi (rev.) | Reika Nakamura (rev.) | Ren (rev.) | Miyuki (rev.) | Renji | Daichi |
| Piso–teto do chefe | 1–2 | 1–2 | 1–2 | 1–3 | 2–3 | 2–4 | 2–4 | 2–4 | 3–5 | 3–5 | 3–5 | 3–5 |
| Nível típico do jogador | 1 | 1 | 2 | 2 | 2 | 3 | 3 | 3 | 4 | 4 | 4 | 5 |

Assim: com tudo N1 o chefe das fases 1 a 3 também é N1 (dá para vencer pilotando bem); quem melhorou fica um nível na
frente (ajuda, não decide); quem está muito na frente encontra o teto da fase só nas primeiras fases, e das fases 6 em
diante o chefe sobe junto. Os rivais de frete seguem a mesma conta sem piso (nível do jogador − 1, mínimo 1).

## 6. Bot nas fases 1 a 12

Ferramenta: `game/tools_dev/measure_progression_campaign_t593.gd` (a fase calibrada de verdade: pista esticada pela
música, eventos, trânsito, 1 contra 1 lado a lado, caminhão do chefe do nível da fase, IA de chefe Normal). O "jogador" é um
bot difícil que não duela; prazo = o da fase. Arquivos `docs/progressao/camp_*.csv`; gráfico
`docs/progressao/grafico_campanha_bot.png`.

**Aviso honesto:** o bot é um piloto pior que um humano contra o chefe (não briga de volta quando o chefe fecha a faixa;
perde ~15–20 s no duelo comparado a correr sozinho). Por isso o número que vale é a **comparação** entre níveis e regras,
não a porcentagem de vitória em si. 3 corridas por caso: é indicação, não estatística.

### 6.1 Só o caminhão (sem trânsito): quanto o nível encurta a fase

| Fase | Tempo de referência | N1 | N2 | N3 | N4 | N5 | N1 → N5 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| f01 Montanha | 234,6 s | 230,0 | 223,5 | 217,1 | 211,2 | 206,8 | −10% |
| f02 Viaduto | 244,9 | 208,4 | 201,8 | 195,7 | 190,3 | 186,3 | −11% |
| f03 Litoral (chuva) | 224,6 | 180,4 | 176,2 | 172,7 | 170,2 | 168,8 | −6% |
| f04 Montanha | 235,0 | 230,4 | 223,9 | 217,5 | 211,5 | 207,1 | −10% |
| f05 Litoral | 237,4 | 190,7 | 186,3 | 182,8 | 180,2 | 178,8 | −6% |
| f06 Montanha | 257,4 | 252,8 | 245,3 | 238,1 | 231,2 | 226,0 | −11% |
| f07 Litoral | 257,0 | 202,1 | 197,5 | 193,8 | 190,9 | 189,4 | −6% |
| f08 Viaduto (chuva) | 223,6 | 194,6 | 188,4 | 182,7 | 177,6 | 173,8 | −11% |
| f09 Montanha | 255,0 | 250,8 | 243,3 | 236,1 | 229,3 | 224,1 | −11% |
| f10 Litoral (chuva) | 224,7 | 180,5 | 176,3 | 172,8 | 170,3 | 168,9 | −6% |
| f11 Viaduto | 269,0 | 236,8 | 229,8 | 223,2 | 217,3 | 212,6 | −10% |
| f12 Montanha | 314,6 | 305,3 | 296,1 | 287,4 | 279,0 | 272,7 | −11% |

Cada nível vale ~2 a 2,5% do tempo da fase; tudo N5 = 6% (Litoral, muita reta no limite de 140 km/h) a 11% (Montanha e
Viaduto, curvas e subidas). **Com N1 nenhuma fase é impossível:** sem trânsito o N1 chega 4 a 55 s antes do tempo de
referência e muito antes do prazo (293 a 393 s). Com trânsito o bot N1 também chegou no prazo em todas as 36 corridas.

### 6.2 Duelo contra o chefe: regra de hoje × regra proposta (vitórias do bot em 3)

| Fase | Hoje N1 | Hoje típico | Hoje N5 | Proposta N1 | Proposta típico | Proposta N5 | Chefe na proposta (N1 / típ. / N5) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| f01 | 0 | 0 | 0 | 0 | 0 | 3 | 1 / 1 / 2 |
| f02 | 0 | 0 | 0 | 1 | 1 | 3 | 1 / 1 / 2 |
| f03 | 0 | 0 | 0 | 0 | 1 | 2 | 1 / 1 / 2 |
| f04 | 0 | 0 | 0 | 0 | 3 | 0 | 1 / 1 / 3 |
| f05 | 1 | 0 | 0 | 1 | 0 | 0 | 2 / 2 / 3 |
| f06 | 2 | 2 | 3 | 1 | 2 | 2 | 2 / 2 / 4 |
| f07 | 0 | 2 | 1 | 0 | 2 | 1 | 2 / 2 / 4 |
| f08 | 1 | 1 | 2 | 0 | 3 | 1 | 2 / 2 / 4 |
| f09 | 3 | 3 | 3 | 1 | 2 | 2 | 3 / 3 / 4 |
| f10 | 2 | 0 | 1 | 0 | 1 | 1 | 3 / 3 / 4 |
| f11 | 0 | 2 | 2 | 1 | 1 | 0 | 3 / 3 / 4 |
| f12 | 1 | 2 | 2 | 1 | 2 | 2 | 3 / 4 / 4 |
| **Total (de 36)** | **10** | **12** | **14** | **6** | **18** | **17** | |

![campanha](progressao/grafico_campanha_bot.png)

Leitura:
- **Regra de hoje:** nas fases 1 a 5 o bot com tudo N5 venceu **0 de 15**, igual ao N1: o chefe copia o motor e a compra
  não muda nada. Isso confirma o achado do levantamento.
- **Regra proposta:** no nível típico da fase o bot vence ~metade (18 de 36: "justo"); com N1 vence pouco (6 de 36), mas
  nunca estoura o prazo (difícil, não impossível; um humano vai melhor que o bot, e existe a dificuldade Fácil); com N5
  vence 17 de 36: das fases 4 em diante o chefe sobe até o teto e **N5 não vira passeio**. Só nas fases 1 e 2 o N5 ganha
  sempre (o teto do chefe é 2), mas ninguém chega lá com N5 (N5 só depois da fase 10).
- A variação entre fases (f04 típico 3/3, f05 típico 0/3) é do duelo e do trânsito, não do nível. A Parte 2 refaz a medida
  com mais corridas e com o jogo de verdade (o Marco jogando N1 nas fases 1 a 3).

## 7. Multiplayer

| Regra | Como |
| --- | --- |
| Quem manda nos níveis | o **perfil do servidor** (campo novo `perf: {pneus: n, ...}` por caminhão/vaga). O descritor leva os níveis, mas o servidor ignora os do cliente (igual ao motor hoje, `server_main.gd:145`). |
| Comprar nível online | ação nova `perf_up <categoria>`: o servidor confere preço, saldo e trava (fase vencida no perfil dele). |
| Brecha de hoje | ao adotar o perfil do cliente (`profile_store.gd:56-63`), os níveis ficam os do servidor (como a carteira de gemas). Sem isso, um save editado com N5 passaria. |
| Regra de sala **"Desempenho"** | **livre** (cada um com os seus níveis; padrão entre amigos) ou **igual para todos** (todos em N3 em tudo; o peso da decoração continua de cada um). Sala pública futura: igual. |
| Mesma simulação | os níveis viram números no `TruckSim` pelo `TruckConfig.apply`, no cliente e no servidor; sobe o protocolo (39) e precisa APK novo. |

## 8. Gemas, VIP e Passe

Nunca compram nível, nunca pulam trava, nunca dão desconto em nível. O VIP não tem benefício de desempenho. O Passe não
dá nível. A Parte 2 ganha um teste que tenta comprar nível com gema e espera recusa (cliente e servidor).

## 9. Pneu de chuva (DECISÃO DO MARCO; não implementar sem aprovar)

Hoje a chuva (fases 3, 8 e 10 e a opção de clima) é só visual. O PROMPT_23BC proibiu mexer na física por causa da chuva.

| Opção | Como fica | Prós | Contras | Rede |
| --- | --- | --- | --- | --- |
| **A. Não mexer (recomendado para a demo)** | chuva continua só visual | zero risco; calibração das fases intacta; nada novo para explicar | perde um motivo de estratégia | nada |
| B. Chuva tira aderência de todos | aderência ×0,85 com chuva (todos, inclusive o chefe); Pneus N3+ recuperam parte | chuva vira desafio real; dá valor aos Pneus | fases 3, 8 e 10 ficam mais lentas: precisam recalibrar com a música; mais saídas de faixa para iniciante | o clima já vai no setup da sala (protocolo 33); o fator entra no `TruckSim` dos dois lados: sobe o protocolo, APK novo |
| C. Item "pneu de chuva" | B + um item separado (compra única) que anula a perda na chuva e tira 3% no seco | escolha estratégica antes da corrida | mais uma tela/escolha; jogador esquece de trocar e se frustra | igual à B + o item no perfil do servidor |

Medido (opção B, aderência ×0,85, sem trânsito): f03 180,4 → 186,7 s (+3,5%), f08 194,6 → 206,4 s (+6%), f10 180,5 →
186,8 s (+3,5%) com tudo N1; com Pneus/todos N3 na chuva, f03 177,3 s (o N3 recupera quase toda a perda). No duelo (os dois
na chuva) o resultado quase não mudou (f03 0/3, f08 3/3, f10 1/3 no nível típico), porque o chefe sofre igual. Ou seja: a
opção B deixa as 3 fases ~4–6% mais lentas e dá motivo para os Pneus, mas não muda quem ganha. Arquivos
`docs/progressao/camp_chuva_*.csv`. **Recomendação:** A na demo; se quiser chuva com efeito, B no jogo completo, depois da
Oficina pronta, com as 3 fases recalibradas.

## 10. Interface: aba OFICINA

Mockups (rascunho, não é o jogo): `docs/progressao/oficina_pc.png` (PC, demo depois da fase 3, botão ativo) e
`docs/progressao/oficina_celular.png` (celular 1200×540 com UiScale 1,3, antes da fase 3, cadeado). Gerador:
`python -I docs/progressao/gerar_mockups.py`.

![PC](progressao/oficina_pc.png)
![Celular](progressao/oficina_celular.png)

- **Lista da esquerda:** as 6 categorias, cada uma com ícone, nível em 5 segmentos (âmbar = tem, verde = o próximo, tracejado
  = N4/N5 fora da demo), preço do próximo ou cadeado com o motivo. Linha de 42 unidades ≈ 44 dp no celular.
- **Ficha da direita:** nome e "Nível 2 → 3", barras antes/depois dos 6 atributos (aceleração, retomada, aderência,
  frenagem, estabilidade, resistência) com o número de verdade (s, m, %), e o botão **MELHORAR · preço** na barra fixa
  (`GarageActionBar`, T-592), 48 unidades ≈ 50 dp; desligado mostra o motivo em vermelho embaixo.
- **Ficha geral:** peso da decoração e quanto ele custa em aceleração, troca de faixa e aderência.
- **Oyassan** comenta a categoria escolhida (texto em `data/i18n/`, PT e EN). Exemplos: "Pneu bom segura a curva. Mas com o
  baú cheio, quem segura o caminhão é a suspensão."; "Primeiro vence o Takeshi na chuva. Depois eu ponho o pneu esportivo.";
  "V8 empurra, mas pesa: freia mais tarde."
- **Caminhão no centro** como hoje; o próximo nível aparece já na prévia das barras (o caminhão não muda de cara).

## 11. Como a Parte 2 implementaria (para o Marco saber o tamanho)

1. Dados: `game/data/performance/<categoria>_n<k>.tres` (classe nova `PerfLevelDef`: categoria, nível, preço, fase da trava,
   motor/turbo usados, multiplicadores). Motores/turbos novos: `eng_i6_plus`, `eng_i6_race`, `turbo_small`, `turbo_big`.
   `UpgradeDef` e os `.tres` atuais ficam (só ganham o mapeamento).
2. Simulação: um único ponto (`TruckConfig.apply` → campos novos no `TruckSim`: `grip_mult`, `brake_mult`, `escape_add`,
   `slide_mult`, `lane_weight_mult`, `damage_mult`), igual no servidor. O protótipo `game/tools_dev/progression_proto_t593.gd`
   mostra exatamente as 3 linhas que mudam no `step()`.
3. Save: `perf` por caminhão (vaga); migração: `eng_i6_tuned` → Motor N3, `eng_v8` → N5, `turbo_single` → N3,
   `turbo_twin` → N5, `jake_brake` → Freios N2, `tires_sport` → Pneus N3 (mesmo sem a fase vencida: já pagou).
4. Servidor, chefes, UI, flags `progressao_desempenho`, `progressao_travas_campanha`, `progressao_sala_igual`, testes.

## 12. Perguntas para o Marco

1. **P1 — Aprova as 6 categorias e o que cada uma faz** (seção 2 e 3)?
2. **P2 — Preço:** aprova o **×0,3** (N2 26.000 · N3 66.000 · N4 158.000 · N5 330.000 ¥) para o casual terminar em ~64 dias?
   Ou prefere os números do PROMPT 31 (118 dias), ou o ×0,5 (79 dias)?
3. **P3 — Escapamentos** viram só visual e som (o +2–3% de torque vai para o nível de Turbo)?
4. **P4 — Aba OFICINA no lugar de MECÂNICA** e Som/Buzina mudam para DECORAÇÃO?
5. **P5 — Velocidade final:** manter 140 km/h para todos (recomendado) ou o turbo sobe até +8 km/h?
6. **P6 — Suspensão** é a categoria de efeito mais fraco (+8% na curva, −50% no deslize, −8% na troca de faixa com peso).
   Aceita assim, ou quer que ela também segure o empurrão lateral do chefe (mais trabalho na Parte 2)?
7. **P7 — Chefe acompanha** (nível do jogador − 1 dentro da faixa da fase), no lugar de copiar o motor +10%?
8. **P8 — Demo:** a Oficina na demo sai quase de graça (economia antiga): deixar, ou preço próprio para a demo?
   E pôr a fase 5 na demo (hoje são 4)?
9. **P9 — Travas** N3 = fase 3, N4 = fase 6, N5 = fase 10: ok?
10. **P10 — Sala online "Desempenho: igual para todos"** = todos em N3: ok, ou outro nível?
11. **P11 — Pneu de chuva:** opção A (nada, recomendado), B ou C (seção 9)?
12. **P12 — Nomes dos níveis** (ex.: Pneus "de estrada / esportivo / competição / kaidō"; Motor "I6 preparado / I6 de
    competição"): quer escolher, ou deixo nomes simples "Nível 2…5"?

## 13. Tabela final (T-600, medida com o código do jogo)

A tabela de níveis, preços, travas e ganhos medida com `PerfApply` + `PerfStats` (o mesmo código da corrida) está em
`docs/BALANCEAMENTO.md`, seção "Oficina com níveis". Gerar de novo:
`godot --headless --path game -s res://tools_dev/perf_table_t600.gd -- --out=ARQ.md`.
Diferenças em relação à proposta acima: nenhuma de regra; os números da seção 3 vinham do protótipo
(`progression_proto_t593.gd`), os da tabela final vêm do jogo. Fase 5 na demo: ainda não (demo continua f01–f04).
