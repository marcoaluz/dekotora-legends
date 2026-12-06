# Balanceamento — valores iniciais

Tudo aqui é **ponto de partida para testar**, não verdade. Ajuste depois de jogar.
Quando um valor mudar, atualize este arquivo e o `.tres` correspondente em `game/data/`.

## Caminhão base

| Atributo | Valor |
| --- | --- |
| Massa vazia (com baú) | 8.000 kg |
| Carga padrão | 4.000 kg |
| Velocidade máxima de referência | 140 km/h (38,9 m/s) |
| Marchas (automático) | 6 |
| Largura na pista | 0,35 (em unidades de `x`, onde a pista vai de −1 a +1) |

## Fórmulas

```
massa_total     = massa_base + carga + Σ peso_das_peças
aceleração      = (torque(rpm) × relação_marcha × eficiência_motor_dano) / massa_total − arrasto(speed)
aderência_curva = aderência_pneu × (massa_ref / massa_total)^0.3
empurrão        = impulso × massa_outro / (massa_proprio + massa_outro)
dano_impacto    = k_dano × |Δvelocidade| × massa_outro / 1000
reparo          = preço_peça × (1 − durabilidade_atual / durabilidade_max) × 0.5
Fama_corrida    = Σ fama_peças_inteiras × fator_posição + bônus_ultrapassagens
```

Valores de partida: `k_dano = 4`, `fator_posição = 1.0 / 0.8 / 0.6 / 0.5` (1º a 4º).

## Distribuição do dano

1. Impacto acerta uma **zona** (frente, traseira, esquerda, direita).
2. Peças da zona absorvem até zerar a durabilidade (da mais externa para a mais interna).
3. Sobra de dano: 50% vai para o **sistema** da zona (frente → motor, laterais → direção, traseira → carga),
   50% para a **carga**.
4. Motor danificado: potência × (0,5 + 0,5 × saúde_motor). Direção danificada: puxa `0,1 × (1 − saúde)` para um lado.

## Peças decorativas (MVP)

| ID | Slot | Zona | Peso (kg) | Durab. | Fama | Preço (¥) |
| --- | --- | --- | --- | --- | --- | --- |
| `fb_basic` | Para-choque frontal | Frente | 120 | 80 | 5 | 8.000 |
| `fb_chrome_steps` | Para-choque frontal | Frente | 420 | 220 | 25 | 45.000 |
| `fb_gold_wing` | Para-choque frontal | Frente | 560 | 300 | 40 | 90.000 |
| `visor_basic` | Viseira | Frente | 40 | 40 | 5 | 5.000 |
| `visor_gold_lights` | Viseira | Frente | 110 | 70 | 20 | 30.000 |
| `roof_lights_row` | Luzes de teto | Teto | 30 | 20 | 15 | 12.000 |
| `roof_lights_crown` | Luzes de teto | Teto | 70 | 30 | 30 | 35.000 |
| `skirt_chrome` | Saias laterais | Esq./Dir. | 300 | 200 | 15 | 40.000 |
| `skirt_light_bar` | Saias laterais | Esq./Dir. | 180 | 90 | 25 | 38.000 |
| `andon_kanji` | Andon traseiro | Traseira | 60 | 30 | 15 | 15.000 |
| `andon_big_panel` | Andon traseiro | Traseira | 140 | 50 | 30 | 42.000 |
| `rb_basic` | Para-choque traseiro | Traseira | 100 | 80 | 3 | 6.000 |
| `rb_chrome` | Para-choque traseiro | Traseira | 260 | 180 | 12 | 28.000 |
| `mural_waves` | Mural | Laterais | 0 | — | 20 | 20.000 |
| `mural_lightning` | Mural | Laterais | 0 | — | 25 | 25.000 |
| `hub_chrome` | Calotas | Rodas | 40 | 60 | 8 | 10.000 |

Murais não têm durabilidade: cada batida lateral **risca** (−10% de Fama do mural até repintar, custo 30% do preço).

## Motor, turbo e escape

| ID | Tipo | Peso (kg) | Torque máx (N·m) | RPM corte | Preço (¥) |
| --- | --- | --- | --- | --- | --- |
| `eng_i6_std` | 6 cilindros padrão | 0 (incluso) | 1.400 | 2.400 | — |
| `eng_i6_tuned` | 6 cilindros preparado | +80 | 1.750 | 2.600 | 60.000 |
| `eng_v8` | V8 | +300 | 2.200 | 2.500 | 150.000 |

| ID | Turbo | Ganho de torque em alta | Atraso (s) | Preço (¥) |
| --- | --- | --- | --- | --- |
| `turbo_none` | Sem | 0% | — | — |
| `turbo_single` | Simples | +18% acima de 1.500 rpm | 0,8 | 40.000 |
| `turbo_twin` | Duplo | +30% acima de 1.300 rpm | 1,1 | 85.000 |

| ID | Escape | Efeito | Preço (¥) |
| --- | --- | --- | --- |
| `exh_std` | Padrão | — | — |
| `exh_straight` | Direto esportivo (som `exh_rasp`, rouco) | +3% torque, +10 Fama | 18.000 |
| `exh_stack` | Chaminés verticais (som `exh_stack`, grave) — **proposta T-173** | +2% torque, +16 Fama | 28.000 |
| `exh_chrome_cut` | Cromado cortado (som `exh_pop`, estalos) — **proposta T-173** | +2,5% torque, +12 Fama | 22.000 |

> T-173: os dois escapes novos são **propostas** (o Marco pediu 3 escapes com som próprio; os números ficam entre o
> padrão e o direto para nenhum virar a escolha óbvia: o direto continua o mais forte, as chaminés dão mais destaque).
> Buzinas: escolha **grátis** na aba MECÂNICA (só som). Rivais offline: motor/turbo/escape/buzina sorteados **só no som**
> (a simulação deles não muda).

| ID | Outro | Efeito | Preço (¥) |
| --- | --- | --- | --- |
| `jake_brake` | Freio-motor | +35% de frenagem ao soltar o acelerador acima de 1.500 rpm | 25.000 |
| `tires_sport` | Pneus esportivos | +12% aderência, +10% desgaste | 30.000 |

## Economia

| Item | Valor inicial |
| --- | --- |
| Dinheiro inicial | 50.000 ¥ |
| Frete Kanto trecho 1 / 2 / 3 | 30.000 / 45.000 / 67.500 ¥ (T-354: +50%, trechos 1,6–2,6× mais longos; antes 20.000 / 30.000 / 45.000) |
| Corrida rápida (com ou sem trecho) | Frete fixo 25.000 ¥, sem prazo, sem recorde (T-354) |
| Bônus de posição | 1º +50%, 2º +20%, 3º +5%, 4º 0% |
| Corrida com amigos (Dano Real) | Frete fixo 25.000 ¥ × integridade da carga + bônus |

## Builds de referência (para testar o equilíbrio)

| Build | Peças | Esperado |
| --- | --- | --- |
| **Tanque** | `fb_gold_wing`, `skirt_chrome`, `rb_chrome`, `eng_v8` | Ganha nas batidas, perde na reta inicial |
| **Leve** | `roof_lights_crown`, `mural_lightning`, `turbo_twin`, `visor_gold_lights` | Mais rápido e mais Fama, quebra fácil |
| **Equilibrado** | `fb_chrome_steps`, `skirt_light_bar`, `andon_kanji`, `turbo_single` | Bom em tudo, ótimo em nada |

Meta: nenhum dos três vence mais de ~60% das corridas contra os outros dois.


## Notas da implementação (P44, 2026-10-16)

- Motor: 6 marchas, relações 6.4 / 4.1 / 2.75 / 1.9 / 1.35 / 1.0, diferencial 3.3, pneu 0,52 m. Curva de torque
  normalizada (700 rpm 55%, pico 100% em 1.600 rpm, 62% em 2.500 rpm). Aderência máx. na arrancada: 32 kN.
- Medido nos testes (0–100 km/h, caminhão 12 t + peças): padrão **22 s**, 6 cil. preparado + turbo simples + escape direto **16 s**,
  V8 + turbo duplo + escape direto **14 s**. Ajustar jogando (constantes em `game/scripts/sim/engine_model.gd`).
- Turbo: enche com o acelerador acima da rotação mínima, em `lag_s` segundos; esvazia em ~0,6 s; "pssh" (blow-off)
  ao soltar com boost > 60%.
- Freio-motor padrão: 4.500 N × (rpm/corte) com o acelerador solto acima de 1.500 rpm; `jake_brake` multiplica por 1,35.
- Suposições novas (não estavam no GDD): 1 Fama = 50 ¥ de bônus; ultrapassagem = 2 Fama; vácuo = +20% tração e +2 m/s;
  Passing enche 4%/s acima de 70% da velocidade máxima e gasta 35%/s; Fama mínima para liberar peças: <15k ¥ livre,
  <30k = 20, <50k = 60, acima = 120.

## Prazo de entrega e vitória (ATB-1, T-101)

- Prazo = comprimento do trecho ÷ 27 m/s (≈ 97 km/h) × 1,2, arredondado. Um trecho pode fixar `deadline_s` no `.tres`: Litoral 248 s, Viaduto 303 s, Montanha 228 s (T-354: trechos de 6.250 / 7.150 / 4.400 m; bots DIFÍCEIS ~3:55 / 4:52 / 3:27); o contrato do Mercado leva o prazo em `deadline_s`. O contrato antigo usa o maior entre o prazo guardado e o do trecho (`Contracts.deadline_of`).
- Vitória = chegar em 1º **e** dentro do prazo. Chegar depois do rival = derrota; prazo esgotado = derrota ("tempo esgotado").
- Derrota paga **0 ¥** e **0 Fama** (suposição a revisar: ver QUADRO T-101). O dano às peças continua, e o contrato volta a ficar disponível.
- Curvas (controle por faixas): velocidade segura `sqrt(0,5 × aderência ÷ (|curva| × 7,9e-4))` (curva 1,0 = 90 km/h; curva 0,6 = 117 km/h). Acima dela, ver "Curvas: segue a faixa (T-132)".

## Curvas: segue a faixa (T-132)

Constantes em `game/scripts/sim/curve_grip.gd` (razão r = velocidade ÷ velocidade segura; vale para jogador, bots, servidor e predição).

| r | O que acontece |
| --- | --- |
| ≤ 1,0 | nada: segue a faixa |
| 1,0 a 1,3 | pneu raspa: perde `8 × (r² − 1)` m/s² (r 1,1 = 1,7 m/s²; r 1,3 = 5,5 m/s²), pneu canta (`skid` 0→1), desliza até **0,5 m** para fora |
| > 1,3 | escapa: o controle de faixa perde a força, a curva joga para fora `0,6 + 4 × (r − 1,3)` faixas-x/s (1 x = 7,2 m) e o pneu deslizando freia só 1,5 m/s²; volta para a faixa quando r cai abaixo de 1,3 |

- Aviso no HUD ("CURVA! ALIVIE") quando a curva dos próximos ~2 s pede r > 1,12 (cheio em 1,3) + vibração curta; "DERRAPANDO!" + vibração ao escapar.
- Giro do corpo: só na troca de faixa, até **3°** (`TruckSim.MAX_BODY_YAW`), pivô no eixo traseiro (20% do comprimento a partir da traseira).
- Medido acelerando sem tocar (desvio máximo / tempo da rota): litoral 0,19 m / 95,6 s · viaduto 0,36 m / 102,7 s · montanha 0,25 m / 120,0 s (antes: 2,8 m / 94,1 s · 9,9 m / 95,5 s · 7,9 m / 110,1 s; o "antes" era mais rápido porque não havia atrito na curva). Bot difícil: 96,9 / 105,8 / 122,9 s (antes 96,6 / 104,7 / 121,7 s); prazos de 133 / 130 / 150 s continuam folgados.
- Com V8 + turbo duplo + escape direto (ou 16 t de carga), acelerando sem soltar o caminhão chega a +47% (+35%) na curva 1,0 do viaduto depois da subida e **escapa** (desvio 9 m): é a regra dos +30%; o aviso vem ~2 s antes. Ajustar jogando.

## Perda de carga proporcional e tipos de carga (ATB-1, T-102)

- `pagamento = frete × (1 − perda) + bônus de posição + bônus de Fama`, com `perda = 0,4 × (1 − integridade da carga)` (0 a 40%).
- `integridade = saúde do sistema "carga" (sobra do dano das peças) − penalidade de contato ÷ 0,4`. **O dano das peças e do motor continua igual**; a perda de carga soma.
- Penalidade de contato: encostar em outro caminhão ou carro = 0,4% do prêmio × fragilidade; batida = 0,4% × variação de velocidade (m/s) × fragilidade; teto 40%.
- Tipo de carga (`CargoDef.trait_kind`): **frágil** (cerâmica 2,2 · eletrônicos 1,8: perde mais por batida), **pesada** (aço, madeira: tração × 0,9, além da massa), **perecível** (alimentos: prazo × 0,8), normal (peças industriais).
- O Mercado de fretes mostra o tipo e o prazo; na contagem regressiva a corrida mostra o aviso da carga.

## Rival de verdade (ATB-1, T-103)

- Sem "borracha": a velocidade desejada do bot nunca depende de quem está na frente ou atrás (só de curva, trânsito e duelo). Teto = 72% / 86% / 97% da velocidade máxima (fácil / normal / difícil).
- Trava no trânsito: preso atrás de um carro lento, espera 0,8 / 1,0 / 1,6 s (fácil / normal / difícil) antes de tentar sair; o difícil enxerga menos longe (7 m + 1,3 × velocidade) — rápido na reta, mas perde tempo no tráfego.
- Duelo (rival da rota e bots normal/difícil): ao ficar a menos de 16 m do jogador abre um duelo de 5–9 s (chance por segundo 30% / 50% / 90%): emparelha a velocidade, anda na faixa vizinha e, a cada 1,6–3,2 s, mira a faixa do jogador por 1,4 s (o empurrão é a batida lateral normal). Espelha a seta do jogador: depois de 0,7 / 0,35 / 0,15 s vai para a faixa que ele quer, fechando-a.
- Bots cancelam uma troca de faixa se aparecer alguém ao lado, exceto quando estão fechando o jogador de propósito.

## Nota de destaque (ATB-2, T-107)

- **Destaque** = Fama das peças instaladas e inteiras (inclui murais, calotas, andon; mural riscado perde proporcionalmente) + escape + pintura + adesivos. `GameState.destaque()`; o antigo `total_fame_rating()` é o mesmo número.
- Pintura: branco de fábrica 0 · grafite 3 · vermelho 6 · azul 6 · rosa 9 · jade 9 · dourado 14 (vermelho/azul exigem 10 de Fama; rosa/jade 30; dourado 60). Cor fora da lista = 4.
- Adesivo: +6 cada, no máximo 4 (lateral esq., lateral dir., traseira, cabine). Tamanho e cor não mudam a nota.
- Na corrida o destaque entra na Fama ganha (peça quebrada perde os pontos dela; pintura e adesivos ficam). O resultado mostra "Destaque do caminhão"; a loja mostra o total no topo e o efeito de cada compra (`Destaque +N`).

## Luzes com padrões de pisca (ATB-2, T-109)

