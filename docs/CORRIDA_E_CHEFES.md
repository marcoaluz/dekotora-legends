# Corrida intensa e chefes com personalidade: PROPOSTA (T-601, PROMPT 32 Parte 1)

> **APROVAÇÃO DO MARCO** (preencha; a Parte 2 só começa com isto preenchido)
>
> - Aprovado? ( ) sim, tudo (X) sim, com as mudanças abaixo ( ) não
> - Respostas às perguntas da seção 9: todas **como recomendado** (pergunta 2 = opção b; pergunta 7 = a + b), exceto 5 e 16 abaixo.
> - Mudanças pedidas (palavras do Marco, 2026-12-04):
>   - **Pergunta 5:** "cada chefe já está com caminhão diferente". Manter o caminhão que cada chefe JÁ usa no jogo hoje
>     (o que aparece na tela); a física passa a seguir esse caminhão (pergunta 4). Não trocar caminhões nem o texto da história.
>   - **Pergunta 16:** "pode fazer as vozes e fala junto". Textos e vozes novas juntos, não só legenda.
>   - **Níveis dos chefes:** "nível 1 é um pouco mais fácil que nível 2; apenas os dois últimos têm só nível 1, eles são
>     difíceis, e principalmente o último é o mais difícil de vencer". A curva de dificuldade dos chefes deve respeitar isso.
> - Data: 04 / 12 / 2026

Estado: **PROPOSTA**, nada disto está no jogo. Levantamento e medições: `docs/CORRIDA_ATUAL.md`. Ferramentas:
`game/tools_dev/*_t601.gd`. Dados e gráficos: `docs/corrida/`. Storyboard: `docs/corrida/storyboard_t601.png`.

## 0. Em uma página

- **A causa da corrida morta** é de IA, não de física: o rival não tem nenhum comportamento para **voltar** quando fica para
  trás (sem perseguir, sem vácuo, sem atacar) nem para **segurar** quando você chega (só o chefe, e só depois de passar).
  Somado ao pedal limitado (86–99%), à curva sempre "segura" e à espera atrás do trânsito, quem fica na frente vai embora.
- **A proposta** é um rival que **pilota melhor quando a disputa pede** (estados perseguir, vácuo, atacar, defender,
  recuperar, bloquear), com o **mesmo caminhão e a mesma física**, e que **observa o que você faz** (janela de 30 s, com
  teto e esquecimento). **Zero assistência numérica.**
- **Prova de conceito medida** (protótipo só de medição, `tools_dev/rival_proto_t601.gd`, seção 1.4): o rival **só volta quando o caminhão dele é equilibrado com o seu**. Com o chefe no seu nível e as peças pesando igual (configuração E), a corrida morta cai de 149 para **60 s**, o tempo em contato dobra (15% → 33%) e já temos **um evento a cada 17 s** (meta 15–25), sem nenhuma assistência. A IA "perseguir/vácuo" simples, sozinha, corta só ~30% nos rivais comuns e quase nada nos chefes. Falta ainda a meta de nenhum trecho > 40 s sem disputa (hoje 74 s na melhor configuração): é o trabalho da IA de ataque/defesa da Parte 2.
- **Chefes**: hoje os 7 são, na física, o mesmo caminhão de 12 m (o Canter do Ren é só desenho). Proposta: cada chefe corre
  com o **caminhão que aparece na tela** (perfil fixo por chefe) e com uma **assinatura de comportamento** reconhecível.
- **Momentos cinematográficos**: só câmera, som e vibração locais. A "câmera lenta" de 0,5–0,8 s **não pode** mexer no tempo
  da corrida (regra G e a sua decisão da T-594); proposta: câmera lenta **só no som e na câmera**, e câmera lenta de verdade
  **só no replay** da tela de resultado (pergunta 7).

## 1. (3a) Ritmo de disputa: o rival luta até o fim, por mérito

### 1.1 Estados (máquina simples, um por vez, legíveis na pista)

| Estado | Quando entra | O que faz (mesmos comandos de um jogador) | Como você percebe | Sai quando |
| --- | --- | --- | --- | --- |
| **Cruzeiro** | ninguém por perto (> 250 m) | ritmo do perfil (como hoje) | — | alguém entra no alcance |
| **Perseguir** | você está à frente, até 250 m (o que um piloto enxerga na estrada) **ou** pela posição na corrida (pergunta 2) | pedal até 100% do **próprio** caminhão, curva com a tolerância a risco do perfil (+0 a +8%), desvia do trânsito mais cedo | farol dele crescendo no retrovisor; ronco mais alto; fala "não foge" | encostou (→ Vácuo/Atacar) ou perdeu de vista |
| **Vácuo** | 8 a 60 m atrás de você, faixa vizinha livre | entra na sua faixa e cola (o vácuo é o da física, `race_sim.gd` 120–148) | ele some do seu retrovisor lateral e aparece no central; indicador de pressão | chegou a < 18 m (→ Atacar) |
| **Atacar** | < 18 m atrás, na sua faixa | liga o pisca e sai para passar (por dentro ou por fora, pelo lado que o modelo do jogador indica, 1.3) | **pisca + farol alto** 0,5 s antes (aviso legível); buzina se o perfil buzina | passou ou desistiu (fechado 2×) |
| **Defender** | você está até 30 m atrás dele | muda para a faixa em que você está (no máximo a cada 3 s, o tempo de você reagir), freia um pouco mais tarde na curva | pisca dele piscando para o seu lado; luz de freio tarde | você passou (→ Recuperar) ou ficou > 60 m |
| **Recuperar** | você acabou de passar | 5 s de "raiva": como Perseguir, com a tolerância a risco do perfil no máximo | buzina longa, fala `overtaken`/`retake` | voltou ao contato ou 5 s |
| **Bloquear** (só alguns perfis / chefes) | ele está na frente e você tenta passar (pisca) | fecha a faixa que você sinalizou (o "espelhar" de hoje) | o mesmo de hoje, com fala própria | você desistiu ou passou |

