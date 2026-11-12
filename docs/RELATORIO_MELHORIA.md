# Relatório da rodada de melhoria (T-362)

Branch: `melhoria-fable-2026-11` (saiu da `main` em `92ab1479`; a `main` não foi alterada). Datas: 2026-11-11 e 12.
7 commits, um por fase. Lista do que foi encontrado antes de mexer: `docs/AUDITORIA_MELHORIA.md`.

## Resumo em 6 linhas

1. **Controles na tela novos**: pedais de metal desenhados, bem menores; cada dedo tem o seu controle (dá para
   acelerar, virar, trocar de câmera e buzinar ao mesmo tempo); no PC não aparece nenhum botão.
2. **Dica de controles** nas 3 primeiras corridas, só com o esquema do aparelho em uso; "Rever controles" na pausa e
   nas Opções. A pausa foi refeita no kit de UI e agora existe **botão de pausa no celular**.
3. **HUD menor e fora da pista**: velocímetro do celular foi de 39% para 28% da altura da tela; relógios de
   32% × 33% para 23% × 29%.
4. **67 textos reescritos** com voz de estradeiro, em português e inglês; glossário em `docs/GLOSSARIO_TEXTOS.md`.
5. **Noite mais limpa**: poças de luz dos postes suaves (a pista não fica mais toda laranja) e céu com metade das estrelas.
6. **Corrida sem travadinha** (na medição): pior quadro à noite caiu de 38–50 ms para 16–25 ms; nenhum quadro acima
   de 33 ms. O botão Voltar do Android não fecha mais o jogo no meio da corrida.

## O que mudou, por fase

### Fase 0 — auditoria (`02729ba0`)
Sem código de jogo. Números de base, 22 capturas, suíte de testes de base e a lista priorizada. Ferramentas novas:
`tools/measure_melhoria.sh`, `tools/capture_melhoria.sh`, `tools/run_tests_parts.sh`.

### Fase 1 — controles touch (`32f5bcd4`)
- **Só aparecem quando o último dispositivo usado foi toque.** Teclado, mouse ou controle: somem. Tocou na tela:
  voltam. Opções > Controles > **Controles na tela = Auto / Sempre / Nunca**.
- **Acelerador = pedal** de metal com sulcos, pivô na base e LED, no canto de baixo à direita (15,5% da altura da
  tela; a área de toque invisível vai até as bordas). Ao apertar, a placa inclina, a sombra encolhe e o LED acende em
  70 ms. **Freio** = pedal menor à esquerda dele. Deslizar o dedo de um para o outro troca de pedal sem levantar.
- **Setas ◀ ▶ de 64 dp** (eram 122 dp). **Buzina, voz, olhar, câmera, pedir passagem e pausa** com 45–51 dp, vidro
  escuro semitransparente, ícones desenhados em código (sem emoji, sem texto).
- **Multitoque de verdade**: cada controle guarda o dedo que o pegou. Teste automático com 4 dedos ao mesmo tempo.
- **Opções novas** (Controles > Toque e vibração): tamanho 70–130%, canhoto, fugir do entalhe, acelerador
  progressivo (desligado por padrão), trocar de faixa inclinando o celular, vibração curta ao tocar.
- Câmera no celular: toque curto = próxima câmera; **segurar = visão de dentro da cabine**.

### Fase 2 — dica de controles (`82193c9b`)
- Na contagem, uma tira pequena embaixo: **PC** = teclas desenhadas (lidas do Input Map: W ▲ ACELERA · S ▼ FREIA ·
  A D ◀ ▶ VIRA · H BUZINA · C CÂMERA); **controle** = RT, LT, analógico, X, Y; **celular** = etiquetas apontando para
  os pedais e botões de verdade.
- Some na largada; qualquer tecla ou toque fecha. Aparece nas **3 primeiras corridas** (contador gravado no
  `settings.cfg` sem tocar nas outras opções). Depois: botão **REVER CONTROLES** na pausa e em Opções > Controles.
- **Pausa refeita no kit** (placa de aço, faixa, neon só no botão principal) e **botão de pausa no celular**
  (canto de cima à esquerda): antes não havia como pausar no celular.

### Fase 3 — HUD e layout (`c53f6339`)
As peças do HUD (velocímetro, setas, segmentos, relógios, radar) continuam as mesmas; mudaram tamanho e lugar.

| Peça | Antes | Depois |
| --- | --- | --- |
| Velocímetro no celular | 39% da altura, no meio-baixo, sobre a pista | 28%, em pé ao lado dos pedais, fora das faixas |
| Relógios no celular | 32% × 33% da tela | 23% × 29% (mais estreitos: rótulos VIAGEM / PRAZO) |
| Relógios no PC | 32% × 27% | 23% × 24% |
| Velocímetro no PC | 31% da altura | 26% |
| Ícones de câmera/cabine no celular | 2 caixas cinza | saíram (o botão de toque faz o trabalho; fica só o nome da câmera) |
| Legenda da fala do rival (PC) | em cima do caminhão | abaixo dele |