- As luzinhas de marcação do modelo e das peças (âmbar, amarelo, rosa, ciano) usam um material de shader (`LightPatterns`): **fixas**, **sequencial** (onda correndo pelo comprimento), **alternado** (dois grupos trocando) e **respirando**. Lanterna vermelha e farol branco ficam fixos. Escolha na garagem: **T-340 = na ficha de cada peça com luz** ("Modo das luzes", grátis, estilo `pattern` da peça; a seção Decoração > Luzes saiu); `profile.light_pattern` ficou só como padrão do caminhão (luzes do modelo e peças sem modo próprio); os rivais usam um padrão cada. No neon de chão a mancha no asfalto segue o modo da peça (a onda do sequencial corre no chão junto com o tubo).
- Acendem à noite e no fim de tarde (`tod.headlights`) e dentro dos túneis (`Tunnel3D.amount`); de dia ficam fracas (12%); a prévia de dia da garagem mostra 40%.
- **Custo medido** (modo médio, rota 1, 75 FPS): 404–409 chamadas de desenho e ~255 mil triângulos, contra 410 e ~257 mil antes. Nenhum custo extra (um material por cor, sem luz real nem script por lâmpada).

## Adesivos, pintura e calotas (ATB-2, T-110)

- **Adesivos** (`DecalCatalog`, `DecalPlacer`): PNG branco/transparente pintado pela cor escolhida; 4 lugares (lateral esq., lateral dir., traseira, cabine = as duas portas); posição X/Y, tamanho e cor ajustáveis na garagem (Decoração > Adesivos). +6 destaque cada. O renderizador Compatibility (celular) não tem o nó Decal, então cada adesivo é um quad colado na superfície (no máx. 5 quads, uma superfície cada).
- 6 provisórios em `game/assets/decals/` (kanji 爆走, kanji 魂, ondas, raio, estrela, sol; gerados por `python tools/gen_decals.py`). Arte própria: coloque o PNG em `game/assets/decals/` ou em `user://decals/` (guia em `LEIA-ME.md` na pasta).
- **Calotas** (aba Decoração, slot Calotas): cromadas 8 (já existia), aço com luz ciano 10, cromadas com luz rosa 12 (Fama 10), douradas 16 (Fama 30).
- Os adesivos e as luzes valem só no aparelho do jogador; no multiplayer os outros jogadores ainda não os veem (falta mandar `decals` no descritor da rede). T-340: o modo das luzes de cada peça já vai no descritor (protocolo 32).

## Rivais que recusam (ATB-2, T-111)

| Rival | Trecho | Fama mínima | Destaque mínimo |
| --- | --- | --- | --- |
| Trovão Rosa (provisório) | kanto_1 | 0 | 0 |
| Dragão de Aço (provisório) | kanto_2 | 20 | 40 |
| Imperador da Estrada (chefe) | kanto_3 | 60 | 140 |
| (montanha, sem trecho ainda) | — | 40 | 90 |

- `GameState.rival_refusal(route_id)`; recusa = contrato do trecho bloqueado ("RIVAL RECUSA") no Mercado de fretes, que mostra a fala curta do rival e o que falta (Fama e destaque). O botão Continuar do menu abre o Mercado quando o próximo rival recusa.
- Valores são propostas; ajustar jogando. Falas em `game/data/i18n/pt-BR.json` (`rival.<id>.refuse`).

## Largada e chegada com clima (ATB-2, T-112)

- **Largada:** 1,6 s antes do "larga" a câmera corta para o lado (15 m, 5 m de altura, lado com menos caminhões) e fica até 0,3 s depois; banner "LARGOU!" (1,3 s). **Chegada:** corte lateral de 1,9 s, banner "CHEGADA! nº LUGAR", e a tela de resultado só aparece 2,6 s depois (1,8 s no tempo esgotado); o caminhão passa da linha freando sozinho e o resultado é fixado no instante da chegada (o que acontece depois não conta).
- **Clarão na saída do túnel:** tela clareia (mais forte de dia, 80%; à noite, 40%) e some em 0,75 s (`Tunnel3D.exited`, `RaceCinema`).

## Ajuste pós-ATB-1 (T-113): faixas e peso

- **Faixas do asfalto = faixas da simulação:** 3 faixas de 3,6 m (centros em x = −0,5 · 0 · +0,5) e acostamento de 1,8 m de cada lado (x = ±0,875, lento: passou de |x| 0,8 já conta como fora). Antes o asfalto tinha 4 faixas e a linha do meio passava por baixo do caminhão. O caminhão (2,5 m) fica folgado dentro da faixa.
- **Mais pesado:** troca de faixa ~1 s (era 0,7), inércia lateral maior (`STEER_RESPONSE` 3,2), velocidade lateral máxima 0,95 x/s, inclinação da cabine maior (~6°). Carga e peças pesadas já aumentam a inércia pela aderência (`grip`).

## Modelo do caminhão: Canter (T-125)

Cada modelo tem um `BodyDef` (`game/data/bodies/<id>.tres`), lido por `TruckConfig.apply` (campo `body` do descritor,
que vai para o servidor no multiplayer).

| Modelo | Massa vazia | Carga sem contrato | Capacidade | Na pista (hitbox) | Agilidade | Torque |
| --- | --- | --- | --- | --- | --- | --- |
| Baú leve / médio / longo | 8.000 kg | 4.000 kg | 6 / 12 / 16 t | 12 m (`Collision.LEN`) | 1,0 | ×1,0 |
| **Canter** | 3.500 kg | 2.000 kg | **4 t** | **7 m** | 1,1 | ×0,55 (motor menor) |

- Medido (testes, para-choques básicos): 0–100 km/h **19,3 s** (padrão 22,6 s); troca de faixa ~0,7 s (padrão ~1,0 s);
  curva 1,0 segura a **101 km/h** (padrão 90): a aderência sobe com a massa menor (`grip`).
- Pontos fracos: só pega fretes de até 4 t (paga menos), é empurrado mais longe nas batidas laterais (o empurrão é
  proporcional à massa do OUTRO) e o motor rende 55% do torque (com V8 + turbo continua abaixo do caminhão grande no topo).
- Hitbox de 7 m: passa por brechas no trânsito e não encosta em quem está a 8 m. O vácuo conta a partir do nariz (z + 7 m).
- Os bots continuam com 12 m. O trânsito enxerga o comprimento real de cada caminhão (`TruckSim.length`, T-124). Ajustar jogando.

## Tipos de veículo do trânsito (T-124)

Proposta para testar (`TrafficSim.KIND_*`). O tipo de cada veículo é fixo pelo índice (servidor e clientes concordam sem rede).

| Tipo | Quantos | Comprimento | Largura | Velocidade | Massa | Modelos |
| --- | --- | --- | --- | --- | --- | --- |
| Carro | o resto | 4,5 m | 1,9 m | 15–26 m/s (54–94 km/h) | 1.500 kg | hatch, sedã, van, kei, van01, Ascona, Falcon, SUV |
| **Ônibus** | 1 a cada 11 (o 6º, o 17º): 1 no leve/normal, 2 no pesado | **13,3 m** | 2,5 m | **13–17 m/s** (47–61 km/h) | **12.000 kg** | ônibus Jetset |
| **Esportivo** | 1 a cada 9 (o 5º, o 14º): 1 no leve, 2 no normal/pesado | 4,5 m | 2,0 m | **29–34 m/s** (104–122 km/h) | 1.400 kg | Fumi SC |

- **Fila e ultrapassagem:** quem alcança um mais lento (carro, ônibus ou caminhão) na mesma linha tenta a faixa da esquerda,
  depois a da direita (livre = 20,5 m entre carrocerias e nenhum caminhão ao lado); sem faixa livre, freia (7 m/s²) e segue
  atrás com 8 m de folga. Volta à velocidade de cruzeiro a 3 m/s². Antes os carros atravessavam uns aos outros.
- **Batida:** o empurrão e o dano usam a massa do tipo: bater na traseira do ônibus segura mais o caminhão e dói mais
  (`DamageModel.impact_damage(dv, 12000)`). O hitbox usa o comprimento e a largura do tipo.
- O esportivo é mais rápido que todo o trânsito, mas mais lento que o caminhão no limite (38,9 m/s): ele passa o jogador
  que estiver devagar e é alcançado por quem estiver no talo.

## Eventos de pista (T-139)

Código: `sim/track_events.gd` (dados, geometria, sorteio), `sim/event_contact.gd` (física), `BotDriver._closure`, `TrafficSim._avoid_closure`.

| Item | Valor |
| --- | --- |
| Afunilamento (área fechada cresce suave) | acidente 45 m · obras 60 m · estreitamento 120 m (+ 80 m reabrindo) |
| Fechamento total mínimo depois do afunilamento | acidente 50 m · obras 60 m · estreitamento 120 m |
| Aviso (HUD e placas) | 400 m antes (placas a 400 m e 200 m; limite 60 a 90 m antes e logo depois do início da obra) |
| Cone | a cada 5 m dentro do afunilamento: −0,7 m/s e toque na carga (0,4% do prêmio × fragilidade) |
| Veículo parado / barreira | batida de frente com massa 1.500 kg (`DamageModel`), cai para 6 m/s, 1 batida a cada 1,5 s; a 108 km/h ≈ 30% do prêmio + ~100 de dano na frente |
| Encostar só na beirada estando na faixa aberta | sobreposição < 0,12 x (0,86 m): raspa e volta para a faixa (toque na carga a cada 0,8 s), sem batida |
| Fim de faixa (estreitamento) | parede: empurra 2 x/s para dentro, −3 m/s², toque na carga a cada 0,8 s; quem ainda está na faixa que acaba é obrigado a entrar na vizinha |
| Troca de faixa recusada | se a faixa de destino fecha entre a traseira e o nariz + máx(40 m, 2 s × velocidade) |
| Obras: limite | 60 km/h ao lado do fechamento total; acima de 65 km/h, a cada 0,5 s `cargo_hit(excesso m/s × 0,25)`: a 100 km/h numa obra de 110 m ≈ 8% do prêmio |
| Sorteio | fixos da rota + 1 vaga com 45% (`RouteDef.random_events`, `random_chance`); tipo e faixas sorteados (2 faixas: 25%); fora dos 650 m iniciais, dos 350 m finais, de túneis (±60 m) e de curvas ≥ 1,25; 200 m livres entre um evento e o aviso do próximo |
| Folga no prazo | acidente 1 faixa +3 s · obras +7 s · estreitamento +3 s · qualquer fechamento de 2 faixas +8 s |
| Bots | enxergam a faixa fechada a 260 m e vão para a aberta (uma faixa de cada vez, sem bater de lado); ultrapassagem só se a faixa estiver aberta por 120 m; a 110 m saem mesmo atrás de um lento; sem saída, freiam (3,5 m/s²) e esperam; obras: freiam (1,8 m/s² planejados) para 0,9 / 0,95 / 1,0 × 60 km/h (fácil/normal/difícil) |
| Trânsito | sai da faixa fechada a 220 m; sem vaga, para 6 m antes e espera; nas obras desacelera para 60 km/h |

Custo medido em tempo (`godot --headless --path game -s res://tools_dev/measure_event_times.gd`, média dos 2 bots difíceis em
5 sementes de trânsito, evento no z do evento fixo da rota; perda em relação à corrida sem eventos):

| Evento | Litoral | Viaduto | Montanha |
| --- | --- | --- | --- |
| acidente, faixa da direita | +2,4 s | +1,4 s | +0,0 s |
| acidente, meio + direita | +8,4 s | +7,9 s | +4,8 s |
| obras, faixa da direita (com o limite) | +7,3 s | +9,0 s | +5,1 s |
| obras, faixa da esquerda (com o limite) | +5,7 s | +8,1 s | +6,0 s |
| estreitamento, a da direita acaba | +2,8 s | +4,4 s | +0,6 s |

Uma corrida isolada varia muito mais (até ±25 s): o trânsito denso muda de forma caótica com qualquer evento; por isso a média.

## Trechos com 2 faixas (T-153)

Código: `sim/lane_sections.gd` (dados e geometria), `TrackEvents.Kind.SECTION` (as mesmas consultas de faixa fechada dos
eventos), `sim/event_contact.gd` (muretas). Dados: `RouteDef.lane_sections` `{start, end, lanes: 2, taper, look}`.

| Item | Valor |
| --- | --- |
| Faixa que acaba | sempre a da **direita** (ultrapassagem; no Japão se anda pela esquerda) |
| Mureta da direita (face interna) | 13 m → **3,0 m** do centro (faixa do meio termina em 1,8 m + 1,2 m de acostamento) |
| Mureta da esquerda | 13 m → **7,8 m** (acostamento de 2,4 m: o acostamento da esquerda continua cabendo um caminhão) |
| Linha de borda da direita | 5,15 m → 1,95 m; termina o afunilamento a 80% dele (sempre por dentro da mureta), zebrado entre as duas |
| Afunilamento / alargamento | `taper` m antes de `start` e depois de `end` (rotas: 130 m), curva suave (smoothstep) |
| Faixa da direita fecha | quando um caminhão nela encostaria na mureta (~30% do afunilamento antes de `start`); o acostamento da direita fecha antes |
| Quem insiste na faixa que acaba | mureta empurra 2 x/s, −3 m/s², toque na carga a cada 0,8 s, troca de faixa obrigatória (disputa a vez pela batida normal) |
| Troca para a faixa que acabou | recusada ("FAIXA FECHADA"), como nos eventos |
| Avisos | painel de LED 600 m antes do afunilamento, losangos 車線減少 a 400 m e 200 m, placa azul この先 2車線 a 90 m; HUD "PISTA COM 2 FAIXAS" a 400 m até 40 m depois do início |
| Prazo | **sem folga** (o trecho faz parte da rota) |
| Eventos sorteados | ficam a 120 m ou mais da zona do trecho (`TrackEvents.SECTION_GAP_M`); nunca dentro |

Rotas: litoral 2.400–2.760 m (ponte 2.440–2.745 m; a rota ganhou uma lombada de 3% em 2.400–2.800 m para a ponte
ficar ~10 m acima do mar), viaduto 2.270–2.510 m (viaduto antigo), montanha 780–1.060 m (túnel antigo 805–1.040 m).

Custo no tempo (`tools_dev/measure_section_times.gd`, 4 bots, trânsito da rota, 4 sementes, corrida inteira com e sem o
trecho): litoral +1,2 s na média (bot difícil +2,3 s), viaduto +2,9 s (+5,8 s), montanha +2,1 s (+2,9 s).

## Peças tiradas de modelos de terceiros (T-126)

Valores **propostos** (Fama necessária pela regra do preço: < 15 mil livre, < 30 mil = 20, < 50 mil = 60).

| ID | Encaixe | Zona | Peso (kg) | Durab. | Destaque | Preço (¥) | Fama nec. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `kw_exhaust_stacks` | Escapamentos altos | Esq./Dir. | 90 | 60 | 18 | 26.000 | 20 |
| `kw_fuel_tank` | Caixa lateral | Esq./Dir. | 140 | 120 | 14 | 22.000 | 20 |
| `kw_steps` | Degraus | Esq./Dir. | 60 | 80 | 10 | 14.000 | 0 |
| `kw_visor` | Quebra-sol | Frente | 70 | 60 | 16 | 24.000 | 20 |
| `kw_bumper` | Para-choque frontal | Frente | 300 | 200 | 18 | 38.000 | 60 |
| `kw_grille` | Grade frontal | Frente | 60 | 50 | 14 | 20.000 | 20 |
| `fumi_wing` | Aerofólio | Teto | 35 | 30 | 12 | 18.000 | 20 |
| `fumi_sport_rims` | Calotas | Rodas | 30 | 50 | 14 | 20.000 | 20 |
| `jac_steel_rims` | Calotas | Rodas | 50 | 80 | 9 | 9.000 | 0 |
| `jac_toolbox` | Caixa lateral | Esq./Dir. | 80 | 100 | 6 | 8.000 | 0 |