**O que muda em relação ao jogo de hoje:** hoje existem só Cruzeiro, um Duelo lado a lado (a menos de 16 m) e, no chefe, o
corte depois de passar. **Perseguir, Vácuo, Atacar, Defender e Recuperar não existem.**

### 1.2 Por que isto NÃO é "borracha" (regra C)

- O rival nunca passa da velocidade máxima, da aceleração, da frenagem nem da aderência do caminhão **dele**: o motor, o
  limitador e a física são os mesmos de qualquer caminhão. O que muda é a **decisão**: pisar fundo, arriscar mais na curva,
  sair de trás do trânsito sem esperar, procurar o vácuo. É o que um piloto humano faz quando está atrás.
- **Arriscar tem custo** (regra 3 adicional): passar da velocidade segura da curva é a mesma regra do jogador (raspa, perde
  tempo, pode escapar acima de +30%). Com erro sob pressão (1.5), um rival nervoso que persegue **erra mais**.
- O rival **não sabe** nada que você não saberia: só vê até 250 m à frente e 60 m atrás (retrovisor), a sua faixa, a sua
  seta, a sua luz de freio, a sua buzina e o seu farol. Nada do futuro (não lê o seu comando antes de ele acontecer: usa o
  estado do tick anterior, como um piloto).
- **Quem corre melhor vence.** Se você é mais rápido na curva e no trânsito e não erra, a distância cresce: o rival só volta
  se você errar, ficar preso ou ele achar o vácuo. A vantagem é **conquistada e exige atenção** (ele cola se você relaxar).

### 1.3 Itens (4) e (5) do prompt: vantagem legítima e disputa recriada

- **(4) Vantagem legítima:** o rival fica em Perseguir enquanto você estiver à vista (250 m). Passou disso, ele está em
  Cruzeiro no ritmo do perfil e **só volta por erro seu ou trânsito**. Não existe nada que o puxe de volta.
  **Variante medida (protótipo v2):** perseguir **pela posição na corrida** (o rival sabe que está em 2º, como você vê "1º/2º"
  no HUD), sem limite de visão, mas com teto de tempo (`persistence` do perfil). Corta mais a corrida morta nos rivais comuns
  (−29% contra −19% do v1 a 250 m, seção 1.4) e continua sem dar força extra: só decide pisar fundo. Os comportamentos que
  precisam **ver** você (vácuo, atacar, defender, adaptação) continuam limitados a 250 m à frente e 60 m atrás. Pergunta 2.
- **(5) Quando a distância passa do limite por muito tempo** (proposta, nenhuma trapaça):
  1. **Erro do rival à frente** (já é física): quando você está colado atrás dele, o "erro sob pressão" do perfil faz ele
     frear cedo demais ou abrir a curva (sempre dentro das regras dele). Legível: luz de freio, fumaça de pneu.
  2. **Janela de vácuo do trânsito**: o trânsito já vem em grupos (`RaceSim` + semente); **nada muda** no trânsito por causa
     da distância. A proposta é só a IA usar melhor o vácuo dos caminhões do trânsito (procurar a fila).
  3. **NÃO proponho** gerar trânsito lento na frente de quem está ganhando (seria manipular o mundo a favor de quem perde;
     seria percebido como trapaça). Se a medição da Parte 2 mostrar que ainda falta, a alternativa limpa é **trânsito fixo
     por trecho** na rota (o mesmo para todos, definido no `.tres` da rota), pergunta 3.
- **Assistência numérica: ZERO.** A medição (1.4) mostra que o contato volta **sem assistência** quando os caminhões são
  equilibrados (33% do tempo em contato, um evento a cada 17 s). Ainda não chega à meta dos 40 s; a decisão sobre
  assistência (regra C, 6 condições, desligada por padrão) só volta a você se a Parte 2, com a IA completa, medir que
  não chega (pergunta 3).

### 1.4 Prova de conceito (medida, não está no jogo)

`game/tools_dev/rival_proto_t601.gd` = o `BotDriver` de hoje + Perseguir/Vácuo/Atacar/Defender, **mesmo caminhão, mesma
física, nenhum número a mais na velocidade**. Medido com o "jogador forte" (curva +10%, desvia do trânsito na hora: a
referência de um humano bom), 12 fases × 3 sementes, flag da Oficina desligada e ligada:

| Configuração (jogador forte × chefe, 12 fases × 3 sementes) | Vitória do jogador | Dist. máx (média / pior) | Corrida morta | Em contato | s entre eventos [15–25] | Maior trecho sem evento (média / pior) [≤ 40] | Contato perdido → recuperado |
|---|---|---|---|---|---|---|---|
| A. IA de hoje, Oficina desligada (chefe = seu motor +10%) | 69% | 384 / 1565 m | 132 s (54%) | 16% | 44 | 111 / 288 s | 18 de 52 |
| B. protótipo (perseguir/vácuo/atacar/defender, risco +3%), Oficina desligada | 56% | 324 / 688 m | 123 s (49%) | 16% | 50 | 128 / 289 s | 22 de 58 |
| C. IA de hoje, Oficina ligada (chefe no seu nível, peças pesando) | 75% | 623 / 1576 m | 149 s (67%) | 15% | 44 | 104 / 210 s | 14 de 47 |
| D. protótipo, Oficina ligada | 86% | 508 / 1242 m | 148 s (66%) | 11% | 47 | 114 / 210 s | 2 de 38 |
| **E. IA de hoje, Oficina ligada, peças do chefe pesando como as suas** | 33% | 278 / 769 m | **60 s (25%)** | **33%** | **17** | **74** / 213 s | **42 de 73** |
| F. protótipo (risco +8%), Oficina ligada, peças pesando como as suas | 19% | 358 / 4750 m* | 72 s (29%) | 31% | 17 | 82 / 213 s | 43 de 73 |