Testado em 16:9, 20:9 e tablet 4:3, destro e canhoto, com e sem entalhe (`test_hud_t362`).

### Fase 4 — textos (`089df58a`)
67 valores reescritos em pt-BR e inglês, chaves iguais. Exemplos: JOGO EM PAUSA → NO ACOSTAMENTO · LARGOU! →
PÉ NA TÁBUA! · TEMPO ESGOTADO! → ESTOUROU O PRAZO · MULTIPLAYER → ONLINE · "combo" → "embalo" · "Tente de novo pelo
mercado de fretes" → "O Mercado tem outro frete". Regras e termos fixos em `docs/GLOSSARIO_TEXTOS.md`; o teste
`test_text_tone_t362` trava frase proibida, exclamação em aviso de sistema e símbolo que a fonte não tem.
As falas dos rivais e os nomes de peças não foram mexidos (já tinham voz própria).

### Fase 5 — visual (`d17b6515`)
Cada mudança só entrou com par antes/depois no mesmo ponto (câmera livre): `docs/capturas/fase5/par_noite_pc.png`
e `par_noite_cel.png`.

| Avaliado | Resultado |
| --- | --- |
| Poças de luz dos postes | **Entrou.** Queda suave (sem a borda marcada no asfalto) e 60% da força no Ultra: a pista deixou de ficar toda laranja |
| Céu e estrelas | **Entrou.** Metade das estrelas, nenhuma no clarão do horizonte: não parece mais neve |
| Correção de cor de dia no celular | **Testada e descartada**: sem diferença visível no par |
| Halo dos postes, faixas acesas à noite | Conferido: já existem e estão bons |
| Tonemap, glow, névoa, túnel, faróis, linhas de vento, FOV, faíscas, suspensão, rodas, neon | Já existiam (T-091 a T-291); não havia ganho claro a provar |

### Fase 6 — bugs e desempenho (`0492fef2`)
- **Travadinhas**: a causa era dupla. (1) O jogo construía cada shader na 1ª vez que um tipo de objeto aparecia
  (cenário entrando na vista, a 1ª seta, a 1ª fumaça). (2) Cada som e cada fala de rival eram lidos do disco na 1ª
  vez que tocavam. Agora uma cópia de cada tipo de malha é desenhada durante a abertura/contagem (748 tipos, ~2 s
  com o cache) e os sons e falas são lidos em segundo plano na montagem da corrida.
- **Voltar / Esc**: Esc no PC e o Voltar do Android apertam o VOLTAR da tela de cima; na corrida pausam. Antes o
  Voltar do Android fechava o jogo no meio da corrida.
- **Os dois bugs dos prints**, conferidos:
  - *Pagamento 66.520 ¥ × soma 54.720*: o print era da tela antiga, que mostrava um valor de demonstração escrito à
    mão e não tinha a linha do bônus de Fama. Já estava corrigido (T-328). Hoje: 48.000 − 2.880 + 24.000 + 5.900 =
    75.020 e as linhas somam o total (`docs/capturas/fase0/pc_vitoria.png`). A regra é: frete × carga inteira +
    bônus de posição + Fama × 50 ¥.
  - *Diário com 0:11 / 0:12 / 0:07*: eram recordes gravados por corridas de teste que começavam perto da chegada.
    Já estava corrigido (T-328 ignora tempo impossível; T-354 esconde recorde do trecho antigo). O perfil atual do
    PC não tem nenhum recorde gravado.

## Números: antes × depois

PC do Marco (i3-8100, RX 580). "Celular emulado" = renderizador do celular, qualidade Média, no PC.
**Nenhum celular estava ligado no `adb`: FPS, temperatura e bateria do aparelho real não foram medidos.**

### Travadinhas à noite (celular emulado, 2.400 quadros, cache de shader normal)

| Rota | Pior quadro antes → depois | Quadros > 33 ms | 1% pior (FPS) |
| --- | --- | --- | --- |
| Litoral | 49 ms → **25 ms** | 4 → **0** | 23,6 → **52,0** |
| Viaduto | 38 ms → **16 ms** | 3 → **0** | 26,2 → **80,6** |
| Montanha | 50 ms → **18 ms** | 1 → **0** | 28,1 → **63,8** |

### PC Ultra (1920x1080, noite)

| Rota | FPS médio antes → depois | Pior quadro | Chamadas de desenho | Vídeo (MB) |
| --- | --- | --- | --- | --- |
| Litoral | 57,7 → 57,9 | 22 → 23 ms | 1767 → 1716 | 1198 → 1184 |
| Viaduto | 54,6 → 57,7 | 23 → 31 ms | 2423 → 2420 | 1283 → 1268 |
| Montanha | 51,2 → 53,1 | 55 → 30 ms | 1888 → 1852 | 1204 → 1189 |

### Celular emulado, dia

| Rota | FPS médio antes → depois | Pior quadro | RAM (MB) | Vídeo (MB) |
| --- | --- | --- | --- | --- |
| Litoral | 120,0 → 154,0 | 31 → 21 ms | 149 → 154 | 186 → 190 |
| Montanha | 136,0 → 145,4 | 24 → 10 ms | 151 → 157 | 185 → 185 |