## Peças deluxe — amostras de acabamento fino (T-172)

Valores **propostos** (mesma regra de Fama necessária pelo preço). Mais caras e com mais Destaque que as antigas do mesmo
encaixe, porque têm mais cromo e luz; ajustar depois que o Marco aprovar o visual.

| ID | Encaixe | Zona | Peso (kg) | Durab. | Destaque | Preço (¥) | Fama nec. | Substitui (mesmo encaixe) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `andon_ichiban_dx` | Andon | Teto | 95 | 45 | 38 | 48.000 | 60 | `andon_kanji` (15), `andon_big_panel` (30) |
| `marker_crown_dx` | Luzes de teto | Teto | 45 | 35 | 26 | 32.000 | 60 | `roof_lights_crown` (30) |
| `underglow_neon_dx` | Neon de chão (novo) | Esq./Dir. | 18 | 25 | 20 | 24.000 | 20 | — |
| `side_bumper_dx` | Saias laterais | Esq./Dir. | 260 | 220 | 30 | 46.000 | 60 | `skirt_chrome` (15), `skirt_light_bar` (25) |
| `step_lit_dx` | Degraus | Esq./Dir. | 40 | 60 | 12 | 16.000 | 20 | `step_metal` (4), `kw_steps` (10) |
| `rear_tail_bar_dx` | Lanternas traseiras | Traseira | 55 | 40 | 22 | 26.000 | 20 | `rear_lamp_cluster` (9) |

## Neons de chão entre as rodas (T-291 / T-296)

Valores **aprovados** pelo Marco em 2026-11-04 (preço e peso propostos em T-291). Fama necessária 20 (regra do preço < 30 mil).
Um neon de chão por vez (mesmo lugar). O neon deluxe `underglow_neon_dx` está na tabela acima.

| ID | Encaixe | Zona | Peso (kg) | Durab. | Destaque | Preço (¥) | Fama nec. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `underglow_tube` | Neon de chão | Esq./Dir. | 16 | 25 | 18 | 22.000 | 20 |
| `underglow_dash` | Neon de chão | Esq./Dir. | 14 | 25 | 16 | 20.000 | 20 |
| `underglow_twin` | Neon de chão | Esq./Dir. | 20 | 25 | 22 | 26.000 | 20 |
| `underglow_led` | Neon de chão | Esq./Dir. | 24 | 35 | 22 | 28.000 | 20 |

## Carroceria graneleira e regra carga x carroceria (T-145)

Proposta para testar (`data/bodies/graneleira.tres`, `CargoDef.needs`, `BodyDef.cargo_kind`).

| Modelo | Massa vazia | Carga sem contrato | Capacidade | Na pista | Agilidade | Torque | Leva |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Baú leve / médio / longo, Canter | (ver acima) | | 6 / 12 / 16 / 4 t | | | | carga fechada e comum |
| **Graneleira** | **7.500 kg** | 4.000 kg | **14 t** | 12 m | 1,0 | ×1,0 | granel e carga aberta |

| Carga | Peso (t) | Pagamento | Fragilidade | Tipo | Carroceria |
| --- | --- | --- | --- | --- | --- |
| Eletrônicos · Alimentos refrigerados · Louça e cerâmica | (sem mudança) | | | | **só baú** |
| **Grãos (milho e soja)** — nova | 8–14 | ×0,85 | 0,7 | normal | **só graneleira** |
| **Brita e pedra** — nova | 10–16 | ×0,8 | 0,3 | pesada | **só graneleira** |
| Madeira · Bobinas de aço · Peças industriais | (sem mudança) | | | | qualquer |

- Granel paga menos por tonelada, mas a graneleira leva até 14 t (mais que o baú médio) e é 500 kg mais leve.
- Brita acima de 14 t aparece como "PESADA DEMAIS" na graneleira (só o 2º contrato de um trecho pode passar da capacidade).
- Medido (modo médio, litoral à noite, `--fps-log --quality=1`): baú médio 72–75 FPS, 384–425 chamadas, 196–247 mil triângulos,
  textura 50 MB; graneleira 73–75 FPS, 365–409 chamadas, 191–238 mil triângulos, textura 46 MB.

## Batidas: força e arremesso (T-141) e freada/buzina (T-144)

Constantes em `game/scripts/sim/collision.gd`, `thrown_car.gd`, `hard_brake.gd` e `traffic_sim.gd`.

| Regra | Valor |
| --- | --- |
| Empurrão de faixa (caminhão × caminhão) | batida lateral > 2,5 m/s; quem empurra precisa de ≥ 75% da massa do outro; fumaça 0,9 s |
| Quicar de volta | volta para a própria faixa com 0,35 x/s |
| Restituição caminhão × carro | 0,45 (o caminhão perde `1,45 × m_carro/(m_caminhão+m_carro) × Δv`) |
| Arremesso do carro | Δv ≥ 3 m/s e veículo ≤ 3 t (ônibus só é empurrado); fora de controle 1,3 s + 0,05 s por m/s |
| Deslize lateral | (0,9 + 0,05 × Δv) x/s × fração do impulso; atrito 1,1 x/s² |
| Giro | 0,28 rad/s por m/s; perde 3,5 rad/s² |
| Pulo | acima de 9 m/s: 0,35 m/s para cima por m/s (máx. 3,5 m/s) |
| Escorregando para a frente | −6,5 m/s²; depois endireita a 0,9 rad/s, no máximo 4 m/s enquanto torto |
| Freada forte | freio ≥ 70% a ≥ 60 km/h, perdendo ≥ 9 km/h/s; "pssh" ao soltar se perdeu ≥ 4 m/s |
| Buzina | carro até 55 m à frente do nariz, na mesma faixa, troca para uma faixa livre |

Medido com 4 bots, sem eventos (`tools_dev/measure_impacts.gd`, 4 sementes): por corrida, 0–0,8 batida entre caminhões,
0–0,3 empurrão de faixa, 2–3 batidas no trânsito, 0,3–0,8 carro arremessado; bots difíceis chegam em 117–133 s.

## Batida no trânsito: penalidade e tranco (T-152)

Pedido do Marco: a batida no carro do trânsito tem que custar velocidade (só a troca de momento dava ~1,5 m/s numa batida
de 10 m/s e não se sentia). Constantes em `game/scripts/sim/collision.gd` (`PEN_*`, `JOLT_TIME`); vale para jogador, bots e
servidor (é a simulação). O caminhão fica com o **menor** entre o resultado da física e `velocidade_antes × (1 − penalidade)`
(não soma: no ônibus a física já tira bastante). O carro continua sendo arremessado igual (T-141).

| Regra | Valor |
| --- | --- |
| De frente na traseira do carro | 25% com Δv ≤ 2 m/s → 40% com Δv ≥ 12 m/s (linear entre os dois) |
| Raspão lateral | 8% com Δv ≤ 1,5 m/s → 15% com Δv ≥ 6 m/s (Δv lateral = entrada na faixa × 7,2 m + 0,2 × diferença de velocidade) |
| Veículo pesado (> 3 t: ônibus; futuros caminhões do trânsito) | × 1,35 → de frente 34–54%, de lado 11–20% (teto 60%) |
| Esportivo e carros comuns (1,4–1,5 t) | sem multiplicador |
| Tranco | 0,6 s (18 ticks): acelerador sem efeito (freio funciona; o freio-motor entra como ao soltar o pé) |
| Uma penalidade por batida | durante o tranco, contato novo (até com outro carro) não cobra de novo |
| Abaixo de 1 m/s de diferença | encostar não é batida: sem dano e sem penalidade |

Por que ônibus × 1,35: o ônibus tem 12 t (igual ao caminhão); com o mesmo multiplicador do carro, numa batida de 10 m/s
a física (29%) já ficaria perto da penalidade do carro (37%) e "maior que carro" quase não apareceria. Com × 1,35 o ônibus
custa ~50% de frente contra ~37% do carro na mesma batida.

Quanto custa em tempo (reta, 100 km/h, acelerando, comparado a não bater; o câmbio automático fica na 6ª e recupera devagar):

| Perda | 8% | 15% | 25% | 40% | 54% (ônibus) |
| --- | --- | --- | --- | --- | --- |
| Tempo perdido | ~1,7 s | ~3,0 s | ~5,4 s | ~10 s | ~11 s |

Bots (4 bots sem eventos, 6 sementes, `measure_impacts.gd`; antes → depois): quase todas as batidas deles são raspões
(perda média 13–15%, 1,3–3,7 por corrida). Chegada (difícil, difícil, médio, fácil):

| Rota | Antes | Depois |
| --- | --- | --- |
| Litoral | 116,6 / 116,0 / 117,3 / 127,7 s | 115,4 / 117,1 / 117,2 / 129,5 s |
| Viaduto | 116,2 / 117,9 / 119,4 / 129,1 s | 116,0 / 117,5 / 121,9 / 129,8 s |
| Montanha | 130,1 / 131,8 / 136,0 / 141,4 s | 130,4 / 132,0 / 136,4 / 141,4 s |

Nenhum bot deixou de chegar; diferença de −1,2 a +2,5 s (o trânsito muda a cada batida, então parte é sorte).

## Campanha 1 contra 1, grid lado a lado e rival na largada (T-156)

- **Campanha = 2 caminhões** (jogador × rival da rota; antes + 2 bots). Pagamento não mudou: vitória = 1º e no prazo
  (frete × carga + 50% de bônus de posição + Fama); 2º = derrota, 0 ¥. Com 1 contra 1 o "1º lugar" é só vencer o
  rival (antes um bot comum que chegasse na frente também dava derrota). Menos caminhões = menos ultrapassagens para
  somar Fama (2 por ultrapassagem). HUD de posição mostra "/ 2". Corrida rápida segue com 4.
- **Grid** (`StartGrid`): largada a **30 m** do começo da pista (todos; a corrida ficou 30 m mais curta, ~1 s).
  Duelo: jogador na faixa da **direita**, rival na da **esquerda**, mesma linha, faixa do meio livre. 3–4 caminhões:
  três lado a lado (centro, esquerda, direita) e o 4º 14 m atrás. Antes: um atrás do outro a cada 14 m.
- **Rival na largada** (`BotDriver`): não abre duelo nos **8 s** iniciais (`DUEL_START_GRACE`), não duela/fecha
  quem está no **acostamento** (deixa voltar) e nunca anda abaixo de **80%** da própria velocidade desejada só para
  ficar ao lado (`DUEL_MIN_PACE`). Sem isso, lado a lado desde a largada, o rival empurrava o jogador para o
  acostamento e andava a ~50 km/h ao lado dele: **nas 3 rotas, 4 de 4 corridas estouravam o prazo**.
- Medido (`tools_dev/measure_duel.gd`, 6 sementes, "jogador" = bot difícil que não fecha ninguém, eventos sorteados):

| Rota | Antes (4 caminhões, rival 14 m atrás) | Agora (1 contra 1, lado a lado) |
| --- | --- | --- |
| Litoral | jogador 122,6 s, rival 122,6 s; venceu 5/6; fora do prazo 0 | 123,5 s / 122,2 s; venceu 3/6; fora do prazo 1 |
| Viaduto | 123,6 s / 123,7 s; venceu 4/6; fora do prazo 1 | 126,7 s / 122,3 s; venceu 2/6; fora do prazo 1 |
| Montanha | 148,0 s / 142,7 s; venceu 1/6; fora do prazo 0 | 141,2 s / 138,8 s; venceu 2/6; fora do prazo 0 |

  Leitura: o rival ficou um pouco mais forte (larga junto em vez de 14 m atrás e ninguém o atrapalha); o bot-jogador
  venceu 7 de 18 (antes 10 de 18). Um humano que fecha o rival e usa o vácuo tende a se sair melhor que este bot.
  **Marco: jogar e dizer** se o rival está difícil demais; ajustes possíveis: rival largando meio caminhão atrás,
  carência maior ou prazo do litoral/viaduto +3 s.
- **Comboio online** (3–4 jogadores): trânsito um nível mais leve que a regra da sala (normal → leve).


## Peças da oficina, lote 1: deque frontal e viseira (T-211)

Valores **propostos** (catálogo `docs/REFERENCIA_PECAS.md`, seções 1 e 2). Decisão 4 do Marco: a raridade e a "Fama
sugerida" ficam só nos dados (`PartDef.rarity`, `PartDef.fame_min`) e **não travam** a compra (`fame_required` = 0).
Cor L/R: tabela da seção 18 do catálogo (comum 2.000 ¥, metálica 6.000 ¥, neon 8.000 ¥; a de fábrica é de graça).

**T-214/T-215 (propostas, a confirmar pelo Marco):**
- **+8 cores de peça** (`game/data/deco_colors/`, total 18): comum 2.000 ¥ = rosa + branco, roxo + rosa, laranja + âmbar;
  metálica 6.000 ¥ = verde + dourado, pérola + dourado, azul metálico + cromo, grafite + laranja; neon 8.000 ¥ = preto +
  vermelho neon.
- **Cor das luzes separada da cor da peça** (`game/data/deco_lights/`, 11 luzes: branco, amarelo, âmbar, laranja, vermelho,
  rosa, violeta, azul, ciano, verde, lima): trocar a cor dos **LEDs** ou do **neon** de uma peça custa **3.000 ¥** cada; voltar
  para a luz de fábrica da cor da peça é de graça. Peça sem LED (ou sem neon) não mostra a grade daquele papel.
- **Deque de 2 níveis**: a peça de cima é uma peça normal do deque (mesmo preço, peso, durabilidade e destaque somados ao
  caminhão); só conta quando cabe no caminhão atual. Sem custo extra para empilhar.
- **Peças antigas de teto fora do jogo** (T-215): quem tinha recebe o **preço cheio** de volta (tabela abaixo continua
  valendo só para o reembolso): `roof_lights_row` 12.000, `roof_lights_crown` 35.000, `roof_marker_small_lamps` 8.000,
  `marker_crown_dx` 32.000, `antenna_decor_mount` 5.000, `roof_light_frame_halo` 22.000, `fumi_wing` 18.000,
  `andon_kanji` 15.000, `andon_ichiban_dx` 48.000.

