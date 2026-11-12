# Editor de rivais (Modo Criador) — T-314 (prompt 21; 2 níveis desde a T-375)

Ferramenta só do dono do jogo (Marco) para montar, dentro do jogo, o caminhão de cada rival em **2 níveis** (T-375; antes eram 3) e ligar o
rival à Campanha. Roda no PC com mouse (não foi feita para o celular). Textos só em português/inglês (T-309): a escrita
japonesa do "nome no letreiro" é dado do mundo (caminhão), nunca aparece na interface.

## 1. Como abrir

| Jeito | Comando / onde clicar |
| --- | --- |
| Linha de comando (o normal) | na raiz do projeto: `godot --path game -- --creator` → o jogo abre direto na tela RIVAIS |
| Build de debug | Opções > Avançado > **Modo Criador**: na 1ª vez você define um código (mínimo 4 caracteres) e clica DEFINIR E ABRIR; nas outras, digita o código e clica ABRIR EDITOR (vale até fechar o jogo) |

- O código nunca é gravado: só o hash SHA-256 dele vai para `user://settings.cfg`, seção `[advanced]`, chave
  `creator_code_hash`. Esqueceu o código: apague essa linha do `settings.cfg` e defina outro.
- O editor só existe na build quando ela é o próprio Godot rodando o projeto (`OS.has_feature("editor")`) ou uma
  exportação com a feature tag **`creator`**. As exportações de lançamento **Android**, **Windows** e **Server** têm
  `exclude_filter = "scenes/creator/*, scripts/creator/*"` em `game/export_presets.cfg`: a cena e o código do editor
  ficam fora; os **dados dos rivais** (`game/data/rivals/`) continuam dentro. Sem o editor na build, `--creator` só
  escreve um aviso no console e o item do menu não aparece.
- Quem decide: `CreatorGate` (`game/scripts/ui/creator_gate.gd`, fica em toda build e só lê flags). Nenhum código de
  lançamento usa as classes de `scripts/creator/` (o teste confere).
- Build "Windows Creator" (opcional, não criada): copie o preset Windows no editor do Godot, ponha
  `custom_features="creator"` e apague o `exclude_filter`. Uma build exportada não grava em `res://`: use Exportar JSON.

## 2. Tela RIVAIS

- **Lista** (esquerda): até 30 espaços (começa com 20; botão **Espaço** abre mais um). Cada linha: posição, retrato,
  nome, personalidade (arquétipo da voz do prompt 18: yankii, educado, debochado, veterano, durona), selo **CHEFE n**,
  capítulo/etapa da Campanha e o **semáforo** dos 2 níveis: vermelho = vazio, amarelo = incompleto, verde = pronto
  (passe o mouse no ponto). Clique numa linha para abrir a ficha.
- **Barra de cima**: Novo, Duplicar, Excluir (2 cliques: "Confirmar?"), Desfazer, Refazer, Importar JSON,
  Exportar JSON, Congelar rivais, Menu. Em cima da lista: **Buscar** (nome ou id) e **Ordem** (posição, nome,
  Campanha, prontos). **Subir/Descer** troca a posição do rival na lista.
- **Atalhos**: Ctrl+N novo · Ctrl+D duplicar · Del excluir · Ctrl+F buscar · Ctrl+Z / Ctrl+Y (ou Ctrl+Shift+Z)
  desfazer/refazer · Ctrl+E / Ctrl+I exportar/importar · Ctrl+1/2 editar o nível na garagem · F5 testar corrida ·
  Esc volta ao menu.

## 3. Ficha do rival

Nome · nome no letreiro do caminhão (escrita japonesa, só dado) · brasão (uma letra) · retrato (**Importar retrato...**
abre `docs/Referencias/`; a imagem é copiada para `game/assets/ui/portraits/rivals/<id>.png` e o Godot a importa na
próxima vez que abrir) · figura 3D (`rival1` ou nenhuma) · voz/personalidade · dificuldade base (fácil/normal/difícil)
· agressividade (0–100%, **gravada; a IA ainda usa só a dificuldade**) · é chefe · caminhão do chefe nº · Fama e
Destaque mínimos para aceitar o desafio · etapa planejada · notas.

**Onde aparece**: as etapas da Campanha (`game/data/campaign/*.tres`) que usam o rival, cada uma com o nível daquela
corrida: **Pelos encontros** (padrão) ou Nível 1/2 forçado (ex.: chefe sempre Nível 2 no duelo final). O vínculo
etapa → rival continua nos dados da Campanha (`CampaignStageDef.rival_id`, fonte `tools/gen_t313_campaign.py`); a ficha
mostra e força o nível, não muda a etapa. "Etapa planejada" serve para rival que ainda não está na Campanha.

Cada campo grava ao confirmar (Enter, sair do campo ou escolher na lista).

## 4. Os 2 níveis

