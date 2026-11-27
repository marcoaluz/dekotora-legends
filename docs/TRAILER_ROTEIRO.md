# Roteiro do trailer (T-515, parte C) — APROVADO (Marco, 2026-11-27)

Decisões: música **A (`f12_daichi`)**; todas as músicas do jogo são do Marco (Suno, assinatura paga: `docs/LICENCAS.md`);
multiplayer simulado com a marca discreta "imagem ilustrativa" / "illustrative footage" no canto; caminhão herói do
clipe nas corridas; textos PT/EN como abaixo; letreiro "KAIDO GARAGE" do galpão **fica** ("aceito o nome"). Montagem:
`tools/cinema/trailer.py` (planos FULL/SHORT/VERTICAL no topo do arquivo). Na montagem a cena final (1:08–1:13) usa o giro
de 360° do caminhão herói na garagem com o neon aceso, no lugar da órbita do entardecer (que foi gravada com HUD).

Trailer de **75 s** em português e inglês (mesmas imagens, só os letreiros mudam). Feito só com gravações do jogo de
verdade (modo cinema, `tools/cinema/shots/`), 1080p60 H.264 (CRF 18, `+faststart`) e cópia 1440p.
Nada de preço, data de lançamento, carga preciosa, temporadas futuras ou recurso "em estudo" (`docs/ROADMAP_FUTURO.md`).

## Música (precisa da escolha do Marco)

Atualizado: o Marco declarou que todas as músicas do jogo são dele (Suno, assinatura paga). Escolhida a opção A.

| Opção | Faixa | Trecho | Por quê |
| --- | --- | --- | --- |
| **A (sugerida)** | `f12_daichi` (chefe final) | 0:00–0:08 (abertura calma, para o logo) + emenda em 2:05–3:12 (parte mais forte: −12 a −11 LUFS de 3:05 a 3:35) | cresce do começo ao fim, combina com "subir até o Oyabun" |
| B | `f05_miyuki_n1` | 1:30–2:45 (pico −14 LUFS em 1:35–1:40 e 3:15–3:45) | mais leve, entardecer na costa |
| C | `f11_renji` | 2:55–4:10 (fim forte −11 a −12 LUFS) | mais pesada, noite no viaduto |

Os cortes caem nas batidas da música escolhida (medidas na montagem); volume final −14 LUFS integrado, pico −1 dBTP;
o som do jogo (motor, buzina, batida, trovão) fica por baixo, cerca de 8 dB abaixo da música, subindo nos impactos.

## Tomada por tomada (tempos do trailer; a gravação de origem está entre colchetes)