| ID | Encaixe | Zona | Peso (kg) | Durab. | Destaque | Preço (¥) | Fama sugerida | Raridade |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_cap_trio` | Deque frontal | Teto | 35 | 30 | 8 | 9.000 | 0 | Comum |
| `deck_kanji_rail` | Deque frontal | Teto | 70 | 40 | 16 | 18.000 | 20 | Incomum |
| `deck_led_box` | Deque frontal | Teto | 85 | 40 | 22 | 26.000 | 20 | Incomum |
| `deck_led_panel` | Deque frontal | Teto | 85 | 45 | 20 | 24.000 | 20 | Incomum |
| `deck_led_cyan` | Deque frontal | Teto | 80 | 40 | 22 | 25.000 | 20 | Incomum |
| `deck_art_band` | Deque frontal | Teto | 100 | 45 | 30 | 36.000 | 60 | Rara |
| `deck_led_columns` | Deque frontal | Teto | 95 | 45 | 26 | 32.000 | 60 | Rara |
| `deck_lace` | Deque frontal | Teto | 100 | 45 | 28 | 34.000 | 60 | Rara |
| `deck_triple_sign` | Deque frontal | Teto | 110 | 45 | 32 | 40.000 | 60 | Rara |
| `deck_eyebrow` | Deque frontal | Teto | 95 | 40 | 30 | 38.000 | 60 | Rara |
| `deck_pillars` | Deque frontal | Teto | 100 | 45 | 30 | 38.000 | 60 | Rara |
| `deck_cyan_frame` | Deque frontal | Teto | 105 | 45 | 32 | 42.000 | 60 | Rara |
| `deck_painted_wings` | Deque frontal | Teto | 120 | 50 | 40 | 56.000 | 120 | Lendária |
| `deck_pods_square` | Deque frontal | Teto | 45 | 35 | 14 | 16.000 | 20 | Incomum |
| `deck_pods_round` | Deque frontal | Teto | 45 | 35 | 14 | 16.000 | 20 | Incomum |
| `deck_pods_long` | Deque frontal | Teto | 55 | 35 | 18 | 22.000 | 20 | Incomum |
| `deck_pods_five` | Deque frontal | Teto | 80 | 40 | 26 | 32.000 | 60 | Rara |
| `visor_lamp_row` | Viseira | Frente | 45 | 45 | 10 | 12.000 | 0 | Comum |
| `visor_dash_short` | Viseira | Frente | 40 | 40 | 8 | 9.000 | 0 | Comum |
| `visor_dash_long` | Viseira | Frente | 40 | 40 | 9 | 10.000 | 0 | Comum |
| `visor_twin_line` | Viseira | Frente | 40 | 40 | 10 | 11.000 | 0 | Comum |
| `visor_morse` | Viseira | Frente | 40 | 40 | 10 | 11.000 | 0 | Comum |
| `visor_single_line` | Viseira | Frente | 40 | 40 | 7 | 8.000 | 0 | Comum |
| `visor_v_step` | Viseira | Frente | 55 | 45 | 16 | 18.000 | 20 | Incomum |
| `visor_v_band` | Viseira | Frente | 55 | 45 | 15 | 17.000 | 20 | Incomum |
| `visor_v_split` | Viseira | Frente | 55 | 45 | 16 | 18.000 | 20 | Incomum |
| `visor_v_chevron` | Viseira | Frente | 60 | 45 | 20 | 24.000 | 20 | Incomum |
| `visor_split_bars` | Viseira | Frente | 45 | 40 | 12 | 14.000 | 0 | Comum |
| `visor_chrome_v` | Viseira | Frente | 80 | 70 | 14 | 22.000 | 20 | Incomum |
| `visor_chrome_louver` | Viseira | Frente | 95 | 80 | 22 | 34.000 | 60 | Rara |
| `visor_neon_frame` | Viseira | Frente | 50 | 35 | 22 | 28.000 | 20 | Incomum |

## Peças da oficina, lote 2: traseira, foguete e contorno do baú (T-231) — PROPOSTA

Valores **propostos** (catálogo `docs/REFERENCIA_PECAS.md`, seções 4, 6 e 7), iguais aos do catálogo. Mesmas regras do
lote 1: raridade e Fama sugerida só nos dados (não travam), cor L/R e cor das luzes com o preço da seção 18.
- **Para-choque traseiro**: substitui o `rb_basic`/`rb_chrome` no mesmo encaixe; traz lanternas próprias (vermelhas, não
  mudam com a cor L/R) e a caixa da placa. Peso 140–380 kg (o `rb_basic` pesa 100 kg).
- **Foguete**: um par (os 2 lados) por compra; estica no comprimento do baú. **Só baú fechado**: na graneleira, lona,
  tanque e caçamba fica guardado (não aparece, não pesa, não conta destaque).
- **Contorno do baú**: 3 peças separadas (direita, esquerda, teto), 6.000 ¥ cada. Só baú fechado.
- **Bots** (T-231): para-choque da frente básico + um para-choque traseiro novo sorteado pela semente
  (`TruckConfig.BOT_REAR`) e, em 1 de cada 3, um foguete (`BOT_ROCKET`). Rivais: chefe = `rb_grand_panel` + `rocket_frame` +
  3 contornos; Trovão Rosa = `rb_neon_rows` + `rocket_neon_dash`; Lua Cromada = `rb_target`; Dragão de Aço = `rb_torpedo`.

| ID | Encaixe | Zona | Peso (kg) | Durab. | Destaque | Preço (¥) | Fama sugerida | Raridade |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `rb_square_row` | Para-choque traseiro | Traseira | 140 | 110 | 12 | 16.000 | 20 | Incomum |
| `rb_round_twin` | Para-choque traseiro | Traseira | 220 | 150 | 20 | 28.000 | 20 | Incomum |
| `rb_square_grid` | Para-choque traseiro | Traseira | 230 | 150 | 20 | 29.000 | 20 | Incomum |
| `rb_round_grid` | Para-choque traseiro | Traseira | 230 | 150 | 22 | 31.000 | 60 | Rara |
| `rb_target` | Para-choque traseiro | Traseira | 260 | 160 | 26 | 36.000 | 60 | Rara |
| `rb_double_deck` | Para-choque traseiro | Traseira | 260 | 170 | 26 | 38.000 | 60 | Rara |
| `rb_neon_rows` | Para-choque traseiro | Traseira | 240 | 150 | 26 | 36.000 | 60 | Rara |
| `rb_neon_plate` | Para-choque traseiro | Traseira | 230 | 150 | 24 | 34.000 | 60 | Rara |
| `rb_bullet` | Para-choque traseiro | Traseira | 270 | 170 | 30 | 44.000 | 60 | Rara |
| `rb_torpedo` | Para-choque traseiro | Traseira | 300 | 170 | 36 | 52.000 | 120 | Lendária |
| `rb_grand_panel` | Para-choque traseiro | Traseira | 380 | 240 | 40 | 72.000 | 120 | Lendária |
| `rocket_round` | Foguete | Teto | 60 | 50 | 10 | 12.000 | 0 | Comum |
| `rocket_square` | Foguete | Teto | 65 | 50 | 11 | 13.000 | 0 | Comum |
| `rocket_twin` | Foguete | Teto | 90 | 60 | 14 | 18.000 | 20 | Incomum |
| `rocket_led` | Foguete | Teto | 70 | 45 | 16 | 20.000 | 20 | Incomum |
| `rocket_flat_neon` | Foguete | Teto | 55 | 40 | 16 | 19.000 | 20 | Incomum |
| `rocket_neon_dash` | Foguete | Teto | 65 | 45 | 18 | 22.000 | 20 | Incomum |
| `rocket_frame` | Foguete | Teto | 110 | 60 | 26 | 34.000 | 60 | Rara |
| `boxlight_dash_r` | Contorno – direita | Direita | 12 | 15 | 6 | 6.000 | 0 | Comum |
| `boxlight_dash_l` | Contorno – esquerda | Esquerda | 12 | 15 | 6 | 6.000 | 0 | Comum |
| `boxlight_dash_top` | Contorno – teto | Teto | 12 | 15 | 6 | 6.000 | 0 | Comum |

## Caminhões de homenagem (T-218) — PROPOSTA

Dados em `game/data/bodies/<id>.tres`. Todos com 12 m na pista (chassi do baú médio) e motor normal (torque ×1,0).
Referência: começa-se com 50.000 ¥ e um frete de Kanto paga 30–67,5 mil ¥ (T-354; antes 20–45 mil). Como as corridas ficaram 1,6–2,4× mais longas, o dinheiro por minuto de jogo CAIU 10–37%: a loja não fica mais fácil.

| Modelo | Preço | Fama | Massa vazia | Capacidade | Carga sem contrato | Agilidade | Leva | Cor de fábrica |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Baú de alumínio (`alubox`) | 60.000 ¥ | 20 | 7.800 kg | 12 t | 4.000 kg | 1,0 | carga fechada e comum | cinza-claro |
| Lona verde (`tarp`) | 90.000 ¥ | 60 | 7.400 kg | 13 t | 4.000 kg | 1,0 | granel e carga aberta | azul-marinho |
| Caçamba (`dump`) | 120.000 ¥ | 60 | 8.800 kg | 15 t | 5.000 kg | 0,95 | granel e carga aberta | vermelho |
| Tanque cromado (`tanker`) | 150.000 ¥ | 120 | 9.000 kg | 14 t | 5.000 kg | 0,92 (líquido balança) | combustível e carga comum | branco |
| Baú rosa da gueixa (`pinkbox`) | 200.000 ¥ | 120 | 8.200 kg | 12 t | 4.000 kg | 0,98 | carga fechada e comum | rosa |

| Carga nova | Peso (t) | Pagamento | Fragilidade | Tipo | Carroceria |
| --- | --- | --- | --- | --- | --- |
| Combustível (diesel) | 8–14 | ×1,2 | 0,8 | pesada | **só o tanque** |

## Peso do caminhão (T-219) — PROPOSTA

Todos os números em `game/data/feel/truck_feel.tres` (campos `sim_*` = simulação; o resto é só visual/som). Antes da
T-219 = `TruckFeel.legacy()`. Medidos com `godot --headless --path game -s res://tools_dev/probe_feel_t219.gd`.

| Campo | Antes | Depois | O que faz |
| --- | --- | --- | --- |
| `sim_traction_limit_n` | 32.000 N | 29.000 N | força máxima na arrancada (marchas baixas) |
| `sim_shift_time_s` | 0,35 s | 0,45 s | corte de torque em cada troca de marcha |
| `sim_steer_response` | 3,2 /s | 2,6 /s | inércia no começo da troca de faixa |
| `sim_lane_gain` | 1,9 /s | 1,7 /s | quanto corre atrás da faixa nova (fim "arrasta") |
| `sim_lane_max_vel` | 0,95 | 0,95 | velocidade lateral máxima (x/s) |
| `sim_lane_mass_exp` | 0 | 0,4 | troca de faixa × (12 t / massa de inércia)^0,4 (teto 1,05) |
| `sim_cargo_inertia` | 1,0 | 1,25 | cada kg de carga ACIMA de 4 t pesa 1,25 kg na inércia |
| `sim_parts_inertia` | 1,0 | 1,5 | cada kg de peça/motor pesa 1,5 kg na inércia |

Massa de inércia = massa vazia + carga + (carga − 4 t) × 0,25 + peças × 1,5. Vale para aceleração e troca de faixa; colisão,
aderência na curva e dano usam a massa real.

| Caminhão | 0–60 km/h | 0–100 km/h | Troca de faixa a 80 km/h (90% / 98%) |
| --- | --- | --- | --- |
| Padrão (8 t + 4 t, para-choques básicos) | 9,3 → 10,1 s | 22,6 → 23,7 s | 1,00 / 1,17 → 1,13 / 1,33 s |
| Baú cheio (contrato de 12 t) | 15,1 → 17,7 s | 38,4 → 43,5 s | 1,17 / 1,37 → 1,67 / 1,93 s |
| Baú vazio | 6,5 → 7,2 s | 15,4 → 16,4 s | 0,90 / 1,03 → 0,97 / 1,10 s |
| "Tanque" (peças ~1,3 t + V8) | 8,6 → 10,0 s | 17,4 → 19,5 s | 1,03 / 1,20 → 1,23 / 1,43 s |
| Canter | 7,2 → 7,7 s | 19,3 → 20,3 s | 0,77 / 0,87 → 0,80 / 0,93 s |

Corridas (duelo 1 contra 1, `tools_dev/measure_duel.gd -- --seeds=12 --modes=1x1`, "jogador" = bot difícil sem duelo;
`--feel=legacy --no-hysteresis` = antes):

| Rota (prazo) | Antes: jogador / rival, fora do prazo | Depois | Diferença |
| --- | --- | --- | --- |
| Litoral (133 s) | 125,2 / 123,4 s, 1 de 12 | 128,0 / 125,1 s, 2 de 12 | +2,8 / +1,7 s |
| Viaduto (130 s) | 126,0 / 124,3 s, 1 de 12 | 129,8 / 125,8 s, 1 de 12 | +3,8 / +1,5 s |
| Montanha (150 s) | 139,2 / 138,6 s, 0 de 12 | 135,4 / 135,4 s, 0 de 12 | −3,8 / −3,2 s (o bot ultrapassa melhor com a correção; ruído) |

- Rival e bots usam as MESMAS regras: a diferença entre eles e o jogador não muda; só o tempo absoluto sobe ~2–4 s.
- Com os números "cheios" do 1º teste (tração 27 kN, troca 0,5 s, inércia 2,4, ganho 1,6, expoente 0,5) o litoral ficava
  +7 s e 5–6 de 12 corridas estouravam o prazo: por isso a proposta é a moderada acima.
- **Prazos não mudaram** (decisão do Marco: manter, ou +3 s no litoral e no viaduto).
- Visual (não muda resultado): inclinação 0,35°/m/s² (máx. 4°, troca de faixa ~3,5°, curvas longas ~1°), mola 1,05 Hz com
  amortecimento 0,38; cabeceio 0,5°/m/s² (máx. 2,5°); suspensão 3,5 cm/m/s² (máx. 12 cm), emenda a cada 32 m; câmera 8/s;
  FOV +0,45°/m/s (teto 20°); tremor de 95 km/h, 4,5 cm; batida 0,32 m; congelamento 75 ms a partir de 9 m/s.

## Pinturas: murais, traseira e teto (T-232) — PROPOSTA

Valores **propostos** (catálogo `docs/REFERENCIA_PECAS.md`, seções 10–12; tabela única em `blender/scripts/lib/t232_registry.py`,
gerada por `python tools/gen_t232_data.py`). Regras de sempre das pinturas: **peso 0, sem durabilidade** (não amassa nem cai;
cada batida lateral **risca**: −10% do destaque até repintar, repintar = 30% do preço). Raridade e Fama sugerida só nos dados.
- **Mural**: uma compra = os 2 lados (desenho diferente em cada lado), no encaixe `mural` (o mesmo dos murais Clássicos).
- **Só baú fechado**: na graneleira, lona, tanque e caçamba a pintura fica guardada (não aparece nem conta destaque).
- **Bots** (T-232): mural em 1 de 2 (`TruckConfig.BOT_MURAL`), traseira em 1 de 2 (`BOT_REAR_PAINT`), teto em 1 de 4
  (`BOT_ROOF_PAINT`), pela semente. Rivais: chefe = `mural_ryu_kumo` + `rearpaint_ryu` + `roofpaint_05`; Trovão Rosa (baú rosa,
  mantém a gueixa de fábrica) = `rearpaint_bijin` + `roofpaint_07`.

