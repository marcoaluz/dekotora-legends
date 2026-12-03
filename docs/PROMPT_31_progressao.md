# Prompt 31 — Progressão de desempenho: oficina com níveis (pneus, motor, turbo, freios, suspensão, chassi)

Data: 2026-12-03. Parte 1 NÃO muda o jogo. A Parte 2 só roda depois que o Marco aprovar docs/PROGRESSAO.md.
Tarefa do quadro: T-593 (Parte 1, na fila até a T-592 terminar).

Pedido do Marco: o jogo precisa de progressão: melhorar o pneu (mais aderência, escorrega menos), melhorar o motor (mais rápido e mais forte) e coisas assim, para a PRÓXIMA DEMO ABERTA.

## Já existe (o Claude Code confirma no código)
- game/data/engines/: 3 motores (eng_i6_std, eng_i6_tuned 1750 Nm, eng_v8), 3 turbos (turbo_none, turbo_single, turbo_twin +30% de torque, 1,1 s de atraso), 4 escapamentos.
- game/data/upgrades/: UpgradeDef (efeito, valor, efeito colateral, preço) com tires_sport (aderência +12%, desgaste +10%, 30.000 ¥) e jake_brake.
- docs/ECONOMIA.md (aprovada 2026-11-16, atrás de flags): ~2 meses para o casual; vitória média do casual ≈ 44.000 ¥; motor/turbo/escape/extras 72.000 a 600.000 ¥; nível do caminhão = 1 + Destaque ÷ 40 (até 6, +30% no frete).
- Peças têm peso, durabilidade e raridade. O nível em estrelas (1★ a 5★) ainda é decisão em aberto do Marco.
- NÃO está documentado: pneu dando aderência e motor em níveis; se a roda afeta aderência ou só o visual (conferir no código).

## Desenho proposto (o Marco confirma na Parte 1)
- Visual e desempenho SEPARADOS. Decoração livre (com o peso que já tem; o peso cobra o preço da beleza). Desempenho vem da OFICINA: 6 categorias, níveis 1 a 5 (N1 = de fábrica, grátis): Pneus (aderência, derrapa menos em curva e troca de faixa), Motor (aceleração e força com carga), Turbo e escape (velocidade final e resposta), Freios (frenagem), Suspensão (estabilidade, menos balanço do baú), Chassi e proteção (aguenta mais dano antes de quebrar peça).
- Sobe de nível com ¥ (curva do PROMPT_24: N1 barato, N5 caro); do N3 em diante também exige vencer fase/chefe.
- Rivais acompanham (chefes com caminhão nível 1 e 2). Gemas NUNCA compram nível (só aceleram reparo/combustível). Servidor confere os níveis (P64).
- Demo: os 6 itens, níveis 1 a 3, fases 1 a 5. Níveis 4 e 5 e peças da Temporada 2 (EUA) ficam para depois.
- DECISÃO do Marco pendente: pneu de chuva (chuva das fases 3, 8, 10 reduzir aderência de quem usa pneu comum). O PROMPT_23BC proibiu mexer na física por causa da chuva; só implementar com aprovação nova.

## PARTE 1 — Levantar, desenhar e simular (não muda o jogo)
Skills: godot-dekotora. Ler antes: docs/GDD.md, BALANCEAMENTO.md, ECONOMIA.md, ECONOMIA_ATUAL.md, docs/economia/ (simulador, parametros.json), ARQUITETURA.md, MULTIPLAYER.md, DECISOES.md, LOJA_PROPOSTA.md, CALIBRACAO_PISTAS.md, DIRECAO_UI.md, e o código de game/scripts/data/ (upgrade_def.gd, engine_def.gd, turbo_def.gd, exhaust_def.gd) e da simulação do caminhão.

1. LEVANTAMENTO em docs/PROGRESSAO_ATUAL.md, com tabelas:
   - tudo que hoje muda o DESEMPENHO (motores, turbos, escapes, upgrades, peso das peças, carga, dano, feel): valor, preço e ONDE entra na simulação (arquivo e linha);
   - a física hoje: o que é "aderência" no código (derrapagem? troca de faixa mais lenta? perda em curva?), aceleração, velocidade final, frenagem, balanço do baú, dano. Diga com honestidade o que NÃO existe (ex.: pneu sem efeito real na pista);
   - como rivais e chefes recebem desempenho (nível 1 e 2 dos chefes, dificuldade do bot);
   - se o multiplayer já envia motor/turbo/upgrade ao servidor e se o servidor confere.
