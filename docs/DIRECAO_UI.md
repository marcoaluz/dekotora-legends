# Direção de UI — Chrome Dynasty: Truck Dekotora (T-328)

Status: **PROPOSTA para o Marco aprovar.** Escrita a partir do menu da T-300 (faixas pintadas, placas de dinheiro e
fama, rádio CB, logo cromado com o selo neon), da tela de resultado da T-310 e dos materiais que já existem no jogo.
Vale para todas as telas fora da corrida: Vitória/Derrota (primeira, T-328), depois Garagem (T-333), Mercado de
fretes (T-334), Diário (T-335) e Opções (uma por tarefa).

## 1. A ideia em uma frase

**Cada tela é um objeto do mundo do caminhoneiro, não um cartão de aplicativo.** O painel de resultado é uma placa
de aço rebitada da oficina; o pagamento é um recibo de frete impresso e carimbado; os números são o painel de LED da
cabine; o destaque é um letreiro de neon; o título é uma faixa laqueada com letras douradas. O menu já faz isso
(noren, placa de madeira com parafusos, andon, rádio CB); as outras telas passam a falar a mesma língua.

## 2. O que é "cara de IA" e o que fazemos no lugar

| Cara de IA (evitar) | No lugar (fazer) |
| --- | --- |
| Lista vertical de botões iguais com ícone na frente | Objetos diferentes por função: faixa pintada, tecla de painel, interruptor de metal |
| Cartão liso arredondado com borda fina e sombra | Placa com MATERIAL: aço escovado com rebites, madeira laqueada, papel de recibo, vidro de LCD |
| Gradiente roxo-azul sem textura | Cor chapada do material + uma luz que vem de algum lugar (bisel em cima, sombra embaixo) |
| Ícones de linha genéricos para tudo | Brasões redondos desenhados (kamon do jogo) para identidade; ícone de linha só para utilidade (voltar, fechar) |
| Tudo aparece de uma vez com "fade" | Sequência com causa: a placa cai e balança, o recibo sai da impressora, o carimbo bate, o neon pisca ao acender |
| Texto centralizado, fonte única | Hierarquia por fonte: título condensado esportivo, texto legível, números de painel |
| Cantos todos iguais (raio 12) | Cada material tem o seu canto: aço = chanfro, madeira = quina viva, papel = picote, neon = tubo |

## 3. Paleta (só estas cores na interface)

| Nome | Hex | Onde usar |
| --- | --- | --- |
| Noite | `#07080c` | Fundo mais escuro, letras gravadas, sombra |
| Azul-marinho | `#0b1222` | Base de painel, vidro do LCD apagado |
| Azul-marinho claro | `#14234a` | Tecido (noren), fundo de grupo |
| Vinho | `#5a0f22` | Faixa de título da derrota, tecido, laca vermelha |
| Vinho claro | `#a8343f` | Desenho do padrão sobre o vinho |
| Laca (madeira) | `#2a120c` | Placas de madeira laqueada (dinheiro, fama, retrato) |
| Madeira clara | `#6e4528` | Veio da madeira |
| Aço escuro | `#1b2233` | Placa de aço escovado |
| Aço | `#8a93a8` | Rebite, texto gravado em aço, nota C |
| Cromo claro | `#e3e8f2` | Brilho do cromo, nota A |
| Ouro | `#f5cc5a` | Molduras, títulos, rebites de latão, nota S |
| Ouro claro | `#fff1b8` | Reflexo que passeia no ouro |
| Ouro escuro | `#8a5a12` | Sombra do ouro, letra gravada no ouro |
| Bronze | `#cf8a4c` | Nota B |
| Neon rosa | `#ff2e88` | Letreiro neon, botão principal aceso, recorde (o rosa do selo do logo) |
| Miolo do neon | `#ffe1ef` | Centro branco do tubo de neon |
| Ciano | `#21e6ff` | Só detalhe (Fama, foco do teclado); nunca área grande |
| LED âmbar | `#ffb347` | Números do painel, LCD do rádio |
| LED verde | `#3fe07a` | Barra boa (>= 80%), luz ok |
| LED vermelho | `#ff3b30` | Barra ruim (< 50%), alerta, luz de quebra |
| Papel de recibo | `#f1e8d2` | Recibo de frete, etiqueta de oficina |
| Tinta | `#2b2a33` | Texto impresso no papel |
| Carimbo | `#c8202f` | Tinta do carimbo (PAGO / NÃO PAGO) |
| Texto | `#e9eef5` | Texto sobre fundo escuro |
| Texto apagado | `#9aa3c0` | Rótulos, legendas |

