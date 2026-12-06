# Corrida intensa: resultado medido (T-604 etapa 1; T-606 etapa 2: Fácil −5%, rivais leves, vozes)

Estado: **simulação pronta atrás de 4 interruptores DESLIGADOS** (`ritmo_disputa`, `rivais_adaptativos`,
`chefes_personalidade`, `dificuldade_ajustavel`). Desligados, a corrida é a de antes, bit a bit.
Desenho aprovado: `docs/CORRIDA_E_CHEFES.md`. Números: `docs/BALANCEAMENTO.md` (seção T-604).

## Como foi medido (reproduzível)

- Ferramenta: `game/tools_dev/race_intensity_t601.gd` (headless, sementes fixas 7001…, 1 × 1 contra o chefe da fase ou o rival
  da rota, trânsito e eventos da rota, Oficina desligada, caminhão de fábrica do jogador, dificuldade Normal).
- "Antes" = interruptores desligados (é o jogo de hoje; confere com a T-601: f06 semente 7001 = 428,7 m / 200,5 s).
- "Depois" = `--eco=p32` (os 4 interruptores ligados). Assistência numérica: nenhuma (coluna `assist_s` = 0 sempre).
- Piloto de referência: "forte" (pé no fundo, curva 10% acima da segura, desvia do trânsito na hora). Com
  `--forte-draft` ele também **cola no vácuo do rival (8 m) antes de sair para passar**, como um humano faria. Sem isso,
  com caminhões iguais, o bot-jogador fica pendurado a 30–60 m atrás do rival a corrida inteira e nunca tenta passar
  (a medição viraria "quem saiu na frente na largada").
- Resumo: `python -I docs/corrida/resumo_t604.py ARQ.csv [--por=fase|estilo|chefe]`. Os CSV desta etapa estão em
  `docs/corrida/t604/`.
- Definições (iguais às da T-601): contato = até 30 m; corrida morta = mais de 100 m por 10 s ou mais; "evento" (v1) =
  ultrapassagem, troca de liderança, quase-batida, batida, lado a lado, fechada, espelho, corte, Passing que assusta,
  entrar em contato; "v2" soma os movimentos novos do rival (defender/atacar) a menos de 30 m.
- Limitação conhecida do bot-jogador (também no "antes"): às vezes ele cai no acostamento encostado num obstáculo e fica
  parado (a 2 km/h) até estourar o prazo; a linha aparece como "prazo" e distância de 5–7 km. Um humano esterçaria para
  sair. Exemplo: f02 semente 7002 (`--seed-from=1 --seeds=1 --stages=f02` reproduz, com traço de distância).

## Como testar no PC

1. Abra o projeto `game/` no Godot e rode com F5 (build de teste: a aba Avançado só aparece assim).
2. Opções > Avançado > "Economia nova (teste)": ligue **Corrida intensa: rivais lutam até o fim**, **Rivais aprendem o seu
   jeito de correr**, **Chefes com personalidade e o caminhão que aparece na tela** e **Dificuldade dos rivais vale para
   todos**. (Ou rode com `-- --eco=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel`.)
   A dificuldade continua em Opções > Controles > "Dificuldade dos chefes" (Fácil / Normal / Difícil).
3. Campanha > fase 1 (Daigo). No painel Output aparece `CHEFE_T604 boss_kanto_02 nivel=1 massa=... pecas_kg=...`.
4. O que deve acontecer na pista:
   - chegando por trás dele, o Daigo **fecha a porta uma vez** (entra na sua faixa); troque de faixa de novo e passe;
   - quando ele está atrás, ele **cola no seu vácuo**, dá **seta antes** de sair para atacar e, se você passar, ele
     **tenta voltar** (Recuperar) em vez de sumir;
   - se você abrir muita vantagem jogando bem, ele não é puxado de volta: a vitória é sua;
   - fase 4 (Ren): o Canter pequeno troca de faixa sozinho e contorna bem, mas erra quando você cola atrás e sai voando
     num encostão.
5. Desligue os interruptores e jogue a mesma fase: deve ser a corrida de antes.

## Resultado 1: jogador forte (referência humana) × chefe, 12 fases × 6 sementes

Antes = interruptores desligados; depois = os 4 ligados. Mesmo piloto (`forte --forte-draft`), mesmas sementes
7001–7006, dificuldade Normal. Metas da proposta entre colchetes. "Contato recuperado" só existe no depois (a T-601 não media).

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| f01 Daigo N1 | 6 | 17% → 33% | 0 → 48 | 68% → 39% | 6 → 14 | 69 → 69 | 8 de 14 | 0 |
| f02 Reika Nakamura N1 | 6 | 50% → 67% | 65 → 67 | 45% → 39% | 13 → 15 | 87 → 74 | 9 de 14 | 0 |
| f03 Takeshi N1 | 6 | 50% → 17% | 97 → 120 | 18% → 21% | 24 → 23 | 100 → 90 | 9 de 14 | 0 |
| f04 Ren N1 | 6 | 33% → 83% | 16 → 43 | 78% → 37% | 6 → 15 | 45 → 93 | 7 de 12 | 0 |
| f05 Miyuki N1 | 6 | 33% → 50% | 87 → 119 | 40% → 22% | 12 → 24 | 87 → 118 | 8 de 14 | 0 |
| f06 Daigo N2 | 6 | 100% → 100% | 194 → 89 | 5% → 44% | 64 → 12 | 137 → 102 | 2 de 7 | 0 |
| f07 Takeshi N2 | 6 | 83% → 67% | 142 → 131 | 9% → 24% | 53 → 22 | 89 → 89 | 9 de 15 | 0 |
| f08 Reika Nakamura N2 | 6 | 67% → 50% | 123 → 23 | 21% → 69% | 43 → 7 | 121 → 54 | 8 de 11 | 0 |
| f09 Ren N2 | 6 | 100% → 67% | 207 → 29 | 5% → 44% | 79 → 14 | 170 → 57 | 8 de 11 | 0 |
| f10 Miyuki N2 | 6 | 83% → 50% | 148 → 70 | 10% → 39% | 42 → 13 | 116 → 53 | 13 de 19 | 0 |
| f11 Renji N1 | 6 | 83% → 33% | 144 → 103 | 12% → 47% | 48 → 13 | 116 → 88 | 6 de 12 | 0 |
| f12 Daichi N1 | 6 | 100% → 17% | 254 → 57 | 4% → 50% | 87 → 12 | 173 → 113 | 6 de 11 | 0 |
| **todas** | 72 | 67% → 53% | 123 → 75 | 26% → 40% | 40 → 15 | 109 → 83 | 93 de 154 | 0 |

