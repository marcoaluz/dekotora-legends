# Objetos de `docs/Referencias/Menu - Objetos` no menu inicial (T-315) — análise e proposta

Data: 2026-11-05. Pedido do Marco: *"coloquei objetos em docs/Referencias/Menu - Objetos, analise e verifique a
possibilidade de ajustar o menu inicial e colocar estas construções nele também para deixar melhor visualmente e
graficamente."*

**Nada entrou no jogo.** O menu atual não mudou. O protótipo rodou de fora do projeto: um script na pasta temporária
abre o menu de verdade e carrega os modelos na hora, sem importar nada em `game/`. Os prints estão em
`docs/capturas_t315/`. As pastas originais do Marco só foram lidas.

## Resposta curta

- **Dá para usar, e o ganho visual é grande.** O fundo do menu hoje é feito de caixas lisas. Com os modelos, o pátio
  ganha um hangar de chapa enferrujada, pilhas de contêineres, um prédio industrial com janelas, aparelhos de ar
  condicionado no telhado do drive-in e um galpão de verdade com porta de enrolar no lugar da oficina. Veja
  `docs/capturas_t315/folha_antes_depois_pc.png` e `folha_antes_depois_cel.png`.
- **Os modelos são leves.** O pacote do Unity foi feito para celular: de 8 a 1.700 triângulos por peça, uma textura de
  cor por peça e níveis de detalhe já prontos. O galpão tem 4,7 mil triângulos úteis e o prédio 49, 26 mil (dá para
  descer a uns 5 mil). O que pesa são as texturas: as do prédio 49 têm 8192 px (cada mapa ocuparia ~45 MB no celular),
  então serão reduzidas para 1024 px.
- **Peso estimado no APK:** leve ~1 MB, média ~3–4 MB, ousada ~7–9 MB. Para comparar, os murais da T-303 usam 4,3 MB.
- **O que impede hoje é a LICENÇA.** Nenhum pacote tem arquivo de licença. O pacote do Unity parece vir da Unity Asset
  Store (os arquivos dizem `licenseType: Store`). Os outros três não dizem a origem. Detalhes em
  `docs/CREDITOS_MENU_OBJETOS.md` (PENDENTE).
- **Recomendação: opção B (média)**, em duas etapas, e só depois de o Marco confirmar a licença. Se só o pacote do
  Unity for liberado, a opção B ainda dá certo: o Hangar_v2 tem porta de enrolar e substitui o galpão, e o Hangar_v4
  substitui o prédio 49.

## 1. Inventário (medido no Blender 5.2.2 em segundo plano)

Medição: `probe_t315.py` (pasta temporária) importou cada FBX numa cena vazia, sem gravar nada na pasta do Marco.
Folha com uma miniatura de cada modelo: `docs/capturas_t315/inventario_modelos.png`.