Regras: no máximo **um** destaque quente (ouro OU neon rosa) por grupo; ciano só em pontos pequenos; verde/âmbar/
vermelho só como luz (LED, barra, carimbo), nunca como fundo. As cores ficam no tema `game/data/ui/theme.tres` (tipo
`Kit`) e em `KitPalette` (código).

## 4. Fontes (Google Fonts, licença OFL, em `game/assets/fonts/`, registradas em `game/assets/LICENCAS.md`)

| Papel | Fonte | Pesos | Por quê |
| --- | --- | --- | --- |
| Display (títulos, VITÓRIA, botões, cabeçalhos de grupo) | **Saira ExtraCondensed** | ExtraBold, Black | Condensada e esportiva (cara de número de corrida e de letreiro de caminhão); cabe palavra grande em pouco espaço no celular |
| Texto (rótulos, frases, listas) | **Barlow Semi Condensed** | Medium, Bold | Desenhada a partir de placas de rodovia e de matrícula: combina com o mundo e lê bem em tamanho pequeno |
| Números de painel (tempo, dinheiro, %, LED, recibo) | **Share Tech Mono** | Regular | Monoespaçada: os números não "dançam" quando contam; parece visor de painel e impressora de recibo |

- Rajdhani (a fonte de hoje) continua nas telas que ainda não foram refeitas; sai de cada tela quando ela for refeita.
- Tamanhos na base 960x540 (o jogo escala): título 44–56, cabeçalho de grupo 14–16, texto 13–15 (mínimo **12**),
  números de painel 16–30, legenda gravada 10–11 (mínimo **10**, só em caixa alta).
- Japonês: nenhuma das três fontes tem kanji, de propósito. Texto da interface só pt-BR/en (regra T-309).

## 5. Materiais (regras de cada painel)

| Material | Componente | Como é desenhado | Regras |
| --- | --- | --- | --- |
| Aço escovado com rebites | `MetalPlate` | Riscos horizontais finos, bisel claro em cima e escuro embaixo, chanfro nos cantos, 4–8 rebites de latão com ponto de luz | Painel principal de uma tela; 1 por tela (2 no máximo) |
| Placa gravada | `EngravedTag` | Letras "afundadas" (sombra em cima, luz embaixo) numa plaquinha de aço/latão com 2 parafusos | Rótulos de grupo, nomes de campo, "1º LUGAR" |
| Madeira laqueada | (`MenuPlates`, `RivalPortrait` do menu) | Laca escura brilhante, veio leve, moldura dourada | Dinheiro, fama, retrato: o que é "do motorista" |
| Papel de recibo / etiqueta | `PaperSlip` | Papel creme com picote no topo, linhas pontilhadas, tinta escura, leve inclinação; etiqueta com furo e cordão | Pagamento, contrato de frete, danos ("etiqueta de oficina") |
| Carimbo | `Hanko` | Círculo/retângulo de tinta vermelha com falhas, texto PT ou iniciais, girado alguns graus | "PAGO", "NÃO PAGO", "ENTREGUE", "CD" (Chrome Dynasty). **Sem japonês** |
| LED / LCD do painel | `StatusLed`, `LedBar`, `CountUpLabel` | Vidro escuro, segmentos que acendem, número monoespaçado com brilho leve | Números que contam, barras de condição |
| Neon | `NeonButton`, faixa de recorde | Tubo com miolo claro e halo em camadas, pisca ao acender | Ação principal e "NOVO RECORDE". 1 neon aceso por tela |
| Ouro metálico | `GoldFrame`, `GoldText` | Degradê de ouro em faixas + reflexo que passeia | Molduras, título da vitória, nota S |
| Tecido / faixa | `TitleBand`, `RibbonBanner` | Faixa laqueada com borda dourada (TitleBand); fita com pontas em "V" e dobras (RibbonBanner) | Título da tela, prêmios |
| Interruptor / tecla | `MetalSwitch`, `Keycap` | Alavanca de metal com placa ON/OFF; tecla de plástico grossa com legenda | Opções liga/desliga; ações secundárias (VOLTAR, GARAGEM) |