Por chefe e nível:

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| Daigo N1 | 6 | 17% → 33% | 0 → 48 | 68% → 39% | 6 → 14 | 69 → 69 | 8 de 14 | 0 |
| Reika Nakamura N1 | 6 | 50% → 67% | 65 → 67 | 45% → 39% | 13 → 15 | 87 → 74 | 9 de 14 | 0 |
| Takeshi N1 | 6 | 50% → 17% | 97 → 120 | 18% → 21% | 24 → 23 | 100 → 90 | 9 de 14 | 0 |
| Ren N1 | 6 | 33% → 83% | 16 → 43 | 78% → 37% | 6 → 15 | 45 → 93 | 7 de 12 | 0 |
| Miyuki N1 | 6 | 33% → 50% | 87 → 119 | 40% → 22% | 12 → 24 | 87 → 118 | 8 de 14 | 0 |
| Daigo N2 | 6 | 100% → 100% | 194 → 89 | 5% → 44% | 64 → 12 | 137 → 102 | 2 de 7 | 0 |
| Takeshi N2 | 6 | 83% → 67% | 142 → 131 | 9% → 24% | 53 → 22 | 89 → 89 | 9 de 15 | 0 |
| Reika Nakamura N2 | 6 | 67% → 50% | 123 → 23 | 21% → 69% | 43 → 7 | 121 → 54 | 8 de 11 | 0 |
| Ren N2 | 6 | 100% → 67% | 207 → 29 | 5% → 44% | 79 → 14 | 170 → 57 | 8 de 11 | 0 |
| Miyuki N2 | 6 | 83% → 50% | 148 → 70 | 10% → 39% | 42 → 13 | 116 → 53 | 13 de 19 | 0 |
| Renji N1 | 6 | 83% → 33% | 144 → 103 | 12% → 47% | 48 → 13 | 116 → 88 | 6 de 12 | 0 |
| Daichi N1 | 6 | 100% → 17% | 254 → 57 | 4% → 50% | 87 → 12 | 173 → 113 | 6 de 11 | 0 |
| **todas** | 72 | 67% → 53% | 123 → 75 | 26% → 40% | 40 → 15 | 109 → 83 | 93 de 154 | 0 |

## Resultado 2: os 7 estilos de pilotagem × chefe, 12 fases × 3 sementes (252 corridas)

Antes = `docs/corrida/intensidade_chefes_atual.csv` (T-601, igual bit a bit ao jogo de hoje); depois = `--eco=p32`.
Os 7 estilos são bots mais fracos que um humano (cada um repete um vício: só esquerda, freia tarde, foge...).

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| limpo | 36 | 47% → 3% | 93 → 106 | 14% → 15% | 48 → 33 | 129 → 114 | 19 de 51 | 0 |
| agressivo | 36 | 72% → 42% | 123 → 81 | 16% → 22% | 41 → 31 | 128 → 109 | 32 de 66 | 0 |
| defensivo | 36 | 25% → 6% | 91 → 121 | 14% → 17% | 45 → 35 | 130 → 132 | 14 de 49 | 0 |
| esquerda | 36 | 42% → 0% | 107 → 115 | 12% → 12% | 43 → 41 | 133 → 141 | 13 de 49 | 0 |
| freia_tarde | 36 | 56% → 14% | 123 → 70 | 21% → 30% | 37 → 24 | 102 → 96 | 35 de 65 | 0 |
| buzina_farol | 36 | 58% → 17% | 124 → 84 | 13% → 20% | 53 → 31 | 130 → 120 | 24 de 54 | 0 |
| foge | 36 | 50% → 11% | 121 → 74 | 12% → 17% | 46 → 33 | 126 → 111 | 20 de 55 | 0 |
| **todas** | 252 | 50% → 13% | 112 → 93 | 15% → 19% | 45 → 33 | 126 → 117 | 157 de 389 | 0 |

