# Loja, gemas, Passe, VIP e kits dos chefes: PROPOSTA (T-487, parte 1, só desenho)

Status: **PROPOSTA para o Marco decidir. Nada disto está no jogo.** Nenhum arquivo de `game/` foi mudado.
**T-488 (2026-11-19, parte 2):** respostas do Marco aplicadas (seção **"Decisões do Marco"** logo abaixo do resumo). Os
pontos ainda abertos continuam na seção 9. Documentos novos desta parte: `docs/TERMOS_LEGAIS.md` (todos os termos e a tela
de idade/autorização) e `docs/LOJA_LACUNAS_E_DEMO.md` (o que já existe no jogo, o que falta e o que entra na demo).

**Avisos sobre o que esta tarefa pedia:**
- `docs/PROMPT_28_LOJA_PASSE_VIP_GEMAS.md` e `docs/PLANO_DEMO_ECONOMIA_SITE_COMUNIDADE.md` **não existem** (procurei
  com Glob, Grep e no `git log`, também por variações do nome). Este documento segue só o texto da T-487 e os docs que
  existem (`ECONOMIA.md`, `ECONOMIA_ATUAL.md`, `CONTA_LOJA.md`, `DECISOES.md`, `MULTIPLAYER.md`, `DIRECAO_UI.md`).
- O "simulador do PROMPT_24" também não existe com esse nome. Usei o **simulador da economia da T-432**
  (`docs/economia/simulador.py`, cenário `proposta`, aprovado pelo Marco), sem mudar nada nele. As gemas foram contadas
  por cima dele em `docs/economia/gemas_sim.py`.

Arquivos desta proposta (nenhum dentro de `game/`):

| Arquivo | O que é |
| --- | --- |
| `docs/LOJA_PROPOSTA.md` | este documento |
| `docs/economia/loja_catalogo.py` | lê **todas** as peças de `game/data/parts` e classifica cada uma (tabela do apêndice A) |
| `docs/economia/gemas_sim.py` | conta as gemas ganhas jogando, usando o jogador simulado da T-432 |
| `docs/economia/saida/loja_catalogo.csv` / `.md`, `loja_kits.json`, `gemas_resumo.json`, `gemas_diario_*.csv` | resultados |
| `docs/loja_mockups/*.svg` e `*.png` (+ `gerar_mockups.py`) | rascunhos das telas (abrem no navegador) |

---

## Resumo em 12 linhas

1. **Cinco tipos de venda:** SÓ_IENE (221 peças + toda a mecânica e carrocerias), IENE_OU_GEMA (50 raras e lendárias),
   SÓ_GEMA (6 peças de interior + visuais novos), KIT_CHEFE (59 exclusivas) e PASSE (9 peças fora da loja). 36 retiradas não vendem.
2. **Gema = tempo ou visual.** Uma peça rara/lendária pode sair por gema, mas é **a mesma peça** que o iene compra. Motor,
   turbo, escape, pneus, freio-motor e carrocerias: **só iene, sempre**. Gema nunca vira iene.
3. **Achado importante:** peça de decoração **não é só visual** no nosso jogo (o Destaque vira Fama, frete e trava de fase;
   o peso entra na física). Por isso item de gema, de kit e do Passe tem **peso e durabilidade dentro da faixa da loja** e
   **Destaque no máximo o teto do encaixe**. Hoje 54 exclusivas passam do teto (seção 1.3).
4. **Kits dos chefes:** 9 kits (1 por chefe; Renji e Daichi têm também um kit alternativo). Renji e Daichi já têm as peças;
   os chefes 1 a 5 **só têm as pinturas**, que continuam **grátis** como prêmio. Faltam ~20 peças novas (4 por chefe).
5. **Preço dos kits:** 600 💎 (chefes 1–5; 500 💎 se o Marco escolher a opção D da seção 2.4), 1.200/1.300 💎
   (Renji/Daichi principal), 900/1.000 💎 (alternativos).
   Libera ao vencer o chefe pela 1ª vez; o do Daichi só com a Campanha 12/12.
6. **Gemas jogando:** 350 (1ª vitória de cada chefe) + 325 (15 conquistas) + 150 (faixa grátis do Passe) = **825 💎 numa
   temporada**, para casual, regular e intenso (o teto diário de XP iguala os três). Compra **1 lendária + 1 rara** ou
   **1 kit de chefe**: ~3,6% do que a gema compra. Nada de gema por repetir fase.
7. **Pacotes:** 100 / 525 / 1.100 / 2.875 / 6.000 💎 (bônus 0 / 5 / 10 / 15 / 20%) na régua do Marco (100 💎 = US$ 0,99),
   pacote inicial único (500 💎 + pintura de estreia) e "Pacote do chefe" (kit + gemas). Faixas em R$ na seção 4.
8. **Passe da temporada 1 "Festival das Lanternas":** 8 semanas, 50 níveis, 600 XP por nível, teto de 700 XP por dia.
   Grátis: 150 💎, 75.000 ¥, 2 rodas, vales de tanque/oficina. Premium (**US$ 7,99 / R$ 39,90, a confirmar**): só visual
   + 350 💎 (3 deques raros, 4 rodas...).
9. **O Passe não vence:** depois da temporada dá para continuar subindo de nível. Ninguém perde o que ganhou ou comprou.
   **Depois do nível 50 (decisão do Marco):** o XP vira só iene (nível de bônus = 2.500 ¥ fixos), sem gemas nem itens.
10. **VIP (assinatura):** só conveniência: 2º mecânico, vale diário de oficina (proposta nova), +5 montagens salvas,
    1 visual fixo por mês. Sem ¥, sem Fama, sem tanque extra. Preço revisto: **US$ 2,99/mês** (proposta). Cancelou: perde
    só as conveniências. **Acelerar automático saiu do VIP: é grátis para todos, em todos os modos** (decisão do Marco).
11. **Online sem pagar para ganhar:** o servidor confere direitos e gemas (P64); acelerar automático é de todos.
12. **Antes de cobrar:** advogado (ECA Digital, Marco Legal dos Games, CDC: ver `docs/TERMOS_LEGAIS.md`), servidor sem
    "adotar perfil do cliente" (`CONTA_LOJA.md` E2) e os pontos que ainda faltam na seção 9.

---

## Decisões do Marco (T-488, 2026-11-19)

Legenda da coluna "Como ficou": **Marco** = decidido por ele; **por sugestão** = o Marco disse "pode aplicar suas
sugestões e me informa depois" (aplicado, ele pode desfazer); **confirmar** = resposta ambígua, adotei a leitura mais
provável e ele confirma; **pendente** = continua pergunta (seção 9).

| # | Assunto | Resposta do Marco | Como ficou | Onde mudou |
| --- | --- | --- | --- | --- |
| 9.1 | Destaque das exclusivas acima do teto e Destaque dos itens só visuais | "tenho que ver" | **pendente**, agora com recomendação em números e exemplos | seção 1.3.1 |
| 9.3 | 20 peças novas dos chefes 1–5 ou variantes | "preciso ver isso ainda" | **pendente**, com comparação de custo e tempo (Blender, Meshy, variantes, misto) | seção 2.4 |
| 9.5 | Preço do Passe Premium (manter US$ 29,99 ou ~US$ 7,99) | "sim" | **confirmar**: adotado **US$ 7,99 / R$ 39,90** (faixa 39,90–44,90). Sem opção de comprar o Premium com gemas (ver 5.6) | seções 5.1, 5.6, 7.3 |
| 9.6 | O que acontece depois do nível 50 e com quem não terminou | "quem terminou passa a ganhar só iene" | **Marco** (regra) + números meus (2.500 ¥ por nível de bônus, mesmo teto de XP) | seção 5.4 |
| 9.8 | Acelerar automático | liberado para **todos, em todos os modos** (online também) | **Marco**: sai do VIP | seções 6.1, 6.3 |
| 9.9 | VIP: benefício no lugar do acelerar automático e preço | "reavalie" | **pendente** (escolha do benefício) com recomendação: vale diário de oficina; preço **US$ 2,99/mês** | seção 6.1 |
| 9.10 | Estorno de pacote de gemas revoga o item comprado com elas | sem resposta → "pode aplicar suas sugestões" | **por sugestão**: revoga (as compras com gema mais recentes até o saldo voltar a zero) | seção 8.3 |
| 9.11 | Tirar "recuperar pagamento" das gemas | sem resposta → "pode aplicar suas sugestões" | **por sugestão**: gema **nunca** recupera pagamento (gema nunca vira ¥); só anúncio | seção 1.5 |
| 9.15 | Menores e advogado | quer um **termo** com a idade e a autorização, e todos os termos legais | feito: `docs/TERMOS_LEGAIS.md` (lista, rascunhos, fluxo da tela). O que precisa de advogado está marcado lá | seção 8.5 |

Efeitos que o Marco precisa saber:
- A tarefa **T-465** do quadro ("acelerar automático VIP, `VipProvider` stub, flag `vip_auto_acelerar`") precisa mudar de
  escopo: virou **opção grátis para todos** (Opções > Controles), sem `VipProvider` e sem flag de VIP.
- O código de hoje ainda tem `recover_pay` na lista `GemProvider.USES` (`game/scripts/economy/gem_provider.gd`). Não mexi
  (esta tarefa é só desenho); sai quando a loja for implementada.
- `docs/CONTA_LOJA.md` (d) dizia "nada já usado é tomado de volta" no estorno de gemas: ganhou uma nota apontando para a
  regra nova (seção 8.3 daqui).

---

## 0. Regras fixas e o que já estava decidido

**Regras fixas (Marco + lei), valem para tudo abaixo:**

| Regra | Como este documento cumpre |
| --- | --- |
| Nada aleatório pago (ECA Digital, Lei 15.211/2025, art. 20) | Todo pacote, kit e nível do Passe tem **conteúdo fixo, mostrado antes** (lista completa na tela de confirmação). Sem roleta, sem caixa, sem "chance de" |
| Gema compra visual e tempo, nunca desempenho | Mecânica e carrocerias só com ¥; gema em peça de ¥ = a mesma peça (atalho de tempo); itens só de gema com teto de Destaque e peso da loja |
| Gema jogando é pouca | Só: 1ª vitória contra cada chefe, conquistas (uma vez cada) e faixa grátis do Passe. Repetir fase não dá gema |
| Nem tudo pode ser comprado com gema | 221 peças + mecânica + carrocerias + cores de peça são só ¥ |
| Compras reais só pelo Google Play Billing | Produtos no Play Console; PC fica com o `NoBillingProvider` (`CONTA_LOJA.md` seção e) |

**Já decidido pelo Marco (T-456, `docs/DECISOES.md`):** americana US$ 4,99; pinturas US$ 1,99; buzinas US$ 0,99;
**100 gemas US$ 0,99**; **Passe US$ 29,99** (trocado na T-488 para US$ 7,99, confirmar); teto de **2 atalhos de gema por dia**; público **13+**; pessoa física;
PC não vende por enquanto; contas `tester` liberam o que é pago sem ¥ nem Fama extra.

**Onde esta proposta muda o que estava escrito (o Marco precisa confirmar):**

| Antes | Agora (proposta) | Por quê |
| --- | --- | --- |
| `CONTA_LOJA.md` (f): "peças de decoração: **nunca a peça**, só peles" | Raras e lendárias da loja também por gema (**a mesma peça**, como atalho de tempo) | Pedido da T-487 (tipo IENE_OU_GEMA). Fica dentro da regra "gema compra tempo" |
| `CONTA_LOJA.md` (d): estorno de gema "nada já usado é tomado de volta" | O item comprado com a gema estornada **volta a ficar trancado** (**aplicado por sugestão, T-488**) | Pedido da T-487 ("retirar itens do save via servidor"), seção 8.3 |
| T-456: Passe US$ 29,99 | **US$ 7,99 / R$ 39,90** (T-488, Marco respondeu "sim"; **confirmar**) | Ver seção 5.6 |
| T-465: acelerar automático como recurso VIP | **Grátis para todos, em todos os modos** (Marco, T-488) | Ver seção 6.3 |

---

## 1. Catálogo: todas as peças classificadas

### 1.1 Os cinco tipos

| Tipo | O que é | Quem pode ter | Exemplo |
| --- | --- | --- | --- |
| **SO_IENE** | Compra só com ¥ | todos, jogando | para-choque incomum, V8, turbo, carroceria tanque |
| **IENE_OU_GEMA** | A **mesma** peça da loja de ¥, que também sai por gema (atalho de tempo) | todos (¥) ou quem tem gema | lendária "Cromado envolvente" (572.000 ¥ na curva nova, ou 450 💎) |
| **SO_GEMA** | Visual sem preço em ¥; Destaque e peso nunca acima da loja | quem tem gema | banco de couro do interior, pintura perolada (a criar) |
| **KIT_CHEFE** | Exclusiva de um chefe; só na tela do kit, depois de vencê-lo; nunca na loja comum | quem venceu o chefe | deque do Oyabun (Daichi) |
| **PASSE** | Prêmio fixo de um nível do Passe | quem chega ao nível (grátis ou Premium) | roda estrela (grátis, nível 28), deque torii (Premium, nível 50) |

### 1.2 Contagem (gerada por script a partir de `game/data/parts/*.tres`, 381 arquivos)

| Tipo | Peças | Soma ¥ hoje | Soma 💎 (proposta) |
| --- | --- | --- | --- |
| SO_IENE | 221 (154 incomuns, 50 comuns, 17 clássicas) | 3.875.000 | — |
| IENE_OU_GEMA | 50 (39 raras, 11 lendárias) | 2.095.000 | 14.700 |
| SO_GEMA | 6 (interior da T-390) | — | 720 |
| KIT_CHEFE | 59 (23 pinturas-prêmio grátis + 36 exclusivas de Renji e Daichi) | — | 7.400 em 9 kits (7.200 avulsas) |
| PASSE | 9 (3 deques raros T-382 + 6 rodas T-407) | — | — |
| Retiradas (não vendem) | 36 | — | — |

- Hoje **271 peças se compram com ¥** (eram 259 na T-432; entraram as da T-416/T-419/T-423). Com a regra nova, 221 ficam
  só ¥ e 50 ganham a opção de gema.
- Preço ¥ da tabela = o de **hoje** nos arquivos. Com a curva aprovada na T-432 (`curva_preco`): comum ×2, incomum ×4,5,
  rara ×8, lendária ×11, mecânica ×4, modelos ×3.
- **Preço em gemas (proposta):** rara **250 💎**, lendária **450 💎** (≈ US$ 2,50 e US$ 4,50 na régua do Marco). Raciocínio:
  as gemas grátis de uma temporada (825) compram 1 lendária + 1 rara, e não mais que isso.
