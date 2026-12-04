# Prompt 32 — Corrida intensa (disputa até o fim, rivais que se adaptam, ultrapassagens, momentos cinematográficos) e chefes com personalidade e caminhão próprio

Data: 2026-12-03 (v4, com as REGRAS ADICIONAIS OBRIGATÓRIAS do Marco incorporadas na íntegra). Esforço sugerido: high na Parte 1, xhigh na Parte 2. A Parte 1 não muda o jogo; a Parte 2 só roda depois que o Marco aprovar docs/CORRIDA_E_CHEFES.md.

Origem do pedido (Marco, 2026-12-03), prioridades 1 e 3 do roadmap do site:
- 1. Melhorar a sensação das corridas: cada disputa mais intensa, com adversários agressivos, ultrapassagens e momentos cinematográficos.
- 3. Fortalecer os chefes: personalidade, dificuldade e recompensas exclusivas para cada rival.

PROBLEMA CENTRAL, nas palavras do Marco: "Eu passo o rival e acabou, não tem mais disputa. Ele não se aproxima, não tenta me ultrapassar, não encosta. Eu preciso dessa dinâmica: ele vem atrás, encosta, passa, eu sinto a velocidade e o impacto." Isso é a CORRIDA MORTA: depois da primeira ultrapassagem, a corrida vira um percurso sozinho. O prompt inteiro gira em torno de resolver isso, com adversários que pareçam INTELIGENTES.

Segundo pedido: cada chefe tem um caminhão diferente e isso deve mudar o jeito de correr (ex.: um caminhão menor e mais leve é mais rápido e ágil; um pesado acelera mal mas empurra).

Por que agora (análise do trailer, 2026-12-03):
- O trailer de 75 s tem menus, garagem e mercado de fretes bons, mas pouca ação: nenhuma ultrapassagem apertada, nenhuma batida forte, nenhum duelo de chefe correndo. O que vende o jogo é a corrida.
- Hoje os chefes têm voz, retrato, moldura e fala, mas na pista precisam ser diferentes de enfrentar.

O que já existe (o Claude Code confirma lendo o repositório; se algo abaixo não bater, diga e siga com o que existe):
- 7 chefes, 12 fases, rivais com Nível 1 e Nível 2 (Renji e Daichi nível único), vozes exclusivas por chefe, falas por gatilho, molduras N1/N2 (PROMPT_26), intro de duelo, kits de chefe e recompensas desenhados no PROMPT_28 (ainda não implementados).
- Simulação determinística, decidida no servidor no multiplayer (P63/P64), peso, dano por zona, carga, vácuo (Passing), farol alto e buzina.
- Prompt 31 (progressão de desempenho, oficina com níveis do caminhão DO JOGADOR). ESTE PROMPT define o COMPORTAMENTO dos rivais e chefes, os atributos dos caminhões dos RIVAIS e CHEFES e o RITMO DA DISPUTA; o 31 define os ATRIBUTOS e a evolução do caminhão do jogador. Os dois precisam combinar, sem número de desempenho duplicado. Se o 31 ainda não rodou, deixe o comportamento independente dos níveis de oficina e registre os pontos de ligação.

PRECEDÊNCIA: este documento tem DUAS camadas de regras, as REGRAS FIXAS (A a G) e as REGRAS ADICIONAIS OBRIGATÓRIAS (1 a 7, texto do Marco). Valem as duas. Em caso de conflito, vale a mais restritiva. Se algum requisito não puder ser atendido, documente o motivo e apresente uma alternativa ANTES de prosseguir.

---

## REGRAS FIXAS (valem para a Parte 1 e a Parte 2)

A) PROTEÇÃO DO PROJETO
- ANTES de qualquer atividade: verificar o estado do Git, o branch atual, as alterações pendentes e a integridade do projeto (abre, testes passam). Se houver alteração pendente que não seja sua, pare e avise, não misture.
- Não descartar, sobrescrever ou reverter alterações existentes. Fazer backup antes de migrar dados.
- Na PARTE 1, NÃO modificar nenhum sistema de gameplay existente. Só documentação, ferramentas de diagnóstico (tools_dev/) e cenas isoladas de teste (game/scenes/dev/), quando necessárias.
- Sem refatorações fora do escopo.
- Não alterar economia, loja, garagem, autenticação, progressão, fretes nem sistemas de pagamento. Onde este prompt tocar nesses temas (recompensas dos chefes, dificuldade), só criar o gancho em dados e deixar a ligação final para quando aquele sistema existir.
- Preservar compatibilidade com os saves existentes (migração versionada, com backup).
- Na PARTE 2, implementar SOMENTE o que o Marco aprovou em docs/CORRIDA_E_CHEFES.md.
- Tudo em dados (game/data/), nada de número fixo no código; testes a cada item; um commit por item.

