---
name: arte-dekotora
description: Use quando for decidir COMO algo do Chrome Dynasty: Truck Dekotora (antes Dekotora Legends / Kaidō Bakusō) deve parecer — desenhar ou modelar um caminhão, peça decorativa, mural, cenário, UI ou ícone; escolher cores; avaliar uma folha de contato; ou traduzir um pedido visual do Marco ("mais brilho", "mais Dekotora") em mudanças concretas. Direção de arte e critérios de qualidade; o como-fazer técnico está nas skills blender-pixelart e godot-dekotora.
---

# Direção de arte — Chrome Dynasty: Truck Dekotora

## A identidade em uma frase

Caminhões de trabalho transformados em altares de cromo e luz: **excesso organizado**. Simetria, brilho,
camadas de cromo, fileiras de luzes, pintura lateral dramática, tudo legível em 96 pixels.

## Vocabulário visual (o que faz um caminhão parecer Dekotora)

| Elemento | Onde | Como ler em pixel art |
| --- | --- | --- |
| Para-choque frontal em degraus | Frente, embaixo | Faixas horizontais de cromo alternando claro/escuro |
| Viseira sobre o para-brisa | Topo da cabine | Aba larga, dourada ou cromada, com luzes na borda |
| Fileiras de luzes de marcação | Teto, laterais, para-choques | Pontos de 1 px de cor clara, espaçados igualmente |
| Andon (painel luminoso) | Traseira e topo | Retângulo emissivo com kanji/letras grandes, borda cromada |
| Saias laterais | Embaixo do baú | Faixa longa de cromo com luzes |
| Mural lateral | Lados do baú | Grandes formas de cor: ondas, raios, faixas; contraste forte |
| Escadas e alças cromadas | Traseira | Linhas verticais finas e claras |

Evite: marcas e logotipos reais, nomes de fabricantes, cópia de caminhões famosos identificáveis.

## Regras de legibilidade em pixel art pequena

1. **Silhueta primeiro.** O caminhão tem de ser reconhecível só pela forma preenchida de uma cor.
   Peças maiores mudam a silhueta (para-choque, viseira, luzes de teto) — isso é bom.
2. **Contraste de valor** antes de cor: cromo = escuro + claro lado a lado; nunca cinza médio chapado.
3. **Detalhe mínimo de 1 pixel** no tamanho final. O que tiver menos de ~0,08 m some; aumente ou remova.
4. **Simetria** na vista traseira: Dekotora é simétrico; desalinhar 1 px já parece erro.
5. **Luzes são pontos isolados** com 1 px de espaço entre si; luz grudada vira faixa.
6. **No máximo 3 tons por material** (sombra, base, luz) + contorno. Mais que isso vira ruído.
7. **Contorno** escuro no caminhão e nos carros; sem contorno em luzes, fumaça e cenário distante.

## Paleta

- Fonte única: `blender/palettes/dekotora.json` (40 cores). Grupos: noite, neon, cromo, dourado, pinturas, borracha/asfalto, luzes.
- Noite: fundo nos azuis-violeta; destaque nos neons rosa/ciano e no dourado.
- Pintura base dos caminhões: branco, vermelho, azul ou verde da paleta. Mural usa no máximo 3 cores + cromo.
- Nunca adicione cor fora da paleta sem registrar em `docs/DECISOES.md`.

## Traduzindo pedidos do Marco

| Ele diz | Mudanças concretas para propor |
| --- | --- |
| "Mais Dekotora" | Viseira maior, mais fileiras de luzes, para-choque com mais degraus, andon maior |
| "Mais brilho" | Mais pixels emissivos, glow mais forte no Godot, cromo com faixa clara mais larga |
| "Está apagado/sem vida" | Mais contraste de valor; pintura mais saturada; contorno |
| "Está poluído" | Menos peças pequenas; aumentar espaçamento entre luzes; tirar um tom |
| "Parece de brinquedo" | Proporção mais longa e baixa; rodas menores; menos chanfro |
| "Muito pequeno na tela" | Quadro mais largo ou ângulos de curva menores (ver blender-pixelart) |

Sempre proponha 2 ou 3 variações lado a lado na folha de contato, em vez de uma só.

## Critérios para aprovar uma folha de contato

- [ ] Reconhecível como caminhão Dekotora a 1× (sem ampliar)
- [ ] Os 5 ângulos parecem o mesmo caminhão girando (sem saltos de tamanho ou cor)
- [ ] Peças empilhadas sem buracos nem sobras de pixels
- [ ] Estados `dent` e `broken` diferentes à primeira vista
- [ ] Luzes legíveis à noite com o glow ligado
- [ ] Todas as cores da paleta (checagem automática da skill blender-pixelart)

