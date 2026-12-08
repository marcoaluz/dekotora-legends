# Voz do mecânico (Oyassan): falas da garagem

Feito na T-368. As falas aparecem na caixa de conversa da garagem (foto dele + texto). **Sem arquivo de voz a fala só aparece escrita** e a animação de falar dura o tempo do texto.
Para ele falar de verdade, gere cada fala no ElevenLabs e salve em `game/assets/audio/voices/mechanic/mechanic_<id>.ogg` (também aceita `.mp3` ou `.wav`).
O jogo mede a duração do arquivo e segura a caixa e a animação de falar por esse tempo. Nenhum código precisa mudar.

Voz sugerida: homem japonês de uns 35 a 40 anos, tom calmo, meio debochado, caloroso (o "mecânico da esquina"). Fale em **português** (a legenda e o texto são pt-BR); na versão em inglês o texto muda, mas o áudio é o mesmo arquivo por enquanto.

| Arquivo (`mechanic_<id>.ogg`) | Quando | Texto pt-BR | Texto en |
|---|---|---|---|
| `mechanic_enter_1.ogg` | Ao abrir a garagem (acena) | Opa, chegou! Aqui a gente deixa o caminhão do jeito que você sonhou. | Hey, you made it! This is where we build the truck you dreamed of. |
| `mechanic_enter_2.ogg` | Ao abrir a garagem (acena) | Fica à vontade. Qualquer peça é só escolher que eu monto. | Make yourself at home. Pick any part and I'll fit it. |
| `mechanic_tab_model_1.ogg` | Aba MODELO (1ª vez) | Aqui é a base: a carroceria e a cabine. Mudou o modelo, muda a cara do caminhão inteiro. | This is the base: the body and the cab. Change the model and the whole truck changes its face. |
| `mechanic_tab_model_2.ogg` | Aba MODELO (1ª vez) | Cabine e carga: escolhe com calma, depois a decoração vai por cima. | Cab and cargo: take your time, the decoration goes on top. |
| `mechanic_tab_parts_1.ogg` | Aba DECORAÇÃO (1ª vez) | Decoração é comigo. Frente, teto, laterais, rodas... tudo que brilha mora aqui. | Decoration is my thing. Front, roof, sides, wheels... everything that shines lives here. |
| `mechanic_tab_parts_2.ogg` | Aba DECORAÇÃO (1ª vez) | Pintura e adesivos também ficam aqui. Capricha, que o povo olha na estrada. | Paint and stickers are here too. Do it right, people look at you on the road. |
| `mechanic_tab_mech_1.ogg` | Aba MECÂNICA (1ª vez) | Aqui é a parte que corre: motor, turbo, escapamento e buzina. Barulho bom a gente ouve de longe. | This is the part that runs: engine, turbo, exhaust and horn. Good noise carries far. |
| `mechanic_tab_mech_2.ogg` | Aba MECÂNICA (1ª vez) | Peça forte custa caro, mas ganha corrida. | Strong parts cost a lot, but they win races. |
| `mechanic_tab_repair_1.ogg` | Aba REPARO (1ª vez) | Bateu? Vamos ver o estrago. Eu conserto, mas não é de graça, tá? | Crashed? Let's see the damage. I'll fix it, but it's not free, okay? |
| `mechanic_tab_repair_2.ogg` | Aba REPARO (1ª vez) | Antes de correr, passa aqui. Caminhão quebrado perde até de bicicleta. | Come here before racing. A broken truck loses even to a bicycle. |
| `mechanic_install_1.ogg` | Instalou peça / trocou cabine ou carga (faz sinal de ok) | Ficou bonito! Esse encaixe pegou certinho. | Looks great! That one fit perfectly. |
| `mechanic_install_2.ogg` | Instalou peça / trocou cabine ou carga (faz sinal de ok) | Boa escolha. Essa peça combina com o resto. | Good choice. That part matches the rest. |
| `mechanic_install_3.ogg` | Instalou peça / trocou cabine ou carga (faz sinal de ok) | Pronto, montei. Dá uma voltinha em volta pra ver. | There, installed. Walk around it and have a look. |
| `mechanic_paint_1.ogg` | Mudou a pintura (faz sinal de ok) | Essa cor ficou forte, hein? Gostei. | That color is bold, huh? I like it. |
| `mechanic_paint_2.ogg` | Mudou a pintura (faz sinal de ok) | Tinta nova muda tudo. Agora tem cara de campeão. | New paint changes everything. Now it looks like a champion. |
| `mechanic_remove_1.ogg` | Tirou uma peça (dá de ombros) | Tirou? Beleza. Às vezes menos é mais. | Took it off? Fine. Sometimes less is more. |
| `mechanic_buy_1.ogg` | Comprou motor, turbo ou modelo (comemora) | Negócio fechado. Vou guardar o troco... brincadeira! | Deal done. I'll keep the change... just kidding! |
| `mechanic_buy_2.ogg` | Comprou motor, turbo ou modelo (comemora) | Dinheiro bem gasto. Essa peça vai render. | Money well spent. That part will pay off. |
| `mechanic_chat_1.ogg` | Puxa assunto sozinho (a cada ~34 s parado) | Você já provou esse salgadinho? Traz um pra mim da próxima vez. | Ever tried this snack? Bring me one next time. |
| `mechanic_chat_2.ogg` | Puxa assunto sozinho (a cada ~34 s parado) | Dica: peça na frente chama atenção, mas a da traseira mostra quem ficou pra trás. | Tip: a front part gets attention, but the rear one shows who got left behind. |
| `mechanic_chat_3.ogg` | Puxa assunto sozinho (a cada ~34 s parado) | Antigamente eu rodava essa estrada de madrugada. Hoje só olho vocês correndo. | I used to drive this road at night. Now I just watch you guys race. |
| `mechanic_chat_4.ogg` | Puxa assunto sozinho (a cada ~34 s parado) | Caminhão bonito é caminhão que a gente cuida. Lava, lustra, e não bate! | A beautiful truck is one that gets taken care of. Wash it, polish it, and don't crash it! |