- **Tudo é desenhado por código** (`_draw` e StyleBox), sem imagem nova por painel: custa pouco no celular e não
  aumenta o APK. Shader só onde já existe (padrão japonês do menu, logo cromado).
- Um material por nível: dentro da placa de aço os grupos são vidro escuro ou papel, nunca outra placa de aço.
- Luz sempre de cima (bisel claro em cima, sombra embaixo), igual nas faixas do menu.

## 6. Ícones e marcas

- **Brasões (kamon) do jogo**: SVG nossos em `game/assets/ui/kamon/`, redondos e simétricos, **sem letras**, em 2
  tamanhos: `_s` (traço grosso, para 16–28 px) e `_l` (com detalhe, para 48–128 px). Cada assunto tem o seu: roda
  (garagem/mecânica), moeda furada (dinheiro/frete), estrela (Fama), relógio (tempo), caixa (carga), chaves
  cruzadas (danos/reparo), velocímetro (desempenho), raio (corrida rápida/combo), onda (litoral), louro com roda
  (vitória), anel rachado (derrota), estrada (trecho), engrenagem (opções), livro (diário).
- Ícones de linha (Lucide) ficam só para utilidade pequena: seta de voltar, fechar, play.
- **Logo**: o `ChromeLogo` da T-300 (cromo com brilho que passeia) ganha **reflexo** embaixo; o selo neon 爆走 fica como
  está (identidade, decisão do Marco).
- **Marca curta** (`BrandMark`): monograma "CD" cromado dentro de um anel de brasão dourado, com brilho; vai no canto
  das telas no lugar do logo grande.
- **Selos de resultado**: Vitória = louro dourado com a roda e a fita "VITÓRIA"; Derrota = anel de aço rachado com a
  fita "DERROTA" em vinho. Animados (giram 1 vez ao entrar e brilham).

## 7. Animações

- **Toda entrada é uma sequência com causa** (cair, bater, imprimir, acender), curta: a tela de resultado inteira
  termina em ~3 s. Cada objeto tem o seu som quando já existir (moeda, taiko, estalo).
- **Pulável**: o primeiro toque/tecla/botão mostra tudo pronto; o seguinte é o botão de sempre (regra da T-308).
- **Vida parada** (depois da entrada): só coisas baratas e lentas — reflexo que passeia no ouro a cada 3–5 s, neon
  com uma piscadinha rara, LED de "ok" respirando, papel parado. Nada que pisque o tempo todo.
- **Opções > Gráficos > "Reduzir efeitos da interface"** (novo): sem tremor, sem piscar do neon, sem reflexo que
  passeia, sem quique; as coisas só aparecem em ordem (fade curto). Não muda nenhum número.
- Custo: nenhum shader novo de tela cheia; nenhum `_draw` refeito todo quadro sem mudança (redesenha só quando o
  valor anima); no celular Baixa/Média tudo igual, só a vida parada é mais lenta.