## Fora do caminhão

- **Cenário**: camadas de parallax com poucas cores; quanto mais longe, mais perto do azul do céu e sem contorno.
- **Carros de tráfego**: genéricos, sem marca, cores sóbrias para não competir com os caminhões.
- **UI**: fonte pixel, molduras finas cromadas, destaques em neon; texto mínimo 8 px de altura na base 480×270.
- **Ícones da garagem**: render frontal 32×32 da peça sozinha, fundo transparente, contorno.

## Cabine × carga (T-273)

- Cada cabine e cada carga têm a sua montagem e a sua cor (`cab_paint` × `paint`). Peça nova: decida se ela "pertence" à
  cabine (frente, teto da cabine, retrovisor, degraus, escada, escapamento do vão, buzina) ou à carga (o resto) e
  registre em `ProfileBuilds.CAB_SLOTS` se for da cabine.
- Folha de contato de pintura: mostre a cabine numa cor e a carga em outra (ex.: cabine azul `#1d3f8a`, carga vermelha
  `#c8202f`, como `bash tools/capture_t273.sh`); costura de cor no vão entre cabine e carga é esperada, nunca no meio
  da cabine (se aparecer, o corte `PaintSplit.cut_z` está errado para aquele modelo).

## Peças que o Marco tirou (T-272 etapa 3)

- Fora do jogo (não propor de novo sem ele pedir): para-choque cromado em degraus e asa dourada, ornamento frontal, frisos
  laterais, caixa lateral, ornamento lateral, mural de raios e "sol e ondas", ornamento do baú (torii), lanternas traseiras
  avulsas, para-barro desenhado, ornamento traseiro. Motivo dele: "não vejo sentido", "ninguém consegue ver", "horríveis".
- Grade frontal e frisos frontais NÃO vão juntos (um tira o outro). Luz nos bots agora vem de peças da loja (viseira, deque,
  contorno do baú), não da lataria de fábrica.

## Frente por família de cabine (T-272 etapa 4a)

- Grade tem de parecer peça original da cabine: japonesas (chata, JAC, curta, Canter) = painel entre os faróis; americana =
  radiador alto (barras verticais, topo em arco); planas HAYATE = grade LARGA e baixa no painel de fábrica, acima dos faróis.
  Nunca um painel estreito e alto numa cabine plana (imagem 5 do Marco).
- Extensão do para-choque e faróis auxiliares seguem o para-choque instalado; faróis só onde a frente do para-choque é lisa
  (para-choque que já tem lâmpadas/painéis de luz = sem faróis). Frisos só em chapa reta (americana não tem).

## Teto e laterais (T-272 etapa 4b)

- LED do contorno do baú tem de ler de longe: módulo de 6 cm de largura, lâmpada de 4 cm ou mais, sempre dentro da face
  (nunca passando da quina). Para-lama acompanha cada eixo e some embaixo do fundo da carga (como o de fábrica); com LED,
  pontos na face de fora; nunca um arco único cobrindo eixos diferentes.
- Deque nas planas HAYATE estica até o fim do teto (plataforma na cor da peça), sem teto vazio atrás dele (imagem 7).

## Menu principal (T-300)

- Identidade do menu: faixas pintadas (noren, placa de oficina, andon) com padrão japonês, rótulo em pt-BR/en + ícone
  dourado (T-309: o kanji dourado saiu); paleta azul-escuro, vinho, laca e dourado; nada de lista de botões com ícone
  sobre foto ("cara de IA").
- **Sem escrita japonesa na interface (T-309, decisão do Marco)**: o jogo não é japonês, o Japão é referência. Menus, HUD,
  loja, garagem, notas, legendas e títulos: só português e inglês (ornamento, ícone ou letra no lugar do kanji; nota =
  S/A/B/C; brasão = letra; título do duelo = DUELO/DUEL). Kanji/kana SÓ no mundo: placas da estrada, letreiros e neon,
  caminhões (andon, placa de matrícula, adesivos, murais), pátio 3D do menu. Exceção: o selo neon 爆走 do logo (identidade).
- A cena atrás é um lugar vivo (posto à noite com chuva) e cada item do menu tem um lugar nela; o caminhão é o do jogador
  de verdade. No celular: mesma composição com menos partículas e reflexo falso nas poças.

## Campanha e chefes (T-313)

- Chefe = identidade forte em 3 cores: o chefe 1 (Daigo Tanaka) é preto + vermelho + dourado (baú preto, peças em `preto_vermelho`, LED e
  neon vermelhos, mural/traseira "Dragão de Naniwa" com chamas). Letreiro japonês do chefe só no caminhão/arte (mundo).
