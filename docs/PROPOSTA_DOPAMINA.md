# Proposta: mais "dopamina" no Chrome Dynasty (T-306)

Para o Marco ler e decidir. Nada daqui foi implementado. Marque **SIM / NÃO / DEPOIS** em cada item e eu abro uma tarefa por vez.

**O que o jogo já tem e podemos reaproveitar:** Destaque e Fama; dinheiro (¥); 240 falas de voz de rivais com gatilhos na corrida; neon 爆走 e luzes; murais, traseiras e tetos (Pinturas e Wallpapers); retrato do chefe (Rival1); tela de resultado (`result_screen.gd`); Diário de direção com recordes; vibração no celular (`haptics.gd`); menu vivo com rádio do caminhão.

**O que NÃO encontrei no código** (busca por combo, sequência de dias, missão diária, álbum, modo foto): não existe hoje. Os itens abaixo são novos.

Custo: **P** = pequeno (1 sessão), **M** = médio, **G** = grande.

---

## A. Durante a corrida (o "pico" de prazer)

| # | Ideia | Por que funciona | Custo |
|---|-------|------------------|-------|
| A1 | **Combo de estilo**: ultrapassagem rente, sequência sem bater, drift e túnel somam um número dourado que sobe na tela; 爆走 pisca nos marcos (x5, x10...) | Feedback imediato e crescente; vontade de "não perder o combo" | M |
| A2 | **Rival reage**: o rival fala quando você o passa, quando você bate ou quando ele te passa de volta (as vozes já existem, falta ligar mais gatilhos) | Faz a corrida parecer viva e pessoal | P |
| A3 | **Pausa dramática**: câmera lenta curta e "freeze" de 0,2 s ao ultrapassar o chefe ou fazer uma ultrapassagem muito rente | Momento "uau" que dá vontade de repetir | P |
| A4 | **Vibração e som por acerto** (celular): vibração curta na ultrapassagem, longa na batida, pulso na buzina | Resposta física; já temos `haptics.gd` | P |

## B. Fim da corrida (a "cerimônia")

| # | Ideia | Por que funciona | Custo |
|---|-------|------------------|-------|
| B1 | **Contagem de ¥ e Fama subindo** com som de moedas e taiko, e números dourados | Recompensa que se vê e se ouve, em vez de só aparecer pronta | P |
| B2 | **Nota S / A / B / C em kanji** (ex.: 極 / 優 / 良 / 可) na placa laqueada do menu | Meta clara e vontade de melhorar a nota | P |
| B3 | **Carta do rival vencido**: a carinha dele, uma fala especial e a marca "derrotado" (começa pelo chefe, que já tem retrato) | Coleção e satisfação de "vencer alguém" | M |
| B4 | **Destaque novo**: se a corrida subiu o seu recorde ou o Destaque, a tela mostra "NOVO RECORDE" com brilho e fanfarra | Reforça o progresso | P |

## C. Garagem (colecionar e se mostrar)

| # | Ideia | Por que funciona | Custo |
|---|-------|------------------|-------|
| C1 | **Álbum de pinturas**: página com os murais (Pinturas 31 + Wallpapers) com barra de progresso por grupo (Animal, Demon, Dragon, Máscara, Praia, Anime); completar um grupo dá um prêmio (ex.: um neon exclusivo) | Colecionar é um motor forte; reaproveita dados que já existem | M |
| C2 | **Revelação de peça nova**: cortina, brilho e som ao comprar ou ganhar uma peça | Faz a compra parecer um evento | P |
| C3 | **Modo foto**: câmera livre no caminhão, moldura com o logo, salvar a imagem para mandar a amigos | Orgulho e divulgação do jogo | M |

## D. Voltar todo dia

| # | Ideia | Por que funciona | Custo |
|---|-------|------------------|-------|
| D1 | **Frete do dia**: uma missão curta (ex.: "ultrapasse 10 carros no túnel") com recompensa pequena | Motivo para abrir o jogo hoje | M |
| D2 | **Sequência de dias**: dias seguidos jogando dão bônus crescente | Hábito | P |
| D3 | **Baú de peça rara grátis**: aparece com a sequência ou com marcos; **nunca comprado com dinheiro real** | Surpresa sem o lado ruim de "caixa de sorte paga" | M |

## E. Social

| # | Ideia | Por que funciona | Custo |
|---|-------|------------------|-------|
| E1 | **Ranking de Destaque entre amigos** (servidor já guarda perfis) | Comparar com gente conhecida | M |
| E2 | **Vitrine no pátio multiplayer**: caminhões dos amigos expostos no pátio | Orgulho do que você montou | G |

---

## Minha recomendação (ordem sugerida)

1. **B1 + B2 + B4 juntos** (cerimônia do fim da corrida): custo pequeno, é onde o jogador mais olha.
2. **A1 + A2 + A3 + A4** (combo, rivais reagindo, pausa dramática, vibração): dá o pico durante a corrida.
3. **C1 + C2** (álbum de pinturas e revelação): dá um motivo para colecionar o que acabamos de colocar.
4. Depois: **B3** (carta do rival), **C3** (modo foto) e **D1/D2** (frete do dia e sequência).
5. **E1/E2** só quando houver amigos jogando, para ter sentido.

## Cuidados

- Sem compra com dinheiro real nem "caixa de sorte" paga. Só recompensa grátis por jogar.
- Combo, nota e missões **não mudam física, preços nem a rede** sozinhos; se algum item precisar do servidor (ranking, frete do dia), é protocolo novo e APK novo.
- Equilíbrio: recompensas novas de ¥ e Fama devem respeitar `docs/BALANCEAMENTO.md` (eu proponho os números e você aprova).
- Celular: efeitos de pausa dramática e partículas ficam leves na qualidade Média e Baixa.

## Como responder

Basta me dizer, por exemplo: "faz 1 e 2, deixa o resto para depois" ou "A1, A2, B1, B2, C1 sim; D3 não".