Por fase (média dos 7 estilos):

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| f01 Daigo N1 | 21 | 19% → 14% | 55 → 71 | 21% → 20% | 25 → 26 | 118 → 140 | 6 de 25 | 0 |
| f02 Reika Nakamura N1 | 21 | 14% → 10% | 64 → 69 | 25% → 25% | 21 → 23 | 104 → 99 | 21 de 40 | 0 |
| f03 Takeshi N1 | 21 | 33% → 24% | 125 → 104 | 17% → 24% | 24 → 21 | 93 → 86 | 16 de 35 | 0 |
| f04 Ren N1 | 21 | 24% → 5% | 63 → 83 | 20% → 13% | 29 → 48 | 142 → 136 | 6 de 24 | 0 |
| f05 Miyuki N1 | 21 | 19% → 19% | 124 → 109 | 18% → 23% | 26 → 27 | 109 → 98 | 20 de 40 | 0 |
| f06 Daigo N2 | 21 | 81% → 10% | 116 → 49 | 9% → 21% | 74 → 26 | 157 → 125 | 9 de 28 | 0 |
| f07 Takeshi N2 | 21 | 48% → 10% | 142 → 124 | 13% → 18% | 65 → 26 | 119 → 91 | 24 de 44 | 0 |
| f08 Reika Nakamura N2 | 21 | 62% → 19% | 116 → 59 | 13% → 30% | 43 → 19 | 103 → 87 | 15 de 32 | 0 |
| f09 Ren N2 | 21 | 86% → 5% | 116 → 103 | 8% → 8% | 69 → 77 | 157 → 169 | 7 de 26 | 0 |
| f10 Miyuki N2 | 21 | 52% → 33% | 95 → 103 | 19% → 21% | 31 → 23 | 87 → 74 | 18 de 39 | 0 |
| f11 Renji N1 | 21 | 71% → 10% | 155 → 111 | 11% → 16% | 49 → 35 | 127 → 117 | 12 de 32 | 0 |
| f12 Daichi N1 | 21 | 90% → 0% | 169 → 132 | 6% → 13% | 79 → 39 | 190 → 188 | 3 de 24 | 0 |
| **todas** | 252 | 50% → 13% | 112 → 93 | 15% → 19% | 45 → 33 | 126 → 117 | 157 de 389 | 0 |

## Resultado 3: rivais comuns das rotas de frete, 7 estilos × 3 rotas × 3 sementes

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| kanto_1_coast | 21 | 76% → 43% | 127 → 112 | 15% → 24% | 36 → 31 | 100 → 95 | 32 de 52 | 0 |
| kanto_2_viaduct | 21 | 43% → 38% | 117 → 126 | 21% → 19% | 35 → 39 | 116 → 125 | 34 de 54 | 0 |
| kanto_3_mountain | 21 | 48% → 43% | 50 → 40 | 35% → 34% | 33 → 33 | 108 → 104 | 9 de 29 | 0 |
| **todas** | 63 | 56% → 41% | 98 → 93 | 23% → 25% | 35 → 34 | 108 → 108 | 75 de 135 | 0 |

Por estilo:

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| limpo | 9 | 56% → 22% | 92 → 95 | 23% → 26% | 29 → 36 | 94 → 102 | 8 de 15 | 0 |
| agressivo | 9 | 89% → 78% | 133 → 83 | 15% → 29% | 46 → 29 | 135 → 95 | 14 de 23 | 0 |
| defensivo | 9 | 56% → 11% | 117 → 123 | 13% → 17% | 58 → 50 | 125 → 130 | 8 de 16 | 0 |
| esquerda | 9 | 22% → 11% | 97 → 98 | 21% → 23% | 31 → 33 | 119 → 114 | 10 de 19 | 0 |
| freia_tarde | 9 | 44% → 33% | 91 → 84 | 32% → 29% | 22 → 27 | 70 → 97 | 13 de 22 | 0 |
| buzina_farol | 9 | 78% → 56% | 82 → 88 | 28% → 22% | 29 → 34 | 106 → 110 | 12 de 21 | 0 |
| foge | 9 | 44% → 78% | 73 → 76 | 30% → 25% | 28 → 31 | 110 → 108 | 10 de 19 | 0 |
| **todas** | 63 | 56% → 41% | 98 → 93 | 23% → 25% | 35 → 34 | 108 → 108 | 75 de 135 | 0 |

## Resultado 4: a opção Fácil (7 estilos, 252 corridas, mesmos interruptores)

Normal → Fácil, por chefe:

| Grupo | Corridas | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos [15–25] | Maior trecho sem evento (s) [≤ 40] | Contato recuperado (depois) | Assistência |
|---|---|---|---|---|---|---|---|---|
| Daigo N1 | 21 | 14% → 10% | 71 → 48 | 20% → 21% | 26 → 29 | 140 → 116 | 7 de 26 | 0 |
| Reika Nakamura N1 | 21 | 10% → 19% | 69 → 73 | 25% → 28% | 23 → 22 | 99 → 98 | 21 de 37 | 0 |
| Takeshi N1 | 21 | 24% → 24% | 104 → 107 | 24% → 20% | 21 → 28 | 86 → 104 | 19 de 36 | 0 |
| Ren N1 | 21 | 5% → 14% | 83 → 63 | 13% → 14% | 48 → 61 | 136 → 140 | 12 de 31 | 0 |
| Miyuki N1 | 21 | 19% → 10% | 109 → 129 | 23% → 16% | 27 → 29 | 98 → 101 | 14 de 35 | 0 |
| Daigo N2 | 21 | 10% → 29% | 49 → 47 | 21% → 20% | 26 → 33 | 125 → 117 | 13 de 33 | 0 |
| Takeshi N2 | 21 | 10% → 5% | 124 → 134 | 18% → 14% | 26 → 36 | 91 → 111 | 14 de 34 | 0 |
| Reika Nakamura N2 | 21 | 19% → 29% | 59 → 51 | 30% → 37% | 19 → 15 | 87 → 78 | 26 de 38 | 0 |
| Ren N2 | 21 | 5% → 5% | 103 → 119 | 8% → 7% | 77 → 80 | 169 → 168 | 4 de 24 | 0 |
| Miyuki N2 | 21 | 33% → 0% | 103 → 91 | 21% → 20% | 23 → 26 | 74 → 95 | 24 de 44 | 0 |
| Renji N1 | 21 | 10% → 14% | 111 → 121 | 16% → 21% | 35 → 28 | 117 → 122 | 19 de 40 | 0 |
| Daichi N1 | 21 | 0% → 10% | 132 → 151 | 13% → 15% | 39 → 46 | 188 → 170 | 6 de 26 | 0 |
| **todas** | 252 | 13% → 14% | 93 → 94 | 19% → 19% | 33 → 36 | 117 → 118 | 179 de 404 | 0 |