| ID | Encaixe | Zona | Nome | Destaque | Preço (¥) | Fama sugerida | Raridade |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `mural_ryu_kumo` | Mural (2 lados) | Laterais | Dragão nas nuvens | 40 | 58.000 | 120 | Lendária |
| `mural_ryu_nami` | Mural (2 lados) | Laterais | Dragão e ondas | 38 | 54.000 | 120 | Lendária |
| `mural_tora_take` | Mural (2 lados) | Laterais | Tigre no bambuzal | 32 | 44.000 | 60 | Rara |
| `mural_tora_yuki` | Mural (2 lados) | Laterais | Tigre na neve | 32 | 46.000 | 60 | Rara |
| `mural_nami_fuji` | Mural (2 lados) | Laterais | Grande onda e Fuji | 22 | 26.000 | 20 | Incomum |
| `mural_kabuki` | Mural (2 lados) | Laterais | Kabuki | 30 | 40.000 | 60 | Rara |
| `mural_musha` | Mural (2 lados) | Laterais | Guerreiro samurai | 34 | 48.000 | 60 | Rara |
| `mural_bijin_ogi` | Mural (2 lados) | Laterais | Dama do leque | 28 | 34.000 | 60 | Rara |
| `mural_bijin_tsuki` | Mural (2 lados) | Laterais | Dama sob a lua | 28 | 36.000 | 60 | Rara |
| `mural_hoo` | Mural (2 lados) | Laterais | Fênix e grous | 28 | 34.000 | 60 | Rara |
| `mural_men` | Mural (2 lados) | Laterais | Máscaras do Japão | 30 | 38.000 | 60 | Rara |
| `mural_koi` | Mural (2 lados) | Laterais | Carpas | 22 | 28.000 | 20 | Incomum |
| `rearpaint_ryu` | Pintura da traseira | Traseira | Traseira: dragão | 24 | 28.000 | 20 | Incomum |
| `rearpaint_tora` | Pintura da traseira | Traseira | Traseira: tigre | 22 | 26.000 | 20 | Incomum |
| `rearpaint_hannya` | Pintura da traseira | Traseira | Traseira: hannya | 21 | 24.000 | 20 | Incomum |
| `rearpaint_oni` | Pintura da traseira | Traseira | Traseira: oni | 20 | 23.000 | 20 | Incomum |
| `rearpaint_kitsune` | Pintura da traseira | Traseira | Traseira: raposa | 15 | 17.000 | 20 | Incomum |
| `rearpaint_tengu` | Pintura da traseira | Traseira | Traseira: tengu | 16 | 18.000 | 20 | Incomum |
| `rearpaint_noh` | Pintura da traseira | Traseira | Traseira: máscara de Noh | 14 | 16.000 | 20 | Incomum |
| `rearpaint_kabuki` | Pintura da traseira | Traseira | Traseira: kabuki | 18 | 21.000 | 20 | Incomum |
| `rearpaint_bijin` | Pintura da traseira | Traseira | Traseira: gueixa | 17 | 19.000 | 20 | Incomum |
| `rearpaint_shishi` | Pintura da traseira | Traseira | Traseira: leão do kabuki | 19 | 22.000 | 20 | Incomum |
| `rearpaint_hoo` | Pintura da traseira | Traseira | Traseira: fênix | 18 | 20.000 | 20 | Incomum |
| `rearpaint_koi` | Pintura da traseira | Traseira | Traseira: carpas | 14 | 15.000 | 20 | Incomum |
| `roofpaint_01` | Pintura do teto | Teto | Teto: 一番星 (estrela nº 1) | 10 | 12.000 | 0 | Comum |
| `roofpaint_02` | Pintura do teto | Teto | Teto: 男花道 (caminho de honra) | 11 | 13.000 | 0 | Comum |
| `roofpaint_03` | Pintura do teto | Teto | Teto: 爆走 (corrida louca) | 12 | 14.000 | 0 | Comum |
| `roofpaint_04` | Pintura do teto | Teto | Teto: 御意見無用 (dispenso opinião) | 12 | 15.000 | 20 | Incomum |
| `roofpaint_05` | Pintura do teto | Teto | Teto: 唯我独尊 (único no mundo) | 13 | 16.000 | 20 | Incomum |
| `roofpaint_06` | Pintura do teto | Teto | Teto: 義理人情 (dever e coração) | 14 | 17.000 | 20 | Incomum |
| `roofpaint_07` | Pintura do teto | Teto | Teto: 浪漫街道 (estrada romântica) | 14 | 18.000 | 20 | Incomum |
| `roofpaint_08` | Pintura do teto | Teto | Teto: 天下御免 (licença do mundo) | 15 | 19.000 | 20 | Incomum |
| `roofpaint_09` | Pintura do teto | Teto | Teto: 夜明けまで (até o amanhecer) | 16 | 20.000 | 20 | Incomum |

## Placas do teto da carga (T-339) — PROPOSTA

Lugar novo "Placas do teto da carga" (`cargo_sign`, DECORAÇÃO > TETO, vai com a CARGA, só baú fechado). Faixa dos deques
mais simples (deque de 9.000 a 56.000 ¥, 35 a 120 kg). Uma compra vale para as DUAS pontas (frente, trás ou as duas,
escolha grátis): peso e Destaque são da peça, não dobram com "as duas". Fama sugerida só informativa (não trava, como os
deques). Dados em `game/data/parts/csign_*.tres` (`python -I tools/gen_t339_data.py`).

| Peça | Nome | Peso kg | Durab. | Destaque | Preço ¥ | Fama sugerida | Raridade |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| `csign_classic` | Andon clássico | 60 | 35 | 14 | 16.000 | 20 | Incomum |
| `csign_neon` | Placa neon | 55 | 35 | 18 | 22.000 | 20 | Incomum |
| `csign_marquee` | Letreiro de lâmpadas | 70 | 40 | 24 | 28.000 | 60 | Rara |
| `csign_triple` | Placa tripla com artes | 80 | 40 | 28 | 34.000 | 60 | Rara |
| `csign_arch` | Andon em arco | 75 | 40 | 30 | 38.000 | 60 | Rara |

- Letreiro, cor L/R e cor do LED/neon trocáveis como nos deques (mesmos preços de troca). Bots e rivais não usam (ainda).
- "Andon painel grande" (`andon_big_panel`, 42.000 ¥) saiu do jogo: quem tinha recebe o preço cheio de volta.

## Peças da oficina, lote 4: para-choque da frente, retrovisor, escada e saias (T-233) — PROPOSTA

Números do catálogo (`docs/REFERENCIA_PECAS.md`, seções 3, 5, 8 e 9), sem mudança; dados em `game/data/parts/*.tres`
(gerados por `python tools/gen_t233_data.py`). Raridade/fama mínima só informativas (não travam).

| Peça | Peso kg | Durab. | Destaque | Preço ¥ | Raridade |
| --- | --- | --- | --- | --- | --- |
| 11 para-choques da frente (`fb_fan_*`, `fb_box_*`, `fb_smooth_chrome`, `fb_deck_*`) | 280–470 | 180–260 | 16–34 | 26.000–64.000 | incomum a lendária |
| 6 retrovisores (`mirror_stay_*`, os 2 lados numa compra) | 25–60 | 40–55 | 6–18 | 7.000–26.000 | comum/incomum |
| 3 escadas (`ladder_*`, os 2 lados) | 30–45 | 30–50 | 10–12 | 14.000–16.000 | comum/incomum |
| 8 saias (`skirt_*`, os 2 lados) | 120–240 | 80–190 | 14–24 | 20.000–34.000 | incomum/rara |

- **Bots** (T-233): para-choque da frente novo sorteado pela semente (1 em 5 fica com o `fb_basic`), saia em 1 de 2 e
  retrovisor em 1 de 3 (`TruckConfig.BOT_FRONT/BOT_SKIRT/BOT_MIRROR`). Rivais: chefe `fb_deck_neon` + `skirt_neon_arrows`
  + `mirror_stay_grand` + `ladder_neon`; Trovão Rosa `fb_fan_stripe` + `skirt_neon_twin`; Lua Cromada `fb_smooth_chrome` +
  `skirt_chrome_rails` + `mirror_stay_frame`; Dragão de Aço `fb_box_amber` + `mirror_stay_box`.

## Peças da oficina, lote 5: calotas, escapamentos, grades, buzinas, interior e adesivos (T-234) — PROPOSTA

Dados em `game/data/parts/*.tres` (gerados por `python tools/gen_t234_data.py`). Raridade/fama mínima só informativas.

| Peça | Peso kg | Durab. | Destaque | Preço ¥ | Raridade |
| --- | --- | --- | --- | --- | --- |
| 3 calotas (`hub_*`, uma em cada roda de fora) | 46–52 | 65–75 | 16–22 | 24.000–32.000 | incomum/rara |
| 3 escapamentos (`stack_*`, os 2 lados) | 60–95 | 50–60 | 14–20 | 20.000–30.000 | comum/incomum |
| 3 grades com painel aceso (`grille_*`) | 55–60 | 50 | 12–16 | 16.000–22.000 | comum/incomum |
| 3 buzinas em cima da viseira (`horn_*`, trazem o som: melodia, 2 tons, navio) | 20–30 | 40–45 | 10–14 | 12.000–18.000 | comum/incomum |
| 3 interiores pelo para-brisa (`interior_*`, arte: peso 0, não quebra) | 0 | 0 | 8–16 | 9.000–24.000 | comum/incomum |
| 11 adesivos novos (9 frases, labaredas, sol) | — | — | +6 cada (regra antiga) | grátis (regra antiga) | — |

- **Bots** (T-234): calota nova em 1 de 3 e grade nova em 1 de 4 (`TruckConfig.BOT_HUB/BOT_GRILLE`). Protocolo 21.

## Pinturas T-299 (aprovadas)

Preço e Destaque **aprovados pelo Marco em 2026-11-05** (T-302). São as 31 peças do grupo Pinturas. Peso 0 e sem
durabilidade, como as demais pinturas. Lista de peças com ids e nomes: `docs/CONFERENCIA_MARCO.md`, seção T-299.

| Tipo | Quantas | Preço ¥ | Destaque | Obs. |
| --- | --- | --- | --- | --- |
| Mural (os 2 lados) | 9 | 30.000 | +22 | uma compra = os 2 lados (`mural_*`) |
| Pintura da traseira | 20 | 14.000 | +12 | uma por imagem e painéis da galeria (`rearpaint_*`) |
| Pintura do teto | 2 | 12.000 | +10 | só nos 2 dragões (`roofpaint_*`) |

- **Conferência por amostra** (T-302): `mural_dragao_lua` (30.000 / 22), `rearpaint_dragao_lua_dourada` (14.000 / 12) e
  `roofpaint_dragao_lua_dourada` (12.000 / 10) batem com os `.tres` de `game/data/parts/`. No `.tres` o Destaque fica no
  campo `fame`. Nada foi alterado no código.

## Murais anime T-303 (aprovados)

Preço e Destaque **aprovados pelo Marco em 2026-11-05** (T-307). São as 12 peças do grupo Wallpapers (`wall_anime_*`,
`wallrear_anime_*`, `wallroof_anime_neon`). Peso 0 e sem durabilidade, como as demais pinturas. Lista de peças com nomes:
`docs/CONFERENCIA_MARCO.md`, seção T-303.

| Tipo | Quantas | Preço ¥ | Destaque | Obs. |
| --- | --- | --- | --- | --- |
| Mural (os 2 lados) | 5 | 30.000 | +22 | uma compra = os 2 lados (`wall_anime_*`) |
| Pintura da traseira | 6 | 14.000 | +12 | uma por imagem (`wallrear_anime_*`) |
| Pintura do teto | 1 | 12.000 | +10 | só a cidade neon (`wallroof_anime_neon`) |

- **Conferência por amostra** (T-307): `wall_anime_neon` (30.000 / 22), `wallrear_anime_lua` (14.000 / 12) e
  `wallroof_anime_neon` (12.000 / 10) batem com os `.tres` de `game/data/parts/`. No `.tres` o Destaque fica no
  campo `fame`. Nada foi alterado no código.

## Nota da corrida e "novo recorde" (T-308 etapa 1) — PROPOSTA

A nota **não muda dinheiro nem Fama**: é só uma meta para melhorar (pura, `game/scripts/data/race_grade.gd`).
Pontos (máximo 100), calculados do resultado da corrida:

| Parte | Pontos | Regra |
| --- | --- | --- |
| Vitória | 40 | só se ganhou (derrota/tempo esgotado = nota C sempre) |
| Folga no prazo | 0–20 | cheio com 25% do prazo sobrando; corrida rápida sem prazo = 15 |
| Carga | 0–20 | 20 × (1 − perda / 40%) |
| Peças | 0–10 | 10 − 5 por peça quebrada − 2 por amassada |
| Ultrapassagens | 0–10 | 2 por ultrapassagem, até 5 |

| Nota | Pontos |
| --- | --- |
| S | 90 ou mais |
| A | 72–89 |
| B | 52–71 |
| C | abaixo de 52, ou derrota |

"Novo recorde" (faixa com brilho): primeira vitória no trecho, tempo melhor que o recorde do trecho, nota melhor que a
melhor do trecho, Destaque maior que o maior com que você já terminou uma corrida. Perfil antigo: a primeira corrida só
guarda a nota e o Destaque (sem faixa falsa).

## Combo de estilo, pausa dramática e vibração (T-308 etapa 2, ligado na T-321) — PROPOSTA

O combo **não muda a física** (observador puro, `game/scripts/sim/style_combo.gd`, constantes no topo). Conta só para
caminhões de jogadores (bots não fazem combo). Offline a cena da corrida conta; online quem conta é o servidor.

| Ação | Pontos | Regra |
| --- | --- | --- |
| Ultrapassar carro do trânsito | +1 | carro na faixa ao lado (folga lateral até 3,0 m), você pelo menos 0,5 m/s mais rápido |
| Ultrapassagem rente | +3 | folga lateral abaixo de 0,9 m (abaixo de 0,45 m = "rentíssimo", dispara a pausa dramática) |
| Dentro do túnel | ×2 | vale para ultrapassagem e rente |
| Passar outro caminhão | +3 | |
| Passar o rival da rota / chefe | +5 | dispara a pausa dramática (só offline: online não há chefe da Campanha) |
| Pneu cantando na curva | +1 por segundo | `skid` ≥ 0,55 a 15 m/s ou mais, sem perder a faixa |
| Sem bater | +1 a cada 15 s | a 15 m/s ou mais |
| Qualquer contato | zera | caminhão, trânsito, cone, raspada, obstáculo; "COMBO PERDIDO" na tela só de x3 para cima |

- Marcos no HUD (brilho + gongo + vibração longa): x5, x10, x15, x20...
- **Bônus de estilo**: 120 ¥ por ponto do MELHOR combo da corrida, teto 6.000 ¥, **só na vitória** (derrota/tempo
  esgotado mostra o combo e não paga). Vai no pagamento (`res.pay`), linha própria na tela de resultado. Não dá Fama.
  Referência: frete da Costa 25.000 ¥, então o teto é ~24% de um frete (um combo x20 = 2.400 ¥).
- **Rival reage** (chance por gatilho em `game/data/voices/voice_rules.tres`): passa de volta quem o passou em até 30 s
  (`retake`, 0,8), comenta a sua ultrapassagem rente até 60 m dele (0,45), ri da raspada (0,5, só com "Falas fortes"),
  comenta o seu combo ao chegar em **x5, x10, x20, x30...** (0,7). Recargas de fala de sempre (`rival_cooldown`).