## 8. Hierarquia (o que o olho vê primeiro)

1. **Herói** (1 coisa): o resultado (VITÓRIA + selo) ou o objeto principal da tela (caminhão na garagem, contrato).
2. **Dado principal** (2–3 coisas): pagamento, nota, tempo. Número grande de painel.
3. **Detalhe** (o resto): linhas do recibo, barras, danos, etiquetas.
4. **Ação**: 1 botão principal aceso (neon) no canto de baixo à direita, onde o polegar alcança; secundários como
   tecla de painel à esquerda dele.

Regras: área de toque mínima 44 x 44 na base 960x540; nada importante nas bordas de 14 px (celular 20:9 e entalhe);
o caminhão 3D fica à esquerda e o painel à direita nas telas de resultado e de garagem.

## 9. Japonês

- Interface: **nenhum** kanji/kana em nenhuma peça do kit (títulos, carimbo, brasões, botões). Carimbo usa texto PT
  ("PAGO") ou iniciais ("CD"). Brasão = desenho, sem letra.
- Mundo do jogo (placas, letreiros, caminhões, pátio 3D do menu): pode ter japonês.
- O selo neon 爆走 do logo continua como está.

## 10. Mock das telas

### Vitória (T-328, FEITA: `scripts/ui/result_screen.gd` + `result_header.gd` + `result_kit_cards.gd`)

```
+--------------------------------------------------------------------------------------------+
| [CD]                                     +---------- placa de aço rebitada --------------+ |
|                                          | (o) VITÓRIA  ...ouro com reflexo...   [SELO]  | |
|  (corrida ao fundo: o caminhão           |     [1º LUGAR]  (placa gravada)       louro  | |
|   do jogador de frente 3/4, à            |  ~ NOVO RECORDE 3:04,37 ~ (neon rosa)  [ S ]  | |
|   esquerda; câmera "result")             | DESEMPENHO (gravado)   | RECIBO DE FRETE     | |
|                                          | TEMPO   [3:04,37] LED  | Frete       48.000 ¥| |
|                                          | PRAZO   [4:00] folga   | Perda carga -2.880 ¥| |
|                                          | ULTRAP. [5]            | Bônus pos. +24.000 ¥| |
|                                          | FAMA    [+118]         | Bônus Fama  +5.900 ¥| |
|                                          | CONDIÇÃO  motor [|||||||||| ] 92%  | TOTAL 75.020 ¥| |
|                                          |           direção [|||||||   ] 71% |   (PAGO) ✓ | |
|                                          | DANOS  [etiqueta] Cromado envolvente · amassada | |
|                                          | RESUMO [tag][tag][tag]       [GARAGEM*] [CONTINUAR] | |
+--------------------------------------------------------------------------------------------+
```
`*` = só se a navegação de hoje tiver (hoje não tem: fica só CONTINUAR, como na T-310).

### Derrota

Mesma placa, título **DERROTA** em vinho/aço (sem ouro), selo do anel rachado, recibo com o carimbo **NÃO PAGO** e o
motivo ("Sem vitória, o frete não é pago"), sem Fama; LEDs âmbar/vermelho; CONTINUAR em neon (mesmo lugar).

### O que ficou diferente do mock na tela feita (T-328, prints em `docs/capturas_t328/`)

1. "1º LUGAR" vai na **fita do selo** (medalha), não numa placa gravada separada: a mesma informação não aparece 2 vezes.
2. O letreiro NOVO RECORDE tem 2–3 linhas (título, tempo "antes", 2º destaque), como na T-312, para nada ser cortado.
3. DANOS ficou na coluna da direita, embaixo do recibo, como janela escura (não etiqueta de papel): cabe na altura de
   540 e respeita "um material por nível" (o recibo já é o papel).