## Etapa 2 (T-606): Fácil −5%, peças leves dos rivais comuns e vozes da disputa

Decisões do Marco de 2026-12-04 (1 e 4). Mesmos interruptores, mesma ferramenta, CSV em `docs/corrida/t606/`.

**Fácil: motor do chefe −4% → −5%** (`DisputeRules.boss_power_diff[0]`; Normal, Difícil e Chefão iguais), 7 estilos × 12
fases × 3 sementes (252 corridas, `facil/`):

| Comparação | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos | Maior trecho sem evento (s) |
|---|---|---|---|---|---|
| Fácil −4% → Fácil −5% | 14% → 14% | 94 → 87 | 19% → 21% | 36 → 34 | 118 → 114 |
| Normal → Fácil −5% | 13% → 14% | 93 → 87 | 19% → 21% | 33 → 34 | 117 → 114 |

Leitura: como já se via na etapa 1, 1% de motor quase não muda o resultado. O que decide é curva e risco. A
pergunta continua aberta (ver PRECISA DECISÃO da T-606).

**Rivais comuns: peças decorativas pesando como as do jogador** (`RaceAISetup.match_parts_weight`, a mesma conta dos chefes;
vale com `ritmo_disputa` ligado; bots do servidor online não mudam), 7 estilos × 3 rotas × 3 sementes (63 corridas, `rivais/`):

| Rota | Vitória do jogador | Corrida morta (s) | Em contato | s entre eventos | Maior trecho sem evento (s) |
|---|---|---|---|---|---|
| kanto_1_coast (rival_coast) | 43% → 62% | 112 → 101 | 24% → 26% | 31 → 22 | 95 → 91 |
| kanto_2_viaduct (rival_urban) | 38% → 24% | 126 → 144 | 19% → 19% | 39 → 35 | 125 → 132 |
| kanto_3_mountain (Daigo N1) | 43% → 24% | 40 → 40 | 34% → 32% | 33 → 26 | 104 → 99 |
| **todas** | 41% → 37% | 93 → 95 | 25% → 25% | 34 → 28 | 108 → 107 |

Leitura: a disputa fica mais frequente (um evento a cada 34 → 28 s), a corrida morta não cai. Com 21 corridas por rota cada
vitória vale ~5 pontos: as diferenças por rota são ruído grande.

**Vozes da disputa** (3 estilos × 12 fases × 1 semente = 36 corridas com a fiação nova, `vozes/`): 12,5 falas por corrida
(etapa 1: 10,7), 22% delas das situações novas. Mais frequentes: "percebi o seu jeito" (adapt: 70), fechar a porta (Daigo e
outros: 10), sumir do retrovisor (Reika Nakamura: 6), buzina (9), segunda fase do Daichi (3, sempre na f12). Raras porque
dependem de você errar ou encostar: chase_start 2, risk_taken 1, recovered_contact 0, punish_error 0, shove_given 0 (os
testes provam que cada uma toca quando a situação acontece). A voz nunca muda a corrida (teste compara o traço).

Áudio das 64 falas novas (7 chefes × 9 + a 2ª buzina do Daichi): duração média 2,1 s (máx 3,4 s), volume falado médio
−17,4 dBFS (igual às falas antigas), pico máximo −0,8 dBFS. Mais longas que o alvo: Daigo horn_1 3,2 s, Ren chase_2
3,4 s e sign_2 3,2 s, Daichi sign_2 3,0 s (Daichi sign_2 também 2,7 dB mais baixa). Créditos ElevenLabs: saldo 21.854 →
20.141 (1.713 gastos).

## Gráficos

- `docs/corrida/t604/t604_fases.png`: corrida morta e maior trecho sem evento por fase, antes × depois (jogador forte).
- `docs/corrida/t604/t604_distancia_f01.png`, `_f06`, `_f11`, `_f12`: distância jogador − chefe ao longo da corrida,
  semente 7001. Exemplo f12 (Daichi): antes o jogador abria 450 m e a corrida morria; depois os dois andam colados por
  110 s, o jogador passa, o Daichi retoma, abre 150 m e o jogador volta a 20 m no fim (perde por 29 m).
- Gerar de novo: `python -I docs/corrida/graficos_t604.py`. CSV: `docs/corrida/t604/` (`antes`, `depois` = jogador forte;
  `estilos` = 7 estilos Normal; `facil` = 7 estilos Fácil; `rivais` = rivais comuns).

## O que a medição mostra (honesto)

1. **Corrida morta caiu e a disputa voltou, sem assistência**: com o jogador forte, corrida morta 123 → 75 s (−39%),
   tempo em contato 26% → 40%, um evento a cada 40 → **15 s** (meta 15–25: atingida), contato perdido e recuperado em
   93 de 154 vezes (maioria). Assistência numérica: 0 s em todas as corridas medidas.
2. **Meta "nenhum trecho de mais de 40 s sem disputa" NÃO atingida**: o maior trecho caiu 109 → 83 s (forte) e 126 → 117 s
   (7 estilos), mas ainda passa de 40 s. Os trechos longos são quando um dos dois abre 60–250 m numa sequência de curvas:
   com caminhões iguais e sem trapaça, quem ficou para trás só volta pelo vácuo, pelo trânsito ou por erro. A saída já
   aprovada (pergunta 3) é **trânsito fixo por trecho na rota** (igual para todos); não foi feita nesta etapa.