- Tabela completa, peça a peça, no **apêndice A** (para nenhuma ficar esquecida).

**Por que só raras e lendárias viram IENE_OU_GEMA:** comuns e incomuns são o ciclo do jogo ("correr → ganhar → decorar")
e custam de 0,1 a 3 vitórias na curva nova. Raras (5 a 9 vitórias) e lendárias (13 a 18) são as metas longas: aí a gema
funciona como atalho, sem tirar do jogador sem gema a mesma peça (ele compra com ¥).

### 1.3 Achado: decoração não é só visual (decisão necessária)

No nosso jogo uma peça de decoração mexe em 3 coisas além da aparência (conferido no código):

| O que a peça tem | Onde pesa | Arquivo |
| --- | --- | --- |
| **Destaque** (`fame`) | Fama da vitória, **+6% de frete por nível do caminhão** (`estrelas`), Destaque mínimo das fases da Campanha, rival que aceita o desafio | `economy/eco_game.gd`, `data/campaign`, `rival_def.gd` |
| **Peso** (`weight_kg`) | Massa do caminhão na **simulação** (troca de faixa, batida) | `sim/truck_sim.gd` (`set_loadout`, `inertia_mass`) |
| **Durabilidade** | Quanto a peça aguenta antes de quebrar | `sim/damage_model.gd` |

Consequência: se um item só de gema ou de kit tiver **mais Destaque** ou **outro peso** que o melhor da loja de ¥, a gema
compraria progresso. Proposta (vale para SO_GEMA, KIT_CHEFE e PASSE): **Destaque ≤ teto do encaixe na loja de ¥, peso
dentro da faixa do encaixe, durabilidade ≤ a maior da loja.** Um teste automático confere isso quando for implementado.

Hoje, nos arquivos:
- **54 exclusivas passam do teto de Destaque** (marcadas com ⚠ no apêndice). Ex.: murais de chefe 52 (teto da loja 40),
  traseiras 30 (teto 24), tetos 24 (teto 16), deques do Renji/Daichi 42–50 (teto 40).
- **6 passam do peso:** `deck_crown_renji` 130 kg, `deck_fan_renji` e `deck_torii_daichi` 125 kg (loja: até 120);
  `roofbox_shrine_daichi` 110 kg (loja: até 95); rodas `wheel_deep_dish` 55 kg e `wheel_rusty_work` 60 kg (loja: até 52).

Opções para o Destaque das pinturas de chefe (que são **prêmio grátis**, ganho jogando):
- **(a) recomendado:** cortar o Destaque de todas as exclusivas ao teto do encaixe (mural 52 → 40 etc.). Simples e igual
  para todos.
- (b) só as vendidas (kit) cortadas; as pinturas-prêmio ficam com 52 (é prêmio de habilidade, não de dinheiro).
- (c) deixar como está (o kit compraria Destaque acima da loja: **pagar para progredir**, não recomendo).

E para os itens só visuais (interior, rodas e deques do Passe, que hoje têm **Destaque 0**):
- **(a) recomendado:** dar o Destaque de uma rara do mesmo encaixe (nunca acima do teto). Sem isso o jogador não monta a
  peça bonita porque ela "rende menos".
- (b) deixar 0 (só enfeite: honesto, mas pouca gente usa).
- (c) "pele" por cima de uma peça de ¥ (a ideia de `CONTA_LOJA.md`): mantém os números da peça de baixo, mas precisa de um
  sistema novo de troca de modelo (mais trabalho).

### 1.3.1 Recomendação com números (T-488, para o Marco decidir: pergunta 9.1)

**Quanto o Destaque vale hoje** (`game/data/economy/params.tres`, com a economia nova ligada):
- Fama de uma vitória = base da rota (6 a 12) + **Destaque × 0,1** + ultrapassagens. Um caminhão bem montado tem
  ~300–450 de Destaque → ~30–45 de Fama por vitória só pelo Destaque.
- Nível do caminhão (`estrelas`) = 1 + Destaque ÷ 40, no máximo 6 (Destaque 200) → frete +6% por nível. A loja de ¥ sozinha
  chega a **628** de Destaque (soma do melhor de cada encaixe), então o nível máximo e a trava mais alta da Campanha
  (f12 pede 330) **já se alcançam só com peças de ¥**. Ninguém fica travado.
- Conclusão: Destaque acima do teto **não destrava nada novo**; ele só faz a Fama andar um pouco mais rápido (e cada
  ponto de Fama vale 20 ¥ de bônus, `fame_to_yen`).

**Quanto as exclusivas passam do teto, por caminhão montado** (uma peça por encaixe; contas sobre
`docs/economia/saida/loja_catalogo.csv`):

| Conjunto | Como se ganha | Destaque acima do teto | Efeito por vitória | Exemplo |
| --- | --- | --- | --- | --- |
| 3 pinturas de qualquer chefe (mural + traseira + teto) | **grátis**, vencendo o chefe | **+26** (mural 52/40, traseira 30/24, teto 24/16) | **+2,6 Fama** (~+6 a 8% da Fama de uma vitória) e +52 ¥ | pinturas do Daigo (`mural_ryu_t337` etc.) |
| Kit principal do Renji (10 peças) | **pago** (kit, 1.200 💎) | **+28** (deque 50/40, viseira 26/22, mais +2 em 7 encaixes) | +2,8 Fama | `deck_crown_renji` 50 contra o teto 40 |
| Kit principal do Daichi (11 peças) | **pago** (kit, 1.300 💎) | **+32** (deque 42/40, grade 22/16, viseira +4, mais +2 em 7 encaixes) | +3,2 Fama | `grille_ryujin_daichi` 22 contra o teto 16 |
| Pinturas + kit juntos (Renji/Daichi) | grátis + pago | +54 / +58 | +5,4 / +5,8 Fama | |

**Recomendação nova (troca a opção (a) de antes por uma regra mais simples):**

> **"O que se ganha jogando pode passar do teto; o que se compra nunca passa."**

1. **Pinturas-prêmio dos chefes (23 peças, grátis):** ficam **como estão** (até +26 por caminhão, +30% no mural). É prêmio
   de habilidade, igual para quem paga e quem não paga, e mexer nelas não muda nada para o jogador sem gema.
   Custo: zero (nenhum dado muda).
2. **Peças vendidas (kits do Renji e do Daichi, 36 peças; e as 20 dos chefes 1–5 quando existirem):** Destaque **cortado ao
   teto do encaixe** (ex.: `deck_crown_renji` 50 → 40, `grille_ryujin_daichi` 22 → 16, `visor_deco_sky_renji` 26 → 22).
   As que estão **abaixo** do teto continuam (ex.: `rocket_deco_renji` 14, teto 26). Custo: ~25 arquivos `.tres`, tarefa fácil.
   Com isso o kit vale **0 de Fama a mais** que a loja de ¥: é só aparência.
3. **Itens só visuais (gema e Passe, hoje com Destaque 0):** recebem o **Destaque típico de uma peça de ¥ do mesmo
   encaixe e da mesma raridade** (a mediana), nunca acima do teto:

| Item | Hoje | Proposto | De onde vem o número |
| --- | --- | --- | --- |
| Deques do Passe `deck_torii`, `deck_pagoda`, `deck_sensu` (raros) | 0 | **30** | mediana das 8 raras do deque (26 a 32); teto 40 |
| Rodas do Passe (`wheel_*`, 6) | 0 | **16** | mediana das calotas incomuns (16 a 18); teto 22 |
| Banco `int_seat_t390` e rádio `int_cb_radio_t390` (gema) | 0 | **14** | a peça de ¥ desses encaixes tem 14 (= teto) |
| Painel, console e volante do interior (gema, 4) | 0 | **0** | esses encaixes não têm Destaque na loja (teto 0) |

   Efeito: trocar um deque raro de ¥ (30) pelo deque do Passe (30) não muda a Fama; o jogador monta o que acha bonito.