Nível 1 (inicial) e Nível 2 (final, o "ultra"): cada um é um caminhão completo, no **mesmo formato do caminhão do jogador**
(cabine, carroceria, todas as peças dos encaixes, cores de cada peça e do LED/neon, letreiros, murais esquerdo/direito,
cor da cabine e da carga, adesivos, padrão das luzes, rodas, motor/turbo/escape, buzina), sem custos. Cada cartão
mostra o semáforo, modelo, nº de peças, massa, torque, 0 a 100, destaque e os problemas do validador. Botões:
**EDITAR NA GARAGEM**, **Copiar do nível anterior**, **Copiar do meu caminhão**, **Limpar nível** e, embaixo,
**Copiar de outro rival** (rival + nível → nível deste). Aviso em amarelo quando o Nível 2 fica mais fraco que o Nível 1
(menos destaque, menos torque ou 0 a 100 mais lento).

Motor: um nível que nunca trocou o motor usa a mecânica padrão dos rivais (a mesma de antes da T-314: física igual). Ao
trocar motor/turbo/escape/freio-motor/pneus na MECÂNICA da garagem, o nível passa a usar a mecânica escolhida (e a massa
do modelo de caminhão, como o jogador).

## 5. Edição = a própria garagem

EDITAR NA GARAGEM abre a garagem de sempre com o caminhão do rival no palco. Tudo liberado (todas as peças, modelos,
cabines, motores, cores), sem custo e sem limite de dinheiro, Fama ou peso; mesmos controles de câmera (arrastar gira,
sem giro automático), Dia/Noite, prévia e as mesmas regras de encaixe (nenhuma peça sobrepõe outra, zonas protegidas de
farol e lanterna, grade × frisos, 2º nível do deque). Barra de cima: massa, torque, 0 a 100 e destaque do nível, com
"você: ..." = o seu caminhão. Barra do rival: nome, N1/N2 (troca de nível sem sair), avisos, Desfazer, Refazer,
TESTAR CORRIDA. **FICHA** (embaixo, à esquerda) ou Esc volta.

Por baixo: o `GameState` recebe um **perfil-sandbox** (`RivalSandbox`): ele é gravado em
`user://creator/sandbox_profile.json`, nunca no `profile.json` do jogador; nada vai para a rede (`_mute_actions`); ao
sair, o perfil do jogador volta exatamente como estava. Cada alteração vira o nível e grava `nivel_<n>.tres` na hora.

## 6. Teste rápido

Na ficha: rota (3 trechos de Kantō), hora (dia, fim de tarde, noite, amanhecer) e nível. **TESTAR CORRIDA** = duelo 1
contra 1 com a abertura cheia; nada vai para o perfil (dinheiro, dano, recordes, encontros) e o CONTINUAR do resultado
volta ao editor. **Ver intro do duelo** = só a abertura (prompt 9) e volta. **Comparar com o meu caminhão** = tabela lado
a lado (modelo, cabine, peças, massa, torque, 0 a 100, destaque) do seu caminhão e dos 2 níveis. Depuração da corrida:
`-- --rival-level=N` força o nível do rival da rota.

## 7. Regra de aparição (jogo, servidor e testes)

`RivalAppearance` (`game/scripts/data/rival_appearance.gd`, código puro):

- Contador por rival no save: `profile.rival_encounters = {id: corridas terminadas contra ele}` (campo novo, opcional;
  `SAVE_VERSION` continua 1). Conta quando a corrida termina (tela de resultado), vencendo ou perdendo; sair no meio
  não conta. O teste rápido não conta.
- 1º encontro = Nível 1; do 2º em diante = Nível 2 (T-375). Etapa com nível forçado (`RivalDef.stage_levels`, ou o nível escolhido na aba Fases) vence: o chefe pode ser forçado ao Nível 2 no duelo final.
- Nível vazio cai no de baixo (2 → 1); nenhum nível pronto = o caminhão antigo do `RivalDef` (`part_ids`).
- Mesmo save + mesmos arquivos = mesmo caminhão (determinístico). O servidor online não tem rivais da Campanha hoje;
  ele lê os mesmos arquivos se um dia tiver. Console da corrida: `RIVAL_T314 <id> nivel=N pedido=N encontros=N pecas=N`.

## 8. Dados

```
game/data/rivals/<id>/rival.tres     RivalDef (ficha; part_ids/paint/part_style/body = caminhão antigo, reserva)
game/data/rivals/<id>/nivel_1.tres   RivalLevelDef (caminhão do nível 1)
game/data/rivals/<id>/nivel_2.tres   RivalLevelDef (caminhão do nível 2, o final)
```

- `RivalCatalog` (`scripts/data/rival_catalog.gd`) acha os rivais (pasta primeiro; arquivo solto antigo ainda carrega).
  `RivalTruck` monta o caminhão do nível com as regras da garagem (um GameState fora da árvore, como os perfis do
  servidor). `RivalValidator` reprova peça que não existe/saiu do jogo, peça no encaixe errado, peça que não cabe (com o
  motivo da garagem), grade + frisos, 2º nível do deque sem lugar, encaixe obrigatório vazio (para-choque da frente e de
  trás), motor/cor/adesivo/luz/buzina inválidos.
- Migração (feita uma vez, T-314): `godot --headless --path game -s res://tools_dev/migrate_rivals_t314.gd` moveu os 4
  rivais para pastas e criou os 3 níveis iguais ao caminhão da T-313 (o teste confere peça por peça).