- **Pausa dramática** (só apresentação; T-594): não congela nem desacelera a corrida; só soco da câmera (FOV 7° menor) e clarão nas bordas, 0,12 s cheio + 0,45 s sumindo; recarga 6 s.
  Mesma duração em PC e celular (relógio real). Soco de câmera 7° (2,8° com "Reduzir tremor"), borda branca 16% (nada com
  "Reduzir clarões"; sem borda na qualidade Baixa).
- **Vibração** (celular; PC ignora; Opções > Controles > Vibração): rente 22 ms, passar caminhão 28 ms, pausa 45 ms,
  marco 70 ms, buzina 14 ms (× `TruckFeel.haptic_strength`).

## Campanha por capítulos (T-313) — PROPOSTA

Prêmio pago só na **primeira** vitória de cada etapa, em cima do pagamento normal da corrida (frete). Revanche e
derrota não pagam prêmio. Dados em `game/data/campaign/*.tres` (fonte: `tools/gen_t313_campaign.py`).

> **Tabela histórica (T-313).** Os números abaixo são da proposta original de 3 etapas e não são mais os valores do
> jogo. Os valores atuais das 12 fases (30.000 a 150.000 ¥, total 898.000 ¥ e 375 de Fama) estão em
> `docs/ECONOMIA_ATUAL.md`, seção 3.

| Etapa | Rota · hora | Rival | Fama para correr | Prêmio da 1ª vitória |
| --- | --- | --- | --- | --- |
| 1 | Costa (kanto_1_coast) · fim de tarde | Trovão Rosa | 0 | 12.000 ¥ · +5 Fama (T-354: antes 8.000) |
| 2 | Viaduto (kanto_2_viaduct) · noite | Dragão de Aço | 20 | 18.000 ¥ · +8 Fama (T-354: antes 12.000) |
| 3 | Montanha (kanto_3_mountain) · dia | Lua Cromada | 40 | 24.000 ¥ · +10 Fama (T-354: antes 16.000) |
| Chefe | Montanha · **noite** | **Daigo Tanaka, o Homem de Naniwa** (nome novo na T-380) | 60 | 60.000 ¥ · +25 Fama · 2 peças exclusivas (T-354: antes 40.000) |

T-354: só o dinheiro subiu 50%; a Fama ficou igual (é ela que libera trechos e rivais, o ritmo de desbloqueio não muda).

O rival ainda pode recusar pela Fama/Destaque dele (`RivalDef.min_fame`/`min_destaque`). T-518: o chefe 1 (Daigo Tanaka,
`boss_kanto_02`) pede **0 / 0** (a fase 1 abre num perfil novo); os outros chefes pedem a Fama da 1ª fase deles e um Destaque
um pouco acima (Reika Nakamura 15/25, Takeshi 35/50, Ren 60/80, Miyuki 90/110, Renji 130/140, Daichi 180/180).

Peças exclusivas do chefe (não estão na loja; `PartDef.reward_of = "boss_kanto"`): Mural "Dragão de Naniwa"
(destaque 46, valor 60.000 ¥ só para revenda/repintura) e Traseira "Dragão de Naniwa" (destaque 26, valor 30.000 ¥).

### Pinturas do Marco para o caminhão do chefe 1, Daigo Tanaka (T-337) — PROPOSTA

Mais 3 peças exclusivas do chefe (`PartDef.reward_of = "boss_kanto"`, raridade lendária), no prêmio da 1ª vitória
contra ele, junto com as 2 do Dragão de Naniwa. Não estão na loja; o "valor" só conta para revenda (50%) e repintura.
Mesma conta das peças de chefe da T-313: cerca do dobro do preço e do Destaque das pinturas da loja.

| Peça | Valor ¥ | Destaque | Na loja (referência) |
| --- | --- | --- | --- |
| Mural: Dragão de Daigo e Determinação (os 2 lados) | 90.000 | +52 | mural 30.000 / +22 |
| Traseira: Olho do Dragão de Daigo | 45.000 | +30 | traseira 14.000 / +12 |
| Teto: Dragão de Daigo e a Força | 36.000 | +24 | teto 12.000 / +10 |

- Quem já tinha vencido o chefe antes da T-337 ganha as 3 uma vez ao abrir o jogo (`CampaignProgress.ADDED_REWARDS`);
  se vender, não voltam.
- Modo de teste do Marco (Opções > Avançado) libera as peças de chefe sem vencer (só para testar).
- **T-397 (regra do Marco)**: pintura de chefe só vem na **2ª vitória** contra ele (as 5 do Daigo agora vêm na revanche
  f06, não mais na f01); a linha acima sobre `ADDED_REWARDS` deixou de valer (ver a seção seguinte).

### Pinturas de chefe: lendárias, liberadas na 2ª vitória (T-397) — regra do Marco; valores no padrão das pinturas de chefe (2026-11-15)

- Toda pintura de chefe (`PartDef.reward_of = <chefe>` em mural, traseira ou teto) é **lendária**, não se compra e vem
  **de graça** quando o jogador vence o chefe `RivalDef.reward_wins` vezes na Campanha (fases de chefe DIFERENTES dele;
  repetir a mesma fase não conta). Padrão **2** = o 2º encontro (revanche): Daigo f01+f06, Reika Nakamura f02+f08, Takeshi
  f03+f07, Ren f04+f09, Miyuki f05+f10. Renji (f11) e Daichi (f12) têm um encontro só: **1 vitória** (decisão do Marco,
  2026-11-14). Código: `game/scripts/data/boss_rewards.gd` (`BossRewards`).
- Pinturas da Reika Nakamura (`boss_punk`, T-397), do Takeshi Mori (`boss_veteran`, T-398), da Miyuki Kanzaki
  (`boss_geisha`), do Ren Kurogane (`boss_drift`) e do Renji Kuroda (`boss_suit`, 1 vitória) (T-458), mesma faixa das do Daigo (T-337):

| Peça | Valor ¥ | Destaque | Na loja (referência) |
| --- | --- | --- | --- |
| Nakamura · Gatos de pelúcia (laterais) `wall_reika_gatos` | 90.000 | +52 | mural 30.000 / +22 |
| Nakamura · Ursinho do torii (traseira) `wallrear_reika_urso` | 45.000 | +30 | traseira 14.000 / +12 |
| Nakamura · Ursinho da caveira (teto) `wallroof_reika_urso` | 36.000 | +24 | teto 12.000 / +10 |
| Mori · Tigre branco e o vale dos templos (laterais) `wall_mori_tigre` (T-398) | 90.000 | +52 | — |
| Mori · Tigre branco na moldura de sakura (traseira) `wallrear_mori_tigre` (T-398) | 45.000 | +30 | — |
| Mori · Tigre branco entre as nuvens (teto) `wallroof_mori_tigre` (T-398) | 36.000 | +24 | — |
| Kanzaki · Gueixa dourada sob as cerejeiras (laterais) `wall_kanzaki_gueixa` (T-458) | 90.000 | +52 | — |
| Kanzaki · Princesa das cerejeiras (traseira) `wallrear_kanzaki_princesa` (T-458) | 45.000 | +30 | — |
| Kanzaki · Jardim ao luar (teto) `wallroof_kanzaki_jardim` (T-458) | 36.000 | +24 | — |
| Kurogane · Fênix neon sob a lua (laterais) `wall_kurogane_fenix` (T-458) | 90.000 | +52 | — |
| Kurogane · Fênix elétrica na lua cheia (traseira) `wallrear_kurogane_fenix` (T-458) | 45.000 | +30 | — |
| Kurogane · Fênix subindo para a lua (teto) `wallroof_kurogane_fenix` (T-458) | 36.000 | +24 | — |
| Kuroda · Dragão oriental entre as montanhas (laterais) `wall_kuroda_dragao` (T-458) | 90.000 | +52 | — |
| Kuroda · Olhar do dragão na tempestade (traseira) `wallrear_kuroda_dragao` (T-458) | 45.000 | +30 | — |
| Kuroda · Escamas de dragão e nuvens douradas (teto) `wallroof_kuroda_escamas` (T-458) | 36.000 | +24 | — |
| Shirogane · Samurai oni sob a lua (laterais) `wall_shirogane_samurai` (T-477, Daichi `boss_oyabun`, 1 vitória) | 90.000 | +52 | — |
| Shirogane · Máscara do Oni Rei (traseira) `wallrear_shirogane_oni` (T-477) | 45.000 | +30 | — |
| Shirogane · Máscaras oni e o kanji do sangue (teto) `wallroof_shirogane_sangue` (T-477) | 36.000 | +24 | — |

- Valores das pinturas de chefe subiram em 2026-11-15 (commit c4d72b3d: "valores mais altos por serem de chefe"):
  mural 90.000 / +52, traseira 45.000 / +30, teto 36.000 / +24 (antes 60.000 / +46, 30.000 / +26, 24.000 / +20). As do
  Daigo (T-337) também. As do Ren Kurogane, Miyuki Kanzaki e Renji Kuroda (T-458) seguem esse padrão. Vêm de graça; o
  valor conta para revenda e o Destaque no caminhão.

### Chefe: força e dificuldade (`game/data/campaign/boss_tuning.tres`)

O caminhão do chefe usa o **motor, turbo e escape do jogador** e ganha torque a mais (fica sempre um pouco acima).
Opções > Controles > Dificuldade dos chefes.

| | Fácil | Normal | Difícil |
| --- | --- | --- | --- |
| Torque a mais | +4% | +10% | +16% |
| Velocidade máxima (fração) | 0,95 | 0,99 | 1,00 |
| Chance de emparelhar (por segundo ao lado) | 0,70 | 0,95 | 1,00 |
| Intervalo entre fechadas (s) | 2,0–3,4 | 1,4–2,4 | 1,0–1,8 |
| Duração da fechada (s) | 1,4 | 1,8 | 2,2 |
| Reação à seta do jogador (s) | 0,35 | 0,20 | 0,10 |
| Largada sem duelo (s) | 8 | 6 | 5 |
| Chance de cortar na frente (a cada 0,5 s, 6–34 m à frente) | 0,35 | 0,65 | 0,90 |

Usa o Passing (buzina/empurrão) quando o jogador está até 45 m à frente.

## Peças da Meshy do Daichi e do interior (T-416, 2026-11-14) — PROPOSTA

Preço e Destaque **propostos**, ainda não aprovados pelo Marco (decisão pendente em `docs/CONFERENCIA_MARCO.md`, seção T-416).
Os 3 de interior vão para a loja, raridade incomum, peso 0 (como todo interior). As 2 do Daichi são exclusivas dele
(fora da loja), com preço 0; raridade e peso delas não foram definidos.

| Peça | Encaixe | Id | Preço ¥ | Destaque | Obs. |
| --- | --- | --- | --- | --- | --- |
| Banco capitonê de veludo roxo | Bancos (interior) | `int_seat_velvet_t416` | 22.000 | 14 | incomum; peso 0 |
| Lustre de borlas aceso | Enfeite pendurado (interior) | `int_chandelier_t416` | 20.000 | 14 | incomum; peso 0 |
| Câmbio de dragão de ouro | Câmbio (interior, `int_shift`) | `int_shift_dragon_t416` | 14.000 | 10 | incomum; peso 0 |
| Grade da cabeça do dragão de ouro (Daichi) | Grade frontal | `grille_ryujin_daichi` | 0 | 22 | exclusiva do Daichi |
| Baú do santuário do dragão (Daichi) | Teto (segunda parte do teto) | `roofbox_shrine_daichi` | 0 | 30 | exclusiva do Daichi |

## Peças da Meshy do lote 2 (T-419, 2026-11-14) — PROPOSTA

Preço e Destaque **propostos**, ainda não aprovados pelo Marco (decisão pendente em `docs/CONFERENCIA_MARCO.md`, seção T-419).
Só o bull-bar vai para a loja. As 3 exclusivas do Daichi e do Renji ficam fora da loja, com preço 0 e raridade lendária
(flag `boss_parts_t399`); Destaque, fama e peso delas não foram definidos.

| Peça | Encaixe | Id | Preço ¥ | Destaque | Fama mín. | Raridade | Peso | Durabilidade | Obs. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bull-bar cromado com LED âmbar | Para-choque frontal | `fb_bullbar_led` | 32.000 | 20 | 20 | incomum | 360 kg | 240 | loja, todas as cabines |
| Para-choque samurai (Daichi) | Para-choque frontal | `fb_samurai_daichi` | 0 | não definido | não definida | lendária | não definido | não definida | exclusiva; alternativa `fb_ryu_daichi` |
| Traseiro de escamas (Daichi) | Traseiro | `rb_uroko_daichi` | 0 | não definido | não definida | lendária | não definido | não definida | exclusiva; alternativa `rb_ryu_daichi` |
| Grade de neon azul (Renji) | Grade frontal | `grille_neon_renji` | 0 | não definido | não definida | lendária | não definido | não definida | exclusiva; alternativa `grille_deco_renji` |

## Peças da Meshy dos chefes (T-421, 2026-11-15) — sem preço

As 12 peças são **exclusivas** dos chefes (fora da loja), com **preço 0**, então não têm preço para propor. Peso, durabilidade
e Destaque vêm da lista `BOSS` de `tools/gen_t421_data.py` (colunas 4 a 6) e foram gravados nos `.tres` de `game/data/parts/`.
Destaque e durabilidade ainda são **propostas**, sem aprovação do Marco (decisão em `docs/CONFERENCIA_MARCO.md`, seção T-421).
Raridade e fama mínima não entram nesta tabela.

| Peça | Encaixe | Id | Preço ¥ | Destaque | Peso (kg) | Durabilidade | Obs. |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Portal torii dos dragões (Daichi) | Deque frontal (teto) | `deck_torii_daichi` | 0 | 48 | 125 | 45 | alternativa de `deck_oyabun_daichi`; sem baú em cima |
| Viseira das escamas de ouro (Daichi) | Viseira | `visor_ryu_uroko_daichi` | 0 | 26 | 62 | 50 | alternativa de `visor_ryu_daichi` |
| Viseira óculos do dragão (Daichi) | Viseira | `visor_ryu_megane_daichi` | 0 | 24 | 58 | 45 | alternativa de `visor_ryu_daichi`; 0,18 m de altura |
| Barra de foguete do dragão (Daichi) | Foguete (teto) | `rocket_ryu_daichi` | 0 | 14 | 70 | 55 | âncora do encaixe Foguete |
| Foguete do dragão (Daichi) | Foguete (teto) | `rocket_ryu_missile_daichi` | 0 | 16 | 55 | 45 | alternativa da barra; só na ponta da frente |
| Leque dos arranha-céus (Renji) | Deque frontal (teto) | `deck_fan_renji` | 0 | 48 | 125 | 50 | alternativa de `deck_crown_renji` |
| Viseira da linha de arranha-céus (Renji) | Viseira | `visor_deco_sky_renji` | 0 | 26 | 62 | 50 | alternativa de `visor_deco_renji` |
| Viseira óculos art déco (Renji) | Viseira | `visor_deco_specs_renji` | 0 | 24 | 58 | 45 | alternativa de `visor_deco_renji`; 0,18 m de altura |
| Barra de foguete art déco (Renji) | Foguete (teto) | `rocket_deco_renji` | 0 | 14 | 70 | 55 | âncora do encaixe Foguete |
| Foguete art déco (Renji) | Foguete (teto) | `rocket_deco_ship_renji` | 0 | 16 | 55 | 45 | alternativa da barra; só na ponta da frente |
| Para-choque das aletas de arranha-céu (Renji) | Para-choque frontal | `fb_deco_sky_renji` | 0 | 42 | 500 | 300 | alternativa de `fb_deco_renji` |
| Para-choque traseiro das colunas de luz ciano (Renji) | Traseiro | `rb_deco_sky_renji` | 0 | 42 | 330 | 200 | alternativa de `rb_deco_renji`; `lamp_tail` embaixo das colunas |