| Modelo | Triângulos | Materiais | Texturas | Escala / eixos | Blender | Godot 4.7 |
| --- | --- | --- | --- | --- | --- | --- |
| **IBuilding49.fbx** (prédio industrial 37,7 × 17,7 × 9,7 m) | 26.385 (corpo 5,4 mil + respiros 1,2 mil + dezenas de fios, alças e braçadeiras de ~1 mil cada); sem fios/alças: 15.697 | 1 | 10 mapas PBR **8192 × 8192** (cor, AO, brilho, rugosidade, metal, normal, altura, opacidade, reflexo, especular), 77 MB em PNG; as mesmas texturas vão **embutidas** no FBX (por isso ele tem 63 MB) | metros, Z para cima (3ds Max), escala certa | abre; **o material não liga as texturas** (sai branco) e um script precisa ligar | `.glb` gerado carregou sem erro |
| **Warehouse** (galpão 22,4 × 18,4 × 6,6 m com o pátio de concreto; versões "with dirt" e "without durt") | 6.190, dos quais 1.520 são uma esfera degenerada (tamanho 0, lixo); **4.670 úteis** | 8 | 7 conjuntos de 2048 px JPG (cor, AO, normal, especular) por versão | **centímetros**: importa com 0,22 m, precisa de × 100 | abre o FBX; o `.mb` é do Maya (o Blender não abre); `.tx` e `.mayaSwatches` são cache do Maya, inúteis | carregou sem erro (protótipo) |
| **Storage_Solutions.fbx** (o da raiz e o da pasta são **idênticos**) | 12.144 (7 estantes de 640–2.864 cada, escadas, sacos, caixas plásticas, caixa de papelão, chapa xadrez) | 13 | PBR 2048 px (cor, normal, rugosidade, metal) e 1024 px; 38 MB | metros, escala certa (exportado do Blender 3.6.5) | abre | não testado (é para dentro de galpão) |
| **Industrial+Map** (pacote Unity, 36 FBX) | quase tudo baixíssimo: contêiner 132 (fechado) / 136 (aberto), barril 102–384, caixa de madeira 106–124, palete 156/780, saco no palete 10, ar condicionado 62, caixa elétrica 8–42, gerador 30, caçamba 42/106, bloco de concreto 54, muro de concreto (kit de 11 peças) 14–160, tanque 196, silo 317, chaminé 252, hangares 59–1.690, conjunto de canos 5.046, estrada 1.052 | 1 por peça (o Hangar_v2 tem 47 entradas que usam 1 textura) | **só cor** (TGA 512–2048 px, sem normal); shader "Mobile/Diffuse" do Unity; contêiner em 3 cores (v1/v2/v3) + o PSD de 61 MB | metros, Z para cima (3ds Max), escala certa (o contêiner tem 8 × 3 × 3 m) | abre todos; LOD no nome: **`_LD2` = detalhe alto, `_LD1` = baixo** (ao contrário do costume) | `.glb` gerados carregaram sem erro |

**Do pacote Unity dá para aproveitar** os FBX e as TGA das pastas `Source/`: barris, caixas, 4 hangares e as variações
do Hangar_v2, contêiner, caçambas, muros e blocos de concreto, tanques, silo, chaminé, ar condicionado, caixas
elétricas, gerador, paletes e canos. As texturas soltas (asfalto, muro, grama) servem de reserva. **Não servem:** as
cenas `.unity`, os `.prefab`, os `.mat`, o lightmap EXR (37 MB), a sonda de reflexo, o céu de 4096 px (o jogo tem céu
próprio) e as partículas (o menu já tem chuva e vapor).

Godot 4.7 abre FBX direto (importador ufbx), mas eu não testei dentro do projeto para não sujar `game/`. O caminho do
projeto é Blender → `.glb` leve (como na T-193 e na T-301). Os `.glb` gerados para o protótipo abriram no Godot 4.7.2
sem nenhum erro, nos dois renderizadores.

## 2. O menu hoje e onde cada coisa encaixa

Hoje (`ui/menu_bg/menu_bg_truck_stop.gd` + `menu_stop_build.gd`) o pátio do posto à noite com chuva é montado **só com
caixas**: drive-in à esquerda (vitrine, neon ドライブイン/24H, máquinas de bebida, terraço com o mapa = Campanha),
balcão de fretes 運送受付 com paletes = Fretes, oficina com porta de enrolar = Garagem, pátio com 2 rivais =
Multiplayer, via expressa elevada, trem, prédios do horizonte e postes de sódio. O caminhão do jogador é o de verdade.
O que fica fraco: atrás do caminhão, o horizonte é feito de **blocos pretos** e o chão sobe sem nada até a via
expressa. Os paletes e a oficina parecem de brinquedo de perto.

| Lugar da cena | Hoje | Com os objetos | Onde aparece |
| --- | --- | --- | --- |
| Atrás do 運送受付 e da torre 爆走 | vazio escuro | hangar vermelho Hangar_v2_1 + letreiro 丸八運輸 (transportadora fictícia) + pilha de 5 contêineres em 3 cores | **tela inicial** (centro) |
| Atrás do drive-in | blocos do horizonte | prédio 49 com as janelas + letreiro 倉庫; aparelhos de ar condicionado no telhado do drive-in | **tela inicial** (direita) |
| Fundo, além da via | blocos | 2 silos e uma chaminé de tijolo; muro de concreto na beira do pátio | tela inicial (silhueta) |
| Balcão de fretes (Fretes) | paletes de caixas lisas | paletes de madeira, sacos no palete, tambores azuis, caixotes, caçamba de lixo e caixa elétrica ao lado | ao focar FRETES |
| Oficina (Garagem) | caixas com porta de ripas | galpão Warehouse com porta de enrolar de verdade (separar a porta para animar, como hoje) | ao focar GARAGEM |
| Pátio dos rivais (Multiplayer) | marcações no chão | (opção C) contêineres e blocos de concreto em volta | ao focar MULTIPLAYER |

