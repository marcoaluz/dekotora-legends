# T-314 — EDITOR DE RIVAIS (pedido do Marco, 2026-11-05; despachar só depois da T-313 e dos ajustes)

Criar o EDITOR DE RIVAIS: modo criador, só para o dono do jogo (Marco), onde ele monta, dentro do jogo, o caminhão de cada rival em 3 níveis e vincula cada rival à campanha. Skills: godot-dekotora e arte-dekotora. Reusar a garagem e o sistema de peças (game/scripts/ui/garage_*.gd, TruckBuild, data/parts); NÃO criar um segundo sistema de peças.

1. ACESSO (só Marco): editor só abre com a flag --creator na linha de comando OU em build de debug, com item "Modo Criador" em Configurações > Avançado protegido por código que o Marco define. Atrás de feature tag "creator": o build de lançamento (Android/Windows) EXCLUI a cena e o código do editor, mas INCLUI os dados dos rivais. Documentar em docs/EDITOR_RIVAIS.md.

2. TELA "RIVAIS": lista (até 30 espaços; começar com 20) com nome, retrato, personalidade (arquétipo de voz do prompt 18), se é CHEFE, capítulo/etapa da campanha, status dos 3 níveis (vazio/incompleto/pronto) com semáforo. Botões: novo, duplicar, excluir, ordenar, buscar.

3. FICHA DO RIVAL: nome (e kanji), retrato (importar de docs/Referencias/ ou pasta de retratos), voz/personalidade, agressividade e dificuldade base, é chefe (sim/não), onde aparece (capítulo e etapa), vínculo "caminhão do chefe 1, chefe 2 etc.".

4. TRÊS NÍVEIS: Nível 1 (inicial), 2 (médio), 3 (ultra), cada um com caminhão completo: cabine, carroceria, TODAS as peças dos slots (deck, viseira, para-choques, traseira, saias, foguete, luzes, retrovisor, escada), cores, mural esquerdo e direito, letreiro de teto, nome do deck, padrão das luzes, rodas, motor/turbo e aparência (dia e noite). Botões "copiar do nível anterior", "copiar do meu caminhão", "copiar de outro rival".

5. MODO DE EDIÇÃO = a própria garagem: caminhão do rival no palco, TUDO liberado, sem custo, sem limite de dinheiro/fama/peso, mesmos controles de câmera (arrastar para girar, sem giro automático), troca dia/noite, mesmas regras de encaixe (nenhuma peça sobrepõe outra, zonas protegidas de farol e lanterna). Barra superior: rival, nível e números do caminhão (massa, torque, 0 a 100, "destaque"/poder total) para comparar com o jogador. Aviso se nível 2 < nível 1, ou nível 3 < nível 2.

6. TESTE RÁPIDO: "Testar corrida" (duelo 1v1, rota e hora à escolha), "Ver intro do duelo" (prompt 9), "comparar com o meu caminhão" lado a lado.

7. REGRA DE APARIÇÃO: o jogo escolhe o caminhão do rival pelo número de ENCONTROS no save: 1º = Nível 1, 2º = Nível 2, 3º em diante = Nível 3. Opcional por etapa da campanha: forçar um nível (ex.: chefe 1 sempre Nível 3 no duelo final). Contador por rival no save. Multiplayer e servidor headless leem os mesmos arquivos, determinístico.

8. DADOS: cada rival em game/data/rivals/<id>/ com rival.tres (ficha) e nivel_1.tres, nivel_2.tres, nivel_3.tres (mesmo formato do caminhão do jogador, sem custos). Pequenos, legíveis, versionáveis no Git. Exportar/importar rival em JSON. Validador automático que reprova peça inválida, encaixe quebrado ou slot obrigatório vazio e mostra o motivo.

9. COMODIDADE: desfazer/refazer, salvar automático a cada alteração, backup diário em user://backups/, atalhos de teclado, tela para PC com mouse (não precisa funcionar no celular). Avisos em pt-BR.

10. SAÍDA: "Congelar rivais" valida todos e gera docs/REPORT_RIVAIS.md (rivais, níveis prontos, poder de cada nível, vínculo com a campanha). Depois o editor pode ser removido do build, mantendo os dados.

Entregar: tela de lista, ficha, edição dentro da garagem, teste rápido e testes automáticos (regra dos 3 níveis, escolha por encontro, validação de encaixe). Atualizar docs/ROADMAP.md e DECISOES.md.

Observação do coordenador: a estrutura de rivais atual é game/data/rivals/*.tres (arquivos soltos, ver boss_kanto.tres); migrar para pasta por rival sem quebrar a T-313. Regra T-309: sem japonês na UI (o campo "kanji" do nome só como dado/letreiro do mundo).