3. **Curva de dificuldade (Normal)**:
   - **Daichi é o mais difícil nas duas medições**: o forte vence 17% (o menor junto com o Takeshi N1) e os 7 estilos 0%.
     Renji vem logo atrás (forte 33%, estilos 10%).
   - **N2 mais difícil que N1**: nos 7 estilos vale para Daigo (14 → 10%), Takeshi (24 → 10%) e Ren (5 → 5%), mas NÃO para
     Reika Nakamura (10 → 19%) nem Miyuki (19 → 33%). Com o forte o sinal se inverte em vários chefes (Daigo N1 33% ×
     N2 100%): a fase 6 é outro trecho da serra, mais longo e com mais curvas, onde o forte (10% acima da curva segura)
     abre distância. Com 6 sementes cada vitória vale 17 pontos: é ruído grande.
   - **Bot não substitui o Marco jogando**: os números de cada chefe estão num arquivo só (`tools/gen_ai_data_t604.py`)
     para o ajuste da etapa 3.
4. **Os 7 estilos (bots mais fracos que um humano) passaram a perder muito mais** (50% → 13%): o chefe não carrega mais
   1,5 t de peças (pergunta 6), pisa até 100% do caminhão dele, defende e ataca com seta. Quem pilota bem continua vencendo
   (forte 53%) e vence disputando.
5. **O Fácil quase não muda nada** (7 estilos: 13% → 14% de vitória). O Fácil só mexe em decisões (risco 0, erro ×1,6,
   reação 0,7 s, persistência 60%, adaptação desligada, motor −4%) e o chefe que está NA FRENTE corre no ritmo dele de
   hoje (`BossTuning`: 95% no Fácil, 99% no Normal), que quase nunca é o limite (as fases chegam a ~108 km/h, o limitador
   está em ~135). Ver PRECISA DECISÃO na entrega.
6. **Rivais comuns das rotas de frete quase não mudaram** (corrida morta 98 → 93 s, contato 23% → 25%, vitória 56% → 41%):
   o caminhão deles continua com as peças pesando mais que as do jogador (a regra "peças pesando igual" da pergunta 6 foi
   aprovada só para os chefes).

## Custo no processador (PC, sem outro Godot aberto)

`sim12_cost_t601.gd -- --kinds=hoje,p32`, 3601 ticks (2 min a 30 por segundo), CSV `docs/corrida/t604/custo_sim12_t604.csv`.

| Rota | Bots | IA hoje (média / p99, µs por tick) | IA com os interruptores (média / p99) | Tick inteiro hoje → depois (média) |
| --- | --- | --- | --- | --- |
| kanto_1_coast | 12 | 853 / 1057 | 1261 / 1565 | 2456 → 2866 µs |
| kanto_2_viaduct | 12 | 862 / 1053 | 1298 / 1592 | 2747 → 3166 µs |
| kanto_3_mountain | 12 | 852 / 1062 | 1264 / 1540 | 2799 → 3208 µs |
| kanto_3_mountain | 3 | 217 / 268 | 341 / 425 | 1026 → 1162 µs |

O cérebro custa ~35 µs por bot por tick (+0,4 ms no tick com 12 bots, de 33 ms disponíveis). Os picos de 30–60 ms
aparecem nos dois casos (sistema operacional), não são do cérebro. No celular deve ser 3–5× mais lento: ainda ~1 ms
por tick na corrida offline (1 chefe + poucos rivais); o servidor (12 bots) roda no PC/Linux.

## T-621 · Etapa 3: ajuste fino pela medição, trânsito fixo e interruptores ligados (2026-12-06)

Ferramenta: `game/tools_dev/race_intensity_t601.gd` (`--eco=p32`, Oficina desligada), resumo
`python -I docs/corrida/resumo_t621.py`. CSVs: `docs/corrida/t621/antes/` (Difícil, código antigo) e `docs/corrida/t621/depois/`
(código final, com os grupos das rotas). As linhas "antes" do Normal e do Fácil são as da T-604/T-606 (o código antigo
reproduz esses CSVs bit a bit, conferido). Os pilotos são bots: só o "forte" (com `--forte-draft`) ataca de verdade.

**Resumo honesto**

1. **Meta ≤ 40 s sem disputa: NÃO fechou.** O maior trecho sem evento ficou igual (forte Normal 83 → 84 s; 7 estilos
   ~120–127 s). O trânsito fixo (pergunta 3) foi feito em dados, determinístico e igual no servidor, mas não aproxima os
   dois caminhões: um grupo lento atrasa os dois quase igual; só aproximaria se segurasse o líder até o outro chegar, e isso
   seria borracha. Testei 3 formatos (parede de 2 ônibus, escada, muro de 3); parede e muro custaram vitórias ao
   jogador (o chefe contorna melhor), a escada foi neutra e ficou (2–3 grupos por rota) para o Marco julgar jogando.
   Com a escada, os 7 estilos ganham mais (os bots fracos ultrapassam o chefe preso atrás do grupo) e o tempo em contato sobe.
2. **Erro achado e corrigido:** o chefe com IA de disputa apertava o jogador atravessando a faixa do meio na largada e batia na
   ilha do pedágio (z 150). No Difícil ele começa a apertar antes (5 s), por isso o **Difícil ficava mais fácil que o Normal**
   (7 estilos: 40% × 14% de vitória do jogador). Agora aperta uma faixa por vez e nunca para faixa fechada.