4. O carimbo PAGO / NÃO PAGO fica no alto do recibo, ao lado do título, e não perto do total: não cobre nenhum número.
5. O subtítulo FINANCEIRO do recibo saiu (espaço); o título RECIBO DE FRETE já diz o que é.
6. Botão GARAGEM não foi criado (navegação igual à de hoje; pergunta 4 da seção 12).
7. Economia ainda não feita: o espaço das **estrelas do trecho** (no cabeçalho) e do **anúncio para recuperar a carga**
   (embaixo do recibo, só na vitória com carga perdida) existe e fica escondido (`ResultScreen.economy_slots`).

### Garagem (proposta da T-328; FEITA na T-333, ver "Garagem feita" logo abaixo)

Caminhão 3D no centro (como hoje). À esquerda, as categorias viram **teclas de painel** (`Keycap`) numa régua de aço
com o brasão de cada uma (roda, teto, lateral...). À direita, a ficha da peça é uma **etiqueta de loja** (`PaperSlip`)
presa por um clipe numa placa de aço, com o preço em número de painel e o Destaque em LED; COMPRAR/INSTALAR = botão
neon; cores/LED = `MetalSwitch` e amostras de tinta. Dinheiro/Fama no topo = as placas de madeira laqueada do menu.

### Garagem feita (T-333: `scripts/ui/garage_kit.gd`, `garage_kit_style.gd`, `garage_keys.gd`, `garage_kit_bars.gd`)

```
+--------------------------------------------------------------------------------------------------------+
| [CD] [faixa: (roda) GARAGEM em ouro]                     [madeira: DINHEIRO] [FAMA] [DESTAQUE] numeros |
| +-- placa de aco (rebites) --+                                 +-- placa de aco (rebites) --+          |
| | [MODELO][DECORACAO][MEC][REP] teclas c/ brasao + lampada |     | [vitrine de vidro: miniatura]|          |
| | [FRENTE][TETO][LATERAL]...  teclas (escolhida afundada)  |     |   clipe                      |          |
| | ----- sulco -----                                         |     | [etiqueta de papel: nome     |          |
| | [<] [Para-choque frontal (1/7) v] [>]                     |     |   encaixe . lugar ---------- |          |
| | [vidro: miniatura, nome, preco LED] x 2 colunas           |     |   PRECO        48.000 ¥ ]   |          |
| |                                          caminhao 3D       |     | (lampada) so para ver...     |          |
| |                                                            |     | (chaves) ACOES               |          |
| |                                                            |     | [ COMPRAR E INSTALAR ] neon  |          |
| |                                                            |     | [SO COMPRAR] [VOLTAR] teclas |          |
| +---------------------------+                                 | (velocimetro) DADOS [LCD]   |          |
| [< VOLTAR]   [vidro: CAMERA FRENTE* LADO TRASEIRA TETO RODAS] [CONTROLE GIRAR VER EM MOV. (LIGA)NOITE] |
+--------------------------------------------------------------------------------------------------------+
```
Diferenças do mock acima: só as 4 abas têm brasão (subcategorias com ícone de linha); o Destaque da peça fica no LCD
de Dados (a etiqueta tem nome e preço); opções de LED/posição são teclas com lâmpada (só NOITE é interruptor);
INSTALADA / NÃO CABE são carimbo na etiqueta. Prints em `docs/capturas_t333/antes|depois/`.

### Mercado de fretes (proposta da T-328; FEITO na T-334, ver "Mercado de fretes feito" logo abaixo)

O balcão da casinha de Fretes (T-323): cada contrato é uma **folha de frete** (`PaperSlip`) presa num quadro de
madeira laqueada, com o carimbo do tipo de carga (frágil, pesada...), o valor em número de painel e o brasão do
trecho; o escolhido fica por cima, levemente girado; ACEITAR = neon. O chefe na placa com retrato (como hoje).

### Mercado de fretes feito (T-334: `scripts/ui/freight_market.gd`, `freight_kit.gd`, `freight_sheet.gd`)