Os kanji/kana nos letreiros são do **mundo 3D** (o pátio do menu é exceção da T-309), não da interface.

## 3. Custo: peso, desempenho e carregamento

**Peso (ETC2 no celular, com mipmaps):** 512 px ≈ 0,17 MB, 1024 px ≈ 0,7 MB, 2048 px ≈ 2,8 MB por textura (sem
canal alfa). A geometria pesa pouco: os 20 `.glb` do protótipo, **com as texturas em JPG dentro**, somam 2,1 MB. O APK
de teste já tem 191 MB, e a Play Store limita o download do módulo base a 200 MB, então cada MB conta.

**Medido no protótipo** (PC simulando o celular: Compatibility, qualidade Média, 2400 × 1080, um quadro da tela
inicial; é a GPU do PC, **não é número de celular**):

| | Chamadas de desenho | Triângulos no quadro | Memória de textura |
| --- | --- | --- | --- |
| Menu atual | 452 | 126 mil | 83 MB |
| Com os 24 objetos da opção B (sem otimizar) | 471 (+19) | 147 mil (+20 mil) | 114 MB (+31 MB, porque o protótipo carrega as texturas sem compressão; em ETC2 seriam ~+4 MB) |

**Orçamento proposto (celular, qualidade Média):** opção B = no máximo **4 MB no APK**, **+15 mil triângulos**
visíveis, **+15 chamadas de desenho** e **+100 ms** para montar o menu no PC. Isso vira um teste
`test_apk_weight_budget` próprio, como nas T-301/T-303.

**Carregar rápido:** os `.glb` com textura ETC2 já importada abrem em dezenas de milissegundos. Os prédios do fundo
podem ser montados um quadro depois do caminhão, para a tela aparecer antes. A chuva e as poças não mudam.

**Luz no Compatibility:** cada malha recebe no máximo 8 luzes. Por isso vale manter os prédios em peças separadas e
iluminar com **janelas e letreiros que brilham** (custo quase zero), não com muitas luzes novas. O protótipo usou 7
luzes novas; na versão final, 3 ou 4 bastam.

**Pipeline proposta** (script novo `blender/scripts/build_t3xx_menu_props.py`, determinístico, lendo os originais):

1. Importar o FBX, escolher o LOD (`_LD2`), apagar o lixo (esfera vazia do galpão, fios, alças e braçadeiras do prédio
   49), aplicar escala (galpão × 100) e pôr a origem no centro da base.
2. **Atlas:** juntar as texturas de cor das peças pequenas do Unity num atlas de 1024 px e as dos prédios num de 2048
   px (ou dois de 1024), mudando as UVs para a célula de cada peça, como na T-193. Um material compartilhado deixa
   cada grupo em 1 chamada de desenho (MultiMesh para contêineres, muros e paletes repetidos).
3. **Reduzir:** prédio 49 com a cor "assada" numa casca simples de ~5 mil triângulos (T-193); galpão em ~3 mil
   triângulos, com a porta de enrolar como nó separado (`GATE_*`) para a animação que já existe.
4. Exportar `.glb` sem imagem (`export_image_format="NONE"`) + PNG do atlas em `game/assets/textures/menu/` com
   `.import` em VRAM (ETC2) e mipmaps. Escurecer e esfriar um pouco a cor no próprio atlas para a noite.
5. Godot: `MenuStopBuild` monta os prédios e as pilhas. Qualidade Baixa = sem silos e chaminé. As luzes novas entram
   em `ground.add_light` (reflexo nas poças).