3. **Fácil ajuda de verdade agora** (só decisões): 7 estilos Fácil 48% → Normal 30% → Difícil 25%; só os botões do Fácil
   valem 31% → 48% (mesmo código, com e sem eles) e o forte no Fácil 69% → 78%.
4. **Curva dos chefes:** no Normal, 7 estilos N1 40% > N2 29% > Renji 14% > Daichi 0%; forte (6 sementes) N1 73% > N2 63%,
   Renji 58% e Daichi 33% com 12 sementes. Ainda há troca dentro do N2 por chefe (amostra pequena: 6 corridas por fase).
5. **Rivais comuns (frete):** ficaram mais difíceis (37% → 22%), quase tudo no Litoral (62% → 10%), onde os grupos caem perto
   do estreitamento e o rival contorna melhor. Ponto para o Marco conferir jogando.
6. Assistência numérica: 0 em todas as corridas.
7. **Regressão com os 6 interruptores ligados** (`flags.tres`, a–w, 1879 testes): as 17 falhas antigas + `campaign_t313`
   (falha igual desligado; vem das fotos novas dos rivais, T-617). Corrigidas: `finish_stop_t353` ×2 (o replay da T-611 mexe as
   rodas na tela de resultado: teste ajustado), `diary_t335` ×3 (o Diário com os chefes gravava a migração de ids no perfil:
   agora lê uma cópia; o teste conta só os trechos).

#### 1. Forte (bot que ataca, com vácuo), Normal, 6 sementes: antes (T-604) → depois

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| f01 Daigo N1 | 6 → 6 | 33% → 83% | +6.3 → +24.5 | 69 → 91 / 133 → 185 | 0/6 → 1/6 | 87 → 118 | 48 → 64 | 39% → 43% | 14 → 11 | 0 → 0 |
| f02 Reika Nakamura N1 | 6 → 6 | 67% → 50% | +19.5 → +14.0 | 74 → 72 / 106 → 170 | 1/6 → 2/6 | 98 → 67 | 67 → 40 | 39% → 56% | 15 → 11 | 0 → 0 |
| f03 Takeshi N1 | 6 → 6 | 17% → 50% | -1.3 → +2.1 | 90 → 117 / 175 → 225 | 1/6 → 0/6 | 114 → 129 | 120 → 118 | 21% → 29% | 23 → 21 | 0 → 0 |
| f04 Ren N1 | 6 → 6 | 83% → 100% | +24.3 → +30.0 | 93 → 64 / 168 → 122 | 1/6 → 1/6 | 96 → 80 | 43 → 48 | 37% → 46% | 15 → 13 | 0 → 0 |
| f05 Miyuki N1 | 6 → 6 | 50% → 83% | +8.1 → +24.9 | 118 → 81 / 214 → 128 | 0/6 → 0/6 | 146 → 130 | 119 → 135 | 22% → 24% | 24 → 25 | 0 → 0 |
| f06 Daigo N2 | 6 → 6 | 100% → 67% | +30.0 → +19.8 | 102 → 102 / 133 → 169 | 0/6 → 1/6 | 126 → 87 | 89 → 53 | 44% → 56% | 12 → 10 | 0 → 0 |
| f07 Takeshi N2 | 6 → 6 | 67% → 50% | +16.9 → +2.6 | 89 → 88 / 132 → 131 | 0/6 → 0/6 | 119 → 102 | 131 → 113 | 24% → 34% | 22 → 19 | 0 → 0 |
| f08 Reika Nakamura N2 | 6 → 6 | 50% → 50% | +14.5 → +14.9 | 54 → 49 / 85 → 85 | 3/6 → 3/6 | 53 → 45 | 23 → 21 | 69% → 66% | 7 → 10 | 0 → 0 |
| f09 Ren N2 | 6 → 6 | 67% → 67% | +19.6 → +2.7 | 57 → 85 / 85 → 210 | 1/6 → 0/6 | 70 → 102 | 29 → 53 | 44% → 46% | 14 → 14 | 0 → 0 |
| f10 Miyuki N2 | 6 → 6 | 50% → 83% | +10.6 → +24.3 | 53 → 87 / 71 → 155 | 1/6 → 0/6 | 86 → 88 | 70 → 93 | 39% → 36% | 13 → 22 | 0 → 0 |
| f11 Renji N1 | 6 → 6 | 33% → 83% | -10.8 → +22.8 | 88 → 68 / 166 → 110 | 0/6 → 0/6 | 119 → 71 | 103 → 57 | 47% → 50% | 13 → 14 | 0 → 0 |
| f12 Daichi N1 | 6 → 6 | 17% → 33% | +2.2 → +4.9 | 113 → 109 / 170 → 155 | 1/6 → 0/6 | 115 → 112 | 57 → 71 | 50% → 39% | 12 → 22 | 0 → 0 |
| **todas** | 72 → 72 | 53% → 67% | +11.7 → +15.6 | 83 → 84 / 214 → 225 | 9/72 → 8/72 | 102 → 94 | 75 → 72 | 40% → 44% | 15 → 16 | 0 → 0 |

