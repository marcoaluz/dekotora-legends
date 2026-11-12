# Glossário e tom dos textos (T-362, fase 4)

Vale para todo texto de interface em `game/data/i18n/` (pt-BR primeiro, inglês acompanha). Antes de escrever ou
mexer num texto, leia este arquivo. As **chaves nunca mudam**; só os valores.

## 1. Quem está falando

Um estradeiro no rádio PX: gente que vive de frete, fala pouco e direto, e não explica o que você já está vendo.
Não é um assistente, não é um locutor de TV e não é um manual.

| Faça | Não faça |
| --- | --- |
| Frase curta, verbo na frente: "Chegou em 1º." | Frase de manual: "Você chegou em 1º lugar e entregou a carga." |
| Dizer a consequência: "Carga atrasada não paga frete." | Explicar a regra inteira: "Sem entrega no prazo, o frete não é pago." |
| Fala de gente: "pra", "tá" (só em grito do HUD), "passa na garagem" | Gíria forçada em toda linha, palavrão, regionalismo que ninguém entende |
| Um ponto final seco | Exclamação em aviso de sistema; duas exclamações em qualquer lugar |
| Jargão de estrada onde cabe: frete, trecho, acostamento, embalo, pedir passagem, na escuta, câmbio | Inglês genérico de jogo: multiplayer, combo, settings, game over |
| Número e unidade: "+118 de Fama", "até 40%" | "Incrível!", "Parabéns!", "Prepare-se para...", "Vamos lá!", "Tente novamente!" |

Regras fixas:
- **Sem emoji e sem símbolo que a fonte não tem** (✔ ✕ → ← ▶ ☀). Seta entre cidades vira "a": "Chigasaki a Atami".
- **Exclamação só em fala de personagem e no grito da largada** ("PÉ NA TÁBUA!"). Aviso do HUD termina seco.
- **Japonês só no mundo do jogo** (placas, letreiros, caminhões). Na interface, nunca (regra T-309). Linha nova de
  japonês não se inventa: vai para `docs/REVISAO_JAPONES.md`.
- **Não citar pasta, arquivo ou nome de quem faz o jogo** em texto que o jogador lê.
- Acento sempre certo; CAIXA ALTA só em botão, título e aviso do HUD.
- Texto de botão cabe no botão: confira no print (pior caso: celular 20:9 e inglês).

## 2. Termos fixos (sempre a mesma palavra)

| Termo | Uso | Não usar |
| --- | --- | --- |
| **Fama** (maiúscula) | reputação do motorista; abre trechos e peças | fama, reputação, XP |
| **Destaque** (maiúscula) | quanto o caminhão chama atenção (soma das peças) | brilho, estilo, pontos |
| **frete** | o trabalho e o dinheiro dele | missão, contrato (só "contratos" como contagem no quadro), prêmio |
| **trecho** | uma pista (Trecho 1, 2, 3) | fase, nível, pista (pista = o asfalto) |
| **etapa** | um passo da Campanha | fase, missão |
| **chefe** / **rival** | o dono da região / o adversário do trecho | boss, oponente, inimigo |
| **prazo** | tempo para entregar | tempo limite, timer |
| **viagem** | o tempo correndo desde a largada | tempo de percurso |
| **carga** | o que vai no caminhão; estraga com batida | mercadoria, load |
| **seta** | o pisca da troca de faixa (1 toque liga, outro troca) | pisca, indicador |
| **faixa** | cada uma das 3 pistas de rolamento | pista, lane |
| **embalo** | sequência de manobras boas sem bater (antes "combo") | combo, streak (em pt) |
| **pedir passagem** | o botão/tecla que faz os carros abrirem (nome interno: Passing) | Passing, farol alto |
| **vácuo** | andar colado atrás de outro para ganhar velocidade | draft, slipstream |
| **garagem** / **REPARO** / **DECORAÇÃO** / **MECÂNICA** / **MODELO** | telas e abas | oficina (é do mundo), loja |
| **baú / graneleira / tanque / caçamba** | tipos de carga | carroceria tipo A |
| **cabine** | a frente do caminhão; também a câmera de dentro | cockpit, boleia (boleia só em fala) |
| **OPÇÕES** | a tela de ajustes (menu e pausa) | configurações, settings |
| **ONLINE** | corrida com outros jogadores | multiplayer |
| **comboio** | sala online de 3–4 caminhões | party, grupo |
| **Diário de direção** | recordes por trecho | estatísticas, perfil |
| **controles na tela** / **pedais** | os botões de toque | botões virtuais, touch |