| Tempo | Imagem | Texto na tela (PT / EN) | Som |
| --- | --- | --- | --- |
| 0:00–0:05 | Parada 24h à noite, câmera passeando, caminhão na vitrine [m01_menu_parada, sem a interface] | logo **CHROME DYNASTY** · TRUCK DEKOTORA (o logo do jogo) | abertura calma da música, chuva e neon do pátio |
| 0:05–0:08 | Letreiro sobre preto, lento | "As estradas de Kantō têm donos." / "Kantō's highways have kings." | 1ª batida forte |
| 0:08–0:14 | Corrida noturna na costa: câmera de trás, três faixas, rival ao lado, prazo no HUD [a01, 0–6 s, COM HUD] | "Três faixas. Um prazo." / "Three lanes. One deadline." | motor por baixo |
| 0:14–0:18 | Teleobjetiva de trás no trânsito; troca de faixa com seta [a01, 5–9 s] | — | |
| 0:18–0:22 | Chuva e raio no viaduto [a04, 3–7 s, sem HUD] | "Chuva, túnel, pedágio." / "Rain, tunnels, toll gates." | trovão |
| 0:22–0:24 | Entrada no túnel da montanha de dia, buzina [a02, 13–15 s] | — | buzina com eco do túnel |
| 0:24–0:29 | **Batida**: carro na frente, faíscas, fumaça, peça voando, segmento de dano amarelo/vermelho [a01, 14–19 s, câmera frontal baixa] | "Cada batida cobra o seu preço." / "Every crash has a price." | impacto alto (a música abaixa 0,3 s) |
| 0:29–0:41 | **Garagem em ritmo rápido**: cabine, carroceria, pintura, andon, viseira, para-choque, neon de chão, escapamentos, mural; a ficha (peso, proteção, Destaque) mexendo [g01, 0–22 s acelerado 2x, cortes na batida]; termina com o giro de 360° com o neon aceso [g01, 26–38 s] | "Monte o seu Dekotora." / "Build your Dekotora." | cliques da interface por baixo |
| 0:41–0:44 | Letreiro | "7 chefes. 12 fases." / "7 bosses. 12 stages." | |
| 0:44–0:53 | **Duelos**: guardião subindo atrás do caminhão, DUELO, placas com os nomes [a07 Daigo Tanaka, a08 Miyuki Kanzaki, a09 Daichi Shirogane, ~3 s cada] + 4 fotos dos caminhões dos chefes em sequência rápida [boss-truck-*.webp] | — (os nomes já estão nas placas do jogo) | tambor/raio da abertura do duelo |
| 0:53–0:59 | Largada do duelo e ultrapassagem no chefe [a09, depois da contagem] | — | |
| 0:59–1:04 | **4 caminhões na pista** [a10] | "Multiplayer entre celular e PC." / "Cross-play between phone and PC." | |
| 1:04–1:08 | Mercado de fretes / mapa da Campanha [m02 ou m03] | "Fretes por todo o Kantō." / "Freight runs across Kantō." | |
| 1:08–1:15 | Caminhão herói girando à noite (órbita) e corte para preto com o logo | **Chrome Dynasty - Truck Dekotora** · "Demo em desenvolvimento · Android e PC" / "Demo in development · Android & PC" | final da música |

Letreiros: Saira ExtraCondensed (título, ouro `#f5cc5a` com contorno escuro) e Barlow Semi Condensed (frase, texto
`#e9eef5`), no terço de baixo, 2 a 3 s cada, entram com corte seco (sem efeito "de IA"). Renderizados pelo Godot em PNG
transparente (o ffmpeg deste PC não tem `drawtext`).

## Versões e entregas (depois da aprovação)

- `trailer-pt.mp4` e `trailer-en.mp4` (1080p60, mesmo nome do site) + `trailer-pt-1440.mp4` / `trailer-en-1440.mp4`.
- `trailer-poster.webp` (1280x720, mesmo nome): quadro do caminhão herói com o logo.
- Curta de 15 s (logo → corrida → batida → giro na garagem → cartela final) e vertical 9:16 de 20 s (opcional; recorte
  do centro das gravações sem HUD, letreiros maiores).
- QC: folha de contato (1 quadro a cada 2 s), procura de quadro preto (`blackdetect`), texto cortado, FPS/depuração,
  áudio estourado (`ebur128`, pico), sincronia e duração.

## Perguntas para o Marco (aprovar antes de montar)

1. **Música**: A (`f12_daichi`), B (`f05_miyuki_n1`) ou C (`f11_renji`)? Ou confirmar a licença de outra faixa.
2. **Multiplayer**: a tomada de 4 caminhões é uma **simulação com bots** (gravar 2 janelas + servidor não cabe na
   memória do PC enquanto grava). Usar assim, pôr "imagem ilustrativa", ou tirar o letreiro de multiplayer?
3. **Textos** PT/EN acima: aprovar ou trocar.
4. **Letreiro "KAIDO GARAGE"** no fundo da garagem (nome antigo do jogo, gravado no modelo do galpão): aparece no giro de
  360°. Deixar, evitar o ângulo, ou trocar o letreiro no jogo (uma linha em `blender/scripts/build_garage_env.py` +
  gerar o galpão de novo)?
5. **Caminhão herói** (cara plana larga HAYATE, baú longo azul/branco, andon, viseira cromada, para-choque com neon,
  neon de chão, escapamentos, mural da fênix): é o caminhão do clipe da garagem e de todas as corridas do trailer. Aprovar?