## Peças externas da Meshy na loja (T-423, 2026-11-15) — PROPOSTA

Preço e Destaque **propostos** na faixa incomum do mesmo encaixe (economia congelada), ainda não aprovados pelo Marco
(decisão em `docs/CONFERENCIA_MARCO.md`, seção T-423). Fama mínima 20 para as 4. Origem: peças externas da T-390.

| Peça | Encaixe | Id | Preço ¥ | Destaque | Fama mín. | Raridade | Peso | Durabilidade | Obs. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Aro cromado de ponteira | Roda (aro) | `wheel_spike_chrome` | 24.000 | 16 | 20 | incomum | 48 kg | 70 | loja, todas as cabines |
| Chaminé com proteção furada | Chaminé | `stack_shield_chrome` | 30.000 | 20 | 20 | incomum | 90 kg | 60 | loja; sem LOD1 |
| Grade do brasão cromado | Grade frontal | `grille_crest_chrome` | 22.000 | 16 | 20 | incomum | 60 kg | 50 | loja, só nas cabines japonesas |
| Para-choque de neblina cromado | Para-choque frontal | `fb_fog_chrome` | 29.000 | 18 | 20 | incomum | 300 kg | 190 | loja, todas as cabines |

## Encosto lateral entre caminhões (T-436, 2026-11-16) — decisão do Marco (opção a)

Pedido do Marco: o encosto de lado entre caminhões quase não estraga peça. A peça só quebra numa batida forte de
verdade ou se o jogador insistir em bater. Quem dirige limpo ganha de fato. Constantes em `game/scripts/sim/collision.gd`
(vale para jogador, bots e servidor, porque é a simulação).

| Regra | Valor |
| --- | --- |
| Força do contato lateral (m/s) | entrada na faixa do outro + 0,15 × diferença de velocidade (× 7,2 m), como antes |
| Encosto (troca de faixa encostando no outro: 3,5 a 7 m/s) | dano das peças × `SIDE_SOFT_MULT` = **0,08** até `SIDE_SOFT_DV` = **7 m/s** |
| Batida forte (≥ ~25 km/h de diferença trocando de faixa, ou os dois entrando juntos) | dano **cheio** a partir de `SIDE_HARD_DV` = **11 m/s**; linear entre 7 e 11 |
| Risco nos murais | segue a mesma fração (`TruckSim.side_scuff`; 0,1 de risco por batida inteira, `DamageModel.MURAL_SCRATCH_PER_HIT`) |
| Não mudou | empurrão para a faixa vizinha, perda de carga por batida (`cargo_hit`), batidas de frente/traseira, batidas no trânsito e nos obstáculos |
| Insistir | o dano pequeno soma: uma saia de 80 quebra em 4 a 6 encostos |

Consequência: como o dano que sobra das peças (50% vai para a carga e 50% para a direção) também diminui, a **carga
entregue melhora** nos duelos. A perda de carga das próprias batidas continua igual.

Medição (`game/tools_dev/measure_economy_t432.gd`, 30 duelos por linha, mesmas sementes, caminhão decorado da T-432):

| | Difícil antes | Difícil depois | Normal antes | Normal depois |
| --- | --- | --- | --- | --- |
| Peças laterais quebradas (das instaladas) | 78% | 35% | 78% | 22% |
| Duelos com pelo menos 1 peça lateral quebrada | 100% | 53% | 100% | 40% |
| Peças quebradas por corrida (todas) | 3,3 | 1,9 | 3,3 | 1,3 |
| Reparo por corrida, pago na hora (economia nova) | 124.900 ¥ | 88.400 ¥ | 113.800 ¥ | 63.200 ¥ |
| Reparo grátis esperando (economia nova) | 4 h 41 | 3 h 04 | 4 h 25 | 2 h 14 |
| Carga entregue (média) | 53% | 74% | 66% | 81% |
| Direção no fim (saúde) | 73 | 96 | 82 | 98 |

Por tipo de batida (difícil, depois): encosto do rival de 4 a 6 m/s: 37 batidas, dano médio 23, quebraram 2 peças
(já gastas); de 8 a 10 m/s: 3 batidas, dano médio 271, quebraram 6; acima de 10 m/s: 5 batidas, dano médio 521,
quebraram 13. Antes, a 1ª fechada do rival (5,5 m/s, dano 284) quebrava as 3 peças do lado de uma vez. O que ainda
custa caro no reparo é o para-choque da frente (batida de frente no trânsito, culpa de quem dirige: não mudou).

Simulador (`docs/economia/`, proposta aprovada): casual chega ao caminhão completo em **51 dias** (antes 58, −12%);
ganho por corrida 30.656 → 34.292 ¥ (+12%); regular 43 → 36 dias; intenso 26 → 22 dias (intenso ÷ casual 0,43).
Passa de 10% do alvo. Proposta (NÃO aplicada, esperando o Marco): frete × 0,30 → **× 0,27** (`calibrar.py`, 8
sementes: casual 56 dias, ganho 30.828 ¥, intenso ÷ casual 0,41). Economia de hoje (interruptores desligados):
reparo do casual 55.200 → 31.600 ¥ por corrida.

## Segunda parte do teto, leva 2 (T-450) — PROPOSTA

Sete peças novas de teto (encaixe `roof_box`, zona `roof`), para ir POR CIMA ou POR BAIXO do deque, como as da T-282.
Preços e Destaques são PROPOSTA, não aprovados pelo Marco. A curva de preço pela raridade sai sozinha. Durabilidade 40
(45 no bagageiro). Conferência: `docs/CONFERENCIA_MARCO.md`, seção T-450.

| id | Nome | Encaixe | Zona | Peso | Durabilidade | Destaque | Preço | Fama sugerida | Raridade |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| roofbox_bulb_bar | Caixa de lâmpadas | roof_box | roof | 60 kg | 40 | 14 | 16.000 ¥ | 0 | comum |
| roofcyl_horns | Cornetas de teto | roof_box | roof | 55 kg | 40 | 17 | 21.000 ¥ | 20 | incomum |
| roofcyl_triple_chrome | Trio de cilindros cromados | roof_box | roof | 95 kg | 40 | 18 | 22.000 ¥ | 20 | incomum |
| roofcyl_stand_row | Fileira de cilindros em pé | roof_box | roof | 65 kg | 40 | 20 | 24.000 ¥ | 20 | incomum |
| roofcyl_pods_quad | Quatro canhões de luz | roof_box | roof | 75 kg | 40 | 21 | 25.000 ¥ | 20 | incomum |
| roofbox_rack_lamps | Bagageiro cromado com faróis | roof_box | roof | 70 kg | 45 | 22 | 27.000 ¥ | 20 | incomum |
| roofbox_kanji_sign | Baú com letreiro aceso | roof_box | roof | 80 kg | 40 | 28 | 36.000 ¥ | 60 | rara |

## Corte dos kits Renji/Daichi e itens só visuais ao teto da loja (T-497, 2026-11-23) — aplicado

Regra B4 do Marco: o que se compra nunca passa do teto da loja de ¥ (Fama ≤ 40 e peso dentro do corte). Valores exatos
pedidos pelo Marco, em `game/data/parts/*.tres` (só `fame` e `weight_kg`; `mural_*`, `rearpaint_*`, `roofpaint_*` e `wall*` intactos):

- Fama 50/48/42 → **40** (kits, sem alterar peso exceto abaixo): `deck_oyabun_daichi`, `fb_deco_renji`, `fb_deco_sky_renji`,
  `fb_ryu_daichi`, `fb_samurai_daichi`, `rb_deco_renji`, `rb_deco_sky_renji`, `rb_ryu_daichi`, `rb_uroko_daichi`.
- Deque: `deck_crown_renji` (peso 130 → 120, fama 50 → 40), `deck_fan_renji` (125 → 120, fama 48 → 40), `deck_torii_daichi`
  (125 → 120, fama 48 → 40).
- Fama 16: `grille_deco_renji`, `grille_neon_renji`, `grille_ryu_daichi`, `grille_ryujin_daichi` (era 22).
- Fama 22: `hub_deco_renji`, `hub_ryu_daichi`, `underglow_deco_renji`, `underglow_ryu_daichi`, `visor_deco_renji`,
  `visor_deco_sky_renji`, `visor_deco_specs_renji`, `visor_ryu_daichi`, `visor_ryu_megane_daichi`, `visor_ryu_uroko_daichi`.
- Fama 24: `skirt_deco_renji`, `skirt_ryu_daichi`. Fama 20: `stack_deco_renji`, `stack_ryu_daichi`.
- `roofbox_shrine_daichi`: fama 30 → 28, peso 110 → 95.
- Só visuais (sem preço, `shop_hidden`): `deck_torii`, `deck_pagoda`, `deck_sensu` → fama 30. `wheel_chrome_spokes`, `wheel_deep_dish`,
  `wheel_neon`, `wheel_rusty_work`, `wheel_star`, `wheel_turbine` → fama 16; pesos `wheel_deep_dish` 55 → 52 e
  `wheel_rusty_work` 60 → 52. `int_seat_t390` e `int_cb_radio_t390` → fama 14 (campo criado, antes ausente = 0).

Testes ajustados ao novo valor (só o que exigia `fame == 0`): `test_interior_t391.gd` (14 no banco e no rádio, 0 no resto),
`test_rare_roofs_t382.gd` (30), `test_wheels_t407.gd` (16).

Conferência: `ShopRules.kit_block` dos 4 kits (`kit_renji`, `kit_renji_alt`, `kit_daichi`, `kit_daichi_alt`) dá vazio
(sonda temporária, fora do repositório). Os 4 deques dão `neutral = true`.

Testes (`godot --headless --path game -s res://tests/run_tests.gd -- --only=...`): shop_t491 7/7, boss_parts_t399 12/12,
meshy_parts_t416 10/10, meshy_parts_t419 8/8, meshy_parts_t421 8/8, interior_t391 11/11, rare_roofs_t382 9/9,
wheels_t407 7/7. **shop_t489 13/14**: falha `test_nothing_with_performance_is_sold_for_gems` em `test_shop_t489.gd:109`
(afirma que o deque do Renji "passa do teto"; com fama 40 ele está no teto e agora é vendável). Esse teto de 40 é o da regra B4.
Aguardando decisão de como atualizar esse teste (não alterado nesta tarefa).

## Acelerar automático: pé no fundo × curvas (T-465, medido)

`tools_dev/measure_auto_throttle_t465.gd` (duelo da Campanha, jogador = bot difícil com o caminhão decorado de teste, 6
sementes por rota; a direção é sempre a do bot, só os pedais mudam). Médias por corrida:

| Rota | Manual (bot) | Automático (freia como o bot) | Fundo (nunca freia) |
| --- | --- | --- | --- |
| Litoral | 237,1 s · 6/6 · carga 83% · 3,3 batidas | +5,6 s · 4/6 · 73% · 3,8 | −17,8 s · 5/6 · 19% · 6,2 |
| Viaduto | 304,2 s · 1/6 · 57% · 5,7 (2 fora do prazo) | +4,8 s · 1/6 · 65% · 5,0 (2 fora) | −32,4 s · 6/6 · 11% · 8,5 |
| Montanha | 214,3 s · 1/6 · 90% · 1,7 | −1,4 s · 2/6 · 53% · 7,8 | −26,4 s · 6/6 · 9% · 9,2 |

- Pneu raspando (`curve_ratio > 1`): manual 5–42 s por corrida, fundo 16–88 s; **escapar da faixa: 0 s** nos três (o
  caminhão padrão não passa de +30% da velocidade segura). Conclusão: não frear **não custa tempo**, custa carga e conserto.
- Rodar: `godot --headless --path game -s res://tools_dev/measure_auto_throttle_t465.gd -- --seeds=6 [--solo]`.

## Oficina com níveis (T-600, PROMPT 31 Parte 2, aprovado pelo Marco em 2026-12-03)

Atrás dos interruptores `progressao_desempenho` (aba OFICINA, níveis na corrida e no online), `progressao_travas_campanha`
(N3/N4/N5 pedem vencer as fases 3/6/10) e `progressao_sala_igual` (regra de sala "igual para todos" = todos em N3), em
`game/data/economy/flags.tres` (todos desligados = jogo de antes). Dados: `game/data/performance/<categoria>_n<k>.tres`
(`PerfLevelDef`) e `game/data/performance/tuning.tres` (`PerfTuning`: faixa do chefe por fase, sala igual). Um ponto só
aplica os níveis na simulação: `PerfApply` (chamado pelo `TruckConfig.apply`), igual no cliente e no servidor.

- **Preço:** o `.tres` guarda o preço base (economia de hoje e a demo: 6.500 / 16.500 / 39.500 / 82.500 ¥); com a
  `curva_preco` ligada vale ×4 (26.000 / 66.000 / 158.000 / 330.000 ¥ = ×0,3 do PROMPT 31, aprovado). Pago só em iene:
  gema, VIP e Passe nunca compram nível, nunca dão desconto e nunca pulam trava.
- **Demo:** níveis 1 a 3 (`perf_max_level = 3` em `data/edition/demo.tres`), economia antiga (preço base).
- **Velocidade final:** 140 km/h para todos (o turbo melhora a retomada, não o limite).
- **Escapes, Som e Buzina:** só visual e som; com a Oficina ligada aparecem na DECORAÇÃO.
- **Chefe acompanha:** nível do chefe = média dos níveis do jogador − 1 + dificuldade (−1/0/+1), preso entre o piso e o
  teto da fase (tabela da seção 5.2 de `docs/PROGRESSAO.md`); rivais de frete e da corrida rápida = jogador − 1 (mínimo 1).

Tabela medida com o código do jogo (`PerfApply` + `PerfStats`, caminhão `bot_descriptor(3, "base")`, carga padrão; cada
linha mexe só naquela categoria, as outras em N1; "Tudo junto" = todas no mesmo nível). Gerar de novo:
`godot --headless --path game -s res://tools_dev/perf_table_t600.gd -- --out=ARQ.md`.

