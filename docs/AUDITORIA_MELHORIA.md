# Auditoria da rodada de melhoria (T-362, fase 0)

Data: 2026-11-11 · branch `melhoria-fable-2026-11` (saiu da `main` em `92ab1479`) · nenhum código de jogo foi
alterado nesta fase. As fases 1 a 6 atacam a lista abaixo, **na ordem da prioridade** dentro de cada fase.

Como foi medido: PC do Marco (i3-8100, RX 580, Windows 10, monitor 1920x1080), um processo do Godot por vez.
- **PC Ultra** = Forward+, qualidade 3, vida do cenário ligada, janela 1920x1080, sem toque.
- **Celular emulado** = renderizador Compatibility (o do aparelho), qualidade Média, vida desligada, toque ligado,
  janela 1200x540 (mesmo layout de 2400x1080). **Não é o aparelho**: nenhum celular estava ligado no `adb`. O FPS do
  aparelho real só o Marco consegue medir (Opções > Avançado > Medidor de desempenho; roteiro `docs/MEDICAO_CELULAR.md`).
- Ferramentas novas (em `tools/`): `measure_melhoria.sh` (tabela de FPS/memória), `capture_melhoria.sh` (as mesmas
  capturas em toda fase), `run_tests_parts.sh` (suíte em partes: o PC fica sem memória com tudo num processo só).
- **Atenção (duas sessões no mesmo PC)**: enquanto esta auditoria rodava, outra sessão trabalhava na mesma pasta
  (tarefas T-363 a T-371, ainda sem commit). Para não misturar, a rodada passou a trabalhar numa **cópia isolada da
  branch** (`.claude/worktrees/melhoria-fable`, um "worktree" do git) e a pasta principal voltou para a `main` com o
  trabalho da outra sessão intacto. As medidas da seção 1 foram **reconferidas na cópia isolada** (tabela
  "Conferência" abaixo); as 5 falhas de teste da seção 6 são as mesmas do LOG da T-360, de antes das duas sessões.

## 1. Números de base

Corrida desde a largada, caminhão andando sozinho, 2.400 quadros, sem vsync. "Carrega" = do duplo clique até o
2º quadro da corrida. ">33 ms / >50 ms" = quadros lentos (travadinhas). Arquivo: `docs/capturas/fase0/medidas_base.md`.