\* uma corrida em que o bot-jogador ficou preso e estourou o prazo (f05, semente 7001).

Rivais comuns (7 estilos × 3 rotas × 3 sementes): IA de hoje 98 s de corrida morta, distância máxima 435 m; protótipo
v1 (só a 250 m) 79 s / 407 m; **protótipo v2 (perseguir pela posição) 70 s / 291 m** (−29%); s entre eventos 35 → 37;
maior trecho sem evento 108 → 114 s (`docs/corrida/prototipo/rivais_proto/tabelas_rivais_atual_proto.md`).

**O que a medição ensina (honesto):**
1. **O maior culpado nos chefes é o caminhão, não a IA.** Sem Oficina o chefe N1 tem o seu motor +10% e foge; o N2 e os
   chefes finais carregam 25–28 peças (1,5–1,9 t a mais) e perdem já na arrancada (f06: 66 m em 22 s). Equilibrando o
   caminhão (E), a disputa aparece sozinha: contato 2×, eventos a cada 17 s, contato recuperado em 58% das vezes.
2. **"Perseguir" sozinho quase não ajuda** (B, D, F ≈ A, C, E). Chegar perto não basta: perto, o rival precisa **fazer**
   alguma coisa (atacar de verdade, defender, pressionar). O protótipo de 70 linhas não executa bem o ataque e a defesa;
   é isso que a Parte 2 precisa construir e medir com a mesma ferramenta.
3. **O jogador forte ainda pode vencer** (E: 33%) e abrir vantagem; a vitória fica mais difícil porque o chefe deixa de
   carregar peso morto. O ajuste fino de dificuldade é a seção 3 (comportamento), não a física.
4. **Assistência não foi necessária** para o contato voltar (E). Falta o "trecho sem evento ≤ 40 s", que é de IA.

Tabelas por fase: `docs/corrida/prototipo/comparacao.md`; gráficos: `docs/corrida/prototipo/comparacao_*.png`
(distância ao longo da corrida, hoje × protótipo, por fase).

### 1.5 Gráfico esperado de distância

![Distância esperada](corrida/distancia_esperada.png)

`docs/corrida/distancia_esperada.png` (gerado por `docs/corrida/esperado.py`): em vermelho a corrida MEDIDA hoje (f06,
jogador forte, a distância só cresce até 430 m); em verde a ILUSTRAÇÃO do alvo (o jogador abre 60–120 m nos trechos bons,
o rival volta pelo vácuo, trânsito e erros dele, 4 trocas de posição, vitória por ~40 m); em cinza a ILUSTRAÇÃO do extremo a
evitar (grudada: ±15 m não importa o que você faça).

Os dois extremos que a proposta evita:
- **Corrida morta** (hoje): a linha sobe em degraus até 300–1500 m e não volta.
- **Corrida grudada artificial** (borracha): a linha fica sempre dentro de ±30 m não importa o que você faça. A proposta não
  tem nada que puxe o rival quando ele não te enxerga nem nada que o freie quando ele está na frente; se você é melhor, a
  linha sobe; se você erra, ela desce.

**Metas da Parte 2** (régua do prompt, medidas com a mesma ferramenta, mesmas sementes): um evento marcante a cada 15–25 s;
nenhuma fase com mais de 40 s seguidos sem disputa; o rival que perde contato volta na maioria das corridas; tudo com
`assist_s = 0`. Hoje (`CORRIDA_ATUAL.md` seção 9) estamos longe das três.

## 2. (3b) Adaptação ao jogador

### 2.1 Modelo recente do jogador (`PlayerModel`, na simulação, 1 por corrida)

Contadores em **janela deslizante de 30 s** (30 baldes de 1 s; o balde mais velho sai). Tudo vem do estado que já existe na
simulação e que qualquer piloto vê (posição, faixa, seta, luz de freio, buzina, farol/Passing, batidas). Calculado no
servidor (online) e localmente (offline) a partir dos mesmos dados: **determinístico**, sem sorteio.

| Observa | Como mede | Janela | Limiar para "padrão" |
| --- | --- | --- | --- |
| Lado das ultrapassagens | ultrapassagens (em rivais e trânsito) pela esquerda × direita | 30 s (40 s nos chefes) | ≥ 2 e ≥ 70% de um lado |
| Frenagem tarde | freio ≥ 0,7 com a velocidade acima da segura da curva à frente | 30 s | ≥ 2 vezes |
| Uso de faixas | tempo em cada faixa | 30 s | ≥ 60% numa faixa |
| Buzina e farol | segundos de buzina + acionamentos de Passing, perto (< 60 m) do rival | 20 s | ≥ 4 s ou ≥ 3 Passing |
| Troca brusca | 2 trocas de faixa em < 1,5 s | 30 s | ≥ 3 |
| Erros | batida no trânsito/obstáculo, escape de curva | 30 s | ≥ 2 |
| Ataque × defesa | tempo colado atrás (< 30 m) × tempo segurando na frente | 30 s | ≥ 65% de um |

### 2.2 Reações (cada uma com teto e esquecimento)

| Padrão visto | Reação (o perfil decide se e quanto) | Teto | Esquecimento |
| --- | --- | --- | --- |
| Você ultrapassa sempre pela **esquerda** | em Defender, prefere a faixa da esquerda; em Bloquear, fecha a esquerda primeiro | só a preferência de faixa; nunca reage antes do seu pisca/movimento | 15 s sem o padrão |
| Você **freia tarde** | Atacar na saída da curva (cola durante a sua frenagem para pegar o vácuo) ou recua para o vácuo | 1 tentativa por curva | 20 s |
| Você **buzina/farola** muito | esquentado: +agressividade e +erro; frio: ignora; preciso: aumenta a distância lateral (evita contato) | +0,3 de agressividade, +50% de erro | 15 s |
| Você está **atrás** | não abandona: Defender quando você chega, não relaxa o ritmo | — | — |
| Você **abriu vantagem** | Perseguir enquanto te vê (1.3) | 100% do caminhão dele | sai do alcance = Cruzeiro |
| Troca brusca | mantém mais distância lateral antes de emparelhar | +0,5 m | 15 s |
| Você erra muito | ataca mais cedo depois do seu erro | 1 ataque extra por erro | 10 s |
| Você ataca muito | defende mais (Defender a cada 2 s em vez de 3 s) | piso de 2 s | 20 s |