| Categoria | Nível | Nome | Preço base (.tres) | Preço com a curva nova (×4) | Trava | 0–100 | 60–120 | 100–0 | Aderência | Curva fechada | Dano |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pneus | N1 | Pneu de fábrica | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Pneus | N2 | Pneu de estrada | 6.500 ¥ | 26.000 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 104% | 105 km/h | 100% |
| Pneus | N3 | Pneu esportivo | 16.500 ¥ | 66.000 ¥ | f03 | 25,1 s | 25,0 s | 80,3 m | 110% | 108 km/h | 100% |
| Pneus | N4 | Pneu de competição | 39.500 ¥ | 158.000 ¥ | f06 | 25,1 s | 25,0 s | 80,3 m | 117% | 112 km/h | 100% |
| Pneus | N5 | Pneu kaidō | 82.500 ¥ | 330.000 ¥ | f10 | 25,1 s | 25,0 s | 80,3 m | 123% | 114 km/h | 100% |
| Motor | N1 | 6 cilindros padrão | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Motor | N2 | 6 cilindros acertado | 6.500 ¥ | 26.000 ¥ | - | 23,2 s | 22,2 s | 80,6 m | 98% | 102 km/h | 100% |
| Motor | N3 | 6 cilindros preparado | 16.500 ¥ | 66.000 ¥ | f03 | 20,4 s | 19,1 s | 79,5 m | 98% | 102 km/h | 100% |
| Motor | N4 | 6 cilindros de competição | 39.500 ¥ | 158.000 ¥ | f06 | 19,2 s | 17,0 s | 80,2 m | 98% | 102 km/h | 100% |
| Motor | N5 | V8 | 82.500 ¥ | 330.000 ¥ | f10 | 18,7 s | 15,2 s | 83,0 m | 98% | 102 km/h | 100% |
| Turbo e escape | N1 | Sem turbo | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Turbo e escape | N2 | Turbo pequeno | 6.500 ¥ | 26.000 ¥ | - | 23,6 s | 22,9 s | 80,3 m | 98% | 102 km/h | 100% |
| Turbo e escape | N3 | Turbo simples | 16.500 ¥ | 66.000 ¥ | f03 | 22,7 s | 21,4 s | 80,3 m | 98% | 102 km/h | 100% |
| Turbo e escape | N4 | Turbo grande | 39.500 ¥ | 158.000 ¥ | f06 | 21,9 s | 20,3 s | 80,2 m | 98% | 102 km/h | 100% |
| Turbo e escape | N5 | Turbo duplo | 82.500 ¥ | 330.000 ¥ | f10 | 21,3 s | 19,3 s | 80,2 m | 98% | 102 km/h | 100% |
| Freios | N1 | Freio de fábrica | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Freios | N2 | Freio reforçado + freio-motor | 6.500 ¥ | 26.000 ¥ | - | 25,1 s | 25,0 s | 75,6 m | 98% | 102 km/h | 100% |
| Freios | N3 | Freio a disco | 16.500 ¥ | 66.000 ¥ | f03 | 25,1 s | 25,0 s | 71,7 m | 98% | 102 km/h | 100% |
| Freios | N4 | Freio ventilado | 39.500 ¥ | 158.000 ¥ | f06 | 25,1 s | 25,0 s | 67,6 m | 98% | 102 km/h | 100% |
| Freios | N5 | Freio de competição | 82.500 ¥ | 330.000 ¥ | f10 | 25,1 s | 25,0 s | 64,4 m | 98% | 102 km/h | 100% |
| Suspensão | N1 | Suspensão de fábrica | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Suspensão | N2 | Molas reforçadas | 6.500 ¥ | 26.000 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 104 km/h | 100% |
| Suspensão | N3 | Amortecedor a gás | 16.500 ¥ | 66.000 ¥ | f03 | 25,1 s | 25,0 s | 80,3 m | 98% | 106 km/h | 100% |
| Suspensão | N4 | Suspensão a ar | 39.500 ¥ | 158.000 ¥ | f06 | 25,1 s | 25,0 s | 80,3 m | 98% | 108 km/h | 100% |
| Suspensão | N5 | Suspensão de competição | 82.500 ¥ | 330.000 ¥ | f10 | 25,1 s | 25,0 s | 80,3 m | 98% | 110 km/h | 100% |
| Chassi e proteção | N1 | Chassi de fábrica | 0 ¥ | 0 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Chassi e proteção | N2 | Chassi reforçado | 6.500 ¥ | 26.000 ¥ | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 94% |
| Chassi e proteção | N3 | Longarinas reforçadas | 16.500 ¥ | 66.000 ¥ | f03 | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 88% |
| Chassi e proteção | N4 | Proteção de aço | 39.500 ¥ | 158.000 ¥ | f06 | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 81% |
| Chassi e proteção | N5 | Gaiola de proteção | 82.500 ¥ | 330.000 ¥ | f10 | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 75% |
| Tudo junto | N1 | - | - | - | - | 25,1 s | 25,0 s | 80,3 m | 98% | 102 km/h | 100% |
| Tudo junto | N2 | - | - | - | - | 22,0 s | 20,3 s | 75,9 m | 104% | 107 km/h | 94% |
| Tudo junto | N3 | - | - | - | - | 18,8 s | 16,4 s | 70,6 m | 110% | 112 km/h | 88% |
| Tudo junto | N4 | - | - | - | - | 17,4 s | 14,0 s | 67,2 m | 117% | 118 km/h | 81% |
| Tudo junto | N5 | - | - | - | - | 17,2 s | 12,2 s | 66,8 m | 122% | 123 km/h | 75% |

Leitura: Pneus mexem só na aderência e na curva; Motor na aceleração e na retomada (o V8 pesa: freia 2,7 m mais longe);
Turbo na retomada; Freios na frenagem; Suspensão só na curva (perdoa o erro); Chassi só no dano. "Curva fechada" = maior
velocidade sem perder a faixa na curva de teste; "Dano" = dano recebido numa batida igual.

## Corrida intensa e chefes com personalidade (T-604, PROMPT 32 Parte 2) — atrás dos interruptores

Fonte única: `tools/gen_ai_data_t604.py` (gera `game/data/ai/`). Medição: `docs/CORRIDA_RESULTADO.md`.

**Estados (`data/ai/dispute.tres`):** vê 250 m à frente / 60 m atrás; Vácuo com o jogador 8–60 m à frente; Atacar a
menos de 18 m (+10 m com agressividade 1), seta 0,5 s antes, desiste por 6 s depois de fechado 2 vezes; Defender com o
jogador 4–30 m atrás e chegando (+0,5 m/s ou a 12 m), intervalo mínimo 2 s, `defend_moves` movimentos por aproximação;
Recuperar 5 s depois de ser passado; erro sob pressão (jogador a 15 m) na entrada da curva: freia cedo (×0,82) ou abre
(+12%), 1,4 s, no máximo 1 a cada 4 s.

**Dificuldade (só decisões):** (T-621: o pedal em cruzeiro passou a valer — fração de 140 km/h fora da briga; medido, quase não
muda nada porque as curvas mandam no ritmo. O chefe aperta uma faixa por vez e nunca para faixa fechada, como a ilha do pedágio.)

| | Fácil | Normal | Difícil | Chefão |
| --- | --- | --- | --- | --- |
| Pedal em cruzeiro (fração do caminhão dele) | 72% | 86% | 97% | 100% |
| Teto do risco na curva | 0 | +3% | +6% | +8% |
| Persistência (× perfil) | 0,6 | 1 | 1 | 1 |
| Adaptação (× teto) | 0 | 0,5 | 1 | 1 |
| Erro sob pressão (×) | 1,6 | 1 | 0,6 | 0,6 |
| Reação à seta (s) | 0,7 | 0,35 | 0,15 | 0,1 |
| Motor do chefe, Oficina desligada | −5% (T-606; era −4%) | 0 | +4% | +6% |
| Na briga: pedal e folga de curva (T-621) | ×0,93 | ×1 | ×1 | ×1 |
| Agressividade / defesa do perfil (T-621) | ×0,6 / ×0,5 | ×1 | ×1 | ×1 |
| Portas fechadas por aproximação, no máximo (T-621) | 1 | perfil | perfil | perfil |

(T-606: `boss_power_diff` fica no próprio `scripts/data/dispute_rules.gd`, não no `dispute.tres`.)

**Trânsito fixo da rota (T-621, com `ritmo_disputa`; `RouteDef.traffic_groups`):** grupo "escada" = carro 60 km/h na
faixa 1, ônibus 52 km/h na faixa 2 35 m à frente, carro 60 km/h na faixa 3 70 m à frente; entra quando o caminhão da frente
chega a 320 m. Litoral z 1000/2900/4800, Viaduto 1000/3000/4900, Montanha 900/2500 (as fases mais longas repetem a cada
comprimento da rota). Medido: não encurta o maior trecho sem disputa (ver `docs/CORRIDA_RESULTADO.md`, T-621).

**Rivais comuns, peso das peças (T-606, com `ritmo_disputa`):** as peças decorativas do rival comum passam a pesar o
mesmo total que as do jogador (`RaceAISetup.match_parts_weight`: cada peça × peças do jogador / peças do rival; motor e
carga dele não mudam), a mesma regra dos chefes. Bots do servidor online não mudam.

**Quando o rival FALA (T-606, só voz, nunca decisão; `DisputeRules`):** "chase_start" quando o jogador à frente abre mais
de 40 m (no máximo 1 a cada 20 s); "recovered_contact" depois de ficar 3 s a mais de 60 m e voltar a menos de 15 m;
"risk_taken" ao passar o jogador numa curva com tolerância de curva ≥ 5%; "shove_given" num contato lateral de pelo menos
1,5 m/s em que o bot pesa ≥ 1,15× o outro (humano). Chances por gatilho em `voice_rules.tres` (fonte
`tools/gen_voice_data_t276.py`); continuam valendo os 8 s por rival e uma fala por vez.


**Rivais comuns (sorteados pela semente quando o rival não tem perfil):**

| Perfil | Agressão | Defesa | Paciência | Vácuo | Risco | Erro | Buzina | Temperamento | Persistência |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Estradeiro | 0,5 | 0,5 | 0,5 | 0,5 | +3% | 0,3 | neutro | equilibrado | 30 s |
| Esquentado | 0,8 | 0,4 | 0,2 | 0,4 | +6% | 0,6 | irrita | quente | 60 s |
| Frio | 0,3 | 0,7 | 0,8 | 0,8 | +2% | 0,1 | ignora | frio | 45 s |
| Bloqueador | 0,6 | 0,9 | 0,6 | 0,2 | +1% | 0,3 | neutro | equilibrado, bloqueia a 32 m | 30 s |

**Chefes (caminhão = o da tela; perfil fixo na corrida):**

| Chefe | Caminhão | Atributos fixos do perfil | Motor N1 / N2 | Velocidade final N1 / N2 | Comportamento N1 → N2 |
| --- | --- | --- | --- | --- | --- |
| Daigo | baú leve/base, JAC | dano ×0,85, vácuo 30 m | −5% / +9% (T-621; era +6%) | ×1,00 / ×1,03 | defesa 0,85, risco +2%, 1 movimento, reage +0,3 s por fora → defesa 0,95, risco +5%, 2 movimentos, fecha os dois lados |
| Reika Nakamura | baú leve, cabine curta | final ×1,02, dano ×1,15, aderência na chuva ×0,92, vácuo 26 m | −4% / +7% (T-621) | ×1,02 / ×1,03 | vácuo 0,95, quente, risco +5% → risco +7%, defende o lado de dentro |
| Takeshi | graneleira (11,7 t, mais leve que o seu) | dano ×0,8, vácuo 34 m | −14% / −4% (T-621; acelera mal: a fraqueza dele) | ×0,98 / ×1,01 | defesa 0,75, bloqueia a 30 m, provocador → defesa 0,85, 36 m |
| Ren | Canter (7 m, 5,7 t) | final ×1,03, aderência ×0,85, freio ×0,55, escape −0,05, dano ×1,25, vácuo 20 m | −10% / −3% (T-621) | ×1,03 / ×1,03 | risco +8%, erro 0,6, troca de faixa sozinho → erro 0,35 |
| Miyuki | baú longo, JAC | aderência ×1,05 | −3% / +6% (T-621) | ×1,00 / ×1,01 | precisa, pune erro por 3 s → 5 s, erra quase nada |
| Renji | alubox | dano ×0,9, escape +0,04, vácuo 32 m | +16% (T-621) | ×1,02 | frio, risco +7%, adaptação ×1,5, esquece devagar (×2), 2 movimentos |
| Daichi | alubox, V8 | aderência ×1,03, dano ×0,85, freio ×0,9, escape +0,03, vácuo 34 m | +18% (T-621) | ×1,04 | provocador, agressão 0,85, risco +8%, 2 movimentos → aos 60% vira frio e fecha os dois lados |

(Ren: o Canter leve freia e contorna melhor por física; o freio ×0,55, a aderência ×0,85 e o motor menor equilibram, e ele
perde em dano e no encostão. Renji e Daichi: motor bem acima do de fábrica de propósito, "chefes finais exigem
progressão" (PROMPT 32); o antigo `BossTuning` dava +10% a TODOS os chefes no Normal. Motor só ajuda na
retomada; nas retas longas os dois andam no limitador, por isso o N2 e os chefes finais ganham um pouco de velocidade
final, `top_speed_add` por nível. Motor negativo (Takeshi, Ren, N1) vale de verdade desde a T-604: o `BossSetup.engine`
antigo só somava, então o `boss_truck` aplica o bônus depois, de −30% a +30%. Daichi tem aderência ×1,03 porque, sem
ela, o bot "forte" (curva ~10% acima da segura) vencia o Daichi tanto quanto o Renji; com ela é o chefe mais difícil
nas duas medições.)

**Caminhões medidos** (`boss_trucks_t601.gd -- --p32`, Normal, Oficina desligada, jogador de fábrica):

| Quem | Nível | Motor (N·m) | Massa (kg) | 0–100 (s) | Final (km/h) | Freio 100–0 (m) | Curva 1 segura (km/h) | Dano × |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Você (fábrica) | — | 1400 | 12220 | 23,7 | 135 | 76 | 90 | 1,00 |
| Daigo | 1 | 1330 | 12220 | 24,8 | 135 | 76 | 90 | 0,85 |
| Daigo | 2 | 1484 | 12220 | 22,6 | 138 | 76 | 90 | 0,85 |
| Reika Nakamura | 1 | 1344 | 12220 | 24,6 | 138 | 76 | 90 | 1,15 |
| Reika Nakamura | 2 | 1470 | 12220 | 22,8 | 139 | 76 | 90 | 1,15 |
| Takeshi | 1 | 1204 | 11720 | 26,0 | 132 | 73 | 91 | 0,80 |
| Takeshi | 2 | 1288 | 11720 | 24,5 | 135 | 73 | 91 | 0,80 |
| Ren | 1 | 1260 | 5720 | 22,6 | 136 | 64 | 93 | 1,25 |
| Ren | 2 | 1344 | 5720 | 21,1 | 137 | 64 | 93 | 1,25 |
| Miyuki | 1 | 1358 | 12220 | 24,4 | 135 | 76 | 93 | 1,00 |
| Miyuki | 2 | 1442 | 12220 | 23,1 | 137 | 76 | 93 | 1,00 |
| Renji | 1 | 1596 | 12020 | 21,0 | 138 | 74 | 91 | 0,90 |
| Daichi | 1 | 1624 | 12020 | 20,8 | 141 | 83 | 92 | 0,85 |
| rival da costa | 1 | 1400 | 12907 | 25,6 | 135 | 82 | 90 | 1,00 |
| rival urbano | 1 | 1400 | 12819 | 25,4 | 135 | 81 | 90 | 1,00 |
| rival da serra | 1 | 1400 | 12994 | 25,9 | 135 | 83 | 89 | 1,00 |

Os rivais comuns ainda carregam ~700 kg a mais de peças que o jogador (a regra do peso igual é só dos chefes).