Inglês: Fame, Style, freight, stretch, stage, boss / rival, deadline, trip, cargo, signal, lane, streak,
ask to pass, draft, garage, cab, OPTIONS, ONLINE, convoy, Driving diary, on-screen controls / pedals.

## 3. Bom × ruim (casos reais desta rodada)

| Chave | Antes | Depois | Por quê |
| --- | --- | --- | --- |
| `race.paused` | JOGO EM PAUSA | NO ACOSTAMENTO | diz a mesma coisa com a voz do jogo |
| `race.resume` | CONTINUAR | VOLTAR PRA PISTA | idem; "continuar" serve para qualquer aplicativo |
| `hud.go` | LARGOU! | PÉ NA TÁBUA! | o único grito que fica com exclamação |
| `hud.timeout` | TEMPO ESGOTADO! | ESTOUROU O PRAZO | termo fixo "prazo", sem exclamação |
| `hud.curve_warn` | CURVA! ALIVIE | CURVA. ALIVIA O PÉ | ordem de quem está do lado, não de placa |
| `hud.combo_very` | RENTÍSSIMO! | TIRANDO TINTA | imagem de estrada no lugar do superlativo |
| `hud.combo_break` | COMBO PERDIDO | PERDEU O EMBALO | termo fixo "embalo" |
| `hud.clock.run` / `.left` | TEMPO DE PERCURSO / TEMPO RESTANTE | VIAGEM / PRAZO | termos fixos, e o painel ficou mais estreito |
| `result.why_win` | Você chegou em 1º e entregou a carga com 0:56 de folga no prazo. | Chegou em 1º. Carga entregue com 0:56 de folga. | curto, sem "você" duas vezes |
| `result.why_no_fame` | Sem vitória não há Fama. Tente de novo pelo mercado de fretes. | Sem vitória, sem Fama. O Mercado tem outro frete. | sem "tente de novo" |
| `result.no_pay_timeout` | Fora do prazo, o frete não é pago. | Carga atrasada não paga frete. | voz ativa |
| `menu.multiplayer` | MULTIPLAYER | ONLINE | sem inglês genérico |
| `menu.new_career_warn` | O perfil atual (dinheiro, peças, fama e recordes) será apagado. Não dá para desfazer. | Apaga dinheiro, peças, Fama e recordes. Não tem volta. | seco |
| `lobby.failed` | Não foi possível conectar. | Sem sinal do servidor. | rádio PX |
| `lobby.is_ready` | PRONTO ✔ | PRONTO | símbolo que a fonte não tem |
| `market.last` | Último frete: A → B · pago X | Último frete: A a B · pago X | idem (seta) |
| `garage.paint_group.empty` | Nenhuma pintura neste grupo ainda (o Marco coloca os wallpapers em docs/…). | Nenhuma pintura neste grupo ainda. | não citar pasta nem pessoa |

## 4. O que NÃO foi mexido (de propósito)

- **Falas dos rivais e dos chefes** (`camp.*`, `rival.*.taunt`, `intro.player_line.*`) e as legendas das vozes: já têm
  voz própria de cada personagem; exclamação ali é do personagem.
- **Nomes de peça, cor, cabine, carga e trecho** (`part.*`, `body.*`, `cab.*`, `paint.*`, `route.*`): são nomes, não frases.
- **Telas de ferramenta** (Modo Criador, câmera livre, medidor de desempenho): não são do jogador final.
- **Nome do jogo** e tudo de economia (valores, "VENDER (50%)"): fora do escopo da rodada.

## 5. Como conferir

- `godot --headless --path game -s res://tests/run_tests.gd -- --only=test_i18n` (chave usada sem texto, chave só num
  idioma, `%d/%s` diferente entre idiomas, kanji na interface).
- `-- --only=test_text_tone_t362`: palavras proibidas, exclamação dupla, símbolo sem desenho na fonte, e os termos
  fixos acima nas chaves que mudaram.
- Prints nos dois idiomas: `bash tools/capture_melhoria.sh fase4` (pt) e as telas com `--lang=en`.