```
+--------------------------------------------------------------------------------------------------------+
| [CD] [faixa: (moeda) MERCADO DE FRETES em ouro]      [madeira: CAMINHAO Bau medio . ate 12 t][DINHEIRO][FAMA] |
| +-- placa de aco: (caixa) QUADRO DE FRETES ---- 4 contratos --+  +-- placa de aco (folha de frete) ---+ |
| | (o) [etiqueta: (pict) Madeira . 12 t      [PESADA]  19.800 ¥ ]| |        clipe                        | |
| |     [ Chigasaki -> Atami                          3,0 km . 2:13]| | [papel girado 1,2 graus:           | |
| |     [ Trecho 1 . Rodovia costeira . Litoral                   ]| |  Madeira . 12 t          [PESADA]  | |
| | ( ) [etiqueta mais apagada ...              BAU PEQUENO (tinta)]| |  (onda) Trecho 1 . Rodovia . Litoral| |
| | ( ) [etiqueta ...                           RIVAL RECUSA       ]| |  ORIGEM Chigasaki -> DESTINO Atami | |
| | (estrada) TRECHOS BLOQUEADOS (gravado)                          | |  Distancia 3,0 km / Prazo / Peso   | |
| | [vidro: (brasao) Trecho 2 . Viaduto  30.000 ¥   (cadeado) 20 FAMA]| |  VALOR            19.800 ¥ ]      | |
| +---------------------------------------------------------------+ | (lampada) PESADA: acelera menos     | |
|                                                                    | [        ACEITAR        ] neon     | |
|                                                                    +------------------------------------+ |
| [< VOLTAR]  [foto do chefe]  [vidro: ULTIMO ENTREGUE (o) Chigasaki -> Atami  pago 18.700 ¥]  [ATUALIZAR] |
+--------------------------------------------------------------------------------------------------------+
```
Diferenças da proposta acima: (a) as etiquetas ficam presas na **placa de aço** (tachinhas de latão), não num quadro
de madeira: "um material por nível" (dentro do aço só papel e vidro) e a mesma cara da garagem; (b) "o escolhido por
cima, girado" virou duas coisas: a etiqueta escolhida sai da fila, fica mais clara e acende a lâmpada verde, e a
**folha da direita** (a ficha completa dele) é que fica girada 1,2°; (c) o brasão do trecho é o do **cenário** (onda
no litoral, estrada na cidade e na montanha: não existe brasão de cidade/montanha); (d) ACEITAR = neon só na folha
(um por tela): tocar numa etiqueta escolhe, Enter/A numa etiqueta aceita direto; (e) a foto do chefe continua a peça
da T-301 (madeira laqueada; letras ainda na fonte antiga); (f) a placa da direita não tem placa gravada em cima (o
espaço vai para a fala do rival); se a fala não couber, ela rola dentro da placa e o ACEITAR fica sempre embaixo. Prints em `docs/capturas_t334/antes|depois/`.

### Diário de direção (proposta da T-328; FEITO na T-335, ver "Diário feito" logo abaixo)

Um **caderno de bordo** de capa de couro/laca: cada trecho é uma linha de tabela impressa com o recorde em m:ss,cc,
a melhor posição e um carimbo "VENCIDO" / "ABERTO" / cadeado; o resumo do motorista no alto numa placa gravada;
NOVA CARREIRA = tecla com tampa de segurança (`MetalSwitch` vermelho), para não apertar sem querer.

### Diário feito (T-335: `scripts/ui/menu/driving_diary.gd`, `diary_kit.gd`, `career_confirm.gd`, `kit/safety_key.gd`)