6. Teste do peso, dos triângulos e dos arquivos; prints PC 1920 × 1080 e celular 2400 × 1080; medir no celular com o
   medidor da T-289.

## 4. Estilo: combina com o jogo?

O jogo hoje é **3D com modelos PBR (.glb)**, desde a decisão de 2026-10-16; a pixel art virou só a origem dos ícones.
Então modelo realista **combina**. O que muda é o "acabamento":

- O pacote Unity é de 2017, só com textura de cor, chapa enferrujada e concreto manchado. À noite, com luz de sódio e
  neon, ele se mistura bem com o nosso cenário (veja os prints). De perto (Fretes, Garagem) fica mais rico do que as
  caixas lisas de hoje.
- O prédio 49 e o galpão são PBR "de verdade" (normal, rugosidade). No celular usaremos só a cor (e talvez a normal do
  galpão), para não destoar e para economizar.
- **Ajustes para a noite com chuva:** cor 15–25% mais escura e puxada para o azul (paleta da noite); rugosidade
  ~0,8 nas paredes e ~0,4 nos telhados de metal (brilho molhado); letreiros e faixas de janela que brilham (rosa,
  ciano, dourado, como o resto do pátio); nada de luz branca forte nos prédios do fundo, para que **o caminhão continue
  sendo a coisa mais brilhante da tela** (regra de ouro do Dekotora).
- **Marcas:** os contêineres têm "CARGO" e códigos genéricos, os barris têm etiquetas de aviso e a caçamba tem um
  adesivo vermelho. Nada de marca real visível nas miniaturas, mas é preciso conferir na textura inteira ao
  implementar (regra do CLAUDE.md). Uma opção é repintar os contêineres nas cores da paleta (vinho, azul-escuro,
  laca).

## 5. Licença (ver `docs/CREDITOS_MENU_OBJETOS.md`)

| Pacote | Pista da origem | Risco | O Marco precisa |
| --- | --- | --- | --- |
| Industrial+Map | `licenseType: Store` em 342 `.meta` (Unity Asset Store), datas de 03 a 09/2017; nomes batem com "RPG/FPS Game Assets for PC/Mobile (Industrial Set)" de Dmitrii Kutsenko, que hoje é grátis na loja (não confirmado) | médio: a licença padrão da Asset Store permite jogo comercial em outro motor (Godot), mas proíbe distribuir os arquivos-fonte; se o pacote foi pego fora da loja, **não pode** | nome do pacote + print de "My Assets" na conta Unity |
| IBuilding49 | 3ds Max; texturas do Photoshop CC 2019 datadas de 20/02/2026 | alto até saber a origem | link da página + tipo de licença |
| Warehouse | Maya, 12/2018–01/2019, imagens de vitrine de loja | alto até saber a origem | link + licença |
| Storage_Solutions | exportado do Blender 3.6.5 | alto até saber a origem | link + licença |

Os originais nunca entram no Git; o jogo recebe só os `.glb`/atlas reduzidos. Os prints de `docs/capturas_t315/`
mostram arte desses pacotes: servem só para a revisão interna até a licença ser confirmada.

## 6. Git

A pasta (440 MB) **hoje está fora do Git só por sorte**. A linha `referencias/` do `.gitignore` (feita para a pasta
`referencias/` da raiz) pega `docs/Referencias/` porque o Git no Windows ignora maiúsculas (`core.ignorecase=true`).
Conferido: com `core.ignorecase=false` (Linux, Mac, servidor de CI) a pasta **não** é ignorada. Proposta (não mexi no
`.gitignore`), acrescentar perto das outras pastas de terceiros:

```
# T-315: objetos de terceiros para o menu (440 MB, licença PENDENTE): nunca commitar
docs/Referencias/Menu - Objetos/
```

Se o Marco preferir uma regra geral: `docs/Referencias/*`, com exceção (`!`) só para o que precisa ir para o Git. A
`docs/Referencias/oficina/` e a `grade_t234/` já têm linha própria. O que entra no Git depois é só o que o script
gera: `.glb` pequenos, atlas PNG e o script.