#### 2. Efeito do trânsito fixo sozinho (forte, Normal, 3 sementes, código final): sem grupos → com grupos

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| N1 | 15 → 15 | 80% → 73% | +20.8 → +16.7 | 86 → 81 / 135 → 225 | 0/15 → 1/15 | 109 → 98 | 99 → 76 | 38% → 42% | 16 → 16 | 0 → 0 |
| N2 | 15 → 15 | 53% → 60% | +13.7 → +6.1 | 73 → 89 / 139 → 210 | 1/15 → 2/15 | 91 → 88 | 62 → 66 | 44% → 46% | 14 → 15 | 0 → 0 |
| Renji | 3 → 3 | 33% → 67% | -29.0 → +15.5 | 141 → 58 / 179 → 70 | 0/3 → 0/3 | 196 → 41 | 172 → 28 | 26% → 62% | 19 → 9 | 0 → 0 |
| Daichi | 3 → 3 | 67% → 33% | +18.2 → +3.2 | 123 → 104 / 155 → 154 | 0/3 → 0/3 | 177 → 123 | 66 → 82 | 21% → 29% | 28 → 28 | 0 → 0 |
| **todas** | 36 → 36 | 64% → 64% | +13.5 → +11.0 | 88 → 84 / 179 → 225 | 1/36 → 3/36 | 114 → 91 | 87 → 68 | 37% → 44% | 17 → 16 | 0 → 0 |

#### 3. Padrões de grupo testados (forte, Normal, 2 sementes, antes do conserto do pedágio): sem → parede (ele) → escada (xad) → muro (tam)

| **todas** | 24 → 24 → 24 → 24 | 50% → 17% → 50% → 21% | +8.4 → -6.9 → +4.6 → -7.3 | 90 → 103 → 98 → 114 / 168 → 283 → 247 → 268 | 2/24 → 0/24 → 1/24 → 0/24 | 105 → 96 → 114 → 103 | 78 → 79 → 87 → 81 | 39% → 52% → 39% → 51% | 15 → 17 → 17 → 15 | 0 → 0 → 0 → 0 |

#### 4. Os 7 estilos, 1 semente (7001), por dificuldade: antes Fácil → Normal → Difícil (código antigo)

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| N1 | 35 → 35 → 35 | 9% → 14% → 43% | -3.9 → -2.0 → +9.3 | 115 → 118 → 107 / 228 → 225 → 228 | 0/35 → 0/35 → 0/35 | 142 → 143 → 130 | 74 → 91 → 85 | 20% → 21% → 21% | 37 → 31 → 45 | 0 → 0 → 0 |
| N2 | 35 → 35 → 35 | 20% → 17% → 43% | +1.0 → -0.9 → +5.4 | 104 → 119 → 117 / 243 → 251 → 251 | 2/35 → 0/35 → 0/35 | 121 → 136 → 141 | 66 → 72 → 102 | 27% → 21% → 19% | 34 → 37 → 46 | 0 → 0 → 0 |
| Renji | 7 → 7 → 7 | 0% → 14% → 14% | -7.7 → -4.6 → -2.1 | 94 → 119 → 82 / 119 → 158 → 146 | 0/7 → 0/7 → 0/7 | 165 → 141 → 109 | 115 → 83 → 91 | 17% → 20% → 32% | 27 → 39 → 25 | 0 → 0 → 0 |
| Daichi | 7 → 7 → 7 | 29% → 0% → 43% | +4.1 → -6.1 → +9.4 | 186 → 217 → 105 / 292 → 292 → 149 | 0/7 → 0/7 → 0/7 | 196 → 252 → 127 | 94 → 142 → 57 | 15% → 10% → 30% | 59 → 50 → 22 | 0 → 0 → 0 |
| **todas** | 84 → 84 → 84 | 14% → 14% → 40% | -1.5 → -2.1 → +6.7 | 114 → 127 → 109 / 292 → 292 → 251 | 2/84 → 0/84 → 0/84 | 140 → 149 → 133 | 76 → 86 → 90 | 22% → 19% → 22% | 37 → 36 → 42 | 0 → 0 → 0 |