**Garantias:** a reação usa só o que já aconteceu (passado da janela); nenhuma reação é mais rápida que o tempo de reação do
perfil (0,1 a 0,7 s, o `REACT_DELAY` de hoje); os tetos estão em dados (`adaptation.tres`); com a adaptação desligada
(dificuldade Fácil, ou chave) a IA é a dos estados (seção 1) sem preferências. **Sem leitura de mente:** a reação vem
sempre **depois** de um padrão repetido, e o rival "avisa" com fala (`adapt_left`: "de novo pela esquerda?") na primeira
vez, para você entender que ele aprendeu (risco 8.6).

## 3. (3c) Dificuldade

| | Fácil | Normal | Difícil | Chefão (pergunta 8) |
| --- | --- | --- | --- | --- |
| Pedal em Cruzeiro | 72% | 86% | 97% | 100% |
| Tolerância a risco em Perseguir | 0 | +3% | +6% | +8% |
| Persistência (Perseguir/Recuperar) | 60% do tempo | 100% | 100% | 100% |
| Adaptação | desligada | 50% dos tetos | 100% | 100%, janela 40 s |
| Erro sob pressão | alto | médio | baixo | baixo |
| Reação | 0,7 s | 0,35 s | 0,15 s | 0,1 s |

- **Nunca muda:** física, atributos do caminhão, aderência. A dificuldade só muda decisões.
- **Recompensa por dificuldade:** só um **gancho em dados** (`reward_mult` = 1,0 em todos) para a economia decidir depois.
  Proposta de valor (decisão sua, sem mexer na economia agora): título/moldura "Difícil" no Diário, sem dinheiro extra.
- **Com a Oficina (PROMPT 31):** o nível do chefe já usa a dificuldade (`RivalPerf.boss_level` = sua média − 1 + dificuldade).
  Proposta: **não mexer nessa fórmula** (é do PROMPT 31) e a dificuldade de comportamento ficar na tabela acima. Risco: no
  Difícil o chefe fica +1 nível **e** pilota melhor (dobra). Pergunta 9.
- Onde escolhe: já existe Opções > Controles > Dificuldade dos chefes (`boss_tuning.tres`). Proposta: a mesma opção vale
  para todos os rivais (nome: "Dificuldade dos rivais"), também na tela da corrida e na Campanha; salva no perfil.

## 4. (3d) Perfis de comportamento (dados)

Campos de `RivalBehavior` (novo `.tres`; valores de 0 a 1 salvo indicado): agressividade, defesa de faixa, paciência
(atrás do lento), uso de vácuo, tolerância a risco (+0 a +8% na curva), erro sob pressão, reação à buzina/farol
(−1 ignora, 0 neutro, +1 irrita), temperamento (frio, esquentado, preciso, provocador), persistência (s até desistir),
estados liberados (Bloquear sim/não).

| Perfil comum | Agress. | Defesa | Paciência | Vácuo | Risco | Erro | Buzina/farol | Persistência | Como se reconhece |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Estradeiro** (equilibrado) | 0,5 | 0,5 | 0,5 | 0,5 | +3% | 0,3 | 0 | 30 s | pisca sempre antes de mudar; passa limpo |
| **Esquentado** | 0,8 | 0,4 | 0,2 | 0,4 | +6% | 0,6 | +1 | 60 s | buzina muito, cola, erra a curva |
| **Frio** | 0,3 | 0,7 | 0,8 | 0,8 | +2% | 0,1 | −1 | 45 s | some no vácuo e ataca no fim |
| **Bloqueador** (caminhões pesados) | 0,6 | 0,9 | 0,6 | 0,2 | +1% | 0,3 | 0 | 30 s | fica no meio, fecha a porta |

Hoje: Trovão Rosa (costa) → Estradeiro; Dragão de Aço (viaduto, caçamba) → Bloqueador; Daigo Tanaka (rival da montanha) →
o perfil do chefe; bots de corrida rápida/online: sorteio pela semente entre os 4. O campo `aggression` (0–100) que o editor
já grava e a IA não lê passa a ser a agressividade do perfil (migração sem perder nada).

## 5. (3e) Ultrapassagens e encostadas com peso

- **Tipos de ultrapassagem** (detectados na simulação pela menor folga lateral durante a passada): **limpa** (> 1,5 m),
  **apertada** (< 0,9 m, sem contato), **forçada** (com contato). Cada uma com faixa de HUD e combo próprios
  (forçada vale menos e custa carga, apertada vale mais). Nunca pune quem tentou e não conseguiu.
- **Pressão** (indicador discreto): um arco no canto do retrovisor que enche quando alguém está a < 15 m atrás na sua
  faixa ou vizinha por > 1,5 s (vermelho), e quando **você** está colado nele (laranja). Some sozinho.
- **Vácuo perceptível:** ícone de vento ao lado do velocímetro + vento no som + FOV +2° (só visual) enquanto o vácuo da
  física estiver ativo. Hoje o vácuo existe e ninguém sabe.
- **Encostão de leve:** já existe na física (empurrão lateral pela massa, `collision.gd`). Proposta: abaixo do limiar de dano,
  dar a ele **leitura** (faísca curta, rangido, tremor proporcional) e o caminhão empurrado balança (visual). Nada fabricado:
  só aparece quando a física já encostou.