- **JSON**: Exportar/Importar na barra de cima (`user://creator/json/` por padrão). Formato
  `{"format": "chrome_dynasty_rival", "version": 1, "rival": {...}, "levels": {"1": {...}, "2": {...}}}`. Um JSON antigo com 3 níveis entra pela regra da migração (N2 = antigo N3 se pronto, senão o antigo N2).
  Importar nunca sobrescreve: id que já existe ganha outro (`<id>_02`).
- **Salvar**: automático a cada alteração (rodando pelo projeto, grava em `game/data/rivals/`, que vai para o Git).
- **Desfazer/refazer**: a sessão inteira (até 200 passos, inclusive excluir). Fechar o jogo esquece o histórico.
- **Backup diário**: ao abrir o editor, uma vez por dia, um JSON de cada rival em
  `user://backups/rivais_AAAA-MM-DD/` (Windows: `%APPDATA%\Godot\app_userdata\Kaido Bakuso\backups\`). Nunca apaga.

## 9. Congelar rivais

**Congelar rivais** valida todos e grava `docs/REPORT_RIVAIS.md`: rivais, níveis prontos, poder de cada nível (massa,
torque, 0 a 100, destaque), vínculo com a Campanha (e os níveis forçados), problemas e avisos. Sem abrir o editor:
`godot --headless --path game -s res://tools_dev/freeze_rivals_t314.gd [-- --out=ABS.md]` (linha `FREEZE_T314`).
Depois disso o editor pode ficar fora do build (já fica nos presets de lançamento) e os dados continuam.

## 10. Testes e prints

- `godot --headless --path game -s res://tests/run_tests.gd -- --only=t314` (`test_rivals_t314.gd`: pastas, caminhão
  igual ao da T-313, regra dos níveis, nível forçado e queda para o de baixo, validador, JSON, salvar/desfazer/backup,
  relatório, Modo Criador e presets; `test_rival_editor_t314.gd`: lista/ficha/ações, garagem-sandbox, corrida e teste
  rápido).
- Prints (PC, janela): `bash tools/capture_t314.sh [PASTA]` → `docs/capturas_t314/` (lista, ficha, níveis,
  comparação, garagem do rival).
- Depuração: `-- --creator --editor-select=ID --editor-view=list|levels|compare --window=1920x1080 --shot=ABS.png`;
  garagem direto: `godot --path game res://scenes/creator/rival_garage.tscn -- --creator --editor-select=ID
  --editor-level=N`; `--editor-sizes` imprime o que alarga a tela.

## 11. Ajuste ao prompt 21: 2 níveis (T-375) e a voz na ficha

O texto original do prompt 21 não está no repositório; este arquivo é a referência dele. **Ajuste do Marco (T-375):** cada
rival tem **2 caminhões**: Nível 1 (inicial) e Nível 2 (final, o "ultra"). 1º encontro = Nível 1; do 2º em diante =
Nível 2; o chefe pode ser forçado ao Nível 2 no duelo final. Fichas: `rival.tres` + `nivel_1.tres` + `nivel_2.tres`.

- **Migração** (feita uma vez): `godot --headless --path game -s res://tools_dev/migrate_rivals_t375.gd [-- --dry]`.
  Novo N1 = antigo N1; novo N2 = antigo N3 se estava **pronto**, senão o antigo N2 (proteção: N2 vazio e N3 com peças =
  fica o N3, para não perder trabalho). Antes, o rival inteiro com os 3 níveis vai para
  `user://backups/rivais_3para2_<data>/` (JSON + cópia dos `.tres`). O que saiu está listado em `docs/REPORT_RIVAIS.md`
  (seção "Migração 3 → 2 níveis", lida de `docs/rivais_migracao_t375.json`). Nível forçado 3 numa etapa virou 2.
- **Voz na ficha:** o seletor lista primeiro as vozes de chefe, depois as de rival comum e por fim as de jogador (as
  novas aparecem como "provisória, aguardando o Marco"). Embaixo: **Ouvir** (fala sorteada do perfil), **Falas desta voz**
  (lista com ▶ em cada fala; sem arquivo = "sem áudio ainda" em cinza, nunca erro), **Banco de vozes** e o **Volume do
  editor** (barramento próprio `EditorVoice`, não mexe nas opções de volume do jogo). Enquanto toca, a legenda mostra
  japonês · romaji · português (o japonês é o DADO da fala; o editor é ferramenta, não a interface do jogo). Trocar a voz
  na ficha grava também o `voice_id` do personagem ligado ao rival (`game/data/characters/`). Avisos em amarelo: chefe sem
  voz, chefe com voz de jogador (provisório), voz de chefe repetida, personagem e rival com vozes diferentes.
- **Banco de vozes** (`scenes/creator/voice_bank.tscn`): todas as vozes com ▶, quem usa cada uma, e destaque de vozes
  repetidas (vermelho) ou parecidas (amarelo: mesmo gênero, arquétipo e faixa de tom). **Fases**: botão **Voz** em cada
  fase toca a voz do personagem escolhido (a entrada do chefe quando existir, senão uma fala de início de duelo).