```
+--------------------------------------------------------------------------------------------------------+
| [CD] [faixa: (livro) DIARIO DE DIRECAO em ouro]      [madeira: TRECHOS VENCIDOS 1/3] [DINHEIRO] [FAMA]   |
| +-- placa de aco: (livro) REGISTRO DE TRECHOS ------------------------------------- 3 trechos --+       |
| | +lombada de laca+ pagina pautada (papel creme, margem vermelha dupla) ----------------------+ |       |
| | |  :  |      TRECHO                      MELHOR TEMPO   MELHOR POSICAO   SITUACAO           | |       |
| | |  :  |(onda) Trecho 1 . Rodovia costeira   3:04,37        1o         [VENCIDO] (carimbo)   | |       |
| | |  :  |       Litoral . 3,0 km . Rival: ...                                                    | |       |
| | |  :  |(estr) Trecho 2 . Viaduto urbano       -            3o         [ABERTO] (tinta)      | |       |
| | |  :  |(estr) Trecho 3 . Montanha (chefe)     -            -          (cadeado) BLOQUEADO   | |       |
| | |  :  |                                                                        60 FAMA      | |       |
| | |  :  |  ...pautas vazias ate o fim da pagina...                                             | |       |
| +---------------------------------------------------------------------------------------------+       |
| [< VOLTAR]                                                   [tampa vermelha sobre NOVA CARREIRA]     |
+--------------------------------------------------------------------------------------------------------+
```
Diferenças da proposta acima: (a) a capa de laca virou a **lombada de laca com pesponto dourado** à esquerda da
página (a página de papel fica na placa de aço: "um material por nível" e a mesma cara da Garagem e dos Fretes);
(b) o resumo do motorista vai nas **placas de madeira do topo** (TRECHOS VENCIDOS, DINHEIRO, FAMA), como nas outras
telas, e não numa placa gravada (a placa gravada REGISTRO DE TRECHOS fica no título da página); (c) cada entrada
ocupa 2 pautas: o nome e, embaixo, uma linha pequena com cenário · km · rival (dados que já existem no trecho); o
bloqueado mostra cadeado + BLOQUEADO + a Fama pedida (antes: "Bloqueado (falta Fama)"); (d) a tecla com tampa é uma
peça nova do kit (`SafetyKey`, tecla vinho com tampa de plástico vermelho e alça zebrada), não um `MetalSwitch`: um
aperto levanta a tampa e já abre a confirmação (mesmo número de toques de antes); cancelar fecha a tampa; (e) sem
neon: nenhuma ação aqui é a que a tela convida (NOVA CARREIRA apaga o perfil); (f) a confirmação de NOVA CARREIRA
também passou para o kit (placa de aço, aviso em vidro com lâmpada vermelha, CANCELAR com foco, SIM, RECOMEÇAR em
tecla vinho). Prints em `docs/capturas_t335/antes|depois/`.

### Opções (proposta da T-328; FEITA na T-336, ver "Opções feitas" logo abaixo)

O **painel elétrico da cabine**: cada aba é uma tecla (`Keycap`), cada liga/desliga é um `MetalSwitch` com placa
ON/OFF gravada e LED, os volumes são `LedBar` com botões − / +, a qualidade gráfica é uma chave giratória de 4
posições. "Reduzir efeitos da interface" fica em Gráficos.

### Opções feitas (T-336: `scripts/ui/options_panel.gd`, `options_pages.gd`, `options_kit.gd`, `kit/led_slider.gd`, `kit/level_selector.gd`)