## 7. Três opções de composição

| | A. Leve | **B. Média (recomendada, a do protótipo)** | C. Ousada |
| --- | --- | --- | --- |
| O que entra | Peças pequenas do Unity: paletes, sacos, tambores, caixotes, caçamba, caixa elétrica, gerador, ar condicionado no telhado do drive-in, muro e blocos de concreto na beira do pátio | A + hangar vermelho atrás do balcão de fretes, pilhas de contêineres (3 cores), prédio 49 reduzido atrás do drive-in, 2 silos e chaminé ao fundo, galpão com porta de enrolar no lugar da oficina, 2 letreiros novos no mundo | B + terminal de contêineres com pilhas altas no pátio dos rivais, tanques e canos, estantes do Storage visíveis com a porta do galpão aberta (Garagem), prédio 49 com normal map, um pórtico de contêiner (modelar) e um lugar novo da câmera |
| Peso no APK | ~1 MB (1 atlas 1024) | ~3–4 MB (atlas 1024 + 2048) | ~7–9 MB |
| Triângulos a mais | ~3 mil | ~12–15 mil (protótipo sem otimizar: 25 mil carregados, +20 mil no quadro) | ~30–40 mil |
| Chamadas de desenho a mais | +3–5 | +10–15 (protótipo sem otimizar: +19) | +25–40 |
| Efeito na tela inicial | pequeno (silhuetas no telhado, muro) | **grande**: o fundo vira um pátio industrial de verdade, com profundidade | grande, mas o fundo fica cheio e pode competir com o caminhão |
| Efeito nos lugares (Fretes/Garagem) | grande em Fretes | grande em Fretes e Garagem | o maior |
| Risco | baixo | baixo/médio (medir no celular) | médio/alto: FPS do celular, APK, tempo de trabalho |
| Licença necessária | só o pacote Unity | pacote Unity (+ Warehouse e IBuilding49, ou trocar por Hangar_v2 e Hangar_v4) | os quatro pacotes |

## 8. O protótipo (como foi feito e o que mostra)

- 20 modelos convertidos para `.glb` leves (texturas de 256–1024 px) por `mock_glb_t315.py`, na pasta temporária da
  sessão, e montados no menu de verdade por `mock_menu_t315.gd`. O script roda o Godot com `-s` e o próprio menu
  (`--shot`) tira a foto. As caixas antigas dos paletes e da oficina foram só **escondidas na memória**: nenhum arquivo
  do projeto mudou.
- Prints (opção B, sem otimização nem ajuste de cor):
  - `docs/capturas_t315/antes_pc_1920x1080.png` × `media_pc_1920x1080.png` (tela inicial, PC Forward+)
  - `docs/capturas_t315/antes_cel_2400x1080.png` × `media_cel_2400x1080.png` (Compatibility, qualidade Média)
  - `docs/capturas_t315/antes_freight_pc_1920x1080.png` × `media_freight_pc_1920x1080.png` (foco em FRETES)
  - `docs/capturas_t315/antes_garage_pc_1920x1080.png` × `media_garage_pc_1920x1080.png` (foco em GARAGEM)
  - folhas `folha_antes_depois_pc.png` (3 pares) e `folha_antes_depois_cel.png`; miniaturas `inventario_modelos.png`
- O que o protótipo **não** resolve (fica para a tarefa de verdade): a porta do galpão ainda não anima; o letreiro
  整備工場 tem de descer para a fachada nova; a câmera da Garagem ficou perto demais do galpão novo; os prédios do fundo
  ainda estão escuros (faltam janelas que brilham); a cor não foi ajustada para a noite.

## 9. Decisões do Marco (PRECISA DECISÃO)

1. **Licença** de cada pacote (tabela da seção 5). Sem isso, nada entra no jogo.
2. **Opção:** A, B (recomendada) ou C.
3. **`.gitignore`:** autorizar a linha `docs/Referencias/Menu - Objetos/` (ou a regra geral `docs/Referencias/*`).
4. **Aparência:** manter o "sujo/enferrujado" dos modelos ou repintar contêineres e hangares nas cores da paleta.