- **Consequências reais:** o fechamento que causa batida já custa carga e peças aos dois (regra atual). Proposta: quem
  **causa** (troca de faixa para cima de quem estava lá) perde um pouco mais de carga que quem é fechado. Pergunta 11.

## 6. (3f/3g/3j) Velocidade, impacto, momentos cinematográficos, som e voz

Tudo **só visual/sonoro e local**, desligável, sem mudar a simulação (teste bit a bit na Parte 2: a mesma corrida com e sem
efeitos dá o mesmo resultado).

| Efeito | Proposta | Desligado por |
| --- | --- | --- |
| Kick de FOV | +3° por 0,4 s na entrada do vácuo e no fim de uma ultrapassagem | fx_speed |
| Vento | vento sobe quando colado atrás de outro caminhão | — (som) |
| Vibração | curta na passada rente contra caminhão (hoje só contra carro) | vibração |
| Tremor | proporcional ao impulso da batida (já é); teto menor em "Reduzir tremor" | fx_reduce_shake |
| Faísca/peça | faísca mais longa e peça girando no encostão | fx_impact |
| Doppler | rival que passa: Doppler ±10% (hoje ±6%) + whoosh | — (som) |
| Whoosh | na ultrapassagem apertada | fx_drama |
| "Câmera lenta" ao vivo | **só som** (áudio esticado/grave 0,6 s) + soco de FOV; o tempo da corrida não muda | fx_drama |
| Câmera lenta de verdade | **só no replay** da tela de resultado (seção 7) | — |
| Largada | câmera lateral rápida 1 s (já existe) + travelling na contagem | fx_drama |
| Túnel | transição de luz na entrada (hoje só na saída) | fx_reduce_flash |
| Photo-finish | chegada com < 0,3 s de diferença: imagem congelada na tela de resultado | — |
| Relâmpago | o raio da chuva acende o rival quando ele está a < 40 m (o raio já existe) | fx_reduce_flash |
| Limite | no máximo 1 momento "dramático" a cada 20 s; nunca durante batida sua ou troca de faixa | — |

**Regra F:** nenhum efeito cobre a pista à frente, os retrovisores ou o rival; a câmera nunca troca de ângulo sozinha no modo
normal (só no modo Cinema, como hoje). **"Reduzir efeitos"** único (pergunta 12): uma chave que liga todas as chaves acima de
uma vez. Storyboard: `docs/corrida/storyboard_t601.png` (3 momentos: passada rente na serra à noite, encostão e revanche,
duelo do chefe na chuva).

**Som (3j):** motor do rival +3 dB quando a < 20 m (mix de tensão), música +2 dB e filtro aberto quando a disputa está em
contato, ducking como já existe para voz. **Voz:** gatilhos novos ligados a comportamento (seção 8.2), com as mesmas regras de
hoje (8 s entre falas do mesmo rival, chance por gatilho).

## 7. (3h) Clipe do melhor momento e (3i) cenas de trailer

- **Clipe:** guardar as **posições** (não vídeo) dos caminhões nos últimos 8 s do melhor evento (30 Hz × 8 s × 13 caminhões
  ≈ 100 KB) e repetir na tela de resultado com a cena 3D (câmera lenta de verdade aqui, porque é replay). Custo: memória
  pequena; render igual a uma corrida de 8 s. Compartilhar como vídeo exige gravar a tela (Android MediaProjection / Godot
  Movie Maker no PC): fica para o "Modo foto" do roadmap. **Não implementar sem aprovação** (pergunta 13).
- **Cenas de trailer:** cena isolada que roda uma corrida **real** de uma semente escolhida e avança a simulação sem desenhar
  até 3 s antes do momento (a ferramenta de medição já anota tempo e tipo de cada evento por semente). Câmeras livres, sem
  HUD. Cenários: passada rente na serra à noite, encostão e revanche, batida do chefe, duelo na chuva, túnel, largada.
  **Local:** o prompt pede `game/scenes/dev/`, mas essa pasta **entra no APK** (o `export_presets.cfg` só exclui
  `tools_dev/*`); proponho `game/tools_dev/` (pergunta 14).

## 8. (4) Chefes: caminhão e personalidade

### 8.1 (4.1) Atributos do caminhão

Regra: os atributos vêm do **modelo** (`data/bodies/*.tres`) + peças + nível da Oficina, **fixos durante a corrida**. Hoje o
modelo do chefe não entra na física (`race_scene_3d.gd` 874–877, só com mecânica própria). Proposta: **todo rival/chefe corre
com o modelo que aparece** (como o jogador). Os atributos do jogador não mudam (PROMPT 31).

| Atributo | Existe hoje? | Onde | Leve (Canter) | Pesado (alubox/caçamba) | Proposta |
| --- | --- | --- | --- | --- | --- |
| Aceleração | sim | massa, torque, `torque_mult` do modelo | 0,55 de torque, 6,4 t | 1,0, 13–15 t | usar o modelo |
| Velocidade final | **regra global** (140 km/h) | `engine_model.gd` 7 | igual | igual | **criar** `top_speed_mult` por modelo (±5%) |
| Frenagem | sim | massa, `brake_mult` | 42 m | 92–96 m | usar o modelo |
| Agilidade | sim | `agility`, `lane_mass_factor` | 0,90 s | 1,4–1,6 s | usar o modelo |
| Aderência | sim | massa, `grip_mult` (Oficina) | 99 km/h na curva | 88 km/h | usar o modelo |
| Estabilidade em alta | parcial | `escape_add` (Oficina) | — | — | **criar** `stability` (escape da curva por modelo) |
| Resistência a dano | sim | `damage_mult` | — | — | por perfil do chefe (0,8–1,2) |
| Empurrão | sim | massa real (`collision.gd`) | 0,52 (é empurrado) | 1,15–1,23 | usar o modelo |
| Área frontal / vácuo | **não** | vácuo igual para todos | — | — | **criar** `frontal_area`: alcance do vácuo 20 m (leve) a 34 m (pesado) |
| Estabilidade da carga | só por carga do contrato | `cargo` | — | — | **criar** `cargo_stability` por modelo |