#### 5. Os 7 estilos, 1 semente, depois: Fácil → Normal → Difícil

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| N1 | 35 → 35 → 35 | 54% → 40% → 34% | +9.9 → +8.8 → +6.7 | 116 → 117 → 119 / 264 → 222 → 255 | 1/35 → 1/35 → 0/35 | 123 → 126 → 131 | 77 → 61 → 75 | 28% → 21% → 21% | 26 → 30 → 32 | 0 → 0 → 0 |
| N2 | 35 → 35 → 35 | 43% → 29% → 14% | +8.9 → -1.2 → -5.1 | 112 → 128 → 122 / 210 → 260 → 242 | 1/35 → 1/35 → 0/35 | 121 → 145 → 133 | 84 → 86 → 85 | 26% → 20% → 21% | 27 → 34 → 27 | 0 → 0 → 0 |
| Renji | 7 → 7 → 7 | 71% → 14% → 29% | +20.9 → -1.9 → +5.8 | 110 → 128 → 129 / 184 → 218 → 179 | 0/7 → 0/7 → 0/7 | 125 → 123 → 119 | 58 → 91 → 73 | 22% → 18% → 26% | 31 → 29 → 20 | 0 → 0 → 0 |
| Daichi | 7 → 7 → 7 | 14% → 0% → 29% | -1.3 → -4.9 → +3.7 | 176 → 174 → 161 / 254 → 304 → 253 | 0/7 → 0/7 → 0/7 | 173 → 160 → 157 | 109 → 102 → 87 | 21% → 16% → 26% | 37 → 62 → 30 | 0 → 0 → 0 |
| **todas** | 84 → 84 → 84 | 48% → 30% → 25% | +9.5 → +2.6 → +1.4 | 119 → 127 → 125 / 264 → 304 → 255 | 2/84 → 2/84 → 0/84 | 126 → 137 → 133 | 81 → 77 → 80 | 26% → 20% → 22% | 28 → 34 → 29 | 0 → 0 → 0 |

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| limpo | 12 → 12 → 12 | 33% → 25% → 8% | -0.0 → -5.1 → -7.6 | 125 → 128 → 144 / 254 → 210 → 255 | 0/12 → 0/12 → 0/12 | 130 → 142 → 145 | 99 → 87 → 86 | 23% → 15% → 18% | 34 → 37 → 34 | 0 → 0 → 0 |
| agressivo | 12 → 12 → 12 | 83% → 58% → 42% | +24.7 → +14.2 → +9.2 | 114 → 144 → 113 / 210 → 260 → 238 | 0/12 → 0/12 → 0/12 | 131 → 143 → 130 | 106 → 92 → 93 | 31% → 21% → 24% | 20 → 29 → 23 | 0 → 0 → 0 |
| defensivo | 12 → 12 → 12 | 50% → 8% → 33% | +9.1 → -4.0 → +4.4 | 127 → 162 → 123 / 184 → 304 → 239 | 0/12 → 0/12 → 0/12 | 134 → 185 → 142 | 64 → 97 → 68 | 23% → 15% → 24% | 32 → 47 → 34 | 0 → 0 → 0 |
| esquerda | 12 → 12 → 12 | 17% → 8% → 8% | -0.1 → -1.1 → -5.6 | 156 → 134 → 144 / 264 → 221 → 242 | 0/12 → 0/12 → 0/12 | 158 → 164 → 171 | 102 → 79 → 99 | 18% → 16% → 15% | 41 → 43 → 38 | 0 → 0 → 0 |
| freia_tarde | 12 → 12 → 12 | 67% → 33% → 25% | +18.2 → +5.6 → +5.3 | 80 → 93 → 102 / 139 → 176 → 206 | 2/12 → 2/12 → 0/12 | 89 → 84 → 114 | 62 → 55 → 70 | 40% → 36% → 26% | 16 → 18 → 21 | 0 → 0 → 0 |
| buzina_farol | 12 → 12 → 12 | 42% → 42% → 33% | +3.9 → +2.7 → +6.9 | 117 → 118 → 101 / 187 → 210 → 202 | 0/12 → 0/12 → 0/12 | 123 → 121 → 93 | 78 → 71 → 62 | 24% → 19% → 22% | 27 → 35 → 25 | 0 → 0 → 0 |
| foge | 12 → 12 → 12 | 42% → 33% → 25% | +10.6 → +5.9 → -2.4 | 114 → 113 → 144 / 185 → 205 → 253 | 0/12 → 0/12 → 0/12 | 119 → 119 → 135 | 54 → 61 → 82 | 25% → 18% → 24% | 23 → 30 → 26 | 0 → 0 → 0 |
| **todas** | 84 → 84 → 84 | 48% → 30% → 25% | +9.5 → +2.6 → +1.4 | 119 → 127 → 125 / 264 → 304 → 255 | 2/84 → 2/84 → 0/84 | 126 → 137 → 133 | 81 → 77 → 80 | 26% → 20% → 22% | 28 → 34 → 29 | 0 → 0 → 0 |

#### 6. Os botões do Fácil sozinhos (código final): Fácil sem os botões → com os botões

| **todas** | 84 → 84 | 31% → 48% | +4.4 → +9.5 | 123 → 119 / 313 → 264 | 1/84 → 2/84 | 124 → 126 | 74 → 81 | 23% → 26% | 33 → 28 | 0 → 0 |
| **todas** | 36 → 36 | 69% → 78% | +18.4 → +18.7 | 90 → 92 / 156 → 193 | 1/36 → 3/36 | 110 → 120 | 89 → 95 | 37% → 37% | 17 → 16 | 0 → 0 |

#### 7. Rivais comuns (frete), 3 sementes: antes (T-606) → depois

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| kanto_1_coast | 21 → 21 | 62% → 10% | +16.5 → +2.9 | 91 → 97 / 138 → 220 | 0/21 → 0/21 | 109 → 116 | 101 → 85 | 26% → 26% | 22 → 24 | 0 → 0 |
| kanto_2_viaduct | 21 → 21 | 24% → 38% | -4.4 → +7.5 | 132 → 111 / 256 → 222 | 0/21 → 0/21 | 170 → 129 | 144 → 113 | 19% → 29% | 35 → 29 | 0 → 0 |
| kanto_3_mountain | 21 → 21 | 24% → 19% | +2.9 → -0.2 | 99 → 117 / 184 → 193 | 0/21 → 0/21 | 109 → 127 | 40 → 66 | 32% → 23% | 26 → 30 | 0 → 0 |
| **todas** | 63 → 63 | 37% → 22% | +5.0 → +3.4 | 107 → 109 / 256 → 222 | 0/63 → 0/63 | 130 → 124 | 95 → 88 | 25% → 26% | 28 → 28 | 0 → 0 |
#### 8. Renji e Daichi com 12 sementes (forte, Normal, depois)

| Grupo | Corridas | Vitória | Margem média (s) | Maior trecho sem evento (média / pior) [≤ 40] | Corridas ≤ 40 s | Maior trecho sem contato (s) | Corrida morta (s) | Em contato | s entre eventos | Assist. |
|---|---|---|---|---|---|---|---|---|---|---|
| f11 Renji N1 | 12 | 58% | +15.4 | 66 / 110 | 1/12 | 77 | 62 | 48% | 15 | 0 |
| f12 Daichi N1 | 12 | 33% | +0.4 | 120 / 281 | 0/12 | 140 | 91 | 34% | 23 | 0 |
| **todas** | 24 | 46% | +7.9 | 93 / 281 | 1/24 | 108 | 77 | 40% | 19 | 0 |