2. DESENHO em docs/PROGRESSAO.md (proposta para aprovar):
   a) 6 categorias, níveis 1 a 5.
   b) REUSO OBRIGATÓRIO: motores/turbos/escapes existentes viram níveis de Motor e Turbo e escape (ex.: Motor N1=eng_i6_std, N3=eng_i6_tuned, N5=eng_v8, com intermediários novos); tires_sport vira um nível de Pneus; jake_brake em Freios ou extra. Estender UpgradeDef (ou UpgradeTrackDef) sem quebrar os .tres atuais.
   c) GANHOS: do N1 ao N5 cerca de 20 a 30% no atributo principal (números exatos + curva). O peso das decorações continua pesando.
   d) CUSTO em ¥ pela curva da ECONOMIA.md e em "vitórias médias do casual" (~44.000 ¥). Ponto de partida: N2≈2 vitórias, N3≈5, N4≈12, N5≈25 por categoria. Sem espera, a menos que a economia já preveja tempo de oficina (então usar o sistema do reparo).
   e) TRAVAS: N3 exige vencer a fase 3, N4 a fase 6, N5 a fase 10 (propor; cadeado com o motivo).
   f) RIVAIS ACOMPANHAM: como sobe o desempenho de rivais e chefes por fase (revanche dos chefes 1 a 5; chefes 6 e 7) para que: com tudo N1 dê para vencer as fases 1 a 3 pilotando bem; com as melhorias certas a fase fique justa, não fácil; melhorar ajuda mas não substitui pilotar.
   g) MULTIPLAYER: servidor valida níveis pelo perfil; regra de sala "Desempenho: livre / igual para todos" (padrão livre entre amigos, igual em sala pública futura).
   h) GEMAS/LOJA: gemas, VIP e passe NUNCA compram nível nem pulam trava.
   i) INTERFACE: aba "Oficina" na garagem, separada da decoração, com Oyassan comentando; por categoria: nível em segmentos, barras antes/depois (aceleração, velocidade final, aderência, frenagem, estabilidade, resistência), preço, trava, botão "Melhorar"; ficha geral com o efeito do peso das decorações. PC e celular (botão de ação sempre visível: ver T-592; UiScale T-586).
   j) CHUVA (decisão do Marco, não implementar sem aprovar): prós, contras e quanto mexe na simulação de rede.
3. SIMULAÇÃO:
   - teste headless por categoria e nível: 0–100 km/h, velocidade final, frenagem, troca de faixa, recuperação de derrapagem, baú vazio e cheio. Tabela + gráfico;
   - bot de referência nas fases 1 a 12 em N1, "N típico da fase" e N5 contra o tempo de referência e o chefe; nenhuma fase impossível em N1 nem trivial em N5;
   - oficina no simulador de docs/economia/ (casual, regular, intenso): em que dia cada um chega ao N3 e N5 e se o alvo de ~2 meses vale; se não, ajustar o PREÇO DOS NÍVEIS, não a economia aprovada.
4. ENTREGA da Parte 1: PROGRESSAO_ATUAL.md, PROGRESSAO.md (tabelas, gráficos, "Perguntas para o Marco"), simulador atualizado, mockup da aba Oficina (PC e celular), ROADMAP e DECISOES atualizados. PARAR e esperar aprovação do Marco.

## PARTE 2 — Implementar (só após aprovar docs/PROGRESSAO.md; confirmar a aprovação no topo do arquivo, senão PARAR)
Skills: godot-dekotora e arte-dekotora. Um commit por item, testes a cada item.
1. DADOS: categorias e níveis em game/data/upgrades/ (ou game/data/performance/), reaproveitando os .tres existentes. Nada de número fixo no código.
2. SIMULAÇÃO: um único ponto aplica os níveis (torque, velocidade final, aderência, frenagem, estabilidade, resistência) somados ao peso e à carga; determinística, igual no servidor.
3. SAVE/PERFIL: níveis por caminhão (por vaga); migração: perfis antigos em N1, quem já tinha eng_i6_tuned, turbo_twin, tires_sport etc. recebe o nível equivalente; versionar o save.
4. SERVIDOR: compra validada (preço, saldo, trava); usa os níveis do perfil, nunca os do cliente; regra de sala livre/igual.
5. RIVAIS: desempenho por fase como aprovado.
6. OFICINA (UI): aba na garagem, Oyassan, barras antes/depois, trava com motivo, PC e celular, textos só em game/data/i18n/ (PT e EN).
7. FLAGS em game/data/economy/flags.tres: progressao_desempenho, progressao_travas_campanha, progressao_sala_igual. Demo: níveis 1 a 3 (DEMO_BUILD limita).
8. CHUVA: só se o Marco aprovou a opção 2j.
9. TESTES: cada nível muda o atributo certo e só ele; N5 nunca torna a fase trivial e N1 nunca impossível (bot, fases 1 a 12); trava respeitada no cliente e no servidor; gema não compra nível; cliente adulterado recusado; migração do save; sala "igual" iguala níveis; desempenho idêntico entre cliente e servidor.
10. ENTREGA: prints da Oficina (PC e celular), tabela final de níveis/preços/ganhos, testes, o que ficou para depois (níveis 4 e 5, Temporada 2); ROADMAP, DECISOES e STATUS.

## Ordem sugerida (contexto do Marco)
Agora: criar Discord, conta do Reddit e a do canal de vídeo, começar a participar. PROMPT_30 (vídeos e fotos) quando os modelos dos chefes estiverem prontos. Este PROMPT_31 → docs/PROGRESSAO.md com números → simulador → implementar atrás de flags. Com a demo pronta, lançar nos canais (2 a 4 semanas de conta aquecida e um clipe novo).