Equilíbrio: nenhum perfil é melhor em tudo (leve acelera mal com pouco torque mas freia e faz curva melhor; pesado empurra e
dá vácuo mas freia mal). Medição "como desenhado" em `docs/corrida/caminhoes_chefes_como_desenhado.csv`.

**Nível 2 hoje fica mais lento** (mais peças = mais peso, `CORRIDA_ATUAL.md` seção 8). Proposta: no chefe, o peso das peças
decorativas **não conta** (o perfil do caminhão é o do modelo + nível), e a revanche muda o **comportamento** (8.2).

### 8.2 (4.2) Personalidade de cada chefe

Conferido com os dados (`game/data/rivals/boss_*/`, `docs/CAMPANHA_HISTORIA.md`). **Atenção:** a história e os dados
divergem no caminhão de 4 chefes (pergunta 5); a tabela usa **o que está no jogo** (`nivel_N.tres`).

| Chefe (fase) | Ideia | Caminhão no jogo → perfil | Assinatura | Fraqueza legível | Reage a você | N2 / revanche |
| --- | --- | --- | --- | --- | --- | --- |
| 1 Daigo Tanaka (f1, f6) | "O muro" | baú leve→base, JAC → **médio equilibrado**, `damage_mult` 0,85 | Defender forte: fecha a porta no meio | reage tarde à passada **por fora** (reação +0,3 s do lado de fora da curva) | protege a faixa por onde você mais passou | fecha os **dois** lados (alterna), reação normal |
| 2 Reika Nakamura (f2, f8) | "A assombração" | baú leve, cabine curta → **médio-leve** (12,9 t; "menor e leve" do prompt exigiria outro modelo, pergunta 5), `top_speed_mult` 1,02, `damage_mult` 1,15 | Vácuo: cola e some do retrovisor, ataca no fim da reta | perde aderência na chuva (`grip` −8% só na chuva, regra do modelo) e curva fechada | se você freia tarde, ataca na saída; buzina a irrita (+erro) | tenta te levar para a faixa de fora (Defender pelo lado de dentro) |
| 3 Takeshi Mori (f3, f7) | "O touro" | hoje graneleira (12,1 t, **mais leve que o seu**); proposta: **caçamba** da história (14,6 t, agilidade 0,95) → **pesado e largo**, `damage_mult` 0,8, vácuo grande | Bloquear largo, empurra na troca de faixa (massa) | demora a sair da curva (acelera mal) | se você tenta muito, bloqueia mais | fecha estreitamentos (obras, pedágio) |
| 4 Ren Kurogane (f4, f9) | "O relâmpago" | **Canter** → **leve e ágil**, `top_speed_mult` 1,03, `damage_mult` 1,2 | troca de faixa o tempo todo, ataca no risco (+8% na curva) | erra e escapa quando pressionado (erro alto) | buzina e farol: arrisca ainda mais (e erra mais) | erra menos (erro médio), arrisca igual |
| 5 Miyuki Kanzaki (f5, f10) | "A precisa" | baú longo, JAC → **médio-leve, aderência boa** (`grip` +5%) | linha perfeita, vácuo, passa onde você abre espaço | sem espaço perde ritmo (paciência baixa, desiste rápido de atacar) | ignora buzina; se você buzina, ela pune o **erro seguinte** | quase não erra, ataca em todo erro seu |
| 6 Renji Kuroda (f11) | "O executivo" | alubox, JAC → **pesado potente e estável** (`stability` alta) | adaptação mais forte do jogo: ataca pelo lado que você deixa descoberto | se você **muda de tática**, ele perde o ritmo (esquecimento lento: 30 s) | todos os padrões, tetos no máximo | (nível único) adapta em tempo real |
| 7 Daichi Shirogane (f12) | "O Oyabun" | alubox, JAC, **V8 próprio** → **o mais completo**, mas pesado (freia mal) | combina os outros; **segunda fase aos 60% do trecho** (regra em dados: perfil "pressão" → "frio") | freia mal (pesado): ataque na entrada de curva | buzina/farol: fica agressivo (intimida de volta) | (nível único) voz, buzina e farol próprios na 2ª fase |

**Legibilidade:** a intro do duelo mostra o apelido do estilo ("O muro"), o perfil do caminhão em 3 barras (aceleração,
curva, peso) e a dica; o Diário revela a dica completa ao vencer.

**Falas ligadas ao comportamento (gatilhos novos):** `door_closed` (Daigo ao fechar a porta), `vanish_mirror` (Reika Nakamura ao
entrar no seu vácuo), `shove_given` (Takeshi ao empurrar), `risk_taken` (Ren ao passar no risco), `punish_error` (Miyuki
depois do seu erro), `adapt_noticed` (Renji: "já entendi você"), `phase_two` (Daichi aos 60%), `chase_start`,
`recovered_contact`, `horn_annoyed`, `horn_ignored`. ~2 variações por chefe por gatilho.

**Recompensa exclusiva (só gancho em dados):** `reward_hook` no `RivalDef` com o kit do chefe (`LOJA_PROPOSTA.md`), título,
moldura do Perfil e página do Diário. Nada muda na loja nem na economia agora.

**Dificuldade × PROMPT 31:** fases 1–3 vencíveis com o caminhão de fábrica (nível 1) jogando bem; a faixa de nível da
Oficina por fase (`tuning.tres`, `boss_band`) continua como está; o perfil do chefe é multiplicador fixo sobre o nível.

## 9. Perguntas para o Marco (com a minha recomendação)

1. **Aprovar os estados de disputa (Perseguir, Vácuo, Atacar, Defender, Recuperar, Bloquear) sem nenhuma assistência?**
   Recomendo **sim**.