B) INTELIGÊNCIA ADAPTATIVA
- Os rivais consideram o COMPORTAMENTO RECENTE do jogador durante a corrida (janela curta, ex.: últimos 20 a 40 s), identificando padrões de ultrapassagem (por qual lado), frenagem (tarde ou cedo), uso de faixas, uso de buzina e farol alto e erros.
- Cada perfil reage de forma coerente com a sua personalidade.
- A adaptação é DETERMINÍSTICA (mesma semente, mesmo resultado), LIMITADA (teto de reação, sem virar adivinho) e CONFIGURÁVEL em dados.
- A IA NÃO conhece informação futura nem informação que um piloto não teria (não "lê" a próxima ação do jogador, nem a pista além do alcance visual do caminhão dela, nem o que está fora do campo de visão).

C) FÍSICA E JUSTIÇA
- Jogador e adversários usam as MESMAS regras físicas e de colisão.
- As diferenças vêm dos ATRIBUTOS REAIS de cada caminhão e da QUALIDADE das decisões de pilotagem.
- Não aplicar velocidade, aderência ou resistência artificialmente para forçar resultados.
- O jogador precisa conseguir vencer por HABILIDADE, ESTRATÉGIA e EVOLUÇÃO do caminhão.
- ASSISTÊNCIA DE RITMO (só se a medição provar que é necessária, ver regra adicional 3): META = ZERO assistência. Se mesmo assim for proposta, ela (1) só serve para RECUPERAR CONTATO, nunca para ultrapassar nem para impedir uma vitória; (2) fica DENTRO do envelope físico do caminhão do rival (nunca acima da velocidade final nem da aceleração que o caminhão dele tem); (3) é uma REGRA PREVIAMENTE DEFINIDA em dados, com teto; (4) fica DESLIGADA no trecho final da corrida (ex.: últimos 20%) e quando o jogador está em vantagem por desempenho comprovadamente superior; (5) é REGISTRADA na telemetria (quando, quanto, por quê); (6) é desligável por flag e por dificuldade.

D) TESTES REPRODUZÍVEIS
- Sementes (seeds) e configurações controladas em todo teste.
- Registrar em cada resultado (ver regra adicional 4): seed, versão do jogo, caminhão do jogador, rival ou chefe, fase e trecho, dificuldade, condições iniciais (hora, clima, trânsito), resultado e eventos relevantes.
- Testar DIFERENTES ESTILOS de pilotagem, não só um bot de referência: pelo menos agressivo, defensivo, limpo/ideal, "sempre ultrapassa pela esquerda", "freia muito tarde", "usa buzina e farol o tempo todo" e "tenta fugir na frente".
- Comparar sempre os resultados ANTES e DEPOIS das alterações, com a mesma semente.
- NÃO considerar a meta de intensidade atingida se a disputa estiver sendo artificialmente forçada (ver assistência na telemetria): a intensidade tem que vir de decisões da IA e da física.

E) DESEMPENHO
- Referência: 16,7 ms de orçamento total de quadro para 60 FPS. Medir SEPARADAMENTE IA, física, renderização, efeitos e memória, em tabela por fase, no PC e no celular do Marco.
- Testar sempre com 12 ADVERSÁRIOS simultâneos.
- Não comprometer a jogabilidade em aparelhos mais modestos (meta mínima: sem pico acima de 50 ms; objetivo: estável perto de 16,7 ms ou 33 ms em modo de 30 FPS, conforme o aparelho).
- "Reduzir efeitos" desliga efeitos e NÃO altera a simulação.

F) EXPERIÊNCIA DO JOGADOR
- Efeitos cinematográficos NÃO escondem obstáculos, adversários nem informação importante.
- A câmera NÃO prejudica o controle do caminhão.
- Toda assistência visual respeita as opções de acessibilidade (Reduzir efeitos, sem flash forte, sem tremor excessivo).
- A intensidade vem principalmente da DISPUTA REAL na pista, e não de efeitos visuais.

G) OUTRAS
- Efeito de câmera, slow-motion, som e vibração são só visuais e locais: NUNCA mudam a simulação, o tempo da corrida nem o resultado, nem no solo nem no online.
- Falas novas em japonês vão para docs/REVISAO_JAPONES.md (pendente de nativo). Regras do prompt 18: sem ofensa a raça, etnia, religião ou grupo, sem palavrão extremo.
- Sem aleatoriedade paga e nada de gema compra vantagem (PROMPT_28 e ECA Digital).
- Celular primeiro.

---

## REGRAS ADICIONAIS OBRIGATÓRIAS (texto do Marco, 2026-12-03)

### 1. Proteção do projeto atual
Antes de qualquer alteração:
- Analisar o estado atual do Git e identificar alterações pendentes.
- Não sobrescrever, remover ou modificar funcionalidades existentes fora do escopo deste prompt.
- Não realizar refatorações gerais sem autorização explícita.
- Preservar os sistemas atuais de garagem, economia, progressão, peças, personalização, autenticação, salvamento e demais funcionalidades já implementadas.
- Não modificar atributos ou regras de evolução do caminhão do jogador que pertençam ao escopo de outros prompts (o PROMPT_31 é o dono da evolução do caminhão do jogador).
- Criar commits pequenos e identificáveis, permitindo reverter alterações isoladamente.