Leitura honesta:
- **FPS médio, chamadas de desenho e memória ficaram iguais** (as diferenças de FPS médio estão dentro do ruído:
  outra sessão usava o mesmo PC durante parte das medições). O ganho real é a **regularidade**: sem quadros lentos.
- **Carregamento da corrida**: medido lado a lado no PC Ultra, 34–35 s com o pré-aquecimento e 34 s sem: não piorou,
  mas **também não melhorou** (era 31 s na base). Continua sendo o maior incômodo de desempenho.
- **Na 1ª corrida depois de instalar** (shaders ainda não guardados no aparelho) a contagem pode esperar até 6 s a
  mais, e sobram 3 travadinhas de ~135 ms nos primeiros 10 s que **não consegui identificar** (não são malha, som
  nem fala). Da 2ª corrida em diante não aparecem.

Tabelas completas: `docs/capturas/fase0/medidas_base*.md` e `docs/capturas/fase6/medidas_depois_*.md`.

## Testes

Suíte inteira (`bash tools/run_tests_parts.sh`), em cópia separada do commit de cada etapa:

| Commit | Testes | Falhas |
| --- | --- | --- |
| Base (`main`) | 1.009 | 5 (rivais do Modo Criador, já existiam) |
| Fase 1 | 992 (o grupo `test_a*`, 29 testes, não terminou nessa rodada; passou nas seguintes) | as mesmas 5 |
| Fase 4 | 1.036 | as mesmas 5 |
| Fase 6 (final) | SUITE_FINAL |

33 testes novos: `test_touch_t362` (12), `test_hint_t362` (6), `test_hud_t362` (4), `test_text_tone_t362` (5),
`test_warmup_t362` (6).

## Capturas

`docs/capturas/fase0` (base) … `fase6`, sempre PC (1920x1080) e celular (2400x1080); `fase3` tem também celular
16:9 e tablet; `fase4/en` em inglês; `fase5` tem os pares antes/depois. Para refazer: `bash tools/capture_melhoria.sh faseN`.

## Decisões pequenas que tomei (regra 7) — diga se quiser diferente

| Decisão | Escolha |
| --- | --- |
| Pisca | **Não criei botão de pisca.** Neste jogo o pisca é o 1º toque da seta (2º toque troca de faixa); um botão separado mudaria a simulação |
| Pausa no celular | Canto de cima à esquerda; a POSIÇÃO andou para o lado |
| Cabine no celular | Segurar o botão da câmera 0,45 s |
| Canhoto | Espelho inteiro (pedais à esquerda); a seta ◀ continua à esquerda da ▶ |
| Vibração curta ao tocar | Desligada por padrão |
| Inclinação | Voltou como opção: ~12° = um toque de seta para aquele lado (estava no código, mas nada lia) |
| "Opções" × "Configurações" | Uma palavra só: OPÇÕES (menu, pausa e título da tela) |
| "Passing" | Na tela virou "pedir passagem"; o nome interno continua |
| "combo" | Na tela virou "embalo" |
| Dica na corrida de teste | Não aparece nem conta em corrida de depuração, de captura ou sem janela |

## Pendências

1. **Medir no celular de verdade**: FPS, temperatura e bateria em corrida longa (roteiro `docs/MEDICAO_CELULAR.md`).
2. **Carregamento de ~31–34 s no PC Ultra / ~15 s no modo celular**: precisa de uma tela de carregamento com
   leitura em segundo plano. É mudança grande; não entrou.
3. **3 travadinhas de ~135 ms na 1ª corrida depois de instalar** (0,3 s, 7,7 s e 9,0 s): causa não achada.
4. **Mar pálido de dia no celular** (quase branco; no PC é azul): visto na fase 5, não investigado.
5. **5 testes dos rivais** falham porque `game/data/rivals/` tem as suas edições do Modo Criador. Decida: ajusto os
   testes aos rivais novos ou você devolve os originais?
6. **Texturas sem compressão**: a auditoria apontou 484, mas são texturas de 1–2 KB de dentro dos modelos (495 KB no
   total): não vale mexer. As grandes (murais, pinturas) já são comprimidas. Sobram 3 de asfalto/concreto de 1024 px
   (~12 MB de vídeo a mais no celular); comprimir pode marcar o asfalto em blocos: fica para você decidir.
7. **Juntar com o trabalho da outra sessão** (T-363 a T-371, na `main`, ainda sem commit): os dois lados mexeram em
   `race_scene_3d.gd`, nos dois arquivos de texto (`pt-BR.json`, `en.json`) e em `result_screen.gd`. Vai precisar de
   um merge com cuidado.

## Japonês para revisar

Nenhuma linha nova. A rodada não criou nem alterou japonês. `docs/REVISAO_JAPONES.md` lista onde está o japonês
que já existe, caso queira mandar para um nativo.

## Como testar e comparar com a `main`

APK_SECAO