- Retrato com 3 expressões (provocando / furioso / confiante): sem rosto animado, a expressão vem da pose da cabeça
  (queixo alto = provocando, cabeça baixa = furioso) e da LUZ (furioso = vermelha por baixo; confiante = dourada) + o
  movimento na caixa (inclina / treme com clarão vermelho / sobe e para). Piloto desenhado: só sobrancelha e boca mudam.
- Mapa: estilo nosso de relevo (terra verde→oliva→marrom, neve acima de 2,4 km, mar azul pela profundidade, água rasa
  clara, costa creme, granulado leve); placas azuis com borda branca como placa de rodovia, texto em romaji.

## Interface com personalidade (T-328)

- Regra: **cada tela é um objeto do mundo do caminhoneiro** (placa de aço rebitada, recibo de papel carimbado, painel de
  LED, letreiro neon, faixa laqueada com ouro), nunca cartão liso de aplicativo. Detalhes em `docs/DIRECAO_UI.md`.
- Um material por nível; 1 neon aceso por tela; 1 destaque quente (ouro OU neon) por grupo; ciano só em pontos.
- Brasões (kamon) próprios em SVG, redondos e sem letras, para identidade; ícones de linha só para utilidade.
- Toda entrada tem causa (cai, bate, imprime, acende) e é pulável; "Reduzir efeitos" tira quique, tremor e brilho.
- Garagem (T-333): placa de aço nos 2 painéis; dentro só vidro (cartões, LCD) ou papel (etiqueta de loja com clipe,
  ficha técnica impressa); "escolhido" = tecla afundada + letras douradas + lâmpada verde (nunca só cor); carimbo
  INSTALADA na etiqueta; neon só na ação principal da ficha (apagado quando não dá); amostras de laca para cores.
- Mercado de fretes (T-334): contrato = etiqueta de carga de papel com tachinhas na placa de aço (pictograma impresso,
  carimbo vermelho do tipo de carga, motivo em tinta vermelha quando não dá); escolhido = sai da fila + mais claro +
  lâmpada verde; a ficha completa é a folha com clipe girada 1,2°; um neon (ACEITAR) na folha.
- Diário (T-335): página pautada de caderno de bordo (lombada de laca com pesponto dourado, margem vermelha) na placa de
  aço; situação = carimbo (VENCIDO vermelho, ABERTO tinta escura) ou cadeado + Fama em tinta vermelha; ação que apaga
  algo (NOVA CARREIRA) = tecla vinho com tampa de segurança (`SafetyKey`), nunca neon.
- Opções (T-336): painel elétrico da cabine: abas em teclas numa placa de aço, grupos com plaquinha de latão sobre vidro,
  interruptor de metal para liga/desliga, barra de LED com - / + para volume, blocos de LED para nível, teclas para as
  outras escolhas; LED só como luz (o bloco é vidro escuro, só a lente acende); sem neon.

## Vagas de caminhão (T-493)

- Desenho da vaga: `game/scripts/ui/fleet_platform.gd` (`FleetPlatform`, plataforma de garagem vista de frente). Cartão e
  texto: `game/scripts/ui/garage_fleet.gd`. Cores **só de `KitPalette`**.
- **Bloqueada**: lona azul-marinho (`NAVY_LIGHT`, contorno `NIGHT`) sobre a plataforma, duas correntes de aço cruzadas e
  cadeado dourado. Vaga de gema: marca de gema ciano (`CYAN`) no canto esquerdo de cima. Vaga VIP: selo dourado com "VIP".
- **Livre**: plataforma vazia com listras de aro (`GOLD`, alternadas) e "+" em LED âmbar (`LED_AMBER`). Atenção: as listras
  são dourado, não amarelo vivo; se o Marco pedir amarelo, mude na paleta, não no desenho.
- **Trancada** (VIP acabou): miniatura do caminhão apagada (escurecida) com correntes e cadeado por cima.
- Estado nunca só por cor: sempre um texto embaixo do desenho (linha de estado do cartão).
- Desenho estático: nada pisca, então "Reduzir efeitos" não tem o que desligar.

## Prédio da Loja (T-494)

- Estabelecimento de rua japonês noturno, nosso: andar de cima laqueado (vinho quase preto) com frisos dourados, caixa
  de letreiro preta com neon rosa em volta e ciano embaixo, texto **LOJA** dourado com contorno vinho; vitrine de vidro
  com interior quente; lanternas vermelhas na beira do toldo (tema do Passe 1); gema ciano no telhado.
- Letreiros só de texto próprio (LOJA/SHOP, GEMAS · VIP · KITS · PASSE, VIP, EM BREVE/ABERTO); nunca marca real.
- Brilho: neon (GLOW) só em tubos, lâmpadas e gema; dourado com GLOW vira branco: frisos em `GOLD * 0.36` ou LIT.