### 2. Inteligência adaptativa dos rivais
A IA deve considerar o comportamento recente do jogador durante a corrida.
Exemplos de comportamento que podem influenciar as decisões dos rivais:
- Faixas e trajetórias utilizadas pelo jogador.
- Frequência de ultrapassagens.
- Uso de buzina e farol alto.
- Frenagens e mudanças bruscas de direção.
- Tendência de atacar ou defender posições.
A adaptação deve ser controlada e determinística, respeitando as regras da simulação. Não deve permitir que os rivais antecipem ações futuras ou reajam de maneira impossível.

### 3. Justiça e consistência da física
Todos os veículos, incluindo caminhões dos chefes, devem respeitar as mesmas regras fundamentais de física.
É proibido:
- Aumentar artificialmente a velocidade de um rival para impedir uma vitória.
- Aplicar aderência ou resistência fictícia para favorecer a IA.
- Alterar atributos durante a corrida sem uma regra previamente definida.
- Criar colisões ou ultrapassagens impossíveis apenas para gerar espetáculo.
A dificuldade deve resultar principalmente da inteligência, estratégia, atributos configurados e comportamento dos rivais.
O jogador precisa ter condições reais de abrir vantagem e vencer quando apresentar desempenho superior.

### 4. Testes reproduzíveis
Criar mecanismos para reproduzir cenários de corrida de forma consistente.
Cada teste relevante deve registrar:
- Seed utilizada.
- Versão do jogo.
- Caminhão do jogador.
- Rival ou chefe enfrentado.
- Fase e trecho da corrida.
- Nível de dificuldade.
- Condições iniciais da simulação.
- Resultado e eventos relevantes.
Isso permitirá comparar alterações na IA e identificar regressões.

### 5. Desempenho e otimização
A implementação deve considerar dispositivos móveis como prioridade.
Metas de desempenho:
- Buscar execução estável a 60 FPS, com orçamento aproximado de 16,7 ms por quadro.
- Não ultrapassar 50 ms por quadro nos testes de referência realizados no dispositivo de Marco.
- Medir separadamente o custo de IA, física, renderização, efeitos e memória.
- Testar cenários com até 12 adversários simultâneos.
- Evitar processamento desnecessário em rivais distantes ou fora da área relevante da corrida (nível de detalhe da IA por distância, sem tirar comportamento que importa para a disputa).
Não resolver problemas de desempenho simplesmente removendo comportamentos importantes da IA sem avaliar alternativas.

### 6. Efeitos visuais e experiência do jogador
Os efeitos cinematográficos devem aumentar a sensação de velocidade, disputa e impacto, sem prejudicar a jogabilidade.
Regras obrigatórias:
- Não esconder obstáculos, rivais ou informações importantes da pista.
- Não comprometer a visibilidade durante ultrapassagens e colisões.
- Não interferir nos comandos do jogador.
- Respeitar a opção de redução de efeitos visuais.
- Garantir que os efeitos locais não alterem o resultado da simulação.

### 7. Critérios de aprovação
Uma funcionalidade só poderá ser considerada concluída quando:
- Os testes relacionados forem executados e aprovados.
- Não houver regressões nas funcionalidades existentes.
- O comportamento for validado em diferentes fases e dificuldades.
- O desempenho for medido.
- A documentação correspondente for atualizada.
- O commit da alteração estiver identificado.
Se algum requisito não puder ser atendido, documentar o motivo e apresentar uma alternativa antes de prosseguir.

---

## PARTE 1 — Levantar, desenhar, medir (não muda o jogo)