Total: 22 falas. Para acrescentar uma fala: nova chave `mechanic.<contexto>_<n>` em `game/data/i18n/pt-BR.json` e `en.json` e o id na lista `POOLS` de `game/scripts/people/mechanic_lines.gd`.

## Tutorial guiado (T-630)

Falas do Oyassan no tutorial guiado (corrida, resultado, garagem, mecânica, Campanha e Fretes). Mesma regra das falas acima:
sem arquivo a fala só aparece escrita; com o arquivo ela toca e a caixa espera o tempo dele. Salve em
`game/assets/audio/voices/mechanic/mechanic_tut_<id>.ogg` (ou `.mp3`/`.wav`). As falas nunca citam tecla (a tecla certa de
teclado, controle ou toque aparece desenhada embaixo da fala), então o mesmo áudio serve para todo aparelho. Na corrida
o jogador está dirigindo: fale curto e claro, sem pausa longa. Voz e jeito: os mesmos das falas da garagem.

| Arquivo | Quando | Texto pt-BR | Texto en |
|---|---|---|---|
| `mechanic_tut_race_go.ogg` | Corrida: logo depois da largada | Segura o acelerador e deixa o motor encher. Antes da curva, alivia e freia. | Hold the throttle and let the engine wind up. Before a curve, ease off and brake. |
| `mechanic_tut_race_go_auto.ogg` | Corrida: logo depois da largada, com o acelerar automático ligado | Ele acelera sozinho. Você cuida do freio: antes da curva, freia um pouco. | It speeds up on its own. You handle the brake: before a curve, brake a little. |
| `mechanic_tut_race_lane.ogg` | Corrida: 3 s depois | Um toque pro lado liga a seta, o segundo troca de faixa. A curva ele faz sozinho. | One tap to the side turns on the signal, the second changes lane. It takes curves by itself. |
| `mechanic_tut_race_draft.ogg` | Corrida: quando pega o vácuo (ou 25 s depois) | Colado atrás de outro em alta, você pega o vácuo. Pede passagem que costumam abrir. | Tuck in behind a truck at speed for the slipstream. Ask for the way: they usually move over. |
| `mechanic_tut_race_damage.ogg` | Corrida: na 1ª batida (ou 25 s depois) | Batida amassa peça, cansa motor e direção e estraga a carga. Tudo isso custa dinheiro. | Crashes dent parts, wear the engine and steering and spoil the cargo. All of it costs money. |
| `mechanic_tut_res_pay.ogg` | Resultado: aponta o recibo | Corrida feita, frete e Fama no bolso. Dinheiro compra peça e paga conserto; Fama abre trecho novo e peça nova. | Race done, pay and Fame in your pocket. Money buys parts and pays repairs; Fame opens new stretches and new parts. |
| `mechanic_tut_res_damage.ogg` | Resultado: aponta os danos | Aqui aparece o estrago: o que amassou e quanto as batidas custaram. Conserto é comigo, lá na garagem. | Here's the damage: what got dented and what the crashes cost. Repairs are my job, back at the garage. |
| `mechanic_tut_res_next.ogg` | Resultado: aponta CONTINUAR | Agora é CONTINUAR. No menu tem a Campanha, os Fretes e a minha garagem. | Now hit CONTINUE. The menu has the Campaign, the Freights and my garage. |
| `mechanic_tut_gar_model.ogg` | Garagem (1ª vez): aba MODELO | Em MODELO você escolhe a cabine e a carga que vai atrás. Modelo novo pede dinheiro e um pouco de Fama. | In MODEL you pick the cab and the load behind it. A new model takes money and a bit of Fame. |
| `mechanic_tut_gar_parts.ogg` | Garagem: aba DECORAÇÃO | DECORAÇÃO é a parte que brilha: frente, teto, laterais, traseira, rodas. Toca numa peça que eu mostro no caminhão antes de você pagar. | DECORATION is the shiny side: front, roof, sides, rear, wheels. Tap a part and I'll show it on the truck before you pay. |
| `mechanic_tut_gar_paint.ogg` | Garagem: Pintura | A pintura também fica aqui: uma cor pra cabine e outra pra carga. | The paint lives here too: one colour for the cab, another for the load. |
| `mechanic_tut_gar_mech.ogg` | Garagem: aponta a aba MECÂNICA | Quer mais força? É na aba MECÂNICA. Toca nela que eu te explico. | Want more power? That's the MECHANICS tab. Tap it and I'll explain. |
| `mechanic_tut_mec_engine.ogg` | Aba MECÂNICA (1ª vez): Motor | Motor: mais torque é mais força pra arrancar e subir ladeira. Só que motor grande pesa mais. | Engine: more torque means more pull off the line and up the hills. But a big engine weighs more. |
| `mechanic_tut_mec_turbo.ogg` | Mecânica: Turbo | Turbo empurra forte quando o giro sobe, mas demora um tiquinho pra encher. | The turbo pushes hard once the revs climb, but it takes a moment to spool up. |
| `mechanic_tut_mec_exhaust.ogg` | Mecânica: Escape | Escapamento dá um pouco de força, um pouco de Fama e o ronco do caminhão. Olha os números na ficha antes de comprar. | The exhaust gives a little power, a little Fame and the truck's roar. Check the numbers on the sheet before you buy. |
| `mechanic_tut_mec_repair.ogg` | Mecânica: aponta a aba REPARO | Bateu? Na aba REPARO eu desamasso as peças e arrumo motor e direção. Motor machucado perde força; direção torta puxa pro lado. | Crashed? In the REPAIR tab I straighten the parts and fix the engine and steering. A hurt engine loses power; bent steering pulls to one side. |
| `mechanic_tut_mod_campaign.ogg` | Menu (depois da 1ª corrida): aponta CAMPANHA | Campanha é a história: um trecho de cada vez, cada um com um chefe. Venceu, abre o próximo. Alguns pedem Fama. | The Campaign is the story: one stretch at a time, each with a boss. Win it and the next one opens. Some need Fame. |
| `mechanic_tut_mod_freight.ogg` | Menu: aponta FRETES | Frete é trabalho: você escolhe a carga e a rota e ganha na entrega. Carga frágil ou pesada muda o jeito de dirigir, e tem prazo. | Freight is work: you pick the load and the route and get paid on delivery. Fragile or heavy loads change how you drive, and there's a deadline. |
| `mechanic_tut_mod_tip.ogg` | Menu: aponta FRETES | Faltou dinheiro pra uma peça? Faz uns fretes e volta pra Campanha mais forte. | Short on money for a part? Run a few freights and come back to the Campaign stronger. |

Total: 19 falas. Dados: `game/data/tutorial/*.tres`; textos `mechanic.tut_<id>` em `game/data/i18n/`.

## Vozes por personagem (T-393)

As vozes de cada personagem (o mecânico incluso) vão ficar na pasta dele: `docs/Personagens/<Nome - Apelido>/voz/<código>.mp3`, um arquivo por fala (o código é o que vem antes de um espaço no nome; no mecânico a pasta é `docs/Personagens/Mecanico/`). A convenção, o que cada personagem usa hoje e o que falta estão em `docs/VOZES_POR_PERSONAGEM.md`; a importação é `tools/importar_vozes_personagem.py` (sem opção só mostra; `--aplicar` faz backup e liga).

## Nota: padrão do som do motor (T-418, 2026-11-14)

O padrão do som do motor passou a ser `el` (ElevenLabs afinado pelo giro, T-404), no PC e no celular. O V8 acelerando
usa o clipe `v8_on_c` (T-418). Detalhes: `docs/STATUS.md` (seção Som do motor) e `docs/DECISOES.md` (T-418).