2. **O rival pode pisar até 100% do caminhão DELE quando te persegue (com mais risco de erro)?** Isto é decisão de
   pilotagem (como um humano), não velocidade extra. Recomendo **sim**. E até quando: (a) só enquanto te vê (250 m) ou
   (b) enquanto souber que está atrás na corrida (a posição que o HUD mostra), com teto de tempo por perfil
   (`persistence`)? (b) corta mais a corrida morta (−29% contra −19%, seção 1.4) sem informação que um piloto não teria
   (ele sabe a própria posição); vácuo, ataque, defesa e adaptação continuam só com o que ele vê. Recomendo **(b)**.
3. **Se mesmo assim um jogador muito bom abrir 300 m e vencer longe, está certo?** Recomendo **sim** (vitória merecida);
   sem assistência; se faltar disputa depois da Parte 2, usar **trânsito fixo por trecho** na rota, igual para todos.
   Assistência numérica guardada desligada: recomendo **não criar**.
4. **O chefe corre com o caminhão que aparece (Canter leve, alubox pesado...)?** Recomendo **sim**, por perfil fixo.
5. **Caminhão de cada chefe: dados × história.** No jogo: Takeshi = graneleira, Ren = Canter, Miyuki = baú longo, Daichi =
   alubox. Na `CAMPANHA_HISTORIA.md`: Takeshi = caçamba, Ren = tanque, Miyuki = pinkbox, Daichi = longo. Com o caminhão
   entrando na física, o modelo define o jeito de correr. Recomendo escolher pela personalidade: **Takeshi = caçamba**
   (a da história: 14,6 t, o "touro"; a graneleira dele hoje pesa 12,1 t, menos que o seu), **Ren = Canter** (o do jogo:
   leve e ágil), **Reika Nakamura = baú leve** (o do jogo; não há outro caminhão pequeno além do Canter), **Miyuki = baú longo**,
   **Daichi = alubox com V8** (os do jogo), e corrigir o texto da história onde divergir.
6. **No chefe, as peças decorativas pesam o mesmo que as suas (o N2 com 28 peças não carrega 1,5–1,9 t a mais; o modelo, Canter leve ou alubox pesado, continua valendo como perfil com prós e contras), e o N2 muda o comportamento (não fica mais pesado)?** É a mudança de **maior efeito medido**: corrida morta 149 → 60 s, contato 15% → 33%, um evento a cada 17 s (seção 1.4, E). Não mexe no seu caminhão nem na fórmula de nível do PROMPT 31. Recomendo **sim, e fazer primeiro**.
7. **Câmera lenta:** o prompt pede 0,5–0,8 s ao vivo, mas mudar o tempo da corrida quebra a regra G e a sua decisão da
   T-594. Opções: (a) só som + soco de câmera ao vivo; (b) câmera lenta de verdade só no replay do resultado; (c) nenhuma.
   Recomendo **(a) + (b)**.
8. **Dificuldades:** Fácil/Normal/Difícil agora; "Chefão" liberado depois de zerar a Campanha? Recomendo **sim, Chefão
   depois**, e recompensa por dificuldade **só título/moldura**, sem dinheiro (gancho `reward_mult` = 1,0).
9. **Com a Oficina ligada, a dificuldade hoje já dá +1 nível ao chefe no Difícil.** Manter a fórmula do PROMPT 31 e somar o
   comportamento (dobra) ou tirar a dificuldade da fórmula de nível? Recomendo **não mexer no PROMPT 31** e deixar a diferença
   de comportamento entre Normal e Difícil menor (tabela 3).
10. **4 perfis de rival comum** (Estradeiro, Esquentado, Frio, Bloqueador)? Recomendo **sim**.
11. **Quem causa a fechada perde um pouco mais de carga** que quem é fechado? Recomendo **sim** (5% a mais), sem punir quem
    tentou passar e não conseguiu.
12. **Criar uma chave única "Reduzir efeitos"** que liga todas as chaves de efeito (as atuais continuam)? Recomendo **sim**.
13. **Clipe do melhor momento** (replay de 8 s na tela de resultado, sem vídeo)? Recomendo **sim, mas depois** dos itens de
    corrida (é o último da Parte 2).
14. **Cena de trailer em `game/tools_dev/`** (fora do APK) em vez de `game/scenes/dev/` (entra no APK)? Recomendo **sim**.
15. **Indicador de pressão no canto do retrovisor** e ícone de vácuo ao lado do velocímetro? Recomendo **sim**; eu mostro
    o desenho antes (no padrão das telas atuais).
16. **Vozes novas** (~11 gatilhos × 7 chefes × 2 variações ≈ 154 falas + ~40 dos rivais comuns): gerar agora ou primeiro só
    legenda? Recomendo **legenda primeiro**, gerar depois de aprovar os textos (seção 10).
17. **Os estados valem para todos os bots** (corrida rápida, online, Campanha), com nível de detalhe por distância?
    Recomendo **sim**.

## 10. (5) Dados e editor

| Recurso novo (`game/data/`) | Campos | Quem usa |
| --- | --- | --- |
| `ai/rival_behavior_*.tres` (`RivalBehavior`) | perfil da seção 4 + estados liberados | `BotDriver` |
| `ai/adaptation.tres` (`AdaptationRules`) | janelas, limiares, tetos e esquecimento da seção 2 | `PlayerModel` |
| `ai/dispute.tres` (`DisputeRules`) | alcance de visão (250/60 m), faixas de vácuo/ataque/defesa, intervalo de defesa, Recuperar 5 s | `BotDriver` |
| `ai/difficulty.tres` | tabela da seção 3 | `BotDriver`, Opções |
| `bodies/*.tres` (campos novos) | `top_speed_mult`, `stability`, `frontal_area`, `cargo_stability` | `TruckSim`, `RaceSim` |
| `rivals/<id>/rival.tres` (campos novos) | `behavior`, `signature_key`, `weakness_key`, `hint_key`, `phase2` (fração + perfil), `voice_triggers`, `reward_hook`, `damage_mult` do chefe | corrida, intro, Diário |