| Caso | Rota | Hora | Carrega (s) | FPS médio | 1% pior | Pior quadro (ms) | >33 ms | >50 ms | Desenhos | Triângulos | RAM (MB) | Vídeo (MB) | Texturas (MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PC Ultra | Litoral | noite | 31,6 | 57,6 | 23,0 | 85 | 1 | 1 | 1775 (pico 2350) | 912 mil | 305 | 1198 | 970 |
| PC Ultra | Litoral | dia | 31,1 | 55,9 | 43,0 | 24 | 0 | 0 | 1677 (pico 2190) | 893 mil | 303 | 1200 | 971 |
| PC Ultra | Viaduto | noite | 32,4 | 54,6 | 44,8 | 23 | 0 | 0 | 2423 (pico 2945) | 1108 mil | 331 | 1283 | 969 |
| PC Ultra | Montanha | noite | 29,6 | 51,2 | 26,1 | 55 | 1 | 1 | 1888 (pico 2539) | 1006 mil | 304 | 1204 | 975 |
| PC Ultra | Montanha | dia | 29,9 | 50,2 | 34,1 | 35 | 1 | 0 | 1786 (pico 2264) | 960 mil | 303 | 1204 | 976 |
| Cel. emulado | Litoral | noite | 15,4 | 117,8 | 6,8 | 150 | 5 | 5 | 784 (pico 856) | 390 mil | 150 | 200 | 69 |
| Cel. emulado | Litoral | dia | 14,3 | 120,0 | 33,5 | 31 | 0 | 0 | 800 (pico 980) | 393 mil | 149 | 186 | 72 |
| Cel. emulado | Viaduto | noite | 16,1 | 130,6 | 11,8 | 136 | 1 | 1 | 735 (pico 809) | 547 mil | 170 | 232 | 72 |
| Cel. emulado | Montanha | noite | 14,1 | 124,4 | 10,3 | 132 | 4 | 2 | 841 (pico 989) | 433 mil | 153 | 200 | 75 |
| Cel. emulado | Montanha | dia | 14,1 | 136,0 | 53,7 | 24 | 0 | 0 | 818 (pico 870) | 428 mil | 151 | 185 | 76 |

**Conferência na cópia isolada** (mesmo comando, mais tarde, só os casos de noite; `medidas_base_conferencia_*.md`):

| Caso | Rota | Hora | Carrega (s) | FPS médio | 1% pior | Pior quadro (ms) | >33 ms | >50 ms | Desenhos | Triângulos |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PC Ultra | Litoral | noite | 48,1 (1ª vez na cópia) | 57,7 | 47,7 | 22 | 0 | 0 | 1767 (pico 2387) | 905 mil |
| Cel. emulado | Litoral | noite | 17,2 | 120,6 | 23,6 | 49 | 4 | 0 | 773 (pico 859) | 376 mil |
| Cel. emulado | Viaduto | noite | 15,8 | 125,4 | 26,2 | 38 | 3 | 0 | 729 (pico 771) | 530 mil |
| Cel. emulado | Montanha | noite | 15,1 | 117,0 | 28,1 | 50 | 1 | 1 | 825 (pico 980) | 422 mil |

O FPS médio, as chamadas de desenho e os triângulos **batem** com a 1ª tabela. O que muda é a travadinha: na 2ª
vez o pior quadro cai de 120–150 ms para 38–50 ms, porque o Godot guarda os shaders já compilados no disco
(`shader_cache`). Ou seja: **a travadinha grande é da 1ª corrida depois de instalar/atualizar** (é o que o
jogador novo sente no celular) e sobra uma menor (1 a 4 quadros acima de 33 ms) em toda corrida.

Leitura:
- **Travadinha de 120–150 ms à noite na 1ª vez** (38–50 ms nas seguintes), sempre entre 10,7 s e 12,1 s de
  corrida, só no renderizador do celular (de dia não acontece). É algo que aparece pela 1ª vez nesse ponto e
  compila shader na hora. No PC Ultra o pior quadro é 22–85 ms.
- **Carregar a corrida leva ~31 s no PC Ultra e ~15 s no modo do celular** (no aparelho real será mais).
- PC Ultra anda a 50–58 FPS em 1080p com 1.700–2.400 chamadas de desenho e ~1 milhão de triângulos: perto do
  limite da RX 580. Qualquer efeito novo no Ultra precisa caber sem baixar de 50.
- O processo do Godot chega a **3,8 GB de memória do Windows** no PC Ultra (a "RAM" da tabela é só a memória
  estática do motor).
- Menu principal (PC Ultra): 75 FPS, 972 MB de vídeo.

Console durante as 10 corridas medidas e as 22 capturas: **nenhum `ERROR`, `SCRIPT ERROR` ou `WARNING`**; só as
linhas `PICO:` das travadinhas. Nós órfãos/vazamentos e testes: ver seção 6.

## 2. Capturas de base (`docs/capturas/fase0/`)

`pc_*.png` (1920x1080) e `cel_*.png` (2400x1080): menu, garagem, opções (Gráficos e Controles), corrida de dia
(Litoral), corrida de noite (Viaduto), contagem, duelo (abertura), pausa, vitória, derrota. Perfil de demonstração,
nunca o do Marco. Refazer em qualquer fase: `bash tools/capture_melhoria.sh faseN`.

## 3. Lista priorizada (impacto × esforço)

Impacto: A = o jogador sente em toda corrida · M = sente às vezes · B = acabamento. Esforço: P / M / G.

### Fase 1 — controles touch

| # | Problema (medido) | Impacto | Esforço |
| --- | --- | --- | --- |
| C1 | **Botões grandes demais**: setas com 122 dp de diâmetro, GO com 128 dp, FREIO 83 dp. Com a área de toque, os 8 botões cobrem ~1/5 da tela (ver `cel_corrida_dia.png`) | A | M |
| C2 | **Botões aparecem no PC**: a corrida usa `DisplayServer.is_touchscreen_available()`, que é sempre verdadeiro aqui porque o projeto emula toque pelo mouse. Não existe "último dispositivo usado" | A | M |
| C3 | **Não existe pausa no celular** (só a tecla Esc / Start do controle) e o botão **Voltar do Android fecha o jogo** no meio da corrida (`quit_on_go_back` padrão) | A | P |
| C4 | Câmera, cabine e retrovisor no celular são cliques de mouse emulado: **só o 1º dedo conta**. Com o acelerador apertado, não dá para trocar de câmera | A | M |
| C5 | Um dedo que desliza troca para QUALQUER botão (dá buzina sem querer); não há regra de pedal ↔ pedal | M | P |
| C6 | Inclinação do celular: `Settings.use_tilt` existe, mas **nada lê** (ficou morta quando a direção virou toque por faixa) e não aparece nas Opções | M | P |
| C7 | Sem opção de canhoto, de área segura para os botões, de vibração curta ao tocar, de acelerador progressivo; tamanho vai até 150% | M | P |
| C8 | Rótulos fixos no código: "GO", "FREIO", "P" (`touch_controls.gd`) | B | P |

Sobre o **pisca**: neste jogo o pisca É o 1º toque da seta de direção (regra da T-100/T-170: 1º toque liga a seta,
2º troca de faixa). Um botão de pisca separado mudaria a simulação, que está fora do escopo: **não foi criado**.

### Fase 2 — dica de controles

| # | Problema | Impacto | Esforço |
| --- | --- | --- | --- |
| D1 | Não há dica de controles. Na contagem só aparece "TOQUE: LIGA A SETA · TOQUE DE NOVO: TROCA DE FAIXA", igual para teclado, controle e toque | A | M |
| D2 | A tela de **pausa** é a última com o visual antigo (cartões lisos arredondados, fonte antiga): fora da `DIRECAO_UI.md` | M | P |

### Fase 3 — HUD e layout

O "prompt 8" (velocímetro analógico, setas, status por segmentos, relógios, radar) **já está aplicado** (T-202):
a fase 3 preserva as peças e só mexe em posição, escala e legibilidade.

| # | Problema (medido nas capturas) | Impacto | Esforço |
| --- | --- | --- | --- |
| H1 | Celular: **velocímetro com 39% da altura da tela**, no meio-baixo, em cima da pista ao lado do caminhão | A | M |
| H2 | Painel dos relógios: **32% da largura × 33% da altura** no celular (32% × 27% no PC) | A | M |
| H3 | A legenda da fala do rival cai **em cima do caminhão do jogador** no PC (60% da altura) | M | P |
| H4 | Ícones de câmera e cabine: caixas cinza lisas, grandes, dois ícones de câmera no celular depois da fase 1 | B | P |
| H5 | Escala por DPI só AUMENTA o HUD no celular (1,0–1,25); em tablet as peças ficam enormes; os botões não tinham escala por DPI | M | P |

### Fase 4 — textos

1.482 chaves em pt-BR e en (iguais nos dois). A varredura achou pouco "texto de IA", o que há é mais seco/técnico:

| # | Achado | Onde |
| --- | --- | --- |
| T1 | 29 textos com "!" (a maioria é fala de rival e aviso do HUD; os de sistema saem) | `hud.*`, `result.*`, `campaign.*` |
| T2 | Frases que explicam o óbvio ou mandam "tentar de novo" | `result.why_no_fame`, `result.why_lose`, `options.*_hint` |
| T3 | Títulos em inglês genérico | `menu.multiplayer`, "Passing", "combo" |
| T4 | Tom de manual, não de estradeiro: "JOGO EM PAUSA", "TEMPO DE PERCURSO", "Você chegou em 1º e entregou a carga com…" | `race.*`, `hud.clock.*`, `result.why_*` |
| T5 | 2 chaves com símbolo de seta (→) em fonte que não tem o desenho | `market.last`, `lobby.is_ready` |
| T6 | Texto fixo no código: só "GO"/"FREIO"/"P" (C8), "FPS %d" e "km/h" (unidade) | `touch_controls.gd`, `race_hud.gd`, `speed_gauge.gd` |

Acentuação: sem erro encontrado. Japonês na interface: nenhum (regra T-309 continua valendo).

### Fase 5 — visual da pista e do mundo

O jogo já tem tonemap ACES, glow, névoa, céu por shader, SSAO/SSR/SDFGI/névoa volumétrica no Ultra, reflexo falso
no asfalto, rastro de lanterna, linhas de velocidade, FOV, tremor, faíscas, suspensão e rodas girando (T-091 a
T-219). O que as capturas de base mostram que ainda dá ganho visível:

| # | Achado (captura) | Impacto | Esforço |
| --- | --- | --- | --- |
| V1 | Noite no PC Ultra: **poças de luz laranja estouradas** dos postes tomam a pista inteira (`pc_corrida_noite.png`) | A | M |
| V2 | Céu da noite: **estrelas grandes e densas demais**, parecem neve (PC e celular) | M | P |
| V3 | Dia: asfalto e horizonte chapados; prédios distantes cinza-claro sem camadas de neblina | M | M |
| V4 | Faixas e zebras à noite: conferir com a câmera livre se "acendem" o bastante longe do farol (celular) | M | P |
| V5 | Postes: conferir de perto se a lâmpada tem halo próprio ou só a poça no chão | M | M |
| V6 | Ideias da lista do pedido a avaliar com antes/depois: neon sob o caminhão na corrida, reflexo no cromo, túnel | B | M |

Cada item só entra se o par ANTES/DEPOIS no mesmo ponto (câmera livre) mostrar ganho e o FPS não cair.

### Fase 6 — bugs e desempenho

| # | Achado | Impacto | Esforço |
| --- | --- | --- | --- |
| B1 | **Pagamento 66.520 ¥ × soma 54.720**: o print era da tela antiga com dado de demonstração fixo (`"pay": 66520` escrito à mão) e sem a linha do bônus de Fama. Já corrigido na T-328: hoje a tela mostra 48.000 − 2.880 + 24.000 + 5.900 = **75.020** e as linhas somam o total (`pc_vitoria.png`; teste `test_audit_t328`). Regra real: frete × carga inteira + bônus de posição + Fama × 50 ¥. **Falta só**: conferir uma corrida de verdade ponta a ponta | A | P |
| B2 | **Diário com 0:11 / 0:12 / 0:07**: eram "recordes" gravados por corridas de depuração que começavam perto da chegada (`--start=`). Corrigido na T-328 (tempo impossível é ignorado e nunca gravado) e na T-354 (recorde do trecho antigo fica escondido). **Falta só**: conferir o perfil real do Marco | A | P |
| B3 | Travadinha de 120–150 ms aos ~11 s de corrida à noite (seção 1): achar o que aparece e pré-aquecer | A | M |
| B4 | Carregamento da corrida: 31 s (PC Ultra) / 15 s (modo celular) | M | G |
| B5 | Texturas 3D sem compressão de vídeo (ASTC/ETC2): 484 em `vehicles/dekotora`, 50 em `vehicles/traffic`, asfalto e concreto de 1024 px (`textures/cc0`). **Conferido na fase 6: alarme falso para as 484** (são texturas de 1–2 KB de dentro dos modelos, 495 KB no total; as grandes já são comprimidas). Sobram as 3 de asfalto/concreto (~12 MB de vídeo): decisão do Marco | B | P |
| B6 | Esc / Voltar não volta de nenhuma tela (só o botão VOLTAR desenhado) | M | P |
| B7 | Falhas que já existiam na suíte antes desta rodada | — | ver seção 6 |
| B8 | Temperatura e bateria em corrida longa: **não dá para medir sem o aparelho** (fica para o Marco) | M | — |

## 4. Fora do escopo encontrado no caminho (anotado, não mexido)

- Economia (preços, frete, ganhos, gemas, anúncios), nome do jogo, simulação, rede/servidor, formato do save.
- Botão de pisca separado (C-pisca acima): exigiria mudar a simulação.
- `Settings.show_touch_controls` e a corrida 2D antiga (`scripts/road/race_scene.gd`) continuam como estão.

## 5. Decisões de design pequenas já tomadas (regra 7)

| Decisão | Escolha |
| --- | --- |
| Onde fica a pausa no celular | Canto de cima à esquerda (os relógios são donos do canto direito); a POSIÇÃO anda para o lado |
| Câmera de dentro no celular | Segurar o botão da câmera 0,45 s (toque curto = próxima câmera) |
| Canhoto | Espelho inteiro: pedais embaixo à esquerda, setas à direita; a seta ◀ continua à esquerda da ▶ |
| Vibração curta ao tocar | Desligada por padrão (o Marco usa o jogo com a vibração desligada) |
| Inclinação | Volta como opção: inclinar ~12° vale um toque de seta para aquele lado |

## 6. Testes de base

Suíte inteira em partes (`bash tools/run_tests_parts.sh`), antes de qualquer mudança: **1.009 testes, 5 falhas**.
Saída completa em `docs/capturas/fase0/testes_base.txt`.

| O quê | Situação |
| --- | --- |
| 5 falhas, todas dos rivais do Modo Criador (`test_rivals_t314` × 4, `test_rival_editor_t314` × 1) | Já existiam (LOG da T-360): os testes esperam os 4 rivais originais e o caminhão do chefe da T-313, mas a pasta `game/data/rivals/` tem as edições do Marco feitas no editor (`boss_kanto` alterado e `boss_kanto_02` novo, commit "Geral"). São **dados do Marco**: não mexi. Decisão para o Marco no relatório final (ajustar os testes aos rivais novos ou devolver os rivais originais) |
| Vazamentos avisados ao fechar | `test_q*`: 6 objetos + 2 fontes; `test_u*`: 25 objetos + 2 recursos. São dos próprios testes (cenas e sons que o teste não libera), não do jogo em uso normal. Nas 10 corridas medidas e nas 22 capturas, nenhum aviso de vazamento |
| Shaders com aviso | Nenhum aviso de shader no console (40 scripts criam shader por código + 1 arquivo `.gdshader`) |

Regra para as fases seguintes: a suíte tem de terminar com **as mesmas 5 falhas e nenhuma nova**.

## 7. O que foi feito de cada item (resumo; detalhes em `docs/RELATORIO_MELHORIA.md`)

| Itens | Situação |
| --- | --- |
| C1 a C8 (controles) | Feitos na fase 1 |
| D1, D2 (dica, pausa no kit) | Feitos na fase 2 |
| H1 a H5 (HUD) | Feitos na fase 3 |
| T1 a T6 (textos) | Feitos na fase 4 (67 valores) |
| V1, V2 (poças de luz, estrelas) | Feitos na fase 5 |
| V3 (dia chapado no celular) | Testado e descartado (sem ganho visível); o mar pálido ficou como pendência |
| V4, V5, V6 | Conferidos: já existiam e estão bons |
| B1, B2 (pagamento, diário) | Já estavam corrigidos; conferidos |
| B3 (travadinhas) | Feito na fase 6 (0 quadros acima de 33 ms à noite); sobram 3 na 1ª corrida depois de instalar |
| B4 (carregamento) | Não feito (mudança grande) |
| B5 (texturas) | Alarme falso para as 484; 3 de asfalto ficam para o Marco |
| B6 (Voltar / Esc) | Feito na fase 6 |
| B7 (5 testes dos rivais) | Não mexido: dados do Marco |
| B8 (temperatura, bateria) | Não dá sem o aparelho |
