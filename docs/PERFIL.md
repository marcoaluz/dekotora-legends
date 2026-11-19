# Perfil do jogador (T-485, 2026-11-19)

Menu PERFIL: entrada pela **foto do jogador no canto de cima do menu principal** (à esquerda das placas de dinheiro e
Fama). Tela no kit de UI (`docs/DIRECAO_UI.md`): placa de aço com a foto grande, o nome em ouro, o código e as abas
**FOTO / NOME / VOZ / CARREIRA**; à direita a placa com o conteúdo da aba (rola com o dedo); VOLTAR embaixo.
A faixa do título diz só **PERFIL** (sem 個人): a regra T-309 proíbe escrita japonesa na interface e o kanji dos
diálogos (`Dialogos.kanji_on`) continua desligado esperando o Marco.

Prints: `docs/capturas_t485/contact_sheet.png` (PC 960x540 e celular 1200x540), galeria em
`docs/capturas_t485/galeria_avatares.png`. Gerar de novo: `bash tools/capture_t485.sh`.

## 1. Foto

| Onde a foto aparece | Como | Código |
| --- | --- | --- |
| Menu principal (canto de cima) | Botão com a foto redonda + nome, abre o Perfil | `ui/menu/menu_profile_chip.gd` (`MenuHome.profile_chip`) |
| Abertura do duelo (faixa do piloto, ao lado do caminhão) | Quadrado da faixa do jogador (antes: piloto desenhado) | `road3d/duel_cards.gd` (`"avatar"`), `ui/duel_band.gd` |
| Abertura online | O seu lado mostra a SUA foto; os outros humanos mostram o avatar da GALERIA deles; bots continuam com o piloto desenhado | `race_scene_3d.gd` (`DuelCards.online`) |
| Mapa da Campanha | Foto redonda com aro ciano em cima do caminhãozinho, "VOCÊ" acima | `ui/components/road_map.gd` (`player_avatar`) |
| Vitória / Derrota | Foto + nome no fim da faixa do título (ouro na vitória, aço na derrota); não aumenta a altura da placa | `ui/result_header.gd` (`driver_badge`, `driver_name`) |
| Perfil | Foto grande (104 px) | `ui/profile/profile_screen.gd` |

Onde NÃO mudou (de propósito): o diálogo da Campanha e a escolha do piloto continuam com o retrato do **personagem**
da história (Kaito / Aiko, com expressões); a foto do Perfil é a do **jogador**.

- **Galeria**: 14 avatares = os rostos dos 2 protagonistas (os retratos de verdade, cortados no rosto) + **12 bustos
  feitos por código** (6 masculinos, 6 femininos) no estilo do kit: fundo com padrão japonês, contorno escuro, luz de cima
  à esquerda, cultura de estrada (happi, macacão, jaqueta, moletom, quimono, faixa na cabeça, boné, bandana, topete,
  óculos). Gerador: `python -I tools/gen_avatars_t485.py` → `game/assets/ui/avatars/av_*.svg`. Folha:
  `godot --headless --path game -s res://tools_dev/avatar_sheet_t485.gd -- --out=ABS.png`.
- **Trocar por arte própria (sem mexer em código)**: abra `game/data/profile/avatars.tres` (cada avatar = id, gênero,
  arquivo, "corte do rosto") e aponte `image` para o arquivo novo (PNG/SVG quadrado; retrato alto 4:5 = ligue
  `face_crop`), ou sobrescreva o `.svg` com o mesmo nome. O **id** não pode mudar (é o que fica salvo e vai ao servidor).
  Avatar novo = uma entrada nova com um id novo.
- **Sem escolha** = rosto do protagonista escolhido (Kaito ou Aiko).
- **Foto do aparelho**: "Usar foto do PC / do celular" abre o **seletor de arquivos do próprio sistema**
  (`DisplayServer.file_dialog_show`, sem plugin; PNG, JPG ou WebP até 25 MB). A foto é cortada em quadrado (foto alta
  guarda mais do alto, onde fica o rosto), reduzida para **256 x 256** e salva em `user://profile/avatar_photo.png`
  (arquivo temporário + renomear). Imagem que não abre = mensagem, nada trava, a foto antiga fica. REMOVER volta o
  avatar da galeria. Sistema sem seletor nativo = mensagem "Este aparelho não abriu o seletor de arquivos" (stub).
- **Multiplayer**: os outros jogadores veem **só o avatar da galeria** (descritor `avatar` = id; o servidor aceita só
  ids de `avatars.tres`). A foto própria nunca entra no save nem vai ao servidor (no save só existe `photo: true`).
  **Protocolo 37** (descritor novo + ação `set_avatar`).

## 2. Nome

- Mesmo filtro do cadastro (T-456, `NameRules` + `game/data/account/name_filter.json`: palavrões em português, inglês e
  japonês em letras latinas, nomes que parecem oficiais; o Marco pode aumentar a lista). 3 a 16 caracteres: letras
  (com acento), números, espaço, `-` e `_`. Vazio, curto, longo ou com kanji/kana = recusado com o motivo.
