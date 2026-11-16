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

## Vozes por personagem (T-393)

As vozes de cada personagem (o mecânico incluso) vão ficar na pasta dele: `docs/Personagens/<Nome - Apelido>/voz/<código>.mp3`, um arquivo por fala (o código é o que vem antes de um espaço no nome; no mecânico a pasta é `docs/Personagens/Mecanico/`). A convenção, o que cada personagem usa hoje e o que falta estão em `docs/VOZES_POR_PERSONAGEM.md`; a importação é `tools/importar_vozes_personagem.py` (sem opção só mostra; `--aplicar` faz backup e liga).

## Nota: padrão do som do motor (T-418, 2026-11-14)

O padrão do som do motor passou a ser `el` (ElevenLabs afinado pelo giro, T-404), no PC e no celular. O V8 acelerando
usa o clipe `v8_on_c` (T-418). Detalhes: `docs/STATUS.md` (seção Som do motor) e `docs/DECISOES.md` (T-418).