```
+--------------------------------------------------------------------------------------------------------+
| [CD] [faixa: (engrenagem) OPCOES em ouro]                                                              |
| +-- placa de aco --+  +-- placa de aco: [GRAFICOS] (gravado) ------------------------------------+ |
| | [CONTROLES]   (o) |  | [TELA] (latao gravado)                                                 | |
| | [GRAFICOS]*   (o) |  | [vidro: Fundo da tela inicial    [Posto a noite]* [Rodovia a noite]   | |
| | [AUDIO]       (o) |  |         Qualidade grafica        [=BAIXA][=MEDIA][=ALTA][=ULTRA]_     | |
| | [CONTA]       (o) |  |         dica...                                                        | |
| | [AVANCADO]    (o) |  |         [LIGA/DESL|alavanca](o) Mostrar FPS na corrida ]               | |
| |                   |  | [EFEITOS DA CORRIDA]                                                   | |
| |                   |  | [vidro: (alavanca) Efeitos de velocidade   (alavanca) Reflexo...     ]| |
| |                   |  | [VOLUME] [vidro: Volume da musica  [-] [LED|||||||    ] [+]  80%     ]| |
| +-------------------+  +------------------------------------------------------------- rola ------+ |
| [< VOLTAR]                                                                                             |
+--------------------------------------------------------------------------------------------------------+
```
Diferenças da proposta acima: (a) a qualidade gráfica é uma fila de **blocos de LED** (`LevelSelector`), não uma chave
giratória: cabe no celular e mostra o nome de cada nível; a dificuldade dos chefes usa a mesma peça (verde/âmbar/
vermelho); (b) os volumes são uma barra de LED que se arrasta (`LedSlider`, um HSlider por baixo) **e** as teclas
- / +; (c) as abas usam ícone de linha (não há brasão de controle, tela, som ou pessoa); (d) as escolhas que eram listas
viraram teclas lado a lado; (e) as opções ficam em grupos com nome (plaquinha de latão sobre vidro: um material por
nível); (f) APAGAR PERFIL usa a `SafetyKey` do Diário; (g) sem neon; na pausa a corrida fica escurecida atrás.
Prints em `docs/capturas_t336/antes|depois/`.

## 11. Kit (`game/scenes/ui/kit/` + `game/scripts/ui/kit/`)

| Peça | Uso principal |
| --- | --- |
| `MetalPlate` | Painel principal com rebites |
| `EngravedTag` | Rótulos gravados |
| `StatusLed` | Luz de estado (ok / atenção / quebrado) |
| `LedBar` | Barra segmentada (condição, volume) |
| `MetalSwitch` | Liga/desliga |
| `Keycap` | Botão secundário / aba |
| `PaperSlip` | Recibo, etiqueta, folha de frete |
| `GoldFrame` | Moldura dourada (selo da nota, retrato) |
| `TitleBand` | Faixa do título |
| `RibbonBanner` | Fita com pontas (selos, prêmio) |
| `Hanko` | Carimbo (PAGO / NÃO PAGO / iniciais) |
| `GoldText` | Texto em ouro com reflexo que passeia |
| `CountUpLabel` | Número que conta (dinheiro, tempo, %) |
| `KamonIcon` | Brasão desenhado (SVG do jogo) |
| `NeonButton` | Ação principal em neon |
| `BrandMark` | Marca curta "CD" animada |
| `ResultSeal` | Selo animado de vitória/derrota |
| `SafetyKey` | Tecla com tampa de segurança (ação que apaga algo: NOVA CARREIRA) (T-335) |
| `LedSlider` | Volume / tamanho como barra de LED que se arrasta (T-336) |
| `LevelSelector` | Nível (qualidade, dificuldade) em blocos de LED (T-336) |

Reaproveitados do menu (não duplicados): `ChromeLogo` (agora com reflexo), `NeonSeal`, `JpPattern`, `ShineSweep`,
`PopHolder`, `LabelFit`, placas `MenuPlates`, `RivalPortrait`.

## 12. Para o Marco decidir

1. Aprovar a paleta, as 3 fontes e as regras de material (ou pedir troca).
2. Aprovar os brasões, a marca "CD" e os selos (`docs/capturas_t328/folha_marcas.png`) antes de irem para as outras telas.
3. Aprovar a Vitória/Derrota nova (`docs/capturas_t328/`) e a ordem das próximas telas (Garagem → Fretes → Diário → Opções).
4. Botão GARAGEM na tela de resultado: hoje não existe (só CONTINUAR). Quer um atalho para a garagem? (muda a navegação)