Migração: `aggression` (0–100) vira a agressividade do perfil; rivais sem perfil usam "Estradeiro"; nada de save muda
(perfil do jogador ganha só a dificuldade escolhida, com migração versionada).

**Editor de rivais (T-314):** nova aba **Comportamento** (perfil base + sliders, estados liberados, 2ª fase), **Caminhão**
ganha as 3 barras do perfil, **Falas** ganha os gatilhos novos. Botão **▶ Testar** roda 60 s de corrida de bots na fase
escolhida (a mesma ferramenta `race_intensity_t601`) e mostra o gráfico de distância e os eventos.

## 11. (6) Orçamento e riscos

### 11.1 Custo (medido; `CORRIDA_ATUAL.md` seção 10)

Tudo medido no PC do Marco com outro Godot aberto ao mesmo tempo (outro agente): trate como **teto**. Celular **não medido**
(sem aparelho no `adb`; plano de 10 minutos em `CORRIDA_ATUAL.md` seção 10).

| Parte (12 adversários, viaduto, PC) | Hoje | Com a IA proposta (protótipo) | Orçamento de 16,7 ms |
| --- | --- | --- | --- |
| IA (decisão dos 12 bots) | 0,9 ms por tick de 1/30 s (≈ 0,5 ms por quadro) | 0,94–0,96 ms por tick (+5 a +10%) | ~3% |
| `PlayerModel` (adaptação) | não existe | estimado < 0,02 ms (30 baldes × 7 contadores, 1 por humano) | desprezível |
| Física da simulação (caminhões, trânsito, colisão, vácuo) | 2,0 ms por tick (≈ 1,0 ms por quadro) | igual (a física não muda) | ~6% |
| Renderização | 5,4 ms CPU + 8,2 ms GPU | igual | o maior custo |
| Efeitos (velocidade, impacto, drama, borrão) | ≈ 0 ms na média; o pior pico cai de 83 para 39 ms sem eles | os novos são do mesmo tipo (FOV, som, partícula curta) | pequeno |
| Memória | +70 MB estática e +25 MB de vídeo em relação a 3 adversários | igual | — |
| **Quadro inteiro** | **26,4 ms** médio (p99 32,6) com 12; 16,5 ms com 3 (o jogo de hoje) | igual + < 0,1 ms | 60 FPS não fecha com 12 no PC; 30 FPS sim |

**Leitura:** a IA mais rica custa **menos de 0,1 ms a mais por quadro**; o que pesa com 12 adversários é desenhar 13 caminhões
(nós, luzes, rodas, som), não pensar. **Servidor** (sem desenho): 12 bots = 2,6–3,0 ms por tick de 33 ms, ou seja, ~9% de um
núcleo por sala; 4 salas cabem num núcleo. **Nível de detalhe da IA por distância** (rivais a > 300 m do jogador decidem a cada
4 ticks; perto, todo tick, nada cortado): hoje só 2–25% dos bots ficam a > 300 m, então economiza pouco na IA; a economia real
com 12 adversários seria no **desenho** (caminhão distante com menos luzes/rodas animadas), alternativa a avaliar na Parte 2
antes de cortar qualquer comportamento.

### 11.2 Riscos

| Risco | Como evito |
| --- | --- |
| CPU da IA com 12 bots no celular | nível de detalhe por distância: bots a > 300 m do jogador decidem a cada 4 ticks; o `PlayerModel` é um só (1 jogador), custo desprezível; nada de comportamento cortado perto do jogador |
| Servidor com 4 salas × 12 bots | mesma IA; medido no PC (seção 11.1): IA ≈ 45% do custo da física (0,9 × 2,0 ms por tick), total ~3 ms por tick por sala |
| Enjoo (câmera lenta, tremor) | sem câmera lenta ao vivo; tremor com teto e "Reduzir tremor"; limite 1 momento/20 s |
| Acessibilidade | chave única "Reduzir efeitos"; sem clarão forte com "Reduzir clarões" |
| Chefe injusto ou "grudado" | nenhum número a mais na física; perseguir tem teto de tempo (`persistence` do perfil); medição com o "jogador forte" nas 12 fases antes de entregar |
| IA "lendo a mente" | reação só depois de padrão repetido + fala avisando + tempo de reação do perfil |
| Quebrar o determinismo | sem sorteio novo fora do RNG da semente do bot; teste com a mesma semente 2× (bit a bit) |
| Quebrar o online | protocolo 39 → **40** (a simulação muda: cliente antigo preveria errado); estado do bot (1 byte) no snapshot para o cliente mostrar pisca/farol de ataque |
| Vozes faltando | o jogo funciona sem o arquivo (legenda, sem som), como hoje |

**Vozes (ElevenLabs):** ~154 falas de chefe + ~40 de rival comum ≈ 194 arquivos, ~40 caracteres cada ≈ 8 mil caracteres
por versão; com 2–3 tentativas por fala ≈ 16–24 mil créditos (aprox.: confirme no seu plano; 1 caractere ≈ 1 crédito nos
modelos multilíngues).

### 11.3 (3k) Multiplayer

O servidor já decide os bots e as falas (`room.gd`, T-276). Ele passa a decidir também os estados e o `PlayerModel` de cada
humano (um por jogador; os bots observam o humano mais próximo). Efeitos são locais. **Entre humanos o ritmo de disputa não
existe** (só bots têm estados). Muda: versão do protocolo 39 → 40; 1 byte de estado por bot no snapshot; eventos novos
(`overtake_kind`, `pressure`, falas novas). Clientes antigos são recusados pela versão, como hoje.