**Alternativas (se o Marco preferir):**
- (a) antiga: cortar **tudo** ao teto, inclusive as pinturas-prêmio (~60 arquivos; o prêmio do chefe perde a graça de "melhor
  que a loja").
- (c) deixar tudo como está: o kit pago dá até +3,2 de Fama por vitória a mais que a loja (**pagar para progredir**, não recomendo).
- Para os itens só visuais: deixar 0 (honesto, mas pouca gente monta) ou "pele" (sistema novo, tarefa difícil).

O teste automático da seção 8.2 passa a conferir: **item pago** (kit, gema, Premium) com Destaque ≤ teto, peso dentro da
faixa e durabilidade ≤ a maior da loja; **prêmio grátis** com Destaque ≤ teto × 1,3.

### 1.4 Itens que não são peças

| Item | Hoje | Tipo proposto | Preço proposto | Motivo |
| --- | --- | --- | --- | --- |
| Motor (`eng_i6_tuned` 60.000, `eng_v8` 150.000 ¥) | ¥ | **SO_IENE** | o de hoje ×4 | desempenho puro |
| Turbo (simples 40.000, duplo 85.000 ¥) | ¥ | **SO_IENE** | ×4 | desempenho |
| Escape (direto 18.000, chaminés 28.000, cromado cortado 22.000 ¥) | ¥ | **SO_IENE** | ×4 | +2 a 3% de torque |
| Freio-motor 25.000, pneus esportivos 30.000 ¥ | ¥ | **SO_IENE** | ×4 | desempenho |
| Carrocerias pagas (alubox 60.000, lonado 90.000, caçamba 120.000, tanque 150.000, rosa 200.000 ¥) | ¥ + Fama | **SO_IENE** | ×3 | capacidade e massa = progresso |
| Cor de peça (2.000/6.000/8.000 ¥), cor de luz (3.000 ¥), LED do retrovisor (4.000 ¥) | ¥ | **SO_IENE** | igual | barato e já é do ciclo |
| Pintura da carroceria, adesivos, modo das luzes, buzina e voz de hoje | grátis | **grátis** | — | não tirar nada de graça que já existe |
| Cabine americana | dinheiro real (T-456) | **compra direta** ou **500 💎** | US$ 4,99 | só visual (cabine não entra na sim) |
| Acabamentos especiais de pintura (perolado, camaleão, cromo colorido) | não existe | **SO_GEMA** (a criar) | 200–400 💎 ou pacote US$ 1,99 | visual |
| Buzinas melódicas novas | não existe | **SO_GEMA** (a criar) | 100 💎 cada ou pacote US$ 0,99 | só som |
| Molduras de perfil, títulos, bustos de avatar extras | galeria grátis (T-485) | **SO_GEMA / PASSE** (a criar) | 100–200 💎 | visual |
| Troca de nome antes dos 30 dias | 1ª grátis, depois 1 a cada 30 dias (T-456) | **atalho de tempo** | 100 💎 | pular a espera (pergunta 9.12) |

### 1.5 Atalhos de tempo (onde a gema "some")

Ganchos que já existem (`GemProvider.USES`, desligados). Teto do Marco: **2 atalhos de gema por dia**.

| Atalho | Preço proposto | Alternativa grátis (sempre existe) |
| --- | --- | --- |
| Encher o tanque | 40 💎 | esperar (1 por hora) ou corrida rápida |
| Pular a oficina | comum 10 · incomum 20 · rara 40 · lendária 60 💎 | esperar (30 min a 4 h) ou pagar com ¥ |
| Recuperar o pagamento da carga perdida | **só por anúncio**, nunca por gema (**decidido por sugestão, T-488**) | — |

"Recuperar pagamento" devolve ¥: com gema seria **gema virando iene**. **Decidido por sugestão (T-488):** o `recover_pay`
sai da lista de usos de gema e fica só para anúncio (quando houver anúncio). Saiu na T-489.

---

## 2. Kits dos chefes

### 2.1 Regras do kit

- **Conteúdo fixo**, listado peça por peça antes da compra. Peça do kit **nunca aparece solta na loja comum** (só na tela do kit).
- **Libera ao vencer o chefe pela 1ª vez** na Campanha. **Daichi: só com a Campanha 12/12** (ele é a fase f12; a trava é a
  Campanha inteira, inclusive a f11 do Renji).
- **As pinturas do chefe continuam prêmio grátis** (regra T-397: 2ª vitória nos chefes 1–5, 1ª no Renji e no Daichi). Na
  tela do kit elas aparecem como "prêmio, já sua" ou "ganhe vencendo".
- Na tela do kit dá para comprar **o kit inteiro** (desconto de ~25 a 40%) ou **peças avulsas a 200 💎** (avulsa só ali).
- O kit vem com o **estilo do chefe** (cor, LED, neon e padrão de luz, que já existem no `part_style` do rival) aplicado num toque.
- O caminhão do chefe também usa peças **da loja comum**: a tela lista essas peças com o preço em ¥ e um atalho "ver na
  loja". Assim dá para montar o caminhão igual **sem gastar gema** (só fica faltando o que é exclusivo).
- Prévia grátis: "PROVAR NO MEU CAMINHÃO" mostra tudo montado no palco, sem gravar (igual à prévia da garagem).
- Peças sem desempenho: teto de Destaque e de peso da seção 1.3.

### 2.2 Os 7 chefes (dados reais de `game/data/rivals` e `game/data/parts`)

| # | Chefe | Caminhão nos dados hoje | Exclusivas que existem | Falta criar | Kit e preço proposto | Libera |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Daigo Tanaka** (`boss_kanto`) | `nivel_2.tres` (cabine japonesa alta, baú médio): 25 peças da loja + 3 pinturas `*_ryu_t337` | 5 pinturas-prêmio (`mural/rearpaint_ryu_naniwa`, `mural/rearpaint/roofpaint_ryu_t337`) | 4 peças "dragão vermelho": para-choque, viseira, deque, saia | 4 peças + estilo: **600 💎** (avulsas 800) | 1ª vitória (f01) |
| 2 | **Reika Nakamura** (`boss_punk`) | só a lista antiga (`rival.tres`, **cópia da lista do Daigo**) | 3 pinturas-prêmio (`wall_reika_gatos`, `wallrear/wallroof_reika_urso`) | caminhão N1/N2 no editor + 4 peças "ursinho punk" (deque, viseira de spikes, para-choque com rebites, calota) | **600 💎** | 1ª vitória (f02) |
| 3 | **Takeshi Mori** (`boss_veteran`) | lista antiga, 6 peças da loja, caçamba | 3 pinturas-prêmio (`wall/wallrear/wallroof_mori_tigre`) | caminhão N1/N2 + 4 peças "tigre branco" (para-choque, viseira listrada, deque, chaminés) | **600 💎** | 1ª vitória (f03) |
| 4 | **Ren Kurogane** (`boss_drift`) | lista antiga, 7 peças da loja, tanque | 3 pinturas-prêmio (`*_kurogane_fenix`) | caminhão N1/N2 + 4 peças "fênix azul" (para-choque asa, saia de penas neon, deque, neon de chão) | **600 💎** | 1ª vitória (f04) |
| 5 | **Miyuki Kanzaki** (`boss_geisha`) | lista antiga, 13 peças da loja, baú rosa | 3 pinturas-prêmio (`wall_kanzaki_gueixa`, `wallrear_kanzaki_princesa`, `wallroof_kanzaki_jardim`) | caminhão N1/N2 + 4 peças "cerejeira" (para-choque leque, viseira de pétalas, deque de lanternas, calota flor) | **600 💎** | 1ª vitória (f05) |
| 6 | **Renji Kuroda** (`boss_suit`) | lista antiga (**cópia da do Daigo**), alubox; **não usa as exclusivas dele** | 17 peças art déco (T-399/T-416/T-419/T-421) + 3 pinturas-prêmio (`*_kuroda_*`) | caminhão único (nível só 1) com as exclusivas montadas | **Principal** (10 peças: `deck_crown`, `fb_deco`, `grille_deco`, `hub_deco`, `rb_deco`, `rocket_deco`, `skirt_deco`, `stack_deco`, `underglow_deco`, `visor_deco`, todas `_renji`): **1.200 💎**. **Alternativo** (7: `deck_fan`, `fb_deco_sky`, `grille_neon`, `rb_deco_sky`, `rocket_deco_ship`, `visor_deco_sky`, `visor_deco_specs`): **900 💎** | 1ª vitória (f11) |
| 7 | **Daichi Shirogane** (`boss_oyabun`) | lista antiga (**cópia da do Daigo**), baú longo; **não usa as exclusivas dele** | 19 peças do dragão + 3 pinturas-prêmio (`*_shirogane_*`) | caminhão único com as exclusivas montadas | **Principal** (11: `deck_oyabun`, `fb_ryu`, `grille_ryu`, `hub_ryu`, `rb_ryu`, `rocket_ryu`, `roofbox_ryu`, `skirt_ryu`, `stack_ryu`, `underglow_ryu`, `visor_ryu`, todas `_daichi`): **1.300 💎**. **Alternativo** (8: `deck_torii`, `fb_samurai`, `grille_ryujin`, `rb_uroko`, `rocket_ryu_missile`, `roofbox_shrine`, `visor_ryu_megane`, `visor_ryu_uroko`): **1.000 💎** | **Campanha 12/12** |

Soma de todos os kits: **7.400 💎**. Lista peça a peça (com o Destaque e o teto do encaixe) em `docs/economia/saida/loja_kits.json`.

### 2.3 O que falta criar para os kits existirem

| Item | Tamanho | Observação |
| --- | --- | --- |
| Caminhões de verdade dos chefes 2 a 7 (`nivel_1/2.tres`; Renji e Daichi nível único) | médio (editor de rivais, sem código) | Hoje Reika Nakamura, Renji e Daichi usam a mesma lista do Daigo. A tela "monte igual" precisa do caminhão real |
| 4 peças exclusivas para cada chefe 1–5 (20 no total) | difícil (Meshy/Blender + encaixe nas 7 cabines) | Mesmo caminho das 12 peças dos chefes da T-421 (cerca de 2 tarefas). **Mais barato:** variantes de chefe de peças que já existem (mesmo modelo, material e brasão do chefe), mas aí o kit lembra a loja (pergunta 9.3) |
| Cortar Destaque/peso das exclusivas (seção 1.3) | fácil (dados) | Depois da decisão do Marco |
| Campo "kit" nos dados (`KitDef`: chefe, peças, preço, condição) e direito `kit:<chefe>` no servidor | médio | Mesmo modelo de `products`/`entitlements` do Supabase (T-441) |

### 2.4 Peças novas dos chefes 1–5: comparação (T-488, para o Marco decidir: pergunta 9.3)

Precisa de 4 peças por chefe (Daigo, Reika Nakamura, Takeshi, Ren, Miyuki) = **20 peças**. O que já foi medido em tarefas parecidas:
- **T-399** (Blender por script, 19 peças do Renji e do Daichi): 1 tarefa difícil grande + correções; ~1,65 MB no APK; o
  Marco aprovou o estilo depois.
- **T-421** (Meshy, 12 peças dos mesmos chefes): 1 tarefa difícil; 3,9 MB no APK; antes disso o Marco gerou os modelos.
- **T-416** (Meshy, 5 peças): 1 tarefa difícil; 2,9 MB.
- Meshy (`docs/MESHY_ORCAMENTO.md`): ~30 créditos por peça boa (prévia 20 + textura 10), +50% de folga para descartes. O
  plano renova **991 créditos em 2026-12-10**; o saldo depois da T-420 ficou baixo (~160).

| Opção | Como | Tarefas | Calendário | Créditos Meshy | APK | Resultado | Risco |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **A. Blender por script** (como a T-399) | modelagem por código, materiais do jogo | 2 difíceis (10 peças cada) + aprovação do estilo | ~1 semana | 0 | ~+1,8 MB | estilo igual às peças do jogo; formas mais "geométricas" | o tema do chefe (ursinho, gueixa, tigre) é orgânico: Blender por código faz bem forma dura, faz mal bicho/flor |
| **B. Meshy** (como a T-421) | Marco ou especialista gera, depois limpeza, LOD e encaixe | 2–3 difíceis | 2–3 semanas (espera a renovação de 12-10) | ~600–900 (quase o mês inteiro) | ~+6,5 MB | o mais bonito e orgânico (tigre, fênix, cerejeira) | créditos; triângulos; peças "esquisitas" que precisam ser refeitas |
| **C. Variantes** (mesmo modelo de uma peça da loja, material, cor das luzes, brasão e padrão de luz do chefe) | dados + texturas pequenas | 1 média | 2–3 dias | 0 | ~+0,5 MB | rápido e seguro (o encaixe já está medido) | o kit fica com cara de "a loja pintada de outra cor": quem paga 600 💎 pode achar pouco |
| **D. Misto (recomendado)** | **1 peça-assinatura nova por chefe** (a mais visível: deque ou para-choque; 5 no total, Meshy para os temas de bicho/flor, Blender para o resto) **+ 3 variantes com brasão** por chefe (15) | 1 difícil + 1 média | ~1–2 semanas | ~150–230 | ~+2,5 MB | cada kit tem uma peça que não existe em lugar nenhum; o resto combina | baixo |

**Recomendação: D**, com o preço dos kits 1–5 em **500 💎** (em vez de 600), porque 3 das 4 peças são variantes. Ordem:
primeiro o caminhão de verdade de cada chefe nos dados (seção 2.3, sem arte nova), depois as 5 peças-assinatura, depois as
variantes. Nenhuma dessas peças é necessária para a demo (ver `docs/LOJA_LACUNAS_E_DEMO.md`).

---

## 3. Gemas: quanto se ganha jogando

### 3.1 De onde vem a gema grátis (proposta)

| Fonte | Quanto | Regra |
| --- | --- | --- |
| **1ª vitória contra cada chefe** | Daigo 30 · Reika Nakamura 30 · Takeshi 40 · Ren 40 · Miyuki 50 · Renji 60 · Daichi 100 = **350** | uma vez por chefe; revanche e repetição não dão |
| **Conquistas** (15, uma vez cada) | **325** no total | 1ª vitória 10 · 10 vitórias 10 · 50 vitórias 20 · 150 vitórias 30 · 100 corridas 15 · jogou em 7 dias 10 · em 30 dias 20 · 1ª rara 15 · 1ª lendária 25 · Destaque 100/200/300 = 10/20/30 · todos os encaixes 20 · Campanha 12/12 50 · caminhão completo 40 |
| **Faixa grátis do Passe** | **150** por temporada | níveis 5, 10, 15, 20 (10 cada), 25 (15), 30, 35 (10), 40 (15), 45 (10), 50 (50) |

Nada de gema por repetir fase, por login diário nem por anúncio. Chefes e conquistas acabam: depois da 1ª temporada,
o grátis é só o do Passe (150 por temporada) e o de conteúdo novo (chefes e conquistas novas).

### 3.2 Resultado do simulador (T-432, cenário `proposta`, 16 jogadores por perfil, mediana)

`python -I docs/economia/gemas_sim.py` (o PC do Marco precisa do Python 3.13, ver seção 10).

| Perfil | Tempo/dia | Campanha 12/12 | 💎 até o fim da Campanha | 💎 no fim da temporada (56 dias) | Passe completo (grátis) |
| --- | --- | --- | --- | --- | --- |
| casual | 30 min | dia 26,5 | **535** | **825** (350 chefes + 325 conquistas + 150 Passe) | dia 53 |
| regular | 1 h | dia 19 | **565** | **825** | dia 43 |
| intenso | 3 h | dia 11 | **545** | **825** | dia 42 |

Gemas acumuladas no fim de cada semana (mediana):

| Semana | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| casual | 260 | 290 | 335 | 585 | 645 | 680 | 725 | 825 |
| regular | 300 | 335 | 630 | 668 | 725 | 775 | 825 | 825 |
| intenso | 345 | 620 | 655 | 720 | 765 | 775 | 825 | 825 |

**Leitura:**
- **Todos chegam aos mesmos 825**: chefes e conquistas são de uma vez, e o teto diário de XP do Passe (700) segura o
  intenso. Quem joga mais chega antes, mas não ganha mais.
- **O que 825 💎 compram:** 1 lendária (450) + 1 rara (250), **ou** 1 kit de chefe 1–5 (600) + 1 peça de interior (120),
  **ou** 3 raras. **Meta "1 ou 2 itens" cumprida.** É ~3,6% de tudo que a gema compra (22.820 💎: 50 peças IENE_OU_GEMA,
  6 SÓ_GEMA e 9 kits) e ~5,6% só das 50 raras/lendárias.
- Na 1ª semana o casual já tem ~260 💎 (os chefes 1–5 caem cedo): dá para a 1ª compra pequena com gema grátis (interior,
  120 💎), o que ensina a loja sem pedir dinheiro.

**Limites do número:** o jogador simulado joga **todo dia**. Quem joga 3 dias por semana ganha os mesmos chefes e
conquistas (só mais tarde) e chega ~ao nível 25 do Passe (~55 💎 em vez de 150); como o Passe não vence, termina depois.
A chance de vitória e o tempo de cada corrida são as estimativas da T-432 (`docs/economia/README.md`, "Limites").

---

## 4. Pacotes de gemas

Régua do Marco (T-456): **100 💎 = US$ 0,99**. O preço em R$ quem define é o Marco no Play Console (o Console sugere a
conversão; as faixas abaixo são só referência, **Marco decide**).

| Pacote | Gemas | Bônus | Total | US$ | R$ (faixa sugerida) | Observação |
| --- | --- | --- | --- | --- | --- | --- |
| Punhado | 100 | — | 100 | 0,99 | 4,99 – 5,99 | |
| Bolso | 500 | +25 (5%) | 525 | 4,99 | 24,90 – 27,90 | |
| Maleta | 1.000 | +100 (10%) | 1.100 | 9,99 | 49,90 – 54,90 | |
| Baú | 2.500 | +375 (15%) | 2.875 | 24,99 | 119,90 – 139,90 | |
| Carga cheia | 5.000 | +1.000 (20%) | 6.000 | 49,99 | 249,90 – 279,90 | **escondido para menores** (seção 8.5) |
| **Pacote de estreia** (1 vez por conta) | 500 + pintura "Cromo perolado de estreia" (SÓ_GEMA, a criar) + moldura | — | 500 | 1,99 | 9,90 – 11,90 | aparece **depois da 1ª vitória contra um chefe** (nunca no cadastro), **sem contagem regressiva**, fica até ser comprado |
| **Pacote do chefe** (1 por chefe) | kit do chefe (600 💎) + 300 💎 | — | — | 4,99 | 24,90 – 27,90 | só aparece **depois de vencer o chefe**; para quem já tem o kit vira só gemas |
| **Pacote do chefe final** (Renji / Daichi) | kit principal (1.200 / 1.300 💎) + 500 💎 | — | — | 9,99 | 49,90 – 54,90 | idem |

Regras de vitrine: preço sempre em reais vindo do Google; "você recebe" lista tudo; nada de "oferta acaba em 5 minutos";
sem pacote "misterioso"; bônus em gemas, nunca em ¥.

---

## 5. Passe da temporada

### 5.1 Números

| Item | Proposta |
| --- | --- |
| Duração | **8 semanas (56 dias)**, início e fim pela hora do **servidor** |
| Níveis | **50**, 600 XP cada (30.000 XP) |
| XP por corrida | vitória (frete ou fase) **100** · derrota **50** · corrida rápida **20** · **1ª vitória do dia +100** |
| Teto diário | **700 XP** por dia (dia do servidor, horário de Brasília); **última semana em dobro** (teto 1.400) |
| Grátis | 150 💎, 75.000 ¥, 2 rodas, 6 vales de tanque, 4 vales de oficina, adesivos, bustos, título |
| Premium | **só visual + 350 💎**: 3 deques raros, 4 rodas, pinturas especiais, padrões de luz, buzinas, molduras, títulos. **US$ 7,99 / R$ 39,90** (T-488, confirmar), só com dinheiro real |
| Depois do nível 50 | **níveis de bônus**: cada 600 XP = **2.500 ¥ fixos**, sem gemas nem itens (T-488, regra do Marco) |
| Comprou o Premium tarde | recebe na hora tudo da faixa Premium dos níveis já feitos |
| Vales | contam no teto de 2 atalhos por dia; não acumulam mais que 5 de cada |

O ¥ da faixa grátis é pouco de propósito (75.000 ¥ na temporada ≈ 1,7 vitória média do casual, que é ~44.000 ¥).
A faixa Premium **não tem ¥, Fama nem XP extra**.

### 5.2 Tema da temporada 1: "Festival das Lanternas" (matsuri de verão em Kanto)

Junta o que já existe e está fora da loja: os 3 deques raros da T-382 (**torii dourado com lanternas, pagode, leque de
ondas**) e as 6 rodas da T-407. O resto (adesivos, padrões de luz, buzina taiko, pinturas) é a criar, com sistemas que
já existem (adesivos, `light_pattern`, `HornCatalog`, cores de peça). O texto da interface continua em português (regra T-309);
o japonês fica nas artes do mundo.

### 5.3 Recompensas nível a nível

"(a criar)" = item novo; o resto já existe nos dados. 💎 = gemas.

| Nível | Grátis | Premium |
| --- | --- | --- |
| 1 | adesivo "Festival" (a criar) | moldura de perfil "Lanterna" (a criar) |
| 2 | 2.000 ¥ | adesivo "Uchiwa" (a criar) |
| 3 | vale: tanque cheio | 20 💎 |
| 4 | busto de avatar "Festival" (a criar) | cor de neon "Âmbar de lanterna" (a criar) |
| 5 | **10 💎** | título "Motorista do Festival" |
| 6 | 3.000 ¥ | adesivo "Peixinho dourado" (a criar) |
| 7 | adesivo (a criar) | padrão de luz "Lanterna que respira" (a criar) |
| 8 | vale: tanque cheio | 20 💎 |
| 9 | 3.000 ¥ | busto "Yukata" (a criar) |
| 10 | **10 💎** | roda prato fundo `wheel_deep_dish` |
| 11 | adesivo | cor de peça "Laca vermelha de festival" (a criar) |
| 12 | roda cromada de raios `wheel_chrome_spokes` | adesivo |
| 13 | 4.000 ¥ | 20 💎 |
| 14 | vale: pular oficina | buzina "Taiko" (a criar) |
| 15 | **10 💎** | moldura "Fogos" (a criar) |
| 16 | adesivo | roda neon `wheel_neon` |
| 17 | 4.000 ¥ | adesivo |
| 18 | vale: tanque cheio | 30 💎 |
| 19 | busto | cor de neon "Rosa dos fogos" (a criar) |
| 20 | **10 💎** | **deque raro "Leque gigante de ondas" `deck_sensu`** |
| 21 | 5.000 ¥ | adesivo |
| 22 | adesivo | padrão de luz "Fogos de artifício" (a criar) |
| 23 | vale: pular oficina | 20 💎 |
| 24 | 5.000 ¥ | busto |
| 25 | **15 💎** | pintura da cabine "Perolado de festival" (a criar) |
| 26 | adesivo | adesivo |
| 27 | vale: tanque cheio | roda turbina `wheel_turbine` |
| 28 | roda estrela `wheel_star` | 30 💎 |
| 29 | 5.000 ¥ | moldura |
| 30 | **10 💎** | buzina "Matsuri" (melodia, a criar) |
| 31 | adesivo | adesivo |
| 32 | 6.000 ¥ | roda de trabalho enferrujada `wheel_rusty_work` |
| 33 | busto | 20 💎 |
| 34 | vale: pular oficina | cor de luz "Lanterna dourada" (a criar) |
| 35 | **10 💎** | **deque raro "Pagode de três andares" `deck_pagoda`** |
| 36 | 6.000 ¥ | adesivo |
| 37 | adesivo | padrão de luz "Dança Bon-odori" (a criar) |
| 38 | vale: tanque cheio | 30 💎 |
| 39 | 6.000 ¥ | busto |
| 40 | **15 💎** | pintura do baú "Noite de fogos" (a criar) |
| 41 | adesivo | título "Rei do Matsuri" |
| 42 | 8.000 ¥ | adesivo |
| 43 | moldura | 30 💎 |
| 44 | vale: pular oficina | busto |
| 45 | **10 💎** | buzina "Fogos" (a criar) |
| 46 | 8.000 ¥ | adesivo |
| 47 | adesivo | moldura dourada animada (a criar) |
| 48 | vale: tanque cheio | 30 💎 |
| 49 | 10.000 ¥ | placa personalizada do festival (a criar) |
| 50 | **50 💎** + título "Veterano da Temporada 1" | **deque raro "Torii dourado com lanternas" `deck_torii`** + **100 💎** |
| **Soma** | **150 💎, 75.000 ¥**, 2 rodas, 6 tanques, 4 oficinas | **350 💎**, 3 deques, 4 rodas, ~25 visuais |

### 5.4 Quem terminou, quem não terminou: nada se perde (regras T-488)

Regra do Marco: **quem terminou o Passe passa a ganhar só iene** (sem mais gemas nem itens). Os números são proposta.

**Para onde vai o XP de cada corrida** (mesmo teto de 700 XP por dia, 1.400 na última semana):

| Situação do jogador | O XP vai para | O que ganha |
| --- | --- | --- |
| Passe da temporada atual não terminado | Passe atual (padrão) ou um Passe antigo não terminado que ele escolher na tela do Passe | os prêmios da tabela 5.3 |
| Terminou o atual, tem um antigo não terminado | o antigo (o jogo pergunta uma vez: "mandar o XP para a Temporada N?") | os prêmios do antigo |
| Terminou todos os Passes que tem (nível 50) | **níveis de bônus** | **2.500 ¥ fixos a cada 600 XP**, nada mais |

**Por que 2.500 ¥:** a média da faixa grátis é 1.500 ¥ por nível (75.000 ¥ em 50 níveis). O bônus paga um pouco mais
porque é a única coisa que sobra, mas fica pequeno: no máximo ~2.900 ¥ por dia (700 XP), **~7% de uma vitória média do
casual** (~44.000 ¥, T-432). Não muda a economia; é um "obrigado por continuar".

**Regras que não mudam:**
- **Nada que foi ganho se perde.** Prêmio de nível já feito e não recolhido entra sozinho no fim da temporada.
- **O Passe não vence:** depois das 8 semanas o Passe antigo continua aberto para quem não terminou, com o mesmo teto diário.
- **Quem comprou o Premium tarde** (mesmo depois da temporada) recebe na hora tudo da faixa Premium dos níveis já feitos.
  Quem já está no nível de bônus e compra o Premium recebe os 50 níveis Premium de uma vez.
- O nível de bônus é **igual para grátis e Premium** (o Premium não dá ¥ extra).
- Os níveis de bônus não acabam e não acumulam "pendentes": o ¥ entra na hora (ou ao sincronizar, para corrida offline).
- O XP nunca vira gema. Vira ¥ **só** nos níveis de bônus.
- Os itens Premium de uma temporada **não** voltam para a loja de gemas por pelo menos 2 temporadas (pergunta 9.6).

### 5.5 O que o servidor guarda

`pass:s1:premium` (direito), `pass_progress {season, xp, xp_day: {date, xp}, claimed: [níveis]}`. Corrida offline:
o XP fica pendente no `offline_log` e o servidor credita ao sincronizar, respeitando o teto do dia em que a corrida foi
feita (seção 8.4).

### 5.6 Preço do Premium (T-488: US$ 7,99, confirmar)

Na T-456 o Marco tinha decidido **US$ 29,99**. Na T-487 recomendei rever (o Premium traz 3 deques e 4 rodas que já existem,
~25 visuais pequenos e 350 💎; a cabine americana inteira custa US$ 4,99; passes de celular costumam ficar entre US$ 4,99 e
9,99; público 13+). Na T-488 o Marco respondeu **"sim"** à pergunta "manter US$ 29,99 ou baixar para ~US$ 7,99". Adotei:

- **US$ 7,99**; em reais **R$ 39,90** (régua das outras faixas: US$ 4,99 → R$ 24,90; US$ 9,99 → R$ 49,90). Faixa aceitável
  R$ 39,90–44,90. **Confirmar com o Marco.**
- **Só com dinheiro real** (sai a opção "800 💎" da T-487). Motivo: as gemas grátis da 1ª temporada (825) pagariam o Premium,
  que devolve 350 💎; a conta da seção 3 ("as gemas grátis compram 1 ou 2 itens") deixaria de valer. Se o Marco quiser
  o Premium por gema, o preço justo seria **1.000 💎** (acima das 825 grátis).
- Comparação: o Premium custa **1,6 americana** e entrega ~25 itens + 350 💎 (≈ US$ 3,50 em gemas). Fica abaixo do
  "pacote do chefe final" (US$ 9,99).

---

## 6. VIP (assinatura mensal)

### 6.1 Benefícios (só conveniência)

**T-488:** o acelerar automático **saiu do VIP** (o Marco liberou para todos, em todos os modos). No lugar entra um
benefício de conveniência novo (pergunta 9.9; recomendação marcada).

| Benefício | Por que não é desempenho |
| --- | --- |
| ~~Acelerar automático~~ | **saiu: grátis para todos** (seção 6.3) |
| **2º mecânico na oficina** (2 peças consertando ao mesmo tempo) | tempo; a oficina grátis continua existindo |
| **Vale diário de oficina (novo, recomendado):** 1 "terminar conserto agora" por dia, para peça **comum ou incomum**; conta no teto de **2 atalhos por dia** | tempo; vale 10–20 💎 por dia (~300–600 💎 por mês); não deixa o VIP passar do teto de atalhos |
| **+5 vagas de montagem salva** (presets: 15 de cabine e 15 de carga em vez de 10) | organização |
| **Prêmio do anúncio sem ver o anúncio** (só quando houver anúncio), com o mesmo teto | tempo. **Hoje o jogo não tem anúncio**, então este benefício está vazio |
| **1 item visual por mês**, fixo e anunciado no começo do mês | visual |
| Selo VIP no perfil (pode esconder) | visual |

Outras opções para o lugar do acelerar automático (se o Marco não quiser o vale diário):
- (b) **Troca de nome sem esperar os 30 dias** (1 por mês): barato de fazer (`NameChange` já existe), mas vale pouco.
- (c) **Modo foto do caminhão** em alta resolução, sem marca, com cartão para compartilhar: visual e bom de divulgar, mas é
  um sistema novo (tarefa média).

**Fora do VIP, de propósito:** ¥ ou Fama extra, XP extra do Passe (aceleraria gemas), tanque maior ou recarga mais
rápida (mais corridas pagas por dia = mais ¥), gemas diárias, acelerar automático (é de todos).

**Preço revisto (T-488, proposta):** sem o acelerar automático e sem anúncio no jogo, o VIP fica com 2º mecânico, vale
diário, +5 montagens, 1 visual por mês e selo. Recomendo **US$ 2,99 por mês (R$ 14,90)**, e não US$ 4,99. Quando houver
anúncio, o mesmo preço passa a valer mais (não subir o preço: no Play, mudar o preço de assinatura exige avisar e, em
alguns casos, o aceite de cada assinante). Marco decide. Assinatura no Google Play com aviso claro de renovação, preço,
como cancelar (o Play exige) e **sem teste grátis que vira cobrança sem aviso**.

### 6.2 Cancelou ou não renovou

- **Não perde nada já comprado ou já recebido** (itens do mês que já chegaram ficam).
- Perde dali em diante: 2º mecânico (a peça que estava com ele termina no tempo normal), vale diário de oficina, prêmio sem
  anúncio, selo. (O acelerar automático não se perde: é de todos.)
- Montagens salvas acima do limite ficam **só para ver e carregar** (não se apagam); não dá para criar novas até voltar ao limite.
- Volta a assinar: tudo volta como estava.

### 6.3 Acelerar automático: grátis para todos, em todos os modos (decisão do Marco, T-488)

- **Decidido:** opção em Opções > Controles para **todo jogador**, na Campanha, nos fretes, na corrida rápida e no online.
  Freio continua manual. Não é VIP.
- Fato técnico que apoia a decisão: o comando do cliente já manda "acelerador 1"; o servidor **não consegue diferenciar**
  um polegar segurando o pedal de um acelerador automático. Não muda nada na simulação nem no protocolo.
- Também é um recurso de **acessibilidade** (um dedo livre no celular).
- Consequência no quadro: a **T-465** ("acelerar automático VIP, `VipProvider` stub, flag `vip_auto_acelerar`") muda de
  escopo: sem `VipProvider` e sem flag de VIP.
- Vale ainda medir com os bots (`tools_dev/measure_economy_t432.gd`) se "acelerador sempre no fundo" perde tempo nas
  curvas (o `CurveGrip` pode punir quem não alivia). Se perder, a opção é um conforto e não um atalho, o que está ótimo.

---

## 7. Telas (rascunhos)

Seguem `docs/DIRECAO_UI.md`: placa de aço com rebites, vidro escuro dentro, etiqueta de papel para a ficha, números em
painel de LED, **um neon por tela** (a ação principal, embaixo à direita), madeira laqueada para dinheiro/gemas/Passe no
topo, sem kanji na interface. Rascunhos abríveis no navegador: `docs/loja_mockups/loja_pecas.svg`, `loja_kit_chefe.svg`,
`loja_passe.svg`, `loja_confirmacao.svg` (e os `.png` iguais ao lado). São só rascunho, fora de `game/`.

### 7.1 Loja, aba PEÇAS (as outras abas: KITS DOS CHEFES, GEMAS, PASSE, VIP)

```
+--------------------------------------------------------------------------------------------+
| [CD] [faixa: (o) LOJA]                          [madeira: DINHEIRO][GEMAS 640 ◆][PASSE T1 23] |
| [PEÇAS*] [KITS DOS CHEFES] [GEMAS] [PASSE] [VIP]          (teclas de painel; aba acesa)     |
| +-- aço: PARA-CHOQUE DIANTEIRO (7) ---------------+  +-- aço: FICHA ---------------------+ |
| | Filtro: [TODAS*] [¥] [¥ OU ◆] [SÓ ◆]            |  |  caminhão 3D com a peça (prévia)  | |
| | [vidro: mini | Cromado envolvente  572.000 ¥ ]  |  | [papel: Cromado envolvente        | |
| | [        LENDÁRIA          ou 450 ◆  [¥ OU ◆]]  |  |  Lendária · Destaque 26           | |
| | [vidro: mini | Caixa âmbar    336.000 ¥ ...  ]  |  |  572.000 ¥                        | |
| | [vidro: mini | Bull-bar de LED 144.000 ¥ [SÓ ¥]]|  |  ou 450 ◆ (atalho: mesma peça) ]  | |
| | [vidro: mini | Básico          16.000 ¥ [INSTALADA]] | [VOLTAR]     [   COMPRAR   ] neon | |
| +--------------------------------------------------+  +-----------------------------------+ |
+--------------------------------------------------------------------------------------------+
```
- A aba PEÇAS é a mesma garagem de hoje com o preço em gema ao lado (não precisa de loja separada para peças: pergunta 9.13).
- Aba GEMAS: 5 pacotes + estreia como "folhas de frete" (papel) presas na placa; aba VIP: um recibo com os benefícios e o preço por mês.

### 7.2 Kit do chefe: "Monte o caminhão igual ao do Daigo"

```
+--------------------------------------------------------------------------------------------+
| [CD] [faixa: KITS DOS CHEFES]                              [DINHEIRO][GEMAS][PASSE]          |
| +-aço: CHEFES-+ +-- aço: MONTE O CAMINHÃO IGUAL AO DO DAIGO --+ +-- aço: O KIT (fixo) -----+ |
| |(o) Daigo    | |                                              | |[papel: Para-choque  200◆]| |
| |   vencido   | |   caminhão do Daigo girando (nível 2)        | |  Viseira          200◆   | |
| |(o) Reika Nakamura| |                                         | |  Deque            200◆   | |
| |   vencido   | | [vidro: estilo do chefe: preto/vermelho · LED | |  Saia             200◆   | |
| |(o) Ren      | |  [PROVAR NO MEU CAMINHÃO] (prévia, não grava) | |  Estilo (1 toque) incluso| |
| |   trancado  | |  Peças da loja no caminhão dele: 25 (¥)       | |  Pinturas (3)   já sua   | |
| |(o) Daichi   | |  Prêmio grátis já ganho: 3 pinturas ]         | |  Kit 600◆ (avulsas 800◆)]| |
| | após Campanha| +----------------------------------------------+ | [ COMPRAR KIT · 600 ◆ ]  | |
| +-------------+                                                  | [VOLTAR]                 | |
+--------------------------------------------------------------------------------------------+
```
- Chefe não vencido: retrato com cadeado, "Vença Ren na Campanha para liberar o kit". Daichi: "Termine a Campanha".
- Tocar numa peça da lista mostra só ela no caminhão; "peças da loja" abre a garagem filtrada por elas.

### 7.3 Passe (as duas faixas)

```
+--------------------------------------------------------------------------------------------+
| [CD] [faixa: PASSE · TEMPORADA 1]                          [DINHEIRO][GEMAS][PASSE T1 23]    |
| +-- aço: FESTIVAL DAS LANTERNAS · NÍVEL 23 DE 50 · 13.800/30.000 XP · HOJE 420/700 XP --+   |
| | [LED âmbar ███████████░░░░░░░░░░  faltam 33 dias · o Passe não vence ]                 |   |
| |          20      21      22     [23]     24      25      26      27      28            |   |
| | GRÁTIS  [10◆ ✓] [5k¥ ✓] [adesivo✓] [oficina✓] [5k¥]  [15◆]  [adesivo] [tanque] [roda]  |   |
| | PREMIUM [deque🔒][adesivo🔒][luz🔒] [20◆ 🔒] [avatar] [perolado] [adesivo] [roda] [30◆]  |   |
| | Premium: só visual + 350 ◆. Comprou tarde? recebe na hora os níveis já feitos.         |   |
| | XP: vitória 100 · derrota 50 · rápida 20 · 1ª vitória do dia +100 · teto 700/dia        |   |
| | [VOLTAR]                                   [LISTA COMPLETA] [ PREMIUM · R$ 39,90 ] neon |   |
+--------------------------------------------------------------------------------------------+
```
- A faixa rola de lado (`TouchScroll`); o nível atual tem a borda ciano; níveis futuros ficam apagados.

### 7.4 Confirmação de compra

Gema (dinheiro virtual): **um** toque de confirmação, com "você recebe", o preço em 💎 e o saldo depois.
Dinheiro real: **dupla confirmação** (1º toque no jogo; 2º a janela do Google Play, com senha/biometria do Google).

```
+------------------- aço: CONFIRMAR COMPRA (DINHEIRO DE VERDADE) -------------------+
| [papel: VOCÊ RECEBE                         ]  [vidro: 1º TOQUE confirmar aqui     ] |
| [  1.000 gemas + 100 de bônus = 1.100 ◆     ]  [       2º TOQUE janela do Google   ] |
| [  (saldo vai para 1.740 ◆)                 ]  [ Gasto este mês: R$ 0,00           ] |
| [  Conteúdo fixo. Nada sorteado.            ]  [ Limite (menor): R$ 100,00/mês     ] |
| [  Gema não vira ¥ nem compra motor/turbo.  ]  [ Histórico de compras              ] |
| [  PREÇO                       R$ 49,90     ]                                        |
| [CANCELAR]* (foco começa aqui)                          [ PAGAR R$ 49,90 ] neon     |
+------------------------------------------------------------------------------------+
```
- Usa o `Dialogos.mostrar(...)` da T-466 (placa de aço, `NeonButton` só na ação principal, Esc = cancelar).
- Pagamento pendente (boleto/Pix lento): carimbo "EM ANÁLISE" e o item só chega quando o Google confirmar.

---

## 8. Riscos

### 8.1 Jogador sem gema nunca travado

| Situação | Saída grátis |
| --- | --- |
| Quer uma rara/lendária | a mesma peça com ¥ (IENE_OU_GEMA) |
| Quer o visual do chefe | pinturas grátis na vitória; peças da loja do caminhão do chefe com ¥; 1 kit cabe nas gemas grátis |
| Tanque vazio / peça na oficina | esperar, corrida rápida, vales do Passe grátis |
| Destaque mínimo de fase | só peças de ¥ resolvem (o teto de Destaque impede que a gema "pule" a trava) |
| Nunca comprar o Premium | a faixa grátis tem 150 💎, 75.000 ¥, 2 rodas e vales |

### 8.2 Pagar para ganhar no multiplayer

- **Na corrida** só pesa o que entra na simulação: motor, turbo, escape, pneus, freio-motor (só ¥), carroceria e carga
  (só ¥), peso e durabilidade das peças (gema/kit/Passe dentro da faixa da loja). Destaque e gemas não entram na sim.
- O servidor hoje **adota o perfil inteiro do cliente** ao sincronizar (`net/profile_store.gd`): antes de vender qualquer
  coisa, o servidor tem de parar de confiar (`CONTA_LOJA.md` E2) e conferir o direito de cada item pago na sala
  (`_sanitize_loadout`: item sem direito vira a peça padrão). Online continua na economia antiga até o servidor ganhar os
  interruptores (T-434).
- Gemas e direitos vivem **só no servidor** (Supabase `gem_ledger`, `entitlements`); offline o jogo usa a última cópia
  recebida e **não gasta gema**.
- Teste automático a criar: para cada item SO_GEMA/KIT/PASSE, peso e durabilidade dentro da faixa e Destaque ≤ teto.

### 8.3 Reembolso e estorno (retirar itens do save via servidor)

| Caso | O que o servidor faz |
| --- | --- |
| Estorno de produto direto (americana, kit em pacote, Passe Premium, VIP) | `purchases.state = refunded`, direito `revoked`; na próxima conexão o item volta a ter cadeado e a montagem volta à peça anterior (fica guardada) |
| Estorno de pacote de gemas | lançamento negativo no `gem_ledger`. Se o saldo ficar negativo, o servidor **revoga as compras com gema mais recentes** até zerar (o item volta a ficar trancado; atalho de tempo já usado não volta) e bloqueia gastar gema até ficar ≥ 0 |
| Passe Premium estornado | some a faixa Premium; os 350 💎 dela entram como negativo |
| Contas com muitos estornos | marcadas no `audit_log` para olhar (não banir automático) |

O jogo avisa uma vez: "Compra estornada: X voltou para a loja". Isso muda o que `CONTA_LOJA.md` (d) dizia.
**Decidido por sugestão (T-488, pergunta 9.10):** vale a tabela acima. Detalhes da regra:
- Ordem de gasto das gemas: **primeiro as grátis, depois as compradas** (assim, num estorno, sobra mais gema comprada ainda
  não gasta para descontar e menos item precisa ser revogado). O extrato (`gem_ledger`) guarda a origem de cada gema.
- Item revogado volta com cadeado; a montagem com ele fica guardada (como a americana em `CONTA_LOJA.md` (d)).
- Atalho de tempo já usado (tanque, oficina) **não** é desfeito: só entra no saldo negativo.
- Texto para o jogador: `docs/TERMOS_LEGAIS.md`, "Política de gemas".

### 8.4 Relógio do aparelho

- Começo e fim da temporada, teto diário de XP, validade do VIP: **hora do servidor** (o VIP vem do status da assinatura no Google).
- Offline: o XP fica pendente com a data da corrida (`offline_log`); o servidor aceita no máximo o teto de cada dia e
  recusa datas no futuro. Relógio adiantado não dá XP extra (regra que já existe na T-434: o tempo nunca volta e nunca dá tempo a mais).
- Gema grátis (chefe, conquista) feita offline fica pendente e só entra ao sincronizar, uma vez por fonte. Fraude máxima
  possível: 675 💎 (chefes + conquistas) uma única vez por conta. Risco aceito.

### 8.5 Menores de idade (público 13+, decisão do Marco)

O que a lei e a Play pedem, até onde dá para saber **sem advogado** (marcado o que é incerto):

| Tema | O que sabemos | Certeza |
| --- | --- | --- |
| Caixa de recompensa | ECA Digital (Lei 15.211/2025, **art. 20**) proíbe em jogo para menores ou de provável acesso por eles; o Ministério da Justiça já pediu à ANPD para fiscalizar jogos com caixas sem verificação de idade | alta (cumprimos: nada aleatório) |
| Compra por menor | Textos jurídicos dizem que a venda de itens em jogos acessíveis a menores fica condicionada a **verificação de idade e consentimento dos pais** (ECA Digital e Marco Legal dos Jogos Eletrônicos, Lei 14.852/2024) | **incerto: advogado** (qual mecanismo basta: o do Google? um nosso?) |
| Verificação de idade | ECA Digital pede mecanismos de verificação; não sei se um "informe sua data de nascimento" basta | **incerto: advogado** |
| Arrependimento (CDC art. 49, 7 dias) | Vale para compra fora do estabelecimento; para item digital já usado há discussão | **incerto: advogado** |
| Google Play | Compra exige a conta Google; contas supervisionadas pelo **Family Link** pedem aprovação do responsável; política de Pagamentos (cobrança do Play para itens digitais), de Assinaturas (preço, renovação e cancelamento claros) e de comportamento enganoso (sem contagem falsa) | média (conferir as páginas atuais) |
| Público 13+ | Fora do programa "Famílias" (que é para menores de 13); anúncio personalizado não pode ir para menores | média |

Proposta do jogo (vai além do mínimo, para reduzir risco):
1. **Idade no cadastro** (faixa: menos de 18 / 18 ou mais), conferida de novo antes da 1ª compra.
2. Menor de 18: **limite de gasto por mês** (sugestão R$ 100, Marco decide), pacote "Carga cheia" escondido, VIP só com
   conta supervisionada (Family Link) ou maior.
3. Dupla confirmação para dinheiro real, foco no CANCELAR, sem contagem regressiva, histórico de compras visível.
4. Nenhuma notificação "compre agora"; a loja nunca abre sozinha.

**T-488: o termo de idade e autorização pedido pelo Marco e a lista de todos os termos estão em `docs/TERMOS_LEGAIS.md`.**
O que mudou depois de ler o texto oficial da lei (2026-11-19):
- Lei 15.211/2025 em vigor desde **17/03/2026** (art. 41-A); decreto regulamentar **12.880/2026**; quem fiscaliza é a
  **ANPD** (virou agência pela Lei 15.352/2026); fiscalização focada em aferição de idade **a partir de janeiro de 2027**.
- **Autodeclaração de idade é proibida** para conteúdo impróprio a menores de 18 (art. 9º). O nosso jogo é 13+, então a
  data de nascimento digitada **pode não bastar sozinha**: a proposta passa a usar primeiro o **sinal de idade do Google
  Play** (Play Age Signals API, que já responde no Brasil) e a data digitada só como reserva. **Advogado.**
- Art. 18, II: o responsável precisa poder **restringir compras**. Por isso a proposta passa a ter **compras desligadas por
  padrão para 13–17 anos** até o responsável autorizar (mais forte que o limite de R$ 100).
- Art. 24: contas de usuários **até 16 anos** "vinculadas" ao responsável (capítulo das redes sociais, mas o texto fala de
  provedores em geral). **Advogado** decide se vale para nós.
- Lei 14.852/2024 (Marco Legal dos Games), art. 17: compras restritas por padrão para **crianças** (menos de 12 anos, pela definição do ECA); art. 16:
  canal de denúncia e ferramentas para os pais em jogo com interação. Ver `docs/TERMOS_LEGAIS.md`.

---

## 9. Perguntas abertas para o Marco

Estado na T-488: ✔ = respondida (ver "Decisões do Marco" no topo); ✔* = aplicada **por sugestão** (o Marco pode desfazer);
? = confirmar; **ABERTA** = continua pergunta.

1. **ABERTA. Destaque (seção 1.3.1):** aprova a regra "o que se ganha jogando pode passar do teto; o que se compra nunca"?
   Ou seja: pinturas-prêmio ficam como estão (+26 por caminhão); kits do Renji/Daichi cortados ao teto (~25 arquivos);
   itens só visuais com o Destaque típico do encaixe (deques do Passe 30, rodas 16, banco e rádio 14). Ou prefere cortar
   tudo (a antiga), ou deixar como está?
2. **ABERTA. IENE_OU_GEMA só em raras e lendárias** (50 peças), comuns e incomuns só ¥? Preço 250 💎 (rara) e 450 💎 (lendária)?
3. **ABERTA. Peças novas dos chefes 1–5 (seção 2.4):** opção D (recomendada: 1 peça-assinatura nova por chefe + 3 variantes
   com brasão, ~1 tarefa difícil + 1 média, ~150–230 créditos Meshy, kit a 500 💎), A (Blender, 2 tarefas), B (Meshy, 2–3
   tarefas e ~600–900 créditos) ou C (só variantes, 1 tarefa média)?
4. **ABERTA. Kit:** liberar na 1ª vitória (pinturas continuam na 2ª)? Preços 500–600 / 1.200–1.300 / 900–1.000 💎? Pode
   comprar peça avulsa (200 💎) na tela do kit?
5. **? Passe Premium:** adotado **US$ 7,99 / R$ 39,90, só com dinheiro real** (o "sim" foi lido como "sim, baixar"). Confirma?
6. ✔ Passe não vence; depois do nível 50 só ¥ (regra do Marco; 2.500 ¥ por nível de bônus é número meu, seção 5.4).
   **ABERTA** a parte que sobrou: os itens Premium voltam à loja de gemas depois de quantas temporadas (ou nunca)? E o
   Premium de uma temporada antiga continua à venda (recomendo: sim, para sempre, sem pressa)?
7. **ABERTA. Tema da temporada 1 "Festival das Lanternas"** com os deques torii/pagode/leque e as rodas da Meshy? Duração 8 semanas, 50 níveis?
8. ✔ Acelerar automático: grátis para todos, em todos os modos (Marco). A T-465 muda de escopo.
9. **ABERTA. VIP (seção 6.1):** no lugar do acelerar automático, aprova o **vale diário de oficina** (1 conserto na hora por
   dia, comum/incomum, dentro do teto de 2 atalhos)? Ou (b) troca de nome sem espera, ou (c) modo foto? Preço
   **US$ 2,99/mês (R$ 14,90)** recomendado (era US$ 4,99).
10. ✔* Estorno de gema revoga o item comprado com ela (seção 8.3).
11. ✔* "Recuperar pagamento" só por anúncio; gema nunca vira ¥ (seção 1.5).
12. **ABERTA. Troca de nome antes dos 30 dias** por 100 💎 (atalho de tempo) ou só esperar? (Ligada à T-485: custo da troca de nome.)
13. **ABERTA. Loja de peças:** fica dentro da garagem (como hoje, com o preço em gema ao lado) e a Loja nova só tem Kits, Gemas,
    Passe e VIP? Ou a Loja nova repete as peças?
14. **ABERTA. Gemas grátis:** 350 dos chefes + 325 das conquistas + 150 do Passe está bom (825 por conta na 1ª temporada)?
15. **ABERTA. Menores (`docs/TERMOS_LEGAIS.md`):** compras desligadas por padrão para 13–17 até o responsável autorizar,
    limite por mês (R$ 100?), esconder o pacote de R$ 250, bloquear menores de 13? E **quando** falamos com o advogado
    (recomendo: antes de ligar qualquer compra, e com a lista da seção 6 do TERMOS_LEGAIS)?
16. **ABERTA. Preços em R$:** usar a conversão do Play Console a partir do dólar ou escolher preços "redondos" em real (R$ 4,99 / 24,90 / 39,90 / 49,90...)?

---

## 10. Como refazer as tabelas

No PC do Marco o `python` do PATH (`C:\Python314`) está quebrado ("Failed to import encodings"); use o 3.13:

```
PY="/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python"
"$PY" -I docs/economia/loja_catalogo.py      # catálogo (apêndice A) e loja_kits.json
"$PY" -I docs/economia/gemas_sim.py          # gemas por perfil (seção 3), ~10 s
"$PY" -I docs/loja_mockups/gerar_mockups.py  # SVG dos rascunhos
```
Depois de regerar o catálogo, copie `docs/economia/saida/loja_catalogo.md` para o apêndice A (entre as marcas).

Fontes externas consultadas: [ECA Digital no UNICEF](https://www.unicef.org/brazil/estatuto-digital-da-crianca-e-do-adolescente-eca-digital),
[Conjur: impactos do ECA Digital nos jogos](https://www.conjur.com.br/2025-out-22/impactos-do-eca-digital-no-segmento-de-jogos-eletronicos//?print=1),
[Lei 15.211/2025 no Senado](https://legis.senado.leg.br/norma/41465823/publicacao/41471709),
[Nota técnica do MJSP sobre caixas de recompensa](https://www.gov.br/mj/pt-br/assuntos/noticias-1/mjsp-pede-a-anpd-que-monitore-jogos-eletronicos-com-caixas-de-recompensa-que-nao-implementaram-verificacao-de-idade/NotaTcnican55.pdf),
e as fontes do Google Play já listadas em `docs/CONTA_LOJA.md`.
Fontes da T-488 (consultadas em 2026-11-19): lista completa em `docs/TERMOS_LEGAIS.md`, seção 8.

---

## Apêndice A: todas as peças, classificadas

<!-- CATALOGO -->
Gerado por `python -I docs/economia/loja_catalogo.py` a partir de `game/data/parts/*.tres` (381 arquivos). Preço ¥ = o de HOJE no arquivo (com a curva da T-434 ligada, multiplique: comum ×2, incomum ×4,5, rara ×8, lendária ×11). Preço 💎 = PROPOSTA.

| Tipo | Peças | Soma ¥ (hoje) |
| --- | --- | --- |
| SO_IENE | 221 | 3.875.000 |
| IENE_OU_GEMA | 50 | 2.095.000 |
| SO_GEMA | 6 | 0 |
| KIT_CHEFE | 59 | 0 |
| PASSE | 9 | 0 |
| RETIRADA | 36 | 0 |
| **Total** | **381** | |

#### SO_IENE (221)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_led_box` | Deque LED com letreiro | deque/andon | incomum | 22 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_led_cyan` | Deque LED com tela ciano | deque/andon | incomum | 22 | 25.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_led_panel` | Deque LED com painel liso | deque/andon | incomum | 20 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_pods_long` | Par de canhões longos | deque/andon | incomum | 18 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_kanji_rail` | Deque com letreiro e grade | deque/andon | incomum | 16 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_pods_round` | Par de canhões de luz redondos | deque/andon | incomum | 14 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_pods_square` | Par de canhões de luz quadrados | deque/andon | incomum | 14 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `deck_cap_trio` | Capa de teto com 3 luzes | deque/andon | comum | 8 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `aux_cannon` | Canhões cromados | faróis auxiliares | incomum | 15 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `aux_twin_round` | Faróis duplos redondos | faróis auxiliares | incomum | 14 | 19.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `aux_led_bar` | Barras de LED | faróis auxiliares | incomum | 14 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `aux_square_pair` | Faróis quadrados de neblina | faróis auxiliares | incomum | 12 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `aux_round_lamps_pair` | Par de faróis auxiliares | faróis auxiliares | clássica | 12 | 15.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `boxlight_neon_l` | Contorno de neon contínuo – esquerda | luz lateral esq. | incomum | 8 | 11.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `boxlight_block_l` | Contorno de blocos de LED – esquerda | luz lateral esq. | comum | 8 | 10.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_bulb_l` | Contorno de lâmpadas grandes – esquerda | luz lateral esq. | comum | 7 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_dash_l` | Contorno de luz – esquerda | luz lateral esq. | comum | 6 | 6.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_neon_r` | Contorno de neon contínuo – direita | luz lateral dir. | incomum | 8 | 11.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `boxlight_block_r` | Contorno de blocos de LED – direita | luz lateral dir. | comum | 8 | 10.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_bulb_r` | Contorno de lâmpadas grandes – direita | luz lateral dir. | comum | 7 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_dash_r` | Contorno de luz – direita | luz lateral dir. | comum | 6 | 6.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_neon_rear` | Contorno de neon contínuo – porta de trás | luz traseira | incomum | 7 | 9.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `boxlight_block_rear` | Contorno de blocos de LED – porta de trás | luz traseira | comum | 6 | 8.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_bulb_rear` | Contorno de lâmpadas grandes – porta de trás | luz traseira | comum | 6 | 7.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_dash_rear` | Contorno de luz – porta de trás | luz traseira | comum | 5 | 5.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_neon_top` | Contorno de neon contínuo – teto | luz do topo | incomum | 8 | 11.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `boxlight_block_top` | Contorno de blocos de LED – teto | luz do topo | comum | 8 | 10.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_bulb_top` | Contorno de lâmpadas grandes – teto | luz do topo | comum | 7 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `boxlight_dash_top` | Contorno de luz – teto | luz do topo | comum | 6 | 6.000 | — | comum: ciclo base correr → ganhar → decorar |
| `csign_neon` | Placa neon | placa do teto | incomum | 18 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `csign_classic` | Andon clássico | placa do teto | incomum | 14 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `dump_tarp_roll` | Caçamba tapada (lona preta) | dump_cover | comum | 0 | — | — | comum: ciclo base correr → ganhar → decorar |
| `stack_j_amber` | Chaminé em J com fendas âmbar | chaminés | incomum | 20 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `stack_neon_twin` | Chaminé dupla com ponta neon | chaminés | incomum | 20 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `stack_shield_chrome` | Chaminé com proteção furada | chaminés | incomum | 20 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `stack_side_triple` | Saída lateral tripla acesa | chaminés | comum | 14 | 20.000 | — | comum: ciclo base correr → ganhar → decorar |
| `fender_led_dots` | Para-lama com pontos de LED | paralamas | incomum | 14 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fender_neon_line` | Para-lama com linha de neon | paralamas | incomum | 14 | 21.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fender_chrome_ribs` | Para-lama cromado com nervuras | paralamas | incomum | 12 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fender_extension` | Para-lama em arco com friso | paralamas | clássica | 12 | 16.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `fb_bullbar_led` | Para-choque bull-bar de LED | para-choque dianteiro | incomum | 20 | 32.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_fan_amber` | Leque com caixas âmbar | para-choque dianteiro | incomum | 18 | 29.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_fan_stripe` | Leque de faixas rosa | para-choque dianteiro | incomum | 18 | 29.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_fog_chrome` | Para-choque de neblina cromado | para-choque dianteiro | incomum | 18 | 29.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_fan_red` | Leque de luz vermelha | para-choque dianteiro | incomum | 16 | 27.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_fan_plate` | Leque baixo com placa | para-choque dianteiro | incomum | 16 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `fb_basic` | Para-choque simples | para-choque dianteiro | clássica | 5 | 8.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `lip_gold_bar` | Barra dourada com âmbar | lábio dianteiro | incomum | 16 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `lip_checker_step` | Degrau de chapa xadrez | lábio dianteiro | incomum | 14 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `lip_led_wing` | Aba de LED | lábio dianteiro | incomum | 15 | 21.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `lip_neon_splitter` | Defletor com neon | lábio dianteiro | incomum | 14 | 19.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `bumper_extension_lip` | Lábio do para-choque | lábio dianteiro | clássica | 10 | 14.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `trim_led_band` | Friso largo com LED | frisos | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `trim_chrome_triple` | Frisos cromados triplos | frisos | comum | 7 | 8.000 | — | comum: ciclo base correr → ganhar → decorar |
| `front_trim_set` | Frisos frontais | frisos | clássica | 6 | 6.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `gate_paint_l` | Tampa esquerda pintada | gate_l | comum | 0 | — | — | comum: ciclo base correr → ganhar → decorar |
| `gate_paint_r` | Tampa direita pintada | gate_r | comum | 0 | — | — | comum: ciclo base correr → ganhar → decorar |
| `gate_paint_rear` | Tampa traseira pintada | gate_rear | comum | 0 | — | — | comum: ciclo base correr → ganhar → decorar |
| `grille_crest_chrome` | Grade do brasão cromado | grade | incomum | 16 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `grille_honey_sun` | Colmeia dourada com moldura de LED | grade | incomum | 16 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `grille_panel_neon` | Grade larga de colmeia e neon | grade | incomum | 16 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `grille_rad_chrome` | Radiador cromado com LED | grade | incomum | 15 | 21.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `grille_panel_louver` | Grade larga de lâminas cromadas | grade | incomum | 14 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `grille_slats_neon` | Lâminas douradas com neon | grade | comum | 14 | 19.000 | — | comum: ciclo base correr → ganhar → decorar |
| `grille_bars_led` | Barras cromadas com LED | grade | comum | 12 | 16.000 | — | comum: ciclo base correr → ganhar → decorar |
| `horn_ship` | Buzina de navio com aro âmbar | buzina | incomum | 14 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `horn_triple` | Corneta tripla cromada | buzina | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `horn_twin_long` | Par de cornetas douradas | buzina | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `hub_led_ring` | Disco cromado com anel de LED | rodas/calotas | incomum | 18 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `hub_star_gold` | Estrela cromada no aro dourado | rodas/calotas | incomum | 16 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wheel_spike_chrome` | Aro cromado de ponteira | rodas/calotas | incomum | 16 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `hub_gold` | Calotas douradas | rodas/calotas | clássica | 16 | 22.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `fumi_sport_rims` | Rodas esportivas douradas | rodas/calotas | clássica | 14 | 20.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `hub_chrome_pink` | Calotas cromadas com luz rosa | rodas/calotas | clássica | 12 | 14.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `hub_steel_cyan` | Calotas de aço com luz ciano | rodas/calotas | clássica | 10 | 12.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `hub_chrome` | Calotas cromadas | rodas/calotas | clássica | 8 | 10.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `jac_steel_rims` | Rodas de aço cromadas | rodas/calotas | clássica | 9 | 9.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `int_chandelier_t416` | Lustre de borlas aceso | enfeite pendurado | incomum | 14 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `int_seat_velvet_t416` | Banco capitonê de veludo roxo | banco | incomum | 14 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `int_shift_dragon_t416` | Câmbio de dragão de ouro | câmbio | incomum | 10 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `interior_tufted` | Estofado capitonê com neon | interior | incomum | 16 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `interior_chandelier` | Lustre de cristal âmbar | interior | incomum | 14 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `interior_curtain` | Cortina franzida vermelha | interior | comum | 8 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `ladder_chrome` | Escada cromada | escada | incomum | 10 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `ladder_green` | Escada de luzes verdes | escada | comum | 12 | 14.000 | — | comum: ciclo base correr → ganhar → decorar |
| `ladder_neon` | Escada de neon | escada | comum | 12 | 14.000 | — | comum: ciclo base correr → ganhar → decorar |
| `mirror_stay_grand` | Moldura gigante | retrovisor | incomum | 18 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mirror_stay_chain` | Treliça vazada | retrovisor | incomum | 12 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mirror_stay_box` | Moldura grossa | retrovisor | comum | 10 | 14.000 | — | comum: ciclo base correr → ganhar → decorar |
| `mirror_stay_truss` | Haste treliçada | retrovisor | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `mirror_stay_frame` | Moldura retangular | retrovisor | comum | 9 | 11.000 | — | comum: ciclo base correr → ganhar → decorar |
| `mirror_stay_l` | Haste em L | retrovisor | comum | 6 | 7.000 | — | comum: ciclo base correr → ganhar → decorar |
| `mural_dragao_celeste` | Dragões celestiais (verde e vermelho) | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_dragao_lua` | Dragão da lua dourada e do sol vermelho | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_mascara_azul` | Máscaras oni: ondas e neon | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_mascara_hannya` | Hannya sob o sol vermelho | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_mascara_sakura` | Máscaras oni de sakura | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_oni_lua` | Oni sob a lua (cheia e vermelha) | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_oni_templo` | Oni do templo e da sakura | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_pantera_lua` | Panteras negras sob a lua | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_tigre_branco` | Tigre branco sob a lua mística | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_anime_cyber` | Wallpaper: Dama cyber e glicínias | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_anime_kitsune` | Wallpaper: Dama da raposa e borboleta azul | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_anime_lua` | Wallpaper: Damas da lua | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_anime_neon` | Wallpaper: Dama do quimono na cidade neon | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_anime_quimono` | Wallpaper: Dama do quimono vermelho e ondas | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_praia_amigas` | Wallpaper: Gatinha e amigas na praia | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_praia_raposa_dourada` | Wallpaper: Raposa dourada na praia | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wall_praia_raposa_tropical` | Wallpaper: Raposa tropical | mural lateral | incomum | 22 | 30.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_koi` | Carpas | mural lateral | incomum | 22 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_nami_fuji` | Grande onda e Fuji | mural lateral | incomum | 22 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `mural_geisha_pinkbox` | Mural de fábrica: Gueixa (Baú rosa) | mural lateral | comum | 0 | — | — | peça de fábrica do modelo pinkbox: vem com o modelo comprado com ¥ |
| `plate_bulbs_rear` | Placa com moldura de lâmpadas – traseira | placa traseira | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `plate_wing_rear` | Placa com aba iluminada – traseira | placa traseira | incomum | 9 | 10.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `plate_led_rear` | Placa com moldura de LED – traseira | placa traseira | comum | 8 | 8.000 | — | comum: ciclo base correr → ganhar → decorar |
| `rear_plate_custom` | Placa com moldura cromada – traseira | placa traseira | clássica | 5 | 3.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `plate_bulbs_front` | Placa com moldura de lâmpadas – dianteira | placa dianteira | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `plate_wing_front` | Placa com aba iluminada – dianteira | placa dianteira | incomum | 9 | 10.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `plate_led_front` | Placa com moldura de LED – dianteira | placa dianteira | comum | 8 | 8.000 | — | comum: ciclo base correr → ganhar → decorar |
| `plate_chrome_front` | Placa com moldura cromada – dianteira | placa dianteira | comum | 5 | 3.000 | — | comum: ciclo base correr → ganhar → decorar |
| `rb_square_grid` | Grade de quadradas | para-choque traseiro | incomum | 20 | 29.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rb_chrome` | Para-choque traseiro cromado | para-choque traseiro | clássica | 12 | 28.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `rb_round_twin` | Duas fileiras redondas | para-choque traseiro | incomum | 20 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rb_square_row` | Fileira de lanternas quadradas | para-choque traseiro | incomum | 12 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rb_basic` | Para-choque traseiro simples | para-choque traseiro | clássica | 3 | 6.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `rearpaint_ryu` | Traseira: dragão | pintura traseira | incomum | 24 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_tora` | Traseira: tigre (Kishi Ganku) | pintura traseira | incomum | 22 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_hannya` | Traseira: hannya | pintura traseira | incomum | 21 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_oni` | Traseira: oni | pintura traseira | incomum | 20 | 23.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_shishi` | Traseira: leão do kabuki | pintura traseira | incomum | 19 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_kabuki` | Traseira: kabuki (Sharaku) | pintura traseira | incomum | 18 | 21.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_hoo` | Traseira: fênix | pintura traseira | incomum | 18 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_bijin` | Traseira: gueixa (Utamaro) | pintura traseira | incomum | 17 | 19.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_tengu` | Traseira: tengu | pintura traseira | incomum | 16 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_kitsune` | Traseira: raposa | pintura traseira | incomum | 15 | 17.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_noh` | Traseira: máscara de Noh | pintura traseira | incomum | 14 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_koi` | Traseira: carpas | pintura traseira | incomum | 14 | 15.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_dragao_lua_dourada` | Traseira: dragão da lua dourada | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_dragao_montanhas` | Traseira: dragão verde das montanhas | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_dragao_sol_vermelho` | Traseira: dragão do sol vermelho | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_dragao_templos` | Traseira: dragão vermelho dos templos | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_fumaca` | Traseira: máscara oni entre sakura e fumaça | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_galeria` | Traseira: galeria de máscaras (6) | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_kitsune` | Traseira: máscara kitsune | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_neon` | Traseira: máscara oni neon | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_nevoa` | Traseira: máscara oni entre sakura e névoa | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_ondas` | Traseira: oni samurai das ondas | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_oni_negro` | Traseira: máscara oni negra e dourada | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_oni_ouro` | Traseira: máscara oni vermelha e dourada | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_mascara_sol` | Traseira: hannya sob o sol vermelho | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_oni_lua_cheia` | Traseira: oni da lua cheia | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_oni_lua_vermelha` | Traseira: oni da lua vermelha | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_oni_sakura` | Traseira: oni azul da sakura | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_oni_templo` | Traseira: deus oni do templo | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_pantera_lua` | Traseira: pantera da lua e do torii | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_pantera_negra` | Traseira: pantera negra na floresta | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rearpaint_tigre_branco` | Traseira: tigre branco | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_cyber` | Traseira (wallpaper): Dama cyber e o dekotora | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_lua` | Traseira (wallpaper): Dama da lua e do torii | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_neon_a` | Traseira (wallpaper): Dama do quimono na cidade neon (1) | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_neon_b` | Traseira (wallpaper): Dama do quimono na cidade neon (2) | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_quimono_a` | Traseira (wallpaper): Dama do quimono vermelho (1) | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_anime_quimono_b` | Traseira (wallpaper): Dama do quimono vermelho (2) | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_praia_amigas` | Traseira (wallpaper): Praia, raposa e coelhinhas | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallrear_praia_verao` | Traseira (wallpaper): Praia, mar de verão | pintura traseira | incomum | 12 | 14.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rocket_neon_dash` | Foguete neon tracejado | foguete | incomum | 18 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rocket_led` | Foguete com LED | foguete | incomum | 16 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rocket_flat_neon` | Calha neon | foguete | incomum | 16 | 19.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rocket_twin` | Foguete duplo | foguete | incomum | 14 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `rocket_square` | Foguete quadrado | foguete | comum | 11 | 13.000 | — | comum: ciclo base correr → ganhar → decorar |
| `rocket_round` | Foguete redondo | foguete | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofbox_rack_lamps` | Bagageiro cromado com faróis | 2ª parte do teto | incomum | 22 | 27.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_twin_led` | Cilindros duplos com LED | 2ª parte do teto | incomum | 22 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_pods_quad` | Quatro canhões de luz | 2ª parte do teto | incomum | 21 | 25.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofbox_led` | Baú de teto com LED | 2ª parte do teto | incomum | 20 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_stand_row` | Fileira de cilindros em pé | 2ª parte do teto | incomum | 20 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_triple_chrome` | Trio de cilindros cromados | 2ª parte do teto | incomum | 18 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_horns` | Cornetas de teto | 2ª parte do teto | incomum | 17 | 21.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofcyl_chrome` | Cilindro de teto cromado | 2ª parte do teto | incomum | 18 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofbox_chrome` | Baú de teto cromado | 2ª parte do teto | comum | 15 | 18.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofbox_bulb_bar` | Caixa de lâmpadas | 2ª parte do teto | comum | 14 | 16.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofpaint_09` | Teto: Até o amanhecer | pintura do teto | incomum | 16 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_08` | Teto: Licença do mundo | pintura do teto | incomum | 15 | 19.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_07` | Teto: Estrada romântica | pintura do teto | incomum | 14 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_06` | Teto: Dever e coração | pintura do teto | incomum | 14 | 17.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_05` | Teto: Único no mundo | pintura do teto | incomum | 13 | 16.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_04` | Teto: Dispenso opinião | pintura do teto | incomum | 12 | 15.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_03` | Teto: Corrida louca | pintura do teto | comum | 12 | 14.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofpaint_02` | Teto: Caminho de honra | pintura do teto | comum | 11 | 13.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofpaint_01` | Teto: Estrela nº 1 | pintura do teto | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `roofpaint_dragao_lua_dourada` | Teto: dragão da lua dourada | pintura do teto | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `roofpaint_dragao_montanhas` | Teto: dragão verde das montanhas | pintura do teto | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallroof_anime_neon` | Teto (wallpaper): Cidade neon e a dama do quimono | pintura do teto | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `wallroof_praia_raposa` | Teto (wallpaper): Raposa na praia | pintura do teto | incomum | 10 | 12.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `skirt_chrome_rails` | Trilhos cromados | saias | incomum | 14 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `skirt_neon_green` | Traços verdes e ciano | saias | incomum | 18 | 25.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `skirt_neon_dash` | Neon tracejado duplo | saias | incomum | 18 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `skirt_neon_diamond` | Corrente de losangos | saias | incomum | 18 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `skirt_neon_twin` | Neon de 2 linhas | saias | incomum | 16 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `kw_steps_led` | Degraus cromados com LED | degraus | incomum | 12 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `step_lit_dx` | Estribo cromado iluminado | degraus | clássica | 12 | 16.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `kw_steps` | Degraus cromados | degraus | clássica | 10 | 14.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `step_metal_led` | Degrau metálico com LED | degraus | comum | 6 | 7.000 | — | comum: ciclo base correr → ganhar → decorar |
| `step_metal` | Degrau metálico | degraus | clássica | 4 | 4.000 | — | clássica barata: ciclo base correr → ganhar → decorar |
| `underglow_led` | Trilho de LED cromado | neon de chão | incomum | 22 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `underglow_twin` | Neon de chão de 2 linhas | neon de chão | incomum | 22 | 26.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `underglow_tube` | Neon de chão contínuo | neon de chão | incomum | 18 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `underglow_dash` | Neon de chão tracejado | neon de chão | incomum | 16 | 20.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_neon_frame` | Moldura neon da cabine | viseira | incomum | 22 | 28.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_v_chevron` | Viseira de 3 chevrons | viseira | incomum | 20 | 24.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_chrome_v` | Viseira cromada em V | viseira | incomum | 14 | 22.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_v_split` | Viseira em V partida | viseira | incomum | 16 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_v_step` | Viseira em V com degraus | viseira | incomum | 16 | 18.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_v_band` | Viseira em V larga | viseira | incomum | 15 | 17.000 | — | incomum: ciclo base correr → ganhar → decorar |
| `visor_split_bars` | Viseira de 2 barras | viseira | comum | 12 | 14.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_lamp_row` | Viseira com 8 lanternas | viseira | comum | 10 | 12.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_morse` | Viseira traço-ponto | viseira | comum | 10 | 11.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_twin_line` | Viseira de 2 linhas | viseira | comum | 10 | 11.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_dash_long` | Viseira neon tracejada | viseira | comum | 9 | 10.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_dash_short` | Viseira neon pontilhada | viseira | comum | 8 | 9.000 | — | comum: ciclo base correr → ganhar → decorar |
| `visor_single_line` | Viseira de 1 linha | viseira | comum | 7 | 8.000 | — | comum: ciclo base correr → ganhar → decorar |

#### IENE_OU_GEMA (50)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_painted_wings` | Deque com asas pintadas | deque/andon | lendaria | 40 | 56.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_cyan_frame` | Deque com moldura neon | deque/andon | rara | 32 | 42.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_triple_sign` | Deque de 3 letreiros | deque/andon | rara | 32 | 40.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_eyebrow` | Deque com sobrancelhas neon | deque/andon | rara | 30 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_pillars` | Deque de colunas neon | deque/andon | rara | 30 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_art_band` | Deque com faixa e pinturas | deque/andon | rara | 30 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_lace` | Deque com renda | deque/andon | rara | 28 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_led_columns` | Deque LED com colunas | deque/andon | rara | 26 | 32.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `deck_pods_five` | Bateria de 5 canhões | deque/andon | rara | 26 | 32.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `csign_arch` | Andon em arco | placa do teto | rara | 30 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `csign_triple` | Placa tripla com artes | placa do teto | rara | 28 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `csign_marquee` | Letreiro de lâmpadas | placa do teto | rara | 24 | 28.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fender_checker_led` | Para-lama xadrez com LED | paralamas | raro | 16 | 26.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_wrap_deck_wide` | Deque xadrez de painéis largos | para-choque dianteiro | lendaria | 40 | 72.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_wrap_deck4` | Deque xadrez de 4 painéis | para-choque dianteiro | lendaria | 38 | 68.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_deck_neon` | Deque xadrez com neon largo | para-choque dianteiro | lendaria | 34 | 64.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_deck_checker` | Deque de chapa xadrez | para-choque dianteiro | lendaria | 30 | 58.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_wrap_tower` | Torre da placa com faixas | para-choque dianteiro | lendaria | 32 | 54.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_wrap_chrome` | Cromado envolvente | para-choque dianteiro | lendaria | 26 | 52.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_wrap_lamps` | Caixa alta de painéis de luz | para-choque dianteiro | rara | 30 | 48.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_box_steps` | Caixa alta com degraus | para-choque dianteiro | rara | 24 | 46.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_box_amber` | Caixa alta âmbar | para-choque dianteiro | rara | 22 | 42.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_fan_chrome` | Leque cromado | para-choque dianteiro | rara | 20 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_fan_gold` | Leque de caixas douradas | para-choque dianteiro | rara | 22 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `fb_smooth_chrome` | Cromado liso | para-choque dianteiro | rara | 18 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `hub_neon_spinner` | Calota funda com neon e spinner | rodas/calotas | rara | 22 | 32.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_ryu_kumo` | Dragão nas nuvens | mural lateral | lendaria | 40 | 58.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_ryu_nami` | Dragão e ondas | mural lateral | lendaria | 38 | 54.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_musha` | Guerreiros (Kunisada e Kuniyoshi) | mural lateral | rara | 34 | 48.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_tora_yuki` | Família de tigres (Kishi Ganku) | mural lateral | rara | 32 | 46.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_tora_take` | Tigres no bambuzal (biombos Edo) | mural lateral | rara | 32 | 44.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_kabuki` | Kabuki de Sharaku | mural lateral | rara | 30 | 40.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_men` | Máscaras do Japão | mural lateral | rara | 30 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_bijin_tsuki` | Damas da noite (lua e vaga-lumes) | mural lateral | rara | 28 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_bijin_ogi` | Belas de Utamaro | mural lateral | rara | 28 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `mural_hoo` | Fênix e grous | mural lateral | rara | 28 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_grand_panel` | Painel grande cromado | para-choque traseiro | lendaria | 40 | 72.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_torpedo` | Bateria torpedo | para-choque traseiro | lendaria | 36 | 52.000 | 450 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_bullet` | Lanternas bala | para-choque traseiro | rara | 30 | 44.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_double_deck` | Dois andares | para-choque traseiro | rara | 26 | 38.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_neon_rows` | Fileiras com neon | para-choque traseiro | rara | 26 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_target` | Lanternas alvo | para-choque traseiro | rara | 26 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_neon_plate` | Placa neon | para-choque traseiro | rara | 24 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rb_round_grid` | Grade de redondas | para-choque traseiro | rara | 22 | 31.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `rocket_frame` | Moldura de teto | foguete | rara | 26 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `roofbox_kanji_sign` | Baú com letreiro aceso | 2ª parte do teto | rara | 28 | 36.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `skirt_neon_arrows` | Setas duplas | saias | rara | 24 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `skirt_neon_gems` | Pedras de luz | saias | rara | 22 | 32.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `skirt_neon_arch` | Neon com arco da roda | saias | rara | 22 | 30.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |
| `visor_chrome_louver` | Viseira cromada de lâminas | viseira | rara | 22 | 34.000 | 250 | decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça |

#### SO_GEMA (6)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `int_cluster_digital_t390` | Painel digital | painel | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |
| `int_cluster_hybrid_t390` | Painel analógico com tela | painel | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |
| `int_console_t390` | Console central com tela | console | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |
| `int_cb_radio_t390` | Rádio PX pendurado | enfeite pendurado | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |
| `int_seat_t390` | Banco a ar de couro preto | banco | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |
| `int_steer_t390` | Volante de quatro raios | volante | comum | 0 | — | 120 | interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe |

#### KIT_CHEFE (59)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_crown_renji` | Coroa do arranha-céu | deque/andon | lendaria | 50 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `deck_fan_renji` | Deque do leque de arranha-céus | deque/andon | lendaria | 48 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `deck_crown_renji`) |
| `deck_oyabun_daichi` | Deque do Oyabun | deque/andon | lendaria | 42 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `deck_torii_daichi` | Deque do portal torii do dragão | deque/andon | lendaria | 48 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `deck_oyabun_daichi`) |
| `stack_deco_renji` | Chaminé arranha-céu | chaminés | lendaria | 22 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `stack_ryu_daichi` | Chaminé do dragão subindo | chaminés | lendaria | 22 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `fb_deco_renji` | Para-choque de letreiro art déco | para-choque dianteiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `fb_deco_sky_renji` | Para-choque das aletas de arranha-céu | para-choque dianteiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `fb_deco_renji`) |
| `fb_ryu_daichi` | Para-choque das garras de dragão | para-choque dianteiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `fb_samurai_daichi` | Para-choque do samurai de ouro | para-choque dianteiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `fb_ryu_daichi`) |
| `grille_deco_renji` | Grade do arranha-céu | grade | lendaria | 18 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `grille_neon_renji` | Grade dourada de neon azul | grade | lendaria | 18 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `grille_deco_renji`) |
| `grille_ryu_daichi` | Grade da cara de dragão | grade | lendaria | 18 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `grille_ryujin_daichi` | Grade da cabeça do dragão de ouro | grade | lendaria | 22 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `grille_ryu_daichi`) |
| `hub_deco_renji` | Calota de leque art déco | rodas/calotas | lendaria | 24 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `hub_ryu_daichi` | Calota do dragão enrolado | rodas/calotas | lendaria | 24 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `mural_ryu_naniwa` | Mural: Dragão de Naniwa (exclusivo) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Daigo Tanaka (chefe 1): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `mural_ryu_t337` | Mural: Dragão de Daigo e Determinação (exclusivo) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Daigo Tanaka (chefe 1): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_kanzaki_gueixa` | Kanzaki · Gueixa dourada sob as cerejeiras (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Miyuki Kanzaki (chefe 5): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_kuroda_dragao` | Kuroda · Dragão oriental entre as montanhas (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Renji Kuroda (chefe 6): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_kurogane_fenix` | Kurogane · Fênix neon sob a lua (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Ren Kurogane (chefe 4): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_mori_tigre` | Mori · Tigre branco e o vale dos templos (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Takeshi Mori (chefe 3): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_reika_gatos` | Nakamura · Gatos de pelúcia (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Reika Nakamura (chefe 2): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wall_shirogane_samurai` | Shirogane · Samurai oni sob a lua (laterais) | mural lateral | lendaria | 52 ⚠ | — | — | pintura-prêmio de Daichi Shirogane (chefe 7): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `rb_deco_renji` | Para-choque das torres de luz | para-choque traseiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `rb_deco_sky_renji` | Para-choque traseiro das colunas de luz ciano | para-choque traseiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `rb_deco_renji`) |
| `rb_ryu_daichi` | Para-choque do dragão de ouro | para-choque traseiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `rb_uroko_daichi` | Para-choque traseiro das escamas de dragão | para-choque traseiro | lendaria | 42 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `rb_ryu_daichi`) |
| `rearpaint_ryu_naniwa` | Traseira: Dragão de Naniwa (exclusiva) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Daigo Tanaka (chefe 1): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `rearpaint_ryu_t337` | Traseira: Olho do Dragão de Daigo (exclusiva) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Daigo Tanaka (chefe 1): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_kanzaki_princesa` | Kanzaki · Princesa das cerejeiras (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Miyuki Kanzaki (chefe 5): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_kuroda_dragao` | Kuroda · Olhar do dragão na tempestade (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Renji Kuroda (chefe 6): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_kurogane_fenix` | Kurogane · Fênix elétrica na lua cheia (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Ren Kurogane (chefe 4): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_mori_tigre` | Mori · Tigre branco na moldura de sakura (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Takeshi Mori (chefe 3): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_reika_urso` | Nakamura · Ursinho do torii (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Reika Nakamura (chefe 2): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallrear_shirogane_oni` | Shirogane · Máscara do Oni Rei (traseira) | pintura traseira | lendaria | 30 ⚠ | — | — | pintura-prêmio de Daichi Shirogane (chefe 7): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `rocket_deco_renji` | Barra de foguete art déco | foguete | lendaria | 14 | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `rocket_deco_ship_renji` | Foguete art déco | foguete | lendaria | 16 | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `rocket_deco_renji`) |
| `rocket_ryu_daichi` | Barra de foguete do dragão | foguete | lendaria | 14 | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `rocket_ryu_missile_daichi` | Foguete do dragão | foguete | lendaria | 16 | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `rocket_ryu_daichi`) |
| `roofbox_ryu_daichi` | Baú de teto do dragão | 2ª parte do teto | lendaria | 24 | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `roofbox_shrine_daichi` | Baú do santuário do dragão | 2ª parte do teto | lendaria | 30 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `roofbox_ryu_daichi`) |
| `roofpaint_ryu_t337` | Teto: Dragão de Daigo e a Força (exclusivo) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Daigo Tanaka (chefe 1): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_kanzaki_jardim` | Kanzaki · Jardim ao luar (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Miyuki Kanzaki (chefe 5): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_kuroda_escamas` | Kuroda · Escamas de dragão e nuvens douradas (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Renji Kuroda (chefe 6): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_kurogane_fenix` | Kurogane · Fênix subindo para a lua (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Ren Kurogane (chefe 4): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_mori_tigre` | Mori · Tigre branco entre as nuvens (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Takeshi Mori (chefe 3): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_reika_urso` | Nakamura · Ursinho da caveira (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Reika Nakamura (chefe 2): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `wallroof_shirogane_sangue` | Shirogane · Máscaras oni e o kanji do sangue (teto) | pintura do teto | lendaria | 24 ⚠ | — | — | pintura-prêmio de Daichi Shirogane (chefe 7): continua GRÁTIS na vitória (T-397); a tela do kit mostra como incluída |
| `skirt_deco_renji` | Saia de leques e risca de giz | saias | lendaria | 26 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `skirt_ryu_daichi` | Saia de escamas de dragão | saias | lendaria | 26 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `underglow_deco_renji` | Neon de chão risca de giz | neon de chão | lendaria | 24 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `underglow_ryu_daichi` | Neon de chão de escamas | neon de chão | lendaria | 24 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `visor_deco_renji` | Viseira de letreiro art déco | viseira | lendaria | 24 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe |
| `visor_deco_sky_renji` | Viseira da linha de arranha-céus | viseira | lendaria | 26 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `visor_deco_renji`) |
| `visor_deco_specs_renji` | Viseira óculos art déco | viseira | lendaria | 24 ⚠ | — | 200 | exclusiva de Renji Kuroda (chefe 6): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `visor_deco_renji`) |
| `visor_ryu_daichi` | Viseira de escamas de dragão | viseira | lendaria | 24 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe |
| `visor_ryu_megane_daichi` | Viseira óculos do dragão | viseira | lendaria | 24 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `visor_ryu_daichi`) |
| `visor_ryu_uroko_daichi` | Viseira das escamas de ouro | viseira | lendaria | 26 ⚠ | — | 200 | exclusiva de Daichi Shirogane (chefe 7): só na tela do kit, depois de vencer o chefe (kit alternativo; troca de `visor_ryu_daichi`) |

#### PASSE (9)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_pagoda` | Pagode de três andares | deque/andon | rara | 0 | — | — | teto raro fora da loja (T-382): prêmio fixo da faixa Premium do Passe da temporada 1 |
| `deck_sensu` | Leque gigante de ondas | deque/andon | rara | 0 | — | — | teto raro fora da loja (T-382): prêmio fixo da faixa Premium do Passe da temporada 1 |
| `deck_torii` | Torii dourado com lanternas | deque/andon | rara | 0 | — | — | teto raro fora da loja (T-382): prêmio fixo da faixa Premium do Passe da temporada 1 |
| `wheel_chrome_spokes` | Roda cromada de raios | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |
| `wheel_deep_dish` | Roda prato fundo | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |
| `wheel_neon` | Roda neon | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |
| `wheel_rusty_work` | Roda enferrujada de trabalho | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |
| `wheel_star` | Roda estrela | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |
| `wheel_turbine` | Roda turbina | rodas/calotas | comum | 0 | — | — | roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium) |

#### RETIRADA (36)

| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `andon_big_panel` | Andon painel grande | deque/andon | clássica | 30 | — | — | saiu do jogo (RetiredParts): não vende |
| `andon_ichiban_dx` | Andon de cabine Estrela nº 1 deluxe | deque/andon | clássica | 38 | — | — | saiu do jogo (RetiredParts): não vende |
| `andon_kanji` | Andon Estrela nº 1 | deque/andon | clássica | 15 | — | — | saiu do jogo (RetiredParts): não vende |
| `roof_torii_ornament` | Torii com lanterna | body_ornament | clássica | 28 | — | — | saiu do jogo (RetiredParts): não vende |
| `kw_exhaust_stacks` | Escapamentos altos cromados | chaminés | clássica | 18 | — | — | saiu do jogo (RetiredParts): não vende |
| `fb_chrome_steps` | Para-choque cromado em degraus | para-choque dianteiro | clássica | 25 | — | — | saiu do jogo (RetiredParts): não vende |
| `fb_gold_wing` | Para-choque asa dourada | para-choque dianteiro | clássica | 40 | — | — | saiu do jogo (RetiredParts): não vende |
| `kw_bumper` | Para-choque americano | para-choque dianteiro | clássica | 18 | — | — | saiu do jogo (RetiredParts): não vende |
| `front_crest_ornament` | Ornamento sol e asas | front_ornament | clássica | 18 | — | — | saiu do jogo (RetiredParts): não vende |
| `grille_frame_chrome` | Grade com moldura | grade | clássica | 8 | — | — | saiu do jogo (RetiredParts): não vende |
| `kw_grille` | Grade cromada americana | grade | clássica | 14 | — | — | saiu do jogo (RetiredParts): não vende |
| `mudflap_designed` | Para-barro desenhado | mudflaps | clássica | 6 | — | — | saiu do jogo (RetiredParts): não vende |
| `mural_lightning` | Mural: raios | mural lateral | clássica | 25 | — | — | saiu do jogo (RetiredParts): não vende |
| `mural_waves` | Mural: sol e ondas | mural lateral | clássica | 20 | — | — | saiu do jogo (RetiredParts): não vende |
| `rear_lamp_cluster` | Lanternas traseiras | rear_lamps | clássica | 9 | — | — | saiu do jogo (RetiredParts): não vende |
| `rear_tail_bar_dx` | Barra de 16 lanternas | rear_lamps | clássica | 22 | — | — | saiu do jogo (RetiredParts): não vende |
| `rear_ornament_metal` | Leque metálico traseiro | rear_ornament | clássica | 20 | — | — | saiu do jogo (RetiredParts): não vende |
| `roof_light_frame_halo` | Moldura neon de teto | roof_frame | clássica | 22 | — | — | saiu do jogo (RetiredParts): não vende |
| `marker_crown_dx` | Coroa de lanternas de ônibus | roof_lights | clássica | 26 | — | — | saiu do jogo (RetiredParts): não vende |
| `roof_lights_crown` | Coroa de faróis de teto | roof_lights | clássica | 30 | — | — | saiu do jogo (RetiredParts): não vende |
| `roof_lights_row` | Fileira de luzes de teto | roof_lights | clássica | 15 | — | — | saiu do jogo (RetiredParts): não vende |
| `roof_marker_small_lamps` | Lanternas pequenas de teto | roof_lights | clássica | 10 | — | — | saiu do jogo (RetiredParts): não vende |
| `antenna_decor_mount` | Antenas decorativas | roof_ornament | clássica | 8 | — | — | saiu do jogo (RetiredParts): não vende |
| `fumi_wing` | Aerofólio de teto | roof_wing | clássica | 12 | — | — | saiu do jogo (RetiredParts): não vende |
| `jac_toolbox` | Caixa de ferramentas | side_box | clássica | 6 | — | — | saiu do jogo (RetiredParts): não vende |
| `kw_fuel_tank` | Tanque cromado americano | side_box | clássica | 14 | — | — | saiu do jogo (RetiredParts): não vende |
| `side_box_decor` | Caixa lateral decorativa | side_box | clássica | 10 | — | — | saiu do jogo (RetiredParts): não vende |
| `side_ornament_wave` | Ornamento de ondas | side_ornament | clássica | 16 | — | — | saiu do jogo (RetiredParts): não vende |
| `side_bumper_dx` | Estrutura lateral cromada | saias | clássica | 30 | — | — | saiu do jogo (RetiredParts): não vende |
| `skirt_chrome` | Saia cromada | saias | clássica | 15 | — | — | saiu do jogo (RetiredParts): não vende |
| `skirt_light_bar` | Saia com barra de luz | saias | clássica | 25 | — | — | saiu do jogo (RetiredParts): não vende |
| `side_trim_set` | Frisos laterais | side_trim | clássica | 8 | — | — | saiu do jogo (RetiredParts): não vende |
| `underglow_neon_dx` | Neon de chão (underglow) | neon de chão | clássica | 20 | — | — | saiu do jogo (RetiredParts): não vende |
| `kw_visor` | Para-sol cromado com lanternas | viseira | clássica | 16 | — | — | saiu do jogo (RetiredParts): não vende |
| `visor_basic` | Quebra-sol simples | viseira | clássica | 5 | — | — | saiu do jogo (RetiredParts): não vende |
| `visor_gold_lights` | Quebra-sol com luzes | viseira | clássica | 20 | — | — | saiu do jogo (RetiredParts): não vende |
<!-- /CATALOGO -->