```
/tarefa Levantar a corrida e os chefes de hoje, descobrir POR QUE a corrida morre depois da ultrapassagem, desenhar a CORRIDA INTENSA (disputa até o fim, rivais que se adaptam ao jogador), a PERSONALIDADE e o CAMINHÃO DE CADA CHEFE e medir a "intensidade" atual, SEM alterar o jogo. Skills: godot-dekotora. Primeiro, cumpra as REGRAS FIXAS A a G e as REGRAS ADICIONAIS OBRIGATÓRIAS 1 a 7 deste documento (verifique Git e integridade ANTES de tudo; só documentação, ferramentas de diagnóstico e cenas isoladas de teste). Leia antes: docs/GDD.md, docs/BALANCEAMENTO.md, docs/CALIBRACAO_PISTAS.md, docs/MULTIPLAYER.md, docs/DECISOES.md, docs/PROGRESSAO.md (se existir, PROMPT_31), docs/PROMPT_21 (editor de rivais), docs/PROMPT_23BC (chefes e fases), docs/PROMPT_27 e docs/AUDIO_VOZES.md, docs/LOJA_PROPOSTA.md (kits dos chefes) e o código de rivais, bots, tráfego, colisão, câmera, efeitos e áudio de corrida.

1. LEVANTAMENTO (docs/CORRIDA_ATUAL.md), com arquivo e linha:
   a) COMO O RIVAL DECIDE hoje: perfil de bot, parâmetros (velocidade alvo, troca de faixa, reação a obstáculos, agressividade), o que diferencia rival comum de chefe, Nível 1 de Nível 2, e o que o editor de rivais (PROMPT_21) já expõe.
   b) DIAGNÓSTICO DA CORRIDA MORTA (o item mais importante): o que o rival faz DEPOIS de ser ultrapassado. Ele tem velocidade alvo fixa? Existe estado de "recuperar" ou "atacar"? Ele usa o vácuo? Reage ao jogador estar logo à frente? Por que a distância só aumenta? Mostre em dados (gráfico de distância jogador-rival ao longo do tempo em uma corrida de referência) e diga a causa. Diga com honestidade o que NÃO existe (rival não defende a faixa, não cola na traseira, não tenta fechar, não retoma o ritmo, não comete erro, não aproveita os erros do jogador, não observa o que o jogador faz).
   c) COMO É UMA ULTRAPASSAGEM hoje: o que o jogo detecta (Passing, vácuo, quase-batida), que feedback existe (HUD, som, vibração, câmera, voz) e o que falta.
   d) CÂMERAS E EFEITOS: câmera de corrida, FOV, shake, faíscas, fumaça, peça caindo, faróis, túnel e chuva; o que já é "cinematográfico" e o que não é; custo de desempenho no celular.
   e) SENSAÇÃO DE VELOCIDADE: o que transmite velocidade hoje (FOV, blur, partículas, som de vento e motor, vibração, objetos passando) e o que falta.
   f) VOZES E GATILHOS: quais gatilhos existem, quais disparam de verdade em cada fase, intervalo e chance.
   g) CAMINHÕES DOS CHEFES: para cada um dos 7, cabine, carroceria, massa, potência, aderência, tamanho/área frontal, aceleração, velocidade final, frenagem, estabilidade, resistência a dano e "empurrão" em colisão HOJE (tabela), e se o caminhão realmente muda o jeito de correr ou só a aparência. Diga se existe caminhão pequeno e leve entre eles e quais atributos da tabela do item 4 já existem na simulação e quais teriam que ser criados (a criação é só proposta na Parte 1). NÃO proponha mudar os atributos nem a evolução do caminhão do jogador (escopo do PROMPT_31).
   h) CHEFES: o que muda na pista entre ele e um rival comum e entre N1 e N2 (só velocidade? comportamento?). Tabela.

2. MEDIR A INTENSIDADE ATUAL (sem mudar o jogo), de forma reproduzível (regra D e adicional 4): crie uma ferramenta headless (tools_dev/) com bots de VÁRIOS ESTILOS de pilotagem (agressivo, defensivo, limpo/ideal, sempre pela esquerda, freia tarde, spam de buzina e farol, foge na frente) rodando nas 12 fases, com sementes fixas, e registre por corrida: ultrapassagens dadas e sofridas, trocas de liderança, quase-batidas, batidas, tempo em vácuo, distância média e MÁXIMA jogador-rival, segundos de "corrida morta" (rival a mais de X m por mais de Y s), quantas vezes o rival RETOMOU o contato depois de ser ultrapassado, e o maior tempo seguido sem evento marcante. Registre em cada linha: seed, versão do jogo, caminhão do jogador, rival/chefe, fase e trecho, dificuldade, condições iniciais, resultado e eventos relevantes. Saída em tabela e gráfico por fase, por chefe e por estilo de pilotagem. Meça também o tempo de quadro (IA, física, renderização, efeitos, memória) com 12 adversários. Esta é a régua da Parte 2: meta de um evento marcante a cada 15 a 25 s, nenhuma fase com mais de 40 s seguidos sem disputa, e o rival ultrapassado volta a ficar em contato na maioria das corridas, SEM assistência artificial.

3. DESENHO DA CORRIDA INTENSA (docs/CORRIDA_E_CHEFES.md, proposta para o Marco aprovar):
   a) RITMO DE DISPUTA (anti corrida morta), o coração do prompt, SEMPRE dentro das regras B, C e adicionais 2 e 3. Proponha um sistema em dados com: (1) o rival ultrapassado entra em modo "recuperar/atacar" e tenta voltar por mérito: usa o vácuo, escolhe a linha melhor, se aproxima nas retas e ataca por dentro ou por fora; (2) quando o rival está à frente e o jogador chega perto, ele DEFENDE (fecha a faixa, freia tarde, buzina) em vez de só seguir; (3) o rival que está atrás NÃO abandona a disputa: persiste, procura a brecha e reage a erros do jogador; (4) quando o jogador abre uma VANTAGEM LEGÍTIMA, o rival tenta alcançá-lo por mérito (linha, vácuo, trânsito, erros do jogador), SEM vantagens absurdas e SEM impedir uma vitória merecida; (5) quando a distância passa de um limite por muito tempo, o jogo cria disputa de formas legíveis (trânsito lento, erro do rival, janela de vácuo), sem trapaça de física; (6) parâmetros por perfil: persistência, paciência, agressividade, tolerância a risco, erro sob pressão. META: ZERO assistência numérica. Só proponha alguma se a medição da Parte 1 provar que a disputa não se sustenta sem ela, e nesse caso com TODAS as condições da assistência de ritmo da regra C (só recuperar contato, dentro do envelope físico, desligada no trecho final e em vantagem merecida, em dados, registrada na telemetria). Mostre o gráfico esperado de distância ao longo da corrida e como ele evita os dois extremos (corrida morta e corrida "grudada" artificial). O jogador que corre bem ainda pode ABRIR vantagem e VENCER, mas a vantagem precisa ser conquistada e exige atenção para ser mantida.
   b) ADAPTAÇÃO AO JOGADOR (inteligência adaptativa, regra B e adicional 2). Desenhe um "modelo recente do jogador" simples (contadores com janela deslizante) e como cada perfil reage. Exemplos que o desenho precisa cobrir:
      - Se o jogador sempre ultrapassa pela esquerda, o rival começa a proteger essa faixa.
      - Se o jogador freia muito tarde, o rival pode tentar aproveitar a oportunidade (ataca na saída da frenagem, ou recua para pegar o vácuo).
      - Se o jogador usa muito a buzina e o farol, o rival pode reagir conforme a sua personalidade (o esquentado se irrita e fica agressivo e erra mais, o frio ignora, o preciso passa a evitar o contato).
      - Se o jogador está atrás, o rival não deve simplesmente abandonar a disputa.
      - Se o jogador abre uma vantagem legítima, o rival deve tentar alcançá-lo sem receber vantagens absurdas.
      - Frenagens e mudanças bruscas de direção do jogador, e a tendência dele de atacar ou defender, também alimentam o modelo.
      Isso deve dar a sensação de estar disputando contra adversários inteligentes. Defina para cada reação: o que é observado, a janela de tempo, o limite máximo de reação, o tempo de "esquecimento" (a IA volta ao normal se o jogador muda de padrão) e como é determinístico. Garanta que a IA só usa informação que um piloto teria e que nenhuma reação é impossível.
   c) DIFICULDADE AJUSTÁVEL (proposta): Fácil / Normal / Difícil (e talvez "Chefão"), que mudam agressividade, persistência e intensidade da adaptação, não a física, os atributos nem a recompensa de forma injusta. Descreva a recompensa por dificuldade (sem vantagem comprável) e como combina com a progressão do PROMPT_31, sem alterá-la.
   d) COMPORTAMENTO DOS RIVAIS por dados: perfil com agressividade, defesa de faixa, paciência, uso de vácuo, tolerância a risco, erro sob pressão, reação à buzina e ao farol alto, temperamento. Estados simples e legíveis: perseguir, atacar, defender, recuperar, bloquear. Cada estado reconhecível pelo jogador (o rival liga o pisca, buzina, cola, se afasta). Rival comum ganha 3 a 4 perfis; chefe ganha perfil próprio (item 4).
   e) ULTRAPASSAGENS E ENCOSTADAS COM PESO: janela de ultrapassagem (limpa, apertada, forçada), "pressão" (indicador discreto quando alguém cola atrás ou você cola nele), vácuo mais perceptível, encostão de leve (contato que desestabiliza sem destruir, vindo da física normal, não de colisão fabricada), e consequências reais (peso, dano, perda de carga ao fechar ou ser fechado). Sem punir o jogador por tentar.
   f) SENSAÇÃO DE VELOCIDADE E IMPACTO: kick de FOV, vento no som, linhas de velocidade leves, vibração em passada rente, sacudida de câmera proporcional ao impacto, peça voando e faísca mais legíveis, buzina e Doppler do rival que passa. Tudo só visual e local, e sem esconder o que importa (regra F e adicional 6).
   g) MOMENTOS CINEMATOGRÁFICOS CURTOS (só visuais, desligáveis): whoosh na ultrapassagem apertada, slow-motion de 0,5 a 0,8 s numa batida forte ou ultrapassagem por centímetros (só câmera e áudio), câmera lateral rápida na largada, contagem com travelling, transição de luz em túnel, photo-finish na chegada apertada, relâmpago que ilumina o rival. Limite de frequência (ex.: no máximo 1 slow-motion a cada 20 s). A câmera nunca atrapalha o controle nem a visibilidade em ultrapassagens e colisões.
   h) CLIPE DO MELHOR MOMENTO (proposta, opcional): guardar os últimos segundos do melhor evento para a tela de resultado e (futuro) compartilhar. Descreva custo e ligação com o "Modo foto" do roadmap. Não implementar sem aprovação.
   i) CENAS DE SHOWCASE PARA O TRAILER: cena de teste isolada (game/scenes/dev/) com cenários prontos e repetíveis (ultrapassagem apertada na serra de noite, encostada e revanche, batida de chefe, duelo na chuva, túnel, largada), câmeras livres e opção sem HUD, para gravar um trailer de 30 s do jogo de verdade. Os cenários vêm da simulação real, nunca de colisão ou ultrapassagem fabricada.
   j) SOM E VOZ: mix de tensão (motor mais alto quando colado, música sobe na disputa), voz do rival reagindo ao comportamento e à adaptação, ducking como já existe.
   k) MULTIPLAYER: o servidor decide comportamento, adaptação e ritmo dos bots e os eventos; efeitos visuais são locais; entre jogadores humanos o ritmo de disputa NÃO se aplica (só aos bots). Descreva o que muda no protocolo e se precisa subir a versão.

4. PERSONALIDADE E CAMINHÃO DE CADA CHEFE (proposta inicial; o Claude Code confirma olhando a pasta, o retrato, o caminhão, as falas e as músicas de cada um, ajusta o que o visual pedir e registra o motivo).
   4.1 ATRIBUTOS DO CAMINHÃO (regra C: mudam os atributos, não as leis da física; só dos caminhões de rivais e chefes). Proponha os atributos que realmente existem na simulação e os que precisariam ser criados, com a tendência por porte. Ponto de partida para validar (e ajustar com o que a física permitir):
   | Atributo | Caminhão leve | Caminhão pesado | Observação |
   | Aceleração | Alta | Baixa | vem de massa e torque |
   | Velocidade final | Alta | Média/alta | o pesado só chega perto com motor bom |
   | Frenagem | Boa (pouca inércia) | Pior (distância maior, pior com carga) | |
   | Agilidade (troca de faixa) | Alta | Baixa | |
   | Aderência | Definida por pneu/suspensão e peso, não por porte | idem | definir o número real por caminhão |
   | Estabilidade em alta velocidade | Mais nervoso | Mais firme | |
   | Resistência a dano | Baixa | Alta | |
   | Empurrão em colisões | Baixo | Alto | quem tem mais massa desloca o outro; o leve é mais deslocado |
   | Área frontal / vácuo | Menor (cria menos vácuo, passa em brechas) | Maior (cria mais vácuo e bloqueia) | |
   | Estabilidade da carga | Mais sensível | Mais estável | |
   Regra de equilíbrio: nenhum perfil é melhor em tudo; quem ganha em um atributo perde em outro. Os atributos são FIXOS durante a corrida (alterar atributo no meio da corrida só com regra previamente definida em dados, aprovada pelo Marco, e registrada na telemetria).
   4.2 PERSONALIDADE. Para cada chefe: PERFIL DO CAMINHÃO (os atributos acima), ASSINATURA, FRAQUEZA legível, DICA (frase na intro do duelo e no Diário), como REAGE ao jogador (adaptação do item 3b na personalidade dele) e como o Nível 2 ou a revanche muda o COMPORTAMENTO (não só a velocidade):
   | Chefe | Ideia | Caminhão (perfil proposto) | Assinatura | Fraqueza | Como reage ao jogador | N2 / revanche |
   | 1 Daigo Tanaka (Primeiro Chefe, 男の道/鋼の魂, serra de Hakone) | "O muro" | médio, equilibrado, resistente | defende a faixa e fecha a porta | reage tarde a ultrapassagem por fora | protege a faixa por onde você passou mais vezes | antecipa e fecha os dois lados |
   | 2 Reika Nakamura (Gótica, 鬼火, viaduto) | "A assombração" | menor e leve, rápido em reta, frágil | cola na traseira, usa vácuo, some no retrovisor | perde aderência na chuva e em curva fechada | se você freia tarde, ataca na saída; buzina a irrita | tenta te empurrar para a pista externa |
   | 3 Takeshi Mori (Gordinho, festival, costa) | "O touro" | pesado e largo, acelera mal, muito resistente | empurra na troca de faixa e bloqueia | demora a sair de curva | se você tenta ultrapassar muito, bloqueia mais largo | usa o peso para fechar estreitamentos |
   | 4 Ren Kurogane (Jovem, 限界, vento) | "O relâmpago" | leve e ágil, velocidade final alta, frágil | troca de faixa o tempo todo, ultrapassa no risco | erra e bate quando pressionado | buzina e farol o deixam ainda mais arriscado | acerta mais, arrisca mais |
   | 5 Miyuki Kanzaki (Queixa, 紅の恋路, flores) | "A precisa" | médio-leve, ótima aderência, aceleração média | linha perfeita, vácuo, ultrapassa por onde você abre espaço | sem espaço ela perde ritmo | evita contato; se você brinca com buzina, ela pune o erro seguinte | pune cada erro seu e quase não erra |
   | 6 Renji Kuroda (Homem de terno, 帰らぬ季節, último, nível único) | "O executivo" | pesado e potente, estável | lê o seu estilo e ataca pelo lado descoberto | quebra o ritmo se você muda de tática | a adaptação mais forte do jogo (dentro dos limites) | adapta em tempo real |
   | 7 Daichi Shirogane (Yakuza, 黒い旅路, último, nível único) | "O chefe" | pesado, potente e resistente, o mais completo (mas com ponto fraco claro) | combina os estilos dos outros e muda de postura aos ~60% (segunda fase, regra previamente definida em dados) | pressão no começo, desgaste no fim | intimidação: reage à buzina e ao farol com agressividade | voz, buzina, farol |
   Para cada um, descreva também: (1) como a ASSINATURA e o CAMINHÃO aparecem na pista de forma legível, o jogador entende por que ele é rápido, lento, forte ou frágil; (2) as falas ligadas ao comportamento e à adaptação (o Daigo fala quando fecha a porta; a Reika Nakamura, quando some no retrovisor; o Takeshi, quando empurra), com gatilhos novos se precisar; (3) a RECOMPENSA EXCLUSIVA (kit do chefe do PROMPT_28, peça única, título e moldura no Perfil, página no Diário com a dica revelada ao vencer), SOMENTE como dados e gancho, sem alterar loja nem economia; (4) a DIFICULDADE como dado e como combina com a progressão do PROMPT_31 (níveis de oficina esperados em cada fase), sem duplicar atributos.
   Regra de justiça: com o caminhão de fábrica dá para vencer as fases 1 a 3 jogando bem; com os níveis certos a fase fica justa, não fácil; o chefe usa a MESMA física do jogador.

5. DADOS E EDITOR: proponha os campos novos em game/data/ (perfil de comportamento, adaptação, ritmo de disputa, perfil de caminhão, assinatura, fraqueza, dica, gatilhos de fala, gancho de recompensa) e como aparecem no editor de rivais (PROMPT_21), com ▶ para testar o comportamento numa corrida de bots.

6. ORÇAMENTO E RISCOS: custo de CPU da IA mais rica, com adaptação, no celular e no servidor (12 bots) frente aos 16,7 ms de referência, separado por IA, física, renderização, efeitos e memória; nível de detalhe da IA por distância (rivais distantes ou fora da área relevante) e alternativas antes de cortar qualquer comportamento; custo dos efeitos; risco de enjoo (slow-motion, shake); acessibilidade; risco de frustração (chefe injusto ou "grudado" demais); risco de a IA "parecer que lê a sua mente"; risco de quebrar o determinismo; quantos arquivos de voz novos e quanto custam no ElevenLabs.

7. ENTREGA DA PARTE 1: docs/CORRIDA_ATUAL.md (com a causa da corrida morta), docs/CORRIDA_E_CHEFES.md (tabelas, perguntas para o Marco), a ferramenta de medição com o resultado ATUAL por fase e por estilo de pilotagem, e um storyboard (imagem) de 3 momentos cinematográficos. Atualize ROADMAP e DECISOES. Confirme no Git que nada de gameplay foi modificado e liste os commits (pequenos e identificáveis). PARE e espere o Marco aprovar.
```