- **Primeira troca grátis.** As seguintes têm custo SÓ com o interruptor `perfil_troca_nome_custo`
  (`game/data/economy/flags.tres`, **desligado**; também em Opções > Avançado > Economia nova) **e** um preço no stub de
  moeda `ProfileCoins.RENAME_PRICE` (hoje **0**: economia congelada). Desligado = sempre grátis. Com preço e sem moeda
  (o stub nunca tem) = "A troca paga ainda não está disponível", nada é cobrado. Conta online ligada: o servidor de
  contas mantém a regra dele (1 grátis, depois 1 a cada 30 dias, T-456).
- O nome vale para o duelo, o resultado, o menu e o multiplayer (`Settings.player_name` + `Net.player_name`).

## 3. Voz

O `VoicePicker` da T-484 (`VoicePicker.make(GameState, 14)`), igual ao do cadastro e da garagem.

## 4. Carreira (estatísticas)

| Grupo | Números |
| --- | --- |
| Corridas | disputadas, vitórias, derrotas, taxa de vitória |
| Campanha | chefes vencidos (os 7 retratos com moldura, os não vencidos escuros), fases concluídas X/12, melhor nota S/A/B/C |
| Fretes | feitos (entregues), com carga perdida, entregues sem dano |
| Dinheiro | ganho no total (pagamentos + prêmios da Campanha), gasto (peças, caminhões, reparo, pintura e luzes), perdido (carga, danos das batidas = quanto o dano novo custa para consertar) |
| Garagem | caminhões que possui (grátis + comprados), peças compradas (total e por raridade), peças quebradas |
| Estrada | quilômetros, tempo de jogo, maior velocidade, batidas (laterais + de frente) |

- Guardado no save em `profile.stats` (`scripts/profile/career_stats.gd`), contado no `GameState` (compra, reparo,
  pintura, resultado da corrida, prêmio da Campanha) e também na cópia do servidor (corrida online, inclusive "dano só
  na corrida"). Lidos ao vivo (sempre exatos): chefes, fases, caminhões. Tempo de jogo: só o jogo com tela (nunca o
  servidor), somado a cada gravação e ao fechar/minimizar.
- **Save antigo**: a migração calcula o que dá do histórico (tentativas e vitórias da Campanha, os últimos 10 fretes,
  peças pagas na garagem) e o resto começa em zero. Esses números ganham um `*` e a nota "Contado desde a versão 0.1.0
  (data)". A Carreira tem **versão própria** (`stats.schema = 1`); `SAVE_VERSION` continua **2**, porque um servidor
  antigo jogaria fora um save com versão maior (o `load_profile` aceita só 1..SAVE_VERSION). Testado com um save antigo.
- Números contam ao abrir a aba (CountUpLabel, 0,9 s); "Reduzir efeitos" mostra o valor final na hora.

## 5. Reservado (sem tela)

`profile.perfil` já tem `titulo_atual: ""`, `titulos_ganhos: []` e `moldura_atual: ""` (perfil novo e save antigo).

## 6. Arquivos

- Dados e regras: `scripts/profile/` (`avatar_entry`, `avatar_catalog`, `profile_info`, `name_change`, `career_stats`,
  `avatar_photo`, `profile_actions`), `scripts/economy/profile_coins.gd` (stub), `data/profile/avatars.tres`.
- Tela: `scripts/ui/profile/` (`profile_screen`, `profile_pages`, `profile_career`, `profile_demo`), kit
  `scripts/ui/kit/avatar_draw.gd` (desenho redondo/quadrado) e `avatar_badge.gd`, `ui/menu/menu_profile_chip.gd`.
- Depuração: `-- --screen=profile --profile-tab=photo|name|voice|career [--profile-demo] [--profile-avatar=ID]
  [--profile-photo=CAMINHO] [--profile-scroll=end] [--lang=en]` (o demo usa `user://demo_profile.json` e um nome só na
  memória). Corrida: `--decorated --profile-avatar=ID "--profile-name=NOME"`.
- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=profile_t485` (10).

## 7. Para o Marco decidir (PRECISA MARCO)

1. **Custo da troca de nome** depois da primeira: preço e moeda (ienes? gemas?). Hoje o interruptor está desligado e o
   preço é 0.
2. **Foto enviada no multiplayer**: hoje os outros veem só o avatar da galeria. Liberar a foto própria pede moderação
   (denúncia, filtro de imagem) e servidor guardando imagens; recomendação: manter só a galeria.
3. **Aprovar os avatares** (`docs/capturas_t485/galeria_avatares.png`): os 12 bustos são arte provisória feita por
   código, num estilo mais simples que os retratos da Meshy. Trocar por arte própria quando quiser (seção 1).