---

## PARTE 2 — Implementar (só depois de aprovar docs/CORRIDA_E_CHEFES.md)

```
/tarefa Implementar a CORRIDA INTENSA, o RITMO DE DISPUTA, a ADAPTAÇÃO AO JOGADOR e a PERSONALIDADE E O CAMINHÃO DOS CHEFES aprovados em docs/CORRIDA_E_CHEFES.md. Skills: godot-dekotora e arte-dekotora. Cumpra as REGRAS FIXAS A a G e as REGRAS ADICIONAIS OBRIGATÓRIAS 1 a 7 deste documento. Antes de tudo: verifique Git, branch, alterações pendentes e integridade; confira que a aprovação do Marco está registrada no topo de docs/CORRIDA_E_CHEFES.md (se não estiver, PARE) e implemente SOMENTE o que foi aprovado. Commits pequenos e identificáveis, um por item, para poder reverter isoladamente; testes a cada item. Rode a ferramenta de medição (mesmas sementes e estilos de pilotagem da Parte 1) antes e depois de cada item grande e registre as tabelas em docs/CORRIDA_RESULTADO.md.

1. DADOS: perfis de comportamento, adaptação, ritmo de disputa, perfis de caminhão dos rivais e chefes, assinaturas, fraquezas, dicas, gatilhos de fala e ganchos de recompensa em game/data/, com migração do que já existe (rivais e chefes atuais viram perfis equivalentes, sem perder nada; saves antigos continuam carregando).
2. IA DOS RIVAIS: estados e perfis aprovados (perseguir, atacar, defender, recuperar, bloquear), reconhecíveis na pista, determinísticos e iguais no servidor, mesma física do jogador e sem informação que um piloto não teria.
3. ADAPTAÇÃO AO JOGADOR: modelo recente do jogador (janela deslizante) e reações por perfil, como aprovado: proteger a faixa por onde o jogador mais ultrapassa, aproveitar frenagens tardias, reagir à buzina e ao farol conforme a personalidade, não abandonar a disputa quando está atrás e perseguir vantagem legítima sem receber vantagens absurdas. Determinística, limitada, com tempo de esquecimento, configurável em dados e sem reações impossíveis.
4. RITMO DE DISPUTA (corrida morta resolvida): o rival ultrapassado entra em recuperar/atacar; o rival à frente defende quando o jogador chega perto; a disputa é recriada de forma legível quando a distância cresce demais. Assistência numérica SÓ se o Marco aprovou na Parte 1, e então com todas as condições da regra C (recuperar contato, dentro do envelope físico do caminhão, desligada no trecho final e em vantagem merecida, em dados, desligável, REGISTRADA na telemetria). Corrida de bots nas 12 fases com distância máxima, recaptura de contato e segundos mortos dentro da meta, SEM depender de assistência.
5. DIFICULDADE AJUSTÁVEL: Fácil/Normal/Difícil (e o que o Marco aprovou) alterando agressividade, persistência e intensidade da adaptação; sem mudar física nem atributos nem dar vantagem comprável; seleção na tela de corrida e na Campanha; persistência no save com migração compatível.
6. ULTRAPASSAGEM E ENCOSTADA COM PESO: janela de ultrapassagem, indicador de pressão, vácuo mais perceptível, encostada leve vinda da física normal, consequências de fechar e ser fechado, tudo na simulação e igual no servidor.
7. SENSAÇÃO DE VELOCIDADE E IMPACTO e MOMENTOS CINEMATOGRÁFICOS: os aprovados, só visuais e locais, com limite de frequência, sem esconder obstáculos, rivais ou informação importante, sem comprometer a visibilidade em ultrapassagens e colisões, sem interferir nos comandos, respeitando a acessibilidade e desligados em "Reduzir efeitos". Teste automático de que NENHUM deles altera a simulação, o tempo ou o resultado (corrida com e sem efeitos tem o mesmo resultado, bit a bit).
8. CHEFES: cada um com caminhão de perfil próprio (os atributos aprovados, fixos durante a corrida), assinatura, fraqueza, reação ao jogador e comportamento de N1/N2/revanche aprovados; Renji adaptando em tempo real (dentro dos limites); Daichi com a mudança de postura aos ~60% por regra definida em dados. Intro do duelo mostra o apelido do estilo, o perfil do caminhão e a dica; o Diário revela a dica completa ao vencer. Dificuldade em dados, combinada com o PROMPT_31 sem alterar a evolução do caminhão do jogador.
9. FALAS E VOZ: gatilhos novos ligados ao comportamento e à adaptação; texto exato para colar no ElevenLabs, nome do arquivo, duração alvo e direção de interpretação em docs/AUDIO_VOZES.md e CSV; japonês novo em docs/REVISAO_JAPONES.md. O jogo funciona sem os arquivos que faltarem (legenda aparece, sem som, sem erro).
10. SOM DE TENSÃO: mix de disputa (motor, música, voz) com ducking e volume próprio.
11. RECOMPENSAS EXCLUSIVAS: SÓ os ganchos em dados (qual chefe libera qual kit, peça única, título e moldura), registrados uma vez por vitória e validados no servidor. NÃO alterar loja, economia nem garagem; a ligação final com o PROMPT_28 acontece quando ele for implementado.
12. EDITOR DE RIVAIS: os campos novos com ▶ para testar o comportamento numa corrida de bots.
13. CENAS DE SHOWCASE: a cena de teste isolada com os cenários prontos e repetíveis para gravar o trailer, com câmeras livres e opção sem HUD, a partir da simulação real.
14. CLIPE DO MELHOR MOMENTO: só se o Marco aprovou na Parte 1.
15. FLAGS em game/data/economy/flags.tres: corrida_intensa, rivais_adaptativos, ritmo_disputa, corrida_cinematica, chefes_personalidade, dificuldade_ajustavel (cada um liga e desliga o seu), com a demo ligada em tudo.
16. TESTES (reproduzíveis, regra D e adicional 4): cada teste registra seed, versão do jogo, caminhão do jogador, rival ou chefe, fase e trecho, dificuldade, condições iniciais, resultado e eventos relevantes. Cobrir: cada perfil se comporta como descrito; cada reação adaptativa dispara com o padrão certo e esquece quando o padrão muda; a IA não usa informação futura (cenário em que a informação existe e o rival não pode agir sobre ela); nenhuma reação impossível; nenhum rival com física melhor que a do jogador e atributos fixos na corrida; qualquer assistência (se aprovada) dentro do envelope, desligada no trecho final e na telemetria; as 12 fases com a intensidade-alvo (um evento marcante a cada 15 a 25 s, nenhum trecho de mais de 40 s sem disputa, rival ultrapassado volta ao contato na maioria das corridas) com TODOS os estilos de pilotagem e sem assistência artificial; o jogador que corre bem abre vantagem e vence; cada caminhão de chefe ganha em um atributo e perde em outro; determinismo cliente x servidor; efeitos não alteram o resultado; ritmo de disputa e adaptação não se aplicam entre humanos no online; chefe 1 vencível com caminhão de fábrica e chefes finais exigindo progressão; tempo de quadro com 12 adversários (IA, física, renderização, efeitos, memória) dentro do orçamento de 16,7 ms no PC e sem pico acima de 50 ms no celular do Marco, com IA em nível de detalhe por distância sem perder comportamento importante; Reduzir efeitos funciona; câmera não esconde nada importante; falas sem arquivo não quebram; saves antigos migram; garagem, economia, progressão, peças, personalização, autenticação e salvamento sem regressão.
17. CRITÉRIOS DE APROVAÇÃO (regra adicional 7): só dê um item como concluído quando os testes relacionados rodaram e passaram, não há regressão, o comportamento foi validado em diferentes fases e dificuldades, o desempenho foi medido, a documentação foi atualizada e o commit está identificado. Se algum requisito não puder ser atendido, documente o motivo e apresente uma alternativa antes de prosseguir.
18. ENTREGA: tabela antes/depois da intensidade por fase, por chefe e por estilo de pilotagem (com o gráfico de distância jogador-rival e a telemetria de assistência), tabela do tempo de quadro, vídeo ou prints de 3 momentos cinematográficos (PC e celular), lista de chefes com caminhão/assinatura/fraqueza/dica/reação, lista "Gerar no ElevenLabs" por voz, lista de commits, itens PRECISA MARCO, o que ficou para depois (clipe compartilhável, ranked, guildas, ligação das recompensas com a loja). Atualizar ROADMAP, DECISOES e STATUS.
```
